import KUOS.Architecture.QiC60SharedEdgeFaceSupportedIncidenceDiagramV6_23

/-!
Qi v6.24 R1 candidate, not Lean-tested.
Pointwise native associators and unitors on the v6.23 genuine
face-supported incidence diagram. All boundary types and all flag
coordinates remain distinct. Prove strict compatibility of components
with incidence restriction, and the pentagon and triangle in the
actual dependent product hom categories. This is not an assertion of
geometric five-cell existence, strictification, or higher hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV624
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

abbrev selectedV624Route (q : SelectedV623Flag) (a : Fin 9) :=
  selectedV612Route q.1 q.2.1 q.2.2 a

def selectedV624Identity (s : Site) (a : Fin 9) : SelectedV623Fibre s a a :=
  fun q => nativeV622Object (nativeV621Id (selectedV624Route q.val a))

abbrev selectedV624Compose {s : Site} {a b c : Fin 9}
    (X : SelectedV623Fibre s a b) (Y : SelectedV623Fibre s b c) :
    SelectedV623Fibre s a c :=
  (selectedV623Horizontal s a b c).obj (X, Y)

def selectedV624Pre {s : Site} {a b : Fin 9}
    (X : SelectedV623Fibre s a b) (c : Fin 9) :
    SelectedV623Fibre s b c ⥤ SelectedV623Fibre s a c :=
  Functor.pi (fun q : SelectedV623Over s =>
    nativeV622Pre (X q).term (selectedV624Route q.val c))

def selectedV624Post {s : Site} {b c : Fin 9}
    (a : Fin 9) (Y : SelectedV623Fibre s b c) :
    SelectedV623Fibre s a b ⥤ SelectedV623Fibre s a c :=
  Functor.pi (fun q : SelectedV623Over s =>
    nativeV622Post (selectedV624Route q.val a) (Y q).term)

def selectedV624AssocLeft (s : Site) (a b c d : Fin 9) :
    ((SelectedV623Fibre s a b × SelectedV623Fibre s b c) ×
      SelectedV623Fibre s c d) ⥤ SelectedV623Fibre s a d :=
  (selectedV623Horizontal s a b c).prod (𝟭 (SelectedV623Fibre s c d)) ⋙
    selectedV623Horizontal s a c d

def selectedV624AssocRight (s : Site) (a b c d : Fin 9) :
    ((SelectedV623Fibre s a b × SelectedV623Fibre s b c) ×
      SelectedV623Fibre s c d) ⥤ SelectedV623Fibre s a d :=
  CategoryTheory.prod.associator (SelectedV623Fibre s a b)
      (SelectedV623Fibre s b c) (SelectedV623Fibre s c d) ⋙
    (𝟭 (SelectedV623Fibre s a b)).prod (selectedV623Horizontal s b c d) ⋙
    selectedV623Horizontal s a b d

def selectedV624AssocAt {s : Site} {a b c d : Fin 9}
    (X : SelectedV623Fibre s a b) (Y : SelectedV623Fibre s b c)
    (Z : SelectedV623Fibre s c d) :
    selectedV624Compose (selectedV624Compose X Y) Z ≅
      selectedV624Compose X (selectedV624Compose Y Z) :=
  Pi.isoMk (C := fun q : SelectedV623Over s => SelectedV623Local q.val a d)
    (fun q => nativeV622IsoOf (.associator (X q).term (Y q).term (Z q).term))

def selectedV624LeftAt {s : Site} {a b : Fin 9}
    (X : SelectedV623Fibre s a b) :
    (selectedV624Pre (selectedV624Identity s a) b).obj X ≅ X :=
  Pi.isoMk (C := fun q : SelectedV623Over s => SelectedV623Local q.val a b)
    (fun q => nativeV622IsoOf (.leftUnit (X q).term))

def selectedV624RightAt {s : Site} {a b : Fin 9}
    (X : SelectedV623Fibre s a b) :
    (selectedV624Post a (selectedV624Identity s b)).obj X ≅ X :=
  Pi.isoMk (C := fun q : SelectedV623Over s => SelectedV623Local q.val a b)
    (fun q => nativeV622IsoOf (.rightUnit (X q).term))

