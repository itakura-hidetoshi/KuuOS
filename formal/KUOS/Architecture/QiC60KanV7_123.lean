import KUOS.Architecture.QiC60TwistedDescentV7_122
import Mathlib.AlgebraicTopology.SimplicialSet.KanComplex
import Mathlib.Tactic.FinCases
import Mathlib.AlgebraicTopology.SingularSet

/-! Horn descent for the actual incidence nerve.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7122
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite
set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
set_option warningAsError true
noncomputable section
open scoped Classical

local notation "P₂" => (ℤ × ℤ)
local notation "tr₂" => SelectedV7120Triangle
local notation "tet₂" => SelectedV7120Tetra
local notation "N₂" => selectedV7120Nerve
local notation "D₂" => SelectedV7120Data

variable {n : ℕ} {m : Fin (n+1)}
local notation "Fₙ" => Fin (n+1)

def SelectedV7123Visible (m i j k l : Fin (n+1)) : Prop :=
  ∃ r, r ≠ m ∧ r ≠ i ∧ r ≠ j ∧ r ≠ k ∧ r ≠ l

local notation "Vis" => SelectedV7123Visible

def selectedV7123Tuple (i j k l : Fₙ) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l) :
    Fin 4 →o Fₙ where
  toFun x := if x = 0 then i else if x = 1 then j else if x = 2 then k else l
  monotone' := by
    intro x y h
    dsimp only
    have a : (0 : Fin 4).val = 0 := rfl
    have b : (1 : Fin 4).val = 1 := rfl
    have c : (2 : Fin 4).val = 2 := rfl
    split_ifs <;> omega

def selectedV7123Point (i j k l : Fₙ) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l)
    (t : Vis m i j k l) : (Λ[n,m] : SSet.{0}).obj (op ⦋3⦌) := by
  let f : ⦋3⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk (selectedV7123Tuple i j k l u v w)
  refine ⟨stdSimplex.objEquiv.symm f,?_⟩
  rw [mem_horn_iff]
  obtain ⟨r,a,b,c,d,e⟩ := t
  intro z
  have h := Set.eq_univ_iff_forall.mp z r
  rcases h with ⟨x,hx⟩|h
  · change selectedV7123Tuple i j k l u v w x = r at hx
    change (if x = 0 then i else if x = 1 then j else if x = 2 then k else l) = r at hx
    split_ifs at hx <;> exact absurd hx.symm (by assumption)
  · exact a h

variable (σ : (Λ[n,m] : SSet.{0}) ⟶ N₂)

def selectedV7123Read (i j k l : Fₙ) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l)
    (t : Vis m i j k l) : D₂ (Fin 4) :=
  σ.app _ (selectedV7123Point i j k l u v w t)

def selectedV7123Edge (i j : Fₙ) : ℤ :=
  if h : i ≤ j ∧ Vis m i j j j then
    (selectedV7123Read σ i j j j h.1 le_rfl le_rfl h.2).val.1 0 1 else 0

def selectedV7123Face (i j k : Fₙ) : P₂ :=
  if h : i ≤ j ∧ j ≤ k ∧ Vis m i j k k then
    (selectedV7123Read σ i j k k h.1 h.2.1 le_rfl h.2.2).val.2 0 1 2 else 0

def selectedV7123Value {d : ℕ} (x : (Λ[n,m] : SSet.{0}).obj (op ⦋d⦌)) :
    D₂ (Fin (d+1)) := σ.app _ x

local notation "idx" => stdSimplex.asOrderHom
local notation "ev₃" => selectedV7123Value

theorem selectedV7123Omit {d : ℕ} (x : (Λ[n,m] : SSet.{0}).obj (op ⦋d⦌))
    (i j k l : Fin (d+1)) :
    Vis m (idx x.val i) (idx x.val j) (idx x.val k) (idx x.val l) := by
  have h := (mem_horn_iff m x.val).mp x.property
  rw [ne_eq,Set.eq_univ_iff_forall] at h
  obtain ⟨r,t⟩ := not_forall.mp h
  exact ⟨r,fun e => t (.inr e),fun e => t (.inl ⟨i,e.symm⟩),
    fun e => t (.inl ⟨j,e.symm⟩),fun e => t (.inl ⟨k,e.symm⟩),
    fun e => t (.inl ⟨l,e.symm⟩)⟩

theorem selectedV7123Natural {d : ℕ} (x : (Λ[n,m] : SSet.{0}).obj (op ⦋d⦌))
    (i j k l : Fin (d+1)) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l) :
    selectedV7123Read σ _ _ _ _ ((idx x.val).monotone u) ((idx x.val).monotone v)
      ((idx x.val).monotone w) (selectedV7123Omit x i j k l) =
      selectedV7120Pull (selectedV7123Tuple i j k l u v w) (ev₃ σ x) := by
  let f : ⦋3⦌ ⟶ ⦋d⦌ := SimplexCategory.Hom.mk (selectedV7123Tuple i j k l u v w)
  have h : selectedV7123Point _ _ _ _ ((idx x.val).monotone u) ((idx x.val).monotone v)
      ((idx x.val).monotone w) (selectedV7123Omit x i j k l) =
      (Λ[n,m] : SSet.{0}).map f.op x := by
    apply Subtype.ext
    apply stdSimplex.objEquiv.injective
    ext a
    fin_cases a <;> rfl
  unfold selectedV7123Read
  rw [h]
  exact ConcreteCategory.congr_hom (σ.naturality f.op) x

