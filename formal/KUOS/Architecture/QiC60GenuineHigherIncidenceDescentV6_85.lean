import KUOS.Architecture.QiC60StrictKuuHigherInvertibilityClassificationV6_79
import Mathlib.CategoryTheory.Limits.IsLimit

/-!
Research material, not yet submitted through the proposition-bound gate.
Actual v6.71 witness objects, compatible v6.75 higher arrows, and
face-supported incidence restriction. No additional replacement law.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV685
open CategoryTheory
open CategoryTheory.Limits
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b}

abbrev SelectedV685Raw (F G : SelectedV665Receiver a b)
    (q : SelectedV623Flag) :=
  (e : Edge) → NativeV621Four
    (F.obj (selectedV664Project.obj e) q).term
    (G.obj (selectedV664Project.obj e) q).term

abbrev SelectedV685Squares (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) (q : SelectedV623Flag)
    (r : SelectedV685Raw F G q) :=
  (g : SelectedV658Generator) → NativeV621Five
    (.trans (A.step g q) (r g.2.1))
    (.trans (r g.1) (B.step g q))

/-- A local object retains every actual raw component and every
chosen Type-valued naturality witness, not merely its class. -/
structure SelectedV685Local (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) (q : SelectedV623Flag) where
  raw : SelectedV685Raw F G q
  squares : SelectedV685Squares A B q raw

variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {q : SelectedV623Flag}

abbrev SelectedV685At (F G : SelectedV665Receiver a b)
    (q : SelectedV623Flag) (e : Edge) :=
  SelectedV675Space
    (F.obj (selectedV664Project.obj e) q).term
    (G.obj (selectedV664Project.obj e) q).term

def selectedV685Object (W : SelectedV685Local A B q) (e : Edge) :
    SelectedV685At F G q e :=
  (selectedV675Project _ _).obj ⟨W.raw e⟩

def selectedV685Incoming (A : SelectedV671Steps F)
    (G : SelectedV665Receiver a b) (g : SelectedV658Generator)
    (q : SelectedV623Flag) :
    SelectedV685At F G q g.2.1 ⥤
      SelectedV675Space
        (F.obj (selectedV664Project.obj g.1) q).term
        (G.obj (selectedV664Project.obj g.2.1) q).term :=
  selectedV675Right (A.step g q) _

def selectedV685Outgoing (F : SelectedV665Receiver a b)
    (B : SelectedV671Steps G) (g : SelectedV658Generator)
    (q : SelectedV623Flag) :
    SelectedV685At F G q g.1 ⥤
      SelectedV675Space
        (F.obj (selectedV664Project.obj g.1) q).term
        (G.obj (selectedV664Project.obj g.2.1) q).term :=
  selectedV675Left _ _ (B.step g q)

def selectedV685Square (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) :
    (selectedV685Incoming A G g q).obj (selectedV685Object W g.2.1) ⟶
      (selectedV685Outgoing F B g q).obj (selectedV685Object W g.1) :=
  selectedV675Step (W.squares g)

/-- Compatibility uses actual higher quotient arrows, with the two
original naturality squares as its upper and lower boundaries. -/
structure SelectedV685Hom (W V : SelectedV685Local A B q) where
  app : (e : Edge) → selectedV685Object W e ⟶ selectedV685Object V e
  comm : ∀ g : SelectedV658Generator,
    selectedV685Square W g ≫
        (selectedV685Outgoing F B g q).map (app g.1) =
      (selectedV685Incoming A G g q).map (app g.2.1) ≫
        selectedV685Square V g

theorem selectedV685Hom_ext {W V : SelectedV685Local A B q}
    {u v : SelectedV685Hom W V} (h : ∀ e : Edge, u.app e = v.app e) :
    u = v := by
  cases u with
  | mk u hu =>
    cases v with
    | mk v hv =>
      change ∀ e : Edge, u e = v e at h
      have hh : u = v := funext h
      subst v
      rfl

