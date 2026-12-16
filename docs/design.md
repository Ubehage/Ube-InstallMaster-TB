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

The Settings window (`SettingsForm`) has four tabs: Installer, Uninstall, Compiler variables, and Languages (owner, 2026-12-03: "I would like tabs"). The tabs are four ordinary buttons in a row, and each control of the window belongs to one of them and is shown or hidden with it. A tab strip control was not used, because a property value twinBASIC does not recognise makes it skip a whole control without a word, and none is in use anywhere in this project.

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
               browser and the progress window, and the light or dark look of
               every window (WindowLook). Shared by Setup and Studio.
src/Setup/     Setup entry point and the silent host.
src/Studio/    Script Editor forms.
src/Runner/    Console program that runs or compiles a script. Used by tests
               and by command-line builds.
src/Addin/     The twinBASIC IDE add-in, which starts Studio with the open
               project. Shares nothing with the other programs.
src/*.twinproj One twinBASIC project per program, generated by the build.
lang-packs/    The language packs that are shipped beside the programs.
               English.uil is written by the build from the built-in texts.
dist/          The released programs.
projects/      One twinBASIC settings file per program.
tools/         Build and test scripts.
tests/         Test scripts (.uis) with their expected output.
samples/       Example installer scripts.
```

The `.twin` and `.tbform` files are the source. `tools/build.ps1` packs `src/Engine` plus a program's own folders into `src/<Program>.twinproj` and compiles that.

The `.twinproj` files can be opened in the twinBASIC IDE to use the form designer and debugger. A `.twinproj` holds its own copy of the source files, so changes saved in the IDE exist only inside it until `tools/export.ps1 -Project <Program>` writes them back to `src`. The build notices a project that was changed in the IDE and not exported, and stops instead of regenerating it. `src/Engine` and `src/Dialogs` are shared, so after exporting one program, rebuild to bring the other projects up to date.

## Light and dark

Every window of Studio and of Setup is light or dark (1.1.0). Studio follows Windows unless its author chooses Light or Dark with the toolbar's Look button; the choice is kept under `HKEY_CURRENT_USER\Software\Ube InstallMaster\Studio`, value `Look` (`StudioLook`). An installer looks as its script's `Look` setting says, following Windows by default, and its uninstaller as the install log's `Look` record says. A run from Studio uses the script's look for its windows.

Windows has no switch that makes a program dark, so `WindowLook` in `src/Dialogs` does it piece by piece: a dark title bar (DWM), dark menus (`SetPreferredAppMode`, an unnamed export of uxtheme used by Windows' own programs), the dark themes `DarkMode_Explorer` and `DarkMode_CFD` for buttons, boxes, lists and scroll bars, colours for the forms and controls, sunken frames drawn over in dark colours, and Check Boxes and Radio Buttons without a theme so that their text takes the colour given (the dark theme draws it nearly black). Message boxes are Windows' own; a hook on the thread colours each one as it opens and paints its background. `ApplyLook` changes only colours Windows gives by default, so a colour a form sets itself is kept. The views a program draws itself (Studio's toolbar, script listing and dialog designer, the progress bar) choose their colours by `LookIsDark`. Every form calls `ApplyLook` before it is shown; a control made later is given `ApplyLookToControl`. Dark needs Windows 10 1903 or later, and high contrast turns it off.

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
| `ZipPayload`, `SystemZlib`, `ZlibDeflater`, `ZlibInflater`, `DeflateEncoder`, `InflateDecoder`, `DeflateTables`, `Crc32` | The files of a zip-compatible installer: a zip archive, Deflate-compressed and checked with CRC-32 (see [Package](#package)). |
| `DialogControls` | The control types of a Custom Dialog and the rules every host follows for them. `PictureFiles` in `src/Dialogs` reads and draws a dialog's picture. |
| `FileVersions` | Reads and compares the version numbers of program files, for the `Replace` rules of the file actions. |
| `HttpRequest` | One request to a web server over WinHTTP, for the internet actions. |
| `HexText` | Bytes written as hex text, for binary registry values and `Read/Write Binary File`. |
| `InstallLog` | The record of what an installation changes, written as it happens. |
| `Rollback` | The work folder of a run, the copies kept of what is replaced, and putting an installation that ends early back as it was. |
| `UninstallSetup`, `UninstallDetails` | Making a finished installation removable from the script's Settings: the uninstaller, the entry under Installed apps, the install log. |
| `Uninstaller` | Removing an installation from its install log, and the routine that undoes one record, which a rollback uses too. |
| `InstalledProduct`, `InstalledEntry` | Whether the product is installed already, found by its Product ID: the entry under Installed apps, and the `INSTALLED` variables a script starts with. |
| `EarlierVersion` | Removing the earlier version of a product when a new one has been installed, for installers whose Settings ask for it. |
| `InstallScope` | Whether the program is installed for all users or for the current user: the variable `ALL_USERS` and the three `APP_` folders that follow it. |
| `Handover`, `GivenAnswers`, `RememberingHost` | An installer that starts itself again for administrator rights in the middle of a run: the state file it hands over, the answers the user has given so far, and the host that remembers them and gives them back. |
| `EarlierNames` | The names actions and their choices had in earlier versions, put right when a script is read. |
| `SetupTexts` | Every text of Setup's own that an end user can see: its name, its built-in English, and the lookup in the language in use. |
| `LanguagePack`, `LanguagePacks` | One language pack and the `.uil` format. Where packs are found, how the chosen ones travel in an installer, and which language an installation starts in. |
| `RestartSupport` | The `RESTART` variable, replacing or deleting a file at the next start of Windows, and the restart itself. |
| `ISetupHost`, `IPayloadSource` | The interfaces between the interpreter and its host. |
| `TwinProject`, `JsonDocument`, `PeFile`, `ProjectDependencies`, `ProjectImport` | Importing a twinBASIC project: see [twinBASIC projects](#twinbasic-projects). |

## twinBASIC projects

Studio's Import (1.2.0) reads a twinBASIC project and writes an ordinary script with the files its program needs (owner, 2026-12-10: "I do not consider this a wizard. [...] It will only automate gathering linked files into an ordinary script. It does not make the installer"). The same is `UbeRunner import` and `UbeStudio /import <project>`; the add-in in `src/Addin` starts the latter.

- `TwinProject` reads the `.twinproj` container: magic `1C A5 0B EA`, a 16-bit version (1), then the root folder. A folder is a 32-bit name length, the UTF-8 name, 13 bytes not read, a 32-bit entry count, and entries that start with a 16-bit type (1 a file, 2 a folder). A file is its name as a folder's, 13 bytes, a 32-bit length, the content, and a 32-bit length of extra bytes that follow (always 0 so far). Integers are little-endian. Nothing of twinBASIC's documents this; it was checked byte for byte against `twinBASIC_win32.exe export` on every project and package of Betas 1046 and 1056.
- `JsonDocument` parses the project's `Settings` into flat arrays (a `Collection` costs about 100 KB in twinBASIC).
- `ProjectDependencies` works out the files: the built program, from the build path and its macros; the references, through the registry (`HKCR\TypeLib`), with type libraries used only when compiling; packages, of which only the WebView2 and CEF packages need anything at run time; every `Declare ... Lib`, with `#If` and `#Const` evaluated as far as the constants are known (unknown constants read both branches); every `CreateObject` with a literal name; and the imports of the program and of every file added, through `PeFile`. Windows' own files are recognised with `SfcIsFileProtected` and left out. twinBASIC redirects `msvbvm60`, `msvbvm50`, `vbe6`, `vbe7` and `olepro32`, so those are not files. What cannot be settled becomes a note.
- `ProjectImport` writes the script: the Settings from the project, the compiler variable `TB_PROJECT` with the project's folder, and `Install File(s)` lines with sources under `%TB_PROJECT%`. A file shared through the system folder is installed there with `Replace=If Existing Is Older` and kept at uninstall. Notes become `Check:` remarks. With a template, the gathered lines replace its first `Install File(s)` line and its `APPTITLE`, `PUBLISHER` and `VERSION` take the project's values.

The add-in is a Standard DLL built for both the IDE's 32-bit and 64-bit compilers, against the IDE's extensibility package (`tbIDE`). It adds one entry to the Add-Ins menu, saves the project, and starts the Studio whose path Studio writes to `HKEY_CURRENT_USER\Software\Ube InstallMaster\Studio`, value `Path`, each time it starts.

## Package

Studio copies the Setup stub and adds up to three small resources to the copy: resource 1 holds the compiled script as UTF-8 text, resource 2 is present when the installer needs administrator rights, and resource 3 holds the language packs of a script that has chosen languages (see [Languages](#languages)).

The installed files follow the program image, where Windows does not load them into memory: a 16-byte signature, the number of files, a list giving each file's place, its original length and the time it was last changed, and then the data. Setup gives an installed file that time again, which is what the `Replace` rules by date compare. Each file is a run of blocks of up to 4 MB, each MSZIP-compressed on its own, or stored as it is when compressing gains nothing. Setup finds the start from its own section headers. The progress bar follows the bytes written (`FileProgress`): a file counts for its size plus a fixed amount, the total is known from the list before the first file, and the window is told at most ten times a second. Both sides work one block at a time, so building and installing take about 50 MB of memory whatever the size of the files. Files are numbered from 1000 in the compiled script.

The one limit left is Windows' own: it does not start a program file of 4 GB or more, and Compile refuses to build one. Larger products install their biggest files from beside the installer with `Copy Local File(s)` and `%INST%`.

Sign the finished executable after packaging. The signature goes after the files and does not disturb them. The uninstaller that a finished installation leaves is a copy of the program image alone, without script, files or signature. The language packs are part of the image and stay.

**Zip compatible** (1.3.0, at the owner's request). With `Zip Compatible=Yes` in Settings the signature is `UbeSetupPayloadZ`, each file's place in the list is that of its local header, and what follows the list is a zip archive (APPNOTE 2.0): per file a local header, then the data, Deflate-compressed or stored when that gains nothing, then the central directory and its end record. Offsets are counted from the start of the file, as in a self-extracting archive, so a zip program takes the program and Setup's list for the program of one and finds the files through the directory. Names are UTF-8 (flag bit 11) and come from the compiler (`ScriptCompiler.PayloadNames`): the destination of the first line that installs the file with `%` and `:` taken out, such as `MAINDIR/bin/App.exe`, or `Dialog pictures/<name>` for a picture; `..` and empty parts are dropped, and a name already used gets ` (2)`. Each entry has the NTFS extra field with the exact time beside the DOS time. Setup reads its own list as before, reads the local header, unpacks and compares the CRC-32 (Windows' own `RtlComputeCrc32`). The Deflate is zlib from Windows (`SystemZlib`, `ZlibDeflater`, `ZlibInflater`): `clrcompression.dll` of the .NET Framework 4.8, which is part of Windows 10 and 11, a plain DLL with zlib 1.2.11's functions that needs nothing of .NET. It is called for raw Deflate (window bits -15) at zlib's default level 6, memory level 8, with a z_stream laid out for 64-bit programs. Level 6 was chosen by measurement on 91 MB of program files: 3.9 s and 36.7 MB, against 1.4 s and 40.3 MB at level 1 and 8.2 s and 36.6 MB at level 9; unpacking takes 0.3 s at every level. Where the DLL is missing, and in the 32-bit add-in, `DeflateEncoder` and `InflateDecoder` do the same in twinBASIC, about five times slower; the environment variable `UBE_NO_SYSTEM_ZLIB=1` makes the programs use them, which is how `tools/test-package.ps1` checks that each reads what the other wrote. (The Compression API's MSZIP is a different framing and cannot be used.) On 121 MB of program files (2026-12-16): build 4.7 s against 10.2 s without zip compatibility, install 1.2 s against 2.2 s, size 46.1 MB against 45.8 MB; with the twinBASIC Deflate it was 30 s and 7 s. Zip programs tried: .NET's `ZipFile`, Windows' `tar` (libarchive), Explorer's zip folder (with the file renamed to `.zip`) and WinRAR 7.20 (it calls the installer a self-extracting ZIP archive, and restores the exact times from the NTFS field), also with 8 KB after the archive as a signature would add. An archive of this kind holds at most 65535 files of less than 4 GB each (no Zip64); Compile refuses more.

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
- With `Remove Earlier Version=Yes` in Settings, the earlier version of the product is removed at this point, after the entry is written and before the log is: see [A new version over an old one](#a-new-version-over-an-old-one). The log is then not continued.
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

Not solved by the ID alone: a new version that installs to a different folder. The entry then points to the new folder's uninstaller, and what the old version left in the old folder stays there, unless the script installs where the old version is or the installer is set to remove it; both are described below.

**One ID is one product, and the engine cannot know better** (owner, 2026-12-03: "What if 2 different installers just happen to have the same ID."). Two installers with one Product ID are one product to Windows and to the installer. A product that was renamed between versions and a different product that was given the same ID, through a copied script, look exactly alike: the same key, another name. So nothing that follows from the ID may be destructive without the author having asked for it, and the author gets three things:

- **Studio asks at Save As** (owner: "When the user saves an existing installer as a new (different) file, Studio will ask and generate a new ID when needed."). A script that has an ID and a file, saved under another file name, is either the next version of the product or a copy that becomes a product of its own. `ScriptSettings.SaveAsMayStartNewProduct` says when to ask (an ID, a file, another path); `MainForm.SaveScript` asks "Is *new* still the same product as *old*?", and on No gives the new file an ID of its own before it is written. The undo history is the new file's from then on, so the scripts in it get the new ID as well: going back a step must not bring the other product's ID with it.
- **Removing the earlier version is an option, off unless the author turns it on** (owner: "It could be an option in Studio, that an installer will automatically remove and clean up any previous versions on install."). It happens only after a successful installation, and it only undoes what the earlier installer recorded.
- **The `INSTALLED` variables let a script check** what the ID found before it changes anything.

### A new version over an old one

**What is installed.** `ScriptRunner.Run` calls `InstalledProduct.DefineInstalledVariables` before the first line, after `ALL_USERS` is settled. It looks for the key `...\Uninstall\<Product ID>` among the entries of whom the installer starts for, then among the others (`HKEY_LOCAL_MACHINE` and `HKEY_CURRENT_USER`, read as `UninstallSetup` writes them), and sets `INSTALLED` (`Yes` or `No`), `INSTALLED_NAME` (`DisplayName`), `INSTALLED_VERSION` (`DisplayVersion`), `INSTALLED_DIR` (`InstallLocation`, no backslash at the end) and `INSTALLED_FOR` (`All Users` or `Current User`). An entry counts when it has a name. Without an ID or an entry, `INSTALLED` is `No` and the others are empty. Each of the five is set only when it has no value yet, so the command line wins as for any variable, and an installer that started itself again keeps what the first instance handed over (`Handover` writes every variable, these included, and needs no extra work). They are ordinary variables after that; the engine never reads them back. A test run reads the real entry: reading changes nothing.

**Removing the earlier version** (`EarlierVersion`, called by `UninstallSetup`). The setting is `Remove Earlier Version=Yes` (`ScriptSettings.RemovesEarlierVersion`), stored only when on and of use only with uninstall support. Compile warns when it is on in a script without a Product ID.

- *When.* In `UninstallSetup.WrittenUninstall`, when the script has ended without a rollback, the uninstaller is written and the entry is listed: the new installation is complete and its record is too. Never before. An installation that is cancelled or fails is rolled back and has not touched the earlier version.
- *What is the earlier version.* `EarlierInstallations` is called before the entry is written over: the entries with the script's ID under both roots, each with its install log, which is the file after `/U` in the entry's `UninstallString`, or `Install.log` in its `InstallLocation`. No ID, no entry, or a file that is not an install log: nothing is removed, without a word. It is also nothing when this run is not listed by the ID (an old `Register Uninstall` line gave another name).
- *What removing is.* The earlier log is read backwards and each record is undone with `Uninstaller.UndoRecord`, the routine uninstall uses, so with the same care and no other: a file by its uninstall rule, a directory only when empty, an earlier value given back only when the value still holds what was written. Nothing is touched that the earlier installer did not record.
- *What the new installation has made its own is not undone.* The record of the new installation is read first. A record of the earlier log is **dropped** when the new installation wrote the same thing afresh (the same file path, registry value, INI key, service, font, registered library, directory in PATH, all compared without regard to capitals), and an edit inside a file is dropped when the new installation wrote that whole file. It is **carried** into the new install log, ahead of the new records, when the new installation stands on what it made without a record of its own that removes it: a file the new installation only edited, or left as it was because of its `Replace` rule; a value it gave new data (its own `RegChanged` or `IniChanged` then leads back to the earlier record, which leads back to what was there before the product); a registry key it wrote into or below; a service it only updated; a directory in PATH that was there already; and a directory that is still there after the attempt to remove it. Uninstalling the new version then removes all of it. Everything else is **undone**.
- *The notes that make this possible.* A handler that finds its work done already writes nothing and records nothing, and the earlier record would look unused. So three places note it with `InstallLog.RecordUsed`, as `~Uses File|Service|Path ...`: a file kept by a `Replace` rule, a service that was only updated, a PATH that held the directory. The note is no change (`HasChanges` does not count it), and neither a rollback nor uninstall acts on it.
- *Afterwards.* The new `Install.log` holds the carried records and the new installation's, and is not a continuation of the earlier log. An earlier log in another folder is deleted before its records are undone, as uninstall does, and its uninstaller goes as one of its records. An entry under the other root is deleted by its records, and outright when the log did not record it.
- *Rights.* An earlier version that was installed for all users, or whose log says it needs administrator rights (`InstallLogNeedsAdministrator`), is left in place by an installer that lacks them (`LacksRightsToRemove`): nothing of it is removed, the installation finishes as without the option, and one warning says "The earlier version in *folder* was left in place, because removing it needs administrator rights." No restart for the rights is built for this.
- *Problems.* Removing can never fail the installation or roll it back: it runs after the point of no return, in a routine of its own whose error becomes a sentence of the same single warning.
- *A file in use* is left for Windows to delete at its next start (`DeleteAtRestart`, as in uninstall), and `RESTART` is set, so the installer offers the restart. Without administrator rights Windows refuses and the file stays. `FilesLeftReport` names the files of both kinds, for the uninstaller's closing message and for the installer's message about the earlier version (owner, 2026-12-04: "show a message that those files were left behind, and that they will be removed next time Windows is rebooted").
- *Test runs.* A simulation changes nothing outside its sandbox: it notes "The installer would now remove the earlier version in *folder*." and removes nothing. A preview has no record and finishes nothing.
- *With the option off* everything is as in 0.11.0: a log in the same folder is continued, and another folder is left alone.

Not solved: a version installed before the script had a Product ID is listed under its name and is not found. And the option removes whatever has the ID, a different product included; `tools\test-earlier.ps1` pins that behaviour.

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

## Languages

Owner's decisions, 2026-12-03 (quoted in `workplan.md`, L-01): the texts an installer shows are in external files that a user can exchange and edit; the files are in a folder `lang-packs` beside the programs; an English file is shipped and is as editable as the others; the programs keep English built in, for when no language is found and for any single text a file lacks; the chosen languages are compiled into the installer and can be changed while it runs "with a variable and/or a standard dialog"; matching the language of Windows is an option that is off until the author turns it on; twinBASIC's own language files were looked at for ideas and their layout is not copied. `docs/script-format.md`, [Languages](script-format.md#languages), specifies the file, the settings and the variables. This section says how it is built and why.

**One module owns the texts.** `SetupTexts` lists every text of Setup's own that an end user can see, each with a section, a name and its English, in one routine (`BuildTexts`). Nothing else in the engine or in `src/Dialogs` holds such a text: the interpreter, `UninstallSetup`, `Uninstaller`, the interactive host and its forms, and `SetupMain` all ask `SetupText(section, name)`. The reasons that actions raise when they fail stay English and are not in the list; the script format document says why. The built-in list is itself held as a `LanguagePack`, which is what makes the next two things cheap: the build writes the shipped `English.uil` from it (`UbeRunner english-pack`), and a pack can be compared with it (`SetupTexts.PackDifferences`, `UbeRunner check-pack`), which the language test does for every shipped pack.

**The language in use is one piece of state for the process**, in `SetupTexts`: the packs this run can use (`UseLanguages`) and the one in use (`SelectLanguage`). It is not a property of the interpreter because the forms and the host need it without knowing an interpreter, and the uninstaller has none. `ScriptRunner.Run` sets it from its `Languages` at the start of every run, so nothing is left over from a run before, and Studio clears it when a run ends: Studio's own windows are English.

**The variable is what counts**, as with `ALL_USERS`. `ScriptRunner.StartLanguage` gives `LANGUAGE` its value before the first line (`LanguagePacks.StartingLanguage`: a value it has, the language of Windows with the option, the default, the first), and `KeepLanguage` looks after every line whether it changed and calls `SetupTexts.FollowLanguage`, which selects the pack, writes the name back as the pack is named, sets `LANGUAGE_NAME`, and defines the author's texts. No action is needed to switch, so a `Set Variable`, a dialog control and the command line all work alike. `Handover` passes `LANGUAGE` on like every variable; the second instance finds it set and follows it.

**An installer without languages is untouched.** With no packs, `StartLanguage` and `KeepLanguage` do nothing: no `LANGUAGE`, no `LANGUAGE_NAME`, the built-in English throughout. This is not only caution. The shipped template *Dialog examples* uses a variable named `LANGUAGE` of its own for a drop-down list, and so may scripts started from it; defining the variable in every installer changed what such a list opened on (the interpreter test `dialog` caught it). `WINDOWS_LANGUAGE` is defined for every script, since a new standard variable of that name is unlikely to meet one in use.

**The language of Windows is read from a variable.** `WINDOWS_LANGUAGE` is set by `DefineStandardVariables` from `GetUserDefaultUILanguage`, and the match compares packs with the variable, not with Windows. So the command line can say what Windows is shown in, which lets a test, or an author, try the option on any machine.

**The author's texts are variables whose value is expanded when read.** A text such as `Welcome to %APPTITLE%` must show the title also when `APPTITLE` is set after the language was chosen. `ScriptVariables.Expand` replaces each reference once and does not look at what it put in, which is right for ordinary variables: a path with a percent sign in it stays as it is. So a variable set from a pack is marked (`SetText`), and reading a marked variable expands its value first, at most eight levels deep. `Set Variable` on the same name removes the mark. Everything that reads variables goes through `GetValue` or `Expand`, so dialogs, conditions and the state file needed no change; the state file and the copies a dialog works on hold the expanded text, which the next language switch replaces anyway.

**Packs are merged when they are read, and travel as text.** `LanguagePacks.LoadLanguage` reads the program's pack and lays the script's own over it (`LanguagePack.LayOver`), a whole text at a time. Compile (`ScriptCompiler.CheckLanguages`) loads the chosen languages, reports a missing or unreadable one as an error, and hands them on twice: as `Languages`, which a test run gives to the interpreter, and as `PackedLanguageTexts`, one text that `WritePackage` stores as resource 3. Setup unpacks that text when it starts. The text is the `.uil` format again with a `pack: <name>` line before each language, so there is one parser and the resource can be read by eye. The console runner's `run` loads the same way without compiling.

**The uninstaller's language.** `WriteBareStub` removes the script and leaves the other resources, so `Uninstall.exe` has the installer's packs without anything being done for it. Which of them to speak is one record in the install log, `Language <name>`, written by `UninstallSetup.WrittenUninstall` beside the title when the installation ended in one of the installer's languages. `Uninstaller.RunUninstall` reads it (`InstallLogLanguage`) before it asks its question, and `SetupMain` reads it before the consent prompt can be declined. An uninstaller written by a run from Studio or the console runner is a copy of the plain stub; `DiskPayload.WriteUninstaller` adds the languages of the run to it (`SetupPackage.AddLanguagesTo`), so a run from Studio leaves the same uninstaller a compiled installer would. `EarlierVersion` drops the record with the log it was in.

**Select Language is an action like any other**: one catalog entry, one handler (`ActionsUserInterface.DoSelectLanguage`), no new form and no new host method. The handler builds a Custom Dialog line in memory and shows it through `ScriptRunner.ShowCustomDialog`, the routine every dialog goes through, which was made public and now returns how the dialog was closed. So the real window, the silent host, the console runner, the wizard's Back and Cancel, and the answers handed over at a restart for rights all work without a line written for them. The list is a Drop-down List on `LANGUAGE_NAME`, which holds the name the language in use calls itself and is therefore what the list opens on; the handler turns the name chosen back into a language and sets `LANGUAGE`.

**Studio.** The Languages tab lists `LanguagePacks.AvailableLanguages` for the script's folder, with what each pack calls itself, and a tick for each chosen one. The list is a plain list box with the tick in the row's text, toggled by a double-click, the space bar or a button: a check-box list style is a property value that is used nowhere in this project and could not be tried without opening the window. The default language is always stored with the languages, because the list is in alphabetical order and its first entry is not anybody's choice; it starts as English when English is ticked (owner: "English is always the first default").

Not solved: the buttons of Windows' message boxes are in the language of Windows (owner: "It is what it is."), so a German installer on an English Windows asks its German question above Yes and No. A script that has languages and also uses `LANGUAGE` for a list of its own, as the *Dialog examples* template does, will switch languages with that list, to English when the list's values are not names of packs.

## Not yet designed

- **The dialog designer, Wizard Loop, the progress bar, and templates.** Designed in [dialogs-design.md](dialogs-design.md) and built in the steps listed there. The dialog model and the renderer exist: `DialogControls` defines the control types and their rules, and `DialogForm` in `src/Dialogs` shows a dialog.
- **Expressions, Include Script, compiler variables, Call DLL Function.** Scheduled individually in the work plan.
