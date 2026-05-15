# Graphviz README Diagram Example

Minimal example of a status-colored tree diagram rendered from Graphviz DOT,
with light and dark variants picked up by GitHub's `prefers-color-scheme`.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./graph-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./graph-light.svg">
    <img src="./graph-light.svg" alt="Side projects graph" width="900">
  </picture>
</p>

## How it works

Status colors are hardcoded in `graph.dot` using the Tailwind "alpha badge"
pattern: fill = `color-400` at 10% alpha, border = `color-400` at 20-30%, text =
`color-400`. Because the fills are transparent, the same hex values look right
on both light and dark backgrounds.

What still varies per theme is chrome only: edge color, untagged-node border,
untagged-node text. `scripts/render-diagram.sh` defines those three values for
each theme, `envsubst`s them into `graph.dot`, and pipes to `dot` to produce
`graph-light.svg` and `graph-dark.svg`.

## Status convention

Each item is suffixed with its status, e.g. `"my project (idea)"`. To color a
node, add one line in the status block:

```
"my project (idea)" [color="#60a5fa4d", fillcolor="#60a5fa1a", fontcolor="#60a5fa"];
```

Statuses (and their Tailwind base colors): `idea` (blue-400), `in-progress`
(yellow-400/500), `stable` (green-400), `blocked` (red-400), `archived`
(gray-400). Status can ride on any node, not just leaves.

## How to update

1. Edit `graph.dot`.
2. Run `scripts/render-diagram.sh` to preview locally (needs `graphviz` and
   `gettext`; `brew install graphviz gettext` on macOS).
3. Commit and push. GitHub Actions re-renders both SVGs and commits them back
   if changed.
