# Change log

What changed in each version of Ube InstallMaster, newest first. The text of a version here is the text of its release on GitHub.

### 1.3.0 (16 December 2026)

- Added **Zip compatible** to Settings (Installer tab). Ticked, the installer keeps its files as a zip archive, so zip programs, Windows' own zip folders and `tar` among them, can open it and unpack its files without running it. Each file is in a folder named after where the script installs it. The installer works as before and checks each file as it unpacks it. It uses the zip compression built into Windows 10 and 11, so compiling and installing are as fast as without it, or faster; the installer may be a little larger. Off by default.

### 1.2.0 (10 December 2026)

- Added Import to Studio's toolbar: pick a twinBASIC project, and Studio writes a script with the files its program needs, in a template or on its own. It reads the project's references, every `Declare ... Lib` and `CreateObject` in its sources (with `#If` taken into account), and the libraries the built program loads. Windows' own files are left out, and what it cannot settle is marked with a `Check:` remark.
- Added an add-in for the twinBASIC IDE, in the new `addins` folder. Its entry in the Add-Ins menu saves the project and opens it in Studio.
- Added a guide to the manual: "twinBASIC projects".

### 1.1.0 (10 December 2026)

- Added dark mode to Studio. It follows the light or dark setting of Windows, and changes with it. The new palette button on the toolbar chooses Follow Windows, Light or Dark, and Studio remembers the choice.
- Added a light and dark look to installers. Settings has a new choice, **Installer look**: Follow Windows (the default), Light or Dark. It covers the installer's dialogs, progress window and messages, and the uninstaller looks the same.
- Changed test runs in Studio (Run, Simulate, Preview) to show their windows in the script's look, so you see what your users will see.

### 1.0.0 (10 December 2026)

- Changed the version to 1.0.0: Ube InstallMaster is out of beta.
- Fixed large scripts using far too much memory: every script line took about 100 KB, whether it was a dialog or not. A script of 5,000 lines needed about 500 MB to open and 1.4 GB to compile; now it needs well under 100 MB, and opening, editing and compiling it is two to three times faster.
- Fixed Edit Registry with a QWORD: a number above 9223372036854775807 stopped the installer with "Overflow". Every 64-bit number up to 18446744073709551615 is now stored, a QWORD is read back without a sign as the manual says, and a fraction is refused with a clear message.
- Fixed dialogs whose controls overlap: in the installer, a control listed earlier covered a later one, the opposite of what the dialog designer shows. A later control is now drawn on top, as in the designer.
- Tested before release: every test suite; a script of 4,800 lines using every action; hundreds of edits in Studio with undo and redo, checked against the expected result; a dialog with 110 controls built in the designer; and a 400-file installer that was installed, uninstalled and rolled back.

### 0.99.0 (4 December 2026) - Release Candidate

- Changed the version to 0.99.0: this is the release candidate. Ube InstallMaster is complete, and this is the version meant to become 1.0.0. It is still called a beta until it has been in use for a while.
- Changed nothing in the programs themselves since 0.12.3. From here to 1.0.0 only faults are put right, and the script format stays as it is.

### 0.12.3 (4 December 2026)

- Changed the uninstaller's closing message: it now lists the files it could not remove because they were in use, and says whether Windows removes them at the next restart or whether they are yours to delete. Until now it only said that the program had been removed.
- Changed what happens to the folder of such a file: it is removed at the restart together with the file.
- Added the two texts for this to the English, German, Spanish and Danish language packs (`Left For Restart` and `Left In Use` under `Uninstalling`). A pack of your own shows them in English until you add them.
- Changed on the same day, under the same version number: the programs are now built with a twinBASIC licence. They no longer show the twinBASIC notice at start, and neither do the installers you compile with them.

### 0.12.2 (4 December 2026)

- Fixed the PATH after an uninstall or a cancelled installation: a PATH that ended with a semicolon lost it when the installer's directory was taken out again. It is now left exactly as it was.
- Tested on Windows 10: every test suite, an installation for all users through the consent prompt, a new version removing the old one there, and the uninstaller.

### 0.12.1 (4 December 2026)

- Fixed the language packs' `Translated By` line: it says Ube InstallMaster, as intended.

### 0.12.0 (4 December 2026)

