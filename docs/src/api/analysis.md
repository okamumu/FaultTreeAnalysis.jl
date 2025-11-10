# Analysis Functions

```@meta
CurrentModule = FaultTreeAnalysis
```

## BDD Construction

### build_bdd

```@docs
build_bdd
```

```julia
build_bdd(top::FT2Node; order::Vector{Symbol}) -> (BDD, Int, Dict)
build_bdd(mgr::FTManager, top::FTNode; order::Vector{Symbol}) -> (BDD, Int, Dict)
```

Build a Binary Decision Diagram from a fault tree.

**Arguments:**
- `top`: The top event of the fault tree
- `order`: Variable ordering (vector of symbols)

**Returns:**
- `bdd`: The constructed BDD
- `root_id`: ID of the root node in the BDD
- `memo`: Memoization cache (for analysis/debugging)

**Example:**
```julia
mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
top = a & b

bdd, root_id, memo = build_bdd(top, order=[:A, :B])
```

## ZDD Construction

### build_zdd

```@docs
build_zdd
```

```julia
build_zdd(top::FT2Node; order::Vector{Symbol}) -> (BDD, Int, Dict)
build_zdd(mgr::FTManager, top::FTNode; order::Vector{Symbol}) -> (BDD, Int, Dict)
```

Build a Zero-suppressed Binary Decision Diagram from a fault tree.

**Arguments:**
- `top`: The top event of the fault tree
- `order`: Variable ordering (vector of symbols)

**Returns:**
- `zdd`: The constructed ZDD (stored as a `BDD` structure)
- `root_id`: ID of the root node in the ZDD
- `memo`: Memoization cache

**Example:**
```julia
zdd, root_id, memo = build_zdd(top, order=[:A, :B, :C])
```

### build_zdd_mcs

```@docs
build_zdd_mcs
```

```julia
build_zdd_mcs(top::FT2Node; order::Vector{Symbol}) -> (BDD, Int, Dict)
build_zdd_mcs(mgr::FTManager, top::FTNode; order::Vector{Symbol}) -> (BDD, Int, Dict)
```

Build a ZDD representing only the minimal cut sets (MCS) of the fault tree.

This function is more efficient than `build_zdd` followed by filtering, as it removes non-minimal cut sets during construction.

**Arguments:**
- `top`: The top event of the fault tree
- `order`: Variable ordering (vector of symbols)

**Returns:**
- `zdd`: The constructed ZDD containing only minimal cut sets
- `root_id`: ID of the root node
- `memo`: Memoization cache

**Example:**
```julia
mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)

# (A AND B) OR C
# Minimal cut sets: {A, B}, {C}
top = (a & b) | c

zdd, root_id, memo = build_zdd_mcs(top, order=[:A, :B, :C])

# Count minimal cut sets
println(count_zdd(zdd, root_id))  # Output: 2
```

## Path Enumeration

### zdd_paths

```@docs
zdd_paths
```

```julia
zdd_paths(zdd::BDD, mgr::FTManager, root_id::Int) -> ZddPathIterator
```

Create an iterator for enumerating all paths in a ZDD.

**Arguments:**
- `zdd`: The ZDD structure
- `mgr`: The fault tree manager
- `root_id`: ID of the root node

**Returns:**
- An iterator that yields each path as a `Vector{String}`

**Example:**
```julia
zdd, root_id, memo = build_zdd_mcs(top, order=[:A, :B, :C])

println("Minimal cut sets:")
for (i, path) in enumerate(zdd_paths(zdd, mgr, root_id))
    println("  MCS $i: {", join(path, ", "), "}")
end
```

### count_zdd

```@docs
count_zdd
```

```julia
count_zdd(zdd::BDD, root_id::Int) -> Int
```

Count the number of paths in a ZDD.

**Arguments:**
- `zdd`: The ZDD structure
- `root_id`: ID of the root node

**Returns:**
- The number of distinct paths from root to the true terminal

**Example:**
```julia
num_mcs = count_zdd(zdd, root_id)
println("Number of minimal cut sets: $num_mcs")
```

## Utility Functions

### refine

```@docs
refine
```

```julia
refine(top::FT2Node) -> FT2Node
refine(top::FTNode) -> (FTManager, FTNode)
```

Refine a fault tree by removing unused nodes and renumbering IDs.

**Arguments:**
- `top`: The top event of the fault tree

**Returns:**
- For `FT2Node`: A new refined `FT2Node`
- For `FTNode`: A tuple of (new manager, new top node)

**Example:**
```julia
# Build a complex fault tree
top = (a & b) | c

# Refine it
refined_top = refine(top)

# Now build BDD with the refined tree
bdd, root_id, memo = build_bdd(refined_top, order=[:A, :B, :C])
```

### todot

```@docs
todot
```

```julia
todot(bdd::BDD, mgr::FTManager, root_id::Int) -> String
```

Convert a BDD or ZDD to DOT format for visualization.

**Arguments:**
- `bdd`: The BDD/ZDD structure
- `mgr`: The fault tree manager
- `root_id`: ID of the root node

**Returns:**
- A string containing the DOT representation

**Example:**
```julia
bdd, root_id, memo = build_bdd(top, order=[:A, :B])
dot_string = todot(bdd, mgr, root_id)

# Save to file
open("diagram.dot", "w") do f
    write(f, dot_string)
end

# Then visualize using Graphviz:
# dot -Tpng diagram.dot -o diagram.png
```