theorem selectedV7123Edges {d : ℕ} (x : (Λ[n,m] : SSet.{0}).obj (op ⦋d⦌))
    (i j : Fin (d+1)) (u : i ≤ j) :
    selectedV7123Edge σ (idx x.val i) (idx x.val j) = (ev₃ σ x).val.1 i j := by
  rw [selectedV7123Edge,dif_pos ⟨(idx x.val).monotone u,selectedV7123Omit x i j j j⟩,
    selectedV7123Natural σ x i j j j u le_rfl le_rfl]
  rfl

theorem selectedV7123Faces {d : ℕ} (x : (Λ[n,m] : SSet.{0}).obj (op ⦋d⦌))
    (i j k : Fin (d+1)) (u : i ≤ j) (v : j ≤ k) :
    selectedV7123Face σ (idx x.val i) (idx x.val j) (idx x.val k) = (ev₃ σ x).val.2 i j k := by
  rw [selectedV7123Face,dif_pos ⟨(idx x.val).monotone u,(idx x.val).monotone v,
    selectedV7123Omit x i j k k⟩,selectedV7123Natural σ x i j k k u v le_rfl]
  rfl

theorem selectedV7123Local (i j k l : Fₙ) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l)
    (t : Vis m i j k l) :
    let g := selectedV7123Edge σ
    let a := selectedV7123Face σ
    tr₂ (g i j) (g j k) (g i k) (a i j k) ∧
    tet₂ (g i j) (a i j k) (a i k l) (a j k l) (a i j l) := by
  let x := selectedV7123Point i j k l u v w t
  let y := ev₃ σ x
  have q := y.property.2.2.1 0 1 2 (by decide) (by decide)
  have z := y.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  unfold y at q z
  rw [← selectedV7123Edges σ x 0 1 (by decide),← selectedV7123Edges σ x 1 2 (by decide),
    ← selectedV7123Edges σ x 0 2 (by decide),← selectedV7123Faces σ x 0 1 2 (by decide) (by decide)] at q
  rw [← selectedV7123Edges σ x 0 1 (by decide),← selectedV7123Faces σ x 0 1 2 (by decide) (by decide),
    ← selectedV7123Faces σ x 0 2 3 (by decide) (by decide),← selectedV7123Faces σ x 1 2 3 (by decide) (by decide),
    ← selectedV7123Faces σ x 0 1 3 (by decide) (by decide)] at z
  exact ⟨q,z⟩

def SelectedV7123Solved (m : Fₙ) (g : Fₙ → Fₙ → ℤ) (a : Fₙ → Fₙ → Fₙ → P₂) : Prop :=
  ∃ (b : Fₙ → Fₙ → ℤ) (c : Fₙ → Fₙ → Fₙ → P₂),
    (∀ i j, i < j → Vis m i j j j → b i j = g i j) ∧
    (∀ i j k, i < j → j < k → Vis m i j k k → c i j k = a i j k) ∧
    (∀ i j k, i < j → j < k → tr₂ (b i j) (b j k) (b i k) (c i j k)) ∧
    ∀ i j k l, i < j → j < k → k < l → tet₂ (b i j) (c i j k) (c i k l) (c j k l) (c i j l)

theorem selectedV7123Normalize (b : Fₙ → Fₙ → ℤ) (c : Fₙ → Fₙ → Fₙ → P₂)
    (h : ∀ i j k, i < j → j < k → tr₂ (b i j) (b j k) (b i k) (c i j k))
    (t : ∀ i j k l, i < j → j < k → k < l → tet₂ (b i j) (c i j k) (c i k l) (c j k l) (c i j l)) :
    ∃ q : D₂ Fₙ, (∀ i j, i < j → q.val.1 i j = b i j) ∧
      (∀ i j k, i < j → j < k → q.val.2 i j k = c i j k) := by
  let g := fun i j => if i < j then b i j else 0
  let a := fun i j k => if i < j ∧ j < k then c i j k else 0
  have e (i j : Fₙ) (u : j ≤ i) : g i j = 0 := if_neg (not_lt.mpr u)
  have f (i j k : Fₙ) (u : j ≤ i ∨ k ≤ j) : a i j k = 0 := if_neg (by omega)
  have r (i j k : Fₙ) (u : i ≤ j) (v : j ≤ k) :
      tr₂ (g i j) (g j k) (g i k) (a i j k) := by
    rcases u.eq_or_lt with rfl|u
    · rw [e _ _ le_rfl,f _ _ _ (.inl le_rfl)]
      simp [SelectedV7120Triangle]
    rcases v.eq_or_lt with rfl|v
    · rw [e j j le_rfl,f _ _ _ (.inr le_rfl)]
      simp [SelectedV7120Triangle]
    simpa only [g,a,if_pos u,if_pos v,if_pos (u.trans v),if_pos (And.intro u v)] using h i j k u v
  refine ⟨⟨(g,a),e,f,r,?_⟩,fun i j u => if_pos u,fun i j k u v => if_pos ⟨u,v⟩⟩
  intro i j k l u v w
  change tet₂ (g i j) (a i j k) (a i k l) (a j k l) (a i j l)
  rcases u.eq_or_lt with rfl|u
  · rw [e _ _ le_rfl,f i i k (.inl le_rfl),f i i l (.inl le_rfl)]
    simp [SelectedV7120Tetra,selectedV7120Act]
  rcases v.eq_or_lt with rfl|v
  · rw [f i j j (.inr le_rfl),f j j l (.inl le_rfl)]
    unfold SelectedV7120Tetra selectedV7120Act
    split <;> simp
  rcases w.eq_or_lt with rfl|w
  · rw [f i k k (.inr le_rfl),f j k k (.inr le_rfl)]
    unfold SelectedV7120Tetra selectedV7120Act
    split <;> simp
  simpa [g,a,u,v,w,u.trans v,v.trans w] using t i j k l u v w

