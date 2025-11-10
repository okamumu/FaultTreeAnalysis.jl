# Utility Functions

```@meta
CurrentModule = FaultTreeAnalysis
```

## BDD Node Management

### getnode

```julia
getnode(bdd::BDD, id::Int) -> BDDNode
```

Retrieve a node from a BDD by its ID.

**Arguments:**
- `bdd`: The BDD structure
- `id`: Node ID (0-indexed)

**Returns:**
- The `BDDNode` with the specified ID

**Note:** Node IDs in BDDs are 0-indexed, but the internal array is 1-indexed.

### create_bdd_node

```julia
create_bdd_node(bdd::BDD, var::Int, level::Int, low::Int, high::Int) -> Int
```

Create a new BDD node with uniqueness checking.

**Arguments:**
- `bdd`: The BDD structure
- `var`: Variable ID
- `level`: Level in the BDD
- `low`: ID of low child
- `high`: ID of high child

**Returns:**
- ID of the created (or existing) node

**Note:** If `low == high`, returns `low` (reduction rule). If a node with the same `(var, low, high)` already exists, returns its ID.

### create_zdd_node

```julia
create_zdd_node(zdd::BDD, var::Int, level::Int, low::Int, high::Int) -> Int
```

Create a new ZDD node with ZDD reduction rules.

**Arguments:**
- `zdd`: The ZDD structure
- `var`: Variable ID
- `level`: Level in the ZDD
- `low`: ID of low child
- `high`: ID of high child

**Returns:**
- ID of the created (or existing) node

**Note:** If `high == BDDZERO`, returns `low` (ZDD reduction rule).

## Fault Tree State Management

### getvar

```julia
getvar(mgr::FTManager, name::Symbol) -> FTLeaf
getvar(mgr::FTManager, id::FTID) -> FTLeaf
```

Retrieve a basic event (leaf) by name or ID.

**Arguments:**
- `mgr`: The fault tree manager
- `name`: Symbolic name of the basic event, or
- `id`: Numeric ID of the basic event

**Returns:**
- The `FTLeaf` object

### Frontier State Functions

These are internal functions used during BDD/ZDD construction:

#### create_initial_state

```julia
create_initial_state(mgr::FTManager) -> FrontierState
```

Create the initial frontier state for BDD/ZDD construction.

#### getstate

```julia
getstate(node::FTNode, fs::FrontierState) -> Int8
```

Get the current state of a node in a frontier state.

**Returns:** One of `T` (true), `F` (false), `U` (undetermined), or `DC` (don't care)

#### next

```julia
next(fs::FrontierState, leaf::FTLeaf, val::Int8) -> FrontierState
```

Compute the next frontier state after assigning a value to a leaf.

## Debug and Information Functions

### fsstring

```julia
fsstring(fs::FrontierState, mgr::FTManager) -> String
```

Convert a frontier state to a human-readable string representation (for debugging).

**Example output:**
```
"A:T, B:F, G1:U, G2:DC(T)"
```

## Iterator Protocol Implementation

The `ZddPathIterator` implements Julia's iterator protocol:

### Base.iterate

```julia
Base.iterate(iter::ZddPathIterator, state=nothing) -> Union{Tuple{Vector{String}, Bool}, Nothing}
```

Iterate to the next path in the ZDD.

### Base.length

```julia
Base.length(iter::ZddPathIterator) -> Int
```

Get the total number of paths (equivalent to `count_zdd`).

### Base.eltype

```julia
Base.eltype(::Type{ZddPathIterator}) -> Type{Vector{String}}
```

Returns the element type (`Vector{String}`).

## Type Queries

### Type Hierarchy

```julia
FTNode            # Abstract base type for all fault tree nodes
├─ FTLeaf         # Basic events
└─ FTGate         # Abstract base type for gates
   ├─ FTANDGate   # AND gate
   ├─ FTORGate    # OR gate
   └─ FTKofNGate  # K-of-N gate
```

Use `isa` to check node types:

```julia
if node isa FTLeaf
    println("This is a basic event: ", node.name)
elseif node isa FTANDGate
    println("This is an AND gate with ", length(node.children), " inputs")
end
```
