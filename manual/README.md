# The manual's sources

**Nothing in this folder is the manual.** These are the texts it is built from, and none of them is a finished page.

To read the manual, open the built one in a browser:

- `dist\help\index.html` — the released manual, as shipped beside Studio;
- `.build\bin\help\index.html` — the one the last `tools\build.ps1` made.

In Studio, the Help button and F1 open the same pages.

## What is here

| In `source\` | What it is |
| --- | --- |
| `tree.txt` | The topic tree: the groups, and the guides in reading order. |
| `pages\**\*.page` | The guides. A few header lines (`title:`, `lede:`, `keywords:`, `see:`), a line `---`, then the page's text as HTML. |
| `actions\*.txt` | What the manual says about each action: overview, a note for every field, failure, uninstall, an example and its result. |
| `controls.txt` | The same for each control of a Custom Dialog. |
| `groups.txt` | A line or two about each group of actions. |
| `assets\` | The stylesheet and three small scripts, copied as they are. The accent colour is `--accent` at the top of `help.css`. |

## Building

`tools\build.ps1` builds the manual with the programs. To build it alone, after a build has made `.build\bin\UbeRunner.exe`:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\make-help.ps1 -Output .build\bin\help
```

The names of the actions, their fields, choices and defaults are not written here: `make-help.ps1` reads them from the programs (`UbeRunner catalog`). The build fails, and says why, when the texts and the programs disagree: an action or a field without a text, a text for something that does not exist, a script listing line the listing could never show, a page missing from the tree, a link that leads nowhere, or anything that would need the internet. The header of `tools\make-help.ps1` describes the formats in full.