theorem selectedV7123Extend
    (s : SelectedV7123Solved m (selectedV7123Edge σ) (selectedV7123Face σ)) :
    ∃ τ : Δ[n] ⟶ N₂, Λ[n,m].ι ≫ τ = σ := by
  obtain ⟨b,c,bh,ch,h,t⟩ := s
  obtain ⟨q,qb,qc⟩ := selectedV7123Normalize b c h t
  let τ : Δ[n] ⟶ N₂ := {
    app := fun _ => TypeCat.ofHom (fun x => selectedV7120Pull (idx x) q)
    naturality := by intros; rfl }
  refine ⟨τ,?_⟩
  apply NatTrans.ext
  funext X
  obtain ⟨⟨d⟩⟩ := X
  apply ConcreteCategory.hom_ext
  intro x
  change selectedV7120Pull (idx x.val) q = ev₃ σ x
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    let f := idx x.val
    change q.val.1 (f i) (f j) = (ev₃ σ x).val.1 i j
    rcases le_total i j with u|u
    · rw [← selectedV7123Edges σ x i j u]
      rcases (f.monotone u).eq_or_lt with v|v
      · change q.val.1 (f i) (f j) = selectedV7123Edge σ (f i) (f j)
        rw [← v,q.property.1 _ _ le_rfl]
        exact ((selectedV7123Edges σ x i i le_rfl).trans ((ev₃ σ x).property.1 _ _ le_rfl)).symm
      exact (qb _ _ v).trans (bh _ _ v (selectedV7123Omit x i j j j))
    exact (q.property.1 _ _ (f.monotone u)).trans ((ev₃ σ x).property.1 _ _ u).symm
  · funext i j k
    let f := idx x.val
    change q.val.2 (f i) (f j) (f k) = (ev₃ σ x).val.2 i j k
    by_cases u : i ≤ j
    · by_cases v : j ≤ k
      · rw [← selectedV7123Faces σ x i j k u v]
        change q.val.2 (f i) (f j) (f k) = selectedV7123Face σ (f i) (f j) (f k)
        rcases (f.monotone u).eq_or_lt with z|z
        · rw [← z,q.property.2.1 _ _ _ (.inl le_rfl)]
          exact ((selectedV7123Faces σ x i i k le_rfl (u.trans v)).trans
            ((ev₃ σ x).property.2.1 _ _ _ (.inl le_rfl))).symm
        rcases (f.monotone v).eq_or_lt with y|y
        · rw [← y,q.property.2.1 _ _ _ (.inr le_rfl)]
          exact ((selectedV7123Faces σ x i j j u le_rfl).trans
            ((ev₃ σ x).property.2.1 _ _ _ (.inr le_rfl))).symm
        exact (qc _ _ _ z y).trans (ch _ _ _ z y (selectedV7123Omit x i j k k))
      have w := le_of_not_ge v
      exact (q.property.2.1 _ _ _ (.inr (f.monotone w))).trans
        ((ev₃ σ x).property.2.1 _ _ _ (.inr w)).symm
    have w := le_of_not_ge u
    exact (q.property.2.1 _ _ _ (.inl (f.monotone w))).trans
      ((ev₃ σ x).property.2.1 _ _ _ (.inl w)).symm

theorem selectedV7123Two (p : Fin 3) (g : Fin 3 → Fin 3 → ℤ) (a : Fin 3 → Fin 3 → Fin 3 → P₂) :
    SelectedV7123Solved (n := 2) p g a := by
  have aux (x y z : ℤ) (u : tr₂ x y z 0)
      (e : p ≠ 2 → x = g 0 1) (f : p ≠ 0 → y = g 1 2) (d : p ≠ 1 → z = g 0 2) :
      SelectedV7123Solved (n := 2) p g a := by
    refine ⟨fun i j => if i = 1 then y else if j = 1 then x else z,fun _ _ _ => 0,?_,?_,?_,?_⟩
    · rintro i j h ⟨r,b,c,k,_,_⟩
      have t := (show ∀ i j : Fin 3, i < j → (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 2) ∨ (i = 0 ∧ j = 2) from by decide) i j h
      rcases t with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · exact e ((show ∀ p r : Fin 3, r ≠ p → r ≠ 0 → r ≠ 1 → p ≠ 2 from by decide) p r b c k)
      · exact f ((show ∀ p r : Fin 3, r ≠ p → r ≠ 1 → r ≠ 2 → p ≠ 0 from by decide) p r b c k)
      · exact d ((show ∀ p r : Fin 3, r ≠ p → r ≠ 0 → r ≠ 2 → p ≠ 1 from by decide) p r b c k)
    · rintro i j k h v ⟨r,b,c,l,o,_⟩
      omega
    · intro i j k h v
      have t := (show ∀ i j k : Fin 3, i < j → j < k → i = 0 ∧ j = 1 ∧ k = 2 from by decide) i j k h v
      obtain ⟨rfl,rfl,rfl⟩ := t
      exact u
    · intros
      omega
  have t : p = 0 ∨ p = 1 ∨ p = 2 := by omega
  rcases t with rfl|rfl|rfl
  · obtain ⟨y,h,_⟩ := (selectedV7121Horns (g 0 1) (g 0 2) 0).2.1
    exact aux _ _ _ h (fun _ => rfl) (fun h => (h rfl).elim) (fun _ => rfl)
  · obtain ⟨z,h,_⟩ := (selectedV7121Horns (g 0 1) (g 1 2) 0).1
    exact aux _ _ _ h (fun _ => rfl) (fun _ => rfl) (fun h => (h rfl).elim)
  · obtain ⟨x,h,_⟩ := (selectedV7121Horns (g 1 2) (g 0 2) 0).2.2
    exact aux _ _ _ h (fun h => (h rfl).elim) (fun _ => rfl) (fun _ => rfl)

