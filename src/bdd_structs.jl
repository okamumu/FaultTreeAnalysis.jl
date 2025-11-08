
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

function todot(mgr::FTManager, bdd::BDD)::String
    lines = String[]
    push!(lines, "digraph BDD {")
    push!(lines, "  node [shape=circle];")
    for node in bdd.nodes
        if node.level == 0
            # terminal node
            label = node.id == 0 ? "False" : "True"
            push!(lines, @sprintf("  %d [shape=box,label=\"%s\"];", node.id, label))
        else
            push!(lines, @sprintf("  %d [label=\"%s\"];", node.id, getvar(mgr, node.var).name))
            push!(lines, @sprintf("  %d -> %d [style=dashed];", node.id, node.low))
            push!(lines, @sprintf("  %d -> %d [style=solid];", node.id, node.high))
        end
    end
    push!(lines, "}")
    return join(lines, "\n")
end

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
