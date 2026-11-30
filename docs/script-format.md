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
- Blank lines between items are ignored. Unknown actions and unknown keys are kept when the file is saved, and reported by Compile.

## Variables

A variable is written in two ways, and the two are never mixed.

- **Naming a variable.** A field that says which variable to set or test holds the bare name: `APP_DIR`. Names are letters, digits, and underscores, with no spaces and no percent signs, and are not case-sensitive. Studio's dialogs and Compile reject anything else.
- **Using a variable.** Anywhere in any text field, `%APP_DIR%` is replaced by the variable's value when the action runs. A reference to a variable that has not been set is left unchanged, as in Wise. `%%` produces one `%`.

Fields that hold a fixed choice, and the `Source` of `Install File(s)`, are not text fields: a choice is one of a list, and the source file is read when the script is compiled, before any variable exists.

An action that can end in more than one way stores which way in a variable the author names. `Display Message` stores the button chosen, `Check If File/Dir Exists` stores `Yes` or `No`, and `Execute Program` stores the exit code. These variables are optional.

Setup defines these before the first line runs:

| Variable | Value |
| --- | --- |
| `WIN`, `SYS`, `SYS32` | The Windows directory and its system directory. |
| `TEMP` | The user's temporary directory. |
| `PROGRAM_FILES`, `COMMON` | Program Files and its Common Files directory. |
| `APPDATA`, `LOCALAPPDATA` | The user's roaming and local application data directories. |
| `DESKTOP`, `STARTMENU`, `PROGRAMS` | The user's Desktop, Start menu, and Start menu Programs directories. |
| `INST` | The directory containing the running Setup executable. |
| `CMDLINE` | Setup's command-line arguments. |
| `CRLF` | A line break. |

Paths have no trailing backslash.

## Blocks

`If Statement` and `While Statement` open a block. `ElseIf Statement` and `Else Statement` divide an `If` block. `End Statement` closes the innermost block. Some actions can open a block when asked to, exactly as an `If` would: `Display Message` with `Start Block=Yes` (the block runs when the user chooses Yes or OK) and `Check If File/Dir Exists` with `Action=Start Block`.

### Comparisons

`Equals`, `Not Equal`, `Equals (Ignore Case)`, `Not Equal (Ignore Case)`, `Contains`, `Does Not Contain`, `Greater Than`, `Greater Than or Equal`, `Less Than`, `Less Than or Equal`.

The four ordering comparisons compare as numbers when both sides are numbers, and as text otherwise. `Contains` and `Does Not Contain` ignore case.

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
| Exit Installation | `Exit Code` (default `0`) |
| Pause | `Milliseconds` |

### Variables and information

| Action | Fields |
| --- | --- |
| Set Variable | `Variable`, `Value`, `Operation` (`None`, `Increment`, `Decrement`, `Uppercase`, `Lowercase`, `Remove File Name`), `Append` (yes/no). `Increment` and `Decrement` add or subtract `Value`, or 1 when `Value` is empty. |
| Get Environment Variable | `Variable`, `Name`, `Default` |
| Get Registry Key Value | `Variable`, `Root`, `Key`, `Value Name`, `Default` |
| Read INI Value | `Variable`, `File`, `Section`, `Key`, `Default` |
| Get Temporary Filename | `Variable`. Sets a file name that does not exist in `%TEMP%`. |
| Parse String | `Source`, `Pattern`, `Variable1`, `Variable2`, `Split At` (`First`, `Last`), `Trim` (yes/no). Text before the pattern goes to `Variable1` and the rest to `Variable2`. Without a match, `Variable1` receives the whole source. |
| Check If File/Dir Exists | `Path`, `Test` (`File Exists`, `File Does Not Exist`, `Directory Exists`, `Directory Does Not Exist`), `Variable` (optional; receives `Yes` when the test holds and `No` when it does not), `Action` (`Start Block`, `Display Message`, `Abort Installation`), `Title`, `Text` |

### Files

| Action | Fields |
| --- | --- |
| Install File(s) | `Source` (a file on the author's machine, relative to the script), `Destination` (full path of the installed file), `Replace` (`Always`, `Never`). Compile stores the source file in `Setup.exe`. |
| Copy Local File(s) | `Source`, `Destination`, `Replace`. Copies a file that is already on the target machine. |
| Create Directory | `Path`. Creates missing parent directories. |
| Delete File(s) | `Path`. The file name may contain `*` and `?`. |
| Rename File/Directory | `Path`, `New Name` |
| Edit INI File | `File`, `Section`, `Key`, `Value` |

### System

| Action | Fields |
| --- | --- |
| Edit Registry | `Operation` (`Set Value`, `Create Key`, `Delete Value`, `Delete Key`), `Root` (`HKEY_CURRENT_USER`, `HKEY_LOCAL_MACHINE`, `HKEY_CLASSES_ROOT`, `HKEY_USERS`), `Key`, `Value Name`, `Data`, `Type` (`String`, `Expandable String`, `DWORD`) |
| Create Shortcut | `Shortcut` (full path of the `.lnk`), `Target`, `Arguments`, `Working Directory`, `Description`, `Icon`, `Icon Index` |
| Execute Program | `Path`, `Command Line`, `Working Directory`, `Window` (`Normal`, `Minimized`, `Maximized`, `Hidden`), `Wait` (yes/no), `Exit Code Variable` |

### User interface

| Action | Fields |
| --- | --- |
| Display Message | `Title`, `Text` (multi-line), `Icon` (`None`, `Information`, `Warning`, `Question`, `Error`), `Buttons` (`OK`, `Yes/No`, `OK/Cancel`, `Yes/No/Cancel`), `Variable` (optional; receives the button chosen: `OK`, `Yes`, `No`, or `Cancel`), `Start Block` (yes/no). In silent mode the answer is the first button. |
| Prompt for Text | `Title`, `Description`, `Variable`, `Default`. Cancel ends the installation. |
| Browse for Directory | `Title`, `Description`, `Variable`, `Default`. Cancel ends the installation. |
| Display Progress Message | `Text`. Empty text hides the progress window. |

## Compiled scripts

Compile writes the script that Setup runs. It differs from the source script in one way: the `Source` of each `Install File(s)` line is replaced by `#<resource id>`, the payload resource holding that file.

## Differences from Wise

- Field names are readable words, and options are separate fields.
- `Create Shortcut` replaces `Add ProgMan Icons`.
- 16-bit, Windows 9x, and floppy-disk actions are not carried over.
