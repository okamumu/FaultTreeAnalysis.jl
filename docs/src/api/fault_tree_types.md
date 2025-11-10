# Fault Tree Types

```@meta
CurrentModule = FaultTreeAnalysis
```

## Fault Tree Manager

```@docs
FTManager
```

The `FTManager` is the central data structure that manages all fault tree nodes. It keeps track of:
- All basic events (leaves)
- All gates
- ID assignment for nodes

### Constructor

```julia
FTManager()
```

Creates a new, empty fault tree manager.

## Fault Tree Nodes

### Abstract Types

```julia
abstract type FTNode end
abstract type FTGate <: FTNode end
```

All fault tree elements are subtypes of `FTNode`. Gates are further specialized as `FTGate`.

### Leaf Nodes (Basic Events)

```julia
mutable struct FTLeaf <: FTNode
    id::FTID
    parents::Vector{FTNode}
    name::Symbol
end
```

Represents a basic event (leaf node) in the fault tree.

**Fields:**
- `id`: Unique identifier for this leaf
- `parents`: Vector of parent nodes (gates that use this leaf as input)
- `name`: Symbolic name of the basic event

### AND Gate

```julia
mutable struct FTANDGate <: FTGate
    id::FTID
    parents::Vector{FTGate}
    children::Vector{FTNode}
end
```

Logical AND gate - outputs true when all children are true.

**Fields:**
- `id`: Unique identifier for this gate
- `parents`: Vector of parent gates
- `children`: Vector of child nodes (inputs to this gate)

### OR Gate

```julia
mutable struct FTORGate <: FTGate
    id::FTID
    parents::Vector{FTGate}
    children::Vector{FTNode}
end
```

Logical OR gate - outputs true when at least one child is true.

**Fields:**
- `id`: Unique identifier for this gate
- `parents`: Vector of parent gates
- `children`: Vector of child nodes (inputs to this gate)

### K-of-N Gate

```julia
mutable struct FTKofNGate <: FTGate
    id::FTID
    parents::Vector{FTGate}
    children::Vector{FTNode}
    k::Int
end
```

K-of-N gate - outputs true when at least K out of N children are true.

**Fields:**
- `id`: Unique identifier for this gate
- `parents`: Vector of parent gates
- `children`: Vector of child nodes (N total inputs)
- `k`: Threshold value (minimum number of true inputs needed)

### Example

```julia
mgr = FTManager()
a = create_leaf(mgr, :A)
b = create_leaf(mgr, :B)
c = create_leaf(mgr, :C)

# Create a 2-of-3 gate
kofn_gate = create_kofn_gate(mgr, 2, [a, b, c])
```

## Wrapper Type for High-Level API

```julia
struct FT2Node
    mgr::FTManager
    node::FTNode
end
```

Internal wrapper type used by the high-level API (`ftvar`, operators `&` and `|`, etc.). Users typically don't need to work with this type directly.

## Type Aliases

```julia
const FTID = Int
```

Type alias for fault tree node identifiers.
