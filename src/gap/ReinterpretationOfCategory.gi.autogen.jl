# SPDX-License-Identifier: GPL-2.0-or-later
# CAP: Categories, Algorithms, Programming
#
# Implementations
#

##
@InstallMethod( ReinterpretationOfCategory,
        "for a CAP category and a record of options",
        [ IsCapCategory, IsRecord ],
        
  @FunctionWithNamedArguments(
  [
    [ "FinalizeCategory", true ],
    [ "overhead", true ],
  ],
  function( CAP_NAMED_ARGUMENTS, C, options )
    local known_options_with_filters, filter, mandatory_options, category_constructor_options, list_of_operations_to_install, D, operations_of_homomorphism_structure, HC, object_function, morphism_function, object_function_inverse, morphism_function_inverse, option_name, option, operation;
    
    ## check given options
    known_options_with_filters = @rec(
        name = IsString,
        category_filter = IsFilter,
        category_object_filter = IsFilter,
        category_morphism_filter = IsFilter,
        object_datum_type = IsObject, # IsFilter || IsRecord
        morphism_datum_type = IsObject, # IsFilter || IsRecord
        object_constructor = IsFunction,
        object_datum = IsFunction,
        morphism_constructor = IsFunction,
        morphism_datum = IsFunction,
        modeling_tower_object_constructor = IsFunction,
        modeling_tower_object_datum = IsFunction,
        modeling_tower_morphism_constructor = IsFunction,
        modeling_tower_morphism_datum = IsFunction,
        only_primitive_operations = IsBool,
    );
    
    for option_name in RecNames( options )
        
        if (@IsBound( known_options_with_filters[option_name] ))
            
            filter = known_options_with_filters[option_name];
            
            if (@not filter( options[option_name] ))
                
                # COVERAGE_IGNORE_NEXT_LINE
                Error( "The value of the option `", option_name, "` must lie in the filter ", filter );
                
            end;
            
        else
            
            # COVERAGE_IGNORE_NEXT_LINE
            Error( "The following option is not known to `ReinterpretationOfCategory`: ", option_name );
            
        end;
        
    end;
    
    mandatory_options = [
        "name",
        "category_filter",
        "category_object_filter",
        "category_morphism_filter",
        "object_constructor",
        "object_datum",
        "morphism_constructor",
        "morphism_datum",
        "modeling_tower_object_constructor",
        "modeling_tower_object_datum",
        "modeling_tower_morphism_constructor",
        "modeling_tower_morphism_datum",
    ];
    
    for option in mandatory_options
        
        if (@not @IsBound( options[option] ))
            
            Error( "mandatory option ", option, " is not set" );
            
        end;
        
    end;
    
    # the methods for ModelingObject et al. will be installed later once we have a category instance filter
    category_constructor_options = @rec(
        underlying_category_getter_string = "ModelingCategory",
        underlying_category = C,
        underlying_object_getter_string = "ModelingObject",
        underlying_morphism_getter_string = "ModelingMorphism",
        top_object_getter_string = "ReinterpretationOfObject",
        top_morphism_getter_string = "ReinterpretationOfMorphism",
        generic_output_source_getter_string = "ReinterpretationOfObject( cat, Source( underlying_result ) )",
        generic_output_range_getter_string = "ReinterpretationOfObject( cat, Range( underlying_result ) )",
        create_func_bool = "default",
        create_func_object = "default",
        create_func_morphism = "default",
        create_func_list_of_objects = "default",
        name = options.name,
        category_filter = options.category_filter,
        category_object_filter = options.category_object_filter,
        category_morphism_filter = options.category_morphism_filter,
        object_constructor = options.object_constructor,
        object_datum = options.object_datum,
        morphism_constructor = options.morphism_constructor,
        morphism_datum = options.morphism_datum,
        is_computable = C.is_computable,
    );
    
    if (@IsBound( options.object_datum_type ))
        
        category_constructor_options.object_datum_type = options.object_datum_type;
        
    end;
    
    if (@IsBound( options.morphism_datum_type ))
        
        category_constructor_options.morphism_datum_type = options.morphism_datum_type;
        
    end;
    
    if (HasCommutativeSemiringOfLinearCategory( C ))
        
        category_constructor_options.commutative_semiring_of_linear_category = CommutativeSemiringOfLinearCategory( C );
        
    end;
    
    category_constructor_options.properties = ListKnownCategoricalProperties( C );
    
    if (@IsBound( options.only_primitive_operations ) && options.only_primitive_operations)
        
        list_of_operations_to_install = ListPrimitivelyInstalledOperationsOfCategory( C );
        
    else
        
        list_of_operations_to_install = ListInstalledOperationsOfCategory( C );
        
    end;
    
    category_constructor_options.list_of_operations_to_install = list_of_operations_to_install;
    
    if (@IsBound( C.supports_empty_limits ))
        
        category_constructor_options.supports_empty_limits = C.supports_empty_limits;
        
    end;
    
    D = CategoryConstructor( category_constructor_options; overhead = overhead );
    
    D.compiler_hints.category_attribute_names = [
        "ModelingCategory",
    ];
    
    SetModelingCategory( D, C );
    
    # install methods
    InstallMethodForCompilerForCAP( ModelingTowerObjectConstructor,
        [ CategoryFilter( D ), IsObject ],
        options.modeling_tower_object_constructor
    );
    
    InstallMethodForCompilerForCAP( ModelingTowerObjectDatum,
        [ CategoryFilter( D ), ObjectFilter( C ) ],
        options.modeling_tower_object_datum
    );
    
    InstallMethodForCompilerForCAP( ModelingTowerMorphismConstructor,
        [ CategoryFilter( D ), ObjectFilter( C ), IsObject, ObjectFilter( C ) ],
        options.modeling_tower_morphism_constructor
    );
    
    InstallMethodForCompilerForCAP( ModelingTowerMorphismDatum,
        [ CategoryFilter( D ), MorphismFilter( C ) ],
        options.modeling_tower_morphism_datum
    );
    
    
    InstallMethodForCompilerForCAP( ModelingObject,
        [ CategoryFilter( D ), ObjectFilter( D ) ],
        
      function ( D, obj )
        
        return ModelingTowerObjectConstructor( D, ObjectDatum( D, obj ) );
        
    end );
    
    InstallMethodForCompilerForCAP( ReinterpretationOfObject,
        [ CategoryFilter( D ), ObjectFilter( C ) ],
        
      function ( D, obj )
        
        return ObjectConstructor( D, ModelingTowerObjectDatum( D, obj ) );
        
    end );
    
    InstallMethodForCompilerForCAP( ModelingMorphism,
        [ CategoryFilter( D ), MorphismFilter( D ) ],
        
      function ( D, mor )
        
        return ModelingTowerMorphismConstructor( D, ModelingObject( D, Source( mor ) ), MorphismDatum( D, mor ), ModelingObject( D, Range( mor ) ) );
        
    end );
    
    InstallMethodForCompilerForCAP( ReinterpretationOfMorphism,
        [ CategoryFilter( D ), ObjectFilter( D ), MorphismFilter( C ), ObjectFilter( D ) ],
        
      function ( D, source, mor, range )
        
        return MorphismConstructor( D, source, ModelingTowerMorphismDatum( D, mor ), range );
        
    end );
    
    if ("SetOfGeneratingMorphismsOfCategory" in list_of_operations_to_install)
        
        AddSetOfGeneratingMorphismsOfCategory( D,
          function( D )
            
            return List( SetOfGeneratingMorphismsOfCategory( ModelingCategory( D ) ), mor ->
                         ReinterpretationOfMorphism( D,
                                 ReinterpretationOfObject( D, Source( mor ) ),
                                 mor,
                                 ReinterpretationOfObject( D, Target( mor ) ) ) );
            
        end, OperationWeight( C, "SetOfGeneratingMorphismsOfCategory" ) );
        
    end;
    
    ## the i-th generating morphism of D is the reinterpretation of the i-th generating morphism of the modeling category
    if ("DecompositionOfMorphismInFinitelyGeneratedCategory" in list_of_operations_to_install)
        
        AddDecompositionOfMorphismInFinitelyGeneratedCategory( D,
          function( D, mor )
            
            return DecompositionOfMorphismInFinitelyGeneratedCategory( ModelingCategory( D ), ModelingMorphism( D, mor ) );
            
        end, OperationWeight( C, "DecompositionOfMorphismInFinitelyGeneratedCategory" ) );
        
    end;
    
    if ("DecompositionOfMorphismInFinitelyGeneratedLinearCategory" in list_of_operations_to_install)
        
        AddDecompositionOfMorphismInFinitelyGeneratedLinearCategory( D,
          function( D, mor )
            
            return DecompositionOfMorphismInFinitelyGeneratedLinearCategory( ModelingCategory( D ), ModelingMorphism( D, mor ) );
            
        end, OperationWeight( C, "DecompositionOfMorphismInFinitelyGeneratedLinearCategory" ) );
        
    end;
    
    if ("SetOfDefiningRelationsOfCategory" in list_of_operations_to_install)
        
        AddSetOfDefiningRelationsOfCategory( D,
          function( D )
            
            return SetOfDefiningRelationsOfCategory( ModelingCategory( D ) );
            
        end, OperationWeight( C, "SetOfDefiningRelationsOfCategory" ) );
        
    end;
    
    if ("SetOfDefiningLinearRelationsOfLinearCategory" in list_of_operations_to_install)
        
        AddSetOfDefiningLinearRelationsOfLinearCategory( D,
          function( D )
            
            return SetOfDefiningLinearRelationsOfLinearCategory( ModelingCategory( D ) );
            
        end, OperationWeight( C, "SetOfDefiningLinearRelationsOfLinearCategory" ) );
        
    end;
    
    if ("MorphismsOfExternalHom" in list_of_operations_to_install)
        
        AddMorphismsOfExternalHom( D,
          function( D, a, b )
            
            return List( MorphismsOfExternalHom( ModelingCategory( D ), ModelingObject( D, a ), ModelingObject( D, b ) ),
                         mor -> ReinterpretationOfMorphism( D, a, mor, b ) );
            
        end, OperationWeight( C, "MorphismsOfExternalHom" ) );
        
    end;
    
    if ("BasisOfExternalHom" in list_of_operations_to_install)
        
        AddBasisOfExternalHom( D,
          function( D, a, b )
            
            return List( BasisOfExternalHom( ModelingCategory( D ), ModelingObject( D, a ), ModelingObject( D, b ) ),
                         mor -> ReinterpretationOfMorphism( D, a, mor, b ) );
            
        end, OperationWeight( C, "BasisOfExternalHom" ) );
        
    end;
    
    if ("CoefficientsOfMorphism" in list_of_operations_to_install)
        
        AddCoefficientsOfMorphism( D,
          function( D, alpha )
            
            return CoefficientsOfMorphism( ModelingCategory( D ), ModelingMorphism( D, alpha ) );
            
        end, OperationWeight( C, "CoefficientsOfMorphism" ) );
        
    end;
    
    operations_of_homomorphism_structure = [
        "DistinguishedObjectOfHomomorphismStructure",
        "HomomorphismStructureOnObjects",
        "HomomorphismStructureOnMorphisms",
        "HomomorphismStructureOnMorphismsWithGivenObjects",
        "InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure",
        "InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects",
        "InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism",
    ];
    
    if (HasRangeCategoryOfHomomorphismStructure( C ))
        
        HC = RangeCategoryOfHomomorphismStructure( C );
        
        if (IsIdenticalObj( C, HC ))
            
            # The range of the homomorphism structure of C is C itself,
            # so the range of the homomorphism structure of D should be D itself.
            # This prevents infinite recursions.
            HC = D;
            
        end;
        
        SetRangeCategoryOfHomomorphismStructure( D, HC );
        SetIsEquippedWithHomomorphismStructure( D, true );
        
    end;
    
    if (HasRangeCategoryOfHomomorphismStructure( C ) && @not IsEmpty( Intersection( list_of_operations_to_install, operations_of_homomorphism_structure ) ))
        
        if (IsIdenticalObj( D, HC ))
            
            # prepare for ExtendRangeOfHomomorphismStructureByFullEmbedding
            object_function = function ( C, HC, object )
                #% CAP_JIT_RESOLVE_FUNCTION
                
                return ReinterpretationOfObject( HC, object );
                
            end;
            
            morphism_function = function ( C, HC, source, morphism, range )
                #% CAP_JIT_RESOLVE_FUNCTION
                
                return ReinterpretationOfMorphism( HC,
                    source,
                    morphism,
                    range
                );
                
            end;
            
            object_function_inverse = function ( C, HC, object )
                #% CAP_JIT_RESOLVE_FUNCTION
                
                return ModelingObject( HC, object );
                
            end;
            
            morphism_function_inverse = function ( C, HC, source, morphism, range )
                #% CAP_JIT_RESOLVE_FUNCTION
                
                #% CAP_JIT_DROP_NEXT_STATEMENT
                @Assert( 0, IsEqualForObjects( source, Source( ModelingMorphism( HC, morphism ) ) ) );
                
                #% CAP_JIT_DROP_NEXT_STATEMENT
                @Assert( 0, IsEqualForObjects( source, Source( ModelingMorphism( HC, morphism ) ) ) );
                
                return ModelingMorphism( HC, morphism );
                
            end;
            
            ExtendRangeOfHomomorphismStructureByFullEmbedding( C, HC, object_function, morphism_function, object_function_inverse, morphism_function_inverse );
            
        else
            
            ExtendRangeOfHomomorphismStructureByIdentityAsFullEmbedding( C );
            
        end;
        
        if ("DistinguishedObjectOfHomomorphismStructure" in list_of_operations_to_install)
            AddDistinguishedObjectOfHomomorphismStructure( D,
              function( D )
                
                return DistinguishedObjectOfHomomorphismStructureExtendedByFullEmbedding( ModelingCategory( D ), HC );
                
            end, OperationWeight( C, "DistinguishedObjectOfHomomorphismStructure" ) );
        end;
        
        if ("HomomorphismStructureOnObjects" in list_of_operations_to_install)
            AddHomomorphismStructureOnObjects( D,
              function( D, a, b )
                
                return HomomorphismStructureOnObjectsExtendedByFullEmbedding( ModelingCategory( D ), HC, ModelingObject( D, a ), ModelingObject( D, b ) );
                
            end, OperationWeight( C, "HomomorphismStructureOnObjects" ) );
        end;
        
        if ("HomomorphismStructureOnMorphisms" in list_of_operations_to_install)
            AddHomomorphismStructureOnMorphisms( D,
              function( D, alpha, beta )
                
                return HomomorphismStructureOnMorphismsExtendedByFullEmbedding( ModelingCategory( D ), HC, ModelingMorphism( D, alpha ), ModelingMorphism( D, beta ) );
                
            end, OperationWeight( C, "HomomorphismStructureOnMorphisms" ) );
        end;
        
        if ("HomomorphismStructureOnMorphismsWithGivenObjects" in list_of_operations_to_install)
            AddHomomorphismStructureOnMorphismsWithGivenObjects( D,
              function( D, s, alpha, beta, r )
                
                return HomomorphismStructureOnMorphismsWithGivenObjectsExtendedByFullEmbedding( ModelingCategory( D ), HC, s, ModelingMorphism( D, alpha ), ModelingMorphism( D, beta ), r );
                
            end, OperationWeight( C, "HomomorphismStructureOnMorphismsWithGivenObjects" ) );
        end;
        
        if ("InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure" in list_of_operations_to_install)
            AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( D,
              function( D, alpha )
                
                return InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureExtendedByFullEmbedding( ModelingCategory( D ), HC, ModelingMorphism( D, alpha ) );
                
            end, OperationWeight( C, "InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure" ) );
        end;
        
        if ("InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects" in list_of_operations_to_install)
            AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( D,
              function( D, s, alpha, r )
                
                return InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjectsExtendedByFullEmbedding( ModelingCategory( D ), HC, s, ModelingMorphism( D, alpha ), r );
                
            end, OperationWeight( C, "InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects" ) );
        end;
        
        if ("InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism" in list_of_operations_to_install)
            AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( D,
              function( D, a, b, iota )
                
                return ReinterpretationOfMorphism( D, a, InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphismExtendedByFullEmbedding( ModelingCategory( D ), HC, ModelingObject( D, a ), ModelingObject( D, b ), iota ), b );
                
            end, OperationWeight( C, "InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism" ) );
        end;
        
    end;
    
    if (FinalizeCategory)
        
        Finalize( D );
        
    end;
    
    return D;
    
end ) );

