import KUOS.Architecture.QiC60KanV7_154

/-! Local choices and reduction of based tetrahedral patches to sphere words.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7155
open KUOS.Architecture.QiC60KanV7154
open KUOS.Architecture.QiC60KanV7153
open KUOS.Architecture.QiC60KanV7152
open KUOS.Architecture.QiC60KanV7151
open KUOS.Architecture.QiC60KanV7150
open KUOS.Architecture.QiC60KanV7149
open KUOS.Architecture.QiC60KanV7148
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7144
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7142
open KUOS.Architecture.QiC60KanV7141
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj


open CategoryTheory.Limits
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "A₂" => selectedV7133Cell
local notation "M₂" => _root_.stdSimplex.map
local notation "R₂" => SelectedV7134Rim




local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Sph₃" => selectedV7124Sphere


local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex


variable {K : SSet.{0}}






local notation "P₅" => selectedV7150Product
local notation "D₈" => selectedV7148Disk
local notation "V₅" => _root_.stdSimplex.vertex
local notation "δ₅" => SimplexCategory.δ
local notation "Q₅" => selectedV7137Square
local notation "F₅" => selectedV7128Face
local notation "J₅" => stdSimplexHomeomorphUnitInterval

def SelectedV7155Flat (q : D₂ 3) : Prop :=
  q.val.1 0 1 = 0 ∧ q.val.1 0 3 = 0 ∧ q.val.1 1 2 = 0 ∧ q.val.1 1 3 = 0 ∧
    q.val.1 2 3 = 0 ∧ q.val.2 1 2 3 = 0

def SelectedV7155Safe (x : S₂ 3) : Prop :=
  x.val 0 = 0 ∨ (x.val 2 = 0 ∧ (x.val 1 = 0 ∨ x.val 3 = 0))

theorem selectedV7155Base (x : S₂ 3) : R₇ N₂ (selectedV7124Base 3) x = o₀ := by
  let f : Fin 4 →o Fin 1 := OrderHom.const _ 0
  have h := selectedV7133Natural f (selectedV7124Base 0) x
  have d : M₂ f x = (V₅ 0 : S₂ 0) := Subsingleton.elim _ _
  rw [d,selectedV7133Vertex] at h
  exact h

theorem selectedV7155Safe (q : D₂ 3) (hq : SelectedV7155Flat q)
    (x : S₂ 3) (hx : SelectedV7155Safe x) : R₇ N₂ q x = o₀ := by
  obtain ⟨r,e,a⟩ := selectedV7134Support x
  have safe : (∀ i, r i ≠ 0) ∨ ((∀ i, r i ≠ 2) ∧ ((∀ i, r i ≠ 1) ∨ (∀ i, r i ≠ 3))) := by
    have z (j : Fin 4) (h : x.val j = 0) (i) : r i ≠ j := fun k => a i (k.symm ▸ h)
    rcases hx with h|⟨h,b|b⟩
    · exact Or.inl (z _ h)
    · exact Or.inr ⟨z _ h,Or.inl (z _ b)⟩
    exact Or.inr ⟨z _ h,Or.inr (z _ b)⟩
  obtain ⟨A,B,C,D,E,F⟩ := hq
  have b : (N₂).map r.op q = selectedV7124Base 3 := by
    change selectedV7120Pull r.toOrderHom q = selectedV7124Base 3
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      change q.val.1 (r i) (r j) = 0
      rcases lt_or_ge (r i) (r j) with h|h
      · have w : ¬ (r i = 0 ∧ r j = 2) := fun t => safe.elim (fun u => u i t.1) (fun u => u.1 j t.2)
        have c := (show ∀ i j : Fin 4, i < j → ¬ (i = 0 ∧ j = 2) →
          (i = 0 ∧ j = 1) ∨ (i = 0 ∧ j = 3) ∨ (i = 1 ∧ j = 2) ∨
          (i = 1 ∧ j = 3) ∨ (i = 2 ∧ j = 3) by decide) _ _ h w
        rcases c with ⟨u,v⟩|⟨u,v⟩|⟨u,v⟩|⟨u,v⟩|⟨u,v⟩ <;> rw [u,v] <;> assumption
      exact q.property.1 _ _ h
    funext i j k
    change q.val.2 (r i) (r j) (r k) = 0
    by_cases h : r j ≤ r i ∨ r k ≤ r j
    · exact q.property.2.1 _ _ _ h
    have v : r i ≠ 0 ∨ (r j ≠ 2 ∧ r k ≠ 2 ∧ (r j ≠ 1 ∨ r k ≠ 3)) :=
      safe.imp (fun u => u i) (fun u => ⟨u.1 j,u.1 k,u.2.imp (fun l => l j) (fun l => l k)⟩)
    obtain ⟨u,w,z⟩ := (show ∀ a b c : Fin 4, ¬ (b ≤ a ∨ c ≤ b) →
      (a ≠ 0 ∨ (b ≠ 2 ∧ c ≠ 2 ∧ (b ≠ 1 ∨ c ≠ 3))) → a = 1 ∧ b = 2 ∧ c = 3
      by decide) _ _ _ h v
    rw [u,w,z,F]
  have h := selectedV7143Unit N₂ r q x
  rw [b,e,selectedV7155Base] at h
  exact h.symm

