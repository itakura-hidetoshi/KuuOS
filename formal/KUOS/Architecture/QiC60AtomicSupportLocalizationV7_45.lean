import KUOS.Architecture.QiC60BinaryEntranceDecompositionV7_44

/-! Atomic support localization along actual finite paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV745
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

def selectedV745Atom {C : Type} [Category.{0} C] {X Y : C}
    (f : X ⟶ Y) : Prop :=
  ¬ IsIso f ∧ ∀ (Z : C) (u : X ⟶ Z) (v : Z ⟶ Y),
    u ≫ v = f → IsIso u ∨ IsIso v

section Product
variable {C E : Type} [Category.{0} C] [Category.{0} E]
variable {X X' : C} {Y Y' : E}
variable (f : X ⟶ X') (g : Y ⟶ Y')

theorem selectedV745ProductSplit
    (h : selectedV745Atom (C := C × E) (X := (X,Y)) (Y := (X',Y'))
      (CategoryTheory.Prod.mkHom (C := C) (D := E) f g)) :
    IsIso f ∨ IsIso g := by
  let u : (X,Y) ⟶ (X',Y) := (f,𝟙 Y)
  let v : (X',Y) ⟶ (X',Y') := (𝟙 X',g)
  have eq : u ≫ v = (f,g) := by
    exact _root_.Prod.ext (Category.comp_id f) (Category.id_comp g)
  rcases h.2 (X',Y) u v eq with hu | hv
  · exact Or.inl ((selectedV699Product f (𝟙 Y)).mp hu).1
  · exact Or.inr ((selectedV699Product (𝟙 X') g).mp hv).2

theorem selectedV745ProductLeft
    (h : selectedV745Atom (C := C × E) (X := (X,Y)) (Y := (X',Y'))
      (CategoryTheory.Prod.mkHom (C := C) (D := E) f g))
    (hf : ¬ IsIso f) : selectedV745Atom f := by
  refine ⟨hf,?_⟩
  intro Z u v huv
  let a : (X,Y) ⟶ (Z,Y) := (u,𝟙 Y)
  let b : (Z,Y) ⟶ (X',Y') := (v,g)
  have eq : a ≫ b = (f,g) := by
    exact _root_.Prod.ext huv (Category.id_comp g)
  rcases h.2 (Z,Y) a b eq with ha | hb
  · exact Or.inl ((selectedV699Product u (𝟙 Y)).mp ha).1
  · exact Or.inr ((selectedV699Product v g).mp hb).1

theorem selectedV745ProductRight
    (h : selectedV745Atom (C := C × E) (X := (X,Y)) (Y := (X',Y'))
      (CategoryTheory.Prod.mkHom (C := C) (D := E) f g))
    (hg : ¬ IsIso g) : selectedV745Atom g := by
  refine ⟨hg,?_⟩
  intro Z u v huv
  let a : (X,Y) ⟶ (X,Z) := (𝟙 X,u)
  let b : (X,Z) ⟶ (X',Y') := (f,v)
  have eq : a ≫ b = (f,g) := by
    exact _root_.Prod.ext (Category.id_comp f) huv
  rcases h.2 (X,Z) a b eq with ha | hb
  · exact Or.inl ((selectedV699Product (𝟙 X) u).mp ha).2
  · exact Or.inr ((selectedV699Product f v).mp hb).2

theorem selectedV745Product
    (h : selectedV745Atom (C := C × E) (X := (X,Y)) (Y := (X',Y'))
      (CategoryTheory.Prod.mkHom (C := C) (D := E) f g)) :
    (selectedV745Atom f ∧ IsIso g) ∨ (IsIso f ∧ selectedV745Atom g) := by
  rcases selectedV745ProductSplit f g h with hf | hg
  · exact Or.inr ⟨hf, selectedV745ProductRight f g h
      (fun hg => h.1 ((selectedV699Product f g).mpr ⟨hf,hg⟩))⟩
  · exact Or.inl ⟨selectedV745ProductLeft f g h
      (fun hf => h.1 ((selectedV699Product f g).mpr ⟨hf,hg⟩)), hg⟩
end Product

section Fibre
variable {S : Type} [Quiver.{0} S] (H : S → S → Cat.{0,0})
variable {A B : S}

theorem selectedV745Fibre (p : Quiver.Path A B)
    {x y : selectedV688Fibre H p} (f : x ⟶ y)
    (h : selectedV745Atom (selectedV689FibreMap H p f)) :
    selectedV745Atom f := by
  let J := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) p
  refine ⟨fun hf => h.1 ((selectedV699Fibre H p f).mpr hf),?_⟩
  intro z u v huv
  have eq : J.map u ≫ J.map v = J.map f := by
    rw [← J.map_comp, huv]
  rcases h.2 (J.obj z) (J.map u) (J.map v) eq with hu | hv
  · exact Or.inl ((selectedV699Fibre H p u).mp hu)
  · exact Or.inr ((selectedV699Fibre H p v).mp hv)
end Fibre

section Flags
variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {X Y : SelectedV685Global A B}

theorem selectedV745FlagUnique (u : X ⟶ Y) (h : selectedV745Atom u) :
    ∃! q : SelectedV623Flag, ¬ IsIso (u q) := by
  classical
  have ex : ∃ q : SelectedV623Flag, ¬ IsIso (u q) := by
    by_contra hn
    apply h.1
    apply (selectedV699Global u).mpr
    intro q e
    apply (selectedV699Local (u q)).mp _ e
    by_contra hq
    exact hn ⟨q,hq⟩
  obtain ⟨q,hq⟩ := ex
  refine ⟨q,hq,?_⟩
  intro t ht
  rcases selectedV744Flag u h q with hi | ho
  · exact (hq hi).elim
  · by_contra hne
    exact ht (ho t hne)
end Flags

section Paths
variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
local notation "H₂" => selectedV688GlobalH

/-- Index zero is the last occurrence, not an edge label. -/
def selectedV745Support {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y : selectedV688Fibre H₂ p} → (x ⟶ y) → Nat → SelectedV623Flag → Prop
  | _, .nil, _, _, _, _, _ => False
  | _, .cons _ _, _, _, f, 0, q => ¬ IsIso (f.2 q)
  | _, .cons p _, _, _, f, n+1, q => selectedV745Support p f.1 n q

def selectedV745Part {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y : selectedV688Fibre H₂ p} → (x ⟶ y) → Nat → SelectedV623Flag → Edge → Nat
  | _, .nil, _, _, _, _, _, _ => 0
  | _, .cons _ _, _, _, f, 0, q, e => selectedV685ComponentWeight (f.2 q) e
  | _, .cons p _, _, _, f, n+1, q, e => selectedV745Part p f.1 n q e

theorem selectedV745SupportWeight (p : Quiver.Path A B)
    (x y : selectedV688Fibre H₂ p) (f : x ⟶ y) (n : Nat) (q : SelectedV623Flag) :
    selectedV745Support p f n q ↔ ∃ e : Edge, 0 < selectedV745Part p f n q e := by
  induction p generalizing n with
  | nil => simp [selectedV745Support, selectedV745Part]
  | cons p d ih =>
    cases n with
    | zero =>
      change ¬ IsIso (f.2 q) ↔ ∃ e : Edge, 0 < selectedV685ComponentWeight (f.2 q) e
      classical
      constructor
      · intro hn
        by_contra hz
        apply hn
        apply (selectedV699Local (f.2 q)).mpr
        intro e
        by_contra he
        exact hz ⟨e, Nat.pos_of_ne_zero he⟩
      · rintro ⟨e,he⟩ hi
        exact (Nat.ne_of_gt he) ((selectedV699Local (f.2 q)).mp hi e)
    | succ n => exact ih x.1 y.1 f.1 n

theorem selectedV745SupportBound (p : Quiver.Path A B)
    (x y : selectedV688Fibre H₂ p) (f : x ⟶ y) (n : Nat) (q : SelectedV623Flag)
    (h : selectedV745Support p f n q) : n < p.length := by
  induction p generalizing n with
  | nil => exact h.elim
  | cons p d ih =>
    rw [Quiver.Path.length_cons]
    cases n with
    | zero => exact Nat.zero_lt_succ _
    | succ n => exact Nat.succ_lt_succ (ih x.1 y.1 f.1 n h)

theorem selectedV745IsoNoSupport (p : Quiver.Path A B)
    (x y : selectedV688Fibre H₂ p) (f : x ⟶ y) (h : IsIso f) :
    ∀ n q, ¬ selectedV745Support p f n q := by
  induction p with
  | nil => intro n q hs; exact hs
  | cons p d ih =>
    have hfg := (selectedV699Product f.1 f.2).mp h
    intro n q hs
    cases n with
    | zero =>
      exact hs ((selectedV699Local (f.2 q)).mpr
        (fun e => (selectedV699Global f.2).mp hfg.2 q e))
    | succ n => exact ih x.1 y.1 f.1 hfg.1 n q hs

theorem selectedV745PathUnique (p : Quiver.Path A B)
    (x y : selectedV688Fibre H₂ p) (f : x ⟶ y)
    (h : selectedV745Atom f) :
    ∃ n q, selectedV745Support p f n q ∧
      ∀ m t, selectedV745Support p f m t → m = n ∧ t = q := by
  induction p with
  | nil =>
    exact (h.1 ((selectedV699Factors H₂ Quiver.Path.nil x y f).mpr trivial)).elim
  | cons p d ih =>
    rcases selectedV745Product f.1 f.2 h with ⟨hf,hg⟩ | ⟨hf,hg⟩
    · obtain ⟨n,q,hs,hu⟩ := ih x.1 y.1 f.1 hf
      refine ⟨n+1,q,hs,?_⟩
      intro m t ht
      cases m with
      | zero =>
        exact (ht ((selectedV699Local (f.2 t)).mpr
          (fun e => (selectedV699Global f.2).mp hg t e))).elim
      | succ m =>
        obtain ⟨hm,hq⟩ := hu m t ht
        exact ⟨congrArg Nat.succ hm,hq⟩
    · obtain ⟨q,hq,hu⟩ := selectedV745FlagUnique f.2 hg
      refine ⟨0,q,hq,?_⟩
      intro m t ht
      cases m with
      | zero => exact ⟨rfl,hu t ht⟩
      | succ m => exact (selectedV745IsoNoSupport p x.1 y.1 f.1 hf m t ht).elim

theorem selectedV745Unique (p : Quiver.Path A B)
    (x y : selectedV688Fibre H₂ p) (f : x ⟶ y)
    (h : selectedV745Atom f) :
    ∃! k : Nat × SelectedV623Flag, selectedV745Support p f k.1 k.2 := by
  obtain ⟨n,q,hs,hu⟩ := selectedV745PathUnique p x y f h
  refine ⟨(n,q),hs,?_⟩
  intro k hk
  obtain ⟨hn,hq⟩ := hu k.1 k.2 hk
  exact _root_.Prod.ext hn hq

theorem selectedV745Entrance (D : SelectedV721Object A B)
    (p : Quiver.Path A B) {x y : selectedV688Fibre H₂ p} (f : x ⟶ y)
    (r : (selectedV722Comparison A B).obj (⟨p,y⟩ : SelectedV688Space H₂ A B) ⟶ D)
    (h : selectedV743Atom A B D
      (CostructuredArrow.homMk' (CostructuredArrow.mk r) (selectedV689FibreMap H₂ p f))) :
    ∃! k : Nat × SelectedV623Flag, selectedV745Support p f k.1 k.2 := by
  apply selectedV745Unique p x y f
  apply selectedV745Fibre H₂ p f
  exact selectedV744Underlying (selectedV722Comparison A B) D _ h

theorem selectedV745EntranceShape (D : SelectedV721Object A B)
    {X Y : CostructuredArrow (selectedV722Comparison A B) D} (f : X ⟶ Y) :
    X.left.1 = Y.left.1 :=
  selectedV688ShapeHom H₂ f.left
end Paths

#print axioms selectedV745Atom
#print axioms selectedV745ProductSplit
#print axioms selectedV745ProductLeft
#print axioms selectedV745ProductRight
#print axioms selectedV745Product
#print axioms selectedV745Fibre
#print axioms selectedV745FlagUnique
#print axioms selectedV745Support
#print axioms selectedV745Part
#print axioms selectedV745SupportWeight
#print axioms selectedV745SupportBound
#print axioms selectedV745IsoNoSupport
#print axioms selectedV745PathUnique
#print axioms selectedV745Unique
#print axioms selectedV745Entrance
#print axioms selectedV745EntranceShape
end
end KUOS.Architecture.QiC60SharedEdgeV745
