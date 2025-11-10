# BDD and ZDD Analysis

## Building BDDs

Binary Decision Diagrams (BDDs) provide a canonical representation of Boolean functions. To build a BDD from a fault tree:

```julia
bdd, root_id, memo = build_bdd(top, order=order)
```

**Parameters:**
- `top`: The top event of the fault tree (an `FT2Node` or `FTNode`)
- `order`: A vector of symbols specifying the variable ordering

**Returns:**
- `bdd`: The BDD structure
- `root_id`: The ID of the root node in the BDD
- `memo`: A memoization cache (for debugging/analysis)

## Building ZDDs

Zero-suppressed Binary Decision Diagrams (ZDDs) are particularly efficient for representing sparse sets:

```julia
zdd, root_id, memo = build_zdd(top, order=order)
```

## Building ZDDs for Minimal Cut Sets

To compute minimal cut sets (MCS) - the minimal combinations of basic events that cause the top event:

```julia
zdd, root_id, memo = build_zdd_mcs(top, order=order)
```

This variant of ZDD construction automatically removes non-minimal cut sets during construction.

## Counting Solutions

Count the number of paths (solutions) in a ZDD:

```julia
num_paths = count_zdd(zdd, root_id)
println("Number of minimal cut sets: $num_paths")
```

## Enumerating Paths

Efficiently enumerate all paths in a ZDD:

```julia
for path in zdd_paths(zdd, mgr, root_id)
    println("Cut set: ", join(path, ", "))
end
```

The iterator returns each path as a vector of basic event names.

## Example: Complete Analysis

```julia
using FaultTreeAnalysis

# Create fault tree
mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)

# Top = (A AND B) OR C
top = (a & b) | c

# Define ordering
order = [:A, :B, :C]

# Build ZDD for minimal cut sets
zdd, root_id, memo = build_zdd_mcs(top, order=order)

# Count minimal cut sets
num_mcs = count_zdd(zdd, root_id)
println("Total minimal cut sets: $num_mcs")

# Enumerate all minimal cut sets
println("\nMinimal cut sets:")
for (i, path) in enumerate(zdd_paths(zdd, mgr, root_id))
    println("  MCS $i: {", join(path, ", "), "}")
end
```

Output:
```
Total minimal cut sets: 2

Minimal cut sets:
  MCS 1: {C}
  MCS 2: {A, B}
```

## Visualization

Export BDDs/ZDDs to DOT format for visualization with Graphviz:

```julia
dot_string = todot(bdd, mgr, root_id)

# Save to file
open("fault_tree.dot", "w") do f
    write(f, dot_string)
end

# Convert to image using Graphviz (external command)
# dot -Tpng fault_tree.dot -o fault_tree.png
```

## Performance Considerations

### Variable Ordering

The size of BDDs and ZDDs is highly sensitive to variable ordering. Good heuristics include:

1. **Top-down ordering**: Order variables by their level in the fault tree
2. **Group related variables**: Keep variables that interact frequently close together
3. **Experiment**: Try different orderings and measure BDD size

### Memory Usage

For large fault trees:
- Monitor the size of the BDD/ZDD using `length(bdd.nodes)`
- Consider using ZDD instead of BDD for sparse structures
- Use `build_zdd_mcs` instead of `build_zdd` when only minimal cut sets are needed

### Debugging

Enable debug output to trace the construction process:

```julia
using Logging

# Set logging level to Debug
global_logger(ConsoleLogger(stderr, Logging.Debug))

# Now build BDD/ZDD
bdd, root_id, memo = build_bdd(top, order=order)
```
