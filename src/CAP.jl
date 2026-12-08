module CAP

@nospecialize

include("pre_init.jl")

include("init.jl")

include("post_init.jl")

# export all symbols
# many thanks to https://discourse.julialang.org/t/exportall/4970/16
for n in names(@__MODULE__; all=true)
    if Base.isidentifier(n) && n ∉ (Symbol(@__MODULE__), :eval, :include, :__init__, :CAP_STATE) && n ∉ ExcludedNames
        @eval export $n
    end
end

end # module CAP
