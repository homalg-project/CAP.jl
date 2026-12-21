global const ModulesForEvaluationStack = [ ]
global const ExcludedNames = [ ]

macro IMPORT_THE_WORLD()
	imports = []
	
	for mod in vcat( [ Base ], ModulesForEvaluationStack)
		if isdefined(__module__, Symbol(mod))
			for name in names(mod)
				if !(name in ExcludedNames)
					push!(imports, :(import $(Symbol(mod)).$(Symbol(name))))
				end
			end
		end
	end
	
	esc(quote
		$(imports...)
	end)
end

export @IMPORT_THE_WORLD

@IMPORT_THE_WORLD()

push!(ModulesForEvaluationStack, CAP)

if Base.VERSION < v"1.11"
	# https://github.com/JuliaLang/julia/blob/647753071a1e2ddbddf7ab07f55d7146238b6b72/base/reflection.jl#L2877
	function generating_output()
		ccall(:jl_generating_output, Cint, ()) != 0
	end
elseif !isdefined(@__MODULE__, :generating_output)
	const generating_output = Base.generating_output
end

# use a name more suitable for Julia laymen
const is_precompiling = generating_output

function CAP_precompile(args...)
	if is_precompiling()
		precompile(args...)
	end
end

function IsBoundGlobal( name )
	any(m -> isdefined(m, Symbol(name)), ModulesForEvaluationStack)
end

function ValueGlobal(name)
	for m in ModulesForEvaluationStack
		if isdefined(m, Symbol(name))
			return Base.invokelatest(getglobal, m, Symbol(name))
		end
	end
	error(name, " is not bound in any module of the stack")
end

function EvalString(string::String)
	if string[1] == '['
		pos = PositionSublist(string, "] -> ")
		if pos != fail
			string = "(" * string[2:pos-1] * ")" * string[pos+1:end]
		end
	end
	Base.eval(last(ModulesForEvaluationStack), Meta.parse(string))
end

# In GAP, `not` binds loser than anything except `and` and `or`.
# We emulate this behaviour via a macro. However, a macro binds loser
# than `&&` or `||`, so we have to manually terminate the macro
# at the first `&&` or `||`. Additionally, in expressions of the form
# `a and not b or c`, `@not` would capture `c` and we would get
# `a and (! b or c)` instead of `(a and ! b) or c`. Thus, we display
# an error if we encounter an `||` in `@not`.
# TODO: `[ a, not b, c ]` and `func( a : optionA := not b, optionB := not c )` also cause problems
macro not(expr)
	if expr isa Expr && expr.head === :||
		throw("Found expression of the form `not ... or ...`. This is not supported because `not` in GAP has a different precedence than `!` in Julia. Please use parenthesis, i.e. write `not (...) or ...`.")
	elseif expr isa Expr && expr.head === :&&
		esc(:(!($(expr.args[1])) && $(expr.args[2])))
	else
		esc(:(!($expr)))
	end
end

export @not

macro FunctionWithNamedArguments(specification, func)
	@assert specification.head === :vect
	@assert func.head === :function
	@assert all(a -> a.head === :vect && length(a.args) == 2 && a.args[1] isa String, specification.args)
	@assert length(func.args[1].args) > 0
	@assert func.args[1].args[1] === :CAP_NAMED_ARGUMENTS
	
	options = map(s -> Expr(:kw, Symbol(s.args[1]), s.args[2]), specification.args)
	func.args[1].args[1] = Expr(:parameters, options...)
	esc(func)
end

export @FunctionWithNamedArguments

function DirectSum(arg...)
	
	if IsCapCategory( arg[1] )
		
		Error( "this case should never be triggered" )
		
	end;
	
	if Length( arg ) == 1 &&
	   IsList( arg[1] ) &&
			ForAll( arg[1], IsCapCategoryObject )
		
		return DirectSum( CapCategory( arg[1][1] ), arg[1] );
		
	end;
	
	return DirectSum( CapCategory( arg[1] ), arg );
	
end

global const DirectSumOp = DirectSum

function DirectProduct(arg...)
	
	if IsCapCategory( arg[1] )
		
		Error( "this case should never be triggered" )
		
	end;
	
	if Length( arg ) == 1 &&
		IsList( arg[1] ) &&
		ForAll( arg[1], IsCapCategoryObject )
		
		return DirectProduct( CapCategory( arg[1][1] ), arg[1] );
		
	end;
	
	return DirectProduct( CapCategory( arg[1] ), arg );
	
end
global const DirectProductOp = DirectProduct
function IsEqualForCache end
function Inverse end
function Equalizer end
global const EqualizerOp = Equalizer
function Coequalizer end
global const CoequalizerOp = Coequalizer
function FiberProduct end
global const FiberProductOp = FiberProduct

global const Log10 = log10
global const EQ = ==

function TensorProductOp end
function TensorProduct(arg...)
    if Length(arg) == 0
        Error("<arg> must be nonempty");
    elseif Length(arg) == 1 && IsList(arg[1])
        if IsEmpty(arg[1])
            Error("<arg>[1] must be nonempty");
        end;
        arg = arg[1];
    end;
    d = TensorProductOp(arg,arg[1]);
    return d;
