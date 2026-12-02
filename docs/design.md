# Ube InstallMaster design

## What it is

Ube InstallMaster recreates the Script Editor of Wise Installation System 9 in twinBASIC, with a modern Windows look. An installer is a **script**: an ordered list of action lines with variables and control flow. The author writes the script in Studio. Studio compiles the script and the files it installs into one `Setup.exe`. Setup interprets the script.

There is no Installation Expert and no built-in wizard. What the end user sees is whatever the script displays.

## Studio: the Script Editor

```
+--------------------------------------------------------------------------+
| New  Open  Save  Save As | Compile  Run | Edit  Duplicate  Delete  Up  Down |
+----------------------+---------------------------------------------------+
| Actions              | Script                                            |
|                      |                                                   |
| Browse for Directory | Rem  Demo installer                               |
| Check If File/Dir... | Set Variable APPTITLE to Demo                     |
| Copy Local File(s)   | Set Variable MAINDIR to %PROGRAM_FILES%\Demo      |
| Create Directory     | Browse for Directory into MAINDIR                 |
| Create Shortcut      | Check If File/Dir Exists %MAINDIR%\demo.exe       |
| Delete File(s)       |    Display Message "Replace the existing copy?"   |
| Display Message      |       Delete File(s) %MAINDIR%\demo.exe           |
| Edit Registry        |    Else Statement                                 |
| Else Statement       |       Exit Installation                           |
| End Statement        |    End Statement                                  |
| ...                  | End Statement                                     |
|                      | Install File(s) demo.exe to %MAINDIR%\demo.exe    |
+----------------------+---------------------------------------------------+
```

- Double-clicking an action in the palette opens its properties dialog. OK inserts one line above the selected script line.
- Double-clicking a script line reopens the same dialog to edit it.
- Block actions indent the lines they contain. The listing shows a one-line summary per action, built from the action's fields.
- **Compile** validates the script and builds the installer beside the script file. Errors name the script line, and selecting an error selects the line.
- **Run** runs the script inside Studio for real, with the same interpreter as Setup. **Test** (run without installing) and **Debug** (step through) are planned.

The properties dialog is generated from the action catalog: each field has a label, a kind (text, multi-line text, variable name, choice, yes/no, file, path), and a default. Actions that need a richer editor later (Custom Dialog, Edit Registry lists) can register their own form.

The Wise Script Editor is the inspiration for this layout, not a design to copy. What carries over is the action list, the absence of hand-written code, and a listing that reads as plain sentences. The look is Ube's own. `ScriptView` draws the listing with a line-number gutter, guide lines for nested blocks, and separate colours for remarks, flow keywords, and `%VARIABLES%`. Lines with compile errors get a red marker. `ToolbarView` draws the toolbar with an icon per command; in a window narrower than the toolbar, its sections move to further rows as wholes, and the form places everything else below the height the toolbar reports. Both draw on a PictureBox, and the listing draws only the rows on screen, so the size of a script does not slow it down.

## Setup: the script interpreter

Setup reads the compiled script and payload from its own executable and runs the script from the first line. It keeps a table of variables, expands `%NAME%` references in every field before an action runs, and follows the block structure for `If`, `ElseIf`, `Else`, `While`, and `End`.

The interpreter talks to the outside world through two small interfaces, so the same engine runs in three places:

| Host | Screens | Payload |
| --- | --- | --- |
| Setup | Real dialogs and a progress window. | Files embedded in `Setup.exe`. |
| Studio Test and Run | Real dialogs. | Files read from the author's disk. |
| Console runner (tests) | Printed to the console; prompts answer with their defaults. | Files read from disk. |

## Source layout

```
src/Engine/    Shared by every program: script model and text format, variables,
               conditions, action catalog, interpreter, action handlers, package
               reader and writer.
src/Dialogs/   The interactive host: message boxes, the text prompt, the folder
               browser and the progress window. Shared by Setup and Studio.
src/Setup/     Setup entry point and the silent host.
src/Studio/    Script Editor forms.
src/Runner/    Console program that runs or compiles a script. Used by tests
               and by command-line builds.
src/*.twinproj One twinBASIC project per program, generated by the build.
dist/          The released programs.
projects/      One twinBASIC settings file per program.
tools/         Build and test scripts.
tests/         Test scripts (.uis) with their expected output.
samples/       Example installer scripts.
```

The `.twin` and `.tbform` files are the source. `tools/build.ps1` packs `src/Engine` plus a program's own folders into `src/<Program>.twinproj` and compiles that.

The three `.twinproj` files can be opened in the twinBASIC IDE to use the form designer and debugger. A `.twinproj` holds its own copy of the source files, so changes saved in the IDE exist only inside it until `tools/export.ps1 -Project <Program>` writes them back to `src`. The build notices a project that was changed in the IDE and not exported, and stops instead of regenerating it. `src/Engine` and `src/Dialogs` are shared, so after exporting one program, rebuild to bring the other projects up to date.

## Engine modules

