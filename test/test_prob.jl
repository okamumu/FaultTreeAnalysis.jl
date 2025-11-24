
@testset "Probability Test 1 - Simple AND Gate" begin
    using FaultTreeAnalysis: ftvar, build_bdd, ftprob
    
    # Create a simple AND gate: A AND B
    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    top = a & b
    
    bdd, root, memo = build_bdd(top; order=[:A, :B])
    
    # P(A AND B) = P(A) * P(B) for independent events
    ps = [0.1, 0.2]  # P(A) = 0.1, P(B) = 0.2
    prob = ftprob(root, ps)
    
    expected = 0.1 * 0.2
    @test isapprox(prob, expected, atol=1e-10)
    println("AND gate probability: ", prob, " (expected: ", expected, ")")
end

@testset "Probability Test 2 - Simple OR Gate" begin
    using FaultTreeAnalysis: ftvar, build_bdd, ftprob
    
    # Create a simple OR gate: A OR B
    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    top = a | b
    
    bdd, root, memo = build_bdd(top; order=[:A, :B])
    
    # P(A OR B) = P(A) + P(B) - P(A) * P(B) for independent events
    pa = 0.1
    pb = 0.2
    ps = [pa, pb]
    prob = ftprob(root, ps)
    
    expected = pa + pb - pa * pb
    @test isapprox(prob, expected, atol=1e-10)
    println("OR gate probability: ", prob, " (expected: ", expected, ")")
end

@testset "Probability Test 3 - Complex Expression" begin
    using FaultTreeAnalysis: ftvar, build_bdd, ftprob
    
    # Create a complex expression: (A AND B) OR C
    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    top = (a & b) | c
    
    bdd, root, memo = build_bdd(top; order=[:A, :B, :C])
    
    # P((A AND B) OR C) = P(A AND B) + P(C) - P(A AND B AND C)
    pa = 0.1
    pb = 0.2
    pc = 0.3
    ps = [pa, pb, pc]
    prob = ftprob(root, ps)
    
    # Expected: P(A AND B OR C) = P(A)*P(B) + P(C) - P(A)*P(B)*P(C)
    expected = pa * pb + pc - pa * pb * pc
    @test isapprox(prob, expected, atol=1e-10)
    println("Complex expression probability: ", prob, " (expected: ", expected, ")")
end

@testset "Probability Test 4 - K-of-N Gate" begin
    using FaultTreeAnalysis: ftvar, ftkofn, build_bdd, ftprob
    
    # Create a 2-of-3 gate
    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    top = ftkofn(2, a, b, c)
    
    bdd, root, memo = build_bdd(top; order=[:A, :B, :C])
    
    # P(2-of-3) = P(A AND B AND ~C) + P(A AND ~B AND C) + P(~A AND B AND C) + P(A AND B AND C)
    pa = 0.1
    pb = 0.2
    pc = 0.3
    ps = [pa, pb, pc]
    prob = ftprob(root, ps)
    
    # Expected: At least 2 out of 3 succeed
    # = P(A)*P(B)*(1-P(C)) + P(A)*(1-P(B))*P(C) + (1-P(A))*P(B)*P(C) + P(A)*P(B)*P(C)
    # = P(A)*P(B) + P(A)*P(C) + P(B)*P(C) - 2*P(A)*P(B)*P(C)
    expected = pa * pb + pa * pc + pb * pc - 2 * pa * pb * pc
    @test isapprox(prob, expected, atol=1e-10)
    println("2-of-3 gate probability: ", prob, " (expected: ", expected, ")")
end

@testset "Probability Test 5 - Edge Cases" begin
    using FaultTreeAnalysis: ftvar, build_bdd, ftprob
    
    # Test with probability 0 and 1
    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    top = a & b
    
    bdd, root, memo = build_bdd(top; order=[:A, :B])
    
    # Test with zero probabilities
    ps = [0.0, 0.5]
    prob = ftprob(root, ps)
    @test isapprox(prob, 0.0, atol=1e-10)
    println("Zero probability test: ", prob)
    
    # Test with unit probabilities
    ps = [1.0, 1.0]
    prob = ftprob(root, ps)
    @test isapprox(prob, 1.0, atol=1e-10)
    println("Unit probability test: ", prob)
    
    # Test OR gate with unit probability
    top_or = a | b
    bdd_or, root_or, memo_or = build_bdd(top_or; order=[:A, :B])
    ps = [1.0, 0.5]
    prob = ftprob(root_or, ps)
    @test isapprox(prob, 1.0, atol=1e-10)
    println("OR gate with unit probability: ", prob)
end

@testset "Probability Test 6 - Large System" begin
    using FaultTreeAnalysis: ftvar, build_bdd, ftprob
    
    # Create a larger system: (A AND B) OR (C AND D)
    mgr = FTManager()
    a = ftvar(mgr, :A)
    b = ftvar(mgr, :B)
    c = ftvar(mgr, :C)
    d = ftvar(mgr, :D)
    top = (a & b) | (c & d)
    
    bdd, root, memo = build_bdd(top; order=[:A, :B, :C, :D])
    
    pa = 0.1
    pb = 0.2
    pc = 0.3
    pd = 0.4
    ps = [pa, pb, pc, pd]
    prob = ftprob(root, ps)
    
    # Expected: P((A AND B) OR (C AND D)) = P(A AND B) + P(C AND D) - P(A AND B AND C AND D)
    expected = pa * pb + pc * pd - pa * pb * pc * pd
    @test isapprox(prob, expected, atol=1e-10)
    println("Large system probability: ", prob, " (expected: ", expected, ")")
end
