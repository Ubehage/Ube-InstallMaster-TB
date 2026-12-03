# Change log

What changed in each version of Ube InstallMaster, newest first. The text of a version here is the text of its release on GitHub.

### 0.11.0 (3 December 2026)

- Added rollback: an installation that is cancelled or fails is put back as it was. Installed files go, replaced and deleted files come back, and registry and INI values get what they held before.
- Added a question before cancelling: Cancel in a wizard or a prompt asks "Do you want to cancel the installation?" first.
- Added an option on Exit Installation for whether the changes made so far are undone: when the exit code is not 0, always, or never.
- Changed uninstall to be set up by the installer itself. The name, publisher, version and folder are in Settings, under Uninstall, and a script no longer needs Open Install.log or Register Uninstall. Scripts that have those lines keep working.
- Changed "Include uninstall support" in Settings to take effect: without it, a finished installation leaves no uninstaller and is not listed under Installed apps.
- Changed uninstall to give a registry or INI value back what it held before, when it still holds what the installer wrote.
- Added undoing of edits to files that were already on the computer: uninstall takes out a line the installer inserted, gives a replaced or updated line its old text back, and puts back bytes that were written over. Whatever was changed in the file since stays as it is.
- Added a box "Undo this when uninstalling" to the actions that change something, for work that should stay when the program is uninstalled.
- Fixed uninstall leaving behind the `.bak` copy made by Insert Line Into Text File.

### 0.10.2 (2 December 2026)

- Changed the name of the Walk test run to Preview. It runs the whole script to show its dialogs and its path, and does not perform any action that changes the computer; to stop at each line, turn on Pause first.
- Changed the toolbar to wrap onto more rows, a section at a time, when the window is narrow.
- Fixed a control of a dialog staying grey when it was enabled while hidden and shown afterwards.
- Fixed the folder chooser of a Browse Button opening as a window of its own, which could end up behind the dialog.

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
