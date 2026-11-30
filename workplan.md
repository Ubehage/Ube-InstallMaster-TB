# Ube InstallMaster work plan

Ube InstallMaster recreates the Script Editor of Wise Installation System 9 in twinBASIC: the author builds an install script from a list of actions, and `Setup.exe` interprets it. Read [CLAUDE.md](CLAUDE.md) and [docs/design.md](docs/design.md) first.

## Status

**Next task: `S-02`**, Studio editing (undo, clipboard, multi-select).

| Task | Status |
| --- | --- |
| F-01 · Build tooling with real compiler diagnostics | Done |
| F-02 · Script model, `.uis` format, variables, conditions | Done |
| F-03 · Interpreter with blocks, 30 actions | Done |
| F-04 · Compile to a standalone `Setup.exe` | Done |
| F-05 · Studio Script Editor, first version | Done |
| S-01 · Script view: colours, line numbers, keyboard, icon toolbar | Done |
| S-02 · Studio editing: undo, clipboard, multi-select | Ready |
| S-03 · Studio Test mode and step-through Debug | Pending |
| A-01 · Wildcards and directory trees in file actions | Pending |
| A-02 · Expressions in Set Variable and If | Pending |
| A-03 · Install log and uninstall | Pending |
| A-04 · Remaining everyday actions | Pending |
| D-01 · Custom Dialog and Wizard Loop | Pending |
| P-01 · Large payloads | Pending |
| P-02 · Include Script and compiler variables | Pending |
| P-03 · Command-line variables, clean-VM verification, signing | Pending |

## How to build and test

```powershell
.\tools\bootstrap.ps1        # once: fetches portable Node.js and the twinBASIC build harness into .build\tools
.\tools\build.ps1            # builds .build\bin\UbeRunner.exe, UbeSetup.exe, UbeStudio.exe; prints compiler diagnostics
.\tools\test.ps1             # runs tests\*.uis through the interpreter and compares with tests\*.expected
.\tools\test-package.ps1     # builds a Setup.exe, runs it silently, checks the installed files
.\tools\release.ps1          # all of the above, then copies the three programs to dist\ (committed)
.\tools\export.ps1 -Project Studio   # after editing src\Studio.twinproj in the IDE: writes the changes back to src
```

The build writes `src\Runner.twinproj`, `src\Setup.twinproj`, and `src\Studio.twinproj`. It stops if one of them was changed in the IDE and not exported. Source files use Windows line endings, as twinBASIC writes them.

`UbeStudio.exe` expects `UbeSetup.exe` beside it; Compile copies it and adds the script. Studio writes `name.exe` beside `name.uis`.

Programs built with the twinBASIC Community Edition show a five-second twinBASIC notice at start. That includes every `Setup.exe`. A paid twinBASIC licence removes it.

## Tasks

### S-01 · Script view (done)

Replace the plain list box with a drawn script view, taking the Wise listing as inspiration and giving it a modern look.

- Remarks, flow keywords (`If`, `Else`, `End`, `While`), and ordinary actions in distinct colours. A line-number gutter. Indentation guides for blocks.
- Lines with compile errors are marked in the view, not only in the Messages list.
- Keyboard: Enter edits, Delete deletes, Ctrl+Up/Down moves, Ctrl+S saves, Ctrl+N/O, F7 compiles, F5 runs. A type-to-find filter above the action palette.
- Refreshing after an edit must not flicker or lose the scroll position on a 2,000-line script.
- The command buttons at the top are plain text buttons. Give them a graphical look: a toolbar with an icon per command (owner request, 2026-11-30; not urgent).

**Done when** a 2,000-line script scrolls and edits smoothly and every command above works without the mouse.

### S-02 · Studio editing

Undo and redo. Cut, copy, and paste of script lines, within Studio and as `.uis` text on the clipboard. Selecting several lines to move, delete, or copy together. Find in script. A "comment out" toggle for a line.

**Done when** each operation round-trips through undo and the saved file.

### S-03 · Test mode and Debug

Wise has Test (run without installing files) and a debugger. Add a Test command that runs the script with file, registry, and program actions reported in Messages instead of performed. Add Debug: step one line at a time, show the current line in the script view, and show a live variable list.

**Done when** the demo script can be stepped from start to finish while watching `MAINDIR` change.

### A-01 · Wildcards and directory trees

`Install File(s)` and `Copy Local File(s)` take one file each today. Support `*` and `?` in the source and an "include subdirectories" field. Compile expands the source pattern into the packed file list. Add `Replace` policies for newer version and newer date.

