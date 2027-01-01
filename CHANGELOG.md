# Changelog

## unreleased

- Complete the Graphs.jl graph interface for `VNGraph` with edge iteration, neighbor queries, checked mutation, and consistent zero-based C to one-based Julia indexing.
- Add Graphs.jl interface and regression tests, including self-loop and conversion coverage.
- Optimize conversion from `VNGraph` to `SimpleGraph` by constructing adjacency lists in bulk; reject directed graph conversion explicitly.
- Add `VNAlgorithm` dispatch for the native vertex- and edge-chromatic-number routines when the corresponding Graphs.jl declarations are available.
- Document the native graph interface, conversion ownership, coloring API, and add conversion/interface benchmarks.

## 1.1.0 - 2026-09-22

- Fix package loading on Julia 1.13 with native very_nauty bindings.
- Fix a crash when generating a graph with zero edge probability.
