
abstract type ZddStackValue{T} end

struct StackNode{NameT} <: ZddStackValue{NameT}
    node::ZDDNode
end

struct StackPush{NameT} <: ZddStackValue{NameT}
    name::NameT
end

struct StackPop{NameT} <: ZddStackValue{NameT} end

mutable struct ZddPathIterator{NameT}
    zdd::ZDDManager
    root::ZDDNode
    varlabels::Vector{NameT}
    
    next_stack::Vector{ZddStackValue{NameT}}
    current_path::Vector{NameT}
end

"""
    zdd_paths(bdd::BDD, mgr::FTManager, root_id::Int) -> ZddPathIterator

Create an iterator for enumerating all paths in a ZDD.

# Arguments
- `bdd`: The ZDD structure
- `mgr`: The fault tree manager
- `root_id`: ID of the root node

# Returns
An iterator that yields each path as a `Vector{String}`

# Example
```julia
for path in zdd_paths(zdd, mgr, root_id)
    println("Path: ", join(path, ", "))
end
```
"""
function zdd_paths(zdd::ZDDManager, root::ZDDNode, varlabels::Vector{NameT}) where {NameT}
    next_stack = ZddStackValue{NameT}[StackNode{NameT}(root)]
    current_path = NameT[]
    
    return ZddPathIterator(zdd, root, varlabels, next_stack, current_path)
end

Base.eltype(::Type{ZddPathIterator{NameT}}) where {NameT} = Vector{NameT}

function Base.length(iter::ZddPathIterator{NameT}) where {NameT}
    return count_zdd(iter.zdd, iter.root)
end

function Base.iterate(iter::ZddPathIterator{NameT}, state=nothing) where {NameT}
    zdd = iter.zdd
    varlabels = iter.varlabels
    
    while !isempty(iter.next_stack)
        stackvalue = pop!(iter.next_stack)
        
        if stackvalue isa StackNode
            node = stackvalue.node
            
            if node_id(node) == node_id(zdd_base(zdd))
                return (copy(iter.current_path), true)
            elseif node_id(node) == node_id(zdd_empty(zdd))
                # none
            else # nonterminal node
                index = node_index(node)
                var_name = varlabels[index+1] # +1 because node_index is 0-based
                push!(iter.next_stack, StackPop{NameT}())
                push!(iter.next_stack, StackNode{NameT}(then_node(node)))
                push!(iter.next_stack, StackPush{NameT}(var_name))
                push!(iter.next_stack, StackNode{NameT}(else_node(node)))
            end
        elseif stackvalue isa StackPush
            push!(iter.current_path, stackvalue.name)            
        elseif stackvalue isa StackPop
            pop!(iter.current_path)
        end
    end
    return nothing
end

"""
    count_zdd(zdd::ZDDManager, root::ZDDNode) -> Int

Count the number of paths in a ZDD by recursively traversing the nodes.

# Arguments
- `zdd`: The ZDD manager
- `root`: The root node of the ZDD

# Returns
The exact number of paths as an `Int`

# Example
```julia
zdd, root, memo = build_zdd_mcs(top; order=[:A, :B, :C])
count = count_zdd(zdd, root)
println("Number of minimal cut sets: ", count)
```

# Note
This function traverses the ZDD structure recursively to compute the exact
count without floating-point rounding issues.
"""
function count_zdd(zdd::ZDDManager, root::ZDDNode)::Int
    memo = Dict{NodeId,Int}()
    basenode = zdd_base(zdd)
    emptynode = zdd_empty(zdd)
    
    function _count(node::ZDDNode)::Int
        nodeid = node_id(node)
        get!(memo, nodeid) do
            if node_id(node) == node_id(basenode)
                return 1
            elseif node_id(node) == node_id(emptynode)
                return 0
            else
                c0 = _count(else_node(node))
                c1 = _count(then_node(node))
                return c0 + c1
            end
        end
    end
    
    return _count(root)
end
