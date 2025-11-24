"""
    ftprob(root::BDDNode; ps::Vector{Float64}) -> Float64
Compute the probability of the fault tree represented by the BDD rooted at `root`,
given the probabilities of basic events.
# Arguments
- `root`: The root node of the BDD representing the fault tree
- `ps`: A vector of probabilities for each basic event, indexed by variable order in the BDD
# Returns
The computed probability of the fault tree event
# Example
```julia
mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
gate = create_and_gate(mgr, [a.node, b.node])
bdd, root_id, _ = build_bdd(mgr, gate; order=[:A, :B])
root_node = get_bdd_node(bdd, root_id)
probabilities = [0.1, 0.2] # P(A) = 0.1, P(B) = 0.2
p = ftprob(root_node; ps=probabilities)
println("Fault tree probability: ", p)
```
"""
function ftprob(root::BDDNode, ps::Vector{Float64})
    mgr = root.m
    memo = Dict{NodeId, Float64}()
    const1id = node_id(const1(mgr))
    const0id = node_id(const0(mgr))

    function go(n::BDDNode)
        key = node_id(n)
        if key == const1id
            return 1.0
        elseif key == const0id
            return 0.0
        end
        get!(memo, key) do
            i = Int(node_index(n)) + 1
            t = then_node(n)
            e = else_node(n)
            pt = go(t)
            pe = go(e)
            pvar = ps[i]
            val = pvar * pt + (1.0 - pvar) * pe
            return val
        end
    end

    return go(root)
end
