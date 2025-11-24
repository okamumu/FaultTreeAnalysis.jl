
struct FrontierState
    gatestates::Vector{FSTATE}
    gatedontcare::Vector{FSTATE}
    leafstates::Vector{FSTATE}
    leafdontcare::Vector{FSTATE}
end

# hash for FrontierState: if dontcare is 0, treat as DC
Base.hash(fs::FrontierState, h::UInt) = begin
    hh = h
    @inbounds for i in eachindex(fs.gatestates)
        s = (fs.gatedontcare[i] == 0) ? DC : fs.gatestates[i]
        hh = hash(s, hh)
    end
    @inbounds for i in eachindex(fs.leafstates)
        s = (fs.leafdontcare[i] == 0) ? DC : fs.leafstates[i]
        hh = hash(s, hh)
    end
    hh
end

function Base.:(==)(fs1::FrontierState, fs2::FrontierState)::Bool
    length(fs1.gatestates) != length(fs2.gatestates) && return false
    length(fs1.leafstates) != length(fs2.leafstates) && return false
    
    @inbounds for i in eachindex(fs1.gatestates)
        s1 = fs1.gatedontcare[i] == 0 ? DC : fs1.gatestates[i]
        s2 = fs2.gatedontcare[i] == 0 ? DC : fs2.gatestates[i]
        if s1 != s2
            return false
        end
    end
    @inbounds for i in eachindex(fs1.leafstates)
        s1 = fs1.leafdontcare[i] == 0 ? DC : fs1.leafstates[i]
        s2 = fs2.leafdontcare[i] == 0 ? DC : fs2.leafstates[i]
        if s1 != s2
            return false
        end
    end
    return true
end

function fsstring(fs::FrontierState, mgr::FTManager{NameT})::String where NameT
    parts = String[]
    for leaf in mgr.leaves
        state = getstate(leaf, fs)
        statechar = state == T ? "T" : state == F ? "F" : state == U ? "U" : "DC"
        if state != DC
            push!(parts, @sprintf("%s:%s", leaf.name, statechar))
        else
            push!(parts, @sprintf("%s:DC(%s)", leaf.name, fs.leafstates[Int(leaf.id)] == T ? "T" : fs.leafstates[Int(leaf.id)] == F ? "F" : "U"))
        end
    end
    for gate in mgr.gates
        state = getstate(gate, fs)
        statechar = state == T ? "T" : state == F ? "F" : state == U ? "U" : "DC"
        if state != DC
            push!(parts, @sprintf("G%d:%s", gate.id, statechar))
        else
            push!(parts, @sprintf("G%d:DC(%s)", gate.id, fs.gatestates[Int(gate.id)] == T ? "T" : fs.gatestates[Int(gate.id)] == F ? "F" : "U"))
        end
    end
    return join(parts, ", ")
end

function fscopy(fs::FrontierState)::FrontierState
    return FrontierState(copy(fs.gatestates), copy(fs.gatedontcare),
                         copy(fs.leafstates), copy(fs.leafdontcare))
end

function getstate(node::FTLeaf{NameT}, fs::FrontierState)::Int8 where NameT
    if fs.leafdontcare[Int(node.id)] == 0
        return DC
    else
        return fs.leafstates[Int(node.id)]
    end
end

function getstate(node::FTGate, fs::FrontierState)::FSTATE
    if fs.gatedontcare[Int(node.id)] == 0
        return DC
    else
        return fs.gatestates[Int(node.id)]
    end
end

function setstate!(node::FTLeaf, fs::FrontierState, newstate::FSTATE)::Nothing
    @assert newstate == T || newstate == F || newstate == DC
    if newstate == DC
        # one parent is determined
        fs.leafdontcare[Int(node.id)] -= 1
    else
        fs.leafstates[Int(node.id)] = newstate
    end
    return nothing
end

