# Graphviz README Diagram Example

This repo is a minimal example of a README diagram generated from Graphviz DOT.
Edit `graph.dot`; GitHub Actions renders SVG files for light and dark GitHub
themes; this README embeds the generated diagram.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="graph-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="graph-light.svg">
    <img src="graph-light.svg" alt="Radial brainstorming graph generated from Graphviz DOT" width="720">
  </picture>
</p>

## How to update

1. Edit `graph.dot`.
2. Commit and push the change.
3. GitHub Actions regenerates `graph-light.svg` and `graph-dark.svg`, then
   commits them back if the output changed.