**Done when** one script line installs a directory tree and the package test covers it.

### A-02 · Expressions

Wise's `Set Variable` can evaluate an expression, and `If` has an "Expression True" comparison. Add an expression evaluator with numbers, strings, comparison and logical operators, and the Wise string functions (`Left$`, `Mid$`, `Len`, `Instr`, `Before`, `After`, `UCase$`, `LCase$`, `Trim$`). `Samples\*.wse` in the Wise install directory show them in use.

**Done when** a test script covers every operator and function, including error messages for malformed expressions.

### A-03 · Install log and uninstall

Wise records each change in `Install.log` and ships `Unwise.exe`, which reads the log backwards. Follow that model: file, directory, registry, shortcut, and INI actions append to a log while it is open; add `Open/Close Install.log` and `Add Text to Install.log`; add an uninstall mode to Setup that replays the log and registers itself in Windows "Installed apps".

**Done when** the demo installs, appears in Installed apps, and uninstalls leaving nothing behind, while a file the user changed after install is reported and kept.

### A-04 · Remaining everyday actions

From [the Wise inventory](docs/wise-action-inventory.md): Get System Information, Search for File, Find File in Path, Set File Attributes, Insert Line Into Text File, Read/Update Text File, Display Text File, Radio Button Dialog, Prompt for Filename, Check Disk Space, Check Configuration, Self-Register OCXs/DLLs, Register Font, Create/Start/Stop/Check Service, Check In-use File, Reboot System, Add Directory to Path, Call DLL Function. Each needs a catalog entry, a handler, a section in the script format document, and a test script. `Edit Registry` and `Edit INI File` should accept a list of edits in one line, as in Wise.

16-bit, Windows 9x, floppy, BDE, and WinCE actions are not carried over.

### D-01 · Custom Dialog and Wizard Loop

The largest remaining piece. Setup needs a dialog renderer; Studio needs a dialog editor; the script needs `Custom Dialog`, `Wizard Loop`, and the control actions (`Set Control Attributes`, `Set Control Text`, `Set Current Control`). Design it in `docs/design.md` before writing code, including the modern default look and a default wizard template script for new projects. Ask the owner to review the design.

### P-01 · Large payloads

Each packed file is one resource compressed in memory, and resources are added with `UpdateResource`. Measure the practical ceiling, then choose between chunked resources and a payload appended after the executable image. Keep signing-after-packaging working.

### P-02 · Include Script and compiler variables

`Include Script` inlines another `.uis` at compile time. Compiler variables and `Compiler Variable If/Else/End` select lines at compile time. `Halt Compilation` fails a build with a message.

### P-03 · Command line, clean machine, signing

Setting variables from Setup's command line. Verifying an installer on a clean Windows VM under a standard user account. Authenticode signing after packaging.

## Handoff log

Entry format: date, task, what changed and where, how it was verified and the result, open issues, next step.

**2026-11-30 · Restart.** The earlier design (guided project views, a two-action list, a built-in Setup wizard) was discarded at the owner's request because it left out the scripting that the product is about. The owner chose: a Wise-style Script Editor, script-driven Setup screens, deleting the old code, and twinBASIC Forms. The Wise layout is an inspiration, not a design to copy: actions in a list, no user-written code, and a readable pseudoscript.

**2026-11-30 · F-01 to F-05 done.** New code is under `src/` (about 3,400 lines), with `tools/`, `tests/`, and `samples/demo`.

- *Build.* `tools/build.ps1` compiles through twinBASIC's `tbbuild.mjs` harness and prints diagnostics. All three programs build with 0 errors and 0 warnings on Beta 1046, win64. The IDE's `--buildAndExit64` flag is not used: it prints no errors.
- *Engine.* `tools/test.ps1`: 6 of 6 pass (flow, variables, files, registry, listing, invalid-script diagnostics). The expected outputs were reviewed by hand.
- *Package.* `tools/test-package.ps1`: 9 of 9 pass. A built `Setup.exe` run with `/S` from another directory installed four files byte for byte, including an empty file and a 3 MB file, and returned the script's exit code.
- *Studio.* Launched with the demo script and driven through its window: the listing and the generated properties dialogs (Display Message, Edit Registry, Create Shortcut, Install File(s)) were captured and inspected; inserting an action, a compile error selecting its line, Delete, Save, and Compile to `demo.exe` all worked.

Not verified: Studio's Run button, Open and Save As dialogs, Move Up/Down, Duplicate, and the Browse button were not exercised. Interactive Setup screens (message boxes, Prompt for Text, Browse for Directory, the progress window) compile but were only run in silent mode. Nothing has been run on a clean machine or under a standard user account. `samples/demo/demo.exe` has not been run.

