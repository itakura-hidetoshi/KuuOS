import KUOS.Architecture.QiC60KanV7_133
import Mathlib.AlgebraicTopology.SimplicialSet.Skeleton

/-! Skeletal extension of compatible data on the characteristic simplices.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section


local notation "N₃" => selectedV7120Nerve
local notation "X₃" => SSet.toTop.obj N₃
local notation "o₃" => selectedV7128Base
local notation "g₃" => selectedV7129Loop
local notation "S₃" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₃" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "V₃" => _root_.stdSimplex.vertex
local notation "M₃" => _root_.stdSimplex.map
local notation "P₃" => selectedV7120Pull
local notation "U₃" => (sSetTopAdj.unit.app N₃)
local notation "J₃" => stdSimplexHomeomorphUnitInterval


local notation "A₃" => selectedV7133Cell
open CategoryTheory.Limits
variable {m n l : ℕ}

section Skeleta
variable {K : SSet.{0}} {B : Type}

def SelectedV7134Data (K : SSet.{0}) (B : Type) :=
  ∀ i : ℕ, K _⦋i⦌ → S₃ i → B

local notation "D₄" => SelectedV7134Data

def SelectedV7134Old (K : SSet.{0}) (l : ℕ) {i : ℕ} (q : K _⦋i⦌) : Prop :=
  q ∈ (K.skeleton l).obj (op ⦋i⦌)

local notation "O₄" => SelectedV7134Old

def SelectedV7134Coherent (l : ℕ) (d : D₄ K B) : Prop :=
  ∀ {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌), O₄ K l q →
    ∀ x : S₃ i, d i (K.map f.op q) x = d j q (M₃ f x)

local notation "H₄" => SelectedV7134Coherent

theorem selectedV7134Pull (f : ⦋m⦌ ⟶ ⦋n⦌) (q : K _⦋n⦌) (h : O₄ K l q) :
    O₄ K l (K.map f.op q) := (K.skeleton l).map _ h

theorem selectedV7134Epi (f : ⦋m⦌ ⟶ ⦋n⦌) [Epi f] (q : K _⦋n⦌) :
    O₄ K l (K.map f.op q) ↔ O₄ K l q := by
  refine ⟨fun h => ?_,selectedV7134Pull f q⟩
  obtain ⟨⟨s,hs⟩⟩ := isSplitEpi_of_epi f
  have e := selectedV7134Pull s _ h
  have k : K.map s.op (K.map f.op q) = q := by
    rw [← comp_apply,← Functor.map_comp,← op_comp,hs,op_id,K.map_id]
    rfl
  rwa [k] at e

theorem selectedV7134Boundary (f : ⦋m⦌ ⟶ ⦋n⦌) (h : ¬ Epi f) (q : K _⦋n⦌) :
    O₄ K n (K.map f.op q) := by
  have e : (image f).len < n := by
    have a := SimplexCategory.len_le_of_mono (image.ι f)
    change (image f).len ≤ n at a
    refine lt_of_le_of_ne a (fun k => h ?_)
    have b : image f = ⦋n⦌ := by
      change SimplexCategory.mk (image f).len = _
      rw [k]
    have j (Y : SimplexCategory) (u : Y ⟶ ⦋n⦌) [Mono u] (hu : Y = ⦋n⦌) : Epi u := by
      subst Y
      rw [SimplexCategory.eq_id_of_mono u]
      infer_instance
    haveI := j _ (image.ι f) b
    have a' : Epi (factorThruImage f ≫ image.ι f) := inferInstance
    rwa [image.fac] at a'
  have t : O₄ K n (K.map (image.ι f).op q) := K.mem_skeleton _ e
  have u := selectedV7134Pull (factorThruImage f) _ t
  rw [← comp_apply,← Functor.map_comp,← op_comp,image.fac] at u
  exact u

theorem selectedV7134Fresh (q : K _⦋m⦌) (a : O₄ K (n+1) q) (b : ¬ O₄ K n q) :
    ∃ (f : ⦋m⦌ ⟶ ⦋n⦌) (_ : Epi f) (p : K.nonDegenerate n), q = K.map f.op p.val := by
  obtain ⟨j,f,hf,p,rfl⟩ := K.exists_nonDegenerate q
  have t : j < n+1 := (K.mem_skeleton_obj_iff_of_nonDegenerate p (n+1)).mp
    ((selectedV7134Epi f p.val).mp a)
  have u : ¬ j < n := fun h => b ((selectedV7134Epi f p.val).mpr (K.mem_skeleton p.val h))
  have e : j = n := by omega
  subst j
  exact ⟨f,hf,p,rfl⟩

def SelectedV7134Matches (l : ℕ) (d : D₄ K B)
    (p : K.nonDegenerate l) (v : S₃ l → B) : Prop :=
  ∀ {i : ℕ} (f : ⦋i⦌ ⟶ ⦋l⦌), ¬ Epi f →
    ∀ x : S₃ i, d i (K.map f.op p.val) x = v (M₃ f x)

