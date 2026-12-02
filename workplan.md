# Ube InstallMaster work plan

Ube InstallMaster recreates the Script Editor of Wise Installation System 9 in twinBASIC: the author builds an install script from a list of actions, and `Setup.exe` interprets it. Read [CLAUDE.md](CLAUDE.md) and [docs/design.md](docs/design.md) first.

## Status

**Next: a release, then `W-10`.** The gaps against Wise (G-01 to G-09) are closed and committed locally. The manual (H-01) was rewritten on 2026-12-02 after the owner rejected the first one; the rewrite is in the working tree, not committed, and waits for the owner to look at it. Both wait for the owner's word to go out as a version, with the README brought up to date. A test on Windows 10 and the checks listed as not verified in the handoff log remain.

| Task | Status |
| --- | --- |
| F-01 · Build tooling with real compiler diagnostics | Done |
| F-02 · Script model, `.uis` format, variables, conditions | Done |
| F-03 · Interpreter with blocks, 30 actions | Done |
| F-04 · Compile to a standalone `Setup.exe` | Done |
| F-05 · Studio Script Editor, first version | Done |
| S-01 · Script view: colours, line numbers, keyboard, icon toolbar | Done |
| S-02 · Studio editing: undo, clipboard, multi-select | Done |
| S-03 · Test runs: Simulate and Walk through | Done |
| S-04 · Step-through Debug | Done |
| A-01 · Wildcards and directory trees in file actions | Done |
| A-02 · Expressions in Set Variable and If | Done |
| A-03 · Install log and uninstall | Done |
| A-04 · Remaining everyday actions | Done |
| D-01 · Dialog model and Setup's renderer | Done |
| D-02 · Visual dialog designer in Studio | Done |
| D-03 · Wizard Loop and the progress bar | Done |
| A-05 · Restart support, replace rules, files in use | Done |
| D-04 · Dialog pictures and templates | Done |
| P-01 · Large payloads | Done |
| P-02 · Include Script and compiler variables | Done |
| P-03 · Command-line variables, clean-VM verification, signing | Done; signing dropped by the owner |
| G-01 · Delete Directory | Done |
| G-02 · Registry data types: Multi-String, Binary, QWORD | Done |
| G-03 · Edit INI File: delete a key or a section | Done |
| G-04 · Replace rules by file date | Done |
| G-05 · Create Shortcut: window state and hotkey | Done |
| G-06 · Uninstall takes a directory out of PATH again | Done |
| G-07 · Read/Write Binary File | Done |
| G-08 · Changing a dialog while it is open | Done |
| G-09 · Internet actions: check a connection, post, download | Done |
| H-01 · The manual: HTML help shipped with the program | Rewritten after the owner rejected the first; waits for the owner's look, and F1 is not yet seen on screen |
| W-10 · Test on Windows 10 | Open; the owner's |

## How to build and test

