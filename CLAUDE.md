# Guide for AI agents and contributors

## Product direction

Ube InstallMaster is a Windows installer authoring system written in twinBASIC. It recreates the **Script Editor** half of Wise Installation System 9: an installer is a script, and the author writes that script.

- **Studio** is the Script Editor. An action palette sits beside the script listing. Double-clicking an action opens its properties dialog and inserts one script line. The script has real variables (`%MAINDIR%`), `If` / `ElseIf` / `Else` / `While` / `End` blocks, and actions for files, registry, shortcuts, programs, and dialogs.
- **Setup** is the distributable executable. It carries a compiled script and its files, and interprets the script line by line. Setup shows no screens of its own. Every message, prompt, and dialog the end user sees comes from a script action.

One thing Setup does without a script line asking for it (owner's decision, 2026-12-02): it records every change the script makes, so that an installation that is cancelled or fails part-way is put back as it was, and so that uninstall is set up when the script's Settings have uninstall support on. In the owner's words, "technically it only undoes what it did". When an installation finishes without uninstall support, the record is deleted. The details the uninstaller needs are in Settings, not in script lines.

Do not add an "Installation Expert", guided project views, a fixed built-in wizard, or a restricted action list that removes variables, loops, or dialogs. An earlier attempt did exactly that and was discarded on 2026-11-30.

## Start here

- [workplan.md](workplan.md) lists the tasks, their status, the build and test commands, and the handoff log. Record verification results there before handing off.
- [docs/design.md](docs/design.md) describes the architecture, the runtime model, and the source layout.
- [docs/script-format.md](docs/script-format.md) specifies the `.uis` script file and every implemented action with its fields.
- [docs/wise-action-inventory.md](docs/wise-action-inventory.md) is the reference for the 85 Wise 9.02 actions. Use Wise's action names, field names, and behavior unless there is a reason to differ, and record the reason in the script format document.

## Rules for code

- The Wise layout is an inspiration, not a design to copy: actions in a list, no user-written code, and a script listing that reads as plain sentences. Give it a modern Windows look. `media/wise-screenshot1.png` shows the original. It is on the owner's machine only and is not published, because it is a picture of another company's product.
- Write twinBASIC that reads like well-kept VB6: one responsibility per module, descriptive names, no speculative abstraction. Shared logic lives in `src/Engine` and is compiled into every program. Never copy engine code into `src/Setup` or `src/Studio`.
- Check what a window really does before calling it done. The compiler cannot see runtime errors in forms; launch the program and look.
- In a `.tbform` file, a property value twinBASIC does not recognise makes it skip the whole control without a diagnostic. Set a property in code when you are not sure of its spelling.
- Variables are written two ways and never mixed. A field that names a variable holds the bare name (`APP_DIR`: letters, digits, underscores). A variable's value is used as `%APP_DIR%`, and that works in every text field of every action. Variable names are always shown and saved in capitals (owner's rule, 2026-12-01): `VariableNames.UppercaseVariableNames` puts right whatever the author types or opens, and a new field that can hold a variable must be covered by it.
- An action that can end in more than one way (a button chosen, a test that holds or not, an exit code) must offer a field for a variable that receives the outcome. Check this for every new action.
- An action is defined once in `src/Engine/ActionCatalog.twin` (name, fields, summary line) and executed by one handler. Studio's properties dialog and script listing are generated from the catalog. Adding an action must not require a new form.
- Never claim code works without compiler diagnostics. The IDE's `--buildAndExit64` flag prints no errors and can report success for broken code. Build with `tools/build.ps1`, which reports real diagnostics.
- Test engine behavior with scripts under `tests/` run by the console runner (`tools/test.ps1`). Add a test script with every new action.

## Local tools and references

- **twinBASIC IDE Beta 1046**: `C:\Users\Ubehage\Downloads\twinBASIC_IDE_BETA_1046`.
- **Wise Installation System 9.02 Professional**: `C:\Program Files (x86)\Wise Installation System\Wise32.exe` (needs UAC elevation). `Samples\*.wse`, `Include\*.wse`, and `Template\*.wse` are plain-text scripts and are the best reference for how real Wise scripts are written. `Help\Online Reference.pdf` is the manual.
- The `.twin` and `.tbform` files under `src` are the source. `src/Runner.twinproj`, `src/Setup.twinproj`, `src/Studio.twinproj`, and `src/Addin.twinproj` (the twinBASIC IDE add-in) are generated from them by `tools/build.ps1` so the owner can open a program in the twinBASIC IDE. Edit the source files, not the projects. When the build reports that a project was changed in the IDE, the owner has work in it: run `tools/export.ps1 -Project <Program>` and review what it brings back. Never pass `-Force` to the build without asking the owner.
- `dist/` holds the released programs and is committed. Only `tools/release.ps1` writes to it, after a clean build and a full test pass. Never copy a build there by hand.
- `.build/` is ignored build output: `tools` (Node.js and the build harness, fetched by `tools/bootstrap.ps1`), `stage`, `bin`, and `package-test`. All of it can be regenerated.


## Spawning new agents and sub-agents

All agents may spawn new sub-agents when needed.
Reference `SUBAGENTS.md` for detailed rules on spawning new agents


## Git and GitHub
Reference `Github.md` for details on using GitHub.

Every push is a release (owner's rule, 2026-12-01: "Pushing to Github is considered a new version (or a fix, whatever). And it must be accompanied by a release."). Nothing is pushed to `main` on its own. When a milestone is reached, a step in `workplan.md` is completed, or a fix is ready and verified:

1. Raise the version in the four `projects/<Program>/Settings` files (Runner, Setup, Studio and Addin; `tools/publish.ps1` refuses when they differ). It is three numbers: the last one for fixes and small additions (0.9.2 after 0.9.1), the middle one for something larger, 1.0.0 when the program leaves beta. 0.99.0 (2026-12-04) was the release candidate; 1.0.0 was released on 2026-12-10, at the owner's request, after a final test round. Fixes are 1.0.1, 1.0.2 and so on, and nothing new is added unless the owner asks for it.
2. Add the version's entry at the top of `CHANGELOG.md`, in a few short lines a user understands, each starting with Added, Changed or Fixed. It becomes the text of the release. `README.md` has no change log and stays short (owner's rule, 2026-12-02: "Make it short and presentable of this project"); touch it only when what it says is no longer true.
3. Run `tools/release.ps1`, commit, and push to `main`.
4. Run `tools/publish.ps1 -Publish`. It builds `Ube-InstallMaster_<version>.zip` (the programs) and `Ube-InstallMaster_<version>_source.zip`, tags the commit and creates the GitHub release with the change log entry as its text.

This is the authorization `Github.md` asks for, for those pushes and releases. Work that is not ready to be a version is committed locally and goes out with the next one. A change to documentation alone, with the programs untouched, is pushed without a new version when the owner asks for it (first done 2026-12-01, for the README). Anything else that changes GitHub still needs to be asked for.


