
const BDDONE = 1
const BDDZERO = 0

mutable struct BDDNode
    id::Int
    var::Int
    level::Int
    low::Union{Int,Nothing}
    high::Union{Int,Nothing}
end

mutable struct BDD
    nodes::Vector{BDDNode}
    uniq::Dict{NTuple{3,Int},Int}
end

function BDDNode(bdd::BDD, var::Int, level::Int)::Int
    id = length(bdd.nodes)
    node = BDDNode(id, var, level, nothing, nothing)
    push!(bdd.nodes, node)
    return id
end

"""
    BDD()

Create a new Binary Decision Diagram with two terminal nodes.

# Returns
A new `BDD` with:
- Node 0: False terminal
- Node 1: True terminal

This function is typically called internally by `build_bdd` and `build_zdd`.
"""
function BDD()
    bdd = BDD(BDDNode[], Dict{NTuple{3,Int},Int}())
    # terminal nodes
    BDDNode(bdd, 0, 0) # id 0: False terminal
    BDDNode(bdd, 1, 0) # id 1: True terminal
    return bdd
end

@inline function getnode(bdd::BDD, id::Int)::BDDNode
    return bdd.nodes[id+1] # id starts from 0
end

function create_bdd_node(bdd::BDD, var::Int, level::Int, low::Int, high::Int)::Int
    if low == high
        return low
    end
    key = (var, low, high)
    get!(bdd.uniq, key) do
        id = BDDNode(bdd, var, level)
        node = getnode(bdd, id)
        node.low = low
        node.high = high
        id
    end
end

function create_zdd_node(zdd::BDD, var::Int, level::Int, low::Int, high::Int)::Int
    if high == BDDZERO
        return low
    end
    key = (var, low, high)
    get!(zdd.uniq, key) do
        id = BDDNode(zdd, var, level)
        node = getnode(zdd, id)
        node.low = low
        node.high = high
        id
    end
end

"""
    count_zdd(zdd::BDD, nodeid::Int) -> Int

Count the number of paths in a ZDD.

# Arguments
- `zdd`: The ZDD structure
- `nodeid`: ID of the node to start counting from (usually root)

# Returns
The number of distinct paths from the given node to the true terminal

# Example
```julia
num_paths = count_zdd(zdd, root_id)
println("Number of paths: \$num_paths")
```
"""
function count_zdd(zdd::BDD, nodeid::Int)::Int
    memo = Dict{Int,Int}()
    function _count(nid::Int)::Int
        get!(memo, nid) do
            node = getnode(zdd, nid)
            if node.level == 0
                return nid == 1 ? 1 : 0
            else
                c0 = _count(node.low)
                c1 = _count(node.high)
                return c0 + c1
            end
        end
    end
    return _count(nodeid)
end
