
@testset "Frontier BDD Tests" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_bdd, todot
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    Top = create_and_gate(mgr, [A, B])

    bdd, root, memo = build_bdd(mgr, Top; order=[:B,:A])
    println("BDD root id = ", root)
    println("BDD nodes:")
    for node in bdd.nodes
        println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    end
    println("DOT representation:")
    println(todot(bdd, mgr, root))
end

@testset "Frontier BDD Tests KofN" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_bdd, todot
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_kofn_gate(mgr, 2, [A, B, C])  # 2-of-3 gate

    bdd, root, memo = build_bdd(mgr, G1; order=[:C,:B,:A])
    println("BDD root id = ", root)
    println("BDD nodes:")
    for node in bdd.nodes
        println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    end
    println("DOT representation:")
    println(todot(bdd, mgr, root))
end

@testset "Frontier BDD Tests Repeated Leaves" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_bdd, todot

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    G1 = create_and_gate(mgr, [A, B])
    G2 = create_or_gate(mgr, [A, G1])  # A is used twice

    bdd, root, memo = build_bdd(mgr, G2; order=[:B,:A])
    println("BDD root id = ", root)
    println("BDD nodes:")
    for node in bdd.nodes
        println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    end
    println("DOT representation:")
    println(todot(bdd, mgr, root))
end 
