
"""
    todot(bdd::BDD, mgr::FTManager, root_id::Int) -> String

Convert a BDD or ZDD to DOT format for visualization with Graphviz.

# Arguments
- `bdd`: The BDD/ZDD structure
- `mgr`: The fault tree manager
- `root_id`: ID of the root node

# Returns
A string containing the DOT graph representation

# Example
```julia
dot_string = todot(bdd, mgr, root_id)
open("diagram.dot", "w") do f
    write(f, dot_string)
end
# Then: dot -Tpng diagram.dot -o diagram.png
```
"""
function todot(bdd::BDD, mgr::FTManager, root_id::Int)::String
    lines = String[]
    push!(lines, "digraph BDD {")
    push!(lines, "  node [shape=circle];")
    visited = Set{Int}()

    function _dot(node_id::Int)
        if node_id in visited
            return
        end
        push!(visited, node_id)
        node = getnode(bdd, node_id)
        if node.level == 0
            # terminal node
            label = node.id == 0 ? "0" : "1"
            push!(lines, @sprintf("  %d [shape=square,label=\"%s\"];", node.id, label))
            return
        end
        var_name = String(getvar(mgr, node.var).name)
        push!(lines, @sprintf("  %d [label=\"%s\"];", node.id, var_name))
        push!(lines, @sprintf("  %d -> %d [style=dashed];", node.id, node.low))
        push!(lines, @sprintf("  %d -> %d [style=solid];", node.id, node.high))
        _dot(node.low)
        _dot(node.high)
    end

    _dot(root_id)

    # for node in bdd.nodes
    #     if node.level == 0
    #         # terminal node
    #         label = node.id == 0 ? "False" : "True"
    #         push!(lines, @sprintf("  %d [shape=box,label=\"%s\"];", node.id, label))
    #     else
    #         push!(lines, @sprintf("  %d [label=\"%s\"];", node.id, getvar(mgr, node.var).name))
    #         push!(lines, @sprintf("  %d -> %d [style=dashed];", node.id, node.low))
    #         push!(lines, @sprintf("  %d -> %d [style=solid];", node.id, node.high))
    #     end
    # end
    push!(lines, "}")
    return join(lines, "\n")
end
