import KUOS.Architecture.QiC60PathBalanceV7_19

/-! Automatic normalization and numerical cocycles for arbitrary comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b)

theorem selectedV720Rigid (s : Site) {U V : SelectedV688Space (selectedV700Site s) A B}
    (f : U ⟶ V) (i : U ≅ V) : f = i.hom := by
  have hi : IsIso i.hom := by infer_instance
  apply selectedV710Thin s f i.hom _ hi
  apply (selectedV718Classification A B s f).mpr
  intro q e
  exact (selectedV719Parallel A B s f i.hom q e).trans
    ((selectedV718Classification A B s i.hom).mp hi q e)

variable (X : selectedV707Family A B) (d : selectedV719Data A B X)

theorem selectedV720Normalize (s : Site) :
    d s s le_rfl = (eqToIso (congrArg
      (fun F : SelectedV688Space (selectedV700Site s) A B ⥤
        SelectedV688Space (selectedV700Site s) A B => F.obj (X s))
        (selectedV706Identity A B s))).hom :=
  selectedV720Rigid A B s (d s s le_rfl) (eqToIso (congrArg
    (fun F : SelectedV688Space (selectedV700Site s) A B ⥤
      SelectedV688Space (selectedV700Site s) A B => F.obj (X s))
      (selectedV706Identity A B s)))

def selectedV720Weight {s t : Site} (h : s ≤ t) : SelectedV623Over t → Edge → Nat :=
  selectedV718Weight A B t (d s t h)

theorem selectedV720Diagonal (s : Site) (q : SelectedV623Over s) (e : Edge) :
    selectedV720Weight A B X d (le_refl s) q e = 0 := by
  unfold selectedV720Weight
  rw [selectedV720Normalize A B X d s]
  apply (selectedV718Classification A B s _).mp _ q e
  infer_instance

variable {s t u : Site}

def selectedV720Transport (h : s ≤ t) (k : t ≤ u) :=
  eqToIso (congrArg (fun F : SelectedV688Space (selectedV700Site s) A B ⥤
    SelectedV688Space (selectedV700Site u) A B => F.obj (X s))
    (selectedV706Compose A B h k))

def selectedV720Cocycle : Prop :=
  ∀ (i j l : Site) (h : i ≤ j) (k : j ≤ l),
    (selectedV706Restrict A B k).map (d i j h) ≫ d j l k =
      (selectedV720Transport A B X h k).hom ≫ d i l (le_trans h k)

theorem selectedV720Add (h : s ≤ t) (k : t ≤ u) (q : SelectedV623Over u) (e : Edge) :
    selectedV720Weight A B X d (le_trans h k) q e =
      selectedV720Weight A B X d h (selectedV623Include k q) e +
      selectedV720Weight A B X d k q e :=
  selectedV719Left A B k (d s t h) (d s u (le_trans h k))
    (selectedV720Transport A B X h k).hom (d t u k) q e (by infer_instance)

theorem selectedV720LocalZero (h : s ≤ t) (k : t ≤ u) (q : SelectedV623Over u) (e : Edge) :
    selectedV720Weight A B X d (le_trans h k) q e = 0 ↔
      selectedV720Weight A B X d h (selectedV623Include k q) e = 0 ∧
      selectedV720Weight A B X d k q e = 0 := by
  rw [selectedV720Add A B X d h k]
  omega

theorem selectedV720Triangle (h : s ≤ t) (k : t ≤ u)
    (hi : IsIso (d s u (le_trans h k))) :
    (selectedV706Restrict A B k).map (d s t h) ≫ d t u k =
      (selectedV720Transport A B X h k).hom ≫ d s u (le_trans h k) := by
  apply selectedV719ZeroSquare A B k (d s t h) (d s u (le_trans h k))
    (selectedV720Transport A B X h k).hom (d t u k)
  intro q e
  exact (selectedV720Add A B X d h k q e).symm.trans
    ((selectedV718Classification A B u _).mp hi q e)

def selectedV720Zero : Prop :=
  ∀ (i j : Site) (h : i ≤ j) (q : SelectedV623Over j) (e : Edge),
    selectedV720Weight A B X d h q e = 0

theorem selectedV720Iso :
    selectedV720Zero A B X d ↔ ∀ (i j : Site) (h : i ≤ j), IsIso (d i j h) := by
  constructor
  · exact fun z i j h => (selectedV718Classification A B j _).mpr (z i j h)
  · exact fun p i j h => (selectedV718Classification A B j _).mp (p i j h)

theorem selectedV720Coherent (z : selectedV720Zero A B X d) :
    selectedV720Cocycle A B X d :=
  fun i _ l h k => selectedV720Triangle A B X d h k
    ((selectedV720Iso A B X d).mp z i l (le_trans h k))

theorem selectedV720Frame :
    selectedV720Zero A B X d ↔
      ∃ Y : SelectedV688Space selectedV688GlobalH A B, Nonempty (selectedV710Frame A B X Y) := by
  rw [← selectedV710Descent A B X, selectedV720Iso A B X d]
  constructor
  · intro p
    refine ⟨fun i j h => ?_⟩
    letI := p i j h
    exact asIso (d i j h)
  · rintro ⟨c⟩ i j h
    rw [selectedV720Rigid A B j (d i j h) (c i j h)]
    infer_instance

theorem selectedV720Realizes (Y : SelectedV688Space selectedV688GlobalH A B)
    (r : selectedV710Frame A B X Y) (h : s ≤ t) :
    (selectedV706Restrict A B h).map (r s).hom ≫ d s t h =
      (eqToIso (congrArg (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
        SelectedV688Space (selectedV700Site t) A B => F.obj Y)
        (selectedV706Natural A B h))).hom ≫ (r t).hom :=
  selectedV720Rigid A B t _ ((eqToIso (congrArg
    (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
      SelectedV688Space (selectedV700Site t) A B => F.obj Y)
      (selectedV706Natural A B h))) ≪≫ r t)

theorem selectedV720Obstruction (h : s ≤ t) (q : SelectedV623Over t) (e : Edge)
    (pos : 0 < selectedV720Weight A B X d h q e)
    (Y : SelectedV688Space selectedV688GlobalH A B) :
    IsEmpty (selectedV710Frame A B X Y) :=
  ⟨fun r => (ne_of_gt pos) ((selectedV720Frame A B X d).mpr ⟨Y,⟨r⟩⟩ s t h q e)⟩

#print axioms selectedV720Rigid
#print axioms selectedV720Normalize
#print axioms selectedV720Weight
#print axioms selectedV720Diagonal
#print axioms selectedV720Transport
#print axioms selectedV720Cocycle
#print axioms selectedV720Add
#print axioms selectedV720LocalZero
#print axioms selectedV720Triangle
#print axioms selectedV720Zero
#print axioms selectedV720Iso
#print axioms selectedV720Coherent
#print axioms selectedV720Frame
#print axioms selectedV720Realizes
#print axioms selectedV720Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV720
