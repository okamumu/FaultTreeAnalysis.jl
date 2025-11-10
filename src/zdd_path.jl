
abstract type ZddStackValue end

struct StackNode <: ZddStackValue
    id::Int
end

struct StackPush <: ZddStackValue
    name::String
end

struct StackPop <: ZddStackValue end
const STACK_POP = StackPop()

mutable struct ZddPathIterator
    bdd::BDD
    mgr::FTManager
    root_id::Int
    
    next_stack::Vector{ZddStackValue}
    current_path::Vector{String}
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
function zdd_paths(bdd::BDD, mgr::FTManager, root_id::Int)
    next_stack = ZddStackValue[StackNode(root_id)]
    current_path = String[]
    
    return ZddPathIterator(bdd, mgr, root_id, next_stack, current_path)
end

Base.eltype(::Type{ZddPathIterator}) = Vector{String}

function Base.length(iter::ZddPathIterator)
    return count_zdd(iter.bdd, iter.root_id)
end

function Base.iterate(iter::ZddPathIterator, state=nothing)
    bdd = iter.bdd
    mgr = iter.mgr
    
    while !isempty(iter.next_stack)
        stackvalue = pop!(iter.next_stack)
        
        if stackvalue isa StackNode
            node_id = stackvalue.id
            node = getnode(bdd, node_id)
            
            if node.level == 0
                if node.id == 1
                    return (copy(iter.current_path), true)
                elseif node.id == 0
                    # none
                end
            else
                var_name = String(mgr.leaves[node.var].name)
                push!(iter.next_stack, STACK_POP)
                push!(iter.next_stack, StackNode(node.high))
                push!(iter.next_stack, StackPush(var_name))
                push!(iter.next_stack, StackNode(node.low))
            end
        elseif stackvalue isa StackPush
            push!(iter.current_path, stackvalue.name)            
        elseif stackvalue isa StackPop
            pop!(iter.current_path)
        end
    end
    return nothing
end
