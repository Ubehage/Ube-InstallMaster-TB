# Custom dialogs and wizards: design

Status: agreed with the owner on 2026-12-01. The owner's decisions are built into the text and listed at the end. "Building it" says which parts exist.

## What this adds

- **Custom Dialog**: a window the author designs, with controls placed and sized by hand.
- **A visual designer** in Studio: drag controls to move and resize them, or type their position and size.
- **Wizard Loop**: a run of dialogs shown as pages of one window, with Back, Next, and Cancel.
- **A progress bar** while files are installed, on unless the author turns it off.
- **Templates**: ready-made scripts and dialogs to start from.

It stays script-driven. A dialog is one line of the script, a wizard is a block, and Setup shows nothing the script does not ask for.

## A dialog

A dialog has a title, a client size in pixels, an optional picture, and a list of controls. Every control has a position and a size in pixels, measured from the top left of the window's client area at 100% display scaling.

| Control | Properties besides position and size | What it stores |
| --- | --- | --- |
| Label | `Text` (several lines allowed) | Nothing. |
| Text Box | `Variable`, `Default`, `Password`, `Required` | What was typed. |
| Long Text | `Text`. Read-only, scrolls. For a licence or release notes. | Nothing. |
| Check Box | `Text`, `Variable`, `Default` (`Yes` or `No`) | `Yes` or `No`. |
| Radio Button | `Text`, `Variable`, `Value`, `Default` (`Yes` for the one selected at first) | `Value` of the selected button. |
| Drop-down List | `Variable`, `Options` (one per line), `Default` | The chosen option. |
| Push Button | `Text`, `Variable`, `Value`, `Wizard Role`, `Default Button` | `Value` in `Variable`. See below. |
| Browse Button | `Text`, `Kind` (`Folder` or `File`), `Target Variable` | Nothing itself. See below. |
| Group Box | `Text` | Nothing. |

Rules that follow from earlier decisions:

- A control names its variable with the bare name, and any text may use `%NAME%`.
- A control starts with its variable's current value when the variable has been set, otherwise with its default. That is what lets Back show what the user entered.
- A control that lies inside a Group Box belongs to it. Radio Buttons in the same Group Box, or outside every Group Box, form one group.

### A dialog that changes while it is open

A dialog has no script of its own. What Wise does with `Set Control Attributes`, `Set Control Text`, and `Set Current Control` in a dialog's event scripts is done here by properties of the controls, which the window keeps up to date by itself.

| Property | On | What it does |
| --- | --- | --- |
| `Show When` | every control | An expression. The control is shown while it is true. |
| `Enable When` | every control but a Group Box | An expression. The control is greyed out while it is false. |
| `Initial Focus` | the controls a user can work | The control has the cursor when the dialog opens. Without one, the first control in the order has it. |

The expressions, and every `%NAME%` in a Label or a caption, see the variables as the dialog has them at the moment: the script's variables, with what each input of the dialog holds laid over them. They are worked out again whenever the user changes an input. So a Check Box with the variable `ACCEPT` and a Next button with `Enable When` set to `ACCEPT = "Yes"` make a licence page, and a Label reading `Install to %MAINDIR%` follows the Text Box beside it as the user types.

- Nothing is stored until a button is pressed. Until then the variables of the script are as they were; only the conditions and texts of this dialog look ahead.
- A control that is hidden when the dialog is accepted stores nothing, and a `Required` Text Box that is hidden or greyed out is not asked for. A greyed-out input stores what it shows.
- A `Back` button is greyed out on a wizard's first page whatever its `Enable When` says.
- A condition that cannot be worked out when the dialog opens stops the script with a message that says what is wrong. One that fails later leaves the dialog as it is.
- Without a user (`/S`, the console runner) a dialog is taken as it opens: the conditions see the starting values of the inputs, and the button that stands in is pressed even when `Enable When` has greyed it out, because a silent installation accepts every dialog.

### Buttons

The author places the buttons. A dialog has only the buttons it is given, so a window can be designed entirely by hand.

Every Push Button does the same two things: it stores its `Value` in its `Variable`, and it closes the window. The script that follows tests the variable to see which button was pressed. Several buttons may share a variable, each with a value of its own. A button without a `Value` stores its caption, and one without a `Variable` only closes the window.

Before a button closes the window, what the user entered is stored in the variables of the input controls. The dialog is checked first: a `Required` Text Box may not be empty.

`Wizard Role` says what a button means to a Wizard Loop. It is the one thing a button has besides its variable and value.