def selectedV685Id (W : SelectedV685Local A B q) : SelectedV685Hom W W where
  app e := 𝟙 (selectedV685Object W e)
  comm g := by
    calc
      _ = selectedV685Square W g ≫ 𝟙 _ :=
        congrArg (fun k => selectedV685Square W g ≫ k)
          ((selectedV685Outgoing F B g q).map_id (selectedV685Object W g.1))
      _ = selectedV685Square W g := Category.comp_id _
      _ = 𝟙 _ ≫ selectedV685Square W g := (Category.id_comp _).symm
      _ = _ := congrArg (fun k => k ≫ selectedV685Square W g)
        ((selectedV685Incoming A G g q).map_id (selectedV685Object W g.2.1)).symm

def selectedV685Comp {W V U : SelectedV685Local A B q}
    (u : SelectedV685Hom W V) (v : SelectedV685Hom V U) :
    SelectedV685Hom W U where
  app e := u.app e ≫ v.app e
  comm g := by
    let L := selectedV685Incoming A G g q
    let R := selectedV685Outgoing F B g q
    change selectedV685Square W g ≫ R.map (u.app g.1 ≫ v.app g.1) =
      L.map (u.app g.2.1 ≫ v.app g.2.1) ≫ selectedV685Square U g
    simp only [Functor.map_comp]
    calc
      _ = (selectedV685Square W g ≫ R.map (u.app g.1)) ≫
          R.map (v.app g.1) := (Category.assoc _ _ _).symm
      _ = (L.map (u.app g.2.1) ≫ selectedV685Square V g) ≫
          R.map (v.app g.1) :=
        congrArg (fun k => k ≫ R.map (v.app g.1)) (u.comm g)
      _ = L.map (u.app g.2.1) ≫
          (selectedV685Square V g ≫ R.map (v.app g.1)) :=
        Category.assoc _ _ _
      _ = L.map (u.app g.2.1) ≫
          (L.map (v.app g.2.1) ≫ selectedV685Square U g) :=
        congrArg (fun k => L.map (u.app g.2.1) ≫ k) (v.comm g)
      _ = _ := (Category.assoc _ _ _).symm

/-- The category is constructed intrinsically, not transported from
the lower comparison category which forgets square witnesses. -/
instance selectedV685Category : Category (SelectedV685Local A B q) where
  Hom := SelectedV685Hom
  id := selectedV685Id
  comp := selectedV685Comp
  id_comp := by
    intro W V u
    apply selectedV685Hom_ext
    intro e
    exact Category.id_comp _
  comp_id := by
    intro W V u
    apply selectedV685Hom_ext
    intro e
    exact Category.comp_id _
  assoc := by
    intro W V U T u v w
    apply selectedV685Hom_ext
    intro e
    exact Category.assoc _ _ _

def selectedV685Eval (e : Edge) :
    SelectedV685Local A B q ⥤ SelectedV685At F G q e where
  obj W := selectedV685Object W e
  map u := u.app e
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Preserve the original common physical site when reversing a generator. -/
def selectedV685Reverse (g : SelectedV658Generator) : SelectedV658Generator :=
  ⟨g.2.1, g.1, ⟨g.2.2.distinct.symm, g.2.2.common,
    g.2.2.second, g.2.2.first⟩⟩

theorem selectedV685Reverse_reverse (g : SelectedV658Generator) :
    selectedV685Reverse (selectedV685Reverse g) = g := by
  rcases g with ⟨e, f, w⟩
  cases w
  rfl

def selectedV685ComponentWeight {W V : SelectedV685Local A B q}
    (u : W ⟶ V) (e : Edge) : Nat :=
  selectedV677Weight _ _ (u.app e)

def selectedV685SquareWeight (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) : Nat :=
  selectedV676Weight (W.squares g)

/-- No new weight: apply the retained v6.77 observer to the
actual compatibility square. -/
theorem selectedV685Balance {W V : SelectedV685Local A B q}
    (u : W ⟶ V) (g : SelectedV658Generator) :
    selectedV685SquareWeight W g + selectedV685ComponentWeight u g.1 =
      selectedV685ComponentWeight u g.2.1 + selectedV685SquareWeight V g := by
  have h := congrArg (fun k => selectedV677Weight _ _ k) (u.comm g)
  simp only [selectedV685Square, selectedV685Incoming, selectedV685Outgoing,
    selectedV677WeightComp, selectedV677LeftWeight, selectedV677RightWeight] at h
  exact (congrArg (fun n => n + selectedV685ComponentWeight u g.1)
    (selectedV677WeightStep (W.squares g))).symm.trans
    (h.trans (congrArg (fun n => selectedV685ComponentWeight u g.2.1 + n)
      (selectedV677WeightStep (V.squares g))))

