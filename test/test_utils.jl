
@testset "Utils FT2Node Test 1 - Basic Operations" begin
    using FaultTreeAnalysis: ftvar, build_bdd
    using Printf

    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    
    # Test AND operation
    top = (a & b) | c
    
    bdd, root, memo = build_bdd(top; order=[:A, :B, :C])
    println("DOT representation for (A AND B) OR C:")
    println(to_dot(root))
    
    @test root !== nothing
end

@testset "Utils FT2Node Test 2 - K-of-N Gate" begin
    using FaultTreeAnalysis: ftvar, ftkofn, build_bdd
    using Printf

    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    d = ftvar(mgr, :D)
    
    # Test 2-of-3 gate
    kofn_gate = ftkofn(2, a, b, c)
    top = kofn_gate & d
    
    bdd, root, memo = build_bdd(top; order=[:A, :B, :C, :D])
    println("DOT representation for (2-of-3(A,B,C)) AND D:")
    println(to_dot(root))
    
    @test root !== nothing
end

@testset "Utils FT2Node Test 3 - Complex Expression" begin
    using FaultTreeAnalysis: ftvar, ftkofn, build_zdd
    using Printf

    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    d = ftvar(mgr, :D)
    
    # Test complex expression: (A | B) & (C | D)
    top = (a | b) & (c | d)
    
    zdd, root, memo = build_zdd(top; order=[:A, :B, :C, :D])
    println("DOT representation for (A OR B) AND (C OR D):")
    println(to_dot(root))
    
    @test root !== nothing
end

@testset "Utils FT2Node Test 4 - ZDD MCS" begin
    using FaultTreeAnalysis: ftvar, build_zdd_mcs, zdd_paths
    using Printf

    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    
    # Test MCS for (A OR B) AND C
    top = (a | b) & c
    
    zdd, root, memo = build_zdd_mcs(top; order=[:A, :B, :C])
    println("DOT representation for MCS of (A OR B) AND C:")
    println(to_dot(root))
    
    println("Minimal Cut Sets:")
    for path in zdd_paths(zdd, root, [:A, :B, :C])
        println(" MCS: ", join(path, ", "))
    end
    
    @test root !== nothing
end
