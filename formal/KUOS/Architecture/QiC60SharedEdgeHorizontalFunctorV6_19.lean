import KUOS.Architecture.QiC60SharedEdgeRelativeStrictFourV6_18
import Mathlib.CategoryTheory.Products.Associator

/-!
Qi v6.19 R1 candidate: genuine product-category horizontal composition
on the relative strict four-cell spaces of v6.18. Identity and composition
laws are inherited from the certified horizontal unit and middle-four laws.
Objects retain the original typed three-cell terms; the quotient only
identifies parallel paths. The v6.14 right-unit and associator obstructions
therefore persist even as nonexistence of morphisms and natural comparisons.
This is a bifunctor with explicit obstruction, not a global strict higher
category, nor a construction of new genuine geometric higher cells.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV619
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV614
open KUOS.Architecture.QiC60SharedEdgeV617
open KUOS.Architecture.QiC60SharedEdgeV618
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

/-- Quotient objects still carry exactly the original three-cell expression. -/
def selectedV619Term {a b : Fin 9} (X : SelectedV618Space a b) :
    SelectedV613Three a b := X.as.val

theorem selectedV619Term_object {a b : Fin 9} (f : SelectedV613Three a b) :
    selectedV619Term (selectedV618Object f) = f := rfl

theorem selectedV619Object_term {a b : Fin 9} (X : SelectedV618Space a b) :
    selectedV618Object (selectedV619Term X) = X := rfl

/-- Every arrow is represented by a genuine four-cell, not a new generator. -/
theorem selectedV619Representable {a b : Fin 9}
    {X Y : SelectedV618Space a b} (u : X ⟶ Y) :
    ∃ w : SelectedV613Four (selectedV619Term X) (selectedV619Term Y),
      selectedV618Step w = u :=
  selectedV618Step_surjective (selectedV619Term X) (selectedV619Term Y) u

/-- Bifunctor on the actual mathlib Cartesian product category. -/
def selectedV619Horizontal (a b c : Fin 9) :
    (SelectedV618Space a b × SelectedV618Space b c) ⥤ SelectedV618Space a c where
  obj X := selectedV618Object (.trans (selectedV619Term X.1) (selectedV619Term X.2))
  map {X Y} u := selectedV618HorizontalTarget
    (f := selectedV619Term X.1) (g := selectedV619Term Y.1)
    (h := selectedV619Term X.2) (k := selectedV619Term Y.2) u.1 u.2
  map_id X := selectedV618Horizontal_id (selectedV619Term X.1) (selectedV619Term X.2)
  map_comp {X Y Z} u v := selectedV618MiddleFour
    (f := selectedV619Term X.1) (g := selectedV619Term Y.1) (r := selectedV619Term Z.1)
    (h := selectedV619Term X.2) (k := selectedV619Term Y.2) (s := selectedV619Term Z.2)
    u.1 v.1 u.2 v.2

theorem selectedV619Horizontal_obj {a b c : Fin 9}
    (f : SelectedV613Three a b) (h : SelectedV613Three b c) :
    (selectedV619Horizontal a b c).obj (selectedV618Object f, selectedV618Object h) =
      selectedV618Object (.trans f h) := rfl

theorem selectedV619Horizontal_map_target {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : selectedV618Object f ⟶ selectedV618Object g)
    (beta : selectedV618Object h ⟶ selectedV618Object k) :
    (selectedV619Horizontal a b c).map (CategoryTheory.Prod.mkHom alpha beta) =
      selectedV618HorizontalTarget alpha beta := rfl

theorem selectedV619Horizontal_map_source {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : selectedV618Object f ⟶ selectedV618Object g)
    (beta : selectedV618Object h ⟶ selectedV618Object k) :
    (selectedV619Horizontal a b c).map (CategoryTheory.Prod.mkHom alpha beta) =
      selectedV618HorizontalSource alpha beta :=
  selectedV618Interchange alpha beta

