# FaultTreeAnalysis.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://HiroyukiOkamura.github.io/FaultTreeAnalysis.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://HiroyukiOkamura.github.io/FaultTreeAnalysis.jl/dev/)
[![Build Status](https://github.com/HiroyukiOkamura/FaultTreeAnalysis.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/HiroyukiOkamura/FaultTreeAnalysis.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/HiroyukiOkamura/FaultTreeAnalysis.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/HiroyukiOkamura/FaultTreeAnalysis.jl)

A Julia package for fault tree analysis using Binary Decision Diagrams (BDD) and Zero-suppressed Binary Decision Diagrams (ZDD).

## Features

- **Fault Tree Construction**: Build fault trees with AND, OR, and K-of-N gates using intuitive operators (`&`, `|`, `ftkofn`)
- **BDD Generation**: Convert fault trees to Binary Decision Diagrams using frontier-based algorithm
- **ZDD Generation**: Convert fault trees to Zero-suppressed Binary Decision Diagrams
- **Minimal Cut Set Analysis**: Compute minimal cut sets using ZDD-based algorithms
- **Path Enumeration**: Efficiently iterate over all paths in a ZDD representing cut sets
- **Visualization**: Export fault trees, BDDs, and ZDDs to DOT format for Graphviz visualization

## Installation

```julia
using Pkg
Pkg.add("FaultTreeAnalysis")
```

## Quick Start

```julia
using FaultTreeAnalysis

# Create a fault tree manager
mgr = FTManager()

# Define basic events (leaves)
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)

# Build a fault tree: Top = (A AND B) OR C
top = (a & b) | c

# Specify variable ordering
order = [:A, :B, :C]

# Build ZDD for minimal cut sets
zdd, root, memo = build_zdd_mcs(top; order=order)

# Count minimal cut sets
count = count_zdd(root)
println("Number of minimal cut sets: ", count)

# Enumerate all minimal cut sets
println("\nMinimal cut sets:")
for path in zdd_paths(zdd, root, order)
    println("  {", join(path, ", "), "}")
end

# Visualize the fault tree
dot_str = ft_to_dot(top.node)
println(dot_str)
# Save to file: write("faulttree.dot", dot_str)
# Convert to image: run(`dot -Tpng faulttree.dot -o faulttree.png`)
```

Output:
```
Number of minimal cut sets: 2

Minimal cut sets:
  {C}
  {A, B}
```

## API Reference

### Core Functions

- `FTManager()` - Create a new fault tree manager
- `ftvar(mgr, name)` - Create a basic event (leaf node)
- `ftkofn(k, children...)` - Create a K-of-N gate
- `build_bdd(top; order)` - Build a BDD from a fault tree
- `build_zdd(top; order)` - Build a ZDD from a fault tree
- `build_zdd_mcs(top; order)` - Build a ZDD representing minimal cut sets
- `zdd_paths(zdd, root, varlabels)` - Iterate over all paths in a ZDD
- `count_zdd(root)` - Count the number of paths in a ZDD
- `ft_to_dot(node)` - Export fault tree to DOT format
- `refine(top)` - Remove unused nodes and optimize fault tree structure

### Operators

- `a & b` - AND gate (system fails when both `a` and `b` fail)
- `a | b` - OR gate (system fails when either `a` or `b` fails)

## Documentation

For detailed documentation, examples, and API reference, please visit the [documentation site](https://HiroyukiOkamura.github.io/FaultTreeAnalysis.jl/dev/).

## Example: K-of-N System

```julia
using FaultTreeAnalysis

mgr = FTManager()

# Three redundant components
comp1 = ftvar(mgr, :Comp1)
comp2 = ftvar(mgr, :Comp2)
comp3 = ftvar(mgr, :Comp3)

# System fails if at least 2 out of 3 components fail
system_fail = ftkofn(2, comp1, comp2, comp3)

# Variable ordering
order = [:Comp1, :Comp2, :Comp3]

# Build and analyze
zdd, root, memo = build_zdd_mcs(system_fail; order=order)

println("Minimal cut sets:")
for mcs in zdd_paths(zdd, root, order)
    println("  {", join(mcs, ", "), "}")
end
```

Output:
```
Minimal cut sets:
  {Comp1, Comp2}
  {Comp1, Comp3}
  {Comp2, Comp3}
```

## More Examples

### Building BDDs

```julia
using FaultTreeAnalysis

mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)

# Complex expression: (A OR B) AND C
top = (a | b) & c

# Build BDD
bdd, root, memo = build_bdd(top; order=[:A, :B, :C])

# Visualize BDD (using MiniCUDD's to_dot for BDD nodes)
using MiniCUDD
println(to_dot(root))
```

### Visualizing Fault Trees

```julia
using FaultTreeAnalysis

mgr = FTManager()
a = ftvar(mgr, :PumpA)
b = ftvar(mgr, :PumpB)
c = ftvar(mgr, :Valve)

# Build fault tree
pumps = a | b  # Either pump fails
top = pumps & c  # Both pumps subsystem and valve fail

# Export to DOT format
dot_str = ft_to_dot(top.node)

# Save and visualize
write("system.dot", dot_str)
# Then use Graphviz: dot -Tpng system.dot -o system.png
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
