# Ube InstallMaster - Beta Preview

Ube InstallMaster builds Windows installers from a script that you assemble by picking actions from a list. There is no code to write. Each action becomes one readable line, and the finished script compiles into a single standalone `Setup.exe`.

It is written in [twinBASIC](https://twinbasic.com) and inspired by the Script Editor of Wise Installation System 9: the same way of working, with a modern look.

![The Studio script editor with the demo script open](media/studio.png)

## Status

This is an early preview. The core works from end to end: you can write a script in Studio, compile it, and run the resulting installer. It is not ready for shipping real products yet.

- There is no uninstall support.
- Custom dialogs and wizard pages are not built. An installer can show message boxes, a text prompt, a folder browser, and a progress line.
- It has only been run on the development machine, not on clean Windows installations.
- The script format and the actions may still change.

## How it works

**Studio** is the editor. The left side lists the actions. Double-click one, fill in its dialog, and it is inserted into the script on the right as one line:

```
Set Variable MAINDIR to %LOCALAPPDATA%\Programs\UbeDemo
Display Message "%APPTITLE%" answer into ANSWER (start block)
    Install File Readme.txt to %MAINDIR%\Readme.txt
    Create Shortcut %PROGRAMS%\%APPTITLE% Readme.lnk to %MAINDIR%\Readme.txt
Else
    Exit Installation with code 1
End
```

**Compile** checks the script and packs it, together with the files it installs, into one `.exe` next to the script file.

**Setup** is that `.exe`. It runs the script line by line. It shows no screens of its own; everything the end user sees comes from an action in your script. `Setup.exe /S` runs silently.

### Variables

A script keeps its values in variables.

- When an action asks which variable to set or test, type the bare name: `APP_DIR`. Names use letters, digits, and underscores.
- To use a variable's value, write it between percent signs: `%APP_DIR%`. This works inside any text field of any action.

Setup defines a set of variables before the script starts, such as `%PROGRAM_FILES%`, `%LOCALAPPDATA%`, `%DESKTOP%`, `%PROGRAMS%`, `%TEMP%`, and `%INST%` (the folder Setup was started from).

### Actions

| Group | Actions |
| --- | --- |
| Flow | If, ElseIf, Else, End, While, Exit Installation, Pause, Remark |
| Variables | Set Variable, Get Environment Variable, Get Registry Key Value, Read INI Value, Get Temporary Filename, Parse String, Check If File/Dir Exists |
| Files | Install File(s), Copy Local File(s), Create Directory, Delete File(s), Rename File/Directory, Edit INI File |
| System | Edit Registry, Create Shortcut, Execute Program |
| User interface | Display Message, Prompt for Text, Browse for Directory, Display Progress Message |

[docs/script-format.md](docs/script-format.md) describes every action and its fields, and the `.uis` script file, which is plain text.

## Try it

Ready-to-run programs for 64-bit Windows 10 and 11 are in the [dist](dist/) folder, so you do not have to build anything. Download or clone the repository to get them together with the demo script. The programs are not code-signed, so Windows may warn before running them.

1. Run `dist\UbeStudio.exe`.
2. Open `samples\demo\demo.uis`.
3. Press **Compile**. Studio writes `samples\demo\demo.exe`.
4. Run `demo.exe`. It installs a readme file under your user profile, adds a Start menu shortcut, and writes one registry value under `HKEY_CURRENT_USER\Software\UbeDemo`. There is no uninstaller yet, so remove those by hand afterwards.

## Building from source

You need Windows 10 or 11, the twinBASIC IDE (developed with Beta 1046), and Git.

```powershell
.\tools\bootstrap.ps1      # once: fetches a portable Node.js and the twinBASIC build harness into .build\tools
.\tools\build.ps1          # builds UbeStudio.exe, UbeSetup.exe and UbeRunner.exe into .build\bin
.\tools\test.ps1           # runs the test scripts through the interpreter
.\tools\test-package.ps1   # builds an installer, runs it silently, checks the installed files
.\tools\release.ps1        # does all of the above, then copies the programs to dist\
```

If twinBASIC is not in the folder the build script expects, pass `-TwinBasicRoot` with the path to it.

### Working in the twinBASIC IDE

The build writes one project per program into `src`: `Studio.twinproj`, `Setup.twinproj`, and `Runner.twinproj`. Open one in the twinBASIC IDE to use the form designer and the debugger.

A `.twinproj` holds its own copy of the source files. After saving changes in the IDE, write them back to the `.twin` files:

```powershell
.\tools\export.ps1 -Project Studio
```

The build stops with a reminder if a project was changed in the IDE and not exported, so work done there is not overwritten.

The bootstrap script installs nothing system-wide. Node.js is only used to run twinBASIC's build harness, which reports compiler errors on the command line.

Programs built with the twinBASIC Community Edition show a short twinBASIC notice when they start. That includes the installers you compile. A paid twinBASIC licence removes it.

### Source layout

| Folder | Contents |
| --- | --- |
| `src/Engine` | The script model, the interpreter, the actions, and the packaging. Shared by all three programs. |
| `src/Dialogs` | The message boxes and prompts an installer shows. |
| `src/Setup` | The installer program. |
| `src/Studio` | The script editor. |
| `src/Runner` | A console program that runs, checks, or compiles a script. The tests use it. |
| `src/*.twinproj` | The twinBASIC project of each program, generated by the build. |
| `tests`, `samples` | Test scripts and an example installer. |
| `dist` | The released programs. |

[docs/design.md](docs/design.md) explains the design, and [workplan.md](workplan.md) lists what is done and what comes next.

## Roadmap

In rough order:

- Undo, clipboard, and multi-line selection in Studio.
- A test mode and step-by-step debugging of scripts.
- Wildcards and whole directory trees in the file actions.
- Expressions in Set Variable and If.
- An install log and uninstall.
- Custom dialogs and wizard pages, with a dialog editor.
- More actions: services, fonts, text file editing, system information, and others.

## Relation to Wise

Wise Installation System was a product of Wise Solutions, later Altiris and Symantec. Ube InstallMaster is an independent project. It shares no code with Wise and does not read Wise script files. It borrows the idea that made the Wise Script Editor pleasant to use: a list of actions, and a script you can read like sentences.
