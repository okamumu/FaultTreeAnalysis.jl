
abstract type FTNode end
abstract type FTGate <: FTNode end

const FTID = Int

mutable struct FTLeaf{NameT} <: FTNode
    id::FTID
    parents::Vector{FTNode}
    name::NameT
end

mutable struct FTANDGate <: FTGate
    id::FTID
    parents::Vector{FTGate}
    children::Vector{FTNode}
end

mutable struct FTORGate <: FTGate
    id::FTID
    parents::Vector{FTGate}
    children::Vector{FTNode}
end

mutable struct FTKofNGate <: FTGate
    id::FTID
    parents::Vector{FTGate}
    children::Vector{FTNode}
    k::Int
end

"""
    FTManager()

Fault tree manager that keeps track of all nodes (leaves and gates) in a fault tree.

# Fields
- `vars`: Dictionary mapping symbolic names to leaf nodes
- `gates`: Vector of all gate nodes
- `leaves`: Vector of all leaf nodes
- `next_gate_id`: Counter for assigning IDs to new gates
- `next_leaf_id`: Counter for assigning IDs to new leaves

# Example
```julia
mgr = FTManager()
```
"""
mutable struct FTManager{NameT}
    vars::Dict{Symbol,FTLeaf{NameT}}
    gates::Vector{FTGate}
    leaves::Vector{FTLeaf{NameT}}
    next_gate_id::FTID
    next_leaf_id::FTID
    function FTManager{NameT}() where {NameT}
        new(Dict{Symbol,FTLeaf{NameT}}(), Vector{FTGate}(), Vector{FTLeaf{NameT}}(), FTID(1), FTID(1))
    end
end

FTManager() = FTManager{Symbol}()

@inline function getvar(mgr::FTManager{NameT}, name::NameT)::FTLeaf{NameT} where {NameT}
    return mgr.vars[name]
end

@inline function getvar(mgr::FTManager{NameT}, id::FTID)::FTLeaf{NameT} where {NameT}
    return mgr.leaves[id]
end

function create_leaf(mgr::FTManager{NameT}, name::NameT)::FTLeaf{NameT} where NameT
    leaf = FTLeaf{NameT}(mgr.next_leaf_id, [], name)
    push!(mgr.leaves, leaf)
    mgr.vars[name] = leaf
    mgr.next_leaf_id += 1
    return leaf
end

function create_and_gate(mgr::FTManager{NameT}, children::Vector{<:FTNode})::FTANDGate where NameT
    gate = FTANDGate(mgr.next_gate_id, [], children)
    for child in children
        push!(child.parents, gate)
    end
    push!(mgr.gates, gate)
    mgr.next_gate_id += 1
    return gate
end

function create_or_gate(mgr::FTManager{NameT}, children::Vector{<:FTNode})::FTORGate where NameT
    gate = FTORGate(mgr.next_gate_id, [], children)
    for child in children
        push!(child.parents, gate)
    end
    push!(mgr.gates, gate)
    mgr.next_gate_id += 1
    return gate
end

function create_kofn_gate(mgr::FTManager{NameT}, k::Int, children::Vector{<:FTNode})::FTKofNGate where NameT
    gate = FTKofNGate(mgr.next_gate_id, [], children, k)
    for child in children
        push!(child.parents, gate)
    end
    push!(mgr.gates, gate)
    mgr.next_gate_id += 1
    return gate
end

"""
    refine(mgr::FTManager{NameT}, top::FTNode) -> (FTManager{NameT}, FTNode)

Refine a fault tree by removing unused nodes and renumbering IDs.

# Arguments
- `mgr`: The original fault tree manager
- `top`: The top event of the fault tree

# Returns
- `newmgr`: A new `FTManager` with only reachable nodes
- `newtop`: The new top node in the refined tree

# Example
```julia
newmgr, newtop = refine(mgr, top)
```
"""
function refine(::FTManager{NameT}, top::FTNode)::Tuple{FTManager{NameT}, FTNode} where NameT
    # create new FTManager by removing unused nodes and renumbering IDs
    newmgr = FTManager{NameT}()
    idmap_gate = Dict{FTID,FTID}()
    idmap_leaf = Dict{FTID,FTID}()
    visited = Set{FTNode}()

    function visit(node::FTNode)
        if node in visited
            return
        end
        push!(visited, node)
        if node isa FTLeaf
            newleaf = create_leaf(newmgr, node.name)
            idmap_leaf[node.id] = newleaf.id
        elseif node isa FTGate
            for child in node.children
                visit(child)
            end
            if node isa FTANDGate
                newgate = create_and_gate(newmgr, [child isa FTLeaf ? newmgr.leaves[idmap_leaf[child.id]] : newmgr.gates[idmap_gate[child.id]] for child in node.children])
            elseif node isa FTORGate
                newgate = create_or_gate(newmgr, [child isa FTLeaf ? newmgr.leaves[idmap_leaf[child.id]] : newmgr.gates[idmap_gate[child.id]] for child in node.children])
            elseif node isa FTKofNGate
                newgate = create_kofn_gate(newmgr, node.k, [child isa FTLeaf ? newmgr.leaves[idmap_leaf[child.id]] : newmgr.gates[idmap_gate[child.id]] for child in node.children])
            end
            idmap_gate[node.id] = newgate.id
        end
    end

    visit(top)
    newtop = top isa FTLeaf ? newmgr.leaves[idmap_leaf[top.id]] : newmgr.gates[idmap_gate[top.id]]
    return newmgr, newtop
end
