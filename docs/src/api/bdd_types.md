# BDD/ZDD Types

```@meta
CurrentModule = FaultTreeAnalysis
```

## BDD Structure

```@docs
BDD
```

```julia
mutable struct BDD
    nodes::Vector{BDDNode}
    uniq::Dict{NTuple{3,Int},Int}
end
```

Represents a Binary Decision Diagram or Zero-suppressed Binary Decision Diagram.

**Fields:**
- `nodes`: Vector of all nodes in the BDD/ZDD
- `uniq`: Hash table for node uniqueness (maps `(var, low, high)` tuples to node IDs)

### Constructor

```julia
BDD()
```

Creates a new BDD with two terminal nodes:
- Node 0: False terminal
- Node 1: True terminal

## BDD Node

```julia
mutable struct BDDNode
    id::Int
    var::Int
    level::Int
    low::Union{Int,Nothing}
    high::Union{Int,Nothing}
end
```

Represents a single node in a BDD or ZDD.

**Fields:**
- `id`: Unique identifier for this node
- `var`: Variable ID associated with this decision node
- `level`: Level in the decision diagram (0 for terminals)
- `low`: ID of the low (0-edge) child node
- `high`: ID of the high (1-edge) child node

## Constants

```julia
const BDDONE = 1
const BDDZERO = 0
```

Terminal node identifiers:
- `BDDONE`: ID of the true terminal (1)
- `BDDZERO`: ID of the false terminal (0)

## ZDD Path Iterator

```julia
mutable struct ZddPathIterator
    bdd::BDD
    mgr::FTManager
    root_id::Int
    next_stack::Vector{ZddStackValue}
    current_path::Vector{String}
end
```

Iterator for enumerating all paths in a ZDD.

**Fields:**
- `bdd`: The ZDD structure
- `mgr`: The fault tree manager
- `root_id`: ID of the root node
- `next_stack`: Internal stack for depth-first traversal
- `current_path`: Current path being constructed

### Usage

```julia
for path in zdd_paths(zdd, mgr, root_id)
    println(path)  # path is a Vector{String}
end
```

## Internal Stack Types

```julia
abstract type ZddStackValue end

struct StackNode <: ZddStackValue
    id::Int
end

struct StackPush <: ZddStackValue
    name::String
end

struct StackPop <: ZddStackValue end
```

Internal types used by `ZddPathIterator` for managing the traversal stack. Users don't need to interact with these directly.

## Frontier State

```julia
struct FrontierState
    gatestates::Vector{Int8}
    gatedontcare::Vector{Int8}
    leafstates::Vector{Int8}
    leafdontcare::Vector{Int8}
end
```

Internal representation of the state during BDD/ZDD construction using the frontier-based method. This tracks which parts of the fault tree are determined (True/False), undetermined, or don't care.

**Fields:**
- `gatestates`: States of all gates (T, F, U, or DC)
- `gatedontcare`: Don't-care counters for gates
- `leafstates`: States of all leaves (T, F, U, or DC)
- `leafdontcare`: Don't-care counters for leaves

### State Constants

```julia
const F  = Int8(0)   # False
const T  = Int8(1)   # True
const U  = Int8(-1)  # Undetermined
const DC = Int8(2)   # Don't Care
```