def selectedV7155Collapse : ⦋3⦌ ⟶ ⦋3⦌ :=
  SimplexCategory.mkHom (⟨![0,1,1,3],by
    change ∀ ⦃i j : Fin 4⦄, i ≤ j → (![0,1,1,3] : Fin 4 → Fin 4) i ≤ (![0,1,1,3] : Fin 4 → Fin 4) j
    decide⟩ : Fin 4 →o Fin 4)

local notation "r₅" => selectedV7155Collapse
def selectedV7155Mid : C(T₈,S₂ 3) :=
  ⟨fun x => M₂ r₅ (P₅ x),(_root_.stdSimplex.continuous_map r₅).comp (P₅).continuous⟩

def selectedV7155End : C(T₈,S₂ 3) :=
  (F₅ (2 : Fin 4)).comp ((Q₅).comp ⟨fun x => (σ x.1,x.2),by fun_prop⟩)

local notation "B₅" => selectedV7155Mid
local notation "C₅" => selectedV7155End

theorem selectedV7155Line (x y : S₂ 3) (t : I) (i : Fin 4)
    (a : x.val i = 0) (b : y.val i = 0) : (L₇ x y t).val i = 0 := by
  change (1-t.val)*x.val i + t.val*y.val i = 0
  rw [a,b,mul_zero,mul_zero,add_zero]

theorem selectedV7155Push (f : ⦋m⦌ ⟶ ⦋n⦌) (x : S₂ m) (j : Fin (n+1))
    (h : ∀ i, f i = j → x.val i = 0) : (M₂ f x).val j = 0 := by
  by_contra e
  obtain ⟨i,a,b⟩ := (selectedV7144Support f x j).mp e
  exact b (h i a)

theorem selectedV7155First (x : T₈) (h : x ∈ b₉) (t : I) :
    SelectedV7155Safe (L₇ (P₅ x) (B₅ x) t) := by
  have v (i : Fin 4) : (P₅ x).val i = 0 → i ≠ 2 → i ≠ 1 →
      (B₅ x).val i = 0 := by
    intro a b c
    apply selectedV7155Push r₅ (P₅ x) i
    intro j e
    have u := (show ∀ i j : Fin 4, i ≠ 2 → i ≠ 1 → r₅ j = i → j = i by decide) i j b c e
    rwa [u]
  have fst (a : (P₅ x).val 0 = 0) := selectedV7155Line (P₅ x) (B₅ x) t 0 a
    (v 0 a (by decide) (by decide))
  have rest (a : (P₅ x).val 2 = 0) (b : (P₅ x).val 1 = 0 ∨ (P₅ x).val 3 = 0) :
      SelectedV7155Safe (L₇ (P₅ x) (B₅ x) t) := by
    have e : B₅ x = P₅ x := selectedV7134Fix r₅ (P₅ x) (by
      intro i hi
      exact (show ∀ i : Fin 4, i ≠ 2 → r₅ i = i by decide) i (fun k => hi (k.symm ▸ a)))
    rw [e,selectedV7147Fixed]
    exact Or.inr ⟨a,b⟩
  rcases h with (h|h)|(h|h)
  · apply rest
    · change x.1.val * x.2.val = 0
      rw [h]; simp
    left
    change x.1.val - x.1.val * x.2.val = 0
    rw [h]; simp
  · left
    apply fst
    change 1-x.1.val-x.2.val+x.1.val*x.2.val = 0
    rw [h]; simp
  · apply rest
    · change x.1.val * x.2.val = 0
      rw [h]; simp
    right
    change x.2.val - x.1.val * x.2.val = 0
    rw [h]; simp
  left
  apply fst
  change 1-x.1.val-x.2.val+x.1.val*x.2.val = 0
  rw [h]
  change 1-x.1.val-1+x.1.val*1 = 0
  ring

