# Ube InstallMaster - Beta

Ube InstallMaster builds Windows installers from a script that you assemble by picking actions from a list. There is no code to write. Each action becomes one readable line, and the finished script compiles into a single standalone `Setup.exe`.

It is written in [twinBASIC](https://twinbasic.com) and inspired by the Script Editor of Wise Installation System 9: the same way of working, with a modern look.

![The Studio script editor with the Standard installer template open](media/screenshot.png)

## Status

This is version 0.10.1: a beta, close to a release candidate. Everything a typical installer needs is in place: you write a script in Studio, test-run it, compile it, and get an installer with your own dialogs, an uninstaller, and your product's name, version and icon. A manual comes with it: press F1 in Studio. What separates it from a release:

- It has not yet been tested on Windows 10.
- The script format is settling, but may still change in small ways.

## Change log

### 0.10.1 (2 December 2026)

- Fixed uninstall leaving behind an INI file, a text file or a binary file that the installer had created.

### 0.10.0 (2 December 2026)

- Added a manual: a guide and a page for every action, in a `help` folder that works offline. F1 in Studio opens it at the action in hand.
- Added Delete Directory.
- Added internet actions: Check HTTP Connection, Post to HTTP Server, Download File.
- Added Read/Write Binary File.
- Added dialogs that change while they are open: controls can be shown, hidden or greyed out by what the user chooses, texts follow what is typed, and a control can start with the cursor.
- Added registry data types Multi-String, QWORD and Binary.
- Added deleting a key or a section with Edit INI File.
- Added rules for replacing a file by its date. Installed files now keep their original date.
- Added a window state and a hotkey to Create Shortcut.
- Changed uninstall to take a directory out of the PATH again.
- Fixed registry numbers above 2147483647.

### 0.9.2 (2 December 2026)

- Changed the progress bar to follow the bytes written, so it moves during large files.
- Fixed slow building and installing of installers with thousands of files.

### 0.9.1 (1 December 2026)

- Added Windows services: Create Service, Start/Stop Service, Check Service.
- Added Register Font and Self-Register OCXs/DLLs.
- Added a setting for the name of the installer file.
- Added folders shared by all users: `%COMMON_PROGRAMS%`, `%COMMON_DESKTOP%`, `%COMMON_STARTMENU%`.
- Changed the Standard installer template to install into Program Files for all users.
- Added a warning in Studio before running a script that needs administrator rights.
- Fixed the slow start of the uninstaller, and of installers that ask for administrator rights.
- Fixed the title bar icon of the installer's windows.

### 0.9.0 (1 December 2026)

- Added a Settings window: product name, company, version, copyright, icon, administrator rights, compiler variables.
- Added pictures in dialogs.
- Added 16 actions, among them Call DLL Function, Check Configuration, Search for File, Read/Update Text File and Include Script.
- Added rules for replacing existing files, and handling of files that are in use.
- Added restart support.
- Added setting variables from the installer's command line.
- Added installers of up to 4 GB.
- Added icons for Studio and for installers.
- Changed dialog buttons: each stores a value in a variable of your choice.
- Changed variable names to always be in capitals.
- Fixed Create Directory, Delete File(s) and Rename acting on incomplete paths.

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

**Settings**, the gear at the end of the toolbar, holds what belongs to the installer as a whole. A switch says whether the installer asks for administrator rights. *Installer details* are the product name, company, description, version, copyright and icon that Windows shows for the installer file. An installer without an icon of its own shows a box with an arrow going into it. *Compiler variables* are values fixed when the installer is built: with `Compiler Variable If` they decide which lines and files go into the installer at all, so one script can produce several editions. Both are saved in the script file, and a script that needs neither never has to open the window.

Variable names are always in capitals, so they stand out in the listing; Studio fixes a name typed in lower case by itself.

**Setup** is that `.exe`. It runs the script line by line. It shows no screens of its own; everything the end user sees comes from an action in your script. It can carry files of any size up to the 4 GB that Windows allows a program file. `Setup.exe /S` runs silently, and `Setup.exe NAME=value` sets a script variable from the command line.

**Dialogs** are designed in Studio. Add text, text boxes, check boxes, radio buttons, drop-down lists, group boxes, and your own buttons; drag them into place and resize them with the mouse, or type their position and size. What the user enters goes into variables you name, and every button stores a value of your choice in a variable of your choice before it closes the window. A dialog can show a picture: a banner across the top, a tall picture down the left side, or one placed anywhere. Put several dialogs in a Wizard Loop and they become the pages of one window, with your Back, Next, and Cancel buttons doing what users expect.

**Templates** give you a head start. New in Studio offers a complete standard installer (a wizard that asks where to install, the file copy into Program Files, a Start menu shortcut for all users, and an uninstaller) and a set of example dialogs to copy from. They are ordinary scripts in the `templates` folder, so you can add your own.

**A progress bar** appears by itself while files are installed. It follows the bytes written, so it moves steadily through one very large file and through thousands of small ones alike. It can be switched off for a whole script or for single lines.

**Test runs** come in two kinds, besides running a script for real. *Simulate* carries out every action but sends all changes to a sandbox that is deleted afterwards, so you see what the installer would do without installing anything. *Walk through* skips everything that changes the computer, so you can check messages and branching in seconds.

**Stepping** works with all three: switch on Pause and the run stops before each line, with the line marked in the script and the variables and their values shown in a panel beside it.

**Administrator rights** are asked for when the installer starts, as most installers do. An installer that only writes to the user's own folders does not need them: turn the switch off in Settings and it starts without the Windows consent prompt. Compile then warns about any line that would need the rights.

**Uninstall** works from a log. A script that opens an install log has everything it creates recorded, and one more action lists the program in Windows with an uninstaller that undoes those records. Each file can be set to be removed always, kept when the user has changed it, or kept.

### Variables

A script keeps its values in variables.

- When an action asks which variable to set or test, type the bare name: `APP_DIR`. Names use letters, digits, and underscores.
- To use a variable's value, write it between percent signs: `%APP_DIR%`. This works inside any text field of any action.

Setup defines a set of variables before the script starts, such as `%PROGRAM_FILES%`, `%LOCALAPPDATA%`, `%DESKTOP%`, `%PROGRAMS%`, `%TEMP%`, and `%INST%` (the folder Setup was started from).

### Actions

| Group | Actions |
| --- | --- |
| Flow | If, ElseIf, Else, End, While (on a comparison or an expression), Label, Jump To, Include Script (another script file in place of the line), Compiler Variable If, Else and End, Halt Compilation, Exit Installation, Pause, Remark |
| Variables | Set Variable (with expressions such as `Len(NAME) + 1`), Get Environment Variable, Get Registry Key Value, Read INI Value, Get Temporary Filename, Parse String, Check If File/Dir Exists, Get System Information, Check Disk Space, Check Configuration, Check In-use File, Search for File, Find File in Path |
| Files | Install File(s) and Copy Local File(s) for single files, patterns, and whole directory trees, with rules for replacing an existing file (always, never, by version, by date, by size) and for files that are in use; Create Directory, Delete File(s), Delete Directory, Rename File/Directory, Edit INI File, Set File Attributes, Insert Line Into Text File, Read/Update Text File (a loop over the lines of a file), Read/Write Binary File |
| System | Edit Registry, Create Shortcut, Execute Program, Call DLL Function (with a parameter list, and results handed back in variables), Self-Register OCXs/DLLs, Register Font, Create Service, Start/Stop Service, Check Service, Add Directory to Path, Require Administrator |
| Internet | Check HTTP Connection, Post to HTTP Server, Download File |
| Uninstall | Open/Close Install.log, Add Text to Install.log, Register Uninstall |
| User interface | Custom Dialog, Wizard Loop, Set Progress Bar, Display Message, Prompt for Text, Prompt for Filename, Browse for Directory, Display Text File, Display Progress Message |

When an installer or uninstaller meets a file that is in use, it can install it at the next restart or force the overwrite. It sets the variable `%RESTART%`, which a script can also set itself, and asks the user at the end whether to restart now or later.

A dialog you design can change while it is open: a control is shown, hidden or greyed out by what the user chooses, such as a Next button that waits for the licence to be accepted.

The manual that comes with the programs explains all of this, with a page for every action: open `help\index.html`, or press F1 in Studio. [docs/script-format.md](docs/script-format.md) describes every action and its fields, and the `.uis` script file, which is plain text.

## Try it

Ready-to-run programs for 64-bit Windows 10 and 11 are on the [Releases](https://github.com/Ubehage/Ube-InstallMaster-TB/releases) page, so you do not have to build anything. Download `Ube-InstallMaster_<version>.zip` from the newest release and unzip it anywhere. The programs are not code-signed, so Windows may warn before running them.

1. Run `UbeStudio.exe`.
2. Open `samples\demo\demo.uis`. Or choose New and pick the Standard installer template to see a wizard.
3. Press **Compile**. Studio writes `samples\demo\demo.exe`.
4. Run `demo.exe`. It installs a readme file under your user profile, adds a Start menu shortcut, and lists itself as "Ube Demo" under Installed apps in Windows.
5. Uninstall it from Installed apps. Everything the demo created is removed.

## Building from source

You need Windows 10 or 11 and the twinBASIC IDE. The project is developed with Beta 1046.

There is one twinBASIC project per program in `src`: `Studio.twinproj`, `Setup.twinproj`, and `Runner.twinproj`. Open a project in the twinBASIC IDE, choose the win64 target, and build it. Studio looks for the Setup program under the name `UbeSetup.exe` in its own folder, so save Setup's build there under that name.

Each `.twinproj` contains everything it needs. The `.twin` and `.tbform` files in the folders beside them are the same source code as readable text, which is what you see when browsing the repository. The scripts that generate the projects from those files and run the tests are not part of the repository.

Programs built with the twinBASIC Community Edition show a twinBASIC notice for about five seconds when they start. That includes the installers you compile. A paid twinBASIC licence removes it.

### Source layout

| Folder | Contents |
| --- | --- |
| `src/Engine` | The script model, the interpreter, the actions, and the packaging. Shared by all three programs. |
| `src/Dialogs` | The message boxes and prompts an installer shows. |
| `src/Setup` | The installer program. |
| `src/Studio` | The script editor. |
| `src/Runner` | A console program that runs, checks, or compiles a script. |
| `src/*.twinproj` | The twinBASIC project of each program. |
| `projects` | The settings, manifest and icon of each project. |
| `samples` | An example installer script. |
| `templates` | The scripts that New in Studio offers. |
| `manual` | The sources of the manual. The finished pages are in `dist/help`. |
| `dist` | The released programs, with a copy of the templates and the manual. |

[docs/design.md](docs/design.md) explains the design, and [workplan.md](workplan.md) lists what is done and what comes next.

## Roadmap

In rough order:

- A test on Windows 10.

## Licence

Ube InstallMaster is released under the [MIT License](LICENSE). You may use it, change it, and share it, including in commercial work, without asking.

If it is useful to you, a voluntary donation is appreciated: use the **Sponsor** button at the top of the repository page.

## Relation to Wise

Wise Installation System was a product of Wise Solutions, later Altiris and Symantec. Ube InstallMaster is an independent project. It shares no code with Wise and does not read Wise script files. It borrows the idea that made the Wise Script Editor pleasant to use: a list of actions, and a script you can read like sentences.