```powershell
.\tools\bootstrap.ps1        # once: fetches portable Node.js and the twinBASIC build harness into .build\tools
.\tools\build.ps1            # builds .build\bin\UbeRunner.exe, UbeSetup.exe, UbeStudio.exe; prints compiler diagnostics
.\tools\test.ps1             # runs tests\*.uis through the interpreter and compares with tests\*.expected
.\tools\test-package.ps1     # builds a Setup.exe, runs it silently, checks the installed files
.\tools\test-uninstall.ps1   # installs with a log and uninstalls, through the runner and as a packaged Setup
.\tools\test-modes.ps1       # Simulate and Walk through leave the machine untouched
.\tools\test-restart.ps1     # replaces a file that is in use; never restarts anything
.\tools\test-replace.ps1     # the Replace rules of the file actions
.\tools\test-fileedits.ps1   # Insert Line Into Text File in five encodings, Set File Attributes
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

### S-03 · Test runs (done)

Two kinds, as the owner specified: Simulate, which runs everything with all changes sent to a sandbox, and Walk through, which skips everything that changes the computer.

### S-04 · Step-through Debug (done)

Step one line at a time, show the current line in the script view, and show a live variable list. The owner wants debugging to come in the same two kinds as test runs, so stepping should work in Run, Simulate, and Walk through.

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

Done (2026-12-01): Check Configuration, Call DLL Function, Get System Information, Check Disk Space, Check In-use File, Search for File, Find File in Path, Set File Attributes, Insert Line Into Text File, Read/Update Text File, Display Text File, Prompt for Filename, Add Directory to Path. Reboot System is not carried over: setting the variable `RESTART` does its work, and asks the user first.

Self-Register OCXs/DLLs, Register Font, Create Service, Start/Stop Service and Check Service followed the same day; services await the owner's hands-on test. Lists of edits in `Edit Registry` and `Edit INI File` are not wanted: the owner chose one edit per line. Radio Button Dialog is covered by Custom Dialog.

16-bit, Windows 9x, floppy, BDE, and WinCE actions are not carried over.

### D-01 · Custom Dialog and Wizard Loop

The largest remaining piece. Setup needs a dialog renderer; Studio needs a dialog editor; the script needs `Custom Dialog`, `Wizard Loop`, and the control actions (`Set Control Attributes`, `Set Control Text`, `Set Current Control`). Design it in `docs/design.md` before writing code, including the modern default look and a default wizard template script for new projects. Ask the owner to review the design.

### P-01 · Large payloads

Each packed file is one resource compressed in memory, and resources are added with `UpdateResource`. Measure the practical ceiling, then choose between chunked resources and a payload appended after the executable image. Keep signing-after-packaging working.

### P-02 · Include Script and compiler variables

`Include Script` inlines another `.uis` at compile time. Compiler variables and `Compiler Variable If/Else/End` select lines at compile time. `Halt Compilation` fails a build with a message.

### P-03 · Command line, clean machine, signing

Setting variables from Setup's command line. Verifying an installer on a clean Windows VM under a standard user account. Authenticode signing after packaging.

### G-01 to G-09 · Gaps against Wise (owner, 2026-12-02)

The owner's rule for feature-completeness: "Keep any feature that is useful today, and ditch deprecated legacy-features." All 85 Wise actions were compared with the catalog; the owner wants every gap below closed. Each one needs its catalog entry or field, its handler, its section in `docs/script-format.md`, and a test script. An action with more than one outcome offers a result variable, and a new field that can hold a variable is covered by `UppercaseVariableNames`.

- **G-01 · Delete Directory.** An action of its own, apart from `Delete File(s)` (the owner's decision). Removes a directory with everything in it, or only when it is empty. It must refuse a path that is not full, and a drive's root.
- **G-02 · Registry data types.** `Edit Registry` writes Multi-String, Binary and QWORD besides the three it has; `Get Registry Key Value` reads them. The install log and uninstall are unaffected by the type.
- **G-03 · Edit INI File.** An `Operation` field: set a value (as now), delete a key, delete a section.
- **G-04 · Replace by date.** `Replace` rules that compare the existing file's date with the new file's, for `Install File(s)` and `Copy Local File(s)`. Listed in A-01 and never built.
- **G-05 · Create Shortcut.** Window state (normal, minimized, maximized) and a hotkey.
- **G-06 · PATH on uninstall.** `Add Directory to Path` records what it added in the install log, and uninstall takes it out again.
- **G-07 · Read/Write Binary File.** Read bytes at an offset into a variable, or write a variable's value there.
- **G-08 · Changing a dialog while it is open.** Wise has `Set Control Attributes`, `Set Control Text` and `Set Current Control`, run by the dialog's own event scripts. Dialogs here have no scripts, and `Show When` already covers showing and hiding. Design it in `docs/dialogs-design.md` first: enabling and disabling, changing a text, and the control that starts with the focus.
- **G-09 · Internet actions.** `Check HTTP Connection` and `Post to HTTP Server` from Wise, and a download action, which Wise did not have and installers use today to fetch prerequisites. Tests must not depend on the internet: serve from the local machine.

**Done when** each has a passing test script and all suites pass.

### H-01 · The manual (owner, 2026-12-02)

HTML pages in a `help` folder shipped with the program, opened from Studio with F1 and a Help button; F1 in an action's properties dialog opens that action's entry. The owner's words: "The help must be very helpful and informative, yet at the same time acknowledge that users are not noobs." So it assumes the reader knows Windows, the registry and what an installer does; it explains what is particular to InstallMaster, why something behaves as it does, and where the traps are.

The owner rejected the first version the same day: "The website is ugly. It is actually not very helpful, in my opinion. Be more friendly in the tone, and informative. I know I asked for a manual for those who already know why they need an installer, but still." The model for layout, structure and voice is the owner's own documentation of the UBE language (`C:\Users\Ubehage\vscodium\UBE\docs`), "written for noobs and pros alike": a viewer with a searchable topic tree beside the article, one page per reference entry with Overview, Details and Example, and many short guides.

Contents: About (what InstallMaster is, Studio and Setup); Learn (a first installer step by step, then short guides on variables, dialogs, files, Windows, uninstall, testing and building); one page for every action with every field explained, failure, test runs, uninstall, and an example with its result; an A–Z index; one page for every dialog control. `tools\build.ps1` builds `help\` beside the built Studio and `tools\release.ps1` copies it to `dist\`, as for `templates\`. Written after the G tasks.

**Done when** the owner accepts it, every action and control in the catalog has a page (checked by a script, so the manual cannot fall behind the catalog), and F1 opens the right page from Studio.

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

**2026-12-01 · S-02, A-01 and A-03 done.** The owner asked for as much as could be done without guidance.

*S-02, Studio editing.* Undo and redo (whole-script snapshots, 200 deep), cut, copy and paste of lines as `.uis` text on the clipboard, and a selection that can span several lines (Shift with click or arrows). Delete, Duplicate, and Move act on the whole selection. Undo, Redo, Cut, Copy, and Paste are icon-only toolbar buttons. Verified by driving the toolbar and comparing saved files: cut and paste moved a line, two undos restored the original, redo re-applied a delete, copy and two pastes appended two copies. Not verified: selecting several lines, because posted messages cannot hold Shift down, and the Ctrl shortcuts.

*A-01, patterns and trees.* `Install File(s)` and `Copy Local File(s)` accept `*` and `?` in the source file name, with `Include Subdirectories`. With a pattern the destination is a directory. The compiled script lists each packed file in a `Packed` field, so line numbers still match the source. `tests\tree.uis` covers it; `tools\test-package.ps1` installs a nested tree from a real Setup.exe (13 of 13).

*A-03, install log and uninstall.* `Open/Close Install.log`, `Add Text to Install.log`, and `Register Uninstall`; `Setup.exe /U <log>`; `UbeRunner uninstall <log>`. See the Uninstall section of the design. `tools\test-uninstall.ps1` passes 90 of 90 through the runner and as a packaged Setup removed by its registered quiet uninstall command, including a changed file being kept and the uninstaller's temporary copy deleting itself. The demo installs and uninstalls with nothing left behind. A first run of the test found a real race, the copy deleting files before the uninstaller had ended, which is why the copy now waits for its parent process.

Decisions made without the owner, to confirm or change: a file changed after installation is kept on uninstall (Wise deletes it); `Register Uninstall` is one high-level action where Wise scripts did it by hand; (the third, about administrator rights, was settled by the owner the same day; see the next entry).

Not verified: uninstall started from the Installed apps page in Windows Settings, the interactive question and report, and anything on a second machine.

*A-02, expressions (same day).* `ExpressionEvaluator` handles arithmetic, text joining, comparisons, `Not`/`And`/`Or`, brackets, and thirteen text functions. `Set Variable` gained `Operation=Evaluate Expression`; `If`, `ElseIf`, and `While` gained `Comparison=Expression True`. Variables in an expression are read by the evaluator, by name or as `%NAME%`, and are not expanded into the text first, so no value can break the expression. `tests\expressions.uis` covers every operator and function, conditions and a loop on expressions, and an error with its position; each result was checked by hand. The compiler requires a variable for an ordinary comparison and an expression for `Expression True`.

State at the end of this session: all three programs build with 0 errors and 0 warnings; `tools\test.ps1` 9 of 9, `tools\test-package.ps1` 13 of 13, `tools\test-uninstall.ps1` 90 of 90. Nothing was committed or pushed, and `dist\` still holds the build released before this session.

**2026-12-01 · Administrator rights.** The owner decided: ask only when needed, and never when the installer can run without them. `ScriptCompiler` works out the need from the script (design, "Administrator rights"), `WritePackage` stores it as resource 2, and Setup restarts itself elevated before the first line. The install log records it for the uninstaller. `Require Administrator` is the explicit action. Verified: `tests\elevation.uis` (reads do not count; a file written to a variable two steps away from `%PROGRAM_FILES%` is found at the right line), and `tools\test-package.ps1` 17 of 17, which reads the flag out of built installers. This change first broke `Register Uninstall` in packaged installers, removing a resource that was not there; the uninstall suite caught it and it is fixed (90 of 90).

Not verified, and it cannot be from an unattended session: the consent prompt itself, an elevated install, a declined prompt, and an elevated uninstall. The tests never run a flagged installer, because that opens the prompt on the owner's desktop.

Standing rule from the owner, 2026-12-01: at every milestone or completed plan step, update the README and push to GitHub. It is in CLAUDE.md.

**2026-12-01 · S-03 done, uninstall rules, licence.** Three decisions from the owner.

*Test runs come in two kinds.* `ScriptRunner.Mode` is `rmInstall`, `rmSimulate`, or `rmWalkThrough`. Simulate sends every change to the new `Sandbox` module; Walk through skips the actions the catalog marks as changing the computer. Studio has Simulate (F6) and Walk (F8) beside Run (F5); the runner takes `--simulate` and `--walk`. Every handler now routes its paths and keys through `Sandbox`, which returns them unchanged outside a simulation. Verified: `tests\simulate.uis` and `tests\walk.uis`; `tools\test-modes.ps1` (14 of 14) checks afterwards that no file, registry value, or Windows uninstall entry was created and that the sandbox is gone; a simulation started from Studio's toolbar listed its lines in Messages and created nothing. The full earlier suites still pass, which is the check that routing through `Sandbox` did not change real installations.

*Each file has an uninstall rule.* `Install File(s)` and `Copy Local File(s)` have `On Uninstall`: `Remove` (the default, always), `Keep If Changed`, or `Keep`. The rule is the fifth value of a File record. This replaces the earlier behaviour, where every changed file was kept. Verified in `tools\test-uninstall.ps1` (104 of 104) for all three rules, changed and unchanged.

*MIT licence.* `LICENSE` added; the README says so and points to the Sponsor button for voluntary donations.

Also: the build's check for IDE changes compared file times, which a git rebase resets, so it reported changes that were never made. It now compares content hashes. The toolbar's line-editing buttons are icon-only so that Simulate and Walk fit.

Not verified: F6 and F8, and the limits of a simulation on a script that deletes real files.

**2026-12-01 · S-04 done.** The owner chose the main window, with the variables in a side panel. `ScriptRunner` calls an optional `IStepControl` before each line; Studio's main form implements it. A Pause switch (F9) makes Run, Simulate, and Walk stop before each line; Next (F10), Run (F5), and Stop (Esc) drive a paused run. `ScriptView` marks the line about to run, and a Variables panel, shown while Pause is on, lists the script's variables newest first and then the standard ones. `ToolbarView` gained per-button usable and pressed states. To make room, the file commands are icon-only too.

Verified by driving Studio through its toolbar: with Pause on, a simulation of `tests\simulate.uis` stopped at line 1; seven presses of Next reached line 8 with that line marked and `INSTALLED = Yes` in the panel; Run then finished the script, with its 13 notes in Messages and nothing created on the machine. The four test suites pass unchanged. Stop ended a paused run with the message that it was stopped. Not verified: the F9, F10, and Esc keys.

**2026-12-01 · D-01 done; labels and jumps.** The owner reviewed the dialog design and decided six points, which are built into `docs/dialogs-design.md`: a free-form visual designer with pixel positions, buttons as controls, Back only in wizards, one picture per window in three placements, a progress bar that is on by default, and templates. D-01 was split into four steps.

*D-01, the model and the renderer.* A script line can hold controls (`control:` blocks in the file; `ScriptItem.Controls`). `DialogControls` defines eight control types with the catalog's classes, and holds the rules every host shares: which controls are shown, starting values, storing, what a button means. `DialogForm` in `src/Dialogs` renders a dialog from control-array templates. `ISetupHost.ShowDialog` is implemented by all three hosts; without a user, inputs keep their starting values and the default button stands in. `UbeRunner format` prints a script as it would be saved. Verified: `tests\dialog.uis` (every control, Show When, starting values from variables, Close and Cancel), an exact load-and-save round trip, and the real window run from Studio, captured and inspected; pressing a Radio Button and the Install button stored the expected values.

One thing learned: twinBASIC groups Radio Buttons by container but does not move a control's window into the container, and a visible Frame hides what is placed in it. So a Group Box is drawn on the form, and its hidden Frame is only the container that groups the Radio Buttons inside it.

*Labels and jumps*, asked for by the owner: `Label` and `Jump To`. The interpreter finds blocks by position, so a jump may enter or leave any block. `tests\jump.uis` covers forward, backward, out of a loop, and into a branch; Compile reports duplicate labels and missing targets.

Not verified: the Browse buttons of a dialog, Required, Password, and display scaling above 100%.

**2026-12-01 · D-02 done.** `DesignerForm` in `src/Studio` is the dialog designer, opened by editing or inserting a `Custom Dialog` line. Its surface is a drawing of the dialog made by the form itself, which keeps selecting and dragging simple; Preview shows the real dialog through `DialogForm`. The properties panel is generated from the control type definitions, as the action dialogs are from the catalog. A new dialog starts with a name, a title, and an OK button. The designer works on a copy of the line and returns it on OK. `Show When` now comes last among a control's properties.

Verified by driving the designer through its own window on `tests\dialog.uis`, then saving from Studio and comparing files: dragging the Text Box 40 pixels down changed only its `Top` (60 to 100); dragging the right handle of the Install button 40 pixels changed only its `Width` (88 to 128); two presses of the right arrow changed only its `Left` (296 to 298); adding a control and deleting it left nothing behind. Inserting a new Custom Dialog from the action list, adding a Label and dragging it, saved the dialog with its OK button and the Label at the new position. Captures of the designer were inspected.

Not verified: Shift with the arrow keys, resizing the dialog by its corner handle, Earlier and Later, Preview, editing in the properties panel by typing, and the remaining handles.

**2026-12-01 · D-03 done.** `Wizard Loop` opens a block whose `Custom Dialog` lines are pages. `ScriptRunner` keeps the lines of the pages shown so far; Back makes the script continue at the last of them, Cancel asks and stops with the wizard's exit code, and leaving the block by its `End` or by a jump closes the window. `DialogForm` shows a page without closing between pages: a window that stays open cannot be modal, so it waits for a button in a loop, as stepping does. `Set Progress Bar` and the `Progress Bar` field of the file actions switch the bar that `ProgressForm` now draws; the file actions report each file through `ISetupHost.ShowFileProgress`.

The console host can be told which button to press on each dialog (`--press=Next,Back,...`), which is how Back and Cancel are tested without a user.

Verified: `tests\wizard.uis` forward; `wizard-back` (Back from the second page re-runs the line between the pages; noted separately, Back from the last page goes to the page before it whatever lies between); `wizard-cancel` (the question, then exit code 9). In Studio the pages of the wizard replaced each other in one window, and the progress bar was captured during a simulated install.

A bug found by looking at the real window: a Radio Button that starts selected lost its selection when the next Radio Button was created. Selections are now applied after all controls exist.

Not verified: the wizard window's close box, Cancel answered with No, the progress bar's text and file name while a large install runs, and `Set Progress Bar Off` as seen on screen.

**2026-12-01 · Templates done (first half of D-04).** New in Studio opens `TemplateForm`, which lists the scripts in the `templates` folder beside Studio with the text of each one's first Remark. A script started from a template is new and unsaved. `tools\build.ps1` copies `templates\` beside the built Studio and `tools\release.ps1` copies it to `dist\`.

Two templates: *Standard installer* (wizard of Welcome, Destination, and Ready; install log; `files\*.*` with subdirectories; optional Start menu shortcut; Register Uninstall; a Finished dialog) and *Dialog examples* (a licence with accept and decline buttons, a radio-button choice in a group box, and an options page with a field that shows only for one choice).

A walk-through no longer needs the files a script installs (`ScriptCompiler.WithoutSourceFiles`), so a template can be walked through before its `files` folder exists.

Verified: both templates in the console; the chooser and the three wizard pages captured in Studio during a walk-through; and an installer built from the standard template with two sample files, installed silently, checked (files, subdirectory, shortcut, Windows uninstall entry), and removed by its own uninstaller with nothing left.

**2026-12-01 · Restart, replace rules, files in use (A-05).** Asked for by the owner. `RESTART` is a standard variable, 0 at the start; a script may set it, and the file actions set it when they meet a file in use. `ScriptRunner.OfferRestart` asks through `ISetupHost.ConfirmRestart` when a script ends without an error; exit code 3010. The uninstaller leaves files in use for Windows to delete at the next start and asks too. `Install File(s)` and `Copy Local File(s)` share `PlaceFile` in `ActionsFiles`: eight `Replace` rules (always, never, three by version through the new `FileVersions` module, three by size with a `Size` field), `Force Locked Files` (off by default) and `Replace At Restart` (on by default, as the owner asked).

A decision the owner may want to revisit: `Replace At Restart` needs administrator rights (`MoveFileEx` writes under `HKEY_LOCAL_MACHINE`). An installer without them fails that line with a message that says so, instead of quietly forcing the overwrite or asking for rights for every script that installs a file.

Verified: `tools\test-replace.ps1` 22 of 22 (every rule both ways, for both actions, and no staged file left behind), `tools\test-restart.ps1` 13 of 13 without administrator rights (both options off; the default; forced overwrite of a running program), `tests\restart.uis`. Not verified: the swap at restart itself and the restart, which need an elevated run and a real restart; and the restart question as `DialogHost` shows it.

**2026-12-01 · Pictures in dialogs (second half of D-04).** A Custom Dialog line has `Picture`, `Picture Layout` (Header Banner, Left Side, Custom) and four numbers for the Custom layout. `ScriptCompiler.PackPicture` adds the file to the payload and names it in `Packed Picture`. `IPayloadSource.PictureOf` hands the interpreter a file on disk: the author's own file in Studio and the runner, a file unpacked to `%TEMP%` in Setup, removed again by `RemoveTemporaryFiles` when the script ends. `ISetupHost.ShowDialog` passes the path on. `PictureFiles` (`src/Dialogs`) reads the size and draws with GDI+, for `DialogForm` and for the designer, which has a `...` button for choosing the file.

Verified: `tests\picture.uis` and `tests\picture-check.uis`; `tools\test-package.ps1` 19 of 19 (the picture is packed once; a silent run passes the dialog over and leaves nothing in `%TEMP%`); the three layouts captured from Studio's Run and from a packaged `Setup.exe`, and the designer's surface with a picture and with a missing one; a packaged run closed dialog by dialog left no unpacked picture behind. `tools\make-test-pictures.ps1` draws the two test pictures. Not verified: the designer's `...` button (it opens the Windows file chooser), Preview with a picture, and display scaling above 100%.

Found and fixed on the way: Studio started with a script path written with forward slashes, or a relative one, did not find the files beside the script. `FullPath` moved from the runner to `TextFiles` and Studio uses it for its command line.

**2026-12-01 · First batch of A-04.** Seven actions, each with a catalog entry and one handler: `ActionsInformation` (Get System Information, Check Disk Space, Check In-use File, Search for File, Find File in Path), `ActionsText` (Insert Line Into Text File), and Set File Attributes in `ActionsFiles`. The two that change files count as changing the machine for test runs. Check Disk Space differs from Wise, which works on a component list this product does not have: it takes a path and a number of kilobytes.

Verified: `tests\information.uis`; `tools\test-fileedits.ps1` 23 of 23 (a file keeps its encoding and line ends in UTF-8, UTF-8 with a mark, UTF-16 and the system code page; attributes by pattern and in subdirectories); Check In-use File on a running program in `tools\test-restart.ps1` (14 of 14). Not verified: Search for File over whole drives, which is the default and may be slow; drive types other than Fixed.

**2026-12-01 · Second batch of A-04.** Read/Update Text File is a loop (`brLoop`); its state per script line is a `TextLineLoop` kept by `ActionsText` and cleared when a script starts. It is not marked as changing the machine, because a skipped loop opener would never end; the handler itself leaves out the saving in a walk-through. Display Text File builds a Custom Dialog in code and shows it through `ISetupHost.ShowDialog`, so it needed no form. Prompt for Filename added `ISetupHost.BrowseFile`. Add Directory to Path reads the value unexpanded (`ReadRegistryValue` gained `asStored`) and tells running programs with `WM_SETTINGCHANGE`.

Verified: `tests\textfile.uis` (a missing file, reading, updating one line, a loop inside a loop, a file with percent signs shown unchanged) and `tests\path.uis`, which runs as a simulation only and left the real PATH as it was. The Display Text File window was captured from Studio. Not verified: Prompt for Filename's file chooser on screen, and Add Directory to Path run for real, for either scope.

The rest of A-04 needs the owner: services, fonts and self-registration need administrator rights to try, which a test here cannot get without the Windows consent prompt; Call DLL Function and the lists of edits need a decision on how the author enters them.

**2026-12-01 · Buttons redefined by the owner.** Every Push Button stores its `Value` in its `Variable` and closes the window; nothing else. The owner's three answers: a button keeps a `Wizard Role` (None, Back, Cancel); browsing is a control of its own, `Browse Button`; every button stores the inputs except Back and Cancel. The dialog's own `Variable` and the button's `Action` and `Target Variable` are gone. `ISetupHost.ShowDialog` now returns the wizard role of the button, and `DialogControls.PressButton` stores the value for every host. The templates and test scripts were converted; a script written before this needs its buttons given a variable by hand, since Compile reports the old fields as unknown.

Verified: the dialog and wizard tests store the same values and take the same paths as before, and the packaged and uninstall suites pass. The Browse Button and the designer's button properties were looked at in Studio.

**2026-12-01 · Hands-on checks by the owner.** Three scripts under `testsmanual` were written for the areas an unattended session cannot reach, and the owner ran all three and reported no issues. `1-screens.uis`: a dialog with a header picture, a Browse Button of kind File filling a text box while the window stays open, the values a Push Button stores, Prompt for Filename's save chooser, and Display Text File with a long file. `2-restart.uis`, compiled and run with administrator rights: a running program replaced at the next restart (`RESTART` is 1, `busy.exe.new-1` beside it), the restart question, and the swap after a real restart. `3-path.uis`: Add Directory to Path for the current user, for real.

Still not confirmed one by one: the designer's `...` picture button and Preview with a picture (asked for alongside script 1, not reported on separately), display scaling above 100%, and Add Directory to Path for All Users.

**2026-12-01 · Owner's decisions on the open questions.**

- *Install at the next restart and administrator rights.* A file line with `Replace At Restart` on makes the installer ask for administrator rights; the owner's words: "When a file is marked as overwrite on next reboot or other script-items that may require admin, the installer must be built with admin-rights." `ScriptCompiler.NoteAdministratorNeed` does this. The field is on unless turned off, so every installer with a file line now asks for the rights unless its author turns the field off on each one. That consequence was reported to the owner; the default was the owner's own earlier choice and is unchanged. `tests\package\package.uis` and `tests\uninstall\uninstall.uis` turn the field off, because the suites must never run an installer that opens the consent prompt.
- *Services, Register Font, Self-Register OCXs/DLLs.* Later, when the owner has time to test them.
- *Lists of edits in Edit Registry and Edit INI File.* No: one edit per line stays.
- *Call DLL Function.* The owner wants a parameter editor (a grid with add, remove and move), knowing that it is a form of its own. This is the one agreed exception to the rule that an action needs no form.

Verified: `tools\test.ps1` passes; `tools\test-package.ps1` has two new checks (a default file line is reported and flagged).

**2026-12-01 · Call DLL Function.** `ActionsDll` loads the DLL and calls through `DispCallFunc`; `DllArgument` owns the storage of one parameter while the call is made; `DllParameters` reads, describes and checks the `Type|Pass|Length|Value` lines for the runner, the compiler and Studio. A new field kind, `fkParameters`, shows the list as sentences in the properties dialog with an Edit button that opens `ParameterForm` (list, Add, Remove, Move Up, Move Down, and editors for the selected parameter). A test run leaves the call out, like Execute Program.

Verified: `tests\calldll.uis` calls seven functions of kernel32 (numbers in, Unicode and ANSI text in, text handed back in a buffer both ways, a number by pointer, no parameters, a 64-bit result, a null pointer, no result) and ends on a function that does not exist; `tests\invalid.uis` has four badly formed parameters. In Studio the properties dialog and the editor were captured: Add, Move Up, and a change of buffer length that the list followed. Found on the way: giving a list row a new text takes the selection off it, so the editor selects it again. Not verified: typing in the Value box by hand, Remove and Move Down, a DLL of the author's own, and a 32-bit DLL (the message for it is written but was not seen).

**2026-12-01 · Command-line variables (first part of P-03).** `Setup.exe NAME=value` sets a variable before the script starts. `CommandLine` (`src/Engine`) splits the command line, finds switches and defines the variables; Setup's own switch reading moved there and now works on whole arguments, so a value that contains `/S` is no longer taken for the switch. The console runner uses the same splitter.

Verified: `tools\test-package.ps1` starts the packaged installer with a quoted value containing ` /S`, a plain one, and an argument that is not a name, and reads the values back from the file the script wrote. Not verified: the command line passed on through the consent prompt.

**2026-12-01 · P-01, large payloads.** Measured first, with random files. As resources: one file of 900 MB and two of 700 MB built and installed, with peak memory near twice the payload (2.8 GB for 1.4 GB of files); three of 700 MB ended the build with an access violation and no message; one file of 2.1 GB was refused. Chosen: the files now follow the program image as a streamed payload (`SetupPackage`; format in `docs/design.md`), written and read in 4 MB blocks through the new `BinaryFile`. The script and the administrator flag stay resources. `WriteBareStub` copies the program image alone and clears the header's pointer to a signature. Three places that read a file's size with `FileLen` now use `FileSizeOf`, which is right above 2 GB.

Verified, after the change: 900 MB, 3 x 700 MB, one file of 2.1 GB and one of 3.9 GB all build and install byte for byte with a peak of about 50 MB on both sides (3.9 GB: 94 s to build, 7 s to install). 4.5 GB of files is refused by the build with exit code 2; the text of its message was not read. A packaged installer signed with a throwaway self-signed certificate (made in the owner's personal store for the test and deleted again) still installed its files, and the signature still read afterwards. The package and uninstall suites pass, and the package suite's large file now spans three blocks. Not verified: an uninstaller written by a signed installer; a file above 4 GB installed with Copy Local File(s); progress shown while one very large file is unpacked (the bar moves per file, not within one).

**2026-12-01 · Check Configuration.** In `ActionsInformation`, shaped like Check If File/Dir Exists: a requirement, whether the test holds when it is met or not met, and what to do then. Requirements: administrator rights, a Windows version, Windows Server, memory, screen width and height. Compile asks for a value where the requirement compares.

Verified: `tests\configuration.uis` (version comparison both ways, a block that runs and one that does not, a message, an abort with exit code 1); the properties dialog was captured from Studio. Not verified: Administrator Rights with the rights, and Windows Server on a server; both are only run for an answer of Yes or No.

**2026-12-01 · Include Script (first half of P-02).** `ScriptIncludes.ExpandIncludes` replaces each Include Script line with the lines of its file before a script is compiled or run, so the interpreter and Setup never meet one. An included line carries the main script's line that brought it in (`ScriptItem.SourceLine`) and its own file and line; the compiler, the runner's notes and errors, and Studio's line marker report the main script's line, with `In file, line n:` in front of the message. Relative source files and pictures of included lines are made full paths from the included script's folder. `ScriptCompiler.ExpandedScript` is what Studio's test runs now run; the console runner's `run` expands too.

Found on the way and fixed: Create Directory, Delete File(s) and Rename File/Directory accepted a path that was not full and acted on it from the directory the installer was started in. They now stop the script, as the other file actions did.

Verified: `tests\include.uis` (an include inside an include, a file found beside the included script, a jump from the main script into included lines and back, a runtime error reported at the include line) and `tests\include-bad.uis` (a missing file, no file, a script that includes itself, mistakes inside an included script). In Studio, Compile on the second script listed the five errors and marked the four include lines, and the properties dialog was captured. Not verified: the line marker while stepping through included lines in Studio; a compiled installer built from a script with includes is covered only through the compiler's errors, not by running one.

Compiler variables, Compiler Variable If/Else/End and Halt Compilation are not started: where compiler variables are defined and how Compile asks for them is the owner's choice.

**2026-12-01 · Settings: compiler variables and installer details (rest of P-02).** The owner's decisions: compiler variables are "a section in Settings. Easily found, but silently invisible for those who don't care", and "the user should be able to edit the executable installers metadata, like product name and author and such." My reading of that, which the owner saw before it was built: one Settings window in Studio, opened by a gear button at the end of the toolbar, with both sections, saved as a `settings` block in the script file.

- *Storage.* `InstallScript.Settings` is a `ScriptItem` parsed from and written as the block; `ScriptSettings` reads and writes its fields. Changing settings goes through Studio's undo like any change.
- *Compiler lines.* `CompilerLines.PrepareScript` settles Compiler Variable If/Else/End and Halt Compilation, puts compiler variables into source names, and calls `ExpandIncludes`; `ScriptCompiler` and the console runner's `run` use it. Every line it keeps knows its line in the main script. `ScriptRunner.Run` defines the compiler variables as ordinary variables unless the command line already set them. `UbeRunner build` takes `NAME=value` overrides.
- *Installer details.* `VersionResource` builds a version resource from the settings and `WritePackage` puts it in place of the stub's.

Fixed on the way: after Include Script, a line of the main script below an include was reported with its place in the expanded script, not its own line. `IncludedPlace` and `MainLineOf` now work from what each line remembers.

Verified: `tests\compilervars.uis` (kept and left-out blocks, nested both ways, a block on an expression, a source named by a compiler variable, the values at run time, and an error reported at its own line 25 after eleven lines were taken out above it) and `tests\compilervars-bad.uis`; `tools\test-package.ps1` reads product name, company, version and description back from a built installer, checks that left-out lines pack no files, that a build-time override reaches Halt Compilation, and that an installer without details keeps Setup's. In Studio the Settings window was captured with the test script's values, a compiler variable was removed, and OK marked the script as changed. Not verified: typing into the boxes by hand, Add / Change, undo of a settings change, how the consent prompt and the file's Properties page show the details, and the details on an uninstaller.

My own choices, open to change: the gear has no caption because the toolbar is full at the window's starting width; a compiler variable is written `%NAME%` like any other, not Wise's `%_NAME_%`; Compile does not ask for values each time.

**2026-12-01 · Capitals for variable names, and the installer's icon.** The owner's words: "Variables should all be uppercase. It makes them easier to read against other text, in my mind. If the user writes a variable in lowercase, it must be fixed automatically." And: "Yes, I would like an icon field for the installer. We will also make a default installer-icon." The gear button without a caption was approved as it is.

- *Capitals.* `VariableNames.UppercaseVariableNames` goes through a script by the catalog: variable fields, `%name%` in texts, paths and source names, variables in expressions (not words in quotes, not And/Or/Not, not functions), the variables of DLL parameters, the controls of dialogs, and compiler variables. Label names are left alone; that is my choice, since the owner spoke of variables. Studio applies it after every change and when a script is opened; an opened script that needed it is marked as changed and a message says so. `ScriptVariables` keeps names in capitals, so the Variables panel shows them that way for any script. The interpreter is as indifferent to case as before.
- *Icon.* Settings has an `Icon` field with a Browse button. `IconResource` checks the `.ico` file and puts its pictures in place of the stub's icons; `ProgramResources` lists and removes a program's resources of a type, and `VersionResource` now uses it too. The compiler hands the icon's path to `WritePackage` and takes the field out of the compiled script, so the author's path does not travel in the installer.

Verified: `tests\capitals.uis` through the runner's new `capitals` command (every kind of place, and the things that must stay as they are); `tools\test-package.ps1` reads the centre of the icon Windows shows for a built installer and finds the test icon's red, finds none in an installer without an icon, and checks that the icon's file name is not inside the installer; a file that is not an icon is refused by Compile; the installer with the new icon runs. In Studio, opening the lower-case test script showed the listing in capitals with the message, and the Settings window was captured with the icon row. Not verified: the Browse button of the icon row, an icon with classic (non-PNG) pictures, and typing a lower-case name into a dialog by hand (it goes through the same function when the dialog closes).

Later the same day the owner put three icons from the 2000s in `media` (`go.ico`, `mem.ico`, `exit.ico`; 4-bit, 8-bit and 32-bit classic pictures, none stored as PNG; not published). An installer built with each shows that icon in Windows and runs, which settles the classic format.

**2026-12-01 · The default installer icon.** The owner chose, from three sketches, a cardboard box with a blue arrow going down into it. `toolsmake-icons.ps1` draws it in eight sizes (16 to 256; below 32 a simpler drawing on whole pixels) and writes `projectsSetupResourcesICON#1.ico`, which twinBASIC builds into Setup as its icon. Every installer without an icon of its own shows it, and so does the uninstaller. Verified: the icon Windows shows for the built `UbeSetup.exe` has the box's colour, and the package suite still finds the test icon on an installer that names one and not on one that does not. Not verified: how it looks in Explorer, the taskbar and the consent prompt on the owner's screen. Open: the windows Setup shows still carry twinBASIC's form icon.