end

function Filtered end
function FilteredOp end

function CreateWeakCachingObject( args... )
	"weak_caching_object"
end

function CreateCrispCachingObject( args... )
	"crisp_caching_object"
end

function CachingObject( args... )
	"cache_object"
end

function CacheValue(cache, key_list)
	[ ]
end

function SetCacheValue(cache, key_list, value)
	return;
end

function FunctionWithCache(func::Function)
	func
end

function NumberGAP(list, func)
	count(func, list)
end

function ListWithKeys(list, func)
	map(p -> func(p...), enumerate(list))
end

function FilteredWithKeys(list, func)
	map(p -> p[2], filter(p -> func(p...), collect(enumerate(list))))
end

macro NTupleGAP(n, args...)
	@assert n isa Int
	@assert n == length(args)
	esc(:([$(args...)]))
end

export @NTupleGAP

function NTupleGAP(n, args...)
	@assert n == length(args)
	[args...]
end

struct Fail end

global const fail = Fail()

function show(io::IO, fail::Fail)
	print(io, "fail")
end

# CAPDict

abstract type CAPDict end

struct CAPRecord <: CAPDict
	dict::Dict{Symbol, Any}
end

function getindex(obj::CAPDict, key::Union{String, Int64})
	getproperty(obj, Symbol(key))
end

function getproperty(obj::CAPDict, key::Symbol)
	dict = getfield(obj, :dict)
	if key in keys(dict)
		dict[key]
	else
		getproperty(obj, string(key))
	end
end

function getproperty(obj::CAPDict, key::String)
	if hasmethod(/, Tuple{String, typeof(obj)})
		key / obj
	end
end

function setindex!(obj::CAPDict, value, key::Union{String, Int64})
	setproperty!(obj, Symbol(key), value)
end

function setproperty!(obj::CAPDict, key::Symbol, value)
	dict = getfield(obj, :dict)
	dict[key] = value
end

function propertynames(obj::CAPDict)
	dict = getfield(obj, :dict)
	keys(dict)
end

macro Unbind(expr)
	if expr isa Expr && expr.head === :.
		obj = expr.args[1]
		key = expr.args[2]
		esc(quote
			delete!(getfield($obj, :dict), $key); nothing
		end)
	elseif expr isa Expr && expr.head === :ref
		obj = expr.args[1]
		string = expr.args[2]
		esc(quote
			delete!(getfield($obj, :dict), Symbol($string)); nothing
		end)
	else
		throw("unsupported Unbind")
	end
end

export @Unbind

macro IsBound(expr)
	if expr isa Expr && expr.head === :.
		obj = expr.args[1]
		key = expr.args[2]
		esc(quote
			haskey(getfield($obj, :dict), $key)
		end)
	elseif expr isa Expr && expr.head === :ref
		obj = expr.args[1]
		string = expr.args[2]
		esc(quote
			haskey(getfield($obj, :dict), Symbol($string))
		end)
	else
		throw("unsupported IsBound")
	end
end

export @IsBound

# records
function rec(; named_arguments...)
	CAPRecord(Dict{Symbol, Any}(named_arguments))
end

macro rec(keyvalues...)
	pairs = map(function( x )
		@assert x isa Expr
		@assert x.head === :(=)
		key = x.args[1]
		value = x.args[2]
		@assert key isa Symbol
		# turn dual_pre/postprocessor_func's into strings immediately
		if key in [:dual_preprocessor_func, :dual_postprocessor_func]
			# work around https://github.com/JuliaLang/julia/pull/49874
			if value isa Expr && value.head === :function && length(value.args) === 2 && value.args[1] isa Expr && value.args[1].head === :...
				value.args[1] = Expr(:tuple, value.args[1])
			end
			:($(Meta.quot(Symbol(key, "_string"))) => $(string(value)))
		else
			:($(Meta.quot(key)) => $value)
		end
	end, keyvalues)
	esc(quote
		CAPRecord(Dict{Symbol, Any}($(pairs...)))
	end)
end

export @rec

function RecNames(obj::CAPDict)
	dict = getfield(obj, :dict)
	# the order of element of `keys` may vary -> we have to sort
	sort([string(key) for key in keys(dict)])
end

function InfoOfObject(obj::CAPDict)
  dict = getfield(obj, :dict)
  first(dict, length(dict))
end

function ==(rec1::CAPRecord, rec2::CAPRecord)
	RecNames( rec1 ) == RecNames( rec2 ) && ForAll(RecNames(rec1), name -> rec1[name] == rec2[name])
end

function copy(record::CAPRecord)
	CAPRecord(copy(getfield(record, :dict)))
end

function Iterator end

# filters
include("gap_emulation/filters.jl")

# operations
include("gap_emulation/operations.jl")

# property based dispatch (must be before attributes since attributes can be dispatchable)
include("gap_emulation/filter_based_dispatch.jl")

