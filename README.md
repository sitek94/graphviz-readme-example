# Graphviz README Diagram Example

Light/dark Graphviz diagram for GitHub READMEs. Status colors use Tailwind
`color-400` at low alpha so the same hex codes look right on either
background.

<p align="left">
  <strong>Legend</strong><br>
  <img src="./legend.svg" alt="Status legend" width="320">
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./graph-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./graph-light.svg">
    <img src="./graph-light.svg" alt="Side projects graph" width="900">
  </picture>
</p>

## Quick start

To add an item, edit `graph.dot`:

```
"Web" -- "new project";
"new project" [${IDEA_BADGE}];
```

Statuses: `idea`, `in-progress`, `stable`, `blocked`, `archived`. Push to
`main` and CI regenerates the SVGs.

Preview locally:

```
brew install graphviz gettext   # macOS; Ubuntu: graphviz gettext-base
scripts/render-diagram.sh                          # real SVGs (transparent bg)
scripts/render-diagram.sh --preview                # + bg baked in for visual review
scripts/render-diagram.sh --input other.dot        # render a different .dot file
```

## Layout

- `graph.dot` - diagram source; references named variables only.
- `scripts/render-diagram.sh` - palette, sizes, themes; renders both SVGs.
- `graph-light.svg`, `graph-dark.svg` - generated.
- `.github/workflows/render-diagram.yml` - re-renders on push.

## How rendering works

Two layers of variables in the script:

- **Atoms** (`BLUE_BADGE`, `SIZE_LG`, ...) - underlying values.
- **Roles** (`IDEA_BADGE=$BLUE_BADGE`, ...) - which atom each role uses.

`graph.dot` references roles. Recolor a status: change its mapping. Swap a
Tailwind base color: edit the atom.

Three values vary per theme:

| | Light | Dark |
|---|---|---|
| `EDGE_COLOR` | gray-500 | gray-300 |
| `DEFAULT_BORDER` | gray-600 | gray-200 |
| `DEFAULT_TEXT` | gray-900 | white |

Status badges, root accent, and sizes are shared across both renders.

## Status convention

Status is encoded by color. Each node gets one attribute line:

```
"project name" [${IDEA_BADGE}];
```

`legend.svg` is the color-to-name lookup. Status can ride on any node,
including non-leaf branches.

To add a status: new atom in the script, role mapping, reference in
`graph.dot`, swatch in `legend.svg`.

## Design decisions

**Alpha-tinted fills, not two palettes.** Fills are `color-400` at 10%
alpha; the page background shows through. Avoids the muddy-darks problem
of a separate dark palette.

**Two SVGs, not one.** Status colors stay identical across themes; only
chrome (edges, borders, neutral text) varies. The `<picture>` element
picks per `prefers-color-scheme`.

**`envsubst` with an explicit allowlist.** Unknown `${X}` placeholders
pass through verbatim instead of becoming empty strings, so a typo
produces a loud `dot` parse error.

**Atom/role split.** Keeps "what the color is" separate from "what role
uses it". Recoloring a status is one edit; remapping to a different base
color is one edit.

**Size atoms.** Three tiers (root, mid-branch, leaf) declared once in the
script, not scattered across node declarations.

## CI

Runs on push to `main` when `graph.dot`, the render script, or the
workflow changes. Renders both SVGs and commits them back as
`github-actions[bot]`.

Loop prevention: the `paths:` filter excludes `*.svg`, and the bot's
commit message includes `[skip ci]`. Before pushing, the workflow does
`git pull --rebase origin main` in case a manual commit landed during
the render.

## Gotchas

- **Branch protection on `main`** blocks the bot's direct push. Either
  allow GitHub Actions to bypass, or use a PR-creating action.
- **Local previews.** Run `scripts/render-diagram.sh --preview` to
  produce `*-preview-{light,dark}.svg` with the page bg baked in. These
  are gitignored.
