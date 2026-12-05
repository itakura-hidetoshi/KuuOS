import KUOS.Architecture.QiC60SharedEdgeStrictIncidenceLimitV6_25

/-!
Qi v6.26 R1 candidate, not Lean-tested.
Construct actual mathlib Bicategory structures on a fresh object type
of selected Fin 9 routes, with hom categories the dependent products
of the certified native flag categories. The same construction works
for the global family and each genuine incidence-site support.
All twelve bicategory laws are derived from the existing native
formal five-cell quotient, not imposed as extra logical axioms.
No raw tree quotient, no original geometric five-cell existence,
no strict 3-category of the original cells, no general hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV626
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV625
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uD vD uE vE uC vC

/-- Convert a naturality square into conjugation by the target inverse. -/
theorem nativeV626ConjugateLeft {C : Type uC} [Category.{vC} C]
    {X Y X' Y' : C} (f : X ⟶ Y) (g : X' ⟶ Y')
    (α : X ≅ X') (β : Y ≅ Y') (h : f ≫ β.hom = α.hom ≫ g) :
    f = α.hom ≫ g ≫ β.inv := by
  calc
    f = (f ≫ β.hom) ≫ β.inv := by
      rw [Category.assoc, β.hom_inv_id, Category.comp_id]
    _ = (α.hom ≫ g) ≫ β.inv := by rw [h]
    _ = α.hom ≫ g ≫ β.inv := Category.assoc _ _ _

theorem nativeV626ConjugateRight {C : Type uC} [Category.{vC} C]
    {X Y X' Y' : C} (f : X ⟶ Y) (g : X' ⟶ Y')
    (α : X ≅ X') (β : Y ≅ Y') (h : f ≫ β.hom = α.hom ≫ g) :
    g = α.inv ≫ f ≫ β.hom := by
  calc
    g = α.inv ≫ (α.hom ≫ g) := by
      rw [← Category.assoc, α.inv_hom_id, Category.id_comp]
    _ = α.inv ≫ (f ≫ β.hom) := by rw [h]

section Native
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)

/-- Horizontal composition with an identity recovers the native left whisker. -/
theorem nativeV626Horizontal_pre {r s t : Rte} (f : Tri r s) {g h : Tri s t}
    (η : NativeV622QHom g h) :
    nativeV622HorizontalClass (nativeV621Class (.ident f)) η =
      nativeV622PreClass f η := by
  refine _root_.Quotient.inductionOn η ?_
  intro A
  exact nativeV622ClassOfFive
    (.trans (.vcomp (.postIdent f g) (.refl (.precompose f A)))
      (.vLeft (.precompose f A)))

theorem nativeV626Horizontal_post {r s t : Rte} {f g : Tri r s} (h : Tri s t)
    (η : NativeV622QHom f g) :
    nativeV622HorizontalClass η (nativeV621Class (.ident h)) =
      nativeV622PostClass h η := by
  refine _root_.Quotient.inductionOn η ?_
  intro A
  exact nativeV622ClassOfFive
    (.trans (.vcomp (.refl (.postcompose A h)) (.preIdent g h))
      (.vRight (.postcompose A h)))

theorem nativeV626Horizontal_id {r s t : Rte} (f : Tri r s) (g : Tri s t) :
    nativeV622HorizontalClass (nativeV621Class (.ident f))
      (nativeV621Class (.ident g)) = nativeV621Class (.ident (.trans f g)) :=
  nativeV622ClassOfFive (nativeV622HorizontalIdentWitness f g)

