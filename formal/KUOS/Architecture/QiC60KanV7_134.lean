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
  rw [← image.fac f,op_comp,Functor.map_comp]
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
      fun x => v p (M₃ (show ⦋i⦌ ⟶ ⦋n⦌ from Classical.choose a) x)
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

section Faces
variable {K : SSet.{0}} {B : Type}
local notation "D₄" => SelectedV7134Data
local notation "O₄" => SelectedV7134Old
local notation "H₄" => SelectedV7134Coherent
local notation "J₄" => (fun n : ℕ => Fin (n+1))

theorem selectedV7134Retract (s : Finset (J₄ n)) (h : s.Nonempty) :
    ∃ r : ⦋n⦌ ⟶ ⦋n⦌, (∀ i, r i ∈ s) ∧ ∀ i ∈ s, r i = i := by
  let a := s.min' h
  have ha : a ∈ s := s.min'_mem h
  let F := fun i : J₄ n => insert a (s.filter (fun j => j ≤ i))
  have ne (i : J₄ n) : (F i).Nonempty := ⟨a,Finset.mem_insert_self _ _⟩
  let r := fun i => (F i).max' (ne i)
  have mono : Monotone r := by
    intro i j e
    apply Finset.le_max'
    have t := (F i).max'_mem (ne i)
    rcases Finset.mem_insert.mp t with k | k
    · exact Finset.mem_insert.mpr (.inl k)
    · obtain ⟨w,b⟩ := Finset.mem_filter.mp k
      exact Finset.mem_insert.mpr (.inr (Finset.mem_filter.mpr ⟨w,b.trans e⟩))
  refine ⟨SimplexCategory.mkHom ⟨r,mono⟩,?_,?_⟩
  · intro i
    change r i ∈ s
    rcases Finset.mem_insert.mp ((F i).max'_mem (ne i)) with k | k
    · rw [show r i = a from k]
      exact ha
    · exact (Finset.mem_filter.mp k).1
  · intro i hi
    change r i = i
    apply le_antisymm
    · apply Finset.max'_le
      intro j hj
      rcases Finset.mem_insert.mp hj with rfl | h'
      · exact s.min'_le i hi
      · exact (Finset.mem_filter.mp h').2
    · exact Finset.le_max' (F i) i (Finset.mem_insert.mpr (.inr (Finset.mem_filter.mpr ⟨hi,le_rfl⟩)))

theorem selectedV7134Fix (r : ⦋n⦌ ⟶ ⦋n⦌) (x : S₃ n)
    (h : ∀ i, x.val i ≠ 0 → r i = i) : M₃ r x = x := by
  apply Subtype.ext
  funext i
  let g := fun j : J₄ n => if j = i then (1 : ℝ) else 0
  have e := selectedV7129Sum r x g
  have a (y : S₃ n) : ∑ j, y.val j * g j = y.val i := by simp [g]
  rw [← a (M₃ r x),e,← a x]
  apply Finset.sum_congr rfl
  intro j _
  by_cases hj : x.val j = 0
  · rw [hj,zero_mul,zero_mul]
  · rw [h j hj]

theorem selectedV7134Support (x : S₃ n) :
    ∃ r : ⦋n⦌ ⟶ ⦋n⦌, M₃ r x = x ∧ ∀ i, x.val (r i) ≠ 0 := by
  let s := Finset.univ.filter (fun i => x.val i ≠ 0)
  have ne : s.Nonempty := by
    by_contra h
    have e : ∑ i, x.val i = 0 := Finset.sum_eq_zero fun i hi => by
      by_contra a
      exact h ⟨i,Finset.mem_filter.mpr ⟨hi,a⟩⟩
    exact zero_ne_one (e.symm.trans x.property.2)
  obtain ⟨r,hr,fix⟩ := selectedV7134Retract s ne
  exact ⟨r,selectedV7134Fix r x (fun i hi => fix i (Finset.mem_filter.mpr
    ⟨Finset.mem_univ _,hi⟩)),fun i => (Finset.mem_filter.mp (hr i)).2⟩

def SelectedV7134Rim (n : ℕ) : Set (S₃ n) := setOf (fun x => ∃ i, x.val i = 0)
local notation "R₄" => (fun i : ℕ => Subtype (SelectedV7134Rim i))

theorem selectedV7134Miss (f : ⦋m⦌ ⟶ ⦋n⦌) (h : ¬ Epi f) (x : S₃ m) :
    ∃ i, (M₃ f x).val i = 0 := by
  rw [SimplexCategory.epi_iff_surjective] at h
  unfold Function.Surjective at h
  obtain ⟨i,hi⟩ := not_forall.mp h
  refine ⟨i,?_⟩
  change FunOnFinite.linearMap ℝ ℝ f x.val i = 0
  rw [FunOnFinite.linearMap_apply_apply]
  exact Finset.sum_eq_zero fun j hj => (hi ⟨j,(Finset.mem_filter.mp hj).2⟩).elim

theorem selectedV7134Omit (i : J₄ n) (x : S₃ n) (hx : x.val i = 0) :
    ∃ r : ⦋n⦌ ⟶ ⦋n⦌, (∀ j, r j ≠ i) ∧ ∀ j, j ≠ i → r j = j := by
  obtain ⟨p,_,a⟩ := selectedV7134Support x
  let s := Finset.univ.erase i
  have ne : s.Nonempty := ⟨p 0,Finset.mem_erase.mpr
    ⟨fun k => a 0 (k.symm ▸ hx),Finset.mem_univ _⟩⟩
  obtain ⟨r,b,c⟩ := selectedV7134Retract s ne
  exact ⟨r,fun j => (Finset.mem_erase.mp (b j)).1,
    fun j hj => c j (Finset.mem_erase.mpr ⟨hj,Finset.mem_univ _⟩)⟩

theorem selectedV7134RimValue (d : D₄ K B) (h : H₄ n d) (q : K _⦋n⦌) :
    ∃ b : R₄ n → B,
      ∀ (x : R₄ n) (r : ⦋n⦌ ⟶ ⦋n⦌), ¬ Epi r →
        (∀ j, x.val.val j ≠ 0 → r j = j) → b x = d n (K.map r.op q) x.val := by
  choose s a c using fun x : R₄ n => selectedV7134Support x.val
  refine ⟨fun x => d n (K.map (s x).op q) x.val,?_⟩
  intro x r hr fix
  have eq : s x ≫ r = s x := by
    ext j : 3
    exact fix _ (c x j)
  have t := h (s x) _ (selectedV7134Boundary r hr q) x.val
  rw [← comp_apply,← Functor.map_comp,← op_comp,eq,a] at t
  exact t

theorem selectedV7134RimMap (d : D₄ K B) (h : H₄ n d) (q : K _⦋n⦌)
    (b : R₄ n → B)
    (hb : ∀ (x : R₄ n) (r : ⦋n⦌ ⟶ ⦋n⦌), ¬ Epi r →
      (∀ j, x.val.val j ≠ 0 → r j = j) → b x = d n (K.map r.op q) x.val)
    (f : ⦋m⦌ ⟶ ⦋n⦌) (hf : ¬ Epi f) (x : S₃ m) :
    d m (K.map f.op q) x = b ⟨M₃ f x,selectedV7134Miss f hf x⟩ := by
  have no := hf
  rw [SimplexCategory.epi_iff_surjective] at no
  unfold Function.Surjective at no
  obtain ⟨i,hi⟩ := not_forall.mp no
  have z : (M₃ f x).val i = 0 := by
    change FunOnFinite.linearMap ℝ ℝ f x.val i = 0
    rw [FunOnFinite.linearMap_apply_apply]
    exact Finset.sum_eq_zero fun j hj => (hi ⟨j,(Finset.mem_filter.mp hj).2⟩).elim
  obtain ⟨r,a,c⟩ := selectedV7134Omit i _ z
  have hr : ¬ Epi r := fun e => by
    obtain ⟨j,hj⟩ := (SimplexCategory.epi_iff_surjective.mp e) i
    exact a j hj
  have eq : f ≫ r = f := by
    ext j : 3
    exact c _ (fun k => hi ⟨j,k⟩)
  rw [hb _ r hr (fun j hj => c j (fun k => hj (k.symm ▸ z)))]
  have t := h f _ (selectedV7134Boundary r hr q) x
  rw [← comp_apply,← Functor.map_comp,← op_comp,eq] at t
  exact t

end Faces

local notation "D₄" => SelectedV7134Data
local notation "O₄" => SelectedV7134Old
local notation "H₄" => SelectedV7134Coherent
local notation "J₄" => (fun n : ℕ => Fin (n+1))
local notation "R₄" => (fun i : ℕ => Subtype (SelectedV7134Rim i))
local notation "B₄" => (ℕ → Prop × C(I,X₃))
local notation "L₄" => selectedV7133Line

def selectedV7134Time (n : ℕ) : ℝ := 1 - (1/2 : ℝ)^n
local notation "T₄" => selectedV7134Time

theorem selectedV7134Before (n : ℕ) : T₄ n < 1 := sub_lt_self _ (by positivity)

theorem selectedV7134Later (n : ℕ) : T₄ n < T₄ (n+1) := by
  unfold selectedV7134Time
  rw [pow_succ]
  linarith [show (0:ℝ) < (1/2 : ℝ)^n by positivity]

def SelectedV7134Valid (l : ℕ) (x : X₃) (d : B₄) : Prop :=
  (∃ j, (d j).1) ∧ ∀ j, (d j).1 →
    j < l ∧ (d j).2 0 = o₃ ∧ ∀ t : I, T₄ l ≤ t.val → (d j).2 t = x

local notation "V₄" => SelectedV7134Valid

def SelectedV7134Good {Z : Type} [TopologicalSpace Z] (l : ℕ) (a : Z → X₃) (d : Z → B₄) : Prop :=
  (∀ z, V₄ l (a z) (d z)) ∧ ∀ j (W : Set C(I,X₃)), IsOpen W →
    IsOpen (setOf (fun z => (d z j).1 ∧ (d z j).2 ∈ W))

local notation "G₄" => SelectedV7134Good

section Good
variable {Z Y : Type} [TopologicalSpace Z] [TopologicalSpace Y] {a : Z → X₃} {d : Z → B₄}

theorem selectedV7134Up (h : G₄ l a d) : G₄ (l+1) a d := by
  refine ⟨fun z => ⟨(h.1 z).1,?_⟩,h.2⟩
  intro j hj
  obtain ⟨k,r,t⟩ := (h.1 z).2 j hj
  exact ⟨Nat.lt_succ_of_lt k,r,fun s hs => t s ((selectedV7134Later l).le.trans hs)⟩

theorem selectedV7134Pre (h : G₄ l a d) (f : Y → Z) (c : Continuous f) :
    G₄ l (fun y => a (f y)) (fun y => d (f y)) :=
  ⟨fun y => h.1 (f y),fun j W o => (h.2 j W o).preimage c⟩

theorem selectedV7134Domain (h : G₄ l a d) (j : ℕ) :
    IsOpen (setOf (fun z => (d z j).1)) := by
  simpa only [Set.mem_univ,and_true] using h.2 j Set.univ isOpen_univ

theorem selectedV7134Read (h : G₄ l a d) (j : ℕ) :
    ContinuousOn (fun z => (d z j).2) (setOf (fun z => (d z j).1)) := by
  rw [continuousOn_open_iff (selectedV7134Domain h j)]
  exact h.2 j

theorem selectedV7134Finite {ι : Type} [Finite ι] (s : ι → Set Z)
    (c : ∀ i, IsClosed (s i)) (cover : ∀ z, ∃ i, z ∈ s i)
    (U : Set Z) (h : ∀ i, ∃ W, IsOpen W ∧ ∀ z ∈ s i, z ∈ U ↔ z ∈ W) :
    IsOpen U := by
  choose W o e using h
  have eq : U = ⋂ i, (s i)ᶜ ∪ W i := by
    ext z
    rw [Set.mem_iInter]
    constructor
    · intro hz i
      by_cases t : z ∈ s i
      · exact .inr ((e i z t).mp hz)
      · exact .inl t
    · intro k
      obtain ⟨i,hi⟩ := cover z
      exact (e i z hi).mpr ((k i).resolve_left (fun f => f hi))
  rw [eq]
  exact isOpen_iInter_of_finite fun i => (c i).isOpen_compl.union (o i)
end Good

theorem selectedV7134RimGood (d : D₄ N₃ B₄) (h : H₄ n d)
    (hd : ∀ i q, O₄ N₃ n q → G₄ n (A₃ q) (d i q)) (q : D₃ n) :
    ∃ b : R₄ n → B₄, G₄ n (fun x : R₄ n => A₃ q x.val) b ∧
      ∀ {i : ℕ} (f : ⦋i⦌ ⟶ ⦋n⦌) (hf : ¬ Epi f) (x : S₃ i),
        d i ((N₃).map f.op q) x = b ⟨M₃ f x,selectedV7134Miss f hf x⟩ := by
  obtain ⟨b,hb⟩ := selectedV7134RimValue d h q
  refine ⟨b,?_,fun f hf x => selectedV7134RimMap d h q b hb f hf x⟩
  have face (i : J₄ n) (x : R₄ n) (hi : x.val.val i = 0) :
      ∃ r : ⦋n⦌ ⟶ ⦋n⦌, ¬ Epi r ∧ ∀ y : R₄ n, y.val.val i = 0 →
        b y = d n ((N₃).map r.op q) y.val ∧ M₃ r y.val = y.val := by
    obtain ⟨r,a,c⟩ := selectedV7134Omit i x.val hi
    have hr : ¬ Epi r := fun e => by
      obtain ⟨j,hj⟩ := SimplexCategory.epi_iff_surjective.mp e i
      exact a j hj
    refine ⟨r,hr,?_⟩
    intro y hy
    have fix : ∀ j, y.val.val j ≠ 0 → r j = j :=
      fun j hj => c j (fun k => hj (k.symm ▸ hy))
    exact ⟨hb y r hr fix,selectedV7134Fix r _ fix⟩
  constructor
  · intro x
    obtain ⟨i,hi⟩ := x.property
    obtain ⟨r,hr,t⟩ := face i x hi
    have a := (hd n _ (selectedV7134Boundary r hr q)).1 x.val
    have eq : A₃ ((N₃).map r.op q) x.val = A₃ q x.val :=
      (selectedV7133Natural r.toOrderHom q x.val).trans (congrArg (A₃ q) (t x hi).2)
    rw [eq,← (t x hi).1] at a
    exact a
  · intro j W o
    refine selectedV7134Finite (fun i : J₄ n => setOf (fun x : R₄ n => x.val.val i = 0))
      (fun i => isClosed_eq ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_subtype_val)) continuous_const)
      (fun z => z.property) _ ?_
    intro i
    by_cases e : ∃ x : R₄ n, x.val.val i = 0
    · obtain ⟨x,hx⟩ := e
      obtain ⟨r,hr,t⟩ := face i x hx
      refine ⟨_,((hd n _ (selectedV7134Boundary r hr q)).2 j W o).preimage
        (show Continuous (fun x : R₄ n => x.val) from continuous_subtype_val),?_⟩
      intro y hy
      simp only [Set.mem_setOf_eq,Set.mem_preimage,(t y hy).1]
    · exact ⟨Set.univ,isOpen_univ,fun y hy => (e ⟨y,hy⟩).elim⟩

