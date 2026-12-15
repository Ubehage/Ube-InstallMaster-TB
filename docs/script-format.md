# Script format (`.uis`)

A script is a UTF-8 text file. It follows the shape of Wise `.wse` files so that scripts are readable, diff well, and can be written by hand when needed. Field names are spelled out; there are no packed `Flags` bit strings.

```
Document Type: UIS
item: Remark
  Text=Demo installer
end
item: Set Variable
  Variable=MAINDIR
  Value=%PROGRAM_FILES%\Demo
end
item: If Statement
  Variable=MAINDIR
  Comparison=Contains
  Value=Demo
end
item: Display Message
  Title=Demo
  Text=Installing to %MAINDIR%
  Text=This is the second line of the message.
end
item: End Statement
end
```

## Rules

- The first line is `Document Type: UIS`.
- `item: <Action name>` starts a script line and `end` finishes it. Script lines run in file order.
- Each field is `Key=Value`, indented by two spaces. The value is everything after the first `=`, taken literally. There is no quoting or escaping.
- A key may repeat. Repeated keys of a multi-line text field are its lines in order.
- A field that is absent has its default value. Studio does not write fields that hold their default.
- Yes/no fields hold `Yes` or `No`.
- A `Custom Dialog` item also holds its controls. `control: <Type>` starts one and `end` finishes it, inside the item. A control's fields are indented by four spaces.
- Blank lines between items are ignored. Unknown actions and unknown keys are kept when the file is saved, and reported by Compile.

## Variables

A variable is written in two ways, and the two are never mixed.

Variable names are written in capitals, so that they stand out from the text around them. The interpreter does not mind how a name is written, but Studio puts every name in capitals: in a field that names a variable, in each `%name%` of a text, and in an expression, whether typed in a dialog or found in a script that is opened. A pair of percent signs with anything but a name between them is left alone, and so are label names and text inside quotes in an expression.

- **Naming a variable.** A field that says which variable to set or test holds the bare name: `APP_DIR`. Names are letters, digits, and underscores, with no spaces and no percent signs, and are not case-sensitive. Studio's dialogs and Compile reject anything else.
- **Using a variable.** Anywhere in any text field, `%APP_DIR%` is replaced by the variable's value when the action runs. A reference to a variable that has not been set is left unchanged, as in Wise. `%%` produces one `%`.