# attributes
include("gap_emulation/attributes.jl")

# filters intersection
include("gap_emulation/filters_intersection.jl")

# files
include("gap_emulation/files.jl")

# rings
include("gap_emulation/rings.jl")

# sets
include("gap_emulation/sets.jl")

# lazy h-vectors
include("gap_emulation/lazy_h_vectors.jl")

# z-functions
include("gap_emulation/zfunctions.jl")

# CAP state
include("gap_emulation/CAP_state.jl")

# GAP filters
global const IsIO = Filter("IsIO", IO)
global const IsObject = Filter("IsObject", Any)
global const IsString = Filter("IsString", AbstractString)
global const IsStringRep = IsString
global const IsList = Filter("IsList", Union{Vector, UnitRange, StepRange, Tuple, LazyHVector})
global const IsLazyHList = Filter( "IsLazyHList", LazyHVector )
global const IsDenseList = IsList
global const IsFunction = Filter("IsFunction", Function)
global const IsOperation = IsFunction
global const IsChar = Filter("IsChar", Char)
global const IsInt = Filter("IsInt", Int)
global const IsBigInt = Filter("IsBigInt", BigInt)
global const IsRat = Filter("IsRat", Rational{BigInt})
global const IsBool = Filter("IsBool", Bool)
global const IsPosInt = Filter("IsPosInt", Int, i -> i > 0)
global const IsNegInt = Filter("IsNegInt", Int, i -> i < 0)
global const IsRecord = Filter("IsRecord", CAPRecord)
# integer or infinity (a float)
global const IsCyclotomic = Filter("IsCyclotomic", Union{Int,Float64}, i -> i isa Int || i === Inf)
global const IsZFunction = Filter("IsZFunction", ZFunction)
global const IsZFunctionWithInductiveSides = Filter("IsZFunctionWithInductiveSides", ZFunction, z -> z.is_inductive)

global const Float = Float64

## GAP String, Print, View, Display

function show(io::IO, obj::CAPDict)
	print(io, ViewString(obj))
end

function Print(args...)
	for obj in args
		if obj isa String
			print(obj)
		else
			PrintObj(obj)
		end
	end
end

function View(args...)
	for obj in args
		ViewObj(obj)
	end
end

# fallback
global const DEFAULTDISPLAYSTRING = "<object>\n"
global const DEFAULTVIEWSTRING = "<object>"

function Display(obj)
	string = DisplayString(obj)
	if string === DEFAULTDISPLAYSTRING
		Print(obj, "\n")
	else
		print(string)
	end
end

function DisplayString(obj)
	DEFAULTDISPLAYSTRING
end

function ViewObj(obj)
	string = ViewString(obj)
	if string !== DEFAULTVIEWSTRING
		print(string)
	else
		PrintObj(obj)
	end
end

function ViewString(obj)
	if (obj isa CAPDict) && (obj.Name != nothing)
		obj.Name
	else
		DEFAULTVIEWSTRING
	end
end

function PrintObj(obj)
	if (obj isa CAPDict) && (obj.Name != nothing)
		print(obj.Name)
	else
		print(PrintString(obj))
	end
end

function PrintString(obj)
	StringGAP(obj)
end

function StringView(obj)
	sprint(show, MIME"text/plain"(), obj)
end

function StringDisplay(obj)
	sprint(show, MIME"text/plain"(), obj) * "\n"
end

@InstallMethod( StringGAP, [ IsObject ], obj -> "<object>" );

# booleans
@InstallMethod( StringGAP, [ IsBool ], bool -> string(bool) );

# integers
@InstallMethod( ViewString, [ IsInt ], n -> StringGAP( n ) );

@InstallMethod( ViewString, [ IsBigInt ], n -> StringGAP( n ) );

@InstallMethod( ViewString, [ IsRat ], n -> StringGAP( n ) );

@InstallMethod( StringGAP, [ IsInt ], n -> string(n) );

@InstallMethod( StringGAP, [ IsBigInt ], n -> string(n) );

@InstallMethod( StringGAP, [ IsRat ], function( n )
	
	str = string( n );
	
	if EndsWith( str, "//1" )
		str[1:length(str) - 3]
	else
		ReplacedString( str, "//", "/" );
	end
	
end );

# characters
@InstallMethod( ViewString, [ IsChar ], c -> string("'", c, "'") );

@InstallMethod( StringGAP, [ IsChar ], c -> string("'", c, "'") );

# strings
function Display(s::String)
	print(s, "\n")
end

function DisplayString(s::String)
	string(s, "\n")
end

function ViewObj(s::String)
	print("\"", s, "\"")
end

function ViewString(s::String)
	string("\"", s, "\"")
end

function PrintObj(s::String)
	print("\"", s, "\"")
end

@InstallMethod( StringGAP, [ IsString ], s -> s );

# lists
function ViewString(list::Vector)
	string("[ ", join(map(x -> ViewString(x), list), ", "), " ]")
end