theorem nativeV626Horizontal_factor {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
    (η : NativeV622QHom f g) (θ : NativeV622QHom h k) :
    nativeV622HorizontalClass η θ =
      nativeV622Comp (nativeV622PostClass h η) (nativeV622PreClass g θ) := by
  refine _root_.Quotient.inductionOn η ?_
  intro A
  refine _root_.Quotient.inductionOn θ ?_
  intro B
  rfl

theorem nativeV626Exchange {r s t : Rte} {f g : Tri r s} {h k : Tri s t}
    (η : NativeV622QHom f g) (θ : NativeV622QHom h k) :
    nativeV622Comp (nativeV622PreClass f θ) (nativeV622PostClass k η) =
      nativeV622Comp (nativeV622PostClass h η) (nativeV622PreClass g θ) := by
  refine _root_.Quotient.inductionOn η ?_
  intro A
  refine _root_.Quotient.inductionOn θ ?_
  intro B
  exact (nativeV621Peiffer_eq A B).symm

theorem nativeV626Assoc_pre_natural {r s t u : Rte}
    (f : Tri r s) (g : Tri s t) {h h' : Tri t u} (η : NativeV622QHom h h') :
    nativeV622Comp (nativeV622PreClass (.trans f g) η)
      (nativeV621Class (.associator f g h')) =
    nativeV622Comp (nativeV621Class (.associator f g h))
      (nativeV622PreClass f (nativeV622PreClass g η)) := by
  have H := nativeV622Assoc_natural
    (f := f) (f' := f) (g := g) (g' := g) (h := h) (h' := h')
    (nativeV621Class (.ident f)) (nativeV621Class (.ident g)) η
  rw [nativeV626Horizontal_id f g] at H
  simpa only [nativeV626Horizontal_pre] using H

theorem nativeV626Assoc_post_natural {r s t u : Rte}
    {f f' : Tri r s} (η : NativeV622QHom f f') (g : Tri s t) (h : Tri t u) :
    nativeV622Comp (nativeV622PostClass h (nativeV622PostClass g η))
      (nativeV621Class (.associator f' g h)) =
    nativeV622Comp (nativeV621Class (.associator f g h))
      (nativeV622PostClass (.trans g h) η) := by
  have H := nativeV622Assoc_natural
    (f := f) (f' := f') (g := g) (g' := g) (h := h) (h' := h)
    η (nativeV621Class (.ident g)) (nativeV621Class (.ident h))
  rw [nativeV626Horizontal_id g h] at H
  simpa only [nativeV626Horizontal_post] using H

theorem nativeV626Assoc_middle_natural {r s t u : Rte}
    (f : Tri r s) {g g' : Tri s t} (η : NativeV622QHom g g') (h : Tri t u) :
    nativeV622Comp (nativeV622PostClass h (nativeV622PreClass f η))
      (nativeV621Class (.associator f g' h)) =
    nativeV622Comp (nativeV621Class (.associator f g h))
      (nativeV622PreClass f (nativeV622PostClass h η)) := by
  have H := nativeV622Assoc_natural
    (f := f) (f' := f) (g := g) (g' := g') (h := h) (h' := h)
    (nativeV621Class (.ident f)) η (nativeV621Class (.ident h))
  simpa only [nativeV626Horizontal_pre, nativeV626Horizontal_post] using H

end Native

/-- Separate object types for each actual support, preventing accidental
identification of local and global hom categories. -/
structure SelectedV626Object {I : Type} (flag : I → SelectedV623Flag) where
  index : Fin 9

abbrev SelectedV626Family {I : Type} (flag : I → SelectedV623Flag) (a b : Fin 9) :=
  (q : I) → SelectedV623Local (flag q) a b

def selectedV626Id {I : Type} (flag : I → SelectedV623Flag) (a : Fin 9) :
    SelectedV626Family flag a a :=
  fun q => nativeV622Object (nativeV621Id (selectedV624Route (flag q) a))

def selectedV626Compose {I : Type} {flag : I → SelectedV623Flag} {a b c : Fin 9}
    (X : SelectedV626Family flag a b) (Y : SelectedV626Family flag b c) :
    SelectedV626Family flag a c :=
  fun q => (selectedV623LocalHorizontal (flag q) a b c).obj (X q, Y q)

def selectedV626Pre {I : Type} {flag : I → SelectedV623Flag} {a b : Fin 9}
    (X : SelectedV626Family flag a b) (c : Fin 9) :
    SelectedV626Family flag b c ⥤ SelectedV626Family flag a c :=
  Functor.pi (fun q : I => nativeV622Pre (X q).term (selectedV624Route (flag q) c))

def selectedV626Post {I : Type} {flag : I → SelectedV623Flag} {b c : Fin 9}
    (a : Fin 9) (Y : SelectedV626Family flag b c) :
    SelectedV626Family flag a b ⥤ SelectedV626Family flag a c :=
  Functor.pi (fun q : I => nativeV622Post (selectedV624Route (flag q) a) (Y q).term)

def selectedV626Assoc {I : Type} {flag : I → SelectedV623Flag} {a b c d : Fin 9}
    (X : SelectedV626Family flag a b) (Y : SelectedV626Family flag b c)
    (Z : SelectedV626Family flag c d) :
    selectedV626Compose (selectedV626Compose X Y) Z ≅
      selectedV626Compose X (selectedV626Compose Y Z) :=
  Pi.isoMk (C := fun q : I => SelectedV623Local (flag q) a d)
    (fun q => nativeV622IsoOf (.associator (X q).term (Y q).term (Z q).term))

def selectedV626Left {I : Type} {flag : I → SelectedV623Flag} {a b : Fin 9}
    (X : SelectedV626Family flag a b) :
    selectedV626Compose (selectedV626Id flag a) X ≅ X :=
  Pi.isoMk (C := fun q : I => SelectedV623Local (flag q) a b)
    (fun q => nativeV622IsoOf (.leftUnit (X q).term))

def selectedV626Right {I : Type} {flag : I → SelectedV623Flag} {a b : Fin 9}
    (X : SelectedV626Family flag a b) :
    selectedV626Compose X (selectedV626Id flag b) ≅ X :=
  Pi.isoMk (C := fun q : I => SelectedV623Local (flag q) a b)
    (fun q => nativeV622IsoOf (.rightUnit (X q).term))

/-- All twelve axioms of the actual mathlib Bicategory structure. -/
instance selectedV626Bicategory {I : Type} (flag : I → SelectedV623Flag) :
    Bicategory (SelectedV626Object flag) where
  Hom a b := SelectedV626Family flag a.index b.index
  id a := selectedV626Id flag a.index
  comp f g := selectedV626Compose f g
  homCategory a b := inferInstanceAs (Category (SelectedV626Family flag a.index b.index))
  whiskerLeft {_ _ c} f {_ _} η := (selectedV626Pre f c.index).map η
  whiskerRight {a _ _} {_ _} η h := (selectedV626Post a.index h).map η
  associator f g h := selectedV626Assoc f g h
  leftUnitor f := selectedV626Left f
  rightUnitor f := selectedV626Right f
  whiskerLeft_id := by
    intro a b c f g
    exact (selectedV626Pre f c.index).map_id g
  whiskerLeft_comp := by
    intro a b c f g h i η θ
    exact (selectedV626Pre f c.index).map_comp η θ
  id_whiskerLeft := by
    intro a b f g η
    funext q
    exact nativeV626ConjugateLeft
      (nativeV622PreClass (nativeV621Id (selectedV624Route (flag q) a.index)) (η q))
      (η q)
      (nativeV622IsoOf (.leftUnit (f q).term))
      (nativeV622IsoOf (.leftUnit (g q).term))
      (nativeV622Left_natural (f := (f q).term) (g := (g q).term) (η q))
  comp_whiskerLeft := by
    intro a b c d f g h h' η
    funext q
    exact nativeV626ConjugateLeft
      (nativeV622PreClass (.trans (f q).term (g q).term) (η q))
      (nativeV622PreClass (f q).term (nativeV622PreClass (g q).term (η q)))
      (nativeV622IsoOf (.associator (f q).term (g q).term (h q).term))
      (nativeV622IsoOf (.associator (f q).term (g q).term (h' q).term))
      (nativeV626Assoc_pre_natural (f q).term (g q).term (η q))
  id_whiskerRight := by
    intro a b c f g
    exact (selectedV626Post a.index g).map_id f
  comp_whiskerRight := by
    intro a b c f g h η θ i
    exact (selectedV626Post a.index i).map_comp η θ
  whiskerRight_id := by
    intro a b f g η
    funext q
    exact nativeV626ConjugateLeft
      (nativeV622PostClass (nativeV621Id (selectedV624Route (flag q) b.index)) (η q))
      (η q)
      (nativeV622IsoOf (.rightUnit (f q).term))
      (nativeV622IsoOf (.rightUnit (g q).term))
      (nativeV622Right_natural (f := (f q).term) (g := (g q).term) (η q))
  whiskerRight_comp := by
    intro a b c d f f' η g h
    funext q
    exact nativeV626ConjugateRight
      (nativeV622PostClass (h q).term (nativeV622PostClass (g q).term (η q)))
      (nativeV622PostClass (.trans (g q).term (h q).term) (η q))
      (nativeV622IsoOf (.associator (f q).term (g q).term (h q).term))
      (nativeV622IsoOf (.associator (f' q).term (g q).term (h q).term))
      (nativeV626Assoc_post_natural (η q) (g q).term (h q).term)
  whisker_assoc := by
    intro a b c d f g g' η h
    funext q
    exact nativeV626ConjugateLeft
      (nativeV622PostClass (h q).term (nativeV622PreClass (f q).term (η q)))
      (nativeV622PreClass (f q).term (nativeV622PostClass (h q).term (η q)))
      (nativeV622IsoOf (.associator (f q).term (g q).term (h q).term))
      (nativeV622IsoOf (.associator (f q).term (g' q).term (h q).term))
      (nativeV626Assoc_middle_natural (f q).term (η q) (h q).term)
  whisker_exchange := by
    intro a b c f g h i η θ
    funext q
    exact nativeV626Exchange (η q) (θ q)
  pentagon := by
    intro a b c d e f g h i
    funext q
    have H := (nativeV622Pentagon (f q).term (g q).term (h q).term (i q).term).symm
    rw [Category.assoc] at H
    exact H
  triangle := by
    intro a b c f g
    funext q
    exact nativeV622Triangle (f q).term (g q).term

abbrev SelectedV626GlobalObject := SelectedV626Object (fun q : SelectedV623Flag => q)
abbrev SelectedV626SiteObject (s : Site) :=
  SelectedV626Object (fun q : SelectedV623Over s => q.val)

/-- The actual global bicategory uses exactly the v6.25 limit hom categories. -/
theorem selectedV626GlobalHom_eq (a b : SelectedV626GlobalObject) :
    (a ⟶ b) = SelectedV625Global a.index b.index := rfl

theorem selectedV626SiteHom_eq (s : Site) (a b : SelectedV626SiteObject s) :
    (a ⟶ b) = SelectedV623Fibre s a.index b.index := rfl

theorem selectedV626Global_comp_project (s : Site)
    {a b c : SelectedV626GlobalObject} (X : a ⟶ b) (Y : b ⟶ c) :
    (selectedV625Project s a.index c.index).obj (X ≫ Y) =
      (selectedV623Horizontal s a.index b.index c.index).obj
        ((selectedV625Project s a.index b.index).obj X,
          (selectedV625Project s b.index c.index).obj Y) := rfl

theorem selectedV626Global_id_project (s : Site) (a : SelectedV626GlobalObject) :
    (selectedV625Project s a.index a.index).obj (𝟙 a) =
      selectedV624Identity s a.index := rfl

theorem selectedV626Global_assoc_project (s : Site)
    {a b c d : SelectedV626GlobalObject} (X : a ⟶ b) (Y : b ⟶ c) (Z : c ⟶ d) :
    (selectedV625Project s a.index d.index).mapIso (Bicategory.associator X Y Z) =
      selectedV624AssocAt ((selectedV625Project s a.index b.index).obj X)
        ((selectedV625Project s b.index c.index).obj Y)
        ((selectedV625Project s c.index d.index).obj Z) := rfl

theorem selectedV626Global_horizontal_factor
    {a b c : SelectedV626GlobalObject} {f g : a ⟶ b} {h k : b ⟶ c}
    (η : f ⟶ g) (θ : h ⟶ k) :
    (selectedV625Horizontal a.index b.index c.index).map
      (X := (f, h)) (Y := (g, k)) (η, θ) =
      Bicategory.whiskerRight η h ≫ Bicategory.whiskerLeft g θ := by
  funext q
  exact nativeV626Horizontal_factor (η q) (θ q)

theorem selectedV626GlobalNoNOne {a : SelectedV626GlobalObject}
    (X : a ⟶ a) (q : SelectedV623Flag)
    (h : nativeK5NaturalityCount (X q).term.p94cGroupWord = 1) :
    ¬ Nonempty (X ⟶ 𝟙 a) :=
  selectedV625NoNOne X q h

#print axioms nativeV626ConjugateLeft
#print axioms nativeV626ConjugateRight
#print axioms nativeV626Horizontal_pre
#print axioms nativeV626Horizontal_post
#print axioms nativeV626Horizontal_id
#print axioms nativeV626Horizontal_factor
#print axioms nativeV626Exchange
#print axioms nativeV626Assoc_pre_natural
#print axioms nativeV626Assoc_post_natural
#print axioms nativeV626Assoc_middle_natural
#print axioms SelectedV626Object
#print axioms SelectedV626Family
#print axioms selectedV626Id
#print axioms selectedV626Compose
#print axioms selectedV626Pre
#print axioms selectedV626Post
#print axioms selectedV626Assoc
#print axioms selectedV626Left
#print axioms selectedV626Right
#print axioms selectedV626Bicategory
#print axioms SelectedV626GlobalObject
#print axioms SelectedV626SiteObject
#print axioms selectedV626GlobalHom_eq
#print axioms selectedV626SiteHom_eq
#print axioms selectedV626Global_comp_project
#print axioms selectedV626Global_id_project
#print axioms selectedV626Global_assoc_project
#print axioms selectedV626Global_horizontal_factor
#print axioms selectedV626GlobalNoNOne

end
end KUOS.Architecture.QiC60SharedEdgeV626