| Module | Responsibility |
| --- | --- |
| `ScriptItem`, `InstallScript` | One action line with its fields. The ordered script. Reading and writing `.uis` text. |
| `ScriptVariables` | Variable table and `%NAME%` expansion. |
| `ScriptConditions` | The comparisons used by `If`, `ElseIf`, and `While`. |
| `ActionCatalog`, `ActionDef`, `FieldDef` | Every action's name, category, fields, block role, and summary line. |
| `ScriptLayout` | Matches block openers with `Else` and `End`, computes indentation, reports structure errors. |
| `ScriptRunner` | The interpreter loop and dispatch. |
| `Actions*` | The action handlers, grouped by area. |
| `ScriptCompiler` | Validates a script and replaces `Install File(s)` sources with payload references. |
| `CompilerLines`, `ScriptIncludes` | Settle what belongs to the build before a script is compiled or test-run: compiler blocks, included scripts, compiler variables in source names. Lines remember their place in the main script. |
| `ScriptSettings`, `VersionResource` | The script's settings block (installer details, compiler variables) and the version resource built from it. |
| `SetupPackage` | Stores the compiled script as a resource in `Setup.exe` and the compressed files after its program image, and reads them back. `BinaryFile` reads and writes files beyond 2 GB for it. |
| `DialogControls` | The control types of a Custom Dialog and the rules every host follows for them. `PictureFiles` in `src/Dialogs` reads and draws a dialog's picture. |
| `FileVersions` | Reads and compares the version numbers of program files, for the `Replace` rules of the file actions. |
| `HttpRequest` | One request to a web server over WinHTTP, for the internet actions. |
| `HexText` | Bytes written as hex text, for binary registry values and `Read/Write Binary File`. |
| `RestartSupport` | The `RESTART` variable, replacing or deleting a file at the next start of Windows, and the restart itself. |
| `ISetupHost`, `IPayloadSource` | The interfaces between the interpreter and its host. |

## Package

Studio copies the Setup stub and adds two small resources to the copy: resource 1 holds the compiled script as UTF-8 text, and resource 2 is present when the installer needs administrator rights.

The installed files follow the program image, where Windows does not load them into memory: a 16-byte signature, the number of files, a list giving each file's place, its original length and the time it was last changed, and then the data. Setup gives an installed file that time again, which is what the `Replace` rules by date compare. Each file is a run of blocks of up to 4 MB, each MSZIP-compressed on its own, or stored as it is when compressing gains nothing. Setup finds the start from its own section headers. The progress bar follows the bytes written (`FileProgress`): a file counts for its size plus a fixed amount, the total is known from the list before the first file, and the window is told at most ten times a second. Both sides work one block at a time, so building and installing take about 50 MB of memory whatever the size of the files. Files are numbered from 1000 in the compiled script.

The one limit left is Windows' own: it does not start a program file of 4 GB or more, and Compile refuses to build one. Larger products install their biggest files from beside the installer with `Copy Local File(s)` and `%INST%`.

Sign the finished executable after packaging. The signature goes after the files and does not disturb them. The uninstaller written by `Register Uninstall` is a copy of the program image alone, without files or signature.

Until 2026-12-01 each file was one resource, compressed in memory. That took memory for the whole payload on both sides, and a build of 2.1 GB of files ended without a message.

## Uninstall

Uninstall follows Wise's model: the installation is recorded in a log, and removal replays the log backwards. As everywhere else, the script is in charge.

- `Open/Close Install.log` opens the log. From then on `InstallLog` records each file, directory, shortcut, registry value, and INI value the actions create, writing every record to disk as it happens.
- `Register Uninstall` writes the uninstaller and lists the program under Installed apps. The uninstaller is the Setup program with its script and files removed, so there is no second program to build or ship.
- `Setup.exe /U <log>` removes the installation. Windows cannot delete a running program, and the uninstaller is one of the files to remove, so it copies itself to the temporary directory, starts the copy, and ends. The copy waits for the uninstaller to end, replays the log, and has a command prompt delete it afterwards.

Each installed file is recorded with the uninstall rule of its script line: remove always (the default), keep when changed, or keep. A directory is removed only when empty, and a registry key only when it has no keys below it. `docs/script-format.md` lists exactly what is recorded.

## Test runs

`ScriptRunner.Mode` selects a real run, a simulation, or a preview. The catalog marks the actions that change the computer. A preview leaves those out.

A simulation carries them out through `Sandbox`. Every handler passes the paths and registry keys it touches through that module: `DiskPath` gives where to write, `SeenPath` and its relatives give where to read, laying what the simulation wrote over the real machine. Outside a simulation each of those functions returns what it was given, which is why the handlers need no second code path and a real installation is unaffected. The sandbox is a directory under `%TEMP%` and a registry key under the current user, both deleted when the run ends.

### Stepping

A runner that has a `Stepper` calls its `BeforeLine` before each line. Studio's main form is that stepper. With the Pause switch on, it marks the line in `ScriptView`, fills the Variables panel, and waits, handling window messages, until the user chooses Next, Run, or Stop. The runner knows nothing about windows, and Setup and the console runner simply have no stepper.

## Administrator rights

Setup's manifest asks for no special rights; whether an installer asks for them is a resource that Compile puts in it. An installer asks unless its script's Settings turn that off (the owner's decision of 2026-12-01: on by default, with a warning when it is turned off). `ScriptCompiler` reads the script for lines that write to protected locations, and with the switch off warns about each. Compile also changes the installer's manifest to `requireAdministrator`, so Windows asks before the program starts; the uninstaller, a copy of the installer's program image, has the same manifest. As a fallback Setup checks the resource before running the first line and, when it lacks the rights, starts itself again through the Windows consent prompt and passes on the exit code. The decision cannot be made later: restarting half way through would run the first half of the script twice. `docs/script-format.md` lists what counts.

## Not yet designed

- **The dialog designer, Wizard Loop, the progress bar, and templates.** Designed in [dialogs-design.md](dialogs-design.md) and built in the steps listed there. The dialog model and the renderer exist: `DialogControls` defines the control types and their rules, and `DialogForm` in `src/Dialogs` shows a dialog.
- **Expressions, Include Script, compiler variables, Call DLL Function.** Scheduled individually in the work plan.
