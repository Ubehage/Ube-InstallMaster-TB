# Ube InstallMaster design

## What it is

Ube InstallMaster recreates the Script Editor of Wise Installation System 9 in twinBASIC, with a modern Windows look. An installer is a **script**: an ordered list of action lines with variables and control flow. The author writes the script in Studio. Studio compiles the script and the files it installs into one `Setup.exe`. Setup interprets the script.

There is no Installation Expert and no built-in wizard. What the end user sees is whatever the script displays, with one exception that follows from what Setup does by itself: it records its changes and undoes them when an installation ends early, and so it asks before cancelling and says when it has undone something. See [Recording, rolling back and uninstall](#recording-rolling-back-and-uninstall).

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

The Settings window (`SettingsForm`) has three tabs: Installer, Uninstall, and Compiler variables (owner, 2026-12-03: "I would like tabs"). The tabs are three ordinary buttons in a row, and each control of the window belongs to one of them and is shown or hidden with it. A tab strip control was not used, because a property value twinBASIC does not recognise makes it skip a whole control without a word, and none is in use anywhere in this project.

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
| `InstallLog` | The record of what an installation changes, written as it happens. |
| `Rollback` | The work folder of a run, the copies kept of what is replaced, and putting an installation that ends early back as it was. |
| `UninstallSetup`, `UninstallDetails` | Making a finished installation removable from the script's Settings: the uninstaller, the entry under Installed apps, the install log. |
| `Uninstaller` | Removing an installation from its install log, and the routine that undoes one record, which a rollback uses too. |
| `InstallScope` | Whether the program is installed for all users or for the current user: the variable `ALL_USERS` and the three `APP_` folders that follow it. |
| `Handover`, `GivenAnswers`, `RememberingHost` | An installer that starts itself again for administrator rights in the middle of a run: the state file it hands over, the answers the user has given so far, and the host that remembers them and gives them back. |
| `EarlierNames` | The names actions and their choices had in earlier versions, put right when a script is read. |
| `RestartSupport` | The `RESTART` variable, replacing or deleting a file at the next start of Windows, and the restart itself. |
| `ISetupHost`, `IPayloadSource` | The interfaces between the interpreter and its host. |

## Package

Studio copies the Setup stub and adds two small resources to the copy: resource 1 holds the compiled script as UTF-8 text, and resource 2 is present when the installer needs administrator rights.

The installed files follow the program image, where Windows does not load them into memory: a 16-byte signature, the number of files, a list giving each file's place, its original length and the time it was last changed, and then the data. Setup gives an installed file that time again, which is what the `Replace` rules by date compare. Each file is a run of blocks of up to 4 MB, each MSZIP-compressed on its own, or stored as it is when compressing gains nothing. Setup finds the start from its own section headers. The progress bar follows the bytes written (`FileProgress`): a file counts for its size plus a fixed amount, the total is known from the list before the first file, and the window is told at most ten times a second. Both sides work one block at a time, so building and installing take about 50 MB of memory whatever the size of the files. Files are numbered from 1000 in the compiled script.

The one limit left is Windows' own: it does not start a program file of 4 GB or more, and Compile refuses to build one. Larger products install their biggest files from beside the installer with `Copy Local File(s)` and `%INST%`.

Sign the finished executable after packaging. The signature goes after the files and does not disturb them. The uninstaller that a finished installation leaves is a copy of the program image alone, without files or signature.

Until 2026-12-01 each file was one resource, compressed in memory. That took memory for the whole payload on both sides, and a build of 2.1 GB of files ended without a message.

## Recording, rolling back and uninstall

This is the one thing Setup does without a script line asking for it (owner's decisions, 2026-12-02 and 2026-12-03; in the owner's words, "technically it only undoes what it did"). Every installer records what it changes, from its first line. The record serves two ends: an installation that ends early is put back as it was, and an installation that finishes can be uninstalled later. Until 0.10.x a script had to open the log and register the uninstaller itself, and nothing was rolled back.

### The record

`ScriptRunner.Run` opens the record before the first line, in a real run and in a simulation. It is an `InstallLog` in a folder of the installer's own, the *work folder*: `%TEMP%\UbeInstall-<process>-<n>`, holding `Record.log` and a `Kept` folder. Every action writes a record as it changes something, to disk at once, as before.

A record is one line: a kind and its values, separated by tabs (the comment at the top of `InstallLog.twin` lists the kinds). A record that begins with `~` is for rolling back only. There are two reasons for one:

- The line's work is not to be undone by uninstall: its `Undo On Uninstall` is No, or the script has stopped recording (`Stop Recording`). The record that would not have been written before is now written with `~`, because a rollback undoes that line's work too.
- The record says how to put back something that only a rollback puts back: `~Kept` (a file as it was, with the copy that was kept of it), `~KeptDir` (a deleted directory, moved aside), `~Renamed`, `~Attributes`, `~RegDeleted`, `~RegKeyDeleted`, `~AtRestart`.

**Kept copies** (`Rollback.KeepFile`). Before an action overwrites, changes or deletes a file that is there, it copies the file to `Kept\<n>` in the work folder and records `~Kept <file> <copy>`. A file is copied once in a run, the first time, since that is the state to go back to. A copy that cannot be made (the file cannot be read) does not stop the installation; that file is then not put back. A directory that `Delete Directory` deletes is not copied: it is renamed beside itself (`<name>.ube-kept-<n>`), which takes no time or space whatever it holds, and deleted for good when the installation finishes. When it cannot be renamed, it is deleted as before and not put back. Nothing is kept in a simulation, which has nothing real to put back.

**Earlier values.** `Edit Registry` and `Edit INI File` record a value they give a new value with what it held: `RegChanged <root> <key> <name> <old type> <old data> <type> <data>` and `IniChanged <file> <section> <key> <old value> <value>`. A value that was not there is recorded as before (`RegValue`, `Ini`), to be deleted. A registry value that is deleted is recorded with its data as `~RegDeleted`, and a deleted key with every value and key below it.

### Ending early: rollback

`ScriptRunner` keeps a flag that says the installation is to be undone. It is set when:

- a line fails (`RunLine`);
- the user cancels: a wizard's Cancel, or Cancel in `Prompt for Text`, `Browse for Directory` or `Prompt for Filename`. Each first asks "Do you want to cancel the installation?"; on No the page or prompt is shown again;
- `Exit Installation` says so through its `Undo Changes` field: when the exit code is not 0 (the default), always, or never. An action that aborts (`Check If File/Dir Exists`, `Check Disk Space`, `Check Configuration` with Abort Installation) ends with code 1 and so undoes too. Stop in Studio does as well. None of these asks anything.

`Rollback.RollBackInstallation` then reads the record backwards and undoes every line of it, the `~` ones included, with the routine uninstall uses (`Uninstaller.UndoRecord`). In a rollback that routine removes every file whatever its `On Uninstall` rule, and knows the kinds only a rollback has: it copies a kept file back, moves a directory back, renames back, and so on. The work folder is deleted last.

What the user is told afterwards depends on whether there was anything to undo (owner's decision, 2026-12-03: "It only shows a message after rolling back changes"). `InstallLog.HasChanges` says so: it is True once a record other than a note of the script's own (`Add Text to Install.log`) has been written.

- Nothing had been changed: the installer closes without a word.
- Something was rolled back after a cancel or an exit: one message, "The installation was cancelled. Everything it had changed has been undone.", shown by `ScriptRunner.Run` once the rollback is done.
- A line failed: its error message, which ends with "The changes made so far were undone." when there was something to undo. No second message.

A silent installation never asks, shows none of these, and reports through its exit code. A test run that is not a real one undoes nothing and says nothing.

A file that is in use and was set to be replaced at the next restart is the one thing a rollback leaves: Windows has been told to put the new file in place, and that cannot be taken back, so the record `~AtRestart` makes the rollback leave that file alone rather than delete it.

Not undone, because the installer did not do it: what a program started by `Execute Program` did, what a function called by `Call DLL Function` did, and a `Post to HTTP Server`. Also not undone: a service that was only updated or started or stopped, and a library that was unregistered.

### Finishing: uninstall set up, or the record thrown away

When the script ends without a rollback, `UninstallSetup.FinishInstallation` runs.

- With uninstall support off (`Uninstall Support=No` in Settings), or when nothing was recorded that uninstall would undo, the work folder is deleted, and the directories moved aside with it. Nothing is listed.
- With it on, the details come from the Uninstall part of Settings (`ScriptSettings`): `Uninstall Name`, `Uninstall Publisher` and `Uninstall Version`, which fall back on `Product Name`, `Company` and `Version`; and `Uninstall Folder` (default `%MAINDIR%`), a text with script variables that is expanded now. Whether the program is listed for all users or for the current user is what the variable `ALL_USERS` says at this moment; see [For all users or for the current user](#for-all-users-or-for-the-current-user). The uninstaller is written to `<folder>\Uninstall.exe` and the entry under Installed apps is written, both recorded like anything else.
- The entry's registry key is named by the script's `Product ID` (see [The identity of a product](#the-identity-of-a-product)), and by the name shown in Windows when the script has none. Then the records without `~` are added to `<folder>\Install.log`, after what an earlier installation left there, and the work folder is deleted.
- A folder that is not a full path when the installation finishes (its variable was never set) does not fail an installation that is otherwise complete: a message says what is wrong, and the run ends as one without uninstall support. Compile warns when the folder names a variable that no line of the script sets.

A simulation finishes in its sandbox like everything else it does; a preview records and finishes nothing.

**Old scripts.** `Open Log` has nothing left to open. When it names a file, that file is the install log for this run, and its folder the uninstall folder. `Register Uninstall` writes nothing when it runs: its fields take the place of the Settings details for this run, its `Registry Name` and its `Scope` included, so an old script is listed once, under the registry name it always had. Both get a Compile warning that points to Settings. `Register Uninstall` is no longer in Studio's list of actions, and `Open Log` is no longer offered for a new line (`ActionDef.Retired`, `FieldDef.RetiredChoice`).

**The action that stops and resumes recording** was `Open/Close Install.log` until 0.11, with the operations `Open Log`, `Stop Writing` and `Resume Writing`. Since it no longer opens or closes anything it is `Stop/Resume Recording`, with `Stop Recording` and `Resume Recording` (owner, 2026-12-03: "Yes, rename them"); `Open Log` keeps its name, being a thing of the past. The old names are put right in one place, when a script's text is read (`EarlierNames.UseCurrentNames`, called by `InstallScript.Parse`), so nothing else in the engine knows them: an old script runs and compiles as before, and Studio shows and saves the new names. `Open Log` stays the default of the `Operation` field, because an old line that holds no `Operation` means it. `Add Text to Install.log` keeps its name: the install log is still where its line goes.

### The identity of a product

A program that is renamed between versions must still be one program under Installed apps (owner, 2026-12-03: "how do we know that it is the same if the name has changed?"). The answer is a `Product ID` in Settings: a GUID in braces that has nothing to do with the name. It is the name of the entry's registry key, so an installation of a new version, under whatever name, writes to the same key and replaces the name, publisher, version and uninstaller path there. End users never see it.

- Studio makes the ID; the engine only uses it. `ScriptSettings.NewProductId` asks Windows for a GUID. A script with uninstall support and no ID gets one at two moments: when **Compile** is pressed, before the script is saved and built, and when the Settings window opens, where the new ID is kept if the window is closed with OK. Compile is the moment an installer comes to exist, so no installer built by Studio is without one, whether the author ever opened Settings or not; Settings makes one so that the box an author looks at is never empty.
- Templates carry no ID, and Studio takes the ID out of a template it starts a script from, so every script started from one gets its own.
- A script without an ID falls back on the name shown in Windows, as before: a script from before 0.11, and one built by the console runner, which never changes a script file.
- A `Register Uninstall` line of an old script still gives its own `Registry Name` for that run.
- **New ID** in Settings makes another one, for a script that was copied to become a different product.

Not solved by the ID: a new version that installs to a different folder. The entry then points to the new folder's uninstaller, and what the old version left in the old folder stays there.

### Uninstall

- `Setup.exe /U <log>` removes the installation by reading the install log backwards. The uninstaller is the Setup program with its script and files removed, so there is no second program to build or ship. Windows cannot delete a running program, and the uninstaller is one of the files to remove, so it leaves its own file and the directories that file keeps from being empty to a command that runs once it has ended.
- Each installed file is recorded with the uninstall rule of its script line: remove always (the default), keep when changed, or keep. A directory is removed only when empty, and a registry key only when it has no keys below it.
- A registry or INI value recorded with an earlier value gets that value back, when it still holds what the installer wrote. An overwritten file is not brought back (owner: "Once fully installed, the old file is the old file"): the kept copies are gone by then.
- Edits to a file that was already there are taken back one by one, never from a copy; see `docs/script-format.md`, which lists exactly what is recorded.

## Test runs

`ScriptRunner.Mode` selects a real run, a simulation, or a preview. The catalog marks the actions that change the computer. A preview leaves those out.

A simulation carries them out through `Sandbox`. Every handler passes the paths and registry keys it touches through that module: `DiskPath` gives where to write, `SeenPath` and its relatives give where to read, laying what the simulation wrote over the real machine. Outside a simulation each of those functions returns what it was given, which is why the handlers need no second code path and a real installation is unaffected. The sandbox is a directory under `%TEMP%` and a registry key under the current user, both deleted when the run ends.

### Stepping

A runner that has a `Stepper` calls its `BeforeLine` before each line. Studio's main form is that stepper. With the Pause switch on, it marks the line in `ScriptView`, fills the Variables panel, and waits, handling window messages, until the user chooses Next, Run, or Stop. The runner knows nothing about windows, and Setup and the console runner simply have no stepper.

## Administrator rights

Setup's manifest asks for no special rights; whether an installer asks for them is a resource that Compile puts in it. An installer asks unless its script's Settings turn that off (the owner's decision of 2026-12-01: on by default, with a warning when it is turned off). `ScriptCompiler` reads the script for lines that write to protected locations, and with the switch off warns about each. Compile also changes the installer's manifest to `requireAdministrator`, so Windows asks before the program starts; the uninstaller, a copy of the installer's program image, has the same manifest. As a fallback Setup checks the resource before running the first line and, when it lacks the rights, starts itself again through the Windows consent prompt and passes on the exit code. `docs/script-format.md` lists what counts.

An installer whose Settings say it installs for all users asks in the same way, whatever the switch says (owner, 2026-12-03: "If the installer is set to install for all users but privileges don't allow it, then it must ask for privileges"). The switch is not replaced by that setting; it adds to it: an installer for the current user can still ask for the rights.

## For all users or for the current user

Owner's decisions, 2026-12-03. Settings has `Install For`: `All Users`, the default, or `Current User`. A script that does not say is for all users, except one that has `Administrator Rights=No`: that one is for the current user, so that installers of scripts written before the setting existed do not start asking for rights (owner's decision, 2026-12-03). Studio therefore leaves the field out only for all users with the rights switch on (`ScriptSettings.InstallForText`). It is where a variable starts, and the variable is what counts.

**The variable.** `ALL_USERS` holds `Yes` or `No`. `ScriptRunner.Run` gives it its value from the setting before the first line, unless it has one already: from the command line, as any variable can, or handed over by an earlier instance. A script may change it, with `Set Variable` or from a control of a dialog, which is how an installer asks the user. `InstallScope` keeps it tidy: after every line the runner looks whether the value changed, writes it back as exactly `Yes` or `No` (anything but Yes, in any capitals, is No), and brings three more variables into line with it.

**What follows it.**

- `APP_PROGRAMS`, `APP_STARTMENU` and `APP_DESKTOP`: the Start menu's Programs folder, the Start menu and the Desktop, of all users or of the current user. A script that puts its shortcuts there needs no `If`.
- The scope of the Installed apps entry, read when the installation finishes (`UninstallSetup`): `HKEY_LOCAL_MACHINE` or `HKEY_CURRENT_USER`. An installation for all users also records that removing it needs administrator rights.
- Nothing else. Where files go stays the script's business.

**It may only change before the installer has changed anything.** The entry, the shortcuts and the rights all hang on it, and half an installation for all users with the other half for one user is what nobody wants. A line that leaves `ALL_USERS` with another meaning than it had, once `InstallLog.HasChanges` is True, fails: "ALL_USERS can no longer be changed...", and the installation is rolled back like after any failing line. The engine goes by what was recorded, so a program started by `Execute Program` and a function called by `Call DLL Function`, which record nothing, do not count (owner: "Running an executable and getting its output does not count as a change"). Compile warns where it can see it coming: a line that stores into `ALL_USERS` (any field that names a variable to set, in the line or in a control of its dialog) below a line that changes the computer (`ActionCatalog.ItemMakesChanges`: the changing actions of the catalog, without `Execute Program`, `Call DLL Function`, `Post to HTTP Server`, the lines about the record itself and `Require Administrator`, and with the two file actions that read or write only when they write). Compile reads the script from top to bottom and does not follow jumps and loops; the engine is what enforces the rule.

**Getting the rights in the middle of a run.** An installer set to All Users has asked before its first line. One set to Current User with the administrator switch off has not, and its script may turn `ALL_USERS` to `Yes`. A program cannot gain the rights while it runs, so it starts itself again, at the last moment that is still safe: when it is about to carry out its first line that changes the computer (`ItemMakesChanges` again, and `Require Administrator`, which would otherwise stop an installer that is about to get what it requires), `ALL_USERS` is `Yes`, and the process has no administrator rights. Nothing has been changed then, so nothing is done twice. Uninstall is set up only when something was recorded, which cannot be before that moment, so setting it up needs no check of its own.

1. The first instance closes its wizard window and writes a *state file*, `%TEMP%\UbeInstall-<process>.state` (`Handover.WriteState`): every variable as it stands, and every answer the user has given so far.
2. It starts its own program file again with its own command line and one more argument, `/STATE="<file>"`, through the Windows consent prompt (`Handover.RunAgainWithState`, which calls `Elevation.RunElevated`), waits, and ends with the exit code of the new instance. It changes nothing itself: its record is empty and is thrown away.
3. The new instance reads the file and deletes it (`Handover.TakeOverState`): the variables are set over its own standard ones, `RESTARTED` is set to `Yes` (it is `No` in every other run), and the answers go to the runner. It then runs the script from the top. A restarted instance never restarts again.
4. If the user declines the consent prompt, the first instance deletes the file, says "The installation needs administrator rights to install for all users, and they were not given. Nothing has been changed." and ends with exit code 1.

The state file is plain text, UTF-8, with a header line and one line per item, tabs between the values, text escaped as in the install log:

```
Ube InstallMaster Restart State 1
Variable	MAINDIR	C:\\Program Files\\Demo
Answer	12	Dialog	
Set	ALL_USERS	Yes
Answer	15	Message	Yes
Answer	19	Text	OK
Text	the text that was typed
```

**The answers.** `RememberingHost` stands between the interpreter and its host for the length of a run. Every question the host answers goes through it: a message, a prompt for a text, a directory or a file, a dialog. It remembers each one in order (`GivenAnswers`): the script line, the kind, the result (the button of a message, OK or Cancel for a prompt, the wizard role of a dialog's button), the text of a prompt, and for a dialog every variable the dialog stored, found by comparing the variables before and after. A Cancel that the user took back (No to "Do you want to cancel the installation?") is remembered like any other answer, so that the steps are the same when they are passed over. In the new instance it has the answers from before the restart. As long as the next one is for the line and of the kind that is asking, it gives that answer without showing anything, as a silent run passes over a dialog: the variables are stored, the button counts as pressed, Back and Next in a wizard go where they went. The first question that does not match (the script took another way this time) ends the passing over: the rest of the answers are dropped and the user is asked.

**Hosts.** Only Setup restarts (`ScriptRunner.RightsRestart`). Studio and the console runner have the rights they were started with, as for `Require Administrator`; there a line that needs the rights fails on its own. The consent prompt cannot be part of a test, so both Setup (`/RESTARTASIS`) and the console runner (`--restart-as-is`) can be told to do the same restart without asking for rights (`Elevation.RunAgainAsIs`): the state file, the second instance and the passing over are then exactly the real ones, and only the rights are missing.

The state file lies in the user's temporary directory, where any program of that user can write. That gives nothing away that the command line does not: whoever can change the file could have started the installer with `NAME=value` arguments of their own.

## Not yet designed

- **The dialog designer, Wizard Loop, the progress bar, and templates.** Designed in [dialogs-design.md](dialogs-design.md) and built in the steps listed there. The dialog model and the renderer exist: `DialogControls` defines the control types and their rules, and `DialogForm` in `src/Dialogs` shows a dialog.
- **Expressions, Include Script, compiler variables, Call DLL Function.** Scheduled individually in the work plan.