**2026-12-01 · Studio's icon, and the README's status.** The owner approved the same box with the lines of a script on its front for Studio. `tools\make-icons.ps1` now draws both icons and writes `projects\Studio\Resources\ICON\#1.ico` too. `ProgramIcon.ShowProgramIcon` (`src/Dialogs`) gives a window the program's first icon resource; Studio's main window uses it. At 16 pixels the two icons differ only by two thin lines, which the owner was told. The owner also said the program is "no longer a Beta Preview" but "almost release-candidate in beta": the README's title and Status section now say so, and list what still separates it from a release.

**2026-12-01 · Name, version and signing, decided by the owner.** The owner's name is Ube Hage and the company name is Ubehage; the version is 0.9.0 now and 1.0.0 at release; there is no code-signing certificate yet ("It may come later"), so the programs are released unsigned. The three files under `projects\<Program>\Settings` now carry company `Ubehage`, `Copyright © 2026 Ube Hage`, version 0.9.0.0, and each program's name as product name and description. Verified by reading the details back from the three built programs. Two things to know: twinBASIC writes the version's text as `0.09`, in the manner of VB6, while the numbers are 0.9.0.0; and an installer whose script gives no details of its own shows these, Ubehage's, in its file properties.

**2026-12-01 · Administrator rights become a switch in Settings.** After the demo and the template were found to ask for consent, the owner decided: "I think we should add it as an option. It will be On by default. If the user turns it off, they will be given a warning/info that some features won't work properly." My reading: one switch per script, in Settings, for whether the installer asks for administrator rights. This replaces both the earlier automatic decision and the rule of the same day that a file line with install-at-restart makes the installer ask.

