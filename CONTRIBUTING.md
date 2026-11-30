# Contributing to tradingview-pine-scripts

How the repo is organized and how to add or publish an indicator. For the list of indicators, see the [README](README.md).

There is no build, package manager or CI here. Scripts are written in Pine Script v6 and tested by pasting them into the TradingView Pine Editor and adding them to a chart.

## How the repo is organized

- `indicators/<category>/<indicator>/` - indicators that work on any TradingView plan. Categories: `overlays`, `seasonality`, `oscillators`, `volume`.
- `indicators-premium/<category>/<indicator>/` - indicators built on `request.footprint()`, which needs the Premium plan or higher.
- `NOTES.md` - Pine Script cheatsheet and related resources.

Each indicator folder holds files named after the folder:

| File                             | Contents                                                                                     |
| -------------------------------- | -------------------------------------------------------------------------------------------- |
| `<indicator>.pine`               | the script                                                                                   |
| `<indicator>.md`                 | full documentation in English (what it shows, parameters, how to read it)                    |
| `<indicator>.pl.md`              | the same documentation in Polish                                                             |
| `<indicator>.png`                | screenshot used in the README and the docs                                                   |
| `release/<indicator>.release.md` | material for the TradingView "Publish script" form, only for scripts prepared for publishing |

## Adding an indicator

1. Create the folder under the right category in `indicators/` or `indicators-premium/`.
2. Start the `.pine` file with the header used by the other scripts: the Mozilla Public License 2.0 notice, the author line and links to the English and Polish docs on GitHub.
3. Write `<indicator>.md` and `<indicator>.pl.md`. Each doc links to the `.pine` file and to the other language version.
4. Add a screenshot `<indicator>.png`. The agent skill in `.claude/skills/tradingview-screenshot/` captures it from the TradingView desktop app.
5. Add the indicator to the README: an entry in the table of contents and a section in its category, both kept in alphabetical order. Premium indicators go under "Premium" with a note that they need `request.footprint()`.

## Publishing on TradingView

[`convert-md-to-bbcode`](https://github.com/piecioshka/convert-md-to-bbcode) converts an indicator's Markdown doc into the BBCode accepted by the TradingView "Publish script" description field:

```bash
npx convert-md-to-bbcode --pinecoders indicators/<category>/<indicator>/<indicator>.md
```

Store the title, categories, tags and the generated description in `release/<indicator>.release.md`, then mark the script as published in the README table of contents with a link to its TradingView page.

## Conventions

- Indentation: 4 spaces in `.pine` files, 2 spaces elsewhere (`.editorconfig`).
- Commit messages are plain imperative English sentences without a type prefix, for example `Add Time Window Highlight and hour line labels`.
- Temporary files go to `tmp/`, which is ignored by git.