- Added languages: an installer can carry more than English. Tick the languages on the new Languages tab of Settings; they are compiled into the installer, and what Setup says itself (the cancel question, the message after a rollback, the restart question, everything the uninstaller says) is said in the language in use.
- Added four language packs in a `lang-packs` folder beside the programs: English, German, Spanish and Danish. Each is a plain text file that you can change, and you add a language by adding a file. A text that a pack lacks is shown in English.
- Added the variable `LANGUAGE`, which holds the language in use and switches it when a script sets it, also from the command line (`Setup.exe LANGUAGE=German`). `LANGUAGE_NAME` is what the language calls itself, and `WINDOWS_LANGUAGE` what Windows is shown in.
- Added the action Select Language, which lets the user pick among the installer's languages.
- Added "Match the language of Windows" in Settings, off unless ticked: the installer starts in the language Windows is shown in, when it carries that language.
- Added texts of your own to language packs: a `variables` section in a pack beside your script makes `%TEXT_WELCOME%` and the like show the text of the language in use.
- Added the uninstaller's language: it speaks the language the installation ended in.
- Added a Compile warning for a language that lacks a text of your own which another language has.
- Changed what Compile says about an installer built with warnings: it starts "Built WITH 2 WARNINGS (read below)" and ends by saying so again, so it is not read as plain success.
- Changed the Dialog examples template: its list of languages stores into `MANUAL_LANGUAGE`, because `LANGUAGE` now switches the installer's language.
- Added a page to the manual: Languages.

### 0.11.1 (3 December 2026)

- Added the variables `INSTALLED`, `INSTALLED_NAME`, `INSTALLED_VERSION`, `INSTALLED_DIR` and `INSTALLED_FOR`: a script knows from its first line whether its product is on the computer already, under which name and version, in which folder and for whom. A new version can install where the old one is.
- Added "Remove the earlier version when this one is installed" in Settings, under Uninstall, off unless ticked. Once the new version is completely installed, the installer undoes what the earlier version's installer recorded and the new version does not use. A cancelled or failed installation leaves the earlier version as it was.
- Added a question at Save As: when a script with a Product ID is saved under another file name, Studio asks whether it is still the same product, and gives the new file an ID of its own when it is not.
- Added a Compile warning for a script that is set to remove the earlier version and has no Product ID.
- Changed the Standard installer template: a new version installs to the folder the old one is in.
- Added a page to the manual: Installing a new version over an old one.

### 0.11.0 (3 December 2026)

- Added rollback: an installation that is cancelled or fails is put back as it was. Installed files go, replaced and deleted files come back, and registry and INI values get what they held before.
- Added a question before cancelling: Cancel in a wizard or a prompt asks "Do you want to cancel the installation?" first.
- Added a message after a cancelled installation, "The installation was cancelled. Everything it had changed has been undone.", shown only when something had been changed.
- Added "Install for" in Settings: all users of the computer, which every script is unless it says otherwise, or only the user who installs. An installer for all users asks for administrator rights when it starts.
- Changed what turning off "Ask for administrator rights" does: the installer still asks while it installs for all users. A script from an earlier version that has it turned off opens as "only the user who installs", so its installer goes on not asking.
- Added the variable `ALL_USERS`, which a script can change to let the user choose, and `APP_PROGRAMS`, `APP_STARTMENU` and `APP_DESKTOP`, which are the Start menu and Desktop of whomever the installer installs for.
- Added getting administrator rights during an installation: when a script chooses all users in an installer that did not ask at the start, it asks before its first change and does not put its questions to the user a second time.
- Added a Product ID in Settings, which Studio makes. A new version replaces the entry under Installed apps even when the program has been renamed.
- Changed the Settings window to three tabs: Installer, Uninstall, Compiler variables.
- Changed the name of Open/Close Install.log to Stop/Resume Recording, with Stop Recording and Resume Recording. Scripts with the old names keep working.
- Added an option on Exit Installation for whether the changes made so far are undone: when the exit code is not 0, always, or never.
- Changed uninstall to be set up by the installer itself. The name, publisher, version and folder are in Settings, under Uninstall, and a script no longer needs Open Install.log or Register Uninstall. Scripts that have those lines keep working.
- Fixed Studio's button on the taskbar, which showed a plain window instead of Studio's icon.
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
