
"""
    build_bdd(mgr::FTManager, top::FTNode; order::Vector{Symbol}) -> (BDD, Int, Dict)
    build_bdd(top::FT2Node; order::Vector{Symbol}) -> (BDD, Int, Dict)

Build a Binary Decision Diagram from a fault tree.

# Arguments
- `mgr`: The fault tree manager
- `top`: The top event of the fault tree
- `order`: Variable ordering (vector of symbols)

# Returns
- `bdd`: The constructed BDD
- `root_id`: ID of the root node
- `memo`: Memoization cache

# Example
```julia
bdd, root_id, memo = build_bdd(mgr, top, order=[:A, :B])
```
"""
function build_bdd(mgr::FTManager, top::FTNode; order::Vector{Symbol})
    order = reverse(order)  # process from lowest to highest

    bdd = BDD()
    memo = Dict{FrontierState,Int}()

    function _build(fs::FrontierState, level::Int)
        ## check terminal
        v = getstate(top, fs)
        if v == T
            return 1 # True terminal
        elseif v == F
            return 0 # False terminal
        end
        varsym = order[level]
        get!(memo, fs) do
            # 0-side
            fs0 = next(fs, mgr.vars[varsym], F)
            n0 = _build(fs0, level-1)
            # 1-side
            fs1 = next(fs, mgr.vars[varsym], T)
            n1 = _build(fs1, level-1)
            create_bdd_node(bdd, getvar(mgr, varsym).id, level, n0, n1)
        end
    end

    fs0 = create_initial_state(mgr)
    root_id = _build(fs0, length(order))
    @debug "Built BDD with root ID: $root_id"
    @debug "Size of memo: $(length(memo))"
    @debug "Number of BDD nodes: $(length(bdd.nodes))"
    return bdd, root_id, memo
end