theorem selectedV7123Three (p : Fin 4) (g : Fin 4 → Fin 4 → ℤ)
    (a : Fin 4 → Fin 4 → Fin 4 → P₂)
    (h : ∀ i j k, i < j → j < k → SelectedV7123Visible (n := 3) p i j k k →
      tr₂ (g i j) (g j k) (g i k) (a i j k)) :
    SelectedV7123Solved (n := 3) p g a := by
  have aux (x y z w : P₂)
      (u : tr₂ (g 0 1) (g 1 2) (g 0 2) x)
      (v : tr₂ (g 0 2) (g 2 3) (g 0 3) y)
      (r : tr₂ (g 1 2) (g 2 3) (g 1 3) z)
      (s : tr₂ (g 0 1) (g 1 3) (g 0 3) w)
      (t : tet₂ (g 0 1) x y z w)
      (hx : p ≠ 3 → x = a 0 1 2) (hy : p ≠ 1 → y = a 0 2 3)
      (hz : p ≠ 0 → z = a 1 2 3) (hw : p ≠ 2 → w = a 0 1 3) :
      SelectedV7123Solved (n := 3) p g a := by
    have m3 (i j k : Fin 4) (b : i < j) (c : j < k) :
        (i = 0 ∧ j = 1 ∧ k = 2) ∨ (i = 0 ∧ j = 2 ∧ k = 3) ∨
        (i = 1 ∧ j = 2 ∧ k = 3) ∨ (i = 0 ∧ j = 1 ∧ k = 3) := by omega
    refine ⟨g,fun i j k => if i = 1 then z else if j = 2 then y else if k = 2 then x else w,
      fun _ _ _ _ => rfl,?_,?_,?_⟩
    · rintro i j k b c ⟨d,e,f,o,l,_⟩
      rcases m3 i j k b c with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
      · exact hx ((show ∀ p d : Fin 4, d ≠ p → d ≠ 0 → d ≠ 1 → d ≠ 2 → p ≠ 3 from by decide) p d e f o l)
      · exact hy ((show ∀ p d : Fin 4, d ≠ p → d ≠ 0 → d ≠ 2 → d ≠ 3 → p ≠ 1 from by decide) p d e f o l)
      · exact hz ((show ∀ p d : Fin 4, d ≠ p → d ≠ 1 → d ≠ 2 → d ≠ 3 → p ≠ 0 from by decide) p d e f o l)
      · exact hw ((show ∀ p d : Fin 4, d ≠ p → d ≠ 0 → d ≠ 1 → d ≠ 3 → p ≠ 2 from by decide) p d e f o l)
    · intro i j k b c
      rcases m3 i j k b c with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
      · exact u
      · exact v
      · exact r
      · exact s
    · intro i j k l b c d
      have e := (show ∀ i j k l : Fin 4, i < j → j < k → k < l → i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3 from by decide) i j k l b c d
      obtain ⟨rfl,rfl,rfl,rfl⟩ := e
      exact t
  have u (k : 3 ≠ p) := h 0 1 2 (by decide) (by decide) ⟨3,k,by decide,by decide,by decide,by decide⟩
  have v (k : 1 ≠ p) := h 0 2 3 (by decide) (by decide) ⟨1,k,by decide,by decide,by decide,by decide⟩
  have r (k : 0 ≠ p) := h 1 2 3 (by decide) (by decide) ⟨0,k,by decide,by decide,by decide,by decide⟩
  have s (k : 2 ≠ p) := h 0 1 3 (by decide) (by decide) ⟨2,k,by decide,by decide,by decide,by decide⟩
  have e : p = 3 ∨ p = 1 ∨ p = 0 ∨ p = 2 := by omega
  rcases e with rfl|rfl|rfl|rfl
  · obtain ⟨b,⟨hb,ht⟩,_⟩ := selectedV7122First
      (g 0 1) (g 1 2) (g 2 3) (g 0 2) (g 1 3) (g 0 3) _ _ _
      (v (by decide)) (r (by decide)) (s (by decide))
    exact aux _ _ _ _ hb (v (by decide)) (r (by decide)) (s (by decide)) ht
      (fun h => (h rfl).elim) (fun _ => rfl) (fun _ => rfl) (fun _ => rfl)
  · obtain ⟨b,⟨hb,ht⟩,_⟩ := selectedV7122Second
      (g 0 1) (g 1 2) (g 2 3) (g 0 2) (g 1 3) (g 0 3) _ _ _
      (u (by decide)) (r (by decide)) (s (by decide))
    exact aux _ _ _ _ (u (by decide)) hb (r (by decide)) (s (by decide)) ht
      (fun _ => rfl) (fun h => (h rfl).elim) (fun _ => rfl) (fun _ => rfl)
  · obtain ⟨b,⟨hb,ht⟩,_⟩ := selectedV7122Third
      (g 0 1) (g 1 2) (g 2 3) (g 0 2) (g 1 3) (g 0 3) _ _ _
      (u (by decide)) (v (by decide)) (s (by decide))
    exact aux _ _ _ _ (u (by decide)) (v (by decide)) hb (s (by decide)) ht
      (fun _ => rfl) (fun _ => rfl) (fun h => (h rfl).elim) (fun _ => rfl)
  · obtain ⟨b,⟨hb,ht⟩,_⟩ := selectedV7121Fourth
      (g 0 1) (g 1 2) (g 2 3) (g 0 2) (g 1 3) (g 0 3) _ _ _
      (u (by decide)) (v (by decide)) (r (by decide))
    exact aux _ _ _ _ (u (by decide)) (v (by decide)) (r (by decide)) hb ht
      (fun _ => rfl) (fun _ => rfl) (fun _ => rfl) (fun h => (h rfl).elim)