function PrintObj(list::Vector)
	print("[ ")
	for i in 1:length(list)
		PrintObj(list[i])
		if i < length(list)
			print(", ")
		end
	end
	print(" ]")
end

function QuotedStringGAP(x::Any)
	StringGAP(x)
end

function QuotedStringGAP(x::String)
	string("\"", x, "\"")
end

# we cannot use @InstallMethod because we distinguish between vectors and ranges
function (::typeof(StringGAP))(list::Vector)
	string("[ ", join(map(x -> QuotedStringGAP(x), list), ", "), " ]")
end

# ranges
function DisplayString(range::UnitRange)
	StringGAP(range)
end

function ViewString(range::UnitRange)
	StringGAP(range)
end

# we cannot use @InstallMethod because we distinguish between vectors and ranges
function (::typeof(StringGAP))(range::UnitRange)
	if range.stop < range.start
		string("[  ]")
	elseif range.stop == range.start
		string("[ ", range.stop, " ]")
	else
		string("[ ", range.start, " .. ", range.stop, " ]")
	end
end

# functions (incomplete)
function Display(func::Function)
	display(func)
end

# Objectify
function ObjectifyWithAttributes( record::CAPRecord, type::DataType, attributes_and_values... )
	if !iseven(length(attributes_and_values))
		throw("odd number of attributes and values")
	end
	@assert type <: CAPDict
	obj = type(getfield(record, :dict))
	for i in 1:2:length(attributes_and_values)-1
		@assert attributes_and_values[i] isa Attribute
		symbol_setter = Setter(attributes_and_values[i])
		value = attributes_and_values[i + 1]
		symbol_setter(obj, value)
	end

	# If the object's filter carries implied properties, eagerly set them to true so Has<Property>(obj) becomes true immediately.
	local obj_filter = FilterOfObject(obj)
	if obj_filter !== nothing
		for prop in obj_filter.implied_properties
			if IsProperty(prop)
				Setter(prop)(obj, true)
			end
		end
	end
	obj
end

function NewType(family, filter::Filter)
	if filter.concrete_type == Any
		throw(string("the concrete type of ", filter.name, " is Any, cannot create objects from this"))
	end
	if filter.subtypable
		filter.concrete_type{:generic}
	else
		filter.concrete_type
	end
end

function Objectify(type, record)
	ObjectifyWithAttributes( record, type )
end

# global variables
function DeclareGlobalVariable( name )
	# noop
end

macro InstallValueConst(name::Symbol, value)
	esc(:(global const $name = $value))
end

export @InstallValueConst

macro InstallValue(name::Symbol, value)
	esc(:(global $name = $value))
end

export @InstallValue

# global functions
macro DeclareGlobalFunction(name::String)
	esc(:(@DeclareOperation($name)))
end

export @DeclareGlobalFunction

macro InstallGlobalFunction(name::String, func)
	symbol = Symbol(name)
	esc(:(@InstallGlobalFunction($symbol, $func)))
end

macro InstallGlobalFunction(name::Symbol, func)
	# Expand nested @FunctionWithNamedArguments before delegating to @InstallMethod
	if func isa Expr && func.head === :macrocall && func.args[1] === Symbol("@FunctionWithNamedArguments")
		func = macroexpand(__module__, func; recursive = false)
	end
	esc(:(@InstallMethod($name, nothing, $func)))
end

export @InstallGlobalFunction

# global names
function DeclareGlobalName( name )
	# noop
end

macro BindGlobalConst(name::String, value)
	if value isa Expr && (value.head === :function || value.head === :->)
		esc(quote
			@DeclareGlobalFunction($name)
			@InstallGlobalFunction($name, $value)
		end)
	else
		symbol = Symbol(name)
		esc(:(@InstallValueConst($symbol, $value)))
	end
end

export @BindGlobalConst

macro BindGlobal(name::String, value)
	if value isa Expr && (value.head === :function || value.head === :->)
		esc(quote
			@DeclareGlobalFunction($name)
			@InstallGlobalFunction($name, $value)
		end)
	else
		symbol = Symbol(name)
		esc(:(@InstallValue($symbol, $value)))
	end
end

export @BindGlobal

# LaTeX bracket constants (used in GAP source via concatenation to avoid transpiler { -> [ conversion)
const LATEX_LBRACE = "{"
const LATEX_RBRACE = "}"
export LATEX_LBRACE, LATEX_RBRACE

# options

function ValueOption( name )
	# we can safely return fail since there is no way to set an option anyway
	fail
end

# families
function NewFamily( name::String )
	name
end

# info classes

mutable struct InfoClass
	name::String
	level::Int
end

macro DeclareInfoClass(name::String)
	symbol = Symbol(name)
	:(global const $symbol = InfoClass($name, 0))
end

export @DeclareInfoClass

# Standard GAP info classes
global const InfoWarning = InfoClass("InfoWarning", 1)
export InfoWarning

function InfoLevel(infoclass::InfoClass)
	infoclass.level
end

function SetInfoLevel(infoclass::InfoClass, level::Int)
	infoclass.level = level
