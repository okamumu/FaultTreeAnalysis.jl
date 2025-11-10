```@meta
CurrentModule = FaultTreeAnalysis
```

# FaultTreeAnalysis.jl

FaultTreeAnalysis.jl is a Julia package for fault tree analysis using Binary Decision Diagrams (BDD) and Zero-suppressed Binary Decision Diagrams (ZDD).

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

# Build BDD
bdd, root_id, memo = build_bdd(top, order=order)

# Build ZDD for minimal cut sets
zdd, root_id, memo = build_zdd_mcs(top, order=order)

# Count minimal cut sets
num_mcs = count_zdd(zdd, root_id)

# Enumerate all minimal cut sets
for path in zdd_paths(zdd, mgr, root_id)
    println(path)
end
```

## Package Contents

```@contents
Pages = [
    "guide/getting_started.md",
    "guide/fault_trees.md",
    "guide/analysis.md",
    "api/fault_tree_types.md",
    "api/bdd_types.md",
    "api/construction.md",
    "api/analysis.md",
    "api/utilities.md",
    "examples.md",
]
Depth = 2
```

## Index

```@index
```