- `ScriptSettings.AsksForAdministrator` reads `Administrator Rights` (only `No` is stored). `ScriptCompiler.SettleAdministratorRights` makes the installer ask when it is on; when it is off, every line found by `NoteAdministratorNeed` becomes a warning (`Warnings`, `WarningLines`), which the runner prints and Studio lists after Compile without stopping the build.
- `SettingsForm` has the check box; turning it off shows what will not work and asks to confirm.
- `ActionsFiles.PlaceFile`: when Windows refuses to install a file at the next restart for lack of rights, the file in use is moved aside instead.
- The demo, the Standard installer template, and the scripts the suites build and run have the switch off: they install for the current user, and a suite must never open the consent prompt. The two `Replace At Restart=No` lines added to the demo and the template earlier the same day are gone again.

Verified: `tests\elevation.uis` (the warning names line 12 and nothing else); `tools\test-package.ps1` (a script that says nothing is built to ask and carries the flag; with the switch off the line is warned about and there is no flag); `tools\test-restart.ps1` 16 of 16, where the default on a running program, without rights, now moves it aside and returns 3010; the uninstall suite. The Settings window was captured with the check box. Not verified: the confirmation shown when the box is unticked, an installer built with the switch on actually asking (that opens the consent prompt), and the swap at restart from such an installer (the owner ran that path by hand earlier with `Require Administrator`).

