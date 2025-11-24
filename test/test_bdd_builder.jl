using MiniCUDD

@testset "Frontier BDD Tests" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_bdd
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    Top = create_and_gate(mgr, [A, B])

    bdd, root, memo = build_bdd(mgr, Top; order=[:B,:A])
    # println("BDD root id = ", root)
    # println("BDD nodes:")
    # for node in bdd.nodes
    #     println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    # end
    println("DOT representation:")
    println(to_dot(root))
end

@testset "Frontier BDD Tests KofN" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_bdd
    using Printf

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_kofn_gate(mgr, 2, [A, B, C])  # 2-of-3 gate

    order = [:C, :B, :A]
    bdd, root, memo = build_bdd(mgr, G1; order=order)
    println("DOT representation:")
    println(to_dot(root, varlabels=order))
end

@testset "Frontier BDD Tests Repeated Leaves" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, build_bdd

    mgr = FTManager()
    A = create_leaf(mgr, :A)
    B = create_leaf(mgr, :B)
    C = create_leaf(mgr, :C)
    G1 = create_and_gate(mgr, [A, B])
    G2 = create_or_gate(mgr, [G1, C])  # A is used twice
    order = [:A, :B, :C]
    bdd, root, memo = build_bdd(mgr, G2; order=order)
    # println("BDD root id = ", root)
    println("BDD nodes:", length(bdd))
    println("Number of BDD nodes: ", length(dag_size(root)))
    # for node in bdd.nodes
    #     println(" Node id=$(node.id), var=$(node.var), low=$(node.low), high=$(node.high)")
    # end
    println("DOT representation:")
    println(to_dot(root, varlabels=order))
end 