end

macro Info(infoclass, required_level, args...)
	esc(quote
		if InfoLevel( $infoclass ) >= $required_level
			print("#I  ", $(args...), "\n")
		end
	end)
end

export @Info

# GAP functions
function IsDigitChar(x::Char)
	x in "0123456789"
end

function (::typeof(StringGAP))(obj, length)
	if length >= 0
		lpad(StringGAP(obj), length)
	else
		rpad(StringGAP(obj), -length)
	end
end

function SizeScreen()
	dim = displaysize(stdout)
	[dim[2], dim[1]]
end

function ListWithIdenticalEntries(n, obj)
	list = fill(obj, n)
	if obj isa Char
		String(list)
	else
		list
	end
end

function Perform( list, func )
	for elm in list
		func(elm)
	end
end

function Product(list::Union{Vector, LazyHVector, UnitRange, StepRange, Tuple})
	if length(list) == 0
		1
	else
		prod(list)
	end
end

function Sum(list::Union{Vector, LazyHVector, UnitRange, StepRange, Tuple}, init = 0)
	if length(list) == 0
		init
	else
		sum(list)
	end
end

function Sum(list::Union{Vector, UnitRange, StepRange, Tuple}, func::Function, init)
	Sum(map(func, list), init)
end

function Sum(list::Union{Vector, UnitRange, StepRange, Tuple}, func::Function)
	Sum(map(func, list))
end

function QuoInt(a::Union{Int, BigInt}, b::Union{Int, BigInt})
	a ÷ b
end

function QUO_INT(a::Union{Int, BigInt}, b::Union{Int, BigInt})
	a ÷ b
end

function RemInt(a::Union{Int, BigInt}, b::Union{Int, BigInt})
	a % b
end

function REM_INT(a::Union{Int, BigInt}, b::Union{Int, BigInt})
	a % b
end

function Log2Int(a::Union{Int, BigInt})
	trunc(Int, log2(a))
end

global const AbsInt = abs

function Cartesian(args...)
	if length(args) == 1
		args = args[1]
	end
	
	map(collect,vec(permutedims(collect(Iterators.product(args...)), reverse(1:length(args)))))
end

@DeclareAttribute( "Length", IsAttributeStoringRep )

@InstallMethod( Length, [ IsString ], length );

@InstallMethod( Length, [ IsLazyHList ], length );

@InstallMethod( Length, [ IsList ],
	function ( list )
		if list isa Vector{BigInt}
			return BigInt(length(list))
		else
			return length(list)
		end
end );

@DeclareAttribute("IntGAP", IsAttributeStoringRep)

function (::typeof(IntGAP))(string::String)
	i = tryparse(Int, string)
	if i == nothing
		return fail
	else
		return i
	end
end

function (::typeof(IntGAP))(n::Union{Int, BigInt})
	if n isa Int
		return n
	else
		return IntGAP(string(n))
	end
end

function (::typeof(IntGAP))(float::Float64)
	Int(floor(float))
end

function Add( list::Vector, element::Any )
	push!(list, element)
end

function Add( list::Vector, element::Any, pos::Int )
	insert!(list, pos, element)
end

function Remove( list::Vector )
	pop!(list)
end

function Remove( list::Vector, index::Int )
	popat!(list, index)
end

function Concatenation(lists...)
	if length(lists) == 1
		lists = lists[1]
	end
	
	if !isempty(lists) && isa(lists[1], String)
		string(lists...)
	else
		vcat(map(collect, lists)...)
	end
end

# converting tuples to lists via splatting is much faster then via "collect" -> handle this via a macro
macro Concatenation(lists...)
	if length(lists) > 1 && any(x -> x isa Expr && x.head === :vect, lists)
		# we are certainly dealing with multiple lists -> use splatting
		splatted_lists = map(x -> :($x...), lists)
		esc(quote
			[$(splatted_lists...)]
		end)
	else
		# fallback for other cases (single argument, strings, etc.)
		esc(quote
			Concatenation($(lists...))
		end)
	end
end

export @Concatenation

function ReplacedString( string::String, search::String, val::String )
	replace(string, search => val)
end

function JoinStringsWithSeparator( strings, sep )
	join(strings, sep)
end

function List(tuple::Tuple)
	collect(tuple)
end

function ListOp(list::Union{Vector, UnitRange, StepRange, Tuple}, func)
	map(func, list)
end

function ListOp(list::LazyHVector, func)
	LazyHVector(list, func)
end

function ListOp end

function List(obj, func)
	ListOp(obj, func)
end

function ListN(args...)
	f = args[end]
	lists = args[1:end-1]
	@assert ForAll( lists, l -> length(l) == length(lists[1]) )
	map(x -> f(x...), zip(lists...))
end

function ListX(args...)
	f = args[end]
	lists = args[1:end-1]
	map(x -> f(x...), Cartesian(lists...))
end

ForAll(list, func) = all(func, list)
ForAny(list, func) = any(func, list)
PositionsProperty(list, func) = findall(func, list)
function PositionProperty(list, func)
	pos = findfirst(func, list)
	if isnothing(pos)
		fail
	else
		pos
	end
