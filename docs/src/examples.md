# Examples

```@meta
CurrentModule = FaultTreeAnalysis
```

## Example 1: Simple AND/OR System

A basic system with two pumps in parallel (OR) and a controller (AND).

```julia
using FaultTreeAnalysis

# Create manager
mgr = FTManager()

# Define basic events
pump1 = ftvar(mgr, :Pump1)
pump2 = ftvar(mgr, :Pump2)
controller = ftvar(mgr, :Controller)

# System fails if both pumps fail OR controller fails
pumps_fail = pump1 & pump2
system_fail = pumps_fail | controller

# Build ZDD for minimal cut sets
order = [:Pump1, :Pump2, :Controller]
zdd, root_id, memo = build_zdd_mcs(system_fail, order=order)

# Analyze results
println("Number of minimal cut sets: ", count_zdd(zdd, root_id))
println("\nMinimal cut sets:")
for (i, mcs) in enumerate(zdd_paths(zdd, mgr, root_id))
    println("  MCS $i: {", join(mcs, ", "), "}")
end
```

**Output:**
```
Number of minimal cut sets: 2

Minimal cut sets:
  MCS 1: {Controller}
  MCS 2: {Pump1, Pump2}
```

## Example 2: K-of-N Voting System

A triple modular redundancy (TMR) system where at least 2 out of 3 modules must work.

```julia
using FaultTreeAnalysis

mgr = FTManager()

# Three redundant modules
module1 = ftvar(mgr, :Module1)
module2 = ftvar(mgr, :Module2)
module3 = ftvar(mgr, :Module3)

# System fails if at least 2 modules fail (2-of-3)
system_fail = ftkofn(2, module1, module2, module3)

# Build and analyze
order = [:Module1, :Module2, :Module3]
zdd, root_id, memo = build_zdd_mcs(system_fail, order=order)

println("TMR System Analysis")
println("=" ^ 40)
println("Minimal cut sets: ", count_zdd(zdd, root_id))
println()

for (i, mcs) in enumerate(zdd_paths(zdd, mgr, root_id))
    println("MCS $i: {", join(mcs, ", "), "}")
end
```

**Output:**
```
TMR System Analysis
========================================
Minimal cut sets: 3

MCS 1: {Module1, Module2}
MCS 2: {Module1, Module3}
MCS 3: {Module2, Module3}
```

## Example 3: Bridge Network

A classic reliability example with a bridge configuration.

```julia
using FaultTreeAnalysis

mgr = FTManager()

# Five components in a bridge network
#     2
#   /   \
# 1   5   4
#   \   /
#     3

c1 = ftvar(mgr, :C1)
c2 = ftvar(mgr, :C2)
c3 = ftvar(mgr, :C3)
c4 = ftvar(mgr, :C4)
c5 = ftvar(mgr, :C5)

# Paths from input to output
path1 = c1 & c2 & c4  # Path: 1-2-4
path2 = c1 & c5 & c4  # Path: 1-5-4
path3 = c1 & c3 & c4  # Path: 1-3-4
path4 = c1 & c2 & c5 & c3 & c4  # Path: 1-2-5-3-4

# System fails when all paths fail
# System works when at least one path works
# We need to negate this for failure logic
# Simplified: common components
top_path = path1 | path2 | path3

# Build BDD
order = [:C1, :C2, :C3, :C4, :C5]
bdd, root_id, memo = build_bdd(top_path, order=order)

# Export to DOT for visualization
dot_string = todot(bdd, mgr, root_id)
println(dot_string)

# Save to file (optional)
# open("bridge.dot", "w") do f
#     write(f, dot_string)
# end
```

## Example 4: Hierarchical System

A more complex system with multiple levels of hierarchy.

```julia
using FaultTreeAnalysis

mgr = FTManager()

# Subsystem A: Redundant power supplies
ps1 = ftvar(mgr, :PowerSupply1)
ps2 = ftvar(mgr, :PowerSupply2)
power_fail = ps1 & ps2  # Both must fail

# Subsystem B: Dual processors
cpu1 = ftvar(mgr, :CPU1)
cpu2 = ftvar(mgr, :CPU2)
cpu_fail = cpu1 & cpu2  # Both must fail

# Subsystem C: Triple memory modules (2-of-3 voting)
mem1 = ftvar(mgr, :Memory1)
mem2 = ftvar(mgr, :Memory2)
mem3 = ftvar(mgr, :Memory3)
memory_fail = ftkofn(2, mem1, mem2, mem3)  # At least 2 must fail

# System fails if any subsystem fails
system_fail = power_fail | cpu_fail | memory_fail

# Analyze
order = [:PowerSupply1, :PowerSupply2, :CPU1, :CPU2, 
         :Memory1, :Memory2, :Memory3]
zdd, root_id, memo = build_zdd_mcs(system_fail, order=order)

println("Hierarchical System Analysis")
println("=" ^ 50)
println("Total minimal cut sets: ", count_zdd(zdd, root_id))
println()

# Organize by subsystem
println("Minimal Cut Sets:")
for (i, mcs) in enumerate(zdd_paths(zdd, mgr, root_id))
    subsystem = if all(c -> startswith(c, "Power"), mcs)
        "Power"
    elseif all(c -> startswith(c, "CPU"), mcs)
        "CPU"
    elseif all(c -> startswith(c, "Memory"), mcs)
        "Memory"
    else
        "Mixed"
    end
    println("  MCS $i ($subsystem): {", join(mcs, ", "), "}")
end
```