theorem selectedV7123Four (p : Fin 5) (g : Fin 5 → Fin 5 → ℤ)
    (a : Fin 5 → Fin 5 → Fin 5 → P₂)
    (h : ∀ i j k, i < j → j < k → SelectedV7123Visible (n := 4) p i j k k →
      tr₂ (g i j) (g j k) (g i k) (a i j k))
    (t : ∀ i j k l, i < j → j < k → k < l → SelectedV7123Visible (n := 4) p i j k l →
      tet₂ (g i j) (a i j k) (a i k l) (a j k l) (a i j l)) :
    SelectedV7123Solved (n := 4) p g a := by
  have tri (i j k : Fin 5) (b : i < j) (c : j < k) :=
    h i j k b c ((show ∀ x y z w : Fin 5, SelectedV7123Visible (n := 4) x y z w w from by
      unfold SelectedV7123Visible
      decide) p i j k)
  refine ⟨g,a,fun _ _ _ _ => rfl,fun _ _ _ _ _ _ => rfl,tri,?_⟩
  intro i j k l u v w
  have q := selectedV7122FourHorn (g 0 1) (g 1 2) (g 0 2)
    (a 0 1 2) (a 0 2 3) (a 1 2 3) (a 0 1 3) (a 0 2 4)
    (a 1 2 4) (a 0 1 4) (a 0 3 4) (a 1 3 4) (a 2 3 4)
    (tri 0 1 2 (by decide) (by decide))
  have h0 (e : 0 ≠ p) := t 1 2 3 4 (by decide) (by decide) (by decide) ⟨0,e,by decide,by decide,by decide,by decide⟩
  have h1 (e : 1 ≠ p) := t 0 2 3 4 (by decide) (by decide) (by decide) ⟨1,e,by decide,by decide,by decide,by decide⟩
  have h2 (e : 2 ≠ p) := t 0 1 3 4 (by decide) (by decide) (by decide) ⟨2,e,by decide,by decide,by decide,by decide⟩
  have h3 (e : 3 ≠ p) := t 0 1 2 4 (by decide) (by decide) (by decide) ⟨3,e,by decide,by decide,by decide,by decide⟩
  have h4 (e : 4 ≠ p) := t 0 1 2 3 (by decide) (by decide) (by decide) ⟨4,e,by decide,by decide,by decide,by decide⟩
  have z := (show ∀ i j k l : Fin 5, i < j → j < k → k < l → (i = 1 ∧ j = 2 ∧ k = 3 ∧ l = 4) ∨
      (i = 0 ∧ j = 2 ∧ k = 3 ∧ l = 4) ∨
      (i = 0 ∧ j = 1 ∧ k = 3 ∧ l = 4) ∨
      (i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 4) ∨
      (i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3) from by decide) i j k l u v w
  rcases z with ⟨rfl,rfl,rfl,rfl⟩|⟨rfl,rfl,rfl,rfl⟩|⟨rfl,rfl,rfl,rfl⟩|⟨rfl,rfl,rfl,rfl⟩|⟨rfl,rfl,rfl,rfl⟩
  · by_cases e : 0 = p
    · exact q.1 (h1 (by rw [← e]; decide)) (h2 (by rw [← e]; decide)) (h3 (by rw [← e]; decide)) (h4 (by rw [← e]; decide))
    exact h0 e
  · by_cases e : 1 = p
    · exact q.2.1 (h0 (by rw [← e]; decide)) (h2 (by rw [← e]; decide)) (h3 (by rw [← e]; decide)) (h4 (by rw [← e]; decide))
    exact h1 e
  · by_cases e : 2 = p
    · exact q.2.2.1 (h0 (by rw [← e]; decide)) (h1 (by rw [← e]; decide)) (h3 (by rw [← e]; decide)) (h4 (by rw [← e]; decide))
    exact h2 e
  · by_cases e : 3 = p
    · exact q.2.2.2.1 (h0 (by rw [← e]; decide)) (h1 (by rw [← e]; decide)) (h2 (by rw [← e]; decide)) (h4 (by rw [← e]; decide))
    exact h3 e
  · by_cases e : 4 = p
    · exact q.2.2.2.2 (h0 (by rw [← e]; decide)) (h1 (by rw [← e]; decide)) (h2 (by rw [← e]; decide)) (h3 (by rw [← e]; decide))
    exact h4 e

theorem selectedV7123Solve (p : Fₙ) (g : Fₙ → Fₙ → ℤ) (a : Fₙ → Fₙ → Fₙ → P₂)
    (h : ∀ i j k, i < j → j < k → Vis p i j k k →
      tr₂ (g i j) (g j k) (g i k) (a i j k))
    (t : ∀ i j k l, i < j → j < k → k < l → Vis p i j k l →
      tet₂ (g i j) (a i j k) (a i k l) (a j k l) (a i j l)) :
    SelectedV7123Solved p g a := by
  by_cases b : n ≤ 1
  · exact ⟨g,a,fun _ _ _ _ => rfl,fun _ _ _ _ _ _ => rfl,by intros; omega,by intros; omega⟩
  have w : n = 2 ∨ n = 3 ∨ n = 4 ∨ 5 ≤ n := by omega
  rcases w with rfl|rfl|rfl|w
  · exact selectedV7123Two p g a
  · exact selectedV7123Three p g a h
  · exact selectedV7123Four p g a h t
  exact ⟨g,a,fun _ _ _ _ => rfl,fun _ _ _ _ _ _ => rfl,
    fun i j k u v => h i j k u v (selectedV7122High w p i j k k),
    fun i j k l u v r => t i j k l u v r (selectedV7122High w p i j k l)⟩