Verified afterwards with the owner at the consent prompt: an installer built with the switch on (the default), started with `/S` and a variable on its command line. Accepted: it ran with administrator rights, wrote a file into Program Files and deleted it again, received the variable through the prompt, and returned the script's exit code 7. Declined: exit code 1, nothing written. The confirmation that Settings shows when the box is unticked was captured from Studio. Not verified: answering that confirmation with Cancel, which should tick the box again. The owner saw the file's name, `ConsentTest.exe`, in both prompts and not the product name from Settings: that is what Windows does for a program that is not signed, and `docs/script-format.md` now says so instead of promising the product name there.

Also this day, at the owner's request: `media\screenshot.png` was replaced by a new picture of Studio with the Standard installer template open, at 1104 by 892 so that 41 of the actions show (the old picture is kept in the session's scratch folder only); and the README has a Change log section, with 0.9.0 as its first entry.

**2026-12-01 · Releases on GitHub; 0.9.0 published.** The owner asked for releases with two files, named `Ube-InstallMaster_<version>.zip` and `Ube-InstallMaster_<version>_source.zip`, and a version that rises with each release. Agreed with the owner: three numbers (0.9.0, 0.9.1, ... 1.0.0 at the end of the beta); a release only on the owner's word, not on every push; the console runner and the scripts in `tools` and `tests` in neither file. `tools\publish.ps1` checks that the commit is clean and pushed, that `dist` is newer than the last source change, that the programs and projects agree on the version, that the README's change log has its entry and that it was not released before; then it builds the two files, and with `-Publish` tags and releases. The program file was unzipped to a fresh folder and its Studio compiled the demo.

Version 0.9.0 was published as a pre-release from commit `720611c`, tag `v0.9.0`: https://github.com/Ubehage/Ube-InstallMaster-TB/releases/tag/v0.9.0. On that first run the script stopped after pushing the tag, because it took git's progress output for an error; the release was then created by hand from the same two files, and the script's git helper was corrected. The corrected path has not been run end to end yet.

**2026-12-01 · Four answers from the owner, and the last actions of A-04.** The owner's answers: "Title bars should show the installer's icon, not TwinBASIC's." "Yes, installer file names are meant to be fully customized. Keep the current behavior as default." "Yes, keep labels as they are." And of the Standard installer template: "Switch that and make it a traditional installer." The owner also asked for the change log to be "more concise and less internal/technical. Something like 'Fixed removing files', 'Added installing this particular service'"; both entries were rewritten that way, and new entries are to be written so.