| `Wizard Role` | In a wizard |
| --- | --- |
| `None` | The wizard goes on with the script after the page. |
| `Back` | The wizard returns to the page shown before this one. On a wizard's first page, and outside a wizard, the button is disabled. |
| `Cancel` | The wizard asks whether to cancel the installation. |

A button with the role `Back` or `Cancel` stores its own value but not what the user entered, in a wizard or outside one, and the Esc key presses the `Cancel` button. Closing the window with its close box counts as `Cancel` and presses no button.

A **Browse Button** is a control of its own, because it does not close the window: it opens the folder or file chooser and puts the choice in the Text Box whose variable is its `Target Variable`.

### Picture

A dialog shows at most one picture. `Picture` names a BMP, GIF, JPEG, or PNG file on the author's machine, relative to the script. Compile packs it into `Setup.exe` like an installed file; a picture used by several dialogs is packed once. `Picture Layout` says where it goes:

- `Header Banner` (the default): across the top of the window, as wide as the window. This is the usual place in installers today.
- `Left Side`: down the left edge, as tall as the window. This is the classic installer look.
- `Custom`: at `Picture Left` and `Picture Top`, anywhere in the window. It is shown at its own size, or at `Picture Width` and `Picture Height` when they are given. With only one of the two, the other follows from the picture's proportions.

The picture always keeps its proportions in the first two layouts: a banner 500 pixels wide and 60 high takes the top 60 pixels of a dialog 500 wide. It is scaled smoothly when the window and the picture differ in size.

The picture lies under the controls and does not move them. Place the controls beside or below it; the designer shows the picture where Setup will, so there is nothing to work out. A control placed on the picture covers that part of it, since controls are not see-through.

A picture that is missing when the script is compiled is an error. One that cannot be shown when the installer runs is left out, and the dialog works without it.

## Wizards

```
Wizard Loop
   Custom Dialog "Welcome"
   Custom Dialog "Destination"
   If SHOWTYPE Equals "Yes" then
      Custom Dialog "Installation type"
   End
   Custom Dialog "Ready to install"
End
```

`Wizard Loop` opens one window and `End` closes it. Each `Custom Dialog` inside is shown as a page of that window.

- **A button without a wizard role**, such as Next, stores the page's inputs and carries on with the script after the page. Lines between pages run on the way.
- **Back** returns to the page that was shown before this one, whatever script lies between the two. The script then continues from that page again. Back exists only inside a wizard.
- **Cancel** asks whether to cancel the installation and, on Yes, ends the script with the exit code set on the Wizard Loop.
- **Going on from the last page** leaves the loop.

## Progress

A progress window with a bar appears by itself while `Install File(s)` and `Copy Local File(s)` work, and shows the latest `Display Progress Message` text. It is on unless the author turns it off:

- `Set Progress Bar` (`On` or `Off`) switches it for the lines that follow. Put it at the top of a script to switch it for the whole project; use it again to switch back.
- Each `Install File(s)` and `Copy Local File(s)` line has `Progress Bar` (`Default` or `Off`) to leave that line out.

## In the script file

A dialog's controls are stored inside its script line. This is the one addition to the `.uis` format.

```
item: Custom Dialog
  Name=Destination
  Title=%APPTITLE% Setup
  Width=500
  Height=320
  Picture=images\banner.png
  Picture Layout=Header Banner
  control: Label
    Left=20
    Top=80
    Width=460
    Height=20
    Text=Install %APPTITLE% to:
  end
  control: Text Box
    Left=20
    Top=104
    Width=370
    Height=24
    Variable=MAINDIR
    Default=%LOCALAPPDATA%\Programs\UbeDemo
    Required=Yes
  end
  control: Browse Button
    Left=398
    Top=103
    Width=82
    Height=26
    Text=Browse...
    Kind=Folder
    Target Variable=MAINDIR
  end
  control: Push Button
    Left=304
    Top=276
    Width=88
    Height=28
    Text=Next >
    Variable=BUTTON
    Value=Next
    Default Button=Yes
  end
  control: Push Button
    Left=398
    Top=276
    Width=82
    Height=28
    Text=Cancel
    Variable=BUTTON
    Value=Cancel
    Wizard Role=Cancel
  end
end
```

## The designer in Studio

Double-clicking a `Custom Dialog` line opens the designer:

