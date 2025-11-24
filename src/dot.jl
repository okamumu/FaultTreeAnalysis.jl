"""
    ft_to_dot(top::FTNode) -> String

Generate DOT language representation of a fault tree for visualization.

# Arguments
- `top`: The top (root) node of the fault tree

# Returns
A string containing the DOT language representation of the fault tree

# Example
```julia
mgr = FTManager()
a = create_leaf(mgr, :A)
b = create_leaf(mgr, :B)
gate = create_and_gate(mgr, [a, b])
dot_str = ft_to_dot(gate)
println(dot_str)
```

# Note
The output can be visualized using Graphviz tools like `dot`:
```bash
echo "\$dot_str" | dot -Tpng -o faulttree.png
```
"""
function ft_to_dot(top::FTNode)
    io = IOBuffer()
    println(io, "digraph FaultTree {")
    println(io, "  rankdir=TB;")
    println(io, "  node [fontname=\"Arial\"];")
    
    visited = Set{UInt}()
    node_counter = Ref(0)
    node_ids = Dict{UInt, String}()
    
    function get_node_id(ftnode::FTNode)
        obj_id = objectid(ftnode)
        if haskey(node_ids, obj_id)
            return node_ids[obj_id]
        else
            id_str = "node_$(node_counter[])"
            node_ids[obj_id] = id_str
            node_counter[] += 1
            return id_str
        end
    end
    
    function traverse(ftnode::FTNode)
        # Skip if already visited for printing node definition
        obj_id = objectid(ftnode)
        if obj_id in visited
            return
        end
        push!(visited, obj_id)
        
        node_id = get_node_id(ftnode)
        
        # Define node appearance based on type
        if ftnode isa FTLeaf
            println(io, "  $node_id [label=\"$(ftnode.name)\", shape=ellipse, style=filled, fillcolor=lightgrey];")
        elseif ftnode isa FTANDGate
            println(io, "  $node_id [label=\"AND\", shape=box, style=filled, fillcolor=lightblue];")
            # Print edges and traverse children
            for child in ftnode.children
                child_id = get_node_id(child)
                println(io, "  $node_id -> $child_id;")
            end
            for child in ftnode.children
                traverse(child)
            end
        elseif ftnode isa FTORGate
            println(io, "  $node_id [label=\"OR\", shape=box, style=filled, fillcolor=lightgreen];")
            # Print edges and traverse children
            for child in ftnode.children
                child_id = get_node_id(child)
                println(io, "  $node_id -> $child_id;")
            end
            for child in ftnode.children
                traverse(child)
            end
        elseif ftnode isa FTKofNGate
            println(io, "  $node_id [label=\"$(ftnode.k)/$(length(ftnode.children))\", shape=trapezium, style=filled, fillcolor=orange];")
            # Print edges and traverse children
            for child in ftnode.children
                child_id = get_node_id(child)
                println(io, "  $node_id -> $child_id;")
            end
            for child in ftnode.children
                traverse(child)
            end
        end
    end
    
    traverse(top)
    println(io, "}")
    return String(take!(io))
end

