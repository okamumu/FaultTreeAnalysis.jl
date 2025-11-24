"""
    FaultTreeAnalysis

A Julia package for fault tree analysis using Binary Decision Diagrams (BDD) and 
Zero-suppressed Binary Decision Diagrams (ZDD).

# Features
- Construct fault trees with AND, OR, and K-of-N gates
- Build BDDs and ZDDs from fault trees
- Compute minimal cut sets
- Enumerate paths in ZDDs
- Export diagrams to DOT format

# Example
```julia
mgr = FTManager()
a = ftvar(mgr, :A)
b = ftvar(mgr, :B)
top = a & b
bdd, root_id, memo = build_bdd(top, order=[:A, :B])
```
"""
module FaultTreeAnalysis

using Printf
using MiniCUDD

# Define constants for fault tree analysis
const FSTATE = Int8
const F  = FSTATE(0) # False
const T  = FSTATE(1) # True
const U  = FSTATE(-1) # Undetermined
const DC = FSTATE(2) # Don't Care

# BDD/ZDD Node ID type
const NodeId = UInt

include("ft_structs.jl")
include("frontier.jl")

include("bdd_builder.jl")
include("zdd_builder.jl")

include("zdd_path.jl")

include("utils.jl")
include("dot.jl")
include("prob.jl")

export FTManager,
   ftvar,
   ftkofn,
   build_bdd,
   build_zdd,
   build_zdd_mcs,
   ft_to_dot,
   refine,
   zdd_paths,
   count_zdd,
   ftprob

end # module FaultTreeAnalysis