theorem selectedV7134Collar (n : ℕ) :
    ∃ (W : Set (S₃ n)) (r : W → R₄ n), IsOpen W ∧ Continuous r ∧
      SelectedV7134Rim n ⊆ W ∧ ∀ u : W, u.val ∈ SelectedV7134Rim n → (r u).val = u.val := by
  let μ := fun x : S₃ n => Finset.univ.inf' Finset.univ_nonempty x.val
  have cm : Continuous μ :=
    Continuous.finset_inf'_apply (f := fun i (x : S₃ n) => x.val i) Finset.univ_nonempty
      (fun i _ => (continuous_apply i).comp continuous_subtype_val)
  have z (x : S₃ n) (hx : x ∈ SelectedV7134Rim n) : μ x = 0 := by
    obtain ⟨i,hi⟩ := hx
    apply le_antisymm
    · exact (Finset.inf'_le x.val (Finset.mem_univ i)).trans hi.le
    · exact Finset.le_inf' _ _ (fun j _ => x.property.1 j)
  let s := fun x : S₃ n => ∑ i, (x.val i - μ x)
  have cs : Continuous s := continuous_finset_sum _ fun i _ =>
    ((continuous_apply i).comp continuous_subtype_val).sub cm
  have one (x : S₃ n) (hx : x ∈ SelectedV7134Rim n) : s x = 1 := by
    unfold s
    simp only [z x hx,sub_zero]
    exact x.property.2
  let W := setOf (fun x : S₃ n => 0 < s x)
  have pos (x : W) : 0 < s x.val := x.property
  let r : W → S₃ n := fun x =>
    ⟨fun i => (x.val.val i - μ x.val) / s x.val,
      fun i => div_nonneg (sub_nonneg.mpr (Finset.inf'_le _ (Finset.mem_univ i))) (pos x).le,
      by rw [← Finset.sum_div]; exact div_self (pos x).ne'⟩
  have cr : Continuous r := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact ((((continuous_apply i).comp continuous_subtype_val).sub cm).comp
      continuous_subtype_val).div (cs.comp continuous_subtype_val) (fun x => (pos x).ne')
  have rim (x : W) : r x ∈ SelectedV7134Rim n := by
    obtain ⟨i,_,e⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty x.val.val
    refine ⟨i,?_⟩
    change (x.val.val i - μ x.val) / s x.val = 0
    rw [show μ x.val = x.val.val i from e,sub_self,zero_div]
  refine ⟨W,fun x => ⟨r x,rim x⟩,isOpen_lt continuous_const cs,cr.subtype_mk rim,?_,?_⟩
  · intro x hx
    change 0 < s x
    rw [one x hx]
    exact zero_lt_one
  · intro x hx
    apply Subtype.ext
    funext i
    change (x.val.val i - μ x.val) / s x.val = x.val.val i
    rw [z x.val hx,one x.val hx,sub_zero,div_one]

theorem selectedV7134Interior (n : ℕ) : IsOpen (SelectedV7134Rim n)ᶜ := by
  have e : SelectedV7134Rim n = ⋃ i : J₄ n, setOf (fun x : S₃ n => x.val i = 0) := by
    ext x
    simp only [SelectedV7134Rim,Set.mem_iUnion,Set.mem_setOf_eq]
  rw [e]
  exact (isClosed_iUnion_of_finite fun i => isClosed_eq
    ((continuous_apply i).comp continuous_subtype_val) continuous_const).isOpen_compl

def selectedV7134Ramp (l : ℕ) (t : I) : I :=
  ⟨min 1 (max 0 ((t.val - T₄ l) / (T₄ (l+1) - T₄ l))),
    le_min zero_le_one (le_max_left _ _),min_le_left _ _⟩

local notation "F₄" => selectedV7134Ramp

theorem selectedV7134RampCont (l : ℕ) : Continuous (F₄ l) := by
  unfold selectedV7134Ramp
  apply Continuous.subtype_mk
  fun_prop

theorem selectedV7134Start (l : ℕ) (t : I) (h : t.val ≤ T₄ l) : F₄ l t = 0 := by
  have d := div_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr h)
    (sub_nonneg.mpr (selectedV7134Later l).le)
  apply Subtype.ext
  exact (congrArg (min (1 : ℝ)) (max_eq_left d)).trans (min_eq_right zero_le_one)

theorem selectedV7134Stop (l : ℕ) (t : I) (h : T₄ (l+1) ≤ t.val) : F₄ l t = 1 := by
  have d : 1 ≤ (t.val - T₄ l) / (T₄ (l+1) - T₄ l) :=
    (one_le_div (sub_pos.mpr (selectedV7134Later l))).mpr (by linarith)
  apply Subtype.ext
  exact min_eq_left (le_max_of_le_right d)

theorem selectedV7134TimeNonneg (l : ℕ) : 0 ≤ T₄ l := by
  induction l with
  | zero => norm_num [selectedV7134Time]
  | succ l h => exact h.trans (selectedV7134Later l).le

theorem selectedV7134Advance {Z : Type} [TopologicalSpace Z] (l : ℕ)
    (p : Z → C(I,X₃)) (c : Continuous p) (q : D₃ n)
    (x y : Z → S₃ n) (cx : Continuous x) (cy : Continuous y)
    (hz : ∀ z, p z 0 = o₃) (ht : ∀ z (t : I), T₄ l ≤ t.val → p z t = A₃ q (x z)) :
    ∃ d : C(Z,C(I,X₃)), (∀ z, d z 0 = o₃) ∧
      (∀ z (t : I), T₄ (l+1) ≤ t.val → d z t = A₃ q (y z)) ∧
      ∀ z, x z = y z → d z = p z := by
  let r := fun a : Z × I => L₄ (x a.1) (y a.1) (F₄ l a.2)
  have cr : Continuous r := by
    unfold r selectedV7133Line
    apply Continuous.subtype_mk
    change Continuous (fun a : Z × I => (1 - (F₄ l a.2).val) • (x a.1).val +
      (F₄ l a.2).val • (y a.1).val)
    have cf := selectedV7134RampCont l
    fun_prop
  let b := fun a : Z × I => if a.2.val ≤ T₄ l then p a.1 a.2 else A₃ q (r a)
  have cb : Continuous b := by
    refine Continuous.if_le (ContinuousMap.continuous_uncurry_of_continuous ⟨p,c⟩)
      ((A₃ q).continuous.comp cr) (continuous_subtype_val.comp continuous_snd) continuous_const ?_
    intro a ha
    change a.2.val = T₄ l at ha
    change p a.1 a.2 = A₃ q (L₄ (x a.1) (y a.1) (F₄ l a.2))
    rw [ht _ _ ha.ge,selectedV7134Start _ _ ha.le,Path.source]
  refine ⟨(⟨b,cb⟩ : C(Z × I,X₃)).curry,?_,?_,?_⟩
  · intro z
    change b (z,0) = _
    exact (if_pos (show ((0:I) : ℝ) ≤ T₄ l from selectedV7134TimeNonneg _)).trans (hz z)
  · intro z t h
    change (if t.val ≤ T₄ l then p z t else A₃ q (L₄ (x z) (y z) (F₄ l t))) = _
    rw [if_neg ((selectedV7134Later l).trans_le h).not_ge,selectedV7134Stop _ _ h,Path.target]
  · intro z e
    apply ContinuousMap.ext
    intro t
    change (if t.val ≤ T₄ l then p z t else A₃ q (L₄ (x z) (y z) (F₄ l t))) = p z t
    split
    · rfl
    · next h =>
      rw [ht _ _ (le_of_not_ge h),← e]
      apply congrArg (A₃ q)
      apply Subtype.ext
      change (1 - (F₄ l t).val) • (x z).val + (F₄ l t).val • (x z).val = _
      rw [← add_smul,sub_add_cancel,one_smul]

theorem selectedV7134Attach (q : D₃ n) (b : R₄ n → B₄)
    (hb : G₄ n (fun x : R₄ n => A₃ q x.val) b) :
    ∃ v : S₃ n → B₄, G₄ (n+1) (A₃ q) v ∧ ∀ x : R₄ n, v x.val = b x := by
  classical
  obtain ⟨W,r,o,c,sub,fix⟩ := selectedV7134Collar n
  have piece (j : ℕ) : ∃ (U : Set (S₃ n)) (p : C(↥U,C(I,X₃))),
      IsOpen U ∧ (∀ x : U, j < n+1 ∧ p x 0 = o₃ ∧
        ∀ t : I, T₄ (n+1) ≤ t.val → p x t = A₃ q x.val) ∧
      (∀ x : R₄ n, x.val ∈ U ↔ (b x j).1) ∧
      (∀ x : R₄ n, ∀ h : x.val ∈ U, p ⟨x.val,h⟩ = (b x j).2) ∧
      (j = n → (SelectedV7134Rim n)ᶜ ⊆ U) := by
    by_cases hj : j = n
    · subst j
      let U := (SelectedV7134Rim n)ᶜ
      let p : ↥U → C(I,X₃) := fun _ => ContinuousMap.const I o₃
      obtain ⟨d,d0,d1,_⟩ := selectedV7134Advance n p continuous_const q
        (fun _ => V₃ 0) (fun x => x.val) continuous_const continuous_subtype_val
        (fun _ => rfl) (fun _ _ _ => (selectedV7133Vertex q 0).symm)
      refine ⟨U,d,selectedV7134Interior _,fun x => ⟨Nat.lt_succ_self _,d0 x,d1 x⟩,
        fun x => ⟨fun h => (h x.property).elim,fun a => ?_⟩,
        fun x h => (h x.property).elim,fun _ => Set.Subset.rfl⟩
      exact (Nat.lt_irrefl n ((hb.1 x).2 n a).1).elim
    let V := setOf (fun w : W => (b (r w) j).1)
    have vo : IsOpen V := (selectedV7134Domain hb j).preimage c
    let U : Set (S₃ n) := Subtype.val '' V
    have uo : IsOpen U := o.isOpenMap_subtype_val _ vo
    have uw (x : U) : x.val ∈ W := by
      obtain ⟨w,_,e⟩ := x.property
      exact e ▸ w.property
    let f : U → W := fun x => ⟨x.val,uw x⟩
    have cf : Continuous f := continuous_subtype_val.subtype_mk uw
    have m (x : U) : (b (r (f x)) j).1 := by
      obtain ⟨w,a,e⟩ := x.property
      rw [show f x = w from Subtype.ext e.symm]
      exact a
    let g := fun x : U => r (f x)
    have cg : Continuous g := c.comp cf
    have cp : Continuous (fun x => (b (g x) j).2) :=
      (selectedV7134Read hb j).comp_continuous cg m
    obtain ⟨p,h0,h1,stay⟩ := selectedV7134Advance n _ cp q
      (fun x => (g x).val) (fun x => x.val) (continuous_subtype_val.comp cg)
      continuous_subtype_val (fun x => ((hb.1 (g x)).2 j (m x)).2.1)
      (fun x => ((hb.1 (g x)).2 j (m x)).2.2)
    have eg (x : R₄ n) (h : x.val ∈ U) : g ⟨x.val,h⟩ = x :=
      Subtype.ext (fix (f ⟨x.val,h⟩) x.property)
    refine ⟨U,p,uo,fun x => ⟨Nat.lt_succ_of_lt ((hb.1 (g x)).2 j (m x)).1,h0 x,h1 x⟩,
      ?_,?_,fun e => (hj e).elim⟩
    · intro x
      constructor
      · intro h
        have t : (b (g ⟨x.val,h⟩) j).1 := m _
        rwa [eg x h] at t
      · intro a
        let w : W := ⟨x.val,sub x.property⟩
        refine ⟨w,?_,rfl⟩
        change (b (r w) j).1
        rw [show r w = x from Subtype.ext (fix w x.property)]
        exact a
    · intro x h
      exact (stay ⟨x.val,h⟩ (congrArg Subtype.val (eg x h))).trans
        (congrArg (fun y => (b y j).2) (eg x h))
  choose U p op ends mem same fresh using piece
  let v : S₃ n → B₄ := fun x j => if h : x ∈ U j then (True,p j ⟨x,h⟩)
    else if a : x ∈ SelectedV7134Rim n then b ⟨x,a⟩ j else (False,ContinuousMap.const I o₃)
  have active (x : S₃ n) (j : ℕ) : (v x j).1 ↔ x ∈ U j := by
    by_cases h : x ∈ U j
    · exact iff_of_true (by dsimp only [v]; rw [dif_pos h]; trivial) h
    · dsimp only [v]
      rw [dif_neg h]
      split
      · next a => exact (mem j ⟨x,a⟩).symm
      · exact iff_of_false id h
  have val (x : S₃ n) (j : ℕ) (h : x ∈ U j) : (v x j).2 = p j ⟨x,h⟩ := by
    dsimp only [v]
    rw [dif_pos h]
  refine ⟨v,⟨?_,?_⟩,?_⟩
  · intro x
    constructor
    · by_cases a : x ∈ SelectedV7134Rim n
      · obtain ⟨j,hj⟩ := (hb.1 ⟨x,a⟩).1
        exact ⟨j,(active x j).mpr ((mem j ⟨x,a⟩).mpr hj)⟩
      · exact ⟨n,(active x n).mpr (fresh n rfl a)⟩
    · intro j hj
      have h := (active x j).mp hj
      rw [val x j h]
      exact ends j ⟨x,h⟩
  · intro j O ho
    have e : setOf (fun x => (v x j).1 ∧ (v x j).2 ∈ O) =
        Subtype.val '' ((p j) ⁻¹' O) := by
      ext x
      constructor
      · rintro ⟨a,k⟩
        have hx := (active x j).mp a
        rw [val x j hx] at k
        exact ⟨⟨x,hx⟩,k,rfl⟩
      · rintro ⟨x,hx,rfl⟩
        exact ⟨(active _ j).mpr x.property,by rw [val _ _ x.property]; exact hx⟩
    rw [e]
    exact (op j).isOpenMap_subtype_val _ (ho.preimage (p j).continuous)
  · intro x
    funext j
    by_cases h : x.val ∈ U j
    · exact Prod.ext (propext ((active _ _).trans (mem j x)))
        ((val _ _ h).trans (same j x h))
    · dsimp only [v]
      rw [dif_neg h,dif_pos (show x.val ∈ SelectedV7134Rim n from x.property)]

theorem selectedV7134System :
    ∃ d : D₄ N₃ B₄, (∀ l, H₄ l d) ∧ ∀ i q, G₄ (i+1) (A₃ q) (d i q) := by
  let G := fun l (i : ℕ) (q : N₃ _⦋i⦌) (v : S₃ i → B₄) => G₄ l (A₃ q) v
  let z : D₄ N₃ B₄ := fun _ _ _ _ => (False,ContinuousMap.const I o₃)
  refine selectedV7134Tower G z (fun _ _ _ _ h => selectedV7134Up h) ?_ ?_
  · intro l i j f q v h
    have e : (A₃ ((N₃).map f.op q) : S₃ i → X₃) = fun x => A₃ q (M₃ f x) :=
      funext (selectedV7133Natural f.toOrderHom q)
    unfold G
    rw [e]
    exact selectedV7134Pre h _ (_root_.stdSimplex.continuous_map f)
  · intro k d h hd p
    obtain ⟨b,hb,eq⟩ := selectedV7134RimGood d h hd p.val
    obtain ⟨v,hv,stay⟩ := selectedV7134Attach p.val b hb
    exact ⟨v,hv,fun f hf x => (eq f hf x).trans (stay ⟨_,selectedV7134Miss f hf x⟩).symm⟩

theorem selectedV7134Global :
    ∃ d : X₃ → B₄, (∀ x, ∃ l, V₄ l x (d x)) ∧
      ∀ j (W : Set C(I,X₃)), IsOpen W →
        IsOpen (setOf (fun x => (d x j).1 ∧ (d x j).2 ∈ W)) := by
  obtain ⟨a,h,g⟩ := selectedV7134System
  have nat : ∀ {i j : ℕ} (f : J₄ i →o J₄ j) (q : D₃ j) (x : S₃ i),
      a i (P₃ f q) x = a j q (M₃ f x) := by
    intro i j f q x
    exact h (j+1) (SimplexCategory.mkHom f) q ((N₃).mem_skeleton q (by omega)) x
  obtain ⟨d,eq⟩ := selectedV7133Descend a nat
  refine ⟨d,?_,?_⟩
  · intro x
    obtain ⟨i,q,u,rfl⟩ := selectedV7133Present x
    rw [eq]
    exact ⟨i+1,(g i q).1 u⟩
  · intro j W o
    apply selectedV7133Open
    intro k q
    have e : (A₃ q) ⁻¹' (setOf (fun x => (d x j).1 ∧ (d x j).2 ∈ W)) =
        setOf (fun x => (a k q x j).1 ∧ (a k q x j).2 ∈ W) := by
      ext x
      simp only [Set.mem_preimage,Set.mem_setOf_eq,eq]
    rw [e]
    exact (g k q).2 j W o

theorem selectedV7134Sections : SelectedV7133Sections := by
  classical
  obtain ⟨d,valid,openTest⟩ := selectedV7134Global
  intro x
  obtain ⟨l,hl⟩ := valid x
  obtain ⟨j,hj⟩ := hl.1
  let U := setOf (fun y => (d y j).1)
  have o : IsOpen U := by
    simpa only [U,Set.mem_univ,and_true] using openTest j Set.univ isOpen_univ
  have c : ContinuousOn (fun y => (d y j).2) U :=
    (continuousOn_open_iff o).mpr (openTest j)
  have path (y : X₃) (hy : y ∈ U) : (d y j).2 0 = o₃ ∧ (d y j).2 1 = y := by
    obtain ⟨i,hi⟩ := valid y
    have e := (hi.2 j hy).2
    exact ⟨e.1,e.2 1 (selectedV7134Before i).le⟩
  let b : ∀ y : X₃, Path o₃ y := fun y => if hy : y ∈ U then
    ⟨(d y j).2,(path y hy).1,(path y hy).2⟩ else Classical.choice (selectedV7133Path y)
  refine ⟨U,b,o,hj,?_⟩
  let p : C(↥U,C(I,X₃)) := ⟨fun y => (d y.val j).2,
    c.comp_continuous continuous_subtype_val (fun y => y.property)⟩
  apply (ContinuousMap.continuous_uncurry_of_continuous p).congr
  intro a
  dsimp only [b]
  rw [dif_pos a.1.property]
  rfl

theorem selectedV7134PiOne :
    Function.Bijective selectedV7128Parity ∧ SelectedV7131Null selectedV7131Origin.val :=
  selectedV7133Comparison selectedV7134Sections

theorem selectedV7134Approx (γ : Path o₃ o₃) :
    ∃! b, γ.Homotopic (g₃ b) :=
  selectedV7130Path γ (selectedV7131Paths selectedV7134PiOne.2 γ)

theorem selectedV7134Equiv :
    ∃ e : Bool ≃ HomotopyGroup.Pi 1 X₃ o₃, (∀ b c, e (xor b c) = e b * e c) ∧
      ∀ f : SSet.PtSimplex N₃ 1 (show N₃ _⦋0⦌ from selectedV7124Base 0),
        e (selectedV7120Parity (selectedV7124Edge f)) = selectedV7128One (selectedV7124Unit f) := by
  apply selectedV7129PiOne
  intro y
  obtain ⟨b,rfl⟩ := selectedV7134PiOne.1.2 y
  cases b
  · exact .inl rfl
  · exact .inr rfl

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
#print axioms selectedV7134Retract
#print axioms selectedV7134Fix
#print axioms selectedV7134Support
#print axioms SelectedV7134Rim
#print axioms selectedV7134Miss
#print axioms selectedV7134Omit
#print axioms selectedV7134RimValue
#print axioms selectedV7134RimMap
#print axioms selectedV7134Time
#print axioms selectedV7134Before
#print axioms selectedV7134Later
#print axioms SelectedV7134Valid
#print axioms SelectedV7134Good
#print axioms selectedV7134Up
#print axioms selectedV7134Pre
#print axioms selectedV7134Domain
#print axioms selectedV7134Read
#print axioms selectedV7134Finite
#print axioms selectedV7134RimGood
#print axioms selectedV7134Collar
#print axioms selectedV7134Interior
#print axioms selectedV7134Ramp
#print axioms selectedV7134RampCont
#print axioms selectedV7134Start
#print axioms selectedV7134Stop
#print axioms selectedV7134TimeNonneg
#print axioms selectedV7134Advance
#print axioms selectedV7134Attach
#print axioms selectedV7134System
#print axioms selectedV7134Global
#print axioms selectedV7134Sections
#print axioms selectedV7134PiOne
#print axioms selectedV7134Approx
#print axioms selectedV7134Equiv
end
end KUOS.Architecture.QiC60KanV7134