end
Positions(list, elm) = findall(e -> e == elm, list)

function Filtered(list::Union{Vector, UnitRange, StepRange, Tuple, String}, func)
	filter(func, list)
end

function Filtered(list::Any, func)
	FilteredOp(list, func)
end

import Base: +
+(a::Union{Int64, BigInt}, b::Vector) = map(x -> a+x, b)

global const LazyHList = LazyHVector

function UnorderedTuples(v::Vector{T}, k::Union{Int,BigInt}) where T
	result = Vector{Vector{T}}()
	
	function helper(start::Union{Int,BigInt}, current::Vector{T})
		if length(current) == k
			push!(result, copy(current))
				return
		end
		for i in start:length(v)
			push!(current, v[i])
			helper(i, current)  # allow repetition of current element
			pop!(current)
		end
	end
	
	helper(1, T[])  # start from first element
	return result
end

function UnorderedTuples(v::UnitRange{Int64}, k::Union{Int,BigInt})
	return UnorderedTuples(collect(v), k)
end

INTERNAL_AssertionLevel = 0

function SetAssertionLevel(new_level::Int)
	@assert new_level >= 0
	global INTERNAL_AssertionLevel = new_level
end

function AssertionLevel()
	INTERNAL_AssertionLevel
end

macro Assert(level, assertion)
	esc(quote
		if $level <= INTERNAL_AssertionLevel && !$assertion
			throw("assertion failed")
		end
	end)
end

export @Assert

global const ShallowCopy = copy
global const StructuralCopy = deepcopy

global const Reversed = reverse

function NumberArgumentsFunction(attr::Attribute)
	1
end

function NumberArgumentsFunction(func::Function)
	m = methods(func)
	if isempty(m)
		throw("no methods installed for this function")
	elseif length(m) > 1
		display(string(func))
		throw("more than one method installed for this function, cannot determine number of arguments")
	else
		m = m[1]
		nargs = m.nargs - 1
		if m.isva
			nargs = -nargs
		end
		return nargs
	end
end

function CollectEntries(list::Vector)
	if length( list ) == 0
		list
	else
		o = list[1]
		p = findfirst( !isequal(o), list )
		if p == nothing
			[[o, length(list)]]
		else
			append!([[o, p-1]], CollectEntries(list[p:end]))
		end
	end
end

function DuplicateFreeList(list::Vector; func = ==)
	# unique(list) compares using isequal and hash (not wanted)
	d_list = eltype(list)[]
	for x in list
		any(y -> func(y, x), d_list) || push!(d_list, x)
	end
	d_list
end

function IsDuplicateFreeList(list::Vector)
	allunique(list)
end

function SplitString(str::String, sep::String)
	map(x -> string(x), split(str, sep))
end

function Position(list::Union{Vector, String}, element::Any)
  pos = findfirst(isequal(element), list)
	if isnothing(pos)
		fail
	else
		pos
	end
end

function Position(list::UnitRange, element::Any)
	if element in list
		element - list.start + 1
	else
		fail
	end
end

global const PositionSorted = searchsortedfirst

function Error(args...)
	error(string(args...))
end

global const LowercaseString = lowercase

function StartsWith(string::String, substring::String)
	startswith(string, substring)
end

function StartsWith(list::Vector, sublist::Vector)
	Length(list) >= Length(sublist) && ForAll(1:Length(sublist), i -> list[i] == sublist[i])
end

function EndsWith(string::String, substring::String)
	endswith(string, substring)
end

function IsMatchingSublist(string::String, substring::String, start::Union{Int,BigInt})
	startswith(string[start:end], substring)
end

function IsMatchingSublist(list::Vector, sublist::Vector, start::Union{Int,BigInt})
	StartsWith(list[start:end], sublist)
end

function PositionSublist(string::String, substring::String)
	range = findfirst(substring, string)
	isnothing(range) ? fail : first(range)
end

function PositionSublist(string::String, substring::String, start::Union{Int, BigInt})
	@assert start >= 0 "The integer passed to 'PositionSublist' must be non-negative"
	isempty(substring) && return start + 1
	index = PositionSublist(string[start+1:end], substring)
	(index != fail) ? (start + index) : fail
end

function PositionSublist(list::Vector, sublist::Vector)
	isempty(sublist) && return 1
	index = findfirst(i -> StartsWith(list[i:end], sublist), 1:length(list))
	isnothing(index) ? fail : index
end

function PositionSublist(list::Vector, sublist::Vector, start::Union{Int, BigInt})
	@assert start >= 0 "The integer passed to 'PositionSublist' must be non-negative"
	isempty(sublist) && return start + 1
	index = PositionSublist(list[start+1:end], sublist)
	(index != fail) ? (start + index) : fail
end

# GAP's `Unicode` turns a UTF-8 string into a list of code points (integers),
# so that positions and slices refer to characters and not to bytes.
function Unicode(string::String)
	Int[codepoint(c) for c in string]