theorem selectedV619Horizontal_raw_target {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    (selectedV619Horizontal a b c).map
      (CategoryTheory.Prod.mkHom (selectedV618Step alpha) (selectedV618Step beta)) =
        selectedV618Step (selectedV613HorizontalTarget alpha beta) :=
  selectedV618HorizontalTarget_raw alpha beta

theorem selectedV619Horizontal_raw_source {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    (selectedV619Horizontal a b c).map
      (CategoryTheory.Prod.mkHom (selectedV618Step alpha) (selectedV618Step beta)) =
        selectedV618Step (selectedV613HorizontalSource alpha beta) :=
  (selectedV618Interchange (selectedV618Step alpha) (selectedV618Step beta)).trans
    (selectedV618HorizontalSource_raw alpha beta)

/-- Horizontal composition recovers the already certified right whiskering. -/
theorem selectedV619Right_map {a b c : Fin 9}
    {f g : SelectedV613Three a b} (h : SelectedV613Three b c)
    (alpha : selectedV618Object f ⟶ selectedV618Object g) :
    (selectedV619Horizontal a b c).map
      (CategoryTheory.Prod.mkHom alpha (𝟙 (selectedV618Object h))) =
      (selectedV618RightFunctor (a := a) h).map alpha := by
  change (selectedV618RightFunctor (a := a) h).map alpha ≫
      (selectedV618LeftFunctor (c := c) g).map (𝟙 (selectedV618Object h)) =
      (selectedV618RightFunctor (a := a) h).map alpha
  calc
    _ = (selectedV618RightFunctor (a := a) h).map alpha ≫
        𝟙 (selectedV618Object (.trans g h)) :=
      congrArg (fun v => (selectedV618RightFunctor (a := a) h).map alpha ≫ v)
        ((selectedV618LeftFunctor (c := c) g).map_id (selectedV618Object h))
    _ = _ := Category.comp_id _

theorem selectedV619Left_map {a b c : Fin 9}
    (f : SelectedV613Three a b) {h k : SelectedV613Three b c}
    (beta : selectedV618Object h ⟶ selectedV618Object k) :
    (selectedV619Horizontal a b c).map
      (CategoryTheory.Prod.mkHom (𝟙 (selectedV618Object f)) beta) =
      (selectedV618LeftFunctor (c := c) f).map beta := by
  change (selectedV618RightFunctor (a := a) h).map (𝟙 (selectedV618Object f)) ≫
      (selectedV618LeftFunctor (c := c) f).map beta =
      (selectedV618LeftFunctor (c := c) f).map beta
  calc
    _ = 𝟙 (selectedV618Object (.trans f h)) ≫
        (selectedV618LeftFunctor (c := c) f).map beta :=
      congrArg (fun u => u ≫ (selectedV618LeftFunctor (c := c) f).map beta)
        ((selectedV618RightFunctor (a := a) h).map_id (selectedV618Object f))
    _ = _ := Category.id_comp _

/-- Exact replacement condition for equality of two genuine horizontal images. -/
theorem selectedV619Horizontal_exact {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha alpha' : SelectedV613Four f g) (beta beta' : SelectedV613Four h k) :
    (selectedV619Horizontal a b c).map
        (CategoryTheory.Prod.mkHom (selectedV618Step alpha) (selectedV618Step beta)) =
      (selectedV619Horizontal a b c).map
        (CategoryTheory.Prod.mkHom (selectedV618Step alpha') (selectedV618Step beta')) ↔
      Kuu.Replaceable (selectedV618Relations a c)
        (selectedV617Arrow (selectedV613HorizontalTarget alpha beta))
        (selectedV617Arrow (selectedV613HorizontalTarget alpha' beta')) := by
  rw [selectedV619Horizontal_raw_target, selectedV619Horizontal_raw_target]
  exact selectedV618Step_exact _ _

theorem selectedV619RawPeiffer_survives {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV613HorizontalTarget alpha beta ≠ selectedV613HorizontalSource alpha beta ∧
      selectedV618Step (selectedV613HorizontalTarget alpha beta) =
        selectedV618Step (selectedV613HorizontalSource alpha beta) :=
  ⟨selectedV618RawPeiffer_ne alpha beta, selectedV618Step_coherent (.peiffer alpha beta)⟩

/-- A morphism of the new quotient cannot create a missing genuine four-cell. -/
theorem selectedV619Hom_nonempty_iff {a b : Fin 9}
    (f g : SelectedV613Three a b) :
    Nonempty (selectedV618Object f ⟶ selectedV618Object g) ↔
      Nonempty (SelectedV613Four f g) := by
  constructor
  · rintro ⟨u⟩
    obtain ⟨w, _⟩ := selectedV618Step_surjective f g u
    exact ⟨w⟩
  · rintro ⟨w⟩
    exact ⟨selectedV618Step w⟩

theorem selectedV619NoRightUnit {a b : Fin 9} (f : SelectedV613Three a b) :
    ¬ Nonempty (selectedV618Object (.trans f (.ident b)) ⟶ selectedV618Object f) :=
  fun h => selectedV614NoRightUnit f ((selectedV619Hom_nonempty_iff _ _).mp h)

theorem selectedV619NoAssociator {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    ¬ Nonempty (selectedV618Object (.trans (.trans f g) h) ⟶
      selectedV618Object (.trans f (.trans g h))) :=
  fun u => selectedV614NoAssociator f g h ((selectedV619Hom_nonempty_iff _ _).mp u)

theorem selectedV619NoInverseAssociator {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    ¬ Nonempty (selectedV618Object (.trans f (.trans g h)) ⟶
      selectedV618Object (.trans (.trans f g) h)) := by
  rintro ⟨u⟩
  obtain ⟨w⟩ := (selectedV619Hom_nonempty_iff _ _).mp ⟨u⟩
  exact selectedV614NoAssociator f g h ⟨.reverse w⟩

def selectedV619AssocLeft (a b c d : Fin 9) :
    ((SelectedV618Space a b × SelectedV618Space b c) × SelectedV618Space c d) ⥤
      SelectedV618Space a d :=
  (selectedV619Horizontal a b c).prod (𝟭 (SelectedV618Space c d)) ⋙
    selectedV619Horizontal a c d

def selectedV619AssocRight (a b c d : Fin 9) :
    ((SelectedV618Space a b × SelectedV618Space b c) × SelectedV618Space c d) ⥤
      SelectedV618Space a d :=
  CategoryTheory.prod.associator (SelectedV618Space a b) (SelectedV618Space b c)
    (SelectedV618Space c d) ⋙
    (𝟭 (SelectedV618Space a b)).prod (selectedV619Horizontal b c d) ⋙
      selectedV619Horizontal a b d

/-- The ordinary associator of products of categories does not supply a
geometric associator for composition of the original three-cell terms. -/
theorem selectedV619NoAssocNatural {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    ¬ Nonempty (selectedV619AssocLeft a b c d ⟶ selectedV619AssocRight a b c d) := by
  rintro ⟨eta⟩
  exact selectedV619NoAssociator f g h
    ⟨eta.app ((selectedV618Object f, selectedV618Object g), selectedV618Object h)⟩

theorem selectedV619NoInverseAssocNatural {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    ¬ Nonempty (selectedV619AssocRight a b c d ⟶ selectedV619AssocLeft a b c d) := by
  rintro ⟨eta⟩
  exact selectedV619NoInverseAssociator f g h
    ⟨eta.app ((selectedV618Object f, selectedV618Object g), selectedV618Object h)⟩

theorem selectedV619NoAssocEquality {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    selectedV619AssocLeft a b c d ≠ selectedV619AssocRight a b c d := by
  intro he
  exact selectedV619NoAssocNatural f g h ⟨eqToHom he⟩

#print axioms selectedV619Term
#print axioms selectedV619Term_object
#print axioms selectedV619Object_term
#print axioms selectedV619Representable
#print axioms selectedV619Horizontal
#print axioms selectedV619Horizontal_obj
#print axioms selectedV619Horizontal_map_target
#print axioms selectedV619Horizontal_map_source
#print axioms selectedV619Horizontal_raw_target
#print axioms selectedV619Horizontal_raw_source
#print axioms selectedV619Right_map
#print axioms selectedV619Left_map
#print axioms selectedV619Horizontal_exact
#print axioms selectedV619RawPeiffer_survives
#print axioms selectedV619Hom_nonempty_iff
#print axioms selectedV619NoRightUnit
#print axioms selectedV619NoAssociator
#print axioms selectedV619NoInverseAssociator
#print axioms selectedV619AssocLeft
#print axioms selectedV619AssocRight
#print axioms selectedV619NoAssocNatural
#print axioms selectedV619NoInverseAssocNatural
#print axioms selectedV619NoAssocEquality

end
end KUOS.Architecture.QiC60SharedEdgeV619
