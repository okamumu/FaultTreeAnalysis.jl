struct FT2Node{NameT}
    mgr::FTManager{NameT}
    node::FTNode
end

function Base.:&(a::FT2Node{NameT}, b::FT2Node{NameT})::FT2Node{NameT} where {NameT}
    gate = create_and_gate(a.mgr, [a.node, b.node])
    return FT2Node(a.mgr, gate)
end

function Base.:|(a::FT2Node{NameT}, b::FT2Node{NameT})::FT2Node{NameT} where {NameT}
    gate = create_or_gate(a.mgr, [a.node, b.node])
    return FT2Node(a.mgr, gate)
end

"""
    ftvar(mgr::FTManager, name::Symbol) -> FT2Node

Create a basic event (leaf node) in the fault tree.

# Arguments
- `mgr`: The fault tree manager
- `name`: Symbolic name for the basic event

# Returns
An `FT2Node` wrapping the created leaf

# Example
```julia
mgr = FTManager()
pump = ftvar(mgr, :Pump1)
valve = ftvar(mgr, :Valve1)
```
"""
function ftvar(mgr::FTManager{NameT}, name::NameT)::FT2Node{NameT} where {NameT}
    l = create_leaf(mgr, name)
    return FT2Node(mgr, l)
end

"""
    ftkofn(k::Int, children...) -> FT2Node

Create a K-of-N gate that outputs true when at least K out of N children are true.

# Arguments
- `k`: Threshold value (minimum number of true inputs)
- `children...`: Variable number of `FT2Node` inputs (the N children)

# Returns
An `FT2Node` wrapping the created K-of-N gate

# Example
```julia
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)
# 2-of-3 gate
system = ftkofn(2, a, b, c)
```
"""
function ftkofn(k::Int, cs::FT2Node{NameT}...)::FT2Node{NameT} where {NameT}
    children = collect(cs)
    mgr = children[1].mgr
    child_nodes = [child.node for child in children]
    gate = create_kofn_gate(mgr, k, child_nodes)
    return FT2Node(mgr, gate)
end

function build_bdd(top::FT2Node{NameT}; order::Vector{NameT}) where {NameT}
    mgr = top.mgr
    return build_bdd(mgr, top.node; order=order)
end

function build_zdd(top::FT2Node{NameT}; order::Vector{NameT}) where {NameT}
    mgr = top.mgr
    return build_zdd(mgr, top.node; order=order)
end

function build_zdd_mcs(top::FT2Node{NameT}; order::Vector{NameT}) where {NameT}
    mgr = top.mgr
    return build_zdd_mcs(mgr, top.node; order=order)
end

function refine(top::FT2Node{NameT})::Tuple{FT2Node{NameT}, FTNode} where {NameT}
    newmgr, newtop = refine(top.node)
    return FT2Node(newmgr, newtop)
end