function setstate!(node::FTGate, fs::FrontierState, newstate::FSTATE)::Nothing
    @assert newstate == T || newstate == F || newstate == DC
    if newstate == DC
        # one parent is determined
        fs.gatedontcare[Int(node.id)] -= 1
    else
        fs.gatestates[Int(node.id)] = newstate
    end
    return nothing
end

function update!(node::FTNode, fs::FrontierState)
    upwardqueue = FTNode[node.parents...]
    downwardqueue = FTNode[]
    while !isempty(upwardqueue)
        node = pop!(upwardqueue)
        @debug "Updating node id=$(node isa FTLeaf ? node.id : node.id), type=$(typeof(node))"
        curstate = getstate(node, fs)
        @debug " Current state: $curstate"
        newstate = evaluate(node, fs)
        @debug " Evaluated new state: $newstate"
        # @assert newstate == T || newstate == F || newstate == U
        if curstate == U && (newstate == T || newstate == F)
            # determined
            setstate!(node, fs, newstate)
            push!(upwardqueue, node.parents...)
            # change states of children to DC if they are not DC
            if node isa FTGate
                push!(downwardqueue, node.children...)
                while !isempty(downwardqueue)
                    dnode = popfirst!(downwardqueue)
                    dcurstate = getstate(dnode, fs)
                    if dcurstate == T || dcurstate == F
                        setstate!(dnode, fs, DC)
                    elseif dcurstate == U && dnode isa FTGate
                        setstate!(dnode, fs, DC)
                        if getstate(dnode, fs) == DC
                            push!(downwardqueue, dnode.children...)
                        end
                    elseif dcurstate == U && dnode isa FTLeaf
                        setstate!(dnode, fs, DC)
                    end
                end
            end
        end
    end
end

function evaluate(node::FTLeaf{NameT}, fs::FrontierState)::FSTATE where NameT
    return getstate(node, fs)
end

function evaluate(node::FTANDGate, fs::FrontierState)::FSTATE
    st = getstate(node, fs)
    if st == U
        # @debug " Evaluating AND gate id=$(node.id)"
        # child_states = [evaluate(c, fs) for c in node.children]
        child_states = [getstate(c, fs) for c in node.children]
        # @debug " Child states: $child_states"
        any(==(F), child_states) && return F
        all(==(T), child_states) && return T
        return U
    else
        return st
    end
end

function evaluate(node::FTORGate, fs::FrontierState)::FSTATE
    st = getstate(node, fs)
    if st == U
        # @debug " Evaluating OR gate id=$(node.id)"
        child_states = [getstate(c, fs) for c in node.children]
        # @debug " Child states: $child_states"
        any(==(T), child_states) && return T
        all(==(F), child_states) && return F
        return U
    else
        return st
    end
end

function evaluate(node::FTKofNGate, fs::FrontierState)::FSTATE
    st = getstate(node, fs)
    if st == U
        # @debug " Evaluating KofN gate id=$(node.id)"
        child_states = [getstate(c, fs) for c in node.children]
        t = count(==(T), child_states)
        f = count(==(F), child_states)
        u = length(child_states) - t - f
        if t >= node.k
            return T
        elseif t + u < node.k
            return F
        else
            return U
        end
    else
        return st
    end
end

function create_initial_state(mgr::FTManager{NameT})::FrontierState where NameT
    gatestates = fill(U, length(mgr.gates))
    leafstates = fill(U, length(mgr.leaves))
    gatedontcare = [length(gate.parents)==0 ? 1 : length(gate.parents) for gate in mgr.gates]
    leafdontcare = [length(leaf.parents)==0 ? 1 : length(leaf.parents) for leaf in mgr.leaves]
    return FrontierState(gatestates, gatedontcare, leafstates, leafdontcare)
end

function next(fs::FrontierState, leaf::FTLeaf{NameT}, val::FSTATE)::FrontierState where NameT
    @assert val == T || val == F
    if getstate(leaf, fs) == DC
        return fs
    end
    new_fs = fscopy(fs)
    setstate!(leaf, new_fs, val)
    update!(leaf, new_fs)
    return new_fs
end
