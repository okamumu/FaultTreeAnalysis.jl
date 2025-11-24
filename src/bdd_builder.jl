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
function build_bdd(mgr::FTManager{NameT}, top::FTNode; order::Vector{NameT})::Tuple{BDDManager,BDDNode,Dict{FrontierState,BDDNode}} where {NameT}
    # order = reverse(order)  # process from lowest to highest
    bdd = BDDManager(nvars=length(order))
    zeroterminal = const0(bdd)
    oneterminal = const1(bdd)

    memo = Dict{FrontierState,BDDNode}()

    function _build(fs::FrontierState, level::Int)::BDDNode
        ## check terminal
        v = getstate(top, fs)
        if v == T
            return oneterminal # True terminal
        elseif v == F
            return zeroterminal # False terminal
        end
        v = getvar(mgr, order[level])
        get!(memo, fs) do
            # 0-side
            fs0 = next(fs, v, F)
            n0 = _build(fs0, level+1)
            # 1-side
            fs1 = next(fs, v, T)
            n1 = _build(fs1, level+1)
            bdd_mk(level-1, n1, n0) # level-1 because BDDManager is 0-indexed
        end
    end

    fs0 = create_initial_state(mgr)
    root = _build(fs0, 1)
    @debug "Size of memo: $(length(memo))"
    @debug "Number of BDD nodes: $(dag_size(root))"
    return bdd, root, memo
end