theorem selectedV7123Fill : ∃ τ : Δ[n] ⟶ N₂, Λ[n,m].ι ≫ τ = σ := by
  apply selectedV7123Extend σ
  apply selectedV7123Solve
  · exact fun i j k u v r => (selectedV7123Local σ i j k k u.le v.le le_rfl r).1
  · exact fun i j k l u v w r => (selectedV7123Local σ i j k l u.le v.le w.le r).2

open SSet.modelCategoryQuillen CategoryTheory.Limits
open scoped SSet.modelCategoryQuillen

theorem selectedV7123Kan : SSet.KanComplex N₂ := by
  change HomotopicalAlgebra.Fibration (terminal.from N₂)
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨d,⟨p⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨τ,h⟩ := selectedV7123Fill f
  exact CommSq.HasLift.mk' { l := τ, fac_left := h, fac_right := Subsingleton.elim _ _ }

open Kuu.F112.Physical

/-- Twisted differential on the dual graph, in the two local coordinates. -/
def selectedV7123Cob (a : Polygon → ℤ) (e : Edge) : ℤ :=
  a (faceAt e false) + a (faceAt e true)

local notation "δ₀" => selectedV7123Cob

theorem selectedV7123Cover : ∀ t : Triangle, ∃ o : OrigEdge, (incidentFaces o).1 = t ∨ (incidentFaces o).2 = t := by
  decide

theorem selectedV7123Double (p : Polygon) :
    ∃ e f g : Edge, ∀ a : Polygon → ℤ, δ₀ a e + δ₀ a f - δ₀ a g = 2 * a p := by
  cases p with
  | hexagon t =>
    obtain ⟨o,u⟩ := selectedV7123Cover t
    obtain ⟨f,g,b,c,d⟩ := selectedV7122Odd o
    rcases u with u|u
    · refine ⟨.cross o,f,g,?_⟩
      intro a
      have k : faceAt (.cross o) false = Polygon.hexagon t := congrArg Polygon.hexagon u
      unfold selectedV7123Cob
      rw [← b,c,d,k]
      omega
    · refine ⟨.cross o,g,f,?_⟩
      intro a
      have k : faceAt (.cross o) true = Polygon.hexagon t := congrArg Polygon.hexagon u
      unfold selectedV7123Cob
      rw [← b,c,d,k]
      omega
  | pentagon v =>
    obtain ⟨o,u⟩ := selectedV7122Touch v
    obtain ⟨s,t,b,c⟩ := selectedV7122Corner o
    refine ⟨.around ⟨(endpoints o).1,s⟩,.around ⟨(endpoints o).1,t⟩,.cross o,?_⟩
    intro a
    simp only [selectedV7123Cob,faceAt]
    rw [b,c,u]
    omega

theorem selectedV7123HOne :
    ∃ R : (Edge → ℤ) → Polygon → ℤ,
      (∀ a p, R (δ₀ a) p = 2 * a p) ∧
      ∀ w : Edge → ℤ, (∃ a, δ₀ a = w) ↔
        (∀ p, R w p % 2 = 0) ∧ (∀ e, δ₀ (R w) e = 2 * w e) := by
  choose e f g h using selectedV7123Double
  let R := fun (w : Edge → ℤ) p => w (e p) + w (f p) - w (g p)
  have k (a : Polygon → ℤ) (p : Polygon) : R (δ₀ a) p = 2 * a p := h p a
  refine ⟨R,k,?_⟩
  intro w
  constructor
  · rintro ⟨a,rfl⟩
    constructor
    · intro p
      rw [k]
      omega
    · intro i
      unfold selectedV7123Cob
      change R (δ₀ a) (faceAt i false) + R (δ₀ a) (faceAt i true) = _
      rw [k,k]
      omega
  · rintro ⟨u,v⟩
    refine ⟨fun p => R w p / 2,?_⟩
    funext i
    have l := u (faceAt i false)
    have r := u (faceAt i true)
    have t := v i
    unfold selectedV7123Cob at t ⊢
    dsimp only
    omega

theorem selectedV7123Torsion (z : ℤ) :
    (∃ a, δ₀ a = fun _ => z) ↔ z % 2 = 0 := by
  constructor
  · rintro ⟨a,h⟩
    obtain ⟨e,f,g,k⟩ := selectedV7123Double (.pentagon .north)
    have t := k a
    rw [h] at t
    dsimp only at t
    omega
  · intro h
    refine ⟨fun _ => z / 2,?_⟩
    funext e
    change z / 2 + z / 2 = z
    omega

theorem selectedV7123LoopProduct (g h i : ℤ) (a : P₂) (u : tr₂ g h i a) :
    selectedV7120Parity i = xor (selectedV7120Parity g) (selectedV7120Parity h) := by
  rw [← selectedV7121Parity]
  apply (selectedV7120Paths i (g+h)).mp
  refine ⟨-a,?_⟩
  unfold SelectedV7120Triangle at u ⊢
  rw [map_neg]
  omega

theorem selectedV7123SphereProduct (x y z : ℤ) :
    tet₂ 0 (selectedV7120Vector x) (selectedV7120Vector y)
      (selectedV7120Vector z) 0 ↔ x+y = z := by
  have t : selectedV7120Vector x + selectedV7120Vector y = selectedV7120Vector (x+y) := by
    change (-x + -y,x+y) = (-(x+y),x+y)
    exact Prod.ext (by dsimp; omega) rfl
  unfold SelectedV7120Tetra
  rw [t,(selectedV7120Action 0 0 (selectedV7120Vector z) 0).1,add_zero]
  exact ⟨fun h => congrArg Prod.snd h,fun h => congrArg selectedV7120Vector h⟩

