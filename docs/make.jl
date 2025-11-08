using FaultTteeAnalysis
using Documenter

DocMeta.setdocmeta!(FaultTteeAnalysis, :DocTestSetup, :(using FaultTteeAnalysis); recursive=true)

makedocs(;
    modules=[FaultTteeAnalysis],
    authors="Hiroyuki Okamura",
    sitename="FaultTteeAnalysis.jl",
    format=Documenter.HTML(;
        canonical="https://HiroyukiOkamura.github.io/FaultTteeAnalysis.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/HiroyukiOkamura/FaultTteeAnalysis.jl",
    devbranch="main",
)