end

function Unicode(list::Vector{<:Integer})
	list
end

# inverse of `Unicode` (UTF-8 is the only supported encoding)
function Encode(list::Vector{<:Integer})
	String(Char.(list))
end

function Encode(list::Vector{<:Integer}, encoding::String)
	@assert encoding == "UTF-8" "only the encoding \"UTF-8\" is supported"
	Encode(list)
end

global const AsSortedList = sort

function SortedList(v::AbstractVector)
	sort(v)
end

function SortedList(v::AbstractVector, f::Function)
	sort(v; lt=f)
end

function SortParallel(v1::AbstractVector, v2::AbstractVector, sort_function::Function)
	perm = sortperm(v1, lt = sort_function)
	v1 .= v1[perm]
	v2 .= v2[perm]
	nothing
end

function Random(v::AbstractVector)
	rand(v)
end

function Random(m::Union{Int64, BigInt}, n::Union{Int64, BigInt})
	rand(m:n)
end

function Shuffle(v::AbstractVector)
	n = length(v)
	for i in n:-1:2
		j = rand(1:i)
		v[i], v[j] = v[j], v[i]
	end
	return v
end

function IsPackageMarkedForLoading( name, version )
	if name == "JuliaInterface"
		return false
	end
	if name == "json"
		return true
	end
	# TODO
	false
end

function ReturnTrue( args... )
	true
end

function ReturnFalse( args... )
	false
end

function ReturnFail( args... )
	fail
end

function ReturnFirst( arg1, args... )
	arg1
end

function ReturnNothing( args... )
end

global const IdFunc = identity

global const Append = append!

function CallFuncList( func::Function, list; kwargs... )
	func(list...; kwargs...)
end

function CallFuncListAtRuntime( func::Function, list; kwargs... )
	Base.invokelatest(func, list...; kwargs...)
end

global const IsEmpty = isempty

function NameFunction(attr::Attribute)
	attr.name
end

function NameFunction(f::Function)
	string(f)
end

function SetNameFunction(f, name)
	# noop
end

global const IsIdenticalObj = ===

function Immutable(L::Vector)
	# Julia has no immutable lists
	L
end

function Immutable(R::CAPRecord)
	# TODO: mark record as immutable?
	R
end

function Immutable(S::String)
	# TODO: mark string as immutable?
	S
end

function First(list)
	if isempty(list)
		fail
	else
		first(list)
	end
end

function First(list, func)
	pos = findfirst(func, list)
	if isnothing(pos)
		fail
	else
		list[pos]
	end
end

function Last(list)
	if isempty(list)
		fail
	else
		last(list)
	end
end

function SuspendMethodReordering()
end

function ResumeMethodReordering()
end

function SetFilterObj(obj, filter)
	println("trying to set the following filter for an object")
	display(filter)
	display(string(filter))
end

function FilenameFunc(func)
	@assert length(methods(func)) == 1
	string(methods(func)[1].file)
end

function StartlineFunc(func)
	@assert length(methods(func)) == 1
	methods(func)[1].line
end

function NamesFilter(filter)
	[string(filter)]
end

global const TextAttr = rec(; f0 = "\033[30m", f1 = "\033[31m", f2 = "\033[32m", f3 = "\033[33m", f4 = "\033[34m", f5 = "\033[35m", f6 = "\033[36m", f7 = "\033[37m", CSI = "\033[", b0 = "\033[40m", b1 = "\033[41m", b2 = "\033[42m", b3 = "\033[43m", b4 = "\033[44m", b5 = "\033[45m", b6 = "\033[46m", b7 = "\033[47m", blink = "\033[5m", bold = "\033[1m", delline = "\033[2K", home = "\033[1G", normal = "\033[22m", reset = "\033[0m", reverse = "\033[7m", underscore = "\033[4m" )

function FLAGS_FILTER(filter)
	filter
end

function WITH_IMPS_FLAGS(filter)
	filter
end

function IS_SUBSET_FLAGS( filter1::Filter, filter2::Filter )
	filter1.abstract_type <: filter2.abstract_type
end

function StableSortBy( list, func )
	sort!(list, alg=Base.Sort.MergeSort, by=func)
end

function Maximum(int1::Union{Int, BigInt}, int2::Union{Int, BigInt})
	max(int1, int2)
end

function Maximum(list::Union{Vector{Int}, Vector{BigInt}})
	max(list...)
end

function Minimum(list::Union{Vector{Int}, Vector{BigInt}})
	min(list...)
end

function Minimum(int1::Union{Int, BigInt, Float64}, int2::Union{Int, BigInt, Float64})
	# make sure that minimum of an integer and infinity returns the integer without converting it to a float
	if int1 === infinity
		int2
	elseif int2 === infinity
		int1
	else
		min(int1, int2)
	end
end

global const infinity = Inf

function IsInfinity(val)
	val === infinity
end