theorem selectedV7134Extend (d : D₄ K B) (h : H₄ n d)
    (v : K.nonDegenerate n → S₃ n → B)
    (hv : ∀ p, SelectedV7134Matches n d p (v p)) :
    ∃ e : D₄ K B, H₄ (n+1) e ∧
      (∀ i (q : K _⦋i⦌), O₄ K n q → e i q = d i q) ∧
      ∀ {i : ℕ} (f : ⦋i⦌ ⟶ ⦋n⦌) (p : K.nonDegenerate n) (x : S₃ i),
        e i (K.map f.op p.val) x = v p (M₃ f x) := by
  classical
  let Present (i : ℕ) (q : K _⦋i⦌) :=
    ∃ (f : ⦋i⦌ ⟶ ⦋n⦌) (_ : Epi f) (p : K.nonDegenerate n), q = K.map f.op p.val
  let e : D₄ K B := fun i q =>
    if a : Present i q then
      let p := Classical.choose (Classical.choose_spec (Classical.choose_spec a))
      fun x => v p (M₃ (Classical.choose a) x)
    else d i q
  have old (i : ℕ) (q : K _⦋i⦌) (hq : O₄ K n q) : e i q = d i q := by
    have no : ¬ Present i q := by
      rintro ⟨f,hf,p,rfl⟩
      exact (Nat.lt_irrefl n) ((K.mem_skeleton_obj_iff_of_nonDegenerate p n).mp
        ((selectedV7134Epi f p.val).mp hq))
    exact dif_neg no
  have cell {i : ℕ} (f : ⦋i⦌ ⟶ ⦋n⦌) (p : K.nonDegenerate n) (x : S₃ i) :
      e i (K.map f.op p.val) x = v p (M₃ f x) := by
    by_cases hf : Epi f
    · have a : Present i (K.map f.op p.val) := ⟨f,hf,p,rfl⟩
      dsimp only [e]
      rw [dif_pos a]
      let g := Classical.choose a
      haveI : Epi g := Classical.choose (Classical.choose_spec a)
      let r := Classical.choose (Classical.choose_spec (Classical.choose_spec a))
      have er : K.map f.op p.val = K.map g.op r.val :=
        Classical.choose_spec (Classical.choose_spec (Classical.choose_spec a))
      change v r (M₃ g x) = _
      rw [K.unique_nonDegenerate_simplex _ g r er f p rfl,
        K.unique_nonDegenerate_map _ g r er f p rfl]
    · rw [old _ _ (selectedV7134Boundary f hf p.val)]
      exact hv p f hf x
  refine ⟨e,?_,old,cell⟩
  intro i j f q hq x
  by_cases a : O₄ K n q
  · rw [old _ _ a,old _ _ (selectedV7134Pull _ _ a)]
    exact h f q a x
  obtain ⟨g,hg,p,rfl⟩ := selectedV7134Fresh q hq a
  rw [← comp_apply,← Functor.map_comp,← op_comp,cell,cell,
    _root_.stdSimplex.map_comp_apply]
  rfl


theorem selectedV7134Tower
    (G : ℕ → ∀ i : ℕ, K _⦋i⦌ → (S₃ i → B) → Prop)
    (d₀ : D₄ K B)
    (up : ∀ l i q v, G l i q v → G (l+1) i q v)
    (pull : ∀ l {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) v,
      G l j q v → G l i (K.map f.op q) (fun x => v (M₃ f x)))
    (step : ∀ n (d : D₄ K B), H₄ n d →
      (∀ i q, O₄ K n q → G n i q (d i q)) →
      ∀ p : K.nonDegenerate n, ∃ v, G (n+1) n p.val v ∧ SelectedV7134Matches n d p v) :
    ∃ d : D₄ K B, (∀ l, H₄ l d) ∧ ∀ i q, G (i+1) i q (d i q) := by
  classical
  let Stage (l : ℕ) := {d : D₄ K B // H₄ l d ∧ ∀ i q, O₄ K l q → G l i q (d i q)}
  have nextStage (l : ℕ) (d : Stage l) :
      ∃ e : Stage (l+1), ∀ i q, O₄ K l q → e.val i q = d.val i q := by
    choose v a b using step l d.val d.property.1 d.property.2
    obtain ⟨e,he,old,cell⟩ := selectedV7134Extend d.val d.property.1 v b
    refine ⟨⟨e,he,?_⟩,old⟩
    intro i q hq
    by_cases h : O₄ K l q
    · rw [old _ _ h]
      exact up _ _ _ _ (d.property.2 _ _ h)
    obtain ⟨f,hf,p,rfl⟩ := selectedV7134Fresh q hq h
    rw [funext (cell f p)]
    exact pull _ f _ _ (a p)
  have empty (i : ℕ) (q : K _⦋i⦌) : ¬ O₄ K 0 q := by
    unfold SelectedV7134Old
    rw [SSet.skeleton_zero]
    exact fun h => h
  let z : Stage 0 := ⟨d₀,fun _ q h => (empty _ q h).elim,fun i q h => (empty i q h).elim⟩
  let s : ∀ l, Stage l := Nat.rec z (fun l d => (nextStage l d).choose)
  have stable (i : ℕ) (q : K _⦋i⦌) (l : ℕ) (a : i+1 ≤ l) :
      (s l).val i q = (s (i+1)).val i q := by
    induction l, a using Nat.le_induction with
    | base => rfl
    | succ l h ih =>
      exact ((nextStage l (s l)).choose_spec i q (K.mem_skeleton q h)).trans ih
  let d : D₄ K B := fun i q => (s (i+1)).val i q
  refine ⟨d,?_,fun i q => (s (i+1)).property.2 _ q (K.mem_skeleton _ (by omega))⟩
  intro l i j f q _ x
  let k := i+j+1
  have a := (s k).property.1 f q (K.mem_skeleton q (by unfold k; omega)) x
  rw [stable i _ k (by unfold k; omega),stable j _ k (by unfold k; omega)] at a
  exact a

end Skeleta

#print axioms SelectedV7134Data
#print axioms SelectedV7134Old
#print axioms SelectedV7134Coherent
#print axioms selectedV7134Pull
#print axioms selectedV7134Epi
#print axioms selectedV7134Boundary
#print axioms selectedV7134Fresh
#print axioms SelectedV7134Matches
#print axioms selectedV7134Extend
#print axioms selectedV7134Tower
end
end KUOS.Architecture.QiC60KanV7134
