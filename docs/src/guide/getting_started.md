# Getting Started

## Overview

FaultTreeAnalysis.jl provides tools for constructing and analyzing fault trees using Binary Decision Diagrams (BDD) and Zero-suppressed Binary Decision Diagrams (ZDD). This package is particularly useful for reliability analysis, safety engineering, and risk assessment.

## Basic Concepts

### Fault Trees

A fault tree is a top-down, deductive failure analysis in which an undesired state of a system is analyzed using Boolean logic to combine a series of lower-level events.

### Binary Decision Diagrams (BDD)

A BDD is a data structure used to represent a Boolean function. It is a directed acyclic graph with decision nodes and terminal nodes.

### Zero-suppressed Binary Decision Diagrams (ZDD)

A ZDD is a variant of BDD optimized for representing sparse sets, particularly useful for minimal cut set enumeration.

## Installation

```julia
using Pkg
Pkg.add("FaultTreeAnalysis")
```

## First Example

Let's create a simple fault tree with two basic events connected by an AND gate:

```julia
using FaultTreeAnalysis

# Create a fault tree manager
mgr = FTManager()

# Define basic events
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)

# Create an AND gate: Top event occurs when both A and B fail
top = a & b

# Define variable ordering (important for BDD efficiency)
order = [:A, :B]

# Build the BDD
bdd, root_id, memo = build_bdd(top, order=order)

# Visualize the BDD (outputs DOT format)
dot_string = todot(bdd, mgr, root_id)
println(dot_string)
```

## Next Steps

- Learn about [Fault Tree Construction](fault_trees.md)
- Explore [BDD and ZDD Analysis](analysis.md)
- Check out more [Examples](../examples.md)
