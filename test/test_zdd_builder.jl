
@testset "ZDD Builder Test 1" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_zdd
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_or_gate(mgr, [A, B])
    Top = create_and_gate(mgr, [G1, C])

    bdd, root, memo = build_zdd(mgr, Top; order=[:A, :B, :C])
    println("DOT representation:")
    println(to_dot(root))
end

@testset "ZDD Builder Test MCS" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_zdd_mcs
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_or_gate(mgr, [A, B])
    Top = create_and_gate(mgr, [G1, C])

    bdd, root, memo = build_zdd_mcs(mgr, Top; order=[:A, :B, :C])
    println("DOT representation:")
    println(to_dot(root))
end
