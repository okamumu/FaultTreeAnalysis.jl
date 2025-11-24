
@testset "DOT Format Test 1 - Simple AND Gate" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, ft_to_dot

    mgr = FTManager()
    a = create_leaf(mgr, :A)
    b = create_leaf(mgr, :B)
    top = create_and_gate(mgr, [a, b])

    dot_str = ft_to_dot(top)
    println("DOT representation for simple AND gate:")
    println(dot_str)
    
    @test occursin("digraph FaultTree", dot_str)
    @test occursin("AND", dot_str)
    @test occursin("A", dot_str)
    @test occursin("B", dot_str)
    @test occursin("->", dot_str)
end

@testset "DOT Format Test 2 - OR Gate" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_or_gate, ft_to_dot

    mgr = FTManager()
    a = create_leaf(mgr, :Pump1)
    b = create_leaf(mgr, :Pump2)
    top = create_or_gate(mgr, [a, b])

    dot_str = ft_to_dot(top)
    println("DOT representation for simple OR gate:")
    println(dot_str)
    
    @test occursin("digraph FaultTree", dot_str)
    @test occursin("OR", dot_str)
    @test occursin("Pump1", dot_str)
    @test occursin("Pump2", dot_str)
end

@testset "DOT Format Test 3 - K-of-N Gate" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_kofn_gate, ft_to_dot

    mgr = FTManager()
    a = create_leaf(mgr, :A)
    b = create_leaf(mgr, :B)
    c = create_leaf(mgr, :C)
    top = create_kofn_gate(mgr, 2, [a, b, c])

    dot_str = ft_to_dot(top)
    println("DOT representation for 2-of-3 gate:")
    println(dot_str)
    
    @test occursin("digraph FaultTree", dot_str)
    @test occursin("2/3", dot_str)
    @test occursin("A", dot_str)
    @test occursin("B", dot_str)
    @test occursin("C", dot_str)
end

@testset "DOT Format Test 4 - Complex Tree" begin
    using FaultTreeAnalysis: FTManager, create_leaf, create_and_gate, create_or_gate, create_kofn_gate, ft_to_dot

    mgr = FTManager()
    a = create_leaf(mgr, :A)
    b = create_leaf(mgr, :B)
    c = create_leaf(mgr, :C)
    d = create_leaf(mgr, :D)
    
    g1 = create_or_gate(mgr, [a, b])
    g2 = create_kofn_gate(mgr, 1, [c, d])
    top = create_and_gate(mgr, [g1, g2])

    dot_str = ft_to_dot(top)
    println("DOT representation for complex tree:")
    println(dot_str)
    
    @test occursin("digraph FaultTree", dot_str)
    @test occursin("AND", dot_str)
    @test occursin("OR", dot_str)
    @test occursin("1/2", dot_str)
    @test occursin("A", dot_str)
    @test occursin("B", dot_str)
    @test occursin("C", dot_str)
    @test occursin("D", dot_str)
end

@testset "DOT Format Test 5 - Using ftvar" begin
    using FaultTreeAnalysis: ftvar, ft_to_dot

    mgr = FTManager()
    a = ftvar(mgr, :SensorA)
    b = ftvar(mgr, :SensorB)
    c = ftvar(mgr, :Controller)
    
    # (SensorA OR SensorB) AND Controller
    top = (a | b) & c

    dot_str = ft_to_dot(top.node)
    println("DOT representation using ftvar:")
    println(dot_str)
    
    @test occursin("digraph FaultTree", dot_str)
    @test occursin("SensorA", dot_str)
    @test occursin("SensorB", dot_str)
    @test occursin("Controller", dot_str)
end
