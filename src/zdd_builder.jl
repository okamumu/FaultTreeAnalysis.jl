
"""
    build_zdd(mgr::FTManager, top::FTNode; order::Vector{Symbol}) -> (BDD, Int, Dict)
    build_zdd(top::FT2Node; order::Vector{Symbol}) -> (BDD, Int, Dict)

Build a Zero-suppressed Binary Decision Diagram from a fault tree.

# Arguments
- `mgr`: The fault tree manager
- `top`: The top event of the fault tree
- `order`: Variable ordering (vector of symbols)

# Returns
- `zdd`: The constructed ZDD (as a BDD structure)
- `root_id`: ID of the root node
- `memo`: Memoization cache

# Example
```julia
zdd, root_id, memo = build_zdd(mgr, top, order=[:A, :B, :C])
```
"""
function build_zdd(mgr::FTManager, top::FTNode; order::Vector{Symbol})
    order = reverse(order)  # process from lowest to highest

    zdd = BDD()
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
            fs0 = next(fs, getvar(mgr, varsym), F)
            n0 = _build(fs0, level-1)
            # 1-side
            fs1 = next(fs, getvar(mgr, varsym), T)
            n1 = _build(fs1, level-1)

            create_zdd_node(zdd, getvar(mgr, varsym).id, level, n0, n1)
        end
    end

    fs0 = create_initial_state(mgr)
    root_id = _build(fs0, length(order))

    @debug "Built ZDD with root ID: $root_id"
    @debug "Size of memo: $(length(memo))"
    @debug "Number of ZDD nodes: $(length(zdd.nodes))"

    return zdd, root_id, memo
end

"""
    build_zdd_mcs(mgr::FTManager, top::FTNode; order::Vector{Symbol}) -> (BDD, Int, Dict)
    build_zdd_mcs(top::FT2Node; order::Vector{Symbol}) -> (BDD, Int, Dict)

Build a ZDD representing minimal cut sets (MCS) of a fault tree.

This function constructs a ZDD that only contains minimal cut sets, filtering out
non-minimal sets during construction.

# Arguments
- `mgr`: The fault tree manager
- `top`: The top event of the fault tree
- `order`: Variable ordering (vector of symbols)

# Returns
- `zdd`: The constructed ZDD containing only minimal cut sets
- `root_id`: ID of the root node
- `memo`: Memoization cache

# Example
```julia
zdd, root_id, memo = build_zdd_mcs(mgr, top, order=[:A, :B, :C])
num_mcs = count_zdd(zdd, root_id)
```
"""
function build_zdd_mcs(mgr::FTManager, top::FTNode; order::Vector{Symbol})
    order = reverse(order)  # process from lowest to highest

    zdd = BDD()
    memo = Dict{FrontierState,Int}()
    uncovered_cache = Dict{Tuple{Int,Int},Int}()
    union_cache = Dict{Tuple{Int,Int},Int}()

    function _union(f::Int, g::Int)::Int
        (f == 0) && return g
        (g == 0) && return f
        (f == g) && return f

        key = f < g ? (f,g) : (g,f)
        get!(union_cache, key) do
            fnode = getnode(zdd, f)
            gnode = getnode(zdd, g)
            if fnode.level > gnode.level # ZDD tree of f is higher than g
                low = _union(fnode.low, g)
                create_zdd_node(zdd, fnode.var, fnode.level, low, fnode.high)
            elseif fnode.level < gnode.level # ZDD tree of g is higher than f
                low = _union(f, gnode.low)
                create_zdd_node(zdd, gnode.var, gnode.level, low, gnode.high)
            else # level_f == level_g
                low = _union(fnode.low, gnode.low)
                high = _union(fnode.high, gnode.high)
                create_zdd_node(zdd, fnode.var, fnode.level, low, high)
            end
        end
    end

    function _uncovered(f::Int, g::Int)::Int
        (f == 0) && return 0
        (g == 0) && return f
        (g == 1) && return 0
        if f == g
            return 0
        end

        key = (f, g)
        get!(uncovered_cache, key) do
            fnode = getnode(zdd, f)
            gnode = getnode(zdd, g)
            if fnode.level > gnode.level # ZDD tree of f is higher than g
                low = _uncovered(fnode.low, g)
                high = _uncovered(fnode.high, g)
                create_zdd_node(zdd, fnode.var, fnode.level, low, high)
            elseif fnode.level < gnode.level # ZDD tree of g is higher than f
                _uncovered(f, gnode.low)
            else # level_f == level_g
                low = _uncovered(fnode.low, gnode.low)
                gunion = _union(gnode.high, gnode.high)
                high = _uncovered(fnode.high, gunion)
                create_zdd_node(zdd, fnode.var, fnode.level, low, high)
            end
        end
    end

    function _build_mcs(fs::FrontierState, level::Int)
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
            fs0 = next(fs, getvar(mgr, varsym), F)
            n0 = _build_mcs(fs0, level-1)
            # 1-side
            fs1 = next(fs, getvar(mgr, varsym), T)
            n1 = _build_mcs(fs1, level-1)

            n1prime = _uncovered(n1, n0)

            create_zdd_node(zdd, getvar(mgr, varsym).id, level, n0, n1prime)
        end
    end

    fs0 = create_initial_state(mgr)
    root_id = _build_mcs(fs0, length(order))

    @debug "Built ZDD MCS with root ID: $root_id"
    @debug "Size of memo: $(length(memo))"
    @debug "Number of ZDD nodes: $(length(zdd.nodes))"

    return zdd, root_id, memo
end