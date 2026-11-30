# Wise Installation System 9.02 action inventory

This inventory covers all **85 action-reference entries** in the bundled *Wise Installation System Reference Manual*, chapter 5, pp. 173–291. It was cross-checked against the installed `Help/Wise.cnt` index and the visible portion of the Standard action palette in Wise 9.02 Professional. The manual groups the palette's three Compiler Variable actions into one entry. Three other entries are Windows Installer integrations, and some control actions are only available in the dialog editor. The elevated window could be inspected visually, but it did not respond to automated input when opening an action's properties. The property inventory comes from the installed reference and release notes.

Page numbers refer to the printed manual. Properties are summarized, including significant choices, outputs, and conditional fields. See the [Ube action catalog](action-catalog.md) for recommendations.

| Page | Wise action | Properties and behavior |
| --- | --- | --- |
| 174 | Add BDE Alias | IDAPINST.DLL and BDE configuration paths, alias name/path/parameters/type, default dBASE or Paradox driver, InterBase server and user, Win16/Win32 type, Win16 variable, language number, preserve existing. |
| 175 | Add Directory to Path | Directory, prepend/append, which PATH assignments in AUTOEXEC.BAT to change. |
| 176 | Add ProgMan Icons | Add icon, delete icon, or delete group. Group and icon names, launch command, icon file/index, minimized launch, separate Win16 address space, personal group. |
| 178 | Add Text to Install.log | Text with variable substitutions. Certain records influence uninstall, including executing an uninstaller helper or removing a file or registry tree. |
| 180 | Add to Autoexec.bat | Text to insert, fallback line number, text to find, comment prefix, insert before/after or replace, match beginning/contains/end, ignore whitespace, case sensitivity, backup. |
| 182 | Add to Config.sys | Text to insert, fallback line number, text to find, comment prefix, insert before/after or replace, match beginning/contains/end, ignore whitespace, case sensitivity, backup. |
| 184 | Add to System.ini | Device name or path for the Windows 3.x enhanced-mode driver entry. |
| 185 | Allow Floppy Disk Change | No properties. Releases open installation files to allow a disk change. |
| 185 | Browse for Directory | Window title, description, prompt label, default path, output variable, whether to append a default folder, confirm existing directory. |
| 186 | Call DLL Function | DLL and export, Wise-specific or typed calling mode. Wise mode takes added variables, a parameter string, and return handling (ignore, exit, branch, or loop). Typed mode takes a parameter list, return type/output, and progress visibility. Each parameter has a type, optional buffer length, normal or structure passing mode, and source (variable, constant, null, or window handle). |
| 194 | Check Configuration | Presence or absence of a requirement, selectable OS, shell, graphics, multimedia, processor, memory, paging, sharing, or administrator check. Show a message, abort, or start a conditional block. Message title and text. |
| 196 | Check Disk Space | Component-selection variable, status output, extra space to reserve, and whether quiet setup may continue on insufficient space. |
| 198 | Check HTTP Connection | URL and distinct Win16/Win32 error text and numeric outputs. |
| 199 | Check If File/Dir Exists | Path, test for existence/absence, file/directory/either, directory writability, or loaded DLL. Message title/text. Result can show a message, abort, open a branch, or open a loop. Optional first run before the loop test. |
| 201 | Check In-use File | File path and result variable. Returns in use, available, or missing. |
| 202 | Check Service | Internal service name and status output. Running, stopped, paused, pending states, or unknown. |
| 203 | Compiler Variable If/Else/End | If takes build variable, comparison, and value. Supports equality, character inclusion, file existence, and minimum file version. Else and End are markers with no fields. |
| 204 | Config ODBC Data Source | Source name, driver name, Win16/Win32 selection, data-source attributes, show driver configuration dialogs, system DSN option. |
| 206 | Configure BDE | Existing configuration, configuration directory/file-name variables, language-driver directory variable, DLL directory and error outputs, IDAPINST.DLL path, IDAPI configuration template, engine type, Win16 variable, language number, partial install, increment use counter. |
| 208 | Copy Local File(s) | Source/destination, progress description, local sizing path, password, recurse, shared DLL count, suppress progress, queue self-registration, skip floppy-media translation. Existing-file policy supports always, never, and conditional version/date comparisons, with an option to retain duplicate DLLs on the search path. See release-note detail below. |
| 211 | Create Directory | Directory path. |
| 212 | Create Service | Internal/display name, executable path, account/password, error control, load-order group, service/group dependencies, own/shared process or driver type, startup mode, desktop interaction. |
| 215 | Create Shortcut | Target path, .lnk destination, arguments, working directory, description, icon path/index, normal/minimized/maximized, key modifier and key, OSD updates, self-repair trigger. |
| 217 | Custom Billboard | Opens the Billboard Editor. It defines a graphic composed of text, lines, shapes, polygons, and bitmaps, with object positioning and styling. See chapter 7, pp. 337–349. |
| 217 | Custom Dialog | Opens the Dialog Editor. Dialog title, font, dimensions, placement, and wizard graphic visibility. Dialog sets have a name, display variable, and floating behavior. Controls add per-type fields, tab order, and event behavior. See chapter 6, pp. 299–333. |
| 218 | Delete File(s) | Path or pattern, recurse into subdirectories, remove the directory containing the files. |
| 219 | Display Billboard | Graphic path, position, erase identifier, transition, transparency, horizontal/vertical alignment, scaling, tiling, hide progress, erase all, duration, use a destination-side graphic. |
| 221 | Display Message | Title, message, icon (information, warning, question, or none), begin a conditional block using a Yes/No response, suppress Cancel. |
| 222 | Display Progress Message | Clear previous messages or show a title/body. Position, height/width, horizontal and vertical centering. |
| 224 | Display Text File | File path, window title, description. |
| 225 | Edit INI File | File path and a list of section/key edits. Supports setting and replacing values, deleting keys, and deleting sections. |
| 227 | Edit Registry | Key and value list editor with add/remove controls. Each item has operation, hive, key, value name, type/data, and optional self-repair. Operations include write, create empty key, remove value or key tree, and preserve existing. Types include string, expandable string, multi-string, DWORD, binary, and the compatibility setting None. |
| 231 | Else Statement | No properties. Starts the fallback of the current conditional. |
| 231 | ElseIf Statement | Variable, comparison, value. Shares the If comparisons. |
| 232 | End Statement | No properties. Closes the current conditional or loop. |
| 232 | Evaluate Windows Installer Condition | MSI condition and result variable. Windows Installer integration. |
| 233 | Execute Program | Executable or associated document, command line, working directory, added variables, normal/minimized/maximized/hidden window, wait for completion. Waiting exposes the process exit code. |
| 235 | Exit Installation | Exit code and optional installation status MIF. |
| 235 | Find File in Path | File name, result variable, default if missing, directories to search, optionally return only the directory. |
| 237 | Get Environment Variable | Environment variable name, output variable, default, optionally strip the file name. |
| 238 | Get Name/Serial Number | Title, description, name/company/serial prompts, result variable, confirmation text. |
| 240 | Get ProgMan Group | Window title, description, prompt text, default group, output variable. |
| 241 | Get Registry Key Value | Output and fallback, hive, key, value name, optional file-name removal and environment expansion. |
| 242 | Get System Information | Output, information selector, optional path. Selectors include system version, service pack, memory, date/time, owner/company/logon, drive type, first network or CD drive, UNC path, installer path, file timestamp/version/size, volume serial/label, free space, DOS and Win32s versions. |
| 244 | Get Temporary Filename | Output variable for the temporary file name. |
| 245 | Get Windows Installer Property | MSI property name and output variable. Windows Installer integration. |
| 246 | Halt Compilation | Build error text. Used to fail a build when reached. |
| 247 | If Statement | Variable, comparison, value. Comparisons cover equality, ordering, contains, character membership, length, case-insensitive equality, expression truth, and password validity. |
| 248 | Include Script | Path to the reusable WiseScript. |
| 249 | Insert Line Into Text File | File path, text to insert, fallback line number, search text, comment prefix, insert before/after or replace, match beginning/contains/end, whitespace and case handling, backup. |
| 251 | Install DirectX | Setup DLL and DirectX directory/version, full install or selected DirectX components, reinstall, setup DLL installation, driver replacement prompt and driver restore options. |
| 253 | Install File(s) | Source file/pattern, destination, progress text, recurse, password, shared DLL count, hide progress, queue self-registration, force local WebDeploy payload, self-repair. Replacement is always, never, or conditional on version/date, with duplicate-DLL handling. SmartPatch takes installed path and prior versions. |
| 256 | Install ODBC Driver | Driver name/attributes, output variables for manager and driver paths, Win16/Win32 driver selection. |
| 258 | Install WinCE Component | Setup name, desktop icon label, run Application Manager during desktop install/uninstall. Delegates to a bundled user-defined action. |
| 258 | Install WiseUpdate Client | Include/exclude updater, host/address credentials and directory, update file, product version, check interval, alternate web page, Start menu icon, launch at startup. |
| 262 | Modify Component Size | Size adjustment and destination variable. |
| 262 | Open/Close Install.log | Resume/start, stop, or open a new log with an optional path. Also controls which changes Wise records for uninstall. |
| 263 | Parse String | Input text, delimiter or character position, two outputs, split at first/last match or position from left/right, trim spaces, ignore case. |
| 265 | Pause | Duration in milliseconds. |
| 265 | Play Multimedia File | File type, path, X/Y position for visual media. |
| 266 | Post to HTTP Server | URL, body text, and error policy to ignore, abort, or begin a conditional block. |
| 268 | Prompt for Filename | Open/save mode, title, output, default extension, filters, multi-select, path/file existence, missing-file/overwrite prompts, toggles for write and path validation. |
| 269 | Prompt for Text | Title, description, label, default, output, directory-entry mode, confirm existing directory. |
| 271 | Radio Button Dialog | Title, description, output, list of selectable components. |
| 272 | Read INI Value | File, section, key, output, fallback, optionally strip the file name. |
| 273 | Read/Update Text File | Path, line output variable, read-only or write-back loop, backup on update. |
| 274 | Read/Write Binary File | Path, variable, byte offset, maximum length, read or write direction, null termination. |
| 275 | Reboot System | Restart Windows or reboot the computer. On some systems the Windows-only option logs off the user. |
| 276 | Register Font | Font file and display name. |
| 276 | Remark | Author comment. |
| 277 | Rename File/Directory | Existing path and new name. |
| 277 | Search for File | Name, output, fallback, search message, first/all matches, drive categories, search depth, optionally return only the directory. |
| 279 | Select Components | Title, description, selection and disk-space variables, parent/subcomponent behavior, component list. |
| 281 | Self-Register OCXs/DLLs | Queue an existing file by path or register all queued files. Path/description field. |
| 281 | Set Control Attributes | Named dialog control and operation to show/enable, disable, or hide it. Dialog-script action. |
| 282 | Set Control Text | Named dialog control and text. Dialog-script action. |
| 283 | Set Current Control | Named dialog control to receive focus. Dialog-script action. |
| 284 | Set File Attributes | File path, read-only/hidden/system/archive attributes, recurse through directory tree. |
| 284 | Set Files/Buffers | Minimum DOS FILES and BUFFERS values. |
| 285 | Set Variable | Destination variable, source value or expression, increment/decrement, case and path conversions, append, remove file name, read from a supplied values file. |
| 286 | Set Windows Installer Property | MSI property name and value. Windows Installer integration. |
| 287 | Start/Stop Service | Internal service name and start/stop operation. |
| 288 | While Statement | Variable, comparison, value, and optional first execution before checking the condition. |
| 289 | Win32 System Directory | Output variable for the system directory. |
| 290 | Wizard Loop | Ordered dialogs, skip conditions for each dialog, navigation and display variables, bitmap path/position/resize/border/fill. |

The installed 9.01 release notes add context for **Copy Local File(s)**. They describe its floppy-conversion option for Internet transfers, including uploads and downloads, and flag variable handling in other actions. The installed `Actions/Samples` folder also contains three user-defined examples, **Beep**, **Get Disk Space**, and **Get Drive Type**. These illustrate Wise's extensibility. They are separate from the reference entries, and the example **Get Disk Space** is distinct from the documented **Check Disk Space** action.

## Sources

- Installed *Wise Installation System Reference Manual*, `Help/Online Reference.pdf`, chapter 5 and the linked dialog and billboard chapters. [Reference manual mirror](https://www.scribd.com/document/88598413/WISE-Online-Reference)
- Installed `Help/Wise.cnt`, `Release Notes/Wise901.htm`, and `Actions/Samples` in Wise Installation System 9.02 Professional.
