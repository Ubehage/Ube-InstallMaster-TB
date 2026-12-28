# Ready-to-run programs

These are builds of Ube InstallMaster for 64-bit Windows 10 and 11. Keep the three files in the same folder.

| File | What it is |
| --- | --- |
| `UbeStudio.exe` | The script editor. Start here. |
| `UbeSetup.exe` | The installer program without a script. Studio copies it and adds your script when you press Compile. You do not run it yourself. |
| `UbeRunner.exe` | A command-line tool that checks, runs, or compiles a script. Run it without arguments to see its commands. |

The `templates` folder holds the scripts that New in Studio offers. Keep it beside `UbeStudio.exe`.

The `addins` folder holds an add-in for the twinBASIC IDE. Copy its `win32` and `win64` folders into the `addins` folder of your twinBASIC installation, start Studio once so that the add-in can find it, and start twinBASIC again. The IDE's Add-Ins menu then has "Make an Installer Script with Ube InstallMaster", which saves the project and opens it in Studio.

A build is copied here only after it compiles without errors and passes the project's tests.

The programs are free to use and share under the MIT License; see the LICENSE file in the repository.

This is a beta. The programs are not code-signed, so Windows may warn before running them, and each shows a short twinBASIC notice at start. See the [main README](../README.md) for what works and what does not.
