"""
    VNAlgorithm(; timeout=0)

Select the exact coloring algorithms implemented by `very_nauty`.

The `timeout` is a non-negative integer number of seconds of process CPU time.
A value of zero disables the timeout. If the native solver reaches a nonzero
timeout before finding an exact answer, the Graphs.jl method throws an error
rather than presenting an incomplete result as exact.

The native coloring implementation uses process-global C state, so calls are
serialized within this package.
"""
struct VNAlgorithm
    timeout::Lib.clock_t
    function VNAlgorithm(; timeout::Integer=0)
        timeout >= 0 || throw(ArgumentError("timeout must be non-negative"))
        new(Lib.clock_t(timeout))
    end
end

const _VN_COLORING_LOCK = ReentrantLock()

function _as_vngraph(g::Graphs.AbstractGraph)
    Graphs.is_directed(g) &&
        throw(ArgumentError("very_nauty coloring algorithms support undirected graphs only"))
    return g isa VNGraph ? VNGraph(g) : VNGraph(Graphs.SimpleGraph(g))
end

function _chromatic_number(g::Graphs.AbstractGraph, alg::VNAlgorithm)
    vng = _as_vngraph(g)
    result = lock(_VN_COLORING_LOCK) do
        Lib.graph_chromatic_number(vng.ptr, alg.timeout)
    end
    result == -1 &&
        throw(ErrorException("very_nauty did not find an exact chromatic number before the timeout"))
    return Int(result)
end

function _edge_chromatic_number(g::Graphs.AbstractGraph, alg::VNAlgorithm)
    vng = _as_vngraph(g)
    result = lock(_VN_COLORING_LOCK) do
        Lib.graph_edge_chromatic_number(vng.ptr, alg.timeout)
    end
    result == -1 &&
        throw(ErrorException("very_nauty did not find an exact edge chromatic number before the timeout"))
    return Int(result)
end

# Graphs.jl keeps these declarations private until the coloring API is settled.
# Define methods only when the Graphs.jl version in the active environment has
# declared the shared function names (see JuliaGraphs/Graphs.jl#529).
if isdefined(Graphs, :chromatic_number)
    @eval Graphs begin
        function chromatic_number(g::AbstractGraph, alg::$(VNAlgorithm))
            $(GlobalRef(@__MODULE__, :_chromatic_number))(g, alg)
        end
    end
end

if isdefined(Graphs, :edge_chromatic_number)
    @eval Graphs begin
        function edge_chromatic_number(g::AbstractGraph, alg::$(VNAlgorithm))
            $(GlobalRef(@__MODULE__, :_edge_chromatic_number))(g, alg)
        end
    end
end
