# Ube InstallMaster

Ube InstallMaster builds Windows installers from a script that you put together by picking actions from a list. There is no code to write. Each action becomes one readable line, and the finished script compiles into a single standalone installer.

It is written in [twinBASIC](https://twinbasic.com) and inspired by the Script Editor of Wise Installation System 9: the same way of working, with a modern look.

![The Studio script editor in dark mode, with the Standard installer template open](media/screenshot.png)

## What you get

- **Studio**, the script editor. Pick an action, fill in its fields, and it becomes a line such as `Install File(s) files\*.* to %MAINDIR%`.
- **66 actions** for files, the registry, shortcuts, services, programs, the internet and more, with variables, `If` and `While` blocks, and expressions.
- **Your own dialogs and wizards**, drawn in a visual designer, with controls that react to what the user chooses.
- **Uninstall** that removes what the installer created, listed under Installed apps in Windows.
- **Safe test runs**: simulate a whole installation in a sandbox, or step through a script line by line and watch its variables.
- **One file to ship**: an installer with your product's name, version and icon, which also installs silently. If you like, zip programs can open it too.
- **Light or dark**: Studio and your installers follow Windows, or the look you choose.
- **twinBASIC projects**: import one, and Studio writes the files its program needs into a script.
- **An add-in for the twinBASIC IDE**: open your project in Studio straight from the Add-Ins menu. It is in the `addins` folder of the download; copy its `win32` and `win64` folders into the `addins` folder of your twinBASIC installation, and start Studio once before you use it.
- **A manual** that works offline, with a guide and a page for every action. Press F1 in Studio.

## Try it

Ready-to-run programs for 64-bit Windows 10 and 11 are on the [Releases](https://github.com/Ubehage/Ube-InstallMaster-TB/releases) page, which also says what changed in each version. Download `Ube-InstallMaster_<version>.zip` from the newest release and unzip it anywhere. The programs are not code-signed, so Windows may warn before running them.

1. Run `UbeStudio.exe`.
2. Choose **New** and pick the **Standard installer** template.
3. Press **F1** and follow "Your first installer" in the manual. It takes about ten minutes.

## Status

Version 1.3. The program is complete, and everything a typical installer needs is in place and tested on Windows 10 and 11. The script format is stable.

## Building from source

You need Windows 10 or 11 and the twinBASIC IDE (the project is developed with Beta 1046). Open `src/Studio.twinproj` and `src/Setup.twinproj`, choose the win64 target, and build each. Studio expects the Setup program beside it under the name `UbeSetup.exe`, and the `templates`, `lang-packs` and `help` folders, which you can copy from `dist`. The source zip of a release has no `dist` folder; take them from the program zip instead.

The `.twin` and `.tbform` files in the folders under `src` are the same source as readable text. [docs/design.md](docs/design.md) explains the design, and [docs/script-format.md](docs/script-format.md) specifies the script file and every action.

## Licence

Ube InstallMaster is released under the [MIT License](LICENSE). You may use it, change it, and share it, including in commercial work, without asking.

If it is useful to you, a voluntary donation is appreciated. Use the **Sponsor** button at the top of the repository page, or go directly to [GitHub Sponsors](https://github.com/sponsors/Ubehage) or [PayPal](https://www.paypal.me/Ubehage).
