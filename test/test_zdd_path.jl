
@testset "ZDD Path Test 1" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_zdd, todot
    using FaultTreeAnalysis: zdd_paths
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

    println("ZDD Paths:")
    for path in zdd_paths(bdd, mgr, root)
        println(" Path: ", join(path, ", "))
    end
end

@testset "ZDD Path Test 2" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_zdd
    using FaultTreeAnalysis: zdd_paths
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    D = create_leaf(mgr, :D)
    G1 = create_kofn_gate(mgr, 2, [A, B, C])  # 2-out-of-3 gate
    Top = create_and_gate(mgr, [G1, D])

    bdd, root, memo = build_zdd(mgr, Top; order=[:A, :B, :C, :D])
    println("DOT representation:")
    println(todot(bdd, mgr, root))

    println("ZDD Paths:")
    for path in zdd_paths(bdd, mgr, root)
        println(" Path: ", join(path, ", "))
    end
end