/-- Insert actual forward/reverse/forward evidence, not a unit
equation and not a new six-dimensional filler. -/
def selectedV685Thicken (W : SelectedV685Local A B q) :
    SelectedV685Local A B q where
  raw := W.raw
  squares g := .trans (W.squares g) (.trans (.symm (W.squares g)) (W.squares g))

theorem selectedV685Thicken_weight (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) :
    selectedV685SquareWeight (selectedV685Thicken W) g =
      selectedV685SquareWeight W g + (1 + selectedV685SquareWeight W g) := by
  rfl

theorem selectedV685Thicken_square_ne (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) :
    selectedV685Square W g ≠ selectedV685Square (selectedV685Thicken W) g := by
  intro h
  have k := selectedV676WeightSound _ _ h
  change selectedV685SquareWeight W g =
    selectedV685SquareWeight (selectedV685Thicken W) g at k
  rw [selectedV685Thicken_weight] at k
  omega

/-- Two actual oppositely oriented physical generators give a
two-edge cycle. The compatibility weights cannot both increase
around it. Nonexistence concerns actual compatible higher arrows. -/
theorem selectedV685NoThickeningHom (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) :
    ¬ Nonempty (W ⟶ selectedV685Thicken W) := by
  rintro ⟨u⟩
  have h := selectedV685Balance u g
  have k := selectedV685Balance u (selectedV685Reverse g)
  rw [selectedV685Thicken_weight] at h k
  change selectedV685SquareWeight W (selectedV685Reverse g) +
      selectedV685ComponentWeight u g.2.1 =
    selectedV685ComponentWeight u g.1 +
      (selectedV685SquareWeight W (selectedV685Reverse g) +
        (1 + selectedV685SquareWeight W (selectedV685Reverse g))) at k
  omega

theorem selectedV685NoThinningHom (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) :
    ¬ Nonempty (selectedV685Thicken W ⟶ W) := by
  rintro ⟨u⟩
  have h := selectedV685Balance u g
  have k := selectedV685Balance u (selectedV685Reverse g)
  rw [selectedV685Thicken_weight] at h k
  change selectedV685SquareWeight W (selectedV685Reverse g) +
      (1 + selectedV685SquareWeight W (selectedV685Reverse g)) +
      selectedV685ComponentWeight u g.2.1 =
    selectedV685ComponentWeight u g.1 +
      selectedV685SquareWeight W (selectedV685Reverse g) at k
  omega

/-- Exact original witness data are recovered by currying the flag,
including every square as a Type-valued term. -/
abbrev SelectedV685Global (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) :=
  (q : SelectedV623Flag) → SelectedV685Local A B q

def selectedV685WitnessEquiv (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) :
    SelectedV671Witnessed A B ≃ SelectedV685Global A B where
  toFun W q := ⟨fun e => W.raw e q, fun g => W.squares g q⟩
  invFun X := ⟨fun e q => (X q).raw e, fun g q => (X q).squares g⟩
  left_inv W := by cases W; rfl
  right_inv X := by
    funext q
    change (⟨(X q).raw, (X q).squares⟩ : SelectedV685Local A B q) = X q
    rfl

abbrev SelectedV685Fibre (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) (s : Site) :=
  (q : SelectedV623Over s) → SelectedV685Local A B q.val

def selectedV685Restrict (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) {s t : Site} (h : s ≤ t) :
    SelectedV685Fibre A B s ⥤ SelectedV685Fibre A B t where
  obj X q := X (selectedV623Include h q)
  map f q := f (selectedV623Include h q)
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV685Diagram (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) : Site ⥤ Cat where
  obj s := Cat.of (SelectedV685Fibre A B s)
  map f := (selectedV685Restrict A B (leOfHom f)).toCatHom
  map_id _ := Cat.ext rfl
  map_comp _ _ := Cat.ext rfl