##
@InstallMethod( ReinterpretationFunctor,
        "for a reinterpretaton of a category",
        [ IsCapCategory ],
        
  function( R )
    local C, name, F;
    
    C = ModelingCategory( R );
    
    name = @Concatenation( "Reinterpretation functor from ", Name( C ), " to its reinterpretation ", Name( R ) );
    
    F = CapFunctor( name, C, R );
    
    AddObjectFunction( F,
      function ( objC )
        
        return ReinterpretationOfObject( R, objC );
        
    end );
    
    AddMorphismFunction( F,
      function ( s, morC, r )
        
        return ReinterpretationOfMorphism( R, s, morC, r );
        
    end );
    
    return F;
    
end );

##
@InstallMethod( ModelingObject,
        "for a CAP object",
        [ IsCapCategoryObject ],
        
  function( obj )
    
    Display( "WARNING: calling `ModelingObject` without the category as first argument should only be done for debugging purposes." );
    
    return ModelingObject( CapCategory( obj ), obj );
    
end );

##
@InstallMethod( ModelingMorphism,
        "for a CAP morphism",
        [ IsCapCategoryMorphism ],
        
  function( mor )
    
    Display( "WARNING: calling `ModelingMorphism` without the category as first argument should only be done for debugging purposes." );
    
    return ModelingMorphism( CapCategory( mor ), mor );
    
end );
