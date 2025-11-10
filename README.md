# FaultTreeAnalysis.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://HiroyukiOkamura.github.io/FaultTreeAnalysis.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://HiroyukiOkamura.github.io/FaultTreeAnalysis.jl/dev/)
[![Build Status](https://github.com/HiroyukiOkamura/FaultTreeAnalysis.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/HiroyukiOkamura/FaultTreeAnalysis.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/HiroyukiOkamura/FaultTreeAnalysis.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/HiroyukiOkamura/FaultTreeAnalysis.jl)

A Julia package for fault tree analysis using Binary Decision Diagrams (BDD) and Zero-suppressed Binary Decision Diagrams (ZDD).

## Features

- **Fault Tree Construction**: Build fault trees with AND, OR, and K-of-N gates
- **BDD Generation**: Convert fault trees to Binary Decision Diagrams
- **ZDD Generation**: Convert fault trees to Zero-suppressed Binary Decision Diagrams
- **Minimal Cut Set Analysis**: Compute minimal cut sets using ZDD
- **Path Enumeration**: Efficiently iterate over all paths in a ZDD
- **Visualization**: Export BDDs and ZDDs to DOT format for visualization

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
zdd, root_id, memo = build_zdd_mcs(top, order=order)

# Count minimal cut sets
num_mcs = count_zdd(zdd, root_id)
println("Number of minimal cut sets: $num_mcs")

# Enumerate all minimal cut sets
for path in zdd_paths(zdd, mgr, root_id)
    println("  {", join(path, ", "), "}")
end
```

Output:
```
Number of minimal cut sets: 2
  {C}
  {A, B}
```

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

# Build and analyze
zdd, root_id, memo = build_zdd_mcs(system_fail, order=[:Comp1, :Comp2, :Comp3])

println("Minimal cut sets:")
for mcs in zdd_paths(zdd, mgr, root_id)
    println("  {", join(mcs, ", "), "}")
end
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
