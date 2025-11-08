using FaultTreeAnalysis:
    FTManager,
    FrontierState,
    getstate,
    create_initial_state,
    create_leaf,
    create_and_gate,
    create_or_gate,
    create_kofn_gate,
    next,
    fsstring,
    evaluate,
    F,
    T,
    U
using Printf

@testset "Test 1" begin
    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_or_gate(mgr, [A, B])
    Top = create_and_gate(mgr, [G1, C])

    fs = create_initial_state(mgr)
    @printf("Initial fs: %s\n", fsstring(fs, mgr))
    @printf("Initial state: Top = %d\n", evaluate(Top, fs))

    fs1 = next(fs, A, T)
    @printf("After setting A=T: %s\n", fsstring(fs1, mgr))
    @printf("State: Top = %d\n", evaluate(Top, fs1))

    fs2 = next(fs1, B, F)
    @printf("After setting B=F: %s\n", fsstring(fs2, mgr))
    @printf("State: Top = %d\n", evaluate(Top, fs2))

    fs3 = next(fs2, C, T)
    println(fs3)
    @printf("After setting C=T: %s\n", fsstring(fs3, mgr))
    @printf("State: Top = %d\n", evaluate(Top, fs3))
end

@testset "Test 2" begin
    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_and_gate(mgr, [A, B])
    Top = create_or_gate(mgr, [G1, C])

    fs = create_initial_state(mgr)
    dict = Dict{FrontierState, String}()
    dict[fs] = "Initial State"

    fs1 = next(fs, A, T)
    println(fsstring(fs1, mgr))
    dict[fs1] = "A is True"

    fs2 = next(fs1, B, T)
    println(fsstring(fs2, mgr))
    dict[fs2] = "A and B are True"

    fs3 = next(fs2, C, F)
    println(fsstring(fs3, mgr))
    dict[fs3] = "C is False"

    for (state, description) in dict
        @printf("State: %s => Description: %s\n", fsstring(state, mgr), description)
    end
end
