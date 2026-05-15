# Graphviz README Diagram Example

This repo is a minimal example of a README diagram generated from Graphviz
DOT. Edit `graph.dot`; GitHub Actions renders `graph.svg`; this README embeds
the generated SVG.

<p align="center">
  <img src="graph.svg" alt="Radial brainstorming graph generated from Graphviz DOT" width="720">
</p>

## How to update

1. Edit `graph.dot`.
2. Commit and push the change.
3. GitHub Actions regenerates `graph.svg` and commits it back if the output
   changed.