def selectedV685Project (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) (s : Site) :
    SelectedV685Global A B ⥤ SelectedV685Fibre A B s where
  obj X q := X q.val
  map f q := f q.val
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV685FaceEval (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) (q : SelectedV623Flag) :
    SelectedV685Fibre A B (Site.face (selectedV623Face q)) ⥤
      SelectedV685Local A B q :=
  Pi.eval (fun r : SelectedV623Over (Site.face (selectedV623Face q)) =>
    SelectedV685Local A B r.val) ⟨q, le_rfl⟩

def selectedV685Cone (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) : Cone (selectedV685Diagram A B) where
  pt := Cat.of (SelectedV685Global A B)
  π :=
    { app s := (selectedV685Project A B s).toCatHom
      naturality {_ _} _ := Cat.ext rfl }

def selectedV685LiftFunctor (T : Cone (selectedV685Diagram A B)) :
    T.pt ⥤ SelectedV685Global A B :=
  Functor.pi' (fun q : SelectedV623Flag =>
    (T.π.app (Site.face (selectedV623Face q))).toFunctor ⋙
      selectedV685FaceEval A B q)

def selectedV685Lift (T : Cone (selectedV685Diagram A B)) :
    T.pt ⟶ (selectedV685Cone A B).pt :=
  (selectedV685LiftFunctor T).toCatHom

theorem selectedV685Lift_fac (T : Cone (selectedV685Diagram A B))
    (s : Site) :
    selectedV685Lift T ≫ (selectedV685Cone A B).π.app s = T.π.app s := by
  apply Cat.ext
  change selectedV685LiftFunctor T ⋙ selectedV685Project A B s =
    (T.π.app s).toFunctor
  apply Functor.pi_ext
  intro q
  have H := T.w (homOfLE q.property)
  have H' := congrArg
    (fun C : T.pt ⟶ (selectedV685Diagram A B).obj
        (Site.face (selectedV623Face q.val)) =>
      C.toFunctor ⋙ selectedV685FaceEval A B q.val) H
  exact H'.symm

theorem selectedV685Lift_uniq (T : Cone (selectedV685Diagram A B))
    (m : T.pt ⟶ (selectedV685Cone A B).pt)
    (h : ∀ s : Site, m ≫ (selectedV685Cone A B).π.app s = T.π.app s) :
    m = selectedV685Lift T := by
  apply Cat.ext
  change m.toFunctor = selectedV685LiftFunctor T
  apply Functor.pi_ext
  intro q
  exact congrArg
    (fun C : T.pt ⟶ (selectedV685Diagram A B).obj
        (Site.face (selectedV623Face q)) =>
      C.toFunctor ⋙ selectedV685FaceEval A B q)
    (h (Site.face (selectedV623Face q)))

/-- Ordinary Cat limit for the actual face-supported incidence diagram.
No weak source-graph descent or hypercover claim. -/
def selectedV685IsLimit (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) : IsLimit (selectedV685Cone A B) where
  lift := selectedV685Lift
  fac := selectedV685Lift_fac
  uniq := selectedV685Lift_uniq

def selectedV685GlobalThicken (X : SelectedV685Global A B) :
    SelectedV685Global A B :=
  fun q => selectedV685Thicken (X q)

theorem selectedV685GlobalNoThickeningHom (X : SelectedV685Global A B)
    (q : SelectedV623Flag) (g : SelectedV658Generator) :
    ¬ Nonempty (X ⟶ selectedV685GlobalThicken X) := by
  rintro ⟨u⟩
  exact selectedV685NoThickeningHom (X q) g ⟨u q⟩

theorem selectedV685GlobalNoThinningHom (X : SelectedV685Global A B)
    (q : SelectedV623Flag) (g : SelectedV658Generator) :
    ¬ Nonempty (selectedV685GlobalThicken X ⟶ X) := by
  rintro ⟨u⟩
  exact selectedV685NoThinningHom (X q) g ⟨u q⟩

/-!
Append-only supplement to the 393-line v6.85 material, not a standalone
candidate. Insert inside the existing namespace and noncomputable section
after selectedV685GlobalNoThinningHom. Use the existing v6.21 unit rules,
actual v6.58 generator and v6.23 flag counts. No new relation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/

