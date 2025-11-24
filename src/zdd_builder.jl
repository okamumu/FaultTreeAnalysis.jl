const NodeId = UInt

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
zdd, root, memo = build_zdd(mgr, top, order=[:A, :B, :C])
```
"""
function build_zdd(mgr::FTManager{NameT}, top::FTNode; order::Vector{NameT})::Tuple{ZDDManager,ZDDNode,Dict{FrontierState,ZDDNode}} where {NameT}
    # order = reverse(order)  # process from lowest to highest
    zdd = ZDDManager(nvars=length(order))
    basenode = zdd_base(zdd)
    emptynode = zdd_empty(zdd)
    memo = Dict{FrontierState,ZDDNode}()

    function _build(fs::FrontierState, level::Int)
        ## check terminal
        v = getstate(top, fs)
        if v == T
            return basenode # base terminal
        elseif v == F
            return emptynode # empty terminal
        end
        v = getvar(mgr, order[level])
        get!(memo, fs) do
            # 0-side
            fs0 = next(fs, v, F)
            n0 = _build(fs0, level+1)
            # 1-side
            fs1 = next(fs, v, T)
            n1 = _build(fs1, level+1)
            zdd_mk(level-1, n1, n0) # level-1 because ZDDManager is 0-indexed
        end
    end

    fs0 = create_initial_state(mgr)
    root = _build(fs0, 1)

    @debug "Size of memo: $(length(memo))"
    @debug "Number of ZDD nodes: $(dag_size(root))"
    
    return zdd, root, memo
end

"""
    zdd_uncovered(F::ZDDNode, G::ZDDNode, memo::Dict{Tuple{NodeId, NodeId}, ZDDNode}) -> ZDDNode
Compute the uncovered set of ZDD F with respect to ZDD G.
This function returns a ZDD that contains all sets in F that are not covered by any set in G.
"""
function zdd_uncovered(F::ZDDNode, G::ZDDNode, memo::Dict{Tuple{NodeId, NodeId}, ZDDNode})::ZDDNode
    F.m === G.m || error("ZDD managers must match")
    mgr = F.m
    empty_node = zdd_empty(mgr)
    empty_id = node_id(empty_node)
    base_node = zdd_base(mgr)
    base_id = node_id(base_node)

    function _uncovered(f::ZDDNode, g::ZDDNode)::ZDDNode
        fid = node_id(f)
        gid = node_id(g)

        (fid == empty_id) && return empty_node
        (gid == empty_id) && return f
        (gid == base_id)  && return empty_node
        if fid == gid
            return empty_node
        end

        key = (fid, gid)
        get!(memo, key) do
            f_level = node_level(f)
            g_level = node_level(g)
            if f_level < g_level
                f_then = then_node(f)
                f_else = else_node(f)
                low = _uncovered(f_else, g)
                high = _uncovered(f_then, g)
                zdd_mk(node_index(f), high, low)
            elseif f_level > g_level
                g_else = else_node(g)
                _uncovered(f, g_else)
            else # level_f == level_g
                f_then = then_node(f)
                f_else = else_node(f)
                g_then = then_node(g)
                g_else = else_node(g)
                low = _uncovered(f_else, g_else)
                gunion = zdd_union(g_then, g_else)
                high = _uncovered(f_then, gunion)
                zdd_mk(node_index(f), high, low)
            end
        end
    end

    _uncovered(F, G)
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
zdd, root, memo = build_zdd_mcs(mgr, top, order=[:A, :B, :C])
num_mcs = count_zdd(zdd, root)
```
"""
function build_zdd_mcs(mgr::FTManager{NameT}, top::FTNode; order::Vector{NameT})::Tuple{ZDDManager,ZDDNode,Dict{FrontierState,ZDDNode}} where {NameT}
    zdd = ZDDManager(nvars=length(order))
    base_node = zdd_base(zdd)
    emptynode = zdd_empty(zdd)
    memo = Dict{FrontierState,ZDDNode}()
    uncovered_cache = Dict{Tuple{NodeId,NodeId},ZDDNode}()

    function _build_mcs(fs::FrontierState, level::Int)
        ## check terminal
        v = getstate(top, fs)
        if v == T
            return base_node # base terminal
        elseif v == F
            return emptynode # empty terminal
        end
        v = getvar(mgr, order[level])
        get!(memo, fs) do
            # 0-side
            fs0 = next(fs, v, F)
            n0 = _build_mcs(fs0, level+1)
            # 1-side
            fs1 = next(fs, v, T)
            n1 = _build_mcs(fs1, level+1)
            n1prime = zdd_uncovered(n1, n0, uncovered_cache)
            zdd_mk(level-1, n1prime, n0)
        end
    end

    fs0 = create_initial_state(mgr)
    root = _build_mcs(fs0, 1)

    @debug "Size of memo: $(length(memo))"
    @debug "Number of ZDD nodes: $(dag_size(root))"
    
    return zdd, root, memo
end