## Example 5: Using Low-Level API

For advanced users who need more control.

```julia
using FaultTreeAnalysis
using FaultTreeAnalysis: create_leaf, create_and_gate, create_or_gate, 
                         create_kofn_gate

mgr = FTManager()

# Create leaves directly
a = create_leaf(mgr, :A)
b = create_leaf(mgr, :B)
c = create_leaf(mgr, :C)
d = create_leaf(mgr, :D)

# Create gates directly
g1 = create_and_gate(mgr, [a, b])
g2 = create_or_gate(mgr, [c, d])
top = create_or_gate(mgr, [g1, g2])

# Build BDD using low-level API
order = [:A, :B, :C, :D]
bdd, root_id, memo = build_bdd(mgr, top, order=order)

println("Built BDD with $(length(bdd.nodes)) nodes")
println("Root ID: $root_id")

# Refine the fault tree
newmgr, newtop = refine(top)
println("\nAfter refinement:")
println("  Gates: $(length(newmgr.gates))")
println("  Leaves: $(length(newmgr.leaves))")
```

## Example 6: Visualization Workflow

Complete workflow from fault tree to visual diagram.

```julia
using FaultTreeAnalysis

# Create a fault tree
mgr = FTManager()
a = ftvar(mgr, :SensorA)
b = ftvar(mgr, :SensorB)
c = ftvar(mgr, :Processor)

# Sensor failure: both sensors fail
sensor_fail = a & b

# System failure: sensors fail OR processor fails
system_fail = sensor_fail | c

# Build ZDD
order = [:SensorA, :SensorB, :Processor]
zdd, root_id, memo = build_zdd_mcs(system_fail, order=order)

# Generate DOT representation
dot_string = todot(zdd, mgr, root_id)

# Save to file
open("sensor_system.dot", "w") do f
    write(f, dot_string)
end

println("DOT file saved to sensor_system.dot")
println("To visualize, run:")
println("  dot -Tpng sensor_system.dot -o sensor_system.png")
println("  open sensor_system.png  # macOS")
println()
println("Minimal cut sets:")
for mcs in zdd_paths(zdd, mgr, root_id)
    println("  {", join(mcs, ", "), "}")
end
```

## Example 7: Performance Comparison

Comparing different variable orderings.

```julia
using FaultTreeAnalysis

function analyze_with_order(top, mgr, order_name, order)
    println("\n$order_name: $order")
    bdd, root_id, memo = build_bdd(top, order=order)
    println("  BDD nodes: $(length(bdd.nodes))")
    println("  Memo size: $(length(memo))")
    return length(bdd.nodes)
end

# Create a larger system
mgr = FTManager()
vars = [ftvar(mgr, Symbol("X$i")) for i in 1:6]

# Create a complex fault tree
g1 = vars[1] & vars[2]
g2 = vars[3] & vars[4]
g3 = vars[5] & vars[6]
top = g1 | g2 | g3

# Try different orderings
order1 = [:X1, :X2, :X3, :X4, :X5, :X6]
order2 = [:X1, :X3, :X5, :X2, :X4, :X6]
order3 = [:X6, :X5, :X4, :X3, :X2, :X1]

println("Performance Comparison")
println("=" ^ 50)
n1 = analyze_with_order(top, mgr, "Sequential", order1)
n2 = analyze_with_order(top, mgr, "Interleaved", order2)
n3 = analyze_with_order(top, mgr, "Reversed", order3)

println("\nBest ordering: ", 
    n1 <= n2 && n1 <= n3 ? "Sequential" :
    n2 <= n3 ? "Interleaved" : "Reversed")
```

## Tips for Real Applications

1. **Variable Ordering**: Experiment with different orderings. Group related variables together.

2. **Incremental Analysis**: For large systems, build and analyze subsystems separately.

3. **Memory Management**: For very large fault trees, monitor memory usage and consider:
   - Using ZDD instead of BDD for sparse structures
   - Processing subsystems independently
   - Using `build_zdd_mcs` instead of `build_zdd` when only MCS are needed

4. **Validation**: Always validate your fault tree structure before building BDDs:
   ```julia
   # Check the number of components
   println("Leaves: $(length(mgr.leaves))")
   println("Gates: $(length(mgr.gates))")
   ```

5. **Documentation**: Use meaningful names for basic events to make analysis results interpretable.