theorem selectedV7155Missing (i : Fin 3) (u : S₂ 1) : (F₅ i u).val i = 0 := by
  apply selectedV7155Push (δ₅ i) u i
  intro j e
  exact ((show ∀ a : Fin 3, ∀ b : Fin 2, δ₅ a b ≠ a by decide) i j e).elim

theorem selectedV7155Second (x : T₈) (h : x ∈ b₉) (t : I) :
    SelectedV7155Safe (L₇ (B₅ x) (C₅ x) t) := by
  let y := Q₅ (σ x.1,x.2)
  have b (i : Fin 4) (a : ∀ j, r₅ j = i → (P₅ x).val j = 0) :
      (B₅ x).val i = 0 := selectedV7155Push r₅ _ i a
  have c (i : Fin 4) (a : ∀ j, δ₅ (2 : Fin 4) j = i → y.val j = 0) :
      (C₅ x).val i = 0 := selectedV7155Push (δ₅ (2 : Fin 4)) y i a
  have z := selectedV7155Line (B₅ x) (C₅ x) t 2
    (b 2 (fun j e => ((show ∀ j, r₅ j ≠ 2 by decide) j e).elim))
    (c 2 (fun j e => ((show ∀ j, δ₅ (2 : Fin 4) j ≠ 2 by decide) j e).elim))
  have right (a : y.val 2 = 0) (d : (P₅ x).val 3 = 0) :
      SelectedV7155Safe (L₇ (B₅ x) (C₅ x) t) := by
    refine Or.inr ⟨z,Or.inr (selectedV7155Line _ _ _ 3 (b 3 ?_) (c 3 ?_))⟩
    · intro j e
      rw [(show ∀ j, r₅ j = 3 → j = 3 by decide) j e,d]
    intro j e
    rw [(show ∀ j, δ₅ (2 : Fin 4) j = 3 → j = 2 by decide) j e,a]
  rcases h with (h|h)|(h|h)
  · refine Or.inr ⟨z,Or.inl (selectedV7155Line _ _ _ 1 (b 1 ?_) (c 1 ?_))⟩
    · intro j e
      rcases (show ∀ j, r₅ j = 1 → j = 1 ∨ j = 2 by decide) j e with rfl|rfl
      · change x.1.val-x.1.val*x.2.val = 0
        rw [h]; simp
      change x.1.val*x.2.val = 0
      rw [h]; simp
    intro j e
    rw [(show ∀ j, δ₅ (2 : Fin 4) j = 1 → j = 1 by decide) j e]
    change (selectedV7128Cone ((J₅).symm (σ x.1)) x.2).val 1 = 0
    rw [h,unitInterval.symm_zero,← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    have d := selectedV7128Natural (0 : Fin 2) (V₅ 0) x.2
    rw [selectedV7128Vertex] at d
    exact (congrArg (fun z : S₂ 2 => z.val 1) d).trans
      (selectedV7155Missing (Fin.succ (0 : Fin 2)) (selectedV7128Cone (V₅ 0) x.2))
  · apply right
    · change (selectedV7128Cone ((J₅).symm (σ x.1)) x.2).val 2 = 0
      rw [h,unitInterval.symm_one,← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
      have d := selectedV7128Natural (1 : Fin 2) (V₅ 0) x.2
      rw [selectedV7128Vertex] at d
      exact (congrArg (fun z : S₂ 2 => z.val 2) d).trans
        (selectedV7155Missing (Fin.succ (1 : Fin 2)) (selectedV7128Cone (V₅ 0) x.2))
    change x.2.val-x.1.val*x.2.val = 0
    rw [h]; simp
  · apply right
    · change (selectedV7128Cone ((J₅).symm (σ x.1)) x.2).val 2 = 0
      rw [h,(selectedV7128Ends _).1]
      simp
    change x.2.val-x.1.val*x.2.val = 0
    rw [h]; simp
  refine Or.inl (selectedV7155Line _ _ _ 0 (b 0 ?_) (c 0 ?_))
  · intro j e
    rw [(show ∀ j, r₅ j = 0 → j = 0 by decide) j e]
    change 1-x.1.val-x.2.val+x.1.val*x.2.val = 0
    rw [h]
    change 1-x.1.val-1+x.1.val*1 = 0
    ring
  intro j e
  rw [(show ∀ j, δ₅ (2 : Fin 4) j = 0 → j = 0 by decide) j e]
  change (selectedV7128Cone ((J₅).symm (σ x.1)) x.2).val 0 = 0
  rw [h,(selectedV7128Ends _).2]
  exact selectedV7155Missing _ _

theorem selectedV7155Move (q : D₂ 3) (hq : SelectedV7155Flat q)
    (a b : C(T₈,S₂ 3)) (h : ∀ x ∈ b₉, ∀ t, SelectedV7155Safe (L₇ (a x) (b x) t)) :
    ((R₇ N₂ q).comp a).HomotopicRel ((R₇ N₂ q).comp b) b₉ := by
  let H : C(I × T₈,S₂ 3) := ⟨fun z => L₇ (a z.2) (b z.2) z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × T₈ => (1-z.1.val) • (a z.2).val + z.1.val • (b z.2).val)
    fun_prop⟩
  refine ⟨{ toFun := (R₇ N₂ q).comp H
            continuous_toFun := ((R₇ N₂ q).comp H).continuous
            map_zero_left := fun x => congrArg (R₇ N₂ q) (L₇ (a x) (b x)).source
            map_one_left := fun x => congrArg (R₇ N₂ q) (L₇ (a x) (b x)).target
            prop' := ?_ }⟩
  intro t x hx
  have e := h x hx 0
  rw [(L₇ (a x) (b x)).source] at e
  exact (selectedV7155Safe q hq _ (h x hx t)).trans (selectedV7155Safe q hq _ e).symm

theorem selectedV7155Sphere (q : D₂ 3) (hq : SelectedV7155Flat q) :
    ∃ n : ℤ, ((R₇ N₂ q).comp P₅).HomotopicRel (e₈ (w₀ n).symm) b₉ := by
  let p : D₂ 2 := (N₂).map (δ₅ (2 : Fin 4)).op q
  have based : SelectedV7124Based p := by
    have a : ∀ i j : Fin 3, p.val.1 i j = 0 := by
      intro i j
      rcases lt_or_ge i j with h|h
      · rcases (show ∀ i j : Fin 3, i < j → (i = 0 ∧ j = 1) ∨
          (i = 0 ∧ j = 2) ∨ (i = 1 ∧ j = 2) by decide) i j h with
          ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
        · exact hq.1
        · exact hq.2.1
        exact hq.2.2.2.1
      exact p.property.1 _ _ h
    intro i
    apply Subtype.ext
    apply Prod.ext
    · funext j k
      exact a (δ₅ i j) (δ₅ i k)
    funext j k l
    exact (show D₂ 1 from (N₂).δ i p).property.2.1 j k l
      ((show ∀ a b c : Fin 2, b ≤ a ∨ c ≤ b by decide) j k l)
  obtain ⟨n,e,_⟩ := (selectedV7124Two p).mp based
  have eq : (R₇ N₂ q).comp C₅ = e₈ (w₀ n).symm := by
    apply ContinuousMap.ext
    intro x
    have v := selectedV7143Unit N₂ (δ₅ (2 : Fin 4)) q (Q₅ (σ x.1,x.2))
    change R₇ N₂ p _ = _ at v
    rw [← e] at v
    exact v.symm.trans (selectedV7137Read n (σ x.1,x.2)).symm
  refine ⟨n,?_⟩
  rw [← eq]
  exact (selectedV7155Move q hq P₅ B₅ selectedV7155First).trans
    (selectedV7155Move q hq B₅ C₅ selectedV7155Second)

theorem selectedV7155Reverse (n : ℤ) : (w₀ n).symm.Homotopic (selectedV7146Word [-n]) := by
  apply Path.Homotopic.trans _ (selectedV7144Fold [-n]).symm
  rw [List.sum_singleton,← selectedV7130Eq,← selectedV7130Read,map_neg,toMul_neg,map_inv,
    selectedV7130Read]
  rfl

theorem selectedV7155Diagonal (p q : D₂ 3)
    (edges : ∀ i j, i < j → (i ≠ 1 ∨ j ≠ 3) → p.val.1 i j = q.val.1 i j)
    (X : p.val.2 0 1 2 = q.val.2 0 1 2) (Y : p.val.2 0 2 3 = q.val.2 0 2 3) :
    (R₇ N₂ p).comp (D₈ true) = (R₇ N₂ q).comp (D₈ true) := by
  apply ContinuousMap.ext
  intro t
  let z := D₈ true t
  have miss : ∃ i : Fin 4, (i = 1 ∨ i = 3) ∧ z.val i = 0 := by
    rcases (selectedV7148Faces t).1 with a|a
    · exact ⟨1,.inl rfl,a⟩
    exact ⟨3,.inr rfl,a⟩
  obtain ⟨i,hi,hz⟩ := miss
  obtain ⟨r,a,c⟩ := selectedV7134Omit i z hz
  have fix : M₂ r z = z := selectedV7134Fix r z (fun j h => c j (fun e => h (e.symm ▸ hz)))
  have e : (N₂).map r.op p = (N₂).map r.op q := by
    change selectedV7120Pull r.toOrderHom p = selectedV7120Pull r.toOrderHom q
    apply Subtype.ext
    apply Prod.ext
    · funext j k
      change p.val.1 (r j) (r k) = q.val.1 (r j) (r k)
      rcases lt_or_ge (r j) (r k) with h|h
      · apply edges _ _ h
        rcases hi with rfl|rfl
        · exact Or.inl (a j)
        exact Or.inr (a k)
      exact (p.property.1 _ _ h).trans (q.property.1 _ _ h).symm
    funext j k l
    change p.val.2 (r j) (r k) (r l) = q.val.2 (r j) (r k) (r l)
    by_cases h : r k ≤ r j ∨ r l ≤ r k
    · exact (p.property.2.1 _ _ _ h).trans (q.property.2.1 _ _ _ h).symm
    have v := (show ∀ i j k l : Fin 4, (i = 1 ∨ i = 3) → j ≠ i → k ≠ i → l ≠ i →
        ¬ (k ≤ j ∨ l ≤ k) → (j = 0 ∧ k = 1 ∧ l = 2) ∨ (j = 0 ∧ k = 2 ∧ l = 3)
        by decide) i (r j) (r k) (r l) hi (a j) (a k) (a l) h
    rcases v with ⟨u,v,w⟩|⟨u,v,w⟩
    · rw [u,v,w,X]
    rw [u,v,w,Y]
  have h := congrArg (fun w => R₇ N₂ w z) e
  change R₇ N₂ ((N₂).map r.op p) z = R₇ N₂ ((N₂).map r.op q) z at h
  rw [selectedV7143Unit,selectedV7143Unit,fix] at h
  exact h


def SelectedV7155Outer (p : D₂ 3) : Prop :=
  p.val.1 0 1 = 0 ∧ p.val.1 1 2 = 0 ∧ p.val.1 2 3 = 0 ∧ p.val.1 0 3 = 0

theorem selectedV7155Word (p : D₂ 3) (outer : SelectedV7155Outer p) :
    ∃ n : ℤ, ((R₇ N₂ p).comp P₅).HomotopicRel (e₈ (selectedV7146Word [n])) b₉ := by
  obtain ⟨a,b,c,d⟩ := outer
  obtain ⟨q,h,e,u,v,z,w⟩ := selectedV7151Fill p.val.1 (p.val.2 0 1 2) (p.val.2 0 2 3) 0
    (p.property.2.2.1 0 1 2 (by decide) (by decide))
    (p.property.2.2.1 0 2 3 (by decide) (by decide))
  have flat : SelectedV7155Flat q := by
    rw [b,c,map_zero,zero_add,sub_zero] at e
    exact ⟨(h 0 1 (by decide) (by decide)).trans a,(h 0 3 (by decide) (by decide)).trans d,
      (h 1 2 (by decide) (by decide)).trans b,e,(h 2 3 (by decide) (by decide)).trans c,z⟩
  obtain ⟨n,r⟩ := selectedV7155Sphere q flat
  rw [selectedV7155Diagonal q p h u v] at w
  exact ⟨-n,((selectedV7150Smooth (K := N₂) p).symm.trans w).trans
    (r.trans ((selectedV7146Square _ _).mp (selectedV7155Reverse n)))⟩

theorem selectedV7155Null (γ : Γ₈) (c : SelectedV7139Closed γ)
    (p : D₂ 3) (h : SelectedV7155Outer p)
    (a : (e₈ γ).HomotopicRel ((R₇ N₂ p).comp P₅) b₉) :
    γ.Homotopic (Path.refl z₀) := by
  obtain ⟨n,r⟩ := selectedV7155Word p h
  exact selectedV7143Zero γ c ([n].map Sph₃) ((selectedV7146Square _ _).mpr (a.trans r))

theorem selectedV7155Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ p : D₂ 3, SelectedV7155Outer p ∧ (e₈ γ).HomotopicRel ((R₇ N₂ p).comp P₅) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have b : Function.Bijective a₀ := by
    apply selectedV7139Projection.mpr
    intro γ c
    obtain ⟨p,h,a⟩ := data γ c
    exact selectedV7155Null γ c p h a
  exact ⟨selectedV7138Complete.mp b,⟨AddEquiv.ofBijective a₀ b⟩⟩


theorem selectedV7155Select (p : K.nonDegenerate n) (q : K _⦋m⦌)
    {Y : Type} [TopologicalSpace Y] (w : C(Y,S₂ m))
    (obs : ∀ y, ∃ (g : ⦋n⦌ ⟶ ⦋m⦌) (x : S₂ n),
      K.map g.op q = p.val ∧ x ∉ R₂ n ∧ M₂ g x = w y)
    (T : Set (S₂ n)) (ht : IsClosed T) (hi : ∀ x ∈ T, x ∉ R₂ n)
    (F : C(Y,SSet.toTop.obj K)) (rep : ∀ y, F y ∈ (R₇ K p.val) '' T) :
    ∃ (f : Y → (⦋n⦌ ⟶ ⦋m⦌)) (u : C(Y,S₂ m)),
      (∀ y, ∀ᶠ z in 𝓝 y, f z = f y) ∧
      (∀ y g, K.map g.op q = p.val → ((∀ i, (w y).val (g i) ≠ 0) ↔ g = f y)) ∧
      ∀ y, K.map (f y).op q = p.val ∧ u y ∈ M₂ (f y) '' T ∧ R₇ K q (u y) = F y := by
  choose f x a b c using obs
  have detect (y) (g : ⦋n⦌ ⟶ ⦋m⦌) (e : K.map g.op q = p.val) :
      (∀ i, (w y).val (g i) ≠ 0) ↔ g = f y := by
    rw [← c y]
    exact selectedV7154Occurrence p q g (f y) e (a y) (x y) (b y)
  have loc (y) : ∀ᶠ z in 𝓝 y, f z = f y := by
    have h : ∀ᶠ z in 𝓝 y, ∀ i, (w z).val (f y i) ≠ 0 :=
      ((selectedV7148Open (f y)).preimage w.continuous).mem_nhds ((detect y _ (a y)).mpr rfl)
    exact h.mono fun z hz => ((detect z _ (a y)).mp hz).symm
  obtain ⟨v,hv,_⟩ := selectedV7149Lift p T ht hi F rep
  let u := fun y => M₂ (f y) (v y)
  have cu : Continuous u := by
    apply continuous_iff_continuousAt.mpr
    intro y
    have d : Continuous (fun z => M₂ (f y) (v z)) :=
      (_root_.stdSimplex.continuous_map (f y)).comp v.continuous
    apply d.continuousAt.congr
    filter_upwards [loc y] with z hz
    simp only [u,hz]
  refine ⟨f,⟨u,cu⟩,loc,detect,fun y => ⟨a y,⟨v y,(hv y).1,rfl⟩,?_⟩⟩
  change R₇ K q (M₂ (f y) (v y)) = F y
  rw [← selectedV7143Unit,a]
  exact (hv y).2

theorem selectedV7155Graph {Y : Type} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    (q : K _⦋m⦌) (F : C(Y,SSet.toTop.obj K)) (T : Set (Y × S₂ m))
    (closed : IsClosed T) (total : ∀ y, ∃ x, (y,x) ∈ T)
    (rep : ∀ y x, (y,x) ∈ T → R₇ K q x = F y)
    (allow : Y → ∀ n : ℕ, (⦋n⦌ ⟶ ⦋m⦌) → Prop)
    (uniq : ∀ y, SelectedV7154Unique (K := K) q (allow y))
    (inside : ∀ y x, (y,x) ∈ T → x ∈ SelectedV7154Range (K := K) q (allow y)) :
    ∃ u : C(Y,S₂ m), (∀ y, R₇ K q (u y) = F y) ∧ ∀ y x, (y,x) ∈ T ↔ u y = x := by
  have one (y x z) (a : (y,x) ∈ T) (b : (y,z) ∈ T) :=
    selectedV7154Injective (K := K) q _ (uniq y) (inside y x a) (inside y z b)
      ((rep y x a).trans (rep y z b).symm)
  obtain ⟨u,h⟩ := selectedV7150Graph (K := K) q F (fun y x => (y,x) ∈ T) closed total one rep
  exact ⟨u,fun y => (h y).2,fun y x =>
    ⟨fun e => one y _ x (h y).1 e,fun e => e ▸ (h y).1⟩⟩

theorem selectedV7155Approx {J : Type} [Finite J] (γ : Γ₈)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (T : ∀ j, Set (S₂ 2 × S₂ (d j))) (closed : ∀ j, IsClosed (T j))
    (total : ∀ j x, ∃ z, (x,z) ∈ T j)
    (rep : ∀ j x z, (x,z) ∈ T j → R₇ N₂ (q j) z = e₈ γ (a j x))
    (allow : ∀ j, S₂ 2 → ∀ n : ℕ, (⦋n⦌ ⟶ ⦋d j⦌) → Prop)
    (uniq : ∀ j x, SelectedV7154Unique (K := N₂) (q j) (allow j x))
    (inside : ∀ j x z, (x,z) ∈ T j → z ∈ SelectedV7154Range (K := N₂) (q j) (allow j x))
    (rim : ∀ j x, a j x ∈ b₉ → (x,M₂ (f j) x) ∈ T j)
    (seam : ∀ i j x y, a i x = a j y →
      ∃ (k : ℕ) (p : (N₂) _⦋k⦌) (g : ⦋d i⦌ ⟶ ⦋k⦌) (h : ⦋d j⦌ ⟶ ⦋k⦌)
        (S : Set (S₂ k)), (N₂).map g.op p = q i ∧ (N₂).map h.op p = q j ∧
        Set.InjOn (R₇ N₂ p) S ∧ (∀ z, (x,z) ∈ T i → M₂ g z ∈ S) ∧
        (∀ z, (y,z) ∈ T j → M₂ h z ∈ S) ∧ M₂ g (M₂ (f i) x) = M₂ h (M₂ (f j) y)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (a j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  choose u start mem using fun j => selectedV7155Graph (K := N₂) (q j) ((e₈ γ).comp (a j))
    (T j) (closed j) (total j) (rep j) (allow j) (uniq j) (inside j)
  apply selectedV7151Approx γ a cov d q u f start (fun j x h => (mem j x _).mp (rim j x h))
  intro i j x y e
  obtain ⟨k,p,g,h,S,b,c,inj,l,r,t⟩ := seam i j x y e
  refine .rel _ _ (Or.inr ⟨k,p,g,h,b,c,?_,t⟩)
  apply inj (l _ ((mem i x _).mpr rfl)) (r _ ((mem j y _).mpr rfl))
  change R₇ N₂ p (M₂ g (u i x)) = R₇ N₂ p (M₂ h (u j y))
  rw [← selectedV7143Unit,← selectedV7143Unit,b,c,start,start]
  exact congrArg (e₈ γ) e

theorem selectedV7155Erase {J : Type} [Finite J] (γ : Γ₈) (c : SelectedV7139Closed γ)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (q : D₂ 3) (h : SelectedV7155Outer q) (u : J → C(S₂ 2,S₂ 3))
    (rep : ∀ j x, R₇ N₂ q (u j x) = e₈ γ (a j x))
    (coh : ∀ i j x y, a i x = a j y → u i x = u j y)
    (rim : ∀ j x, a j x ∈ b₉ → u j x = D₈ true (a j x)) :
    γ.Homotopic (Path.refl z₀) :=
  selectedV7155Null γ c q h (selectedV7153Erase a cov (e₈ γ) q u rep coh rim).2


theorem selectedV7155Relative (q : K _⦋m⦌) (f : ⦋n⦌ ⟶ ⦋m⦌)
    (F : C(S₂ n,SSet.toTop.obj K)) (T : Set (S₂ n × S₂ m))
    (closed : IsClosed T) (total : ∀ y, ∃ x, (y,x) ∈ T)
    (rep : ∀ y x, (y,x) ∈ T → R₇ K q x = F y)
    (allow : S₂ n → ∀ k : ℕ, (⦋k⦌ ⟶ ⦋m⦌) → Prop)
    (uniq : ∀ y, SelectedV7154Unique (K := K) q (allow y))
    (inside : ∀ y x, (y,x) ∈ T → x ∈ SelectedV7154Range (K := K) q (allow y))
    (rim : ∀ y ∈ R₂ n, (y,M₂ f y) ∈ T) :
    F.HomotopicRel (R₇ K (K.map f.op q)) (R₂ n) := by
  obtain ⟨u,r,s⟩ := selectedV7155Graph (K := K) q F T closed total rep allow uniq inside
  have e : (R₇ K q).comp u = F := ContinuousMap.ext r
  rw [← e]
  exact selectedV7154Relative (K := K) q f u (fun y a => (s y _).mp (rim y a))

open scoped SSet.modelCategoryQuillen

theorem selectedV7155Frame {A B : SSet.{0}} {J : Type} (i : A ⟶ B) (v : J → B _⦋0⦌)
    (h : ∀ (k : SimplexCategoryᵒᵖ) (b : SSet.stdSimplex.{0}.obj k.unop ⨯ A ⟶ N₂)
      (u : J → (SSet.stdSimplex.{0}.obj k.unop ⟶ N₂)),
      ∃! a : SSet.stdSimplex.{0}.obj k.unop ⨯ B ⟶ N₂,
        prod.map (𝟙 _) i ≫ a = b ∧ ∀ j, prod.lift (𝟙 _) (SSet.const (v j)) ≫ a = u j) :
    HomotopicalAlgebra.Fibration (selectedV7125Restrict i) := by
  apply selectedV7154Frame i (fun j => selectedV7126Eval (v j))
  intro k b w
  let E := SSet.yonedaEquiv (X := N₂) (n := k.unop)
  obtain ⟨a,⟨r,s⟩,uniq⟩ := h k b (fun j => E.symm (w j))
  refine ⟨a,⟨r,fun j => (congrArg E (s j)).trans (E.apply_symm_apply _)⟩,?_⟩
  intro z hz
  exact uniq z ⟨hz.1,fun j => E.injective ((hz.2 j).trans (E.apply_symm_apply _).symm)⟩

#print axioms SelectedV7155Flat
#print axioms SelectedV7155Safe
#print axioms selectedV7155Base
#print axioms selectedV7155Safe
#print axioms selectedV7155Collapse
#print axioms selectedV7155Mid
#print axioms selectedV7155End
#print axioms selectedV7155Line
#print axioms selectedV7155Push
#print axioms selectedV7155First
#print axioms selectedV7155Missing
#print axioms selectedV7155Second
#print axioms selectedV7155Move
#print axioms selectedV7155Sphere
#print axioms selectedV7155Reverse
#print axioms selectedV7155Diagonal
#print axioms SelectedV7155Outer
#print axioms selectedV7155Word
#print axioms selectedV7155Null
#print axioms selectedV7155Kernel
#print axioms selectedV7155Select
#print axioms selectedV7155Graph
#print axioms selectedV7155Approx
#print axioms selectedV7155Erase
#print axioms selectedV7155Relative
#print axioms selectedV7155Frame
end
end KUOS.Architecture.QiC60KanV7155
