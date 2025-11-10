using FaultTreeAnalysis
using Documenter

DocMeta.setdocmeta!(FaultTreeAnalysis, :DocTestSetup, :(using FaultTreeAnalysis); recursive=true)

makedocs(;
    modules=[FaultTreeAnalysis],
    authors="Hiroyuki Okamura",
    sitename="FaultTreeAnalysis.jl",
    format=Documenter.HTML(;
        canonical="https://HiroyukiOkamura.github.io/FaultTreeAnalysis.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
        "User Guide" => [
            "Getting Started" => "guide/getting_started.md",
            "Fault Tree Construction" => "guide/fault_trees.md",
            "BDD and ZDD Analysis" => "guide/analysis.md",
        ],
        "API Reference" => [
            "Fault Tree Types" => "api/fault_tree_types.md",
            "BDD/ZDD Types" => "api/bdd_types.md",
            "Construction Functions" => "api/construction.md",
            "Analysis Functions" => "api/analysis.md",
            "Utility Functions" => "api/utilities.md",
        ],
        "Examples" => "examples.md",
    ],
)

deploydocs(;
    repo="github.com/HiroyukiOkamura/FaultTreeAnalysis.jl",
    devbranch="main",
)