- *Icons.* `DialogForm`, `PromptForm` and `ProgressForm` call `ShowProgramIcon` before they show.
- *Installer file.* Settings field `Installer File`; `ScriptSettings.InstallerPath` gives Compile the path, and the field is kept out of the compiled script.
- *Template.* It installs to `%PROGRAM_FILES%`, puts its shortcut in `%COMMON_PROGRAMS%`, registers for all users, and asks for administrator rights. `COMMON_DESKTOP`, `COMMON_STARTMENU` and `COMMON_PROGRAMS` are new standard variables and count as protected places.
- *Actions.* `ActionsServices` (Create Service, Start/Stop Service, Check Service, and `RemoveService` for uninstall) and `ActionsRegistration` (Self-Register OCXs/DLLs through Windows' regsvr32, Register Font). The install log has three new records, `Service`, `Registered` and `Font`, which `Uninstaller` undoes. The four that change something are left out of test runs.

Verified: `tools\test-registration.ps1` 10 of 10, for real and without administrator rights: a test library built by `tools\make-test-library.ps1` (an ActiveX DLL that registers itself for the current user) is installed, registered, created and called from another process, and a font is registered for the current user under a given name and under its file's name; uninstall from the log unregisters, takes the fonts out and removes every file. `tests\services.uis` and `tests\services-font.uis` cover Check Service on a running and a missing service, starting and stopping a missing one, and the refusals. The Settings window and the Create Service dialog were captured. Not verified: creating, updating, starting, stopping and removing a service, which need administrator rights (`tests\manual\4-services.uis` and `5-after-uninstall.uis` are for the owner); Register Font for all users; a 32-bit library; the icon in the title bars, the installer file name through Studio's Compile, and the template as a whole, on screen.

**2026-12-01 · Services verified by the owner.** The owner compiled `testsmanual-services.uis`, ran the installer with administrator rights, uninstalled it from Installed apps and ran `5-after-uninstall.uis`: "they both succeeded." That covers Create Service (created, then updated), Check Service, Start/Stop Service on a real service, and the removal of the service at uninstall. With that, every action of A-04 has been run for real. Still not verified: Register Font for all users, and a 32-bit library.

**2026-12-01 · Run in Studio and administrator rights.** The owner pressed Run on the services test in a Studio without the rights and got a clumsy message. `ActionsServices.OpenManager` now says plainly that changing a service needs administrator rights, and Studio asks before a real run of a script that has lines needing the rights when Studio itself lacks them (`ScriptCompiler.HasLinesNeedingRights`), pointing to Compile, Simulate and Walk. The question was captured from Studio.

**2026-12-01 · Clean machine, and the slow uninstaller.** The owner ran the programs in a new clean Windows 11 guest: Studio starts, the demo and the Standard installer template install and uninstall, under an administrator's account and under a standard user's (where Windows asks for an administrator's password, as it should). "It runs, and all is working." One complaint: after the twinBASIC notice closed, the uninstaller did nothing visible for up to five seconds before its question.

Measured here: every start of a program built with the twinBASIC Community Edition takes about five seconds before its first line runs, with or without a window, `/S` included (bare `UbeSetup.exe /S`: 5 to 6 s; the console runner printing its usage: 5 s). The uninstaller started itself up to three times: once as launched, once more for administrator rights, once more as a copy in the temporary directory. Silent uninstall of a one-file installation took 15.8 s.

Changed: the uninstaller no longer copies itself. `RunUninstall` takes the running program's path, leaves that file and the directories it keeps from being empty, and `AfterExitCommand` gives the command that removes them once the program has ended. And an installer that asks for administrator rights now says so in its manifest (`SetupPackage.ElevatedManifest` changes `asInvoker` to `requireAdministrator`), so Windows asks before the program starts instead of the program starting itself again; its uninstaller inherits the manifest. Each of the two saves one start.

Verified: the same silent uninstall now takes 5.1 s, removes its own file and the application directory, and leaves no copy in the temporary directory; the uninstall suite passes; the package suite reads `requireAdministrator` from an installer that asks and `asInvoker` from two that do not. Not verified: an installer with the new manifest actually started (it opens the consent prompt), and its uninstaller from Installed apps; the owner is asked to repeat the template test in the guest. What remains is one start, five seconds, which is twinBASIC's notice; a twinBASIC licence removes it.

**2026-12-01 · The new manifest at the consent prompt; release 0.9.1.** With the owner at the prompt again: an installer with the `requireAdministrator` manifest, accepted, ran with the rights, wrote to Program Files and returned its exit code; declined, Windows did not start it at all, so there is no message from Setup in that case any more, which is how every installer with such a manifest behaves. The owner then pointed out that a new version had been pushed without a release, so the version was raised to 0.9.1 and released.

**2026-12-01 · 0.9.1 on the clean machine; every push is a release.** The owner ran release 0.9.1 in the clean Windows 11 guest, the template test included, with the uninstaller started from Installed apps: "It works, no problems." That settles the uninstaller that no longer copies itself and the manifest that asks for administrator rights. The owner also settled the rule for releases: every push to GitHub is a new version and comes with a release; it is written in `CLAUDE.md`. `tools\publish.ps1` ran from start to finish for 0.9.1 without help.

**2026-12-01 · README brought up to date; no signing.** The owner found the README still saying it had not been run on a clean machine. Corrected along with the roadmap, the download instructions (the Releases page instead of the `dist` folder), the template's description and the length of the twinBASIC notice. The owner then edited the Status section and asked for it to be pushed without a new version, since no program changed. The owner also decided that the programs will not be signed: "I don't have a name or reputation like that", and anyone with a full twinBASIC will make their own builds. Signing is off the roadmap; P-03 is done as far as it will go.

**2026-12-02 · Progress by bytes; thousands of files (0.9.2).** The owner raised the old choice between counting files, which stalls on a large file, and counting bytes, which is slow on small ones, and agreed to my proposal, adding: "You get to make most of the technical choices, as long as you follow my vision."

- `FileProgress` counts bytes plus a fixed 64 KB per file (`ProgressAmountPerFile`) towards a total known before the first file: the packed sizes are in the installer already (`IPayloadSource.SizeOf`, `SetupPackage.PayloadLength`), and for Copy Local File(s) they are read while the files are listed. It tells the window at most ten times a second. `ExtractPayload` reports after each 4 MB block, and `FileCopying.CopyFileWithProgress` copies through Windows' own routine with its progress callback, which also keeps a file's date. `ISetupHost.ShowFileProgress` now carries parts of 10000.
- Measuring the worst case of small files showed the bar was not the problem. With 10,000 files of ten bytes: building took 89 s, because the compiler went through its whole list of packed files for each new one; installing took 59 s, because each file's options were looked up among the line's ten thousand `Packed` fields, and because two 4 MB work areas were set up afresh for every file. All three are fixed: `ScriptCompiler` looks a file up by name, `PlaceFiles` reads the options from a copy of the line without the `Packed` fields, and `SetupPackage` keeps its two blocks.

Verified: 10,000 files of ten bytes now build in 7 s and install in about 5.5 s after the program has started, the same with the window as silently, and all 10,000 arrive; a 2 GB file with 3,000 small ones installs in about 3.5 s after the start. Pictures taken of the window during both show the bar part-way, moving inside the large file and through the small ones. All suites pass. Not verified: how the bar looks to the eye on a slow disk, and Copy Local File(s) with a very large file on screen.

**2026-12-02 · The gaps against Wise, G-01 to G-09.** The owner asked what was left; all tasks were done, so the catalog was compared with all 85 Wise actions. The owner's rule: "Keep any feature that is useful today, and ditch deprecated legacy-features", and every gap found was to be closed, with deleting a directory as "its own instruction, seperate from deleting a file". Two stale lines in this plan (a next task long done, and a "Next: S-03" at the end of the log) were corrected; both dated from after the restart, not from Codex. The owner's standing word on Codex: "Do not trust anything made by Codex."

- *G-01, Delete Directory* (`ActionsFiles`): with everything in it, or only when empty; result `Deleted`, `Not Empty` or `Missing`. Refuses a path that is not full, a pattern, and the root of a drive or share.
- *G-02, registry types* (`RegistryAccess`): Multi-String (one string per line, `%CRLF%` in a script line), QWORD and Binary (hex, through the new `HexText`), written and read. A DWORD is now read and written without a sign: 4294967295 used to overflow.
- *G-03, Edit INI File*: `Operation` (Set Value, Delete Key, Delete Section). It also refuses a file name that is not a full path, which Windows would have looked for in its own directory.
- *G-04, Replace by date*: `If Existing Date Is Older`, `If Existing Date Is Newer`, `If Date Differs`. For the rules to mean anything, an installed file now keeps the date it had on the author's machine: the payload's list of files carries each file's time (24 bytes an entry, signature `UbeSetupPayload2`), read and set through `BinaryFile.LastWriteTime`. An installer and its Setup stub always come from the same build, so the changed format needs no reader for the old one.
- *G-05, Create Shortcut*: `Window` and `Hotkey`.
- *G-06, PATH on uninstall*: a `Path` record in the install log, undone by `ActionsSystem.RemoveDirectoryFromPath`.
- *G-07, Read/Write Binary File* (`ActionsBinary`): bytes at an offset, as hex or as text in ANSI, UTF-8 or UTF-16. Not marked as changing the computer, because reading is harmless; the handler leaves the writing out of a walk-through, as Read/Update Text File does.
- *G-08, a dialog that changes while it is open.* My design, since Wise's three control actions need a dialog's event scripts, which dialogs here do not have: `Show When` is now kept up to date while the dialog is open, `Enable When` is new, every `%NAME%` in a Label or caption follows the inputs, and `Initial Focus` names the control that starts with the cursor. Conditions see the script's variables with the dialog's inputs laid over them (`DialogControls.DialogVariables`; `DialogForm.ApplyConditions`). Nothing is stored before a button is pressed. Conditions are expressions, so `UppercaseVariableNames` now treats `Show When` and `Enable When` as such; before, a bare name in `Show When` was not put in capitals. See `docs/dialogs-design.md`.
- *G-09, internet* (`HttpRequest` on WinHTTP, `ActionsInternet`): Check HTTP Connection, Post to HTTP Server, and Download File, which Wise did not have. All three give the server's answer as its number, 0 when it could not be reached. Post and Download stop the script when they fail and no variable takes the answer. A test run posts nothing; a simulation downloads into the sandbox.

Verified: all three programs build with 0 errors and 0 warnings. `tools\test.ps1` 38 of 38, with six new scripts (`directories`, `directories-root`, `registry-types`, `gaps-check`, `dialog-conditions`, `dialog-capitals`); `tools\test-replace.ps1` 34 of 34 with the date rules; the new `tools\test-gaps.ps1` 13 of 13, from a packaged Setup.exe (a file keeps its date, the date rule from the package, the shortcut's window state and hotkey read back, and the PATH of the user changed for real and put back by uninstall; the script saves the PATH first and restores it if anything fails); the new `tools\test-internet.ps1` 14 of 14, against a web server the script starts on this machine, so nothing leaves the computer. The other suites pass unchanged: package 33, uninstall 104, modes 14, restart 16, file edits 23, registration 10. `tools\release.ps1` runs the two new suites.

The dialog was also driven in a real window, from a packaged `tests\manual\6-dialog-conditions.uis`, with its states read back and pictures taken: the cursor starts in the box marked Initial Focus; Next and a label are grey and the directory box hidden as it opens; choosing Custom shows the box and its Browse button, still grey; accepting the terms enables Next and Browse and draws a Group Box whose caption carries the typed name; going back to Typical hides them again, and the hidden box stores nothing. The first run of that window took keystrokes meant for the owner's own work, because it opens with the cursor in a text box.

Not verified: the hotkey of a shortcut actually starting the program; Delete Directory on a directory with a file in use; `Enable When` and `Show When` on a wizard page after Back; the internet actions through a proxy, over HTTPS with a real certificate, and with a download of several gigabytes; Download File's progress bar on screen. `tests\manual\6-dialog-conditions.uis` is there for the owner to try the dialog by hand.

My own choices, open to change: Multi-String data is one string per line; Read/Write Binary File defaults to hex; a silent installation presses a default button even when `Enable When` has greyed it out, which passes a licence page without the box ticked; Download File has no check of the file against a hash.

The README is not updated yet: its list of actions and its change log entry go with the next version, as the release rule says.

**2026-12-02 · The manual (H-01).** The owner's words: "The help must be very helpful and informative, yet at the same time acknowledge that users are not noobs", shipped as HTML with the program, and, while it was being written: "The website-manual must be viewable offline, with no dependencies that are not in every modern browser."

This first version (commit `36420ec`) was rejected by the owner the same day and replaced; the next entry says by what. What it was: nine chapters as plain HTML and one long generated page of all actions, as ten pages with one stylesheet and no scripts. What of it still holds:

- *The catalog as the source of truth.* `UbeRunner catalog` prints every action and control with its fields, choices and defaults, and `tools\make-help.ps1` builds the reference from it and fails on a mismatch.
- *Shipping.* `tools\build.ps1` builds the manual into `help` beside the built Studio, `tools\release.ps1` copies it to `dist\help`, and `tools\publish.ps1` puts it in the program zip and counts `manual\` as source.
- *Studio* (`HelpPages`): a Help button at the end of the toolbar; F1 in the main window opens the action selected in the list of actions, or that of the selected script line; F1 in an action's dialog opens that action; F1 in the designer opens help on dialogs. Windows drops whatever follows `#` when it hands a file to the browser, so such a page is reached through a small forwarding page written to `%TEMP%`.
- The facts in its chapters and in its `actions.txt` had been checked against the code, and were carried over into the new texts.

It was verified by building and by looking at three rendered pages. Not verified then, and still not: the Help button and F1 in Studio on screen. That was left for the owner, because starting Studio from here had just taken keystrokes from the owner's own work.

Corrected on the way: `docs\script-format.md` showed an `If LINE Begins With` that no comparison provides; and the catalog's description of Require Administrator still described the automatic decision that the Settings switch replaced.

Next: the owner's word for a release (version, README change log and list of actions), then the test on Windows 10.

**2026-12-02 · The manual, done again (H-01).** The owner on the first version: "The website is ugly. It is actually not very helpful, in my opinion. Be more friendly in the tone, and informative. I know I asked for a manual for those who already know why they need an installer, but still." The owner pointed to the documentation of the UBE language (`C:\Users\Ubehage\vscodium\UBE\docs`) for layout and design, "written for noobs and pros alike". Its layout, structure and voice were taken; none of its text, and not its purple.

- *What the reader gets.* `help\index.html` is a viewer: a topic tree with a filter box on the left, the article on the right, in two frames. 122 pages: 41 written by hand (About, a step-by-step first installer from the Standard installer template, and short guides in seven groups), 7 group pages, one page for each of the 65 actions, one for each of the 9 dialog controls, and an A–Z index. An action's page has Overview (what it does, when to use it, how its line reads), Details (every field with a note, what happens on failure, in a test run, on uninstall) and Example (a listing, an opening sentence, a Result), with badges for its group, for opening a block and for changing the computer, See also, and Previous/Next. The palette is UBE's dark one with a blue accent after the programs' icon, set once as `--accent` at the top of `help.css`.
- *Offline, and without scripts if need be.* Three small scripts of the manual's own (`viewer.js`, `tree.js`, `article.js`) do the filtering, mark the page in the tree and keep the viewer's address in step, so `index.html#learn/variables.html` is a bookmark. Nothing is loaded from outside the folder. Every page opens on its own, and with scripts off the tree is still a list of links that open in the article frame. This replaces the first version's rule of no scripts at all, as the brief for this rewrite allowed; the check against anything external stays.
- *Sources cannot be mistaken for the manual.* The owner had opened `manual\index.html`, a fragment without its frame, and judged the manual by it. The sources are now under `manual\source\` (`tree.txt`, `pages\**\*.page`, `actions\*.txt`, `controls.txt`, `groups.txt`, `assets\`), none of them an `.html` file, and `manual\README.md` says where the built manual is.
- *`tools\make-help.ps1`* was rewritten. Field tables still come from `UbeRunner catalog`. The build now fails when: an action or control has no entry, or an entry no action; a field has no note, or a note no field; an action that changes the computer does not say what uninstall does; a line in any script listing does not fit the summary of some action with that action's own choices (so `If X Begins With` cannot come back); a page is not in the tree, or the tree names a page without a source; a link, an anchor or a viewer address leads nowhere; a page has a script that is not one of the three, or anything refers outside the folder.
- *Studio.* `HelpPages.ShowHelpPage` takes a page such as `learn/designer`, and `ShowActionHelp` an action's name; the page opens inside the viewer, through the forwarding page in `%TEMP%`, and by itself when that page cannot be written. F1 in the designer now opens the page about the designer.

Verified: `tools\build.ps1` ends with 0 errors and 0 warnings for the three programs and builds the manual, 122 pages. Chrome without a window rendered, and the pictures were looked at: the viewer at its contents, an action, a guide, a control, a group page and the A–Z index, wide (1400) and narrow (520); the viewer opened with a page in its address, which showed that page and marked it in the tree; a forwarding page as Studio writes it, which arrived in the viewer at the right action; the filter with "registry" typed (four topics, branches opened); and a copy of the manual with its scripts deleted, where the viewer, the tree and a page still read correctly. A page with a misspelled listing line, a comparison that does not exist, and no place in the tree was refused by the build with the three reasons.

Not verified: the Help button and F1 in Studio on screen, and with them the forwarding page in the owner's own browser; Studio was not started, so as not to take the owner's keyboard. The manual in Firefox and Edge, with a screen reader, printed, and at other zoom levels. Clicking through the tree by hand: selection and filtering were seen in pictures, not operated. `dist\help` still holds the first version until `tools\release.ps1` runs.

Found wrong or missing in the first version while its facts were carried over: it gave no warning that Display Text File stops the script when its file does not exist, which a walk-through of a script that installs the file and then shows it runs into (`ActionsText.DoDisplayTextFile`); its example for Check Configuration was a line that needs its Action changed from the default to read that way, which it did not say; and "200 for success" is narrower than the code, which takes any answer from 200 to 299 as success (`ActionsInternet.StoreOutcome`). The new text keeps "200" in the tables, as `docs\script-format.md` does.

My own choices, open to change: the accent blue; the tree starting with About and Learn open and the reference closed; including the dialog controls in the A–Z index; no Copy button on listings, since a listing line cannot be pasted into Studio; and guide examples that describe field settings in words where the listing does not show them.

Next: the owner looks at `.build\bin\help\index.html` and tries F1; then a release as above.

**2026-12-02 · F1 seen on screen; the owner approves the manual.** The owner looked at the redesigned manual: "It looks really good", approved the blue accent ("a nice touch"), the tree starting with About and Learn open, and the manual's own local scripts ("Scripts that is expected to run in any normal browser out-of-the-box"). A separate manual zip in releases was asked for and withdrawn the same day: the manual ships only in the program zip, beside Studio, where F1 finds it. With the owner away from the desk, Studio was started and F1 pressed by keys sent to it: in the dialog of an action (Remark) it opened `help/index.html#actions/remark.html`; in the main window on a Custom Dialog line, `#actions/custom-dialog.html`; in the dialog designer, `#learn/designer.html`. Each time the owner's browser (Firefox) came to the front showing that page inside the viewer. Not verified: the Help button on the toolbar by a click (it calls the same routine without a page), Edge, and printing. Standing rule from the owner: warn before anything that shows a window or takes the keyboard, and wait for the go-ahead.

**2026-12-02 · Release 0.10.0.** The owner approved the version and asked for the commit of their own change to `CLAUDE.md` (the import of a Codex file removed), a push and a release. The version is 0.10.0 in the three `Settings` files; the README has its change log entry, the Internet group and the new actions in its table, and a word on the manual. `tools\release.ps1` passed from a clean build: all suites, and `dist` now holds the programs with `help` (122 pages). Next: the test on Windows 10, for which the owner asked for a zip with the tests to do.

**2026-12-02 · Uninstall removes the files the installer created (0.10.1).** The Windows 10 test kit showed uninstall leaving an INI file behind, empty, when the installer had created it. The owner: "I want the uninstaller to remove anything left behind by the installer." Edit INI File, Insert Line Into Text File and Read/Write Binary File now record a file in the install log when they create it, with the rule Remove, so uninstall deletes it. What they change in a file that was already there stays as before: only an INI value is taken out again. Not changed, and still left behind: the .bak copy that Insert Line Into Text File makes of a file it edits. Verified: `tools\test-gaps.ps1` has three new checks (the three kinds of created file are removed; an INI file that was there keeps its own values); the uninstall suite passes with eleven file records where it had ten; the interpreter suite passes, 38 scripts (an earlier entry said 39 by a miscount). The manual and `docs\script-format.md` say the same.

**2026-12-02 · Windows 10 test; Dry run; the toolbar wraps; a short README (0.10.2).** The owner ran the Windows 10 kit (29 steps, on a VM installed from a 2022 image without updates): 27 passed. *Step 16:* the Browse Button of the test dialog stayed grey after the terms were ticked, while Next came alive; the owner may have ticked the terms before choosing Custom. It could not be reproduced on Windows 11: four click orders in a packaged installer and two in Studio's Run all ended with Browse enabled, in 0.10.1 as well. Two changes were made for weaknesses that could be pointed to: `DialogForm.ApplyConditions` now keeps its own record of what each control was told (`mUsable`) and tells a control again when it comes into view, where before it asked the control, and one enabled while hidden was never told again; and the folder chooser is given the dialog as its owner (`BrowseForFolder`), where before it was a window of its own that could open behind the dialog (seen on screen: the dialog stayed usable beside it; with the fix it waits). Neither is confirmed as the cause. The owner puts it down to the unpatched VM and will repeat the step. *Step 21:* the walk-through did its work, but the owner expected "Walk" to step line by line. The owner: "Rename it to something that tells the user it is a simulated run." It is now **Dry run** (`rmDryRun`, runner flag `--dry-run`, with `--walk` still accepted; `tests\walk.*` became `tests\dry-run.*`); stepping is Pause (F9), as before, and the tooltip says so. *Toolbar:* the owner asked that it wrap when the window is narrower, a section at a time: `ToolbarView.FitToWidth` arranges the sections in rows and gives the height, and `MainForm.Form_Resize` places everything below it; a window too small for the lists now clips them instead of freezing the layout. *README:* the owner found it much too long: it is about 45 lines, and the change log moved to `CHANGELOG.md`, which `tools\publish.ps1` now reads; `CLAUDE.md` says so. Verified: 0 errors; `tools\test.ps1` 38, `tools\test-modes.ps1` 21, `tools\test-internet.ps1` 14; on screen, Studio at three widths with the toolbar on two rows by section, Pause shown as pressed on the second row with the Variables panel, and F8 ending in "The dry run ended at line 3 with exit code 0" with its skipped line listed and nothing created. Not verified: hover and clicks with the mouse on a second row, the tooltip of Dry run, flicker while dragging, and the Browse step on Windows 10.

**2026-12-02 · Preview; minimum window size; the Browse step tried in the owner's Windows 10 VM.** The owner noticed that "Simulate" and "Dry run" both sounded like a simulation and chose **Preview** for the second, with a tooltip that says it does not perform any action that changes the computer (`rmPreview`, runner flag `--preview`; `--walk` and `--dry-run` still accepted; `tests\preview.*`). The designer's own Preview button keeps its name, and the manual tells the two apart. The minimum size of Studio's window is 600 by 350 (was 700 by 420), on the owner's word. The owner allowed the use of the VirtualBox machines: "ube test" for anything, the others only as clones that are deleted afterwards and leave the original unchanged; passwords of the Linux machines only. "ube test" (Windows 10 19045.2006, Danish keyboard, an account without a password, which VirtualBox guest control refuses) was started hidden after a snapshot and driven by keystrokes sent as Danish scancodes, files through a transient shared folder, and screenshots; it was restored and the snapshot deleted afterwards. There the grey Browse button could NOT be reproduced with 0.10.1: packaged dialog, terms then Custom, and Custom then terms; and from Studio with F5, terms then Custom. Browse was enabled each time. What differs from the owner's run is the mouse, which cannot be driven from outside. Studio 0.10.2 was also seen there: the toolbar on two rows at 1024 pixels with the Preview button, and F8 opening the dialog. Verified besides: `tools\test.ps1` 38, `tools\test-modes.ps1` 28, `tools\test-internet.ps1` 14. Not verified: the window at its new minimum size, the tooltip of Preview, and the Browse step with a mouse on Windows 10.

**2026-12-02 · Uninstall undoes edits to files that were there; a line can say it is not to be undone (for 0.10.3, not released).** The owner's words: "Yes, the uninstaller must remove all files and changes that are made during install. As for restoring original files that had lines of text inserted, that is a tricky edge-case subject: The files can have been changed further manually before the uninstall. Those changes should be left intact. Lines inserted into text files must be taken out of the text file again. Not restore an old copy. Also, there should be an option in Studio to include uninstall-support or not. That is ON by default for all new projects. And, can we make an option for all installer-changes individually, if they are recorded for uninstall? Default is always that they are recorded. If uninstall has been turned off, then this option does not do anything."

- *Edits are taken back one by one, never from a copy.* The install log has three new records. `LineAdded` (file, line): `ActionsText.DoInsertLine` writes it for a line put into a file that was there, and `RemoveInsertedLine` takes out the first line that is still exactly that text. `LineChanged` (file, new line, old line): written for `Insert=Replace` and, by `RecordChangedLines`, for each line an Update Lines loop really changed (`TextLineLoop.Changes`); `RestoreReplacedLine` gives the first line that still has the new text its old text back. `BytesWritten` (file, offset, bytes written, bytes that were there, old length): `ActionsBinary.WriteBytes` writes it for a write into a file that was there, of up to 64 KB, and `RestoreWrittenBytes` puts the old bytes back when the written ones are still there, cutting the file back to its old length when the write made it longer and nothing was added after. Whatever is not found as the installer left it is left alone, and so is the rest of the file; a text file keeps its encoding and line ends, through the same reading and writing as the action. The `.bak` copy of `Make Backup` is recorded as a file to remove.
- *The log can carry any text.* The lines of the two text records are written with `\\`, `\t`, `\r` and `\n` (`Uninstaller.EscapedLogValue`, `UnescapedLogValue`). The other kinds are written as before, so a log from an earlier version uninstalls unchanged.
- *`Undo On Uninstall`* (label "Undo this when uninstalling", yes/no, default yes) on the eleven actions that record something and have no `On Uninstall`: Create Directory, Edit INI File, Insert Line Into Text File, Read/Update Text File, Read/Write Binary File, Edit Registry, Create Shortcut, Self-Register OCXs/DLLs, Register Font, Create Service, Add Directory to Path (`ActionCatalog.AddUndoField`). It is acted on in one place: `ScriptRunner.Execute` sets `InstallLog.LineIsRecorded` for every line, and the log records nothing while it is False, including directories and registry keys made on the way. It is apart from Stop Writing and Resume Writing.
- *The switch for uninstall support is stored and shown, and does nothing yet.* Settings field `Uninstall Support`, stored only as `No` (`ScriptSettings.UninstallSupportField`, `HasUninstallSupport`), and a box "Include uninstall support" in `SettingsForm` below the administrator one, ticked unless the field says No, with a confirmation when it is unticked. Nothing reads `HasUninstallSupport`: with the box unticked the programs behave as they did. A first version that made the three log actions do nothing, with Compile warnings, was taken out again the same day on the coordinator's word, because the owner has decided that uninstall support will work differently (every installer records its changes so that a failed or cancelled installation can be rolled back; the record is deleted at the end when uninstall support is off; uninstall is set up from Settings when it is on; see `CLAUDE.md`). That design is pending and nothing of it is built. The switch is not in `docs\script-format.md`, the manual or `CHANGELOG.md`.

Verified: `tools\build.ps1`, 0 errors and 0 warnings for Runner, Setup and Studio, and the manual builds, 122 pages. `tools\test-gaps.ps1` 39 of 39, of which 23 are new, from a packaged installer run with `/S` and removed with `UbeRunner uninstall`: a line with a tab and backslashes inserted into a UTF-16 file and its record; the `.bak` record; a replaced line in a UTF-8 file with Unix line ends; Update Lines changing two lines to the same text; bytes written into a file, and past its end; then, after the "user" added a line to each text file, changed an inserted line and changed written bytes: the inserted line gone with the user's line and the encoding kept (compared byte for byte), the replaced line back, the user's changed line left, the two updated lines back each with its own old text, the bytes back, the changed bytes left, the grown file cut back, and a grown file with a byte added after it not cut; a line, a directory and a shortcut with `Undo On Uninstall=No` not recorded and left in place with the `.bak` copy. `tools\test-uninstall.ps1` 108 of 108, of which 4 are new: `tests\uninstall\log-0.10.2.txt`, an install log written by the released 0.10.2 runner with its directory replaced by `{ROOT}`, still uninstalls. Unchanged: `tools\test.ps1` 38, `tools\test-package.ps1` 33, `tools\test-modes.ps1` 28, `tools\test-fileedits.ps1` 23. No `.expected` file changed.

Not verified: anything on screen. Studio was not started: the Settings window with the new box (the eleven controls below it were moved down 24 pixels and the window made 24 higher, in the `.tbform`), its confirmation, answering it with Cancel, and "Undo this when uninstalling" in an action's dialog and whether a line with it unticked shows that in the listing (it does not: the summary lines were not changed). Not run: `test-restart`, `test-replace`, `test-registration`, `test-internet`. Not tested: `Undo On Uninstall=No` on the registry, service, font, library and PATH actions (the mechanism is the same one line in `ScriptRunner`); the undo in a file in the system code page; a write of more than 64 KB; a text file without a line end after its last line, which gains one when a line is taken out, as it does when a line is put in.

My own choices, open to change: the names of the three records and of the field; the first matching line is the one undone, so of two identical lines it may be the user's own that goes; an empty inserted line is undone by removing the first empty line; when bytes were added after a write that made the file longer, the bytes written over are still put back and the rest of the written bytes stay; a line replaced by an identical line is not recorded; the confirmation of the uninstall box describes what the brief said the switch would do, which the programs do not do yet and the new design may not do either. Known and left: a file installed with `Keep If Changed` and then edited by the same script counts as changed, as before. Open questions to the owner, not built: whether uninstall should set a registry or INI value back to what it held before, where today it deletes it.

**2026-12-02 · Paused here at the owner's request (usage limit). Agreed and NOT yet built: automatic recording, rollback, and uninstall from Settings.** The entry above describes what is built and tested for 0.10.3 (edits to existing files undone at uninstall, the `.bak` copy removed, the per-line `Undo On Uninstall`, and an `Uninstall Support` box in Settings that is stored and shown but has no effect). It is committed locally and not released. The owner then decided a new model, to be built next, as its own version: (1) every installer records its changes from the first line, with or without uninstall support; (2) an installation that ends early is rolled back: the user cancels (after a confirmation "Do you want to cancel the installation?", unless a script line ends it), a line fails, or Exit Installation says so; Exit Installation gets an option for undoing the changes (by default when the exit code is not 0; also always or never); a silent installation rolls back without asking and reports through its exit code; (3) rollback restores everything, including overwritten files and earlier registry and INI values, from copies kept until the installation finishes; uninstall later restores earlier registry and INI values that are still as the installer left them, but not an overwritten file ("Once fully installed, the old file is the old file"); (4) with uninstall support on, the uninstaller and the Installed apps entry are set up automatically from a new Uninstall section in Settings (name, publisher, version taken from the installer details unless changed, the folder for uninstaller and log with `%MAINDIR%` as default, current user or all users); with it off, the record is deleted when the installation finishes; (5) Open/Close Install.log and Register Uninstall are no longer needed: Stop Writing and Resume Writing stay, an old Register Uninstall line fills in the Settings details, and the templates and manual are rewritten without them; (6) what a program started by Execute Program did cannot be rolled back, and the manual says so. `CLAUDE.md` carries the rule, in the owner's words "technically it only undoes what it did". To do when work resumes: reword the confirmation of the Settings box for the new model; look at the Settings box and the new field on screen (inside the "ube test" VM, not on the owner's desktop); design the model in `docs\design.md` before code; then release. Open from the last report: whether the `.bak` copy should be kept as the user's safety copy instead of removed, and that an inserted line is matched by exact text, first match.