/-- The extension realizes on the nose and is compatible with the
unit of the realization / singular adjunction in every dimension. -/
theorem selectedV7123Realize (f : (Λ[n,m] : SSet.{0}) ⟶ N₂) :
    ∃ τ : Δ[n] ⟶ N₂, Λ[n,m].ι ≫ τ = f ∧
      SSet.toTop.map Λ[n,m].ι ≫ SSet.toTop.map τ = SSet.toTop.map f ∧
      Λ[n,m].ι ≫ τ ≫ sSetTopAdj.unit.app N₂ =
        sSetTopAdj.unit.app (Λ[n,m] : SSet.{0}) ≫ TopCat.toSSet.map (SSet.toTop.map f) := by
  obtain ⟨τ,h⟩ := selectedV7123Fill f
  refine ⟨τ,h,?_,?_⟩
  · rw [← Functor.map_comp,h]
  · rw [← Category.assoc,h]
    exact sSetTopAdj.unit.naturality f

/-- Pulling back along a homomorphism changes the cocycle by a
coboundary precisely under the same test when the comparison splits. -/
theorem selectedV7123Invariant {G H : Type} [Group G] [Group H]
    (e : G ≃* H) (p : H → Bool) (hp : ∀ x y, p (x*y) = xor (p x) (p y)) :
    SelectedV7122Lift (p ∘ e) ↔ SelectedV7122Lift p := by
  have t (x y : G) : (p ∘ e) (x*y) = xor ((p ∘ e) x) ((p ∘ e) y) := by
    simp only [Function.comp_apply,map_mul,hp]
  rw [← selectedV7122Criterion _ t,← selectedV7122Criterion p hp]
  exact selectedV7122Retract e.toMonoidHom e.symm.toMonoidHom e.apply_symm_apply p 1

open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.QiC60SharedEdgeV7119


section Diagram
variable {J : Type} [Category.{0} J] {X Y Z : J ⥤ (SimplexCategoryᵒᵖ ⥤ SSet.{0})}

theorem selectedV7123Diagram (u : X ⟶ Y)
    (test : ∀ j, SelectedV7118Tests (u.app j))
    (complete : ∀ j, SelectedV7119Complete (Z.obj j))
    (f : X ⟶ Z) : ∃! g : Y ⟶ Z, u ≫ g = f := by
  have h (j : J) : ∃ g : Y.obj j ⟶ Z.obj j, u.app j ≫ g = f.app j :=
    ((complete j) _ (test j)).2 (f.app j)
  choose a e using h
  have k {i j : J} (b : i ⟶ j) : Y.map b ≫ a j = a i ≫ Z.map b := by
    apply ((complete j) _ (test i)).1
    change u.app i ≫ Y.map b ≫ a j = u.app i ≫ a i ≫ Z.map b
    rw [← Category.assoc,← u.naturality,Category.assoc,e,← Category.assoc,e,f.naturality]
  let g : Y ⟶ Z := { app := a, naturality := fun _ _ b => k b }
  refine ⟨g,?_ ,?_⟩
  · apply NatTrans.ext
    funext j
    exact e j
  · intro t w
    apply NatTrans.ext
    funext j
    apply ((complete j) _ (test j)).1
    exact (congrArg (fun v : X ⟶ Z => v.app j) w).trans (e j).symm

theorem selectedV7123DiagramEquiv (u : X ⟶ Y) (v : X ⟶ Z)
    (hu : ∀ j, SelectedV7118Tests (u.app j))
    (hv : ∀ j, SelectedV7118Tests (v.app j))
    (cy : ∀ j, SelectedV7119Complete (Y.obj j))
    (cz : ∀ j, SelectedV7119Complete (Z.obj j)) :
    ∃ e : Y ≅ Z, u ≫ e.hom = v ∧ v ≫ e.inv = u := by
  obtain ⟨g,a,_⟩ := selectedV7123Diagram u hu cz v
  obtain ⟨r,b,_⟩ := selectedV7123Diagram v hv cy u
  have k : g ≫ r = 𝟙 Y := by
    obtain ⟨_,_,w⟩ := selectedV7123Diagram u hu cy u
    exact (w (g ≫ r) (by change u ≫ g ≫ r = u; rw [← Category.assoc,a,b])).trans (w (𝟙 Y) (Category.comp_id _)).symm
  have l : r ≫ g = 𝟙 Z := by
    obtain ⟨_,_,w⟩ := selectedV7123Diagram v hv cz v
    exact (w (r ≫ g) (by change v ≫ r ≫ g = v; rw [← Category.assoc,b,a])).trans (w (𝟙 Z) (Category.comp_id _)).symm
  exact ⟨⟨g,r,k,l⟩,a,b⟩
end Diagram

/-- The triangle defect prevents extending the signed graph differential
through the same triangular attaching maps over the integers. -/
theorem selectedV7123Obstruction (p : Polygon) :
    ∃ e f g : Edge, (∀ a, δ₀ a e + δ₀ a f - δ₀ a g = 2 * a p) ∧
      ¬ (∀ a, δ₀ a e + δ₀ a f - δ₀ a g = 0) := by
  obtain ⟨e,f,g,h⟩ := selectedV7123Double p
  refine ⟨e,f,g,h,?_⟩
  intro t
  have k := (h (fun _ => 1)).symm.trans (t (fun _ => 1))
  exact (by decide : (2 : ℤ) * 1 ≠ 0) k

section Transport
variable {G H : Type} [Group G] [Group H]

/-- An explicit cochain witness relating two presentations of a
signed 3-class. No quotient of histories is introduced. -/
def SelectedV7123Witness (p : G → Bool) (k l : G → G → G → ℤ) : Prop :=
  ∃ b : G → G → ℤ, ∀ x y z, selectedV7121Diff p b x y z = k x y z - l x y z

