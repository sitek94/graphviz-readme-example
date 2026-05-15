# Graphviz README Diagram Example

Minimal example of a status-colored tree diagram rendered from Graphviz
DOT, with light/dark theme support via GitHub's `prefers-color-scheme`.
Status colors use the "alpha badge" pattern (Tailwind `color-400` at low
opacity) so one set of hex values reads correctly on both backgrounds.

<p align="left">
  <span style="font-size: 16px;">Legend</span><br>
  <img src="./legend.svg" alt="Status legend" width="320">
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./graph-large-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./graph-large-light.svg">
    <img src="./graph-large-light.svg" alt="Side projects graph (large)" width="900">
  </picture>
</p>


## Quick start

To add an item, edit `graph.dot` with two lines:

```
"Web" -- "new project (idea)";
"new project (idea)" [${IDEA_BADGE}];
```

The first line connects it to the tree; the second binds a status color.
Available statuses: `idea`, `in-progress`, `stable`, `blocked`,
`archived`. Push to `main` and GitHub Actions regenerates the SVGs.

To preview locally:

```
brew install graphviz gettext   # macOS; Ubuntu: graphviz gettext-base
scripts/render-diagram.sh
```

## Reference

### Layout

- `graph.dot` - diagram source. References named variables only
  (`${IDEA_BADGE}`, `${SIZE_LG}`, `${EDGE_COLOR}`). No hex codes, no
  magic numbers.
- `scripts/render-diagram.sh` - single source of truth for all colors
  and sizes. Renders both SVGs.
- `graph-light.svg`, `graph-dark.svg` - generated outputs. The
  `<picture>` element above references both.
- `.github/workflows/render-diagram.yml` - regenerates SVGs on push.

### How rendering works

The script defines two layers of substitution variables:

- **Atoms**: the underlying values. Color atoms (`BLUE_BADGE`,
  `YELLOW_BADGE`, ...) contain a three-attribute DOT block for one
  Tailwind color. Size atoms (`SIZE_LG`, `SIZE_MD`) define the tier
  hierarchy (`penwidth` and `fontsize`).
- **Role mappings**: which atom each semantic role uses. For example,
  `IDEA_BADGE="$BLUE_BADGE"` and `STABLE_BADGE="$GREEN_BADGE"`.

`graph.dot` references the role variables. To recolor a status, change
its mapping line. To swap a Tailwind base color, edit the atom.

Only three values vary between light and dark themes:

| | Light | Dark |
|---|---|---|
| `EDGE_COLOR` | gray-500 | gray-300 |
| `DEFAULT_BORDER` | gray-600 | gray-200 |
| `DEFAULT_TEXT` | gray-900 | white |

Everything else (status badges, root accent, sizes) is shared across
both renders.

### Status convention

A leaf or branch is named `"<title> (<status>)"` and gets a badge via:

```
"project name (idea)" [${IDEA_BADGE}];
```

The parenthesized suffix is a human label, not auto-detected. You apply
both the name suffix and the badge attribute line. Status can ride on
any node, including non-leaf branches.

To add a new status: define a new atom in the script, map a role to it,
and reference the role from `graph.dot`.

## Design decisions

### Alpha-tinted fills, not two palettes

Status fills use `color-400` at 10% alpha. Because the page background
shows through, the same hex values look correct on both light and dark
pages. This sidesteps the usual "dark mode palette" problem where
darkened fills become muddy and statuses lose distinguishability.

### Two SVGs, not one

Status colors stay identical across themes. Only chrome (edges,
borders, neutral text) needs to differ - light pages want darker
chrome, dark pages want lighter. Two SVGs let the chrome vary while the
status colors stay constant. The `<picture>` element selects based on
`prefers-color-scheme`.

### envsubst with an explicit allowlist

The render pipeline is `envsubst <allowlist> < graph.dot | dot ...`.
Passing the allowlist means unknown `${X}` placeholders in `graph.dot`
are left as-is rather than silently substituted to empty strings, so a
typo produces a loud `dot` parse error instead of a missing color.

### Atom/role split for colors and sizes

Two levels of indirection - atoms (e.g. `BLUE_BADGE`) and roles (e.g.
`IDEA_BADGE`) - keep "what the color is" separate from "what role uses
it". Cost: one extra line per role. Benefit: recoloring a status is one
edit; remapping a status to a different base color is also one edit.

### Visual hierarchy through size atoms

Three tiers: root (`SIZE_LG`), mid-tier branches (`SIZE_MD`), leaves
(default). Tier styling lives in one place in the script rather than
scattered across node declarations in `graph.dot`.

## CI behavior

The workflow runs on push to `main` when `graph.dot`, the render
script, or the workflow itself changes. It renders both SVGs and
commits them back as `github-actions[bot]`.

Loop prevention is belt-and-suspenders:

- The `paths:` filter excludes `*.svg`, so a bot SVG commit does not
  re-trigger the workflow.
- The bot's commit message contains `[skip ci]` as a second signal in
  case the paths filter ever changes.

Before pushing, the workflow runs `git pull --rebase origin main` in
case a manual commit landed during the render.

## Gotchas

- **Branch protection on `main`.** A "Require pull request reviews"
  rule blocks the bot's direct push. Either allow GitHub Actions to
  bypass, or replace the direct commit with a PR-creating action.
- **Local theme previews.** `graph-preview-*.svg` (gitignored) bake the
  page background into the SVG so the diagram can be inspected on white
  vs dark without an external viewer.