function IdentityMat(m::Int)
	row = ListWithIdenticalEntries( m, 0 );
    id = [];
    for i in 1:m
        push!(id, ShallowCopy( row ) );
        id[i][i] = 1;
    end;
    return id;
end

function TransposedMat(M)
	if length(M) === 0
		[]
	else
		[[M[j][i] for j=1:length(M)] for i=1:length(M[1])];
	end
end

function KroneckerProduct(mat1::Vector{Vector{S}}, mat2::Vector{Vector{T}}) where {S, T}
	U = promote_type(S, T)
	kroneckerproduct = Vector{Vector{U}}()
	for row1 in mat1
		for row2 in mat2
			row = Vector{U}()
			for i in row1
				append!( row, map(x -> i * x, row2) )
			end
		push!( kroneckerproduct, row )
		end
	end
	kroneckerproduct;
end

struct PermList
	list::Vector{Int}
end

function PermutationMat(perm::PermList, dim::Int)
	if length(perm.list) !== dim
		Error("this case is not implemented yet");
	end
	id = IdentityMat(dim);
	permute!(id, perm.list)
end

# manually imported from ToolsForHomalg
function ReplacedStringViaRecord( string, record )
  local name;
    
    for name in RecNames( record )
        
        # use IsStringRep instead of IsString to differentiate between `""` and `[]`
        if IsStringRep( record[name] )
            
            string = ReplacedString( string, name, record[name] );
            
        elseif IsList( record[name] )
            
            string = ReplacedString( string, Concatenation( name, "..." ), JoinStringsWithSeparator( record[name], ", " ) );
            
        else
            
            Error( "the record's values must be strings or lists of strings" );
            
        end;
        
    end;
    
    return string;
    
end

function PositionsOfMaximalObjects( L, f )
    local l, r, i, p;
    
    l = 1:Length( L );
    
    r = [ ];
    
    for i in l
        
        if i in r
            continue;
        end;
        
        p = PositionProperty( l, j -> j != i && !(j in r) && f( L[i], L[j] ) );
        
        if p != fail
            Add( r, i );
        end;
        
    end;
    
    return Difference( l, r );
    
end

function MaximalObjects( L, f )
    
    return L[PositionsOfMaximalObjects( L, f )];
    
end

function Binomial( n, k )
	binomial(n, k)
end

function BoolToBigInt(b::Bool)
    BigInt(b)
end

# Recursively generate all tuples obtained by replacing the next k positions
# of tup (starting at index i) with all possible elements from set
function TuplesK( set, k, tup, i )
	if k == 0
		tup = ShallowCopy( tup );
		tups = [ tup ];
	else
		tups = [ ];
		for l in set
			if Length( tup ) < i - 1
				Error( "this should never happen" );
			elseif Length( tup ) == i - 1
				Add( tup, l );
			else
				tup[i] = l;
			end
			Append( tups, TuplesK( set, k-1, tup, i+1 ) );
		end;
	end;
	return tups;
end;

function Iterated( list, f )
	foldl(f, list)
end

## Show method: compile LaTeX output to PDF and open it

function Show( str::String; scale = "1", width = "10in", height = "15in" )
    
    # In a Jupyter notebook: render with MathJax via the text/latex MIME type
    if isdefined( Main, :IJulia )
        display( MIME"text/latex"(), "\\[$(str)\\]" )
        return
    end
    
    dir = mktempdir()
    filename = joinpath( dir, "main.tex" )
    
    latex_content = """
\\documentclass{article}
\\usepackage{geometry}
\\geometry{paperwidth=$(width), paperheight=$(height), margin=1in}
\\usepackage{mathtools}
\\usepackage{amssymb}
\\usepackage{amsthm}
\\usepackage{amsmath}
\\usepackage[dvipsnames]{xcolor}
\\setcounter{MaxMatrixCols}{100}
\\begin{document}
\\begin{center}
\\scalebox{$(scale)}{
\\($(str)\\)
}
\\end{center}
\\end{document}
"""
    
    write( filename, latex_content )
    
    cmd = Cmd( `pdflatex -interaction=nonstopmode -halt-on-error main.tex`; dir = dir )
    ret = run( ignorestatus( pipeline( cmd; stdout = devnull, stderr = devnull ) ) )
    
    if ret.exitcode != 0
        error( "pdflatex failed! Check the .tex file at: ", filename )
    end
    
    pdf = joinpath( dir, "main.pdf" )
    
    if Sys.islinux()
        run( `xdg-open $pdf`; wait = false )
    elseif Sys.isapple()
        run( `open $pdf`; wait = false )
    else
        println( pdf )
    end
    
end

# Base64
using Base64

function Base64String( str )
	base64encode( str )
end

function StringBase64( bstr )
	String( base64decode( bstr ) )
end

# Julia macros

macro init_CAP_package()
	symbol = Symbol("init_", string(__module__))
	if isdefined(__module__, symbol)
		esc(:($symbol()))
	else
		nothing
	end
end

export @init_CAP_package

pop!(ModulesForEvaluationStack)
@Assert( 0, IsEmpty( ModulesForEvaluationStack ) )