theorem selectedV7123Transfer (e : G ≃* H) (p : H → Bool) (k l : H → H → H → ℤ) :
    SelectedV7123Witness (p ∘ e) (fun x y z => k (e x) (e y) (e z))
      (fun x y z => l (e x) (e y) (e z)) ↔ SelectedV7123Witness p k l := by
  constructor
  · rintro ⟨b,h⟩
    refine ⟨fun x y => b (e.symm x) (e.symm y),?_⟩
    intro x y z
    simpa only [selectedV7121Diff,Function.comp_apply,map_mul,
      MulEquiv.apply_symm_apply] using h (e.symm x) (e.symm y) (e.symm z)
  · rintro ⟨b,h⟩
    refine ⟨fun x y => b (e x) (e y),?_⟩
    intro x y z
    simpa only [selectedV7121Diff,Function.comp_apply,map_mul] using h (e x) (e y) (e z)

theorem selectedV7123Detect (p : G → Bool) (hp : ∀ x y, p (x*y) = xor (p x) (p y))
    (u v : ℤ) :
    SelectedV7123Witness p
      (fun x y z => selectedV7120Class u (p x) (p y) (p z))
      (fun x y z => selectedV7120Class v (p x) (p y) (p z)) ↔
      (u-v) % 2 = 0 ∨ SelectedV7122Lift p := by
  rw [← selectedV7122Classify p hp]
  unfold SelectedV7123Witness SelectedV7121Exact
  have t (x y z : Bool) :
      selectedV7120Class u x y z - selectedV7120Class v x y z =
        selectedV7120Class (u-v) x y z := by
    unfold selectedV7120Class
    split <;> simp
  simp only [t]
end Transport

/-- Complete degree-three computation for the parity group with the
sign action. This is distinct from cohomology of the dual graph. -/
def selectedV7123Index (k : Bool → Bool → Bool → ℤ) : ℤ :=
  k true true true + k false false true + k true false false

def selectedV7123Correction (k : Bool → Bool → Bool → ℤ) (x y : Bool) : ℤ :=
  if x then (if y then 0 else -k true false false)
  else (if y then k false false true else 0)

theorem selectedV7123Reduce (k : Bool → Bool → Bool → ℤ) (h : SelectedV7120Cocycle k)
    (x y z : Bool) :
    k x y z = selectedV7120Diff (selectedV7123Correction k) x y z +
      selectedV7120Class (selectedV7123Index k) x y z := by
  have a := h false false false false
  have b := h false false true false
  have c := h false false true true
  have d := h true false false true
  have e := h true true false false
  simp [selectedV7120Sign] at a b c d e
  cases x <;> cases y <;> cases z <;>
    simp [selectedV7120Diff,selectedV7120Sign,selectedV7123Correction,
      selectedV7120Class,selectedV7123Index] <;> omega

theorem selectedV7123HThree (k l : Bool → Bool → Bool → ℤ)
    (h : SelectedV7120Cocycle k) (t : SelectedV7120Cocycle l) :
    (∃ b, ∀ x y z, selectedV7120Diff b x y z = k x y z - l x y z) ↔
      selectedV7123Index k % 2 = selectedV7123Index l % 2 := by
  constructor
  · rintro ⟨b,w⟩
    have a := w true true true
    have c := w false false true
    have d := w true false false
    simp [selectedV7120Diff,selectedV7120Sign] at a c d
    unfold selectedV7123Index
    omega
  · intro e
    obtain ⟨b,w⟩ := (selectedV7120Exact (selectedV7123Index k - selectedV7123Index l)).mpr (by omega)
    refine ⟨fun x y => selectedV7123Correction k x y - selectedV7123Correction l x y + b x y,?_⟩
    intro x y z
    rw [selectedV7123Reduce k h x y z,selectedV7123Reduce l t x y z]
    have a := congrFun (congrFun (congrFun w x) y) z
    unfold selectedV7120Diff selectedV7120Sign selectedV7120Class at a ⊢
    dsimp only
    split_ifs at * <;> omega

#print axioms SelectedV7123Visible
#print axioms selectedV7123Tuple
#print axioms selectedV7123Point
#print axioms selectedV7123Read
#print axioms selectedV7123Edge
#print axioms selectedV7123Face
#print axioms selectedV7123Value
#print axioms selectedV7123Omit
#print axioms selectedV7123Natural
#print axioms selectedV7123Edges
#print axioms selectedV7123Faces
#print axioms selectedV7123Local
#print axioms SelectedV7123Solved
#print axioms selectedV7123Normalize
#print axioms selectedV7123Extend
#print axioms selectedV7123Two
#print axioms selectedV7123Three
#print axioms selectedV7123Four
#print axioms selectedV7123Solve
#print axioms selectedV7123Fill
#print axioms selectedV7123Kan
#print axioms selectedV7123Cob
#print axioms selectedV7123Cover
#print axioms selectedV7123Double
#print axioms selectedV7123HOne
#print axioms selectedV7123Torsion
#print axioms selectedV7123LoopProduct
#print axioms selectedV7123SphereProduct
#print axioms selectedV7123Realize
#print axioms selectedV7123Invariant
#print axioms selectedV7123Diagram
#print axioms selectedV7123DiagramEquiv
#print axioms selectedV7123Obstruction
#print axioms SelectedV7123Witness
#print axioms selectedV7123Transfer
#print axioms selectedV7123Detect
#print axioms selectedV7123Index
#print axioms selectedV7123Correction
#print axioms selectedV7123Reduce
#print axioms selectedV7123HThree
end
end KUOS.Architecture.QiC60KanV7123
