import KUOS.Architecture.QiC60SharedEdgeNativeBicategoricalCoherenceV6_22
import Mathlib.CategoryTheory.Pi.Basic

/-!
Qi v6.23 R1 candidate: genuine full incidence diagram of face-supported
families of the v6.22 native local categories. Each original flag keeps
its own boundary type. For s <= t, retain precisely the flag coordinates
whose face contains t. This is a restriction/product construction, not
an equivalence between different polygon-sector geometries.
Prove exact object and fixed-boundary morphism reconstruction from
incident face factors, and strict compatibility of the old receivers and
horizontal bifunctors with all original incidence arrows.
No geometric five-cell existence, unconditional old receiver
faithfulness, or general higher hyperdescent is asserted.
-/

namespace KUOS.Architecture.QiC60SharedEdgeV623
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV618
open KUOS.Architecture.QiC60SharedEdgeV622
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

abbrev SelectedV623Flag := Edge × (Bool × Bool)

theorem selectedV623Flag_card : Fintype.card SelectedV623Flag = 360 :=
  flag_card

theorem selectedV623Site_card : Fintype.card Site = 182 :=
  site_card

def selectedV623Face (q : SelectedV623Flag) : Polygon :=
  faceAt q.1 q.2.2

/-- A coordinate over s is a flag whose FACE contains s. It need not
contain s as its own selected endpoint or selected edge. -/
abbrev SelectedV623Over (s : Site) :=
  {q : SelectedV623Flag // s ≤ Site.face (selectedV623Face q)}

abbrev SelectedV623Faces (s : Site) := {p : Polygon // s ≤ Site.face p}

def selectedV623Include {s t : Site} (h : s ≤ t) :
    SelectedV623Over t → SelectedV623Over s :=
  fun q => ⟨q.val, le_trans h q.property⟩

theorem selectedV623Include_injective {s t : Site} (h : s ≤ t) :
    Function.Injective (selectedV623Include h) := by
  intro q r hqr
  exact Subtype.ext (congrArg (fun x : SelectedV623Over s => x.val) hqr)

theorem selectedV623Include_comp {s t u : Site} (h : s ≤ t) (k : t ≤ u) :
    selectedV623Include (le_trans h k) =
      selectedV623Include h ∘ selectedV623Include k := rfl

theorem selectedV623Flag_supported (q : SelectedV623Flag) :
    Site.edge q.1 ≤ Site.face (selectedV623Face q) :=
  flag_edge_face q.1 q.2.2

theorem selectedV623Flag_vertex_supported (q : SelectedV623Flag) :
    Site.vertex (flagVertex q.1 q.2.1) ≤ Site.face (selectedV623Face q) :=
  flag_vertex_face_incidence q.1 q.2.1 q.2.2

abbrev SelectedV623Local (q : SelectedV623Flag) (a b : Fin 9) :=
  NativeV622Obj (selectedV612Route q.1 q.2.1 q.2.2 a)
    (selectedV612Route q.1 q.2.1 q.2.2 b)

abbrev SelectedV623Fibre (s : Site) (a b : Fin 9) :=
  (q : SelectedV623Over s) → SelectedV623Local q.val a b

def selectedV623Restrict {s t : Site} (h : s ≤ t) (a b : Fin 9) :
    SelectedV623Fibre s a b ⥤ SelectedV623Fibre t a b where
  obj X q := X (selectedV623Include h q)
  map f q := f (selectedV623Include h q)
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV623Restrict_id (s : Site) (a b : Fin 9) :
    selectedV623Restrict (le_refl s) a b = 𝟭 (SelectedV623Fibre s a b) :=
  rfl

theorem selectedV623Restrict_comp {s t u : Site}
    (h : s ≤ t) (k : t ≤ u) (a b : Fin 9) :
    selectedV623Restrict h a b ⋙ selectedV623Restrict k a b =
      selectedV623Restrict (le_trans h k) a b := rfl

def selectedV623Diagram (a b : Fin 9) : Site ⥤ Cat where
  obj s := Cat.of (SelectedV623Fibre s a b)
  map f := (selectedV623Restrict (leOfHom f) a b).toCatHom
  map_id s := Cat.ext (selectedV623Restrict_id s a b)
  map_comp f g := Cat.ext ((selectedV623Restrict_comp (leOfHom f) (leOfHom g) a b).symm)

theorem selectedV623Diagram_flag (e : Edge) (i j : Bool) (a b : Fin 9) :
    (selectedV623Diagram a b).map (homOfLE (flag_vertex_edge e i)) ≫
      (selectedV623Diagram a b).map (homOfLE (flag_edge_face e j)) =
    (selectedV623Diagram a b).map (homOfLE (flag_vertex_face_incidence e i j)) := by
  rw [← Functor.map_comp]
  exact congrArg (selectedV623Diagram a b).map (Subsingleton.elim _ _)

/-- Exact gluing of object families over the incident faces, WITHOUT
identifying distinct flag coordinates of the same or different polygons. -/
def selectedV623FaceObjectEquiv (s : Site) (a b : Fin 9) :
    SelectedV623Fibre s a b ≃
      ((p : SelectedV623Faces s) → SelectedV623Fibre (Site.face p.val) a b) where
  toFun X p := (selectedV623Restrict p.property a b).obj X
  invFun X q := X ⟨selectedV623Face q.val, q.property⟩ ⟨q.val, le_rfl⟩
  left_inv X := by
    funext q
    rfl
  right_inv X := by
    funext p q
    rcases p with ⟨p, hp⟩
    rcases q with ⟨q, hq⟩
    change p = selectedV623Face q at hq
    subst p
    rfl

/-- Exact reconstruction at FIXED source and target families. -/
def selectedV623FaceHomEquiv {s : Site} {a b : Fin 9}
    (X Y : SelectedV623Fibre s a b) :
    (X ⟶ Y) ≃
      ((p : SelectedV623Faces s) →
        (selectedV623Restrict p.property a b).obj X ⟶
          (selectedV623Restrict p.property a b).obj Y) where
  toFun f p := (selectedV623Restrict p.property a b).map f
  invFun f q := f ⟨selectedV623Face q.val, q.property⟩ ⟨q.val, le_rfl⟩
  left_inv f := by
    funext q
    rfl
  right_inv f := by
    funext p q
    rcases p with ⟨p, hp⟩
    rcases q with ⟨q, hq⟩
    change p = selectedV623Face q at hq
    subst p
    rfl

theorem selectedV623Faces_jointly_faithful {s : Site} {a b : Fin 9}
    {X Y : SelectedV623Fibre s a b} (f g : X ⟶ Y)
    (h : ∀ p : SelectedV623Faces s,
      (selectedV623Restrict p.property a b).map f =
        (selectedV623Restrict p.property a b).map g) : f = g := by
  apply (selectedV623FaceHomEquiv X Y).injective
  exact funext h

theorem selectedV623Faces_comp {s : Site} {a b : Fin 9}
    {X Y Z : SelectedV623Fibre s a b} (f : X ⟶ Y) (g : Y ⟶ Z)
    (p : SelectedV623Faces s) :
    selectedV623FaceHomEquiv X Z (f ≫ g) p =
      selectedV623FaceHomEquiv X Y f p ≫ selectedV623FaceHomEquiv Y Z g p :=
  (selectedV623Restrict p.property a b).map_comp f g

/-- Pointwise old receiver, not an assertion of faithfulness of that
receiver. -/
def selectedV623OldReceiver (s : Site) (a b : Fin 9) :
    SelectedV618Space a b ⥤ SelectedV623Fibre s a b :=
  Functor.pi' (fun q => selectedV622OldFunctor q.val.1 q.val.2.1 q.val.2.2 a b)

theorem selectedV623OldReceiver_restrict {s t : Site} (h : s ≤ t) (a b : Fin 9) :
    selectedV623OldReceiver s a b ⋙ selectedV623Restrict h a b =
      selectedV623OldReceiver t a b := rfl

def selectedV623OldNatural (a b : Fin 9) :
    (Functor.const Site).obj (Cat.of (SelectedV618Space a b)) ⟶
      selectedV623Diagram a b where
  app s := (selectedV623OldReceiver s a b).toCatHom
  naturality {s t} f := by
    apply Cat.ext
    change 𝟭 (SelectedV618Space a b) ⋙ selectedV623OldReceiver t a b =
      selectedV623OldReceiver s a b ⋙ selectedV623Restrict (leOfHom f) a b
    exact (selectedV623OldReceiver_restrict (leOfHom f) a b).symm

def selectedV623LocalHorizontal (q : SelectedV623Flag) (a b c : Fin 9) :
    (SelectedV623Local q a b × SelectedV623Local q b c) ⥤
      SelectedV623Local q a c :=
  nativeV622Horizontal (selectedV612Route q.1 q.2.1 q.2.2 a)
    (selectedV612Route q.1 q.2.1 q.2.2 b) (selectedV612Route q.1 q.2.1 q.2.2 c)

def selectedV623Horizontal (s : Site) (a b c : Fin 9) :
    (SelectedV623Fibre s a b × SelectedV623Fibre s b c) ⥤ SelectedV623Fibre s a c where
  obj X q := (selectedV623LocalHorizontal q.val a b c).obj (X.1 q, X.2 q)
  map f q := (selectedV623LocalHorizontal q.val a b c).map (f.1 q, f.2 q)
  map_id X := by
    funext q
    exact (selectedV623LocalHorizontal q.val a b c).map_id (X.1 q, X.2 q)
  map_comp {X Y Z} f g := by
    funext q
    exact (selectedV623LocalHorizontal q.val a b c).map_comp
      (X := (X.1 q, X.2 q)) (Y := (Y.1 q, Y.2 q)) (Z := (Z.1 q, Z.2 q))
      (f.1 q, f.2 q) (g.1 q, g.2 q)

theorem selectedV623Horizontal_restrict {s t : Site} (h : s ≤ t) (a b c : Fin 9) :
    selectedV623Horizontal s a b c ⋙ selectedV623Restrict h a c =
      (selectedV623Restrict h a b).prod (selectedV623Restrict h b c) ⋙
        selectedV623Horizontal t a b c := rfl

/-- A coordinate cannot become a newly existing local morphism merely
because it appears in a product over a genuine site. -/
theorem selectedV623LocalObstruction {s : Site} {a b : Fin 9}
    (X Y : SelectedV623Fibre s a b) (q : SelectedV623Over s)
    (h : ¬ Nonempty (X q ⟶ Y q)) : ¬ Nonempty (X ⟶ Y) := by
  rintro ⟨f⟩
  exact h ⟨f q⟩

#print axioms SelectedV623Flag
#print axioms selectedV623Flag_card
#print axioms selectedV623Site_card
#print axioms selectedV623Face
#print axioms SelectedV623Over
#print axioms SelectedV623Faces
#print axioms selectedV623Include
#print axioms selectedV623Include_injective
#print axioms selectedV623Include_comp
#print axioms selectedV623Flag_supported
#print axioms selectedV623Flag_vertex_supported
#print axioms SelectedV623Local
#print axioms SelectedV623Fibre
#print axioms selectedV623Restrict
#print axioms selectedV623Restrict_id
#print axioms selectedV623Restrict_comp
#print axioms selectedV623Diagram
#print axioms selectedV623Diagram_flag
#print axioms selectedV623FaceObjectEquiv
#print axioms selectedV623FaceHomEquiv
#print axioms selectedV623Faces_jointly_faithful
#print axioms selectedV623Faces_comp
#print axioms selectedV623OldReceiver
#print axioms selectedV623OldReceiver_restrict
#print axioms selectedV623OldNatural
#print axioms selectedV623LocalHorizontal
#print axioms selectedV623Horizontal
#print axioms selectedV623Horizontal_restrict
#print axioms selectedV623LocalObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV623