```
+----------------+------------------------------------+----------------------+
| Add            | +--------------------------------+ | Left   [ 20 ]        |
|  Label         | | Install Ube Demo to:           | | Top    [ 44 ]        |
|  Text Box      | | #============================# | | Width  [ 370 ]       |
|  Long Text     | | #[..........................]# | | Height [ 24 ]        |
|  Check Box     | | #============================# | | Variable [ MAINDIR ] |
|  Radio Button  | |                      [Browse]  | | Default  [ %LOCA.. ] |
|  Drop-down     | |                                | | Required [x]         |
|  Push Button   | |               [ Next ] [Cancel]| | Show When [        ] |
|  Group Box     | +--------------------------------+ |                      |
+----------------+------------------------------------+----------------------+
```

- **The surface** in the middle shows the dialog at its real size. Click a control to select it. Drag it to move it; drag one of its eight handles to resize it. Dragging snaps to a 4-pixel grid. Arrow keys move the selected control by one pixel, Shift with an arrow key resizes it by one pixel, and Delete removes it. Click the empty part of the dialog to select the dialog itself, which is resized by the handle at its bottom right corner. A Group Box is selected by its frame or caption, so that the controls inside it can be reached.
- **Add** on the left puts a new control of that kind on the surface. **Earlier** and **Later** change the selected control's place in the order, which is the order the Tab key follows and the order the controls are drawn in.
- **Properties** on the right shows the selected control: `Left`, `Top`, `Width`, and `Height` as numbers that can be typed, followed by the control's own properties. With nothing selected it shows the dialog's own properties, among them the picture: type its file name or choose it with the `...` button, and it appears on the surface.
- **Preview** shows the dialog as Setup will, using the same code.

## Templates

New in Studio offers a blank script or a template. Templates are ordinary `.uis` files in a `templates` folder beside Studio, so authors can add their own. The first ones: a standard installer (Welcome, Destination, Ready, the install lines with a log and an uninstaller, Finished) and a few single dialogs to copy from.

## Other behaviour

- **Silent installs (`/S`)** show no dialogs. Each control's variable gets its starting value, and each dialog's default button is pressed: the one marked as default, or else the first without a wizard role.
- **Test runs** show dialogs, since showing one changes nothing on the machine.
- **Display scaling:** positions and sizes are for 100% scaling. Setup scales them to the user's setting.

## Building it

1. **The dialog model and Setup's renderer.** The file format, the control types, `Custom Dialog` shown on its own, checks, and the console tests. *Done, 2026-12-01.* `tests/dialog.uis` is an example with every control.
2. **The designer** in Studio. *Done, 2026-12-01.* `DesignerForm` in `src/Studio`. What it does not have yet: undo inside the designer (Cancel discards everything), selecting several controls at once, alignment commands, and scrolling for a dialog larger than the surface (about 700 by 590 pixels).
3. **Wizards and the progress bar.** *Done, 2026-12-01.* The progress window is separate from the wizard window, and its bar shows the files of the line being carried out, not of the whole script.
4. **Pictures and templates.** Templates are *done, 2026-12-01*: `templates/Standard installer.uis` and `templates/Dialog examples.uis`, offered by New through `TemplateForm`. Pictures are *done, 2026-12-01*: `PictureFiles` in `src/Dialogs` reads and draws them for both Setup's window and the designer. The picture cannot be dragged in the designer; a Custom picture is placed by its numbers.

5. **Conditions that follow the user.** *Done, 2026-12-02.* `Show When` used to be settled once, when the dialog opened; it and `Enable When` are now kept up to date by `DialogForm.ApplyConditions`, which every change of an input calls. Every control of a dialog is created, and the ones whose condition does not hold are hidden. The rules every host shares are in `DialogControls` (`ControlShown`, `ControlEnabled`, `DialogVariables`, `FocusControl`). `tests/dialog-conditions.uis` is the console test and `tests/manual/6-dialog-conditions.uis` a dialog to try by hand.

Each step ends with the README updated and a push.

## The owner's decisions (2026-12-01)

1. A visual designer where controls are dragged, moved, and resized, with pixel position and size also editable as values.
2. Buttons are controls. The author can design a window entirely, or start from a template.
3. Back works only in a wizard. It goes to the previous dialog of the wizard, regardless of the script between them.
4. One picture per window, the author's choice of header banner, tall picture on the left, or anywhere in the window.
5. The progress bar is on unless the author turns it off, for the whole project or for single file and folder lines.
6. Simple standard templates and examples are offered.
7. Every button does precisely two things: it sets a variable the author names to a value the author gives, and it closes the window. A button keeps one more field, its role in a wizard (none, Back, or Cancel). Browsing for a folder or file is a control of its own. Every button stores what the user entered, except Back and Cancel.
