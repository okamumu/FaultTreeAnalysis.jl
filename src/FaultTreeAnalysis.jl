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

# Define constants for fault tree analysis
const F  = Int8(0) # False
const T  = Int8(1) # True
const U  = Int8(-1) # Undetermined
const DC = Int8(2) # Don't Care

include("ft_structs.jl")
include("frontier.jl")

include("bdd_structs.jl")
include("bdd_dot.jl")

include("bdd_builder.jl")
include("zdd_builder.jl")

include("zdd_path.jl")

include("utils.jl")

export FTManager,
   ftvar,
   ftkofn,
   build_bdd,
   build_zdd,
   build_zdd_mcs,
   todot,
   count_zdd,
   refine,
   zdd_paths

end # module FaultTreeAnalysis