def selectedV624AssocIso (s : Site) (a b c d : Fin 9) :
    selectedV624AssocLeft s a b c d ≅ selectedV624AssocRight s a b c d :=
  NatIso.ofComponents
    (fun X => selectedV624AssocAt X.1.1 X.1.2 X.2)
    (by
      intro X Y f
      funext q
      exact nativeV622Assoc_natural
        (f := (X.1.1 q).term) (f' := (Y.1.1 q).term)
        (g := (X.1.2 q).term) (g' := (Y.1.2 q).term)
        (h := (X.2 q).term) (h' := (Y.2 q).term)
        (f.1.1 q) (f.1.2 q) (f.2 q))

def selectedV624LeftIso (s : Site) (a b : Fin 9) :
    selectedV624Pre (selectedV624Identity s a) b ≅
      𝟭 (SelectedV623Fibre s a b) :=
  NatIso.ofComponents (fun X => selectedV624LeftAt X)
    (by
      intro X Y f
      funext q
      exact nativeV622Left_natural (f := (X q).term) (g := (Y q).term) (f q))

def selectedV624RightIso (s : Site) (a b : Fin 9) :
    selectedV624Post a (selectedV624Identity s b) ≅
      𝟭 (SelectedV623Fibre s a b) :=
  NatIso.ofComponents (fun X => selectedV624RightAt X)
    (by
      intro X Y f
      funext q
      exact nativeV622Right_natural (f := (X q).term) (g := (Y q).term) (f q))

theorem selectedV624Identity_restrict {s t : Site} (h : s ≤ t) (a : Fin 9) :
    (selectedV623Restrict h a a).obj (selectedV624Identity s a) =
      selectedV624Identity t a := rfl

theorem selectedV624Pre_restrict {s t : Site} (h : s ≤ t) {a b : Fin 9}
    (X : SelectedV623Fibre s a b) (c : Fin 9) :
    selectedV624Pre X c ⋙ selectedV623Restrict h a c =
      selectedV623Restrict h b c ⋙
        selectedV624Pre ((selectedV623Restrict h a b).obj X) c := rfl

theorem selectedV624Post_restrict {s t : Site} (h : s ≤ t) {b c : Fin 9}
    (a : Fin 9) (Y : SelectedV623Fibre s b c) :
    selectedV624Post a Y ⋙ selectedV623Restrict h a c =
      selectedV623Restrict h a b ⋙
        selectedV624Post a ((selectedV623Restrict h b c).obj Y) := rfl

theorem selectedV624Assoc_restrict {s t : Site} (h : s ≤ t) {a b c d : Fin 9}
    (X : SelectedV623Fibre s a b) (Y : SelectedV623Fibre s b c)
    (Z : SelectedV623Fibre s c d) :
    (selectedV623Restrict h a d).mapIso (selectedV624AssocAt X Y Z) =
      selectedV624AssocAt ((selectedV623Restrict h a b).obj X)
        ((selectedV623Restrict h b c).obj Y)
        ((selectedV623Restrict h c d).obj Z) := rfl

theorem selectedV624Left_restrict {s t : Site} (h : s ≤ t) {a b : Fin 9}
    (X : SelectedV623Fibre s a b) :
    (selectedV623Restrict h a b).mapIso (selectedV624LeftAt X) =
      selectedV624LeftAt ((selectedV623Restrict h a b).obj X) := rfl

theorem selectedV624Right_restrict {s t : Site} (h : s ≤ t) {a b : Fin 9}
    (X : SelectedV623Fibre s a b) :
    (selectedV623Restrict h a b).mapIso (selectedV624RightAt X) =
      selectedV624RightAt ((selectedV623Restrict h a b).obj X) := rfl

/-- Coherence is an equality of actual quotient morphisms at every site. -/
theorem selectedV624Pentagon {s : Site} {a b c d e : Fin 9}
    (W : SelectedV623Fibre s a b) (X : SelectedV623Fibre s b c)
    (Y : SelectedV623Fibre s c d) (Z : SelectedV623Fibre s d e) :
    (selectedV624AssocAt (selectedV624Compose W X) Y Z).hom ≫
      (selectedV624AssocAt W X (selectedV624Compose Y Z)).hom =
    ((selectedV624Post a Z).map (selectedV624AssocAt W X Y).hom ≫
      (selectedV624AssocAt W (selectedV624Compose X Y) Z).hom) ≫
        (selectedV624Pre W e).map (selectedV624AssocAt X Y Z).hom := by
  funext q
  exact nativeV622Pentagon (W q).term (X q).term (Y q).term (Z q).term

theorem selectedV624Triangle {s : Site} {a b c : Fin 9}
    (X : SelectedV623Fibre s a b) (Y : SelectedV623Fibre s b c) :
    (selectedV624AssocAt X (selectedV624Identity s b) Y).hom ≫
      (selectedV624Pre X c).map (selectedV624LeftAt Y).hom =
        (selectedV624Post a Y).map (selectedV624RightAt X).hom := by
  funext q
  exact nativeV622Triangle (X q).term (Y q).term

/-- Exact facewise reconstruction reflects the coherence equations,
without identifying different flag coordinates. -/
theorem selectedV624Coherence_reflect {s : Site} {a b : Fin 9}
    {X Y : SelectedV623Fibre s a b} (f g : X ⟶ Y) :
    f = g ↔ ∀ p : SelectedV623Faces s,
      (selectedV623Restrict p.property a b).map f =
        (selectedV623Restrict p.property a b).map g := by
  constructor
  · intro h
    subst g
    intro p
    rfl
  · exact selectedV623Faces_jointly_faithful f g

/-- In particular, the native nontrivial naturality-count obstruction
is not erased by passing to an entire site. -/
theorem selectedV624NoNOne {s : Site} {a : Fin 9}
    (X : SelectedV623Fibre s a a) (q : SelectedV623Over s)
    (h : nativeK5NaturalityCount (X q).term.p94cGroupWord = 1) :
    ¬ Nonempty (X ⟶ selectedV624Identity s a) := by
  apply selectedV623LocalObstruction X (selectedV624Identity s a) q
  exact nativeV622NoNOne (X q).term h

#print axioms selectedV624Route
#print axioms selectedV624Identity
#print axioms selectedV624Compose
#print axioms selectedV624Pre
#print axioms selectedV624Post
#print axioms selectedV624AssocLeft
#print axioms selectedV624AssocRight
#print axioms selectedV624AssocAt
#print axioms selectedV624LeftAt
#print axioms selectedV624RightAt
#print axioms selectedV624AssocIso
#print axioms selectedV624LeftIso
#print axioms selectedV624RightIso
#print axioms selectedV624Identity_restrict
#print axioms selectedV624Pre_restrict
#print axioms selectedV624Post_restrict
#print axioms selectedV624Assoc_restrict
#print axioms selectedV624Left_restrict
#print axioms selectedV624Right_restrict
#print axioms selectedV624Pentagon
#print axioms selectedV624Triangle
#print axioms selectedV624Coherence_reflect
#print axioms selectedV624NoNOne

end
end KUOS.Architecture.QiC60SharedEdgeV624
