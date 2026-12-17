
```jldoctest TerminalCategoryWithSingleObject.g
julia> using CAP

julia> true
true

julia> T = TerminalCategoryWithSingleObject( )
TerminalCategoryWithSingleObject( )

julia> i = InitialObject( T )
<An object in TerminalCategoryWithSingleObject( )>

julia> t = TerminalObject( T )
<An object in TerminalCategoryWithSingleObject( )>

julia> z = ZeroObject( T )
<An object in TerminalCategoryWithSingleObject( )>

julia> Display( i )
An object in TerminalCategoryWithSingleObject( ).

julia> Display( t )
An object in TerminalCategoryWithSingleObject( ).

julia> Display( z )
An object in TerminalCategoryWithSingleObject( ).

julia> IsIdenticalObj( i, z )
false

julia> IsIdenticalObj( t, z )
false

julia> IsWellDefined( z )
true

julia> id_z = IdentityMorphism( z )
<A morphism in TerminalCategoryWithSingleObject( )>

julia> fn_z = ZeroObjectFunctorial( T )
<A morphism in TerminalCategoryWithSingleObject( )>

julia> IsWellDefined( fn_z )
true

julia> IsEqualForMorphisms( id_z, fn_z )
true

julia> IsCongruentForMorphisms( id_z, fn_z )
true

julia> Length( SetOfObjects( T ) )
1

julia> Length( SetOfMorphisms( T ) )
1

julia> Length( SetOfGeneratingMorphisms( T ) )
0

julia> DecompositionOfMorphismInFinitelyGeneratedCategory( id_z ) == [  ]
true

julia> DecompositionOfMorphismInFinitelyGeneratedLinearCategory( id_z ) == [[], []]
true

julia> Length( SetOfDefiningRelations( T ) )
0

julia> Length( SetOfDefiningLinearRelations( T ) )
0

julia> Length( BasisOfExternalHom( z, z ) )
0

julia> Length( CoefficientsOfMorphism( id_z ) )
0

julia> IsLiftable( id_z, fn_z )
true

julia> Lift( id_z, fn_z )
<A morphism in TerminalCategoryWithSingleObject( )>

julia> IsColiftable( id_z, fn_z )
true

julia> Colift( id_z, fn_z )
<A morphism in TerminalCategoryWithSingleObject( )>

julia> DirectProduct( T, [ ] )
<An object in TerminalCategoryWithSingleObject( )>

julia> Equalizer( T, z, [ ] )
<An object in TerminalCategoryWithSingleObject( )>

julia> Coproduct( T, [ ] )
<An object in TerminalCategoryWithSingleObject( )>

julia> Coequalizer( T, z, [ ] )
<An object in TerminalCategoryWithSingleObject( )>

julia> Top = Opposite( T )
Opposite( TerminalCategoryWithSingleObject( ) )

julia> zop = TerminalObject( Top )
<An object in Opposite( TerminalCategoryWithSingleObject( ) )>

julia> id_zop = IdentityMorphism( zop )
<A morphism in Opposite( TerminalCategoryWithSingleObject( ) )>

julia> Length( SetOfObjects( Top ) )
1

julia> Length( SetOfMorphisms( Top ) )
1

julia> Length( SetOfGeneratingMorphisms( Top ) )
0

julia> DecompositionOfMorphismInFinitelyGeneratedCategory( id_zop ) == [  ]
true

julia> DecompositionOfMorphismInFinitelyGeneratedLinearCategory( id_zop ) == [[], []]
true

julia> Length( SetOfDefiningRelations( Top ) )
0

julia> Length( SetOfDefiningLinearRelations( Top ) )
0

julia> Length( BasisOfExternalHom( zop, zop ) )
0

julia> Length( CoefficientsOfMorphism( id_zop ) )
0

julia> W = WrapperCategory( T, @rec( ) )
WrapperCategory( TerminalCategoryWithSingleObject( ) )

julia> zw = TerminalObject( W )
<An object in WrapperCategory( TerminalCategoryWithSingleObject( ) )>

julia> id_zw = IdentityMorphism( zw )
<A morphism in WrapperCategory( TerminalCategoryWithSingleObject( ) )>

julia> Length( SetOfObjects( W ) )
1

julia> Length( SetOfMorphisms( W ) )
1

julia> Length( SetOfGeneratingMorphisms( W ) )
0

julia> DecompositionOfMorphismInFinitelyGeneratedCategory( id_zw ) == [  ]
true

julia> DecompositionOfMorphismInFinitelyGeneratedLinearCategory( id_zw ) == [[], []]
true

julia> Length( SetOfDefiningRelations( W ) )
0

julia> Length( SetOfDefiningLinearRelations( W ) )
0

julia> Length( BasisOfExternalHom( zw, zw ) )
0

julia> Length( CoefficientsOfMorphism( id_zw ) )
0

```
