struct FT2Node
    mgr::FTManager
    node::FTNode
end

function Base.:&(a::FT2Node, b::FT2Node)::FT2Node
    gate = create_and_gate(a.mgr, [a.node, b.node])
    return FT2Node(a.mgr, gate)
end

function Base.:|(a::FT2Node, b::FT2Node)::FT2Node
    gate = create_or_gate(a.mgr, [a.node, b.node])
    return FT2Node(a.mgr, gate)
end

function ftvar(mgr::FTManager, name::Symbol)::FT2Node
    l = create_leaf(mgr, name)
    return FT2Node(mgr, l)
end

function ftkofn(k::Int, cs...)::FT2Node
    children = collect(cs)
    mgr = children[1].mgr
    child_nodes = [child.node for child in children]
    gate = create_kofn_gate(mgr, k, child_nodes)
    return FT2Node(mgr, gate)
end

function build_bdd(top::FT2Node; order::Vector{Symbol})
    mgr = top.mgr
    return build_bdd(mgr, top.node; order=order)
end

function build_zdd(top::FT2Node; order::Vector{Symbol})
    mgr = top.mgr
    return build_zdd(mgr, top.node; order=order)
end

function build_zdd_mcs(top::FT2Node; order::Vector{Symbol})
    mgr = top.mgr
    return build_zdd_mcs(mgr, top.node; order=order)
end

function refine(top::FT2Node)
    newmgr, newtop = refine(top.node)
    return FT2Node(newmgr, newtop)
end
