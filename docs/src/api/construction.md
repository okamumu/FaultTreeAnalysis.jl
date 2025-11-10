# Construction Functions

```@meta
CurrentModule = FaultTreeAnalysis
```

## High-Level API

### ftvar

```@docs
ftvar
```

```julia
ftvar(mgr::FTManager, name::Symbol) -> FT2Node
```

Create a basic event (leaf node) in the fault tree.

**Arguments:**
- `mgr`: The fault tree manager
- `name`: Symbolic name for the basic event

**Returns:**
- An `FT2Node` wrapping the created leaf

**Example:**
```julia
mgr = FTManager()
pump_failure = ftvar(mgr, :Pump1)
valve_failure = ftvar(mgr, :Valve1)
```

### Logical Operators

#### AND Operator (`&`)

```julia
a & b
```

Create an AND gate connecting two fault tree nodes.

**Example:**
```julia
both_fail = a & b  # True when both a AND b are true
```

#### OR Operator (`|`)

```julia
a | b
```

Create an OR gate connecting two fault tree nodes.

**Example:**
```julia
either_fail = a | b  # True when a OR b is true
```

### ftkofn

```@docs
ftkofn
```

```julia
ftkofn(k::Int, children...) -> FT2Node
```

Create a K-of-N gate that outputs true when at least K out of N children are true.

**Arguments:**
- `k`: Threshold value (minimum number of true inputs)
- `children...`: Variable number of `FT2Node` arguments (the N inputs)

**Returns:**
- An `FT2Node` wrapping the created K-of-N gate

**Example:**
```julia
mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)

# 2-of-3 gate: true when at least 2 out of 3 are true
redundant_system = ftkofn(2, a, b, c)
```

## Low-Level API

These functions provide direct access to fault tree construction. The high-level API (above) is recommended for most users.

### create_leaf

```julia
create_leaf(mgr::FTManager, name::Symbol) -> FTLeaf
```

Create a basic event node.

**Arguments:**
- `mgr`: The fault tree manager
- `name`: Symbolic name for the basic event

**Returns:**
- The created `FTLeaf` object

### create_and_gate

```julia
create_and_gate(mgr::FTManager, children::Vector{<:FTNode}) -> FTANDGate
```

Create an AND gate.

**Arguments:**
- `mgr`: The fault tree manager
- `children`: Vector of child nodes

**Returns:**
- The created `FTANDGate` object

### create_or_gate

```julia
create_or_gate(mgr::FTManager, children::Vector{<:FTNode}) -> FTORGate
```

Create an OR gate.

**Arguments:**
- `mgr`: The fault tree manager
- `children`: Vector of child nodes

**Returns:**
- The created `FTORGate` object

### create_kofn_gate

```julia
create_kofn_gate(mgr::FTManager, k::Int, children::Vector{<:FTNode}) -> FTKofNGate
```

Create a K-of-N gate.

**Arguments:**
- `mgr`: The fault tree manager
- `k`: Threshold value
- `children`: Vector of child nodes (N total)

**Returns:**
- The created `FTKofNGate` object

**Example:**
```julia
using FaultTreeAnalysis: create_leaf, create_kofn_gate

mgr = FTManager()
a = create_leaf(mgr, :A)
b = create_leaf(mgr, :B)
c = create_leaf(mgr, :C)

# Create 2-of-3 gate
gate = create_kofn_gate(mgr, 2, [a, b, c])
```