Fields that hold a fixed choice, the `Source` of `Install File(s)`, the `Picture` of `Custom Dialog`, and the `File` of `Include Script` are not text fields: a choice is one of a list, and a source file, picture or included script is read when the script is compiled, before any script variable exists. The last three may contain [compiler variables](#settings), which do exist then.

An action that can end in more than one way stores which way in a variable the author names. `Display Message` stores the button chosen, `Check If File/Dir Exists` stores `Yes` or `No`, and `Execute Program` stores the exit code. These variables are optional.

Setup defines these before the first line runs:

| Variable | Value |
| --- | --- |
| `WIN`, `SYS`, `SYS32` | The Windows directory and its system directory. |
| `TEMP` | The user's temporary directory. |
| `PROGRAM_FILES`, `COMMON` | Program Files and its Common Files directory. |
| `APPDATA`, `LOCALAPPDATA` | The user's roaming and local application data directories. |
| `DESKTOP`, `STARTMENU`, `PROGRAMS` | The user's Desktop, Start menu, and Start menu Programs directories. |
| `COMMON_DESKTOP`, `COMMON_STARTMENU`, `COMMON_PROGRAMS` | The same three for all users of the computer. Writing to them needs administrator rights. |
| `APP_DESKTOP`, `APP_STARTMENU`, `APP_PROGRAMS` | The same three for whomever the installer installs for: those of all users while `ALL_USERS` is `Yes`, the user's own while it is `No`. They follow the variable when it changes. |
| `ALL_USERS` | `Yes` or `No`: whether the program is installed for all users or for the current user. See [All users or the current user](#all-users-or-the-current-user). |
| `RESTARTED` | `No`. `Yes` in an installer that started itself again for administrator rights. |
| `INSTALLED` | `Yes` when the product is on the computer already, found by the script's `Product ID`; `No` when it is not, or the script has no ID. See [A new version over an old one](#a-new-version-over-an-old-one). |
| `INSTALLED_NAME`, `INSTALLED_VERSION`, `INSTALLED_DIR`, `INSTALLED_FOR` | Of the installed product: the name and the version it is listed under, the folder it is in, and `All Users` or `Current User`. Empty when `INSTALLED` is `No`. |
| `LANGUAGE`, `LANGUAGE_NAME` | In an installer that carries languages: the name of the one in use, as its pack's file is named (`German`), and what that language calls itself (`Deutsch`). Giving `LANGUAGE` another value switches the language. An installer without languages sets neither. See [Languages](#languages). |
| `WINDOWS_LANGUAGE` | The display language of Windows, as Windows names it: `en-US`, `da-DK`. |
| `INST` | The directory containing the running Setup executable. |
| `CMDLINE` | Setup's command-line arguments. |
| `CRLF` | A line break. |
| `RESTART` | `0`. See [Restarting Windows](#restarting-windows). |

After these, Setup sets a variable for every command-line argument written `NAME=value`: `Setup.exe MAINDIR="C:\My App" MODE=server /S`. Quotes group words and are taken off. An argument whose left side is not a variable name is ignored. Such a variable is set before the first line runs, so a `Set Variable` in the script replaces it; to give a default that the command line can change, set the variable only when it is still empty:

```
If MAINDIR Equals "" then
   Set Variable MAINDIR to %PROGRAM_FILES%\My App
End
```

An installer that starts itself again for administrator rights passes its command line on.

Paths have no trailing backslash.

## Settings

A script file may hold a `settings` block between its first line and its first item. Studio edits it in the Settings window (the gear near the end of the toolbar). A script that sets nothing has no block.

```
Document Type: UIS
settings
  Product Name=Demo
  Company=Example Works
  Version=2.1
  Compiler Variable=EDITION=Pro
end
item: Remark
...
```

**Installer details.** `Product Name`, `Company`, `Description`, `Version`, and `Copyright` are written into the installer as its version information, which Windows shows in the file's properties. The consent prompt shows the product name only for an installer that is signed; for an unsigned one it shows the file's name and "Unknown publisher", whatever the details say. `Installer File` names the file Compile writes, such as `MyApp-Setup` or `out\MyApp-%VERSION%.exe`: a name or a path relative to the script, with `.exe` added when it is missing, and compiler variables allowed. Without it the installer is named after the script. `Icon` names an `.ico` file, relative to the script, that becomes the installer's icon in place of Setup's own; it may contain compiler variables, and the file's name is not carried into the installer. A version is one to four numbers from 0 to 65535 with full stops between them. Without a description the product name is used. An installer whose script gives none of the five keeps the details of the Setup program. The uninstaller written by `Register Uninstall` carries the same details.

**Administrator rights.** `Administrator Rights=No` builds an installer that does not ask for them; see [Administrator rights](#administrator-rights). Without the field the installer asks.

**Install For.** `Install For=Current User` builds an installer for the user who runs it, and `Install For=All Users` one for all users of the computer, which asks for administrator rights when it starts whatever `Administrator Rights` says. Without the field the installer is for all users, with one exception: a script with `Administrator Rights=No` is then for the current user, so that a script written before this field existed keeps an installer that does not ask. Studio writes `All Users` only where it is needed, beside `Administrator Rights=No`. The field is where the variable `ALL_USERS` starts; see [All users or the current user](#all-users-or-the-current-user).

**Uninstall.** An installer sets up uninstall by itself when an installation finishes; see [Uninstall](#uninstall). These fields say how:

| Field | Meaning |
| --- | --- |
| `Uninstall Support` | `No` builds an installer that throws its record away when it finishes: no uninstaller, no install log, nothing listed. Without the field the installer has uninstall support. An installation that ends early is rolled back either way. |
| `Uninstall Name`, `Uninstall Publisher`, `Uninstall Version` | How the program is listed under Installed apps. Each falls back on `Product Name`, `Company`, and `Version` when it is absent. When there is no name at all, the last part of the uninstall folder is used. |
| `Uninstall Folder` | The folder that receives `Uninstall.exe` and `Install.log`. `%MAINDIR%` when absent. |
| `Product ID` | What makes the product the same product from one version to the next, whatever it is called: a GUID in braces, such as `{3F2504E0-4F89-41D3-9A0C-0305E82C3301}`. It is the name of the entry's registry key under `...\CurrentVersion\Uninstall`, so installing a later version, under any name, writes to the same entry and replaces its name, publisher, version and uninstaller path. Without the field, the key is named by the name the program is listed under, with any backslash or slash taken out. |
| `Remove Earlier Version` | `Yes` builds an installer that removes the earlier version of the product once the new one is installed; see [A new version over an old one](#a-new-version-over-an-old-one). Without the field nothing is removed. It needs uninstall support and a `Product ID`; Compile warns when the ID is missing. |

The four texts may contain script variables, which are replaced when the installation finishes, so the folder can be the one the user chose. Studio puts their variable names in capitals like any other.

Whether the entry is written for all users (`HKEY_LOCAL_MACHINE`) or for the current user is what the variable `ALL_USERS` says when the installation finishes. The field `Uninstall Scope`, which existed for a day while 0.11 was being built and was never released, is no longer read.

Studio makes the Product ID: a script with uninstall support that has none gets one when Compile is pressed, before the script is saved and built, and when the Settings window is opened and closed with OK. Compile is when an installer comes to exist, so no installer built by Studio is without an ID; Settings makes one so that the box the author looks at is not empty. The ID is not shown to end users, and Studio does not let it be typed, only replaced by a new one (**New ID**, for a script that was copied to become a different product). A script started from a template gets an ID of its own: templates carry none, and Studio takes out one that it finds. The console runner never changes a script file, so a script it builds has an ID only when its file holds one. An ID written by hand may be any text; backslashes and slashes are taken out.

A script that has an ID and a file, saved under another file name with **Save As**, may be a new version of the same product or a copy that becomes a product of its own, and only the author knows which. Studio asks: "Is *new file* still the same product as *old file*?" **Yes** keeps the ID, **No** gives the new file an ID of its own, and **Cancel** does not save. A first save, a save over the same file, and a script without an ID are not asked about.

**Languages.** Three fields say which languages the installer carries besides its built-in English; see [Languages](#languages).

| Field | Meaning |
| --- | --- |
| `Languages` | The names of the language packs, with commas between them: `Languages=English,German,Danish`. A name is the name of the pack's file without `.uil`. Without the field the installer is in English, has no `LANGUAGE` variable, and behaves as installers did before 0.12. |
| `Default Language` | The language an installation starts in. It must be one of `Languages`. Without the field it is the first of them. Studio always writes it, and chooses English when English is among the languages, until the author chooses another. |
| `Match Windows Language` | `Yes` makes an installation start in the language of Windows when one of `Languages` is that language. Without the field it does not. |

**Look.** `Look=Light` or `Look=Dark` makes every window of the installer, and of the uninstaller it sets up, light or dark whatever Windows is set to. Without the field (Studio's **Follow Windows**) they are light or dark as the user who runs the installer has set Windows. The install log records the choice (`Look`, below), so that the uninstaller looks the same. Dark needs Windows 10 version 1903 or later; on an earlier Windows, and while high contrast is on, the windows keep the colours Windows gives them. A run from Studio (Run, Simulate, Preview) shows its windows in the script's look; Studio's own window keeps its look.

The windows are the installer's dialogs, the progress window, the text prompt, and its message boxes: a dark message box is a Windows message box with its colours changed as it opens. The dialogs for choosing a folder or a file are Windows' own and look as Windows draws them. In a dark window a Check Box or Radio Button is drawn without the Windows theme, as before themes, because the dark theme would draw its text too dark to read.

**Zip Compatible.** `Zip Compatible=Yes` builds an installer whose files are a zip archive, which zip programs open as a self-extracting archive (1.3.0). Each file is named in it after where the first line that installs it puts it, with the `%` of variables taken out (`MAINDIR/bin/App.exe`), and a dialog's picture is in `Dialog pictures`. Such an installer holds at most 65535 files of less than 4 GB each. Without the field the files are packed in Setup's own format; see `docs/design.md`, Package.

**Compiler variables.** Each `Compiler Variable` field is `NAME=value`. A compiler variable has its value when the installer is built. That lets it do two things a script variable cannot:

- `Compiler Variable If` keeps or leaves out the lines up to its `Compiler Variable Else` or `Compiler Variable End`. Lines that are left out are not in the installer at all, and neither are the files they would have installed. A normal `If` ships both branches and chooses on the user's machine.
- A source file, a picture, or an included script may be named with one: `Source=build\%CONFIG%\app.exe`.

While the script runs, a compiler variable is an ordinary variable that starts with its value, so `%EDITION%` works in every text field. A script that needs none of this can ignore compiler variables entirely; ordinary variables do everything else.

The console runner's `build` takes `NAME=value` after the output file, which replaces or adds a compiler variable for that build only: one script, several installers.

**A script imported from a twinBASIC project** (Studio's Import, `UbeStudio /import <project.twinproj>`, or `UbeRunner import <project.twinproj> <script.uis> [--template=<script.uis>] [--arch=win32|win64]`) is an ordinary script. Its Settings carry the project's name, publisher, description, copyright and version, and the compiler variable `TB_PROJECT` holds the project's folder; the sources of its `Install File(s)` lines start with `%TB_PROJECT%`, so a project that moves needs one change. What the import could not settle is in `Remark` lines that start with `Check:`. Without `--arch`, the import takes the newest build of the program there is, and win64 when there is none. Projects that build a package or a type library are refused. See `docs/design.md`, twinBASIC projects.

## Blocks

`If Statement` and `While Statement` open a block. `ElseIf Statement` and `Else Statement` divide an `If` block. `End Statement` closes the innermost block. Some actions can open a block when asked to, exactly as an `If` would: `Display Message` with `Start Block=Yes` (the block runs when the user chooses Yes or OK) and `Check If File/Dir Exists` with `Action=Start Block`.

### Labels and jumps

`Label` marks a place in the script, and `Jump To` continues the script at the line after a label. The label may be above or below the jump. Label names follow the rule for variable names and are not case-sensitive. Compile reports a label name used twice and a jump to a label that does not exist.

A jump may go into or out of any block. Blocks are found by their place in the script, so after a jump into the middle of an `If` block the rest of that branch runs and the script goes on after the block's `End`, and a jump out of a `While` block simply leaves the loop.

### Comparisons

`Equals`, `Not Equal`, `Equals (Ignore Case)`, `Not Equal (Ignore Case)`, `Contains`, `Does Not Contain`, `Greater Than`, `Greater Than or Equal`, `Less Than`, `Less Than or Equal`.

The four ordering comparisons compare as numbers when both sides are numbers, and as text otherwise. `Contains` and `Does Not Contain` ignore case.

`Expression True` is the eleventh comparison. It ignores `Variable` and runs the block when the expression in `Value` is true.

### Expressions

An expression is used in `Value` by `If`, `ElseIf`, and `While` with `Comparison=Expression True`, and by `Set Variable` with `Operation=Evaluate Expression`.

```
COUNT + 1
"Version " & MAJOR & "." & MINOR
Len(NAME) > 8 And TYPE = "A"
UCase(Left(%MAINDIR%, 1))
```

- **Values.** Numbers, text in double quotes (write `""` for a quote inside it), and variables. A variable is written by name or as `%NAME%`; either way its value is used exactly as it is, whatever characters it contains. A variable that was never set is empty.
- **Arithmetic.** `+`, `-`, `*`, `/`, and a leading `-`. Both sides must be numbers. Numbers use a full stop as the decimal separator.
- **Joining text.** `&`.
- **Comparisons.** `=`, `<>`, `<`, `>`, `<=`, `>=`. They give `1` or `0`, and compare as numbers when both sides are numbers, otherwise as text without regard to case.
- **Logic.** `Not`, `And`, `Or`, binding in that order. A value is false when it is empty or zero.
- **Brackets** group. Without them, `*` and `/` bind tighter than `+` and `-`, then `&`, then comparisons, then logic.
- **Functions.** `Len(text)`, `Left(text, count)`, `Right(text, count)`, `Mid(text, start)` or `Mid(text, start, count)`, `Instr(text, find)`, `Before(text, find)`, `After(text, find)`, `Replace(text, find, with)`, `UCase(text)`, `LCase(text)`, `Trim(text)`, `LTrim(text)`, `RTrim(text)`. Positions count from 1. Searching ignores case. Names may end in `$`, as in `Left$`.

An expression that cannot be evaluated stops the script with a message that says what is wrong and where.

This is the one place where `%NAME%` is not replaced before the action runs. The evaluator reads the variable itself, so a value such as `C:\Program Files` cannot be mistaken for part of the expression.

## Actions

The left side of an `If`, `ElseIf`, or `While` is the *name* of a variable. Fields named `Variable`, `Variable1`, `Variable2`, and `Exit Code Variable` hold a bare variable name.

### Flow

| Action | Fields |
| --- | --- |
| Remark | `Text` |
| If Statement | `Variable`, `Comparison` (default `Equals`), `Value` |
| ElseIf Statement | `Variable`, `Comparison`, `Value` |
| Else Statement | none |
| End Statement | none |
| While Statement | `Variable`, `Comparison`, `Value` |
| Label | `Name` |
| Jump To | `Label` |
| Exit Installation | `Exit Code` (default `0`), `Undo Changes` (`If Exit Code Is Not 0`, `Always`, `Never`): whether what the script has changed so far is undone. See [Ending early](#ending-early-rollback). |
| Include Script | `File` (another script, relative to this one). See below. |
| Compiler Variable If | `Variable` (a compiler variable), `Comparison`, `Value`. See [Settings](#settings) and below. |
| Compiler Variable Else | none |
| Compiler Variable End | none |
| Halt Compilation | `Text`. Stops Compile with this message; it may contain compiler variables. |
| Pause | `Milliseconds` |

#### Compiler blocks

`Compiler Variable If` compares exactly as `If Statement` does, including `Expression True`, but knows only compiler variables: any other name is empty. Compiler blocks may be nested, and may hold any lines, including whole `If` blocks; a compiler block and a normal block must not cross. `Halt Compilation` inside a compiler block refuses a build that should not be made, and does nothing in a block that is left out.

Compiler lines are settled before anything else, also for a test run in Studio, so the interpreter never meets one. Errors keep the line numbers of the script as it is written.

#### Include Script

The lines of the named script take the place of the `Include Script` line, as if they had been written there. This happens when the script is compiled or test-run, so the installer carries one script and never looks for the file. An included script may include others, sixteen deep; one that includes itself is an error.

Everything is shared with the including script: variables, labels (a `Jump To` may cross from one into the other), and blocks, though a block is best opened and closed in the same file. A source file or picture that an included line names is looked for beside the included script, not beside the main one, so a script and its files can be kept together and included from anywhere.

An error in an included line is reported at the `Include Script` line of the main script, with the file and line where it is written: `Line 5: In common.uis, line 2: ...`. Stepping through a run in Studio stays on the `Include Script` line while its lines run.

### Variables and information

| Action | Fields |
| --- | --- |
| Set Variable | `Variable`, `Value`, `Operation` (`None`, `Increment`, `Decrement`, `Uppercase`, `Lowercase`, `Remove File Name`, `Evaluate Expression`), `Append` (yes/no). `Increment` and `Decrement` add or subtract `Value`, or 1 when `Value` is empty. |
| Get Environment Variable | `Variable`, `Name`, `Default` |
| Get Registry Key Value | `Variable`, `Root`, `Key`, `Value Name`, `Default`. Reads a value of any type `Edit Registry` writes, as the text that action takes: the strings of a Multi-String with a line break between them, a DWORD or QWORD as a number without a sign, Binary as hex such as `4D 5A 90`. |
| Read INI Value | `Variable`, `File`, `Section`, `Key`, `Default` |
| Get Temporary Filename | `Variable`. Sets a file name that does not exist in `%TEMP%`. |
| Parse String | `Source`, `Pattern`, `Variable1`, `Variable2`, `Split At` (`First`, `Last`), `Trim` (yes/no). Text before the pattern goes to `Variable1` and the rest to `Variable2`. Without a match, `Variable1` receives the whole source. |
| Get System Information | `Variable`, `Information`, `Path`. `Information` is one of: `Current Date/Time`, `Windows Version` (as `10.0.26100`), `Physical Memory (MB)`, `Computer Name`, `User Name`, `Installer Path`; for the file `Path` names: `File Date/Time Modified`, `File Version`, `File Size` (bytes); for the drive `Path` is on: `Drive Type` (`Fixed`, `Removable`, `Network`, `CD-ROM`, `RAM Disk`, `Unknown`), `Free Disk Space (KB)`, `Volume Label`, `Volume Serial Number`. Dates are written `yyyy-mm-dd hh:nn:ss`. A file that does not exist gives an empty value. |
| Check Disk Space | `Path` (anywhere on the drive), `Required` (kilobytes), `Variable` (optional; receives `Yes` when there is room, `No` when not), `Action` when there is too little (`Start Block`, `Display Message`, `Abort Installation`, `Continue`), `Title`, `Text`. |
| Check Configuration | `Requirement` (`Administrator Rights`, `Windows Version At Least`, `Windows Server`, `Physical Memory At Least (MB)`, `Screen Width At Least`, `Screen Height At Least`), `Value` (a version such as `10.0.22000`, megabytes, or pixels; needed by the requirements that say At Least), `Test` (`Is Not Met`, `Is Met`), `Variable` (optional; receives `Yes` when the test holds, `No` when not), `Action` when the test holds (`Start Block`, `Display Message`, `Abort Installation`, `Continue`), `Title`, `Text`. Windows 11 is version `10.0.22000` and later. Wise's tests for graphics, sound, processor type and paging are not carried over. |
| Check In-use File | `Path`, `Variable` (receives `In Use`, `Available`, or `Missing`). A file is in use when another program has it open, or when it is a program that is running. |
| Search for File | `Variable`, `Name` (may contain `*` and `?`), `Search In` (directories separated by `;`; empty for every hard drive), `Depth` (levels of subdirectories to enter; `0` for all), `Default` (the value when nothing is found), `Directory Only` (yes/no; store the directory without the file name). Stores the first file found. Links to other directories are not followed. |
| Find File in Path | `Variable`, `Name`, `Directories` (separated by `;`; empty for those of the `PATH` environment variable), `Default`, `Directory Only`. Looks in each directory, not below it. |
| Check If File/Dir Exists | `Path`, `Test` (`File Exists`, `File Does Not Exist`, `Directory Exists`, `Directory Does Not Exist`), `Variable` (optional; receives `Yes` when the test holds and `No` when it does not), `Action` (`Start Block`, `Display Message`, `Abort Installation`), `Title`, `Text` |

### Files

| Action | Fields |
| --- | --- |
| Install File(s) | `Source` (a file or pattern on the author's machine, relative to the script), `Destination`, `Include Subdirectories` (yes/no), `Replace` (see below), `Size`, `Force Locked Files` (yes/no), `Replace At Restart` (yes/no, default yes), `On Uninstall` (`Remove`, `Keep If Changed`, `Keep`), `Progress Bar` (`Default`, `Off`). Compile stores the files in `Setup.exe`. |
| Copy Local File(s) | `Source` (a full path or pattern on the target machine), `Destination`, `Include Subdirectories`, `Replace`, `Size`, `Force Locked Files`, `Replace At Restart`, `On Uninstall`, `Progress Bar`. Copies files that are already on the target machine. |
| Create Directory | `Path`, `Undo On Uninstall` (yes/no, default yes; see [Uninstall](#uninstall)). Creates missing parent directories. Like every path a file action writes to, deletes or renames, it must be a full path; a line whose path is not, as when a variable in it was never set, stops the script. |
| Delete File(s) | `Path`. The file name may contain `*` and `?`. |
| Delete Directory | `Path`, `Only If Empty` (yes/no), `Variable` (optional; receives `Deleted`, `Not Empty`, or `Missing`). Deletes the directory with everything in it. With `Only If Empty` a directory that holds anything is left alone. The root of a drive or of a network share is refused, and so is a pattern. Something in the directory that is in use stops the script; what could be deleted before it is gone by then. |
| Rename File/Directory | `Path`, `New Name` |
| Edit INI File | `Operation` (`Set Value`, `Delete Key`, `Delete Section`), `File` (a full path), `Section`, `Key` (not needed to delete a section), `Value`, `Undo On Uninstall` (yes/no, default yes). Deleting from a file that does not exist does nothing and creates no file. |
| Read/Write Binary File | `File`, `Operation` (`Read`, `Write`), `Offset` (bytes from the start, default `0`), `Format` (`Hex`, `Text (ANSI)`, `Text (UTF-8)`, `Text (UTF-16)`), `Length` (reading: the most bytes to read; `0` for the rest of the file), `Variable` (reading: receives the bytes), `Data` (writing: the bytes), `Null Terminated` (yes/no), `Undo On Uninstall` (yes/no, default yes). See below. |
| Set File Attributes | `Path` (a file, or a pattern with `*` and `?`), `Read Only`, `Hidden`, `System`, `Archive` (yes/no each), `Include Subdirectories`. Each file gets exactly the attributes set to yes; the others are cleared. |
| Read/Update Text File | `File`, `Variable`, `Operation` (`Read Lines`, `Update Lines`), `Undo On Uninstall` (yes/no, default yes). Opens a block, closed by `End Statement`. See below. |
| Insert Line Into Text File | `File`, `Text` (the line), `Search Text`, `Match` (`Line Begins With`, `Line Contains`, `Line Ends With`), `Insert` (`Before`, `After`, `Replace`), `Line Number`, `Ignore White Space`, `Case Sensitive`, `Make Backup` (yes/no each), `Variable` (optional; receives `Yes` when a line matched, `No` when not), `Undo On Uninstall` (yes/no, default yes). See below. |

`Install File(s)` and `Copy Local File(s)` read their source and destination in one of two ways.

- **One file.** `Source=app.exe`, `Destination=%MAINDIR%\app.exe`. The destination names the installed file, so a file can be renamed as it is installed.
- **A pattern.** When the file name in the source contains `*` or `?`, such as `data\*.txt` or `data\*.*`, the destination names the directory that receives the matching files. With `Include Subdirectories=Yes`, matching files in every directory below the pattern's directory are included, and that part of the tree is rebuilt below the destination. Directories that contain no matching file are not created.

For `Install File(s)`, a pattern that matches no file is a compile error; for `Copy Local File(s)` it copies nothing.

#### Replacing a file that is already there

`Replace` says what happens when the destination already holds a file. It is applied to each file separately. A file that is not there yet is always installed.

| `Replace` | The existing file is replaced |
| --- | --- |
| `Always` | every time. This is the default. |
| `Never` | never. |
| `If Existing Is Older` | when its version number is lower than the new file's. |
| `If Existing Is Newer` | when its version number is higher than the new file's. |
| `If Version Differs` | when its version number is lower or higher. |
| `If Existing Date Is Older` | when it was last changed before the new file was. |
| `If Existing Date Is Newer` | when it was last changed after the new file was. |
| `If Date Differs` | when it was last changed at another time, earlier or later. |
| `If Existing Is Smaller Than` | when it has fewer bytes than `Size`. |
| `If Existing Is Larger Than` | when it has more bytes than `Size`. |
| `If Existing Size Equals` | when it has exactly `Size` bytes. |

The version number is the file version Windows keeps in a program file, such as `2.1.0.37`. A file without one counts as `0.0.0.0`, so two text files never differ in version. `Size` is a number of bytes and may contain variables; the size rules need it, and Compile reports a size rule without one.

The date is the time a file was last changed, compared to the second. An installed file keeps the date it had on the author's machine when the installer was compiled, and a copied file the date of its source, so the date rules compare the files themselves and not the moment of installation.

#### A file that is in use

A file that a running program has open cannot be overwritten. Two fields say what to do then.

- **`Replace At Restart`**, on unless turned off. The new file is written beside the old one as `name.new-1`, and Windows is asked to put it in place when it next starts. Windows takes that request only from an administrator. An installer without the rights moves the file in use aside instead, as `Force Locked Files` does, and writes the new one at once.
- **`Force Locked Files`**, off unless turned on. The file in use is renamed to `name.old-1`, which Windows allows for most running programs, and the new file is written at once. The program that is running keeps using the old file until it is closed. The old file is deleted at the next restart when the installer has administrator rights, and otherwise by the uninstaller. When both fields are on, this is tried first.

Either way the installer sets `RESTART` to `1`. With both fields off, a file in use makes the line fail.

#### Read/Update Text File

The block runs once for each line of the file, with the line in `Variable`. A file that does not exist, or is empty, has no lines, and its block is passed over.

With `Update Lines`, whatever the variable holds when the block reaches its `End Statement` is written back as that line, and the file is saved after the last line. It keeps its encoding and line ends, as described for `Insert Line Into Text File`. Each line the block really changed is recorded in the install log with the text it had, and uninstall gives it that text back; see [Uninstall](#uninstall).

```
Update Lines of %MAINDIR%\settings.cfg into LINE loop
   If Left(LINE, 5) = "port=" then
      Set Variable LINE to port=%PORT%
   End
End
```

The file is read when the loop starts, so lines added to it inside the block are not visited. Leave the loop through its `End Statement`: a loop left with `Jump To` is not saved, and carries on where it was if the script comes back to it.

In a preview the lines are read as usual and only the saving is skipped.

#### Read/Write Binary File

Reads the bytes at a place in a file into a variable, or writes bytes over the ones that are there. `Format` says how the script names the bytes:

- `Hex`: two digits a byte, such as `4D 5A 90 00`. Spaces and commas between bytes are allowed and not needed. Reading gives capitals with a space between bytes.
- `Text (ANSI)`, `Text (UTF-8)`, `Text (UTF-16)`: the bytes are text in that encoding. With `Null Terminated`, text that is read ends at the first null, and text that is written is followed by one.

Reading past the end of the file gives fewer bytes, or none; a file that does not exist stops the script. At most 16 MB can be read into a variable. Writing replaces as many bytes as it writes and never moves the rest of the file; it makes the file longer when it must, filling a gap before the offset with nulls, and creates a file that is not there.

```
Read Binary File %MAINDIR%\app.exe at 0 into MAGIC        (Length=2: "4D 5A" for a Windows program)
Write Binary File %MAINDIR%\data.bin at 128               (Data=01 00 00 00)
```

Reading happens in every kind of run. In a preview the writing is skipped, and in a simulation it goes to the sandbox.

A file a write creates is recorded in the install log and removed by uninstall. A write into a file that was already there is recorded with the bytes written and the bytes that were there, and uninstall puts the old ones back; see [Uninstall](#uninstall). A write of more than 64 KB (65536 bytes) in one line is not recorded, and so not undone.

It differs from Wise, which reads and writes text only, in the hex format and the choice of encoding.

#### Insert Line Into Text File

With `Search Text`, the first line that matches decides where the new line goes: before it, after it, or in its place. When no line matches, or there is no `Search Text`, the new line goes before line `Line Number`, counted from 1, or at the end when that is `0` or past the end. A file that does not exist is created, with the directories above it.

`Ignore White Space` leaves the spaces and tabs at the two ends of each line, and of the search text, out of the comparison. The comparison ignores capitals unless `Case Sensitive` is on. `Make Backup` keeps the file as it was under the same name with `.bak` added.

The file keeps its encoding and its line ends. UTF-16 and UTF-8 are recognised by their byte order mark, UTF-8 without one by being valid UTF-8, and any other file is read and written in the computer's own code page. A new file is UTF-8 with Windows line ends.

Wise's field for commenting out the matched line is left out: `Insert=Replace` with the commented line as `Text` does the same. A file this action creates is recorded in the install log and removed by uninstall, and so is the `.bak` copy. A line put into a file that was already there is recorded, and uninstall takes it out again, or with `Insert=Replace` gives the line its old text back; see [Uninstall](#uninstall).

### Restarting Windows

The variable `RESTART` says whether Windows must be restarted to finish. It is `0` when a script starts. The installer sets it to `1` when it replaces a file that is in use, and a script may set it itself with `Set Variable`, to `1` to ask for a restart or back to `0` to prevent one.

When the script ends without an error and `RESTART` holds anything but `0` or nothing, Setup asks the user whether to restart now or later. Setup's exit code is then `3010` when the script itself ended with `0`, the number Windows Installer uses for "restart needed". In silent mode nothing is asked and nothing restarts; the exit code tells whoever started Setup. In a test run the need for a restart is listed in Messages and nothing is asked.

The uninstaller does the same. A file it cannot delete because it is in use is left for Windows to delete at the next start, together with a directory that only such files keep from being empty. The message that ends the uninstall lists those files and says that Windows removes them at the next restart, and the user is then asked about restarting. Windows takes that request only from an administrator. Without the rights the file stays; the message lists it and says that it is the user's to delete, and no restart is asked for.

### System

| Action | Fields |
| --- | --- |
| Edit Registry | `Operation` (`Set Value`, `Create Key`, `Delete Value`, `Delete Key`), `Root` (`HKEY_CURRENT_USER`, `HKEY_LOCAL_MACHINE`, `HKEY_CLASSES_ROOT`, `HKEY_USERS`), `Key`, `Value Name`, `Data`, `Type` (`String`, `Expandable String`, `Multi-String`, `DWORD`, `QWORD`, `Binary`), `Undo On Uninstall` (yes/no, default yes; see [Uninstall](#uninstall)). See below for how `Data` is written for each type. |
| Create Shortcut | `Shortcut` (full path of the `.lnk`), `Target`, `Arguments`, `Working Directory`, `Description`, `Icon`, `Icon Index`, `Window` (`Normal`, `Minimized`, `Maximized`: how the program's window opens), `Hotkey` (keys with `+` between them, such as `Ctrl+Alt+E` or `Ctrl+Shift+F5`; Windows honours the hotkey of a shortcut on the Desktop or in the Start menu), `Undo On Uninstall` (yes/no, default yes) |
| Execute Program | `Path`, `Command Line`, `Working Directory`, `Window` (`Normal`, `Minimized`, `Maximized`, `Hidden`), `Wait` (yes/no), `Exit Code Variable` |
| Call DLL Function | `DLL`, `Function`, `Parameter` (one per parameter, in calling order), `Return Type` (`None`, `Long`, `Long Long`), `Variable` (optional; receives what the function returns). See below. |
| Self-Register OCXs/DLLs | `File` (a DLL or OCX file on the computer), `Operation` (`Register`, `Unregister`), `Variable` (optional; receives `Yes` or `No`), `Undo On Uninstall` (yes/no, default yes). Has Windows' own regsvr32 register the file, without its message boxes; it works for 32-bit and 64-bit files alike. Without a variable, a file that will not register stops the script. Uninstall unregisters the file before deleting it. |
| Register Font | `File` (a font file on the computer, wherever the script put it), `Name` (as Windows lists it, such as `Example Sans (TrueType)`; from the file's name when empty), `Scope` (`All Users`, `Current User`), `Undo On Uninstall` (yes/no, default yes). The font can be used at once and is still there after a restart. Uninstall takes it out again. `All Users` needs administrator rights. |
| Create Service | `Name`, `Display Name`, `Description`, `Program` (the program with its arguments; put quotes around a path with spaces), `Start` (`Automatic`, `Manual`, `Disabled`), `Account` and `Password` (empty for the system account), `Variable` (optional; receives `Created`, or `Updated` when a service of that name was there and was given these settings), `Undo On Uninstall` (yes/no, default yes). Uninstall stops and removes a service this action created. |
| Start/Stop Service | `Name`, `Operation` (`Start`, `Stop`), `Wait` (seconds, default `30`), `Variable` (optional; receives `Yes` when the service was running, or stopped, within the time, and `No` when not). Without a variable, not getting there stops the script. A service that is already in the wanted state counts as Yes. |
| Check Service | `Name`, `Variable` (receives `Running`, `Stopped`, `Starting`, `Stopping`, `Paused`, or `Missing`). Needs no administrator rights. |
| Add Directory to Path | `Directory`, `Position` (`At The End`, `At The Start`), `Scope` (`Current User`, `All Users`), `Variable` (optional; receives `Added` or `Already There`), `Undo On Uninstall` (yes/no, default yes). Adds the directory to the `PATH` environment variable unless it is there already, compared without regard to capitals or a trailing backslash. `All Users` needs administrator rights. Programs started afterwards see the change. Uninstall takes the directory out again when this action added it, and leaves a PATH that already held it alone. |
| Require Administrator | none |

#### Registry data

| `Type` | `Data` |
| --- | --- |
| `String`, `Expandable String` | The text. An expandable string may hold `%NAME%` parts for Windows to fill in; write them `%%NAME%%`, since one percent sign on each side would name a script variable. |
| `Multi-String` | One string per line. In a script line that is `%CRLF%` between them: `first%CRLF%second`. |
| `DWORD` | A whole number from 0 to 4294967295. |
| `QWORD` | A whole number of up to 64 bits: from -9223372036854775808 to 18446744073709551615. A number above the largest signed one is stored as it is written, as for a DWORD. |
| `Binary` | The bytes as hex, two digits each: `01 00 FF`. Spaces and commas between bytes are allowed and not needed. |

Data that does not fit its type stops the script before anything is written. Uninstall deletes a value that was not there before, whatever its type, and gives one that was there its earlier type and data back.

#### Call DLL Function

Loads a DLL file and calls one of its functions. `DLL` is a full path, or a bare name such as `kernel32.dll` for a DLL of Windows. Capitals matter in `Function`. Setup is a 64-bit program, so the DLL must be 64-bit.

Each `Parameter` field is one parameter, written `Type|Pass|Length|Value`. Studio has an editor for the list, so the form matters only when a script is written by hand.

| Part | Meaning |
| --- | --- |
| Type | `Long` (a 32-bit number), `Long Long` (a 64-bit number; also for handles and pointers), `Text` (Unicode), `Text (ANSI)`. |
| Pass | `Value`: the number itself, or a pointer to the text. `Variable`: a pointer to storage that starts with the variable's value and is copied back to the variable after the call; this is how a function hands something back. `Null`: a null pointer. |
| Length | For text passed as a `Variable`: the size of the buffer in characters, counting the closing null. `260` when empty. Empty for everything else. |
| Value | For `Value`, the value, which may contain variables. For `Variable`, the bare name of the variable. Empty for `Null`. |

```
item: Call DLL Function
  DLL=kernel32.dll
  Function=GetComputerNameW
  Parameter=Text|Variable|64|COMPUTER
  Parameter=Long|Variable||SIZE
  Return Type=Long
  Variable=OK
end
```

A `Long` value above 2147483647 is taken as unsigned, so a flag such as `4294967295` can be written as it is documented. A function that returns nothing has `Return Type=None`.

A DLL that cannot be loaded, or a function it does not have, stops the script with a message. The call itself cannot be checked: a parameter list that does not match the function can end Setup without any message, as it would in any program. A test run does not make the call, in a simulation or a preview, because what a function does cannot be kept in the sandbox.

It differs from Wise in leaving out the Wise-specific calling mode, structures, and the window handle as a source.

### Internet

| Action | Fields |
| --- | --- |
| Check HTTP Connection | `URL`, `Variable` (receives the server's answer), `Timeout` (seconds, default `15`) |
| Post to HTTP Server | `URL`, `Data` (the text to send, several lines allowed), `Content Type` (default `application/x-www-form-urlencoded`), `Variable` (optional; receives the server's answer), `Response Variable` (optional; receives the text the server sent back, up to 1 MB), `Timeout` (seconds, default `30`) |
| Download File | `URL`, `Destination` (full path of the file to write), `Variable` (optional; receives the server's answer), `On Uninstall` (`Remove`, `Keep If Changed`, `Keep`), `Progress Bar` (`Default`, `Off`), `Timeout` (seconds to wait for the server, default `30`; the download itself may take as long as it takes) |

An address begins with `http://` or `https://`. The request is made with WinHTTP, which is part of Windows: redirections are followed, the proxy Windows is set up to use is used, and a server whose certificate is not valid is treated as one that cannot be reached.

The three actions report in the same way. The variable receives the server's answer as its number: `200` when all went well, another number when the server answered and refused (`404` for an address it does not have), and `0` when no answer came at all, because there is no connection, the name is unknown, or the time ran out.

```
Check HTTP Connection https://example.com/ into ONLINE
If ONLINE Equals "200" then
   Download File https://example.com/files/runtime.exe to %TEMP%\runtime.exe
End
```

`Variable` is optional for `Post to HTTP Server` and `Download File`, and leaving it out means something: an answer other than success then stops the script with a message that names the address and the reason. Give a variable when the installer can go on without the internet, and test it.

`Post to HTTP Server` sends `Data` as UTF-8 and reads what comes back as UTF-8. `Download File` writes to a file beside the destination and puts it in place when all of it has arrived, so a download that fails leaves a file that was there as it was. The file is recorded in the install log like an installed file. The progress bar follows the download when the server says how long the file is.

In a test run nothing is posted: the server is somewhere a sandbox does not reach. A simulation downloads into its sandbox, and a preview downloads nothing. `Check HTTP Connection` only asks, and runs in every kind of run.

`Download File` is not in Wise. Wise's two actions gave a text or a number for an error; here all three give the server's answer as HTTP numbers it.

### Administrator rights

An installer asks for administrator rights when it starts, through the Windows consent prompt, unless its script turns that off. The switch is **Ask for administrator rights when the installer starts** in Settings, stored as `Administrator Rights=No` in the [settings block](#settings) when it is off. A program cannot gain the rights while it runs, so this is settled when the script is compiled, and the installer asks once, before the first line runs.

An installer for all users (`Install For=All Users`, or absent with the switch on) asks whatever the switch says. The switch is not replaced by that setting; it adds to it, so an installer for the current user can ask as well. The one case in which an installer asks later than at its start is described in [All users or the current user](#all-users-or-the-current-user).

An installer for the current user that only writes to the user's own folders and registry works without the rights, and with the switch off it starts without a prompt. Compile then gives a warning for each line that will not work, which is a line that:

- writes below `%PROGRAM_FILES%`, `%COMMON%`, `%WIN%`, `%SYS%`, `%SYS32%`, or one of the three `COMMON_` folders: the destination of `Install File(s)`, `Copy Local File(s)`, or `Download File`, the path of `Create Directory`, `Delete File(s)`, `Delete Directory`, `Rename File/Directory`, or `Set File Attributes`, the file of `Edit INI File`, `Insert Line Into Text File`, a `Read/Write Binary File` that writes, or the install log, a shortcut, or the uninstaller;
- uses `Edit Registry` on `HKEY_LOCAL_MACHINE` or `HKEY_CLASSES_ROOT`;
- uses `Register Uninstall`, `Add Directory to Path`, or `Register Font` with `Scope=All Users`;
- and, for the installer as a whole, an `Uninstall Folder` in one of those places;
- is `Self-Register OCXs/DLLs`, `Create Service`, or `Start/Stop Service` (a library that registers itself for the current user alone does work without the rights, but Compile cannot know that);
- is `Require Administrator`.

Variables are followed: after `Set Variable MAINDIR to %PROGRAM_FILES%\Demo`, a line that writes to `%MAINDIR%\app.exe` counts, and so does one that writes to a variable built from `MAINDIR`. The default of `Browse for Directory` and `Prompt for Text` is followed the same way. Reading from these places does not count. A warning does not stop the build.

What Compile cannot foresee is a location the end user chooses when the default was not a protected one.

`Require Administrator` stops the script with a message when the rights are missing. In an installer that asks for them it never does; it is of use in a script with the switch off that must still refuse to go on without them, and in a script run from Studio or the console runner, which has the rights of that program.

The install log of an installer that asked for the rights, or that installed for all users, records it, and the uninstaller asks for the rights in the same way.

### All users or the current user

Owner's decisions, 2026-12-03. Whether a program is installed for all users of the computer or for the user who runs the installer is one choice, kept in the variable `ALL_USERS` as `Yes` or `No`.

**Where it starts.** From `Install For` in the [settings block](#settings): `Yes` for `All Users`, `No` for `Current User`, and without the field `Yes` unless `Administrator Rights` is `No`. A value given on the command line (`Setup.exe ALL_USERS=No`) wins, as for any variable.

**Changing it.** A script may change it with `Set Variable`, or from a dialog: a control or button of a `Custom Dialog` that stores into `ALL_USERS`. After every line the installer writes the value back as exactly `Yes` or `No`; anything that is not Yes, in any capitals, is No. An input control of a dialog starts with the value its variable has, so a pair of Radio Buttons with the variable `ALL_USERS` and the values `Yes` and `No` opens with the present choice selected.

**What follows it.**

- `APP_PROGRAMS`, `APP_STARTMENU`, and `APP_DESKTOP`, which are the three folders of all users or of the current user, and change the moment the variable does.
- The entry under Installed apps, when the installation finishes: in `HKEY_LOCAL_MACHINE` or in `HKEY_CURRENT_USER`. (A `Register Uninstall` line of an old script says so itself, with its `Scope`.)
- Nothing else. Where files go is the script's business: `%PROGRAM_FILES%` suits all users, a folder below `%LOCALAPPDATA%\Programs` one user.

**It may only change before the installer has changed anything.** Once the installer has recorded a change, a line that leaves `ALL_USERS` meaning something else than before fails:

> ALL_USERS can no longer be changed to Yes: the installer has already changed something on the computer. Whether the program is installed for all users or for the current user must be settled before the first line that changes anything.

The installation is then rolled back, as after any failing line. This goes by what has happened in the run, not by where the line stands in the script: it holds for a line reached by a `Jump To` backwards, for a loop that comes round again, and for a wizard page reached with Back after the lines between the pages installed something (owner, 2026-12-03). Storing the value the variable already has is not a change and never fails. What does not count as a change by the installer: a program started with `Execute Program`, a function called with `Call DLL Function` (owner: "Running an executable and getting its output does not count as a change"), a `Post to HTTP Server`, a note written with `Add Text to Install.log`, and `Stop/Resume Recording`.

Compile warns where it can see this coming. A line *stores into* `ALL_USERS` when any of its fields that names a variable to set, or such a field of a control of its dialog, names it; conditions only read. A line *changes the computer* when it is one of the changing actions (see [Test runs](#test-runs)) other than the ones just listed and `Require Administrator`; `Read/Update Text File` and `Read/Write Binary File` count when they write.

- A line that stores into `ALL_USERS` and stands below a line that changes the computer: "... stores into ALL_USERS after line *n* has changed the computer."
- A line that stores into it, stands above the first such line, and can be reached again after one: it is inside a loop (`While Statement`, `Read/Update Text File`) that also holds a later changing line; or a `Jump To` below a later changing line goes to a label at or above it; or it is a `Custom Dialog` in a `Wizard Loop` with a changing line after it and another dialog after that, from which Back can return. "... stores into ALL_USERS, and the script can come back to this line after a line below it has changed the computer (*how*)."

The second warning says only that it can happen. Compile reads the script from top to bottom and does not work out which way it will really go; what refuses the change in every case is the installer.

**Getting the rights during the run.** An installer set to all users has asked for administrator rights before its first line. One set to `Current User` with `Administrator Rights=No` has not, and its script may still turn `ALL_USERS` to `Yes`. When such an installer is about to carry out its first line that changes the computer (or a `Require Administrator`), `ALL_USERS` is `Yes`, and it does not have the rights, it starts itself again through the Windows consent prompt:

1. It writes its state to a file in the temporary directory, `UbeInstall-<process>.state`: every variable as it stands, and every answer the user has given so far.
2. It starts its own program again with its own command line and one more argument, `/STATE="<file>"`, waits for it, and ends with its exit code. It changes nothing itself.
3. The new instance reads the file and deletes it. It has every variable with the value it had, and `RESTARTED` is `Yes`. It runs the script from the top.
4. Dialogs, prompts and messages that were answered before the restart are passed over, as a silent run passes over a dialog, and their answers are kept: the button of a message, the text or path of a prompt, the variables a dialog stored and the button that closed it, Back in a wizard included. Answers are matched to questions in order, by script line and kind. At the first question that does not match, because the script took another way this time, the remaining answers are dropped and the user is asked.
5. If the user declines the consent prompt, the first instance says "The installation needs administrator rights to install for all users, and they were not given. Nothing has been changed." and ends with exit code 1.

Lines before the first change run in both instances. A line that must run once can test `RESTARTED`. Going from `Yes` to `No` needs no restart. A restarted installer does not restart again. Only Setup restarts: a script run from Studio or the console runner has the rights of that program.

The state file is UTF-8 text. The first line is `Ube InstallMaster Restart State 1`; every other line is a kind and its values separated by tabs, with values escaped as in the [install log](#the-install-log):

| Line | Values |
| --- | --- |
| `Variable` | the name, the value |
| `Answer` | the script line, the kind of question (`Message`, `Text`, `Directory`, `File`, `Dialog`), the result (the button of a message; `OK` for a prompt, or `Cancel` for one that was cancelled and shown again after the user chose not to cancel the installation; for a dialog the wizard role of the button that closed it: `Back`, `Cancel`, or nothing) |
| `Text` | after an `Answer` for a prompt: the text or path entered |
| `Set` | after an `Answer` for a dialog: a variable the dialog stored, and its value |

For tests, which cannot answer a consent prompt, the same restart can be done without asking for rights: `Setup.exe /RESTARTASIS`, and `UbeRunner run <script> --restart-as-is`. The second instance is then started with the rights of the first.

### Uninstall

| Action | Fields |
| --- | --- |
| Stop/Resume Recording | `Operation` (`Stop Recording`, `Resume Recording`, and `Open Log` in scripts from before 0.11), `File` (for `Open Log` only). Until 0.11 the action was `Open/Close Install.log`, and the two operations `Stop Writing` and `Resume Writing`; a script that holds those names is read as if it held the new ones, and saved with the new ones. |
| Add Text to Install.log | `Text`. Writes a line of the author's own. It does not affect uninstall. |
| Register Uninstall | Only in scripts from before 0.11. `Title` (the name Windows shows), `Registry Name` (a unique name for the entry, without backslashes), `Uninstaller` (full path of the uninstaller to write), `Publisher`, `Version`, `Scope` (`Current User`, `All Users`) |

An installer records what it changes from its first line, without a line asking for it (owner's decision, 2026-12-02). The record serves two ends. An installation that ends early is rolled back from it: see [Ending early](#ending-early-rollback). An installation that finishes is made removable from it, as this section describes, unless Settings turn uninstall support off.

#### When an installation finishes

A script finishes when it runs off its end, or ends with `Exit Installation` and nothing is undone. With uninstall support, and when something was recorded that uninstall would undo, the installer then:

1. works out the uninstall folder from the `Uninstall Folder` setting, with the variables as they are now;
2. writes the uninstaller there as `Uninstall.exe`. It is Setup without a script or files;
3. lists the program under Installed apps, with the name, publisher and version from [Settings](#settings), for all users or for the current user as `ALL_USERS` says, under a registry key named by the `Product ID`;
4. adds its records to `Install.log` in the same folder. A log that is there already is continued, so installing over an earlier installation keeps the earlier records;
5. with `Remove Earlier Version=Yes`, removes the earlier version of the product instead, as described under [A new version over an old one](#a-new-version-over-an-old-one). The log is then not continued.

The uninstaller and the entry are recorded like everything else, so uninstall removes them too. Without uninstall support the record is deleted and nothing is listed. In both cases the copies kept for a rollback are deleted.

When the uninstall folder is not a full path at that moment, because a variable in it was never set, the installation is not failed over it: a message says "Uninstall could not be set up" with the reason, and the run ends as one without uninstall support. Compile warns when the folder uses a variable that no line of the script sets, that is not a compiler variable, and that is not one Setup defines.

#### A new version over an old one

Two installers with the same `Product ID` install the same product, as far as Windows and the installer can tell. Three things follow from that. The first always happens; the other two are for the script and its author to use.

**One entry.** The entry under Installed apps is named by the ID, so the new version writes over the old version's entry: its name, version, publisher and uninstaller.

**The script knows what is installed.** Before the first line the installer looks for the entry with the script's ID and sets five variables:

| Variable | Value |
| --- | --- |
| `INSTALLED` | `Yes` or `No` |
| `INSTALLED_NAME` | the entry's `DisplayName` |
| `INSTALLED_VERSION` | its `DisplayVersion` |
| `INSTALLED_DIR` | its `InstallLocation`, the uninstall folder of that installation, without a backslash at the end |
| `INSTALLED_FOR` | `All Users` or `Current User`: where the entry was found |

With nothing installed, or no ID in the script, `INSTALLED` is `No` and the other four are empty. When the product is listed both for all users and for the current user, the entry that matches `ALL_USERS` as the installer starts is the one described. After that they are ordinary variables: a script may overwrite them, a value on the command line wins (`Setup.exe INSTALLED=No`), and an installer that starts itself again for administrator rights hands them on with the rest. A test run reads them from the real computer; reading changes nothing.

The usual use is to install where the old version is:

```
If INSTALLED Equals "Yes" then
   Set Variable MAINDIR to %INSTALLED_DIR%
End
```

and to make sure the installed product is the one the script means, since an ID is only as unique as the care taken with it (owner, 2026-12-03: "What if 2 different installers just happen to have the same ID"):

```
If INSTALLED Equals "Yes" then
   If INSTALLED_NAME Does Not Contain "My App" then
      Display Message "Another program"
      If ANSWER Equals "No" then
         Exit Installation
      End
   End
End
```

where the message has the buttons Yes/No, stores the answer in `ANSWER`, and says something like "%INSTALLED_NAME% is installed in %INSTALLED_DIR% and will be replaced. Go on?".

**The old version can be removed.** `Remove Earlier Version=Yes` in the settings block (Settings, Uninstall, **Remove the earlier version when this one is installed**) is off unless the author turns it on. With it:

- Nothing happens until the installation has finished: the last line has run, the uninstaller and the entry are written. An installation that is cancelled or fails is rolled back, and the earlier version is then exactly as it was, with its uninstaller and its log.
- The earlier version is the one the entry with the script's ID leads to, for all users or for the current user (both, when both are there). Its install log is the one named in the entry's uninstall command, or `Install.log` in the entry's folder. Without an ID, an entry, or a log that can be read, nothing is removed and nothing is said.
- Removing means undoing the records of that log, backwards, exactly as [uninstall does](#what-uninstall-does): a file goes by its `On Uninstall` rule (a changed file with `Keep If Changed` stays; one with `Remove` goes), a directory only when it is empty, a registry or INI value gets its earlier data back only while it still holds what was written. Nothing is touched that the earlier installer did not record, and nothing is asked or reported.
- What the new installation has made its own is not undone. A record is *dropped* when the new installation wrote the same thing afresh (the same file, registry value, INI key, service, font, directory in PATH): the new record takes care of it. A record is *carried* into the new install log, before the new records, when the new installation uses what the record made without removing it by a record of its own: a file its `Replace` rule left as it was, or that it only edited; a value it gave new data; a registry key it wrote into; a service it only updated; a directory that is still there. Uninstalling the new version then leads all the way back.
- The new `Install.log` is not a continuation of the old one: it holds the carried records and the new installation's. The old uninstaller and the old log are gone when they were in another folder, and so is an old entry among those of all users when the new one is the current user's, or the other way round.
- An earlier version that needs administrator rights to be removed (it was installed for all users, or its log says so) is left in place by an installer that does not have them. The installation finishes, with one warning: "The earlier version in *folder* was left in place, because removing it needs administrator rights." A problem while removing is said in the same way and never fails the installation.
- A file of the earlier version that is in use is deleted when Windows next starts, and `RESTART` is set. Without administrator rights it stays. Either way the message about the earlier version lists it, as uninstall does.
- A simulation removes nothing; it notes "The installer would now remove the earlier version in *folder*." A preview does not finish an installation at all.

The installer cannot tell a new version from a different product that was given the same ID, for instance through a copied script: with the option on, installing the one removes the other. That is why the option is off by default, why Studio asks at Save As, and why a script can check `INSTALLED_NAME`.

To know what the new installation uses without writing it, its record holds a note that neither a rollback nor uninstall acts on: `~Uses`, with `File` and a path, `Service` and a name, or `Path` with a scope and a directory. It is written for a file that a `Replace` rule left as it was, a service that was only updated, and a directory that PATH held already.

#### Scripts from before 0.11

Until 0.11 a script opened the log and registered the uninstaller itself. Those two lines are accepted, with a Compile warning each:

- `Stop/Resume Recording` (then `Open/Close Install.log`) with `Operation=Open Log` (the default, so that a line without the field still means it) has nothing to open. When it names a `File`, that file is the install log for this run and its folder the uninstall folder.
- `Register Uninstall` writes nothing when it runs. Its fields take the place of the Settings details for this run, so the program is listed once, under the `Registry Name` it always had, with its uninstaller where the line says.

Studio does not offer `Register Uninstall` in its list of actions, nor `Open Log` for a new line. One thing differs for such a script: what it does before its `Open Log` line is now recorded too.

#### What is recorded

These actions record what they create or change:

- `Install File(s)`, `Copy Local File(s)`, and `Download File`: each file written.
- `Create Shortcut`: the shortcut file.
- `Add Directory to Path`: the directory, when it was added and not there already. Taking it out again leaves the rest of the PATH character for character: an empty part stays where it was, and a PATH that ended with a semicolon ends with one again (the action adds `directory;` to such a PATH).
- `Self-Register OCXs/DLLs`: the registration. `Register Font`: the font. `Create Service`: the service, when it was created and not only updated.
- Any action that creates a directory, whether asked to or to hold a file: each directory created.
- `Edit Registry`: a value that is set, with the type and data it had when it was there already, and the key when setting the value or `Create Key` creates it. A value that was there with a type this action does not write is not recorded, and so left as it was set.
- `Edit INI File`: the value written, with the value the key had when it had one.
- `Edit INI File`, `Insert Line Into Text File`, and `Read/Write Binary File`: the file itself, when the action created it because it was not there. Uninstall removes such a file, as the installer's own (owner's rule, 2026-12-02: uninstall removes anything the installer left behind).
- `Insert Line Into Text File`, in a file that was already there: the line put in, or with `Insert=Replace` the new line and the one it replaced; and the `.bak` copy made by `Make Backup`, as a file.
- `Read/Update Text File` with `Update Lines`: each line the block really changed, with the text it had.
- `Read/Write Binary File` writing into a file that was already there: the offset, the bytes written, the bytes that were there, and the file's length. Not when more than 64 KB is written in one line.

What is done while recording is stopped (`Stop Recording` to `Resume Recording`) is not recorded for uninstall. Deletions, renames, and file attributes are recorded for a rollback only, and uninstall does not undo them. What a program started with `Execute Program` or a function called with `Call DLL Function` does is not recorded at all.

#### A line that is not to be undone

Every action in the list above says for itself whether its work is recorded. `Install File(s)`, `Copy Local File(s)`, and `Download File` have `On Uninstall`, where `Keep` leaves the file. The others have the yes/no field `Undo On Uninstall`, shown in Studio as **Undo this when uninstalling** and on unless turned off: `Create Directory`, `Edit INI File`, `Insert Line Into Text File`, `Read/Update Text File`, `Read/Write Binary File`, `Edit Registry`, `Create Shortcut`, `Self-Register OCXs/DLLs`, `Register Font`, `Create Service`, and `Add Directory to Path`.

With `Undo On Uninstall=No` the line does its work and nothing of it is recorded for uninstall: not the file, value or line, and not a directory or registry key it created on the way. Uninstall then leaves all of it. A rollback does not: an installation that ends early is undone whole, these lines and the ones between `Stop Recording` and `Resume Recording` included. The field has nothing to do when the line records nothing anyway, as for a deletion or a read, and it does not touch `Stop Recording` and `Resume Recording`: a line with the field on is still not recorded while recording is stopped.

#### What uninstall does

The uninstaller is started as `Uninstall.exe /U "<log>"`, with `/S` to skip the question and the report. It reads the log backwards and undoes each record:

- A file is treated as its line's `On Uninstall` says. `Remove`, the default, deletes it whatever has happened to it. `Keep If Changed` deletes it unless its size or time differs from what was recorded; a file kept for that reason is named in the report. `Keep` leaves it. Shortcuts and the uninstaller are always removed.
- A directory is removed when it is empty.
- A registry value that was not there before is deleted. One that was there gets back the type and data it had, when it still holds exactly what the installer wrote; changed since, it is left alone. A registry key is deleted when it has no keys below it.
- An INI value is treated the same way: deleted when the key was new, given its earlier value back when it still holds the installer's.
- A registered library is unregistered, a font is taken out of use, and a service is stopped and removed.
- A directory is taken out of the PATH it was added to.
- An inserted line is taken out of its file, a replaced or updated line gets its old text back, and written bytes are replaced by the ones that were there, as described below.

A file the installer replaced is not brought back by uninstall (owner: "Once fully installed, the old file is the old file"). The copy kept of it is for a rollback, and is deleted when the installation finishes.

#### Edits to a file that was already there

A file that was on the computer before the installation may have been changed again by the time of the uninstall, and those changes must stay (owner's rule, 2026-12-02). So uninstall never restores an old copy of such a file. It takes back each recorded edit on its own, and only where the file still shows it:

- **An inserted line.** The first line of the file that is still exactly the inserted text is removed. The comparison is exact: capitals and spaces count, and the line end does not.
- **A replaced line**, from `Insert=Replace` or `Update Lines`. The first line that is still exactly the new text gets the old text back.
- **Written bytes.** When the bytes at the offset are still exactly the ones written, the bytes that were there are put back. When the write made the file longer, the file is cut back to its old length, but only if nothing was added after the written bytes; otherwise only the bytes that were written over are put back.

When the line or the bytes are no longer found as the installer left them, nothing is done. Everything else in the file is left as it is, and a text file keeps its encoding and line ends. A file that is gone is passed over.

#### The install log

The log is a UTF-8 text file. Its first line is `Ube InstallMaster Install Log 1`; every other line is one record, a kind and its values separated by tabs. The comment at the top of `src/Engine/InstallLog.twin` lists every kind. The ones added since 0.10.2:

| Record | Values |
| --- | --- |
| `LineAdded` | the file, the line put into it |
| `LineChanged` | the file, the line as it is now, the line as it was |
| `BytesWritten` | the file, the offset, the bytes written and the bytes that were there (hex, such as `AA BB CC`), the length the file had |
| `RegChanged` | the root, the key, the value name, the type and data the value had, the type and data it was given |
| `IniChanged` | the file, the section, the key, the value it had, the value it was given |
| `Look` | `Light` or `Dark`: the installer's look, for the uninstaller (1.1.0). Absent when the installer followed Windows. |

```
LineAdded	C:\App\server.cfg	port=9000
LineChanged	C:\App\server.cfg	port=9000	port=80
BytesWritten	C:\App\data.bin	4	AA BB CC	04 05 06	16
RegChanged	HKEY_CURRENT_USER	Software\App	Port	DWORD	80	DWORD	9000
IniChanged	C:\App\app.ini	Server	Port	80	9000
```

Text that may hold anything (the lines of `LineAdded` and `LineChanged`, registry data, INI values) is written with `\\` for a backslash, `\t` for a tab, and `\r` and `\n` for the characters of a line break. Every other value of every record is written as it is, with a tab or line break in it turned into a space, as before. A log written by an earlier version holds none of these kinds and uninstalls as it always did; an uninstaller older than the kind passes over records it does not know.

### Ending early: rollback

An installation that does not reach its end is put back as it was (owner's decision, 2026-12-02: "technically it only undoes what it did"). The installer reads its record backwards and undoes every change, then deletes the record. This happens with or without uninstall support.

An installation ends early when:

- **A line fails.** The changes are undone, and the error message ends with "The changes made so far were undone." when there were any. The exit code is 1.
- **The user cancels**: Cancel on a page of a `Wizard Loop`, or in `Prompt for Text`, `Browse for Directory`, or `Prompt for Filename`. The installer asks "Do you want to cancel the installation?". On No, the page or prompt is shown again. On Yes, the changes are undone without a further question, and the exit code is the wizard's `Exit Code`, or 1 for a prompt.
- **`Exit Installation` says so.** Its `Undo Changes` field is `If Exit Code Is Not 0` (the default), `Always`, or `Never`. Nothing is asked. An action set to `Abort Installation` ends with exit code 1 and undoes too, and so does Stop in Studio.

After a cancel or an exit, what the user is told depends on whether anything had been changed (owner's decision, 2026-12-03). If nothing had, the installer closes without a word. If something was rolled back, it says so once, when the rollback is done: "The installation was cancelled. Everything it had changed has been undone." A line that fails shows only its own error message. A note written with `Add Text to Install.log` is not a change.

A silent installation (`/S`) never asks, shows no message, and cannot be cancelled; it rolls back on a failing line or an `Exit Installation` that says so, and reports through its exit code.

A rollback undoes more than uninstall does, because until an installation has ended the installer keeps what it replaces, in a folder of its own under `%TEMP%` (`UbeInstall-<process>-<n>`, with the record). It is deleted when the installation ends, whichever way.

| Changed | Put back by a rollback |
| --- | --- |
| A file written by any action | Deleted, whatever its `On Uninstall`. |
| A file that was replaced, edited or deleted (`Install File(s)`, `Copy Local File(s)`, `Download File`, `Delete File(s)`, `Edit INI File`, `Insert Line Into Text File` and its `.bak`, `Read/Update Text File`, `Read/Write Binary File`, `Create Shortcut`) | Copied back from the copy kept of it, as it was before the script first touched it. |
| A directory deleted by `Delete Directory` | Moved back. Until the installation ends it is only moved aside, as `<name>.ube-kept-<n>` beside its old place, which costs neither time nor room. |
| A registry or INI value that was set | Given back what it held, or deleted when it was not there. |
| A registry value or key that was deleted | Written back, a key with every value and key below it. |
| A rename; file attributes | Renamed back; the attributes it had. |
| Directories, shortcuts, the PATH, registered libraries and fonts, a created service | As uninstall undoes them. |

Lines with `Undo On Uninstall=No`, files with `On Uninstall=Keep`, and lines between `Stop Recording` and `Resume Recording` are rolled back like the rest. In the record their lines begin with `~`, which marks a record as one for a rollback only; such records, and the kinds that only a rollback has (`~Kept`, `~KeptDir`, `~Renamed`, `~Attributes`, `~RegDeleted`, `~RegKeyDeleted`, `~AtRestart`), never reach the install log.

Not put back:

- What a program started with `Execute Program` did, what a function called with `Call DLL Function` did, and what a `Post to HTTP Server` changed on the server. The installer undoes only what it did itself.
- A service that was only updated, started or stopped, and a library that was unregistered.
- A file in use that was set to be replaced at the next restart. Windows cannot be told to forget that, so the rollback leaves this one file alone.
- A file that could not be read to keep a copy of, a directory that could not be moved aside because something in it was in use, and a registry value of a type `Edit Registry` does not write.

In a test run: a preview changes nothing and has nothing to undo; a simulation writes to its sandbox, which is deleted, and notes where a real installer would have undone its changes; a real Run from Studio rolls back as an installer does.

### User interface

| Action | Fields |
| --- | --- |
| Display Message | `Title`, `Text` (multi-line), `Icon` (`None`, `Information`, `Warning`, `Question`, `Error`), `Buttons` (`OK`, `Yes/No`, `OK/Cancel`, `Yes/No/Cancel`), `Variable` (optional; receives the button chosen: `OK`, `Yes`, `No`, or `Cancel`), `Start Block` (yes/no). In silent mode the answer is the first button. |
| Wizard Loop | `Exit Code` (default `1`; the script's exit code when the user cancels). Opens a block, closed by `End Statement`. Each `Custom Dialog` in the block is shown as a page of one window: a Back button returns to the page shown before, Next goes on, and Cancel asks whether to cancel the installation. |
| Set Progress Bar | `State` (`On`, `Off`). Switches the progress bar of the file actions for the lines that follow. It is on when a script starts. |
| Custom Dialog | `Name`, `Title`, `Width`, `Height`, `Picture` (a BMP, GIF, JPEG, or PNG file on the author's machine, relative to the script; Compile stores it in `Setup.exe`), `Picture Layout` (`Header Banner`, `Left Side`, `Custom`), `Picture Left`, `Picture Top`, `Picture Width`, `Picture Height` (for `Custom`), and the dialog's controls. Each Push Button names the variable and the value it stores when pressed. See [dialogs-design.md](dialogs-design.md) for the controls, their properties, and how they are stored. |
| Prompt for Text | `Title`, `Description`, `Variable`, `Default`. Cancel ends the installation. |
| Browse for Directory | `Title`, `Description`, `Variable`, `Default`. Cancel ends the installation. |
| Prompt for Filename | `Title`, `Variable`, `Kind` (`File To Open`, `File To Save`), `Filter` (file types as `Name|*.ext|Name|*.ext`; `All files|*.*` when empty), `Default`. Shows the Windows file chooser. Cancel ends the installation. In silent mode the answer is the default. |
| Display Text File | `Title`, `Description` (text above the file), `File` (a text file on the user's machine, such as one just installed), `Button Text` (default `Close`). Shows the file in a window that scrolls. Variables in the file are not replaced. Not shown in silent mode. |
| Select Language | `Title`, `Text` (above the list; multi-line), `Variable` (optional; receives `Selected`, `Cancelled`, or `Nothing To Select`). Lets the user choose among the installer's languages and sets `LANGUAGE`. See [Select Language](#select-language). |
| Display Progress Message | `Text`. Empty text hides the progress window. |

## Languages

An installer speaks English unless its script chooses languages. A language is a *language pack*: a text file that holds, in that language, every text Setup shows of its own accord, and may hold texts of the author's. Packs are files a user can read and change (owner, 2026-12-03: "exchangable and fully editable for the user").

### The language pack (`.uil`)

A pack is a UTF-8 text file named after its language, such as `Danish.uil`. It follows the conventions of a script file: a first line that says what it is, blocks closed by `end`, and `Name=Text` lines indented by two spaces, with everything after the first `=` taken literally. There are no quotes, no escapes and no comments.

```
Document Type: UIL
language
  Name=Dansk
  English Name=Danish
  Windows Language=da
  Translated By=Ube InstallMaster
end
texts: Cancelling
  Cancel Question=Vil du annullere installationen?
  Rolled Back=Installationen blev annulleret. Alt, hvad den havde ændret, er fortrudt.
end
texts: Uninstalling
  Remove Question=Vil du fjerne %TITLE% fra denne computer?
end
variables
  TEXT_WELCOME=Velkommen til %APPTITLE%
end
```

- The first line is `Document Type: UIL`. Blank lines are ignored. A file may begin with a UTF-8 byte order mark.
- **`language`** describes the language: `Name` is what it calls itself, shown by `Select Language` and held by `LANGUAGE_NAME`; `English Name` and `Translated By` are for people who read the file; `Windows Language` is what `Match Windows Language` compares with. It is written as Windows writes it: with a region (`da-DK`, `pt-BR`), which fits that region only, or without (`da`), which fits every region of the language. A pack without a `Name` is shown under its file's name.
- **`texts: <Section>`** holds texts of Setup's own. A text is known by its section and its name; the section says where the text is shown. A section may appear more than once. A name the programs do not know is ignored.
- A value that is known only when the text is shown is written `%NAME%` in the text (`%TITLE%`, `%FILE%`, `%FOLDER%`, `%REASON%`, `%LINE%`, `%TEXT%`) and filled in by the engine. In such a text `%%` gives one percent sign.
- A text of several lines repeats its name, one line each, as `Text=` lines do in a script. `Name=` with nothing after it is an empty line.
- **`variables`** holds the author's own texts, as `NAME=Text`. A name follows the rule for variable names and is read in capitals. See [The author's own texts](#the-authors-own-texts).

The language is known by the file's name without the extension. That name is what `Languages` lists and what `LANGUAGE` holds; capitals do not matter in it.

### Where packs are found

The programs look in two folders named `lang-packs`:

- **beside the program that is running** (Studio, the console runner): the packs that came with it. The release has `English.uil`, `German.uil`, `Spanish.uil` and `Danish.uil` there.
- **beside the script**: the author's own, for one product.

A language may have a file in either folder or in both. With both, the file beside the script is laid over the program's: each text and each line of `language` that it has replaces the program's, a whole text at a time, and everything else stays. So a pack beside a script can hold nothing but a `variables` section.

This happens when the script is compiled or test-run. Compile puts the chosen languages, merged, into the installer; Setup reads them from itself and never looks for a file. Compile warns about each language that lacks a name of the `variables` section which another chosen language has, and builds the installer all the same (owner, 2026-12-04: "Build the installer as it can be built, but make a clear warning that is not easily overlooked as \"success\""): with any warning, the line about the build starts `Built WITH n WARNINGS (read below):` and a last line says it again. Compile fails when a chosen language has no file in either folder (`Settings: the language 'French' has no file. ...`), when a file is not a language pack (the message names the file and the line), and when `Default Language` is not one of `Languages`. It warns when `Match Windows Language` is on without languages, and about a `Select Language` line in a script with fewer than two.

### English is built in

The programs have the English of every text built in (`SetupTexts` in `src/Engine`). It is used when a script has no languages, when the language in use is not one the installer carries, and for any single text that the pack in use lacks (owner: "If a specific label/text is missing, the fallback is used. That is why it is there.").

The shipped `English.uil` is that same English as a pack, as editable as the others. It is written by the build from the built-in texts (`UbeRunner english-pack`), so the two cannot differ, and `tools\test-languages.ps1` fails when another shipped pack lacks a text the programs have or has one they do not know (`UbeRunner check-pack <file>` prints the differences). An installer that lists `English` among its languages takes its English from the pack, edits included.

### The language in use

In an installer with languages, the variable `LANGUAGE` holds the name of the language in use. It gets its value before the first line, from the first of these that applies:

1. a value it has already: from the command line (`Setup.exe LANGUAGE=German`), as any variable, or handed over by an instance that started this one for administrator rights;
2. with `Match Windows Language=Yes`, the first of `Languages` whose pack fits `WINDOWS_LANGUAGE`, a pack that names the region before one that names the language alone;
3. `Default Language`;
4. the first of `Languages`.

After every line the engine looks whether `LANGUAGE` has changed. If it has, the language it names is in use from the next line on: `Set Variable` switches the language, and so does a control of a dialog that stores into `LANGUAGE`. The value is written back as the pack is named (`danish` becomes `Danish`), and `LANGUAGE_NAME` is set to the language's own name. A name that is not one of the installer's languages means the built-in English; `LANGUAGE` keeps what was stored and `LANGUAGE_NAME` is `English`.

`WINDOWS_LANGUAGE` is a standard variable of every script. Because the match compares with the variable, `WINDOWS_LANGUAGE=da-DK` on a command line makes an installer behave as on a Danish Windows; that is how the tests check the option without depending on the machine.

A script without languages has no `LANGUAGE` variable of the engine's. One of its own with that name, as scripts written before 0.12 may have, is left alone.

### The author's own texts

Each line of a pack's `variables` section becomes a script variable when its language comes into use: at the start, and whenever `LANGUAGE` changes. A label that says `%TEXT_WELCOME%` then shows the text of the language in use.

Such a text may name other variables (`Velkommen til %APPTITLE%`). They are filled in when the text is used, not when the language is chosen, so `APPTITLE` may be set, or changed, later. (`ScriptVariables.SetText` marks the variable; a marked variable's value is expanded each time it is read. A text that leads back to itself stops after eight levels. A `Set Variable` on the same name makes it an ordinary variable again.)

There is no built-in English for a text of the author's. When a language that comes into use lacks one, the variable keeps the text of the language that was in use before; when it never had one, `%TEXT_WELCOME%` is shown as written, like any variable that was never set. Compile counts these names as set when it checks the uninstall folder.

### Select Language

`Select Language` shows a window with a list of the installer's languages, each under its own `Name`, open on the language in use, and sets `LANGUAGE` to the one chosen. The window is a Custom Dialog that the action puts together (a Label, a Drop-down List on `LANGUAGE_NAME`, and its buttons), so every host shows it as it shows any dialog and no host needed a new method. A `Title` or `Text` left empty is the language's own (`Select Language / Title` and `Text` in the pack).

It ends in one of three ways, which the optional `Variable` receives:

- `Selected`: a language was chosen. A silent installation and the console runner take the language in use.
- `Cancelled`: the user chose Cancel, or closed the window. With a result variable the script goes on and decides for itself. Without one, Cancel is treated as in `Prompt for Text`: the installer asks "Do you want to cancel the installation?", and on No shows the window again.
- `Nothing To Select`: the installer carries fewer than two languages. No window is shown.

Inside a `Wizard Loop` the window is a page: it has Back, Next and Cancel, Back returns to the page before it, and Cancel asks whether to cancel the installation and ends with the wizard's exit code, as on any page.

### What stays English, and what Windows says

- **The reason an action gives when it fails**, such as "The source file '...' does not exist." These are the engine's `Err.Raise` texts, more than a hundred of them, written for the author and for whoever supports the installer; translated they would be harder to look up and to act on. The frame around the reason is translated: "Setup could not continue.", "Script line 12: ...", and "The changes made so far were undone.". The same goes for the reason inside "Uninstall could not be set up: ..." and "... could not be removed completely: ...".
- **The script line** shown under an error, which is the listing's sentence for that line.
- **What a test run notes** (Studio's Messages), **Studio's own windows**, and **the console runner's output**.
- **The buttons of a message box** are drawn by Windows, in the language of Windows: Yes, No, OK, Cancel in `Display Message` and in Setup's own questions (owner: "It is what it is."). For that reason the translations of the restart question do not name the No button.
- **The Windows folder and file choosers** are Windows' own.

### The texts

These are the sections and names of the built-in texts, 39 in all. `English.uil` shows each with its English.

| Section | Names | Shown |
| --- | --- | --- |
| `Titles` | `Setup`, `Uninstall` | The title of a window when the script gives none. |
| `Buttons` | `OK`, `Cancel`, `Back`, `Next` | The buttons of `Prompt for Text` and `Select Language`. |
| `Dialogs` | `Must Be Filled In`, `All Files` | A required Text Box left empty; the file type of a file chooser that names none. |
| `Select Language` | `Title`, `Text` | The window of `Select Language`. |
| `Cancelling` | `Cancel Question`, `Undoing`, `Rolled Back` | The question before cancelling, the progress line of a rollback, the message after it. |
| `Errors` | `Could Not Continue`, `Script Line` (`%LINE%`, `%TEXT%`), `Changes Undone`, `Cannot Start` (`%REASON%`), `No Script` | The frame of an error message; a Setup that cannot start; a Setup without a script. |
| `Administrator Rights` | `Not Given`, `Not Given For All Users` | The consent prompt was declined. |
| `Restarting` | `Install Needs Restart`, `Uninstall Needs Restart`, `Restart Question`, `Restart Later` | The question whether to restart Windows now. |
| `Finishing` | `Uninstall Not Set Up` (`%REASON%`), `Not Listed`, `Installation Complete` | Warnings when a finished installation could not be made removable, or an earlier version was not removed. |
| `Upgrading` | `Removing Earlier Version`, `Left In Place` (`%FOLDER%`), `Not Removed Completely` (`%FOLDER%`, `%REASON%`), `Kept Files` | Removing the earlier version. |
| `Uninstalling` | `Remove Question` (`%TITLE%`), `Removed` (`%TITLE%`), `Kept Files`, `Left For Restart`, `Left In Use`, `This Program`, `Log Missing` (`%FILE%`), `Not A Log` (`%FILE%`) | Everything the uninstaller says. |

### Uninstall

When an installation that ended in one of the installer's languages is made removable, the install log gets a record `Language <name>`. The uninstaller is the installer's program without its script and files, and the language packs stay in it. So `Uninstall.exe /U <log>` finds the language the log names among its own packs and speaks it. A log without the record, and a language the uninstaller does not carry, mean English. A log that was continued by a later installation may hold several records; the last counts.

The uninstaller of an installation run from Studio or by the console runner is a copy of the Setup stub; the languages of the run are added to that copy. The console runner's `uninstall` takes the packs from the `lang-packs` folder beside it, or with `--packs-from=<program.exe>` from a program file, as the uninstaller has them.

## Test runs

A script can be run in three ways. Studio has a command for each, and the console runner takes `--simulate` or `--preview`.

- **Run** carries out every action.
- **Simulate** carries out every action, but sends every change to a sandbox: files and directories go to a private directory under `%TEMP%`, and registry values to a private key. Later lines see those changes laid over the real machine, so a file the script installed is found by a later `Check If File/Dir Exists`, and a value it wrote is read back. The sandbox is deleted when the run ends. Use it to see what an installer would do, with its real timing, without installing anything.
- **Preview** shows the dialogs and the path through the script, and does not perform any action that changes the machine. It runs the whole script without stopping at each line; that is what Pause is for (see Stepping below). Messages, prompts, variables, and branching work as usual. Use it to check the flow of an installer without waiting for it to do anything.

The actions that count as changing the machine are those of the Files, System, and Uninstall groups, with `Download File` and `Post to HTTP Server`. Two actions of the Files group read as well as write, and only their writing counts: `Read/Update Text File` and `Read/Write Binary File`. `Search for File` looks at the real disk only, also in a simulation. Each one a test run meets is listed in Studio's Messages as simulated or skipped.

A simulation has two limits. It does not start programs: `Execute Program` is listed as not simulated, and its exit code variable is not set. `Require Administrator` and `Post to HTTP Server` are passed over in the same way. And it cannot hide something real: a real file that the script deletes or renames is left where it is, so a later line still finds it.

### Stepping through a run

Studio can pause a run before each line. Turn on **Pause** (F9) and start the script with Run, Simulate, or Preview; it stops before the first line. The line about to run is marked in the script, and a Variables panel beside it lists the script's variables with their values, newest first, followed by the ones every script starts with.

While the run is paused, **Next** (F10) carries out the marked line and pauses at the following one, **Run** (F5) carries on without pausing, and **Stop** (Esc) ends the run. A stopped run ends with exit code 1.

Stepping through a simulation is the safe way to watch an installer work: every line really runs, the variables show what it found, and nothing on the machine changes.

## Compiled scripts

Compile writes the script that Setup runs. It differs from the source script in one way: each `Install File(s)` line gains one `Packed` field per file, `Packed=#<file number>|<path below the destination>`, naming the packed file. The path is empty for a single file.

The language packs the script has chosen are not part of the compiled script. They travel beside it, as one text in a resource of their own (see `SetupPackage`): for each language a line `pack: <name>` followed by its pack, as `LanguagePack` writes it.

## Differences from Wise

- Field names are readable words, and options are separate fields.
- `Create Shortcut` replaces `Add ProgMan Icons`.
- `Stop/Resume Recording` is Wise's `Open/Close Install.log`. The installer here keeps its record without being asked, so nothing is opened or closed any more, and the name said something the action no longer does (owner, 2026-12-03). The Wise name is still read.
- Wise has no rollback, no `ALL_USERS` with folders that follow it, and no Product ID: a Wise script registers its uninstaller under a name of its own choosing.
- `Delete Directory` is an action of its own. In Wise, removing a directory is an option of `Delete File(s)`; the owner wanted deleting a whole directory to be something a script says in so many words.
- `Set Control Attributes`, `Set Control Text`, and `Set Current Control` are not actions. In Wise they run in the event scripts of a dialog, which dialogs here do not have. Their work is done by properties of the controls: `Show When` and `Enable When` follow what the user does while the dialog is open, a text with `%NAME%` in it follows too, and `Initial Focus` says where the cursor starts. See [dialogs-design.md](dialogs-design.md).
- `Radio Button Dialog`, `Select Components`, and `Get Name/Serial Number` are dialogs an author builds with `Custom Dialog`. `Reboot System` is the variable `RESTART`, and `Win32 System Directory` is the variable `SYS`.
- `Download File` is added to Wise's two internet actions.
- Languages are files beside the script, not fields inside it. A Wise script carries each translation in the line it belongs to (`Title German=`, `Text French=`). Here a line names a variable (`%TEXT_WELCOME%`) and each language pack gives the text, so a translator works in one plain file per language and never opens the script.
- 16-bit, Windows 9x, and floppy-disk actions are not carried over, nor are the actions for BDE, ODBC, DirectX, Windows CE, WiseUpdate, billboards, multimedia, and Windows Installer.
