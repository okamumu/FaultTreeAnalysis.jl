
@testset "ZDD Builder Test 1" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_zdd, todot
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_or_gate(mgr, [A, B])
    Top = create_and_gate(mgr, [G1, C])

    bdd, root, memo = build_zdd(mgr, Top; order=[:A, :B, :C])
    println("ZDD root id = ", root)
    println("ZDD nodes:")
    for node in bdd.nodes
        println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    end
    println("DOT representation:")
    println(todot(bdd, mgr, root))
end

@testset "ZDD Builder Test MCS" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_zdd_mcs, todot
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_or_gate(mgr, [A, B])
    Top = create_and_gate(mgr, [G1, C])

    bdd, root, memo = build_zdd_mcs(mgr, Top; order=[:A, :B, :C])
    println("ZDD MCS root id = ", root)
    println("ZDD MCS nodes:")
    for node in bdd.nodes
        println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    end
    println("DOT representation:")
    println(todot(bdd, mgr, root))
end
