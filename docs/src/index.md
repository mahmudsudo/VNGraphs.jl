# VNGraphs.jl

`VNGraphs.jl` is a Julia wrapper around the `very_nauty` C graph library.
It provides an undirected graph type backed by the native library and integrates
that type with the Graphs.jl graph interface.

```@docs
VNGraphs.VNGraph
VNGraphs.VNAlgorithm
```

## Convert a graph

Use `VNGraph` to copy an undirected Graphs.jl graph into the native
`very_nauty` representation. Convert back with `SimpleGraph`.

```jldoctest
julia> using Graphs, VNGraphs

julia> g = path_graph(4);

julia> vng = VNGraph(g);

julia> SimpleGraph(vng) == g
true
```

Conversion preserves the vertex count, edges, and self-loops. Directed graphs
are rejected because `very_nauty` represents undirected graphs.

The conversion is a copy, not a zero-copy view. `very_nauty` owns its graph
structure and adjacency allocations, while Graphs.jl graph types own Julia
adjacency data. The C API does not expose a constructor that adopts external
adjacency buffers with a shared lifetime. The reverse conversion therefore
constructs Julia adjacency lists in bulk, avoiding one `add_edge!` call per
edge.

## Graphs.jl interface

`VNGraph` supports the core graph operations:

- `nv`, `ne`, `vertices`, and `edges`
- `has_vertex` and `has_edge` (including edge-object queries)
- `neighbors`, `inneighbors`, and `outneighbors`
- `add_vertex!`, `add_edge!`, and `rem_edge!`

Vertex indices exposed to Julia are one-based. The wrapper translates them to
the zero-based indices used by the C library. Neighbor lists are returned in
sorted order. `VNGraph` is undirected; `inneighbors` and `outneighbors`
therefore return the same neighbors.

```jldoctest
julia> using Graphs, VNGraphs

julia> g = VNGraph(path_graph(3));

julia> (nv(g), ne(g), collect(vertices(g)))
(3, 2, UInt32[1, 2, 3])

julia> has_edge(g, 1, 2)
true

julia> collect(Int, neighbors(g, 2))
2-element Vector{Int64}:
 1
 3
```

## Coloring algorithms

`VNAlgorithm` selects the exact vertex- and edge-coloring algorithms provided
by `very_nauty`. Its optional `timeout` is expressed in seconds of process CPU
time; zero means no timeout. A timeout that prevents an exact result is reported
as an error.

The methods extend the shared `Graphs.chromatic_number(g, alg)` and
`Graphs.edge_chromatic_number(g, alg)` declarations when those declarations
are available in the installed Graphs.jl version. The Graphs.jl coloring API is
being coordinated in [JuliaGraphs/Graphs.jl#529](https://github.com/JuliaGraphs/Graphs.jl/pull/529).

```julia
using Graphs, VNGraphs

g = cycle_graph(5)
chi = Graphs.chromatic_number(g, VNAlgorithm())
chi_edge = Graphs.edge_chromatic_number(g, VNAlgorithm(timeout=10))
```