/-- At any actual receiver, identity raw Four components have explicit
naturalities from the existing vRight and vLeft Five constructors.
No assumption that an arbitrary heterogeneous witness fibre is inhabited. -/
def selectedV685SelfWitness (A : SelectedV671Steps F)
    (q : SelectedV623Flag) : SelectedV685Local A A q where
  raw e := .ident (F.obj (selectedV664Project.obj e) q).term
  squares g := .trans (.vRight (A.step g q))
    (.symm (.vLeft (A.step g q)))

def selectedV685SelfGlobal (A : SelectedV671Steps F) :
    SelectedV685Global A A :=
  fun q => selectedV685SelfWitness A q

theorem selectedV685SelfSquareWeight (A : SelectedV671Steps F)
    (q : SelectedV623Flag) (g : SelectedV658Generator) :
    selectedV685SquareWeight (selectedV685SelfWitness A q) g = 2 := by
  rfl

theorem selectedV685SelfThickSquareWeight (A : SelectedV671Steps F)
    (q : SelectedV623Flag) (g : SelectedV658Generator) :
    selectedV685SquareWeight (selectedV685Thicken
      (selectedV685SelfWitness A q)) g = 5 := by
  rfl

/-- The physical two-cycle obstruction has actual objects even without
assuming a supplied heterogeneous naturality witness. Both objects have
the same lower lift. The higher compatible Hom types in BOTH directions
are empty. The actual physical flag and generator are supplied by their
certified positive finite cardinalities, not invented adjacency. -/
theorem selectedV685SelfGlobalObstruction (A : SelectedV671Steps F) :
    ∃ X Y : SelectedV685Global A A,
      selectedV671Lift ((selectedV685WitnessEquiv A A).symm X) =
        selectedV671Lift ((selectedV685WitnessEquiv A A).symm Y) ∧
      (¬ Nonempty (X ⟶ Y)) ∧ (¬ Nonempty (Y ⟶ X)) := by
  let X := selectedV685SelfGlobal A
  let Y := selectedV685GlobalThicken X
  have hq : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  have hg : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  rcases hq with ⟨q⟩
  rcases hg with ⟨g⟩
  refine ⟨X, Y, ?_, ?_, ?_⟩
  · apply (selectedV671Lift_eq_iff _ _).2
    intro e q'
    exact ⟨.refl _⟩
  · exact selectedV685GlobalNoThickeningHom X q g
  · exact selectedV685GlobalNoThinningHom X q g

#print axioms SelectedV685Raw
#print axioms SelectedV685Squares
#print axioms SelectedV685Local
#print axioms SelectedV685At
#print axioms selectedV685Object
#print axioms selectedV685Incoming
#print axioms selectedV685Outgoing
#print axioms selectedV685Square
#print axioms SelectedV685Hom
#print axioms selectedV685Hom_ext
#print axioms selectedV685Id
#print axioms selectedV685Comp
#print axioms selectedV685Category
#print axioms selectedV685Eval
#print axioms selectedV685Reverse
#print axioms selectedV685Reverse_reverse
#print axioms selectedV685ComponentWeight
#print axioms selectedV685SquareWeight
#print axioms selectedV685Balance
#print axioms selectedV685Thicken
#print axioms selectedV685Thicken_weight
#print axioms selectedV685Thicken_square_ne
#print axioms selectedV685NoThickeningHom
#print axioms selectedV685NoThinningHom
#print axioms SelectedV685Global
#print axioms selectedV685WitnessEquiv
#print axioms SelectedV685Fibre
#print axioms selectedV685Restrict
#print axioms selectedV685Diagram
#print axioms selectedV685Project
#print axioms selectedV685FaceEval
#print axioms selectedV685Cone
#print axioms selectedV685LiftFunctor
#print axioms selectedV685Lift
#print axioms selectedV685Lift_fac
#print axioms selectedV685Lift_uniq
#print axioms selectedV685IsLimit
#print axioms selectedV685GlobalThicken
#print axioms selectedV685GlobalNoThickeningHom
#print axioms selectedV685GlobalNoThinningHom
#print axioms selectedV685SelfWitness
#print axioms selectedV685SelfGlobal
#print axioms selectedV685SelfSquareWeight
#print axioms selectedV685SelfThickSquareWeight
#print axioms selectedV685SelfGlobalObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV685
