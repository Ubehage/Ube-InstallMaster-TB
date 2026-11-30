# Ready-to-run programs

These are builds of Ube InstallMaster for 64-bit Windows 10 and 11. Keep the three files in the same folder.

| File | What it is |
| --- | --- |
| `UbeStudio.exe` | The script editor. Start here. |
| `UbeSetup.exe` | The installer program without a script. Studio copies it and adds your script when you press Compile. You do not run it yourself. |
| `UbeRunner.exe` | A command-line tool that checks, runs, or compiles a script. Run it without arguments to see its commands. |

The files here are copied by `tools\release.ps1`, which only does so after a clean build and a full pass of the tests.

This is a beta preview. The programs are not code-signed, so Windows may warn before running them, and each shows a short twinBASIC notice at start. See the [main README](../README.md) for what works and what does not.
