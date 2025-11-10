# Fault Tree Construction

## Creating a Fault Tree Manager

All fault tree operations start with creating a `FTManager`:

```julia
mgr = FTManager()
```

The manager keeps track of all basic events (leaves) and gates in your fault tree.

## Basic Events (Leaves)

Basic events represent the fundamental failure events in your system. Create them using `ftvar`:

```julia
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
c = ftvar(mgr, :C)
```

Each basic event is identified by a unique symbol (`:A`, `:B`, `:C`, etc.).

## Logic Gates

### AND Gate

An AND gate outputs true (fails) when all of its inputs are true (failed):

```julia
# Using the & operator
top = a & b

# Equivalent to:
# "Top event occurs when both A AND B fail"
```

### OR Gate

An OR gate outputs true when any of its inputs are true:

```julia
# Using the | operator
top = a | b

# Equivalent to:
# "Top event occurs when A OR B fails"
```

### K-of-N Gate

A K-of-N gate outputs true when at least K out of N inputs are true:

```julia
# 2-of-3 gate: fails when at least 2 out of 3 components fail
top = ftkofn(2, a, b, c)
```

## Combining Gates

You can build complex fault trees by combining multiple gates:

```julia
mgr = FTManager()

# Basic events
pump1 = ftvar(mgr, :Pump1)
pump2 = ftvar(mgr, :Pump2)
valve1 = ftvar(mgr, :Valve1)
valve2 = ftvar(mgr, :Valve2)

# Intermediate events
pumps_fail = pump1 & pump2  # Both pumps fail
valves_fail = valve1 | valve2  # Any valve fails

# Top event: System fails if pumps fail OR valves fail
system_fail = pumps_fail | valves_fail
```

## Variable Ordering

The efficiency of BDD/ZDD construction heavily depends on variable ordering. When building BDDs or ZDDs, you must specify the order in which variables are considered:

```julia
# Define the order from top to bottom of the BDD
order = [:Pump1, :Pump2, :Valve1, :Valve2]

bdd, root_id, memo = build_bdd(system_fail, order=order)
```

**Important**: Better variable ordering can significantly reduce BDD size and improve performance.

## Refining Fault Trees

After constructing a fault tree, you may want to remove unused nodes and renumber IDs:

```julia
# Refine the fault tree
refined_top = refine(top)
```

This creates a new, optimized fault tree structure.

## Low-Level API

For more control, you can use the low-level API directly:

```julia
using FaultTreeAnalysis: create_leaf, create_and_gate, create_or_gate, create_kofn_gate

mgr = FTManager()

# Create leaves
a = create_leaf(mgr, :A)
b = create_leaf(mgr, :B)

# Create gates
and_gate = create_and_gate(mgr, [a, b])
```

However, the high-level API with `ftvar` and operators (`&`, `|`, `ftkofn`) is recommended for most users.