Known toolchain quirks: a console project needs the same package references as a Forms project or the compile never settles; twinBASIC raises a spurious error 380 when a drop-down-list ComboBox is loaded into a control array (guarded in `ItemForm.LoadRowControls`).

The three VirtualBox guests and other build output from the discarded attempt (about 51 GB under `.build/`) were deleted on 2026-11-30 at the owner's request, along with its installer test logs in `%LOCALAPPDATA%\UbeInstallMaster`. P-03 needs a fresh clean-Windows guest.

**2026-11-30 · Owner review.** The owner looked at the result and approved it. One request for later: icons on the toolbar buttons, recorded under S-01.

**2026-11-30 · S-01 done.** The script listing and the toolbar are now drawn by two classes in `src/Studio`.

- `ScriptView`: line-number gutter, guide lines for nested blocks, remarks in green, flow keywords in blue, `%VARIABLES%` in purple, a red dot on lines with compile errors, mouse wheel and keyboard navigation. It draws only the rows on screen.
- `ToolbarView`: an icon and caption per command, with hover and pressed states and tooltips. The icons are glyphs from Segoe MDL2 Assets, the icon font that ships with Windows 10 and 11, so there are no image files.
- A filter box above the action list narrows it as you type. Enter inserts the first match.

Verified on the built program, driven through messages posted to its own windows and inspected in captures:

- The listing and toolbar render as described.
- Clicking a line, Up, Down, Page Down, Home, End, Enter to edit, and the Delete key all work in the script.
- The toolbar commands Compile, Duplicate, Delete, Move Up, Move Down, and Save act on the script. A duplicate followed by Delete and Save reproduced the original file exactly.
- Compile marks the failing line and selects it. The filter narrows the list.
- On a generated 2,000-line script a navigation key takes about 3 ms and an edit about 20 ms.
- All three programs build with 0 errors and 0 warnings. `tools/test.ps1` passes 6 of 6 and `tools/test-package.ps1` 9 of 9.

Not verified:

- The Ctrl and function-key shortcuts: Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+Shift+S, Ctrl+F, Ctrl+D, Ctrl+Up, Ctrl+Down, F5, F7. Posted messages cannot carry modifier keys, and typing into the owner's desktop session was not appropriate.
- Enter and Down inside the filter box, tooltips, the hover highlight clearing when the real mouse leaves the toolbar, flicker as seen by eye, and display scaling above 100%.
- Still unverified from before: Run, the Open and Save As dialogs, Browse, and interactive Setup screens.

Toolchain note: a control whose `.tbform` entry has a property value twinBASIC does not recognise is not created, with no diagnostic, and its first use fails with error 91. Set doubtful properties in code.

**2026-11-30 · Owner corrections: answer variables and variable names.** The owner found that `Display Message` could ask a question without recording the answer, and set two rules that now stand for every action (also in CLAUDE.md).

- An action with more than one outcome stores the outcome in a variable the author names. `Display Message` gained `Buttons` (OK, Yes/No, OK/Cancel, Yes/No/Cancel) and `Variable` for the button chosen. `Check If File/Dir Exists` gained `Variable` for Yes or No. All 30 actions were reviewed; the others either have one outcome or already store it.
- A field that names a variable takes the bare name only. `%NAME%` there used to be tolerated and is now refused by the properties dialog and by Compile, including in `If`, `ElseIf`, and `While`. `%NAME%` is expanded in every text field; only fixed choices, yes/no flags, and the compile-time `Source` are not text.

Also fixed: editing a line in Studio no longer reorders its fields in the script file, and `tools/test.ps1` passed a single extra argument one character at a time.

The host interface changed: `ISetupHost.ShowMessage` takes the button set and returns the button chosen. A script written before this change that used `Start Block=Yes` without `Buttons` now shows only OK and always runs its block; add `Buttons=Yes/No`. The demo, the tests, and the docs are updated.

Verified: all three programs build with 0 errors and 0 warnings. `tools/test.ps1` passes 7 of 7, with a new `declined` test that answers No and Cancel, and `tools/test-package.ps1` 9 of 9. In Studio, the Display Message dialog shows the new fields, refuses `%ANSWER%` with an explanation, accepts `ANSWER`, and saves the fields in catalog order. Not verified: the real message boxes with Yes/No/Cancel buttons in an interactive Setup or Studio Run.

Next: S-02. Undo is the first piece. Consider snapshotting the script text per edit before building anything finer; 2,000 lines serialize quickly.
