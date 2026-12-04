# Ube InstallMaster - Release Candidate

Ube InstallMaster builds Windows installers from a script that you put together by picking actions from a list. There is no code to write. Each action becomes one readable line, and the finished script compiles into a single standalone installer.

It is written in [twinBASIC](https://twinbasic.com) and inspired by the Script Editor of Wise Installation System 9: the same way of working, with a modern look.

![The Studio script editor with the Standard installer template open](media/screenshot.png)

## What you get

- **Studio**, the script editor. Pick an action, fill in its fields, and it becomes a line such as `Install File(s) files\*.* to %MAINDIR%`.
- **65 actions** for files, the registry, shortcuts, services, programs, the internet and more, with variables, `If` and `While` blocks, and expressions.
- **Your own dialogs and wizards**, drawn in a visual designer, with controls that react to what the user chooses.
- **Uninstall** that removes what the installer created, listed under Installed apps in Windows.
- **Safe test runs**: simulate a whole installation in a sandbox, or step through a script line by line and watch its variables.
- **One file to ship**: an installer with your product's name, version and icon, which also installs silently.
- **A manual** that works offline, with a guide and a page for every action. Press F1 in Studio.

## Try it

Ready-to-run programs for 64-bit Windows 10 and 11 are on the [Releases](https://github.com/Ubehage/Ube-InstallMaster-TB/releases) page, which also says what changed in each version. Download `Ube-InstallMaster_<version>.zip` from the newest release and unzip it anywhere. The programs are not code-signed, so Windows may warn before running them.

1. Run `UbeStudio.exe`.
2. Choose **New** and pick the **Standard installer** template.
3. Press **F1** and follow "Your first installer" in the manual. It takes about ten minutes.

## Status

A release candidate: version 0.99. The program is complete, and everything a typical installer needs is in place and tested on Windows 10 and 11. It is still called a beta until it has been in use for a while; from here to 1.0 only faults are put right, and the script format stays as it is.

The released programs are built with a twinBASIC licence and show no twinBASIC notice, and neither do the installers you compile with them. If you build the programs yourself with the free twinBASIC Community Edition, they and their installers show a twinBASIC notice for about five seconds when they start.

## Building from source

You need Windows 10 or 11 and the twinBASIC IDE (the project is developed with Beta 1046). Open `src/Studio.twinproj` and `src/Setup.twinproj`, choose the win64 target, and build each. Studio expects the Setup program beside it under the name `UbeSetup.exe`.

The `.twin` and `.tbform` files in the folders under `src` are the same source as readable text. [docs/design.md](docs/design.md) explains the design, and [docs/script-format.md](docs/script-format.md) specifies the script file and every action.

## Licence

Ube InstallMaster is released under the [MIT License](LICENSE). You may use it, change it, and share it, including in commercial work, without asking.

If it is useful to you, a voluntary donation is appreciated: use the **Sponsor** button at the top of the repository page.

## Relation to Wise

Wise Installation System was a product of Wise Solutions, later Altiris and Symantec. Ube InstallMaster is an independent project. It shares no code with Wise and does not read Wise script files. It borrows the idea that made the Wise Script Editor pleasant to use: a list of actions, and a script you can read like sentences.
