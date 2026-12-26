import KUOS.Architecture.QiC60KanV7_140

/-! Finite strip normalization, transport of integer residuals and relative rectification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7141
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

def selectedV7141Line (U : C(T₈,Z₉)) (r : I) : C(I,Z₉) :=
  ⟨fun t => U (r,t),U.continuous.comp (continuous_const.prodMk continuous_id)⟩
local notation "L₁" => selectedV7141Line

theorem selectedV7141Residual (U V : C(T₈,Z₉))
    (p : ∀ x, (U x).val.1 = (V x).val.1)
    (h : ∀ s, U (s,0) = V (s,0) ∧ U (s,1) = V (s,1)) :
    ∃ n : ℤ, ∀ s, SelectedV7140Shift (L₁ U s) (L₁ V s) n := by
  obtain ⟨u,e,_⟩ := selectedV7140Phase U V p
  let g : C(T₈,A₁) := ⟨fun x => (E₇).symm (u x),(E₇).symm.continuous.comp u.continuous⟩
  have v (x : T₈) : E₇ (g x) = u x := (E₇).apply_symm_apply _
  have eq (x : T₈) (a : U x = V x) : g x = 0 := by
    apply (E₇).injective
    rw [v,selectedV7138Zero]
    exact selectedV7140Identity (U x) _ (by rw [e,a])
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  let H : C(T₈,A₁) := ⟨fun x => g x.swap,g.continuous.comp continuous_swap⟩
  let f := ContinuousMap.const I (0 : ℝ)
  have a (s : I) : H (0,s) = π₃ (f s) :=
    (eq (s,0) (h s).1).trans (AddCircle.coe_zero _).symm
  let G := c.liftHomotopy H f a
  have l (t s : I) : π₃ (G (t,s)) = g (s,t) := congrFun (c.liftHomotopy_lifts H f a) (t,s)
  have z (s : I) : π₃ (G (1,s)) = 0 := (l 1 s).trans (eq _ (h s).2)
  obtain ⟨n,hn⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp (z 0)
  rw [zsmul_eq_mul,mul_one] at hn
  refine ⟨n,fun s => ⟨⟨fun t => G (t,s),G.continuous.comp
    (continuous_id.prodMk continuous_const)⟩,c.liftHomotopy_zero H f a s,?_,?_⟩⟩
  · exact (c.const_of_comp (show Continuous (fun r => G (1,r)) from
      G.continuous.comp (continuous_const.prodMk continuous_id))
      (fun r t => (z r).trans (z t).symm) s 0).trans hn.symm
  · intro t
    change s₇ (E₇ (π₃ (G (t,s)))) (U (s,t)).val.2 = (V (s,t)).val.2
    rw [l,v,e]

theorem selectedV7141Invariant (U V : C(T₈,Z₉))
    (p : ∀ x, (U x).val.1 = (V x).val.1)
    (h : ∀ s, U (s,0) = V (s,0) ∧ U (s,1) = V (s,1))
    (r s : I) (n : ℤ) :
    SelectedV7140Shift (L₁ U r) (L₁ V r) n ↔ SelectedV7140Shift (L₁ U s) (L₁ V s) n := by
  obtain ⟨m,q⟩ := selectedV7141Residual U V p h
  constructor
  · intro a
    rw [selectedV7140Unique _ _ a (q r)]
    exact q s
  · intro a
    rw [selectedV7140Unique _ _ a (q s)]
    exact q r

theorem selectedV7141Cancel (U V : C(T₈,Z₉))
    (p : ∀ x, (U x).val.1 = (V x).val.1)
    (h : ∀ s, U (s,0) = V (s,0) ∧ U (s,1) = V (s,1))
    (w : ∀ t, U (0,t) = V (0,t)) (s : I) :
    SelectedV7140Shift (L₁ U s) (L₁ V s) 0 := by
  apply (selectedV7141Invariant U V p h 0 s 0).mp
  refine ⟨ContinuousMap.const I 0,rfl,by simp,?_⟩
  intro t
  change s₇ (E₇ (π₃ 0)) (U (0,t)).val.2 = (V (0,t)).val.2
  rw [w,AddCircle.coe_zero,selectedV7138Zero]
  funext i
  simp [selectedV7137Scale]

def SelectedV7141Piece (U G : C(T₈,Z₉)) (l r : I) : Prop :=
  ∃ (a : I) (s : Finset ℝ) (W : C(↥(Set.Icc l r) × I,Z₉)) (b : C(I,ℝ)) (n : ℤ),
    (∀ x : ↥(Set.Icc l r) × I,
      selectedV7137Overlap s (U (a,x.2)).val.1 (U (x.1.val,x.2)).val.1 ≠ 0) ∧
    (∀ x, (W x).val.1 = (U (x.1.val,x.2)).val.1) ∧
    (∀ x, (U (a,x.2)).val.1 = (U (x.1.val,x.2)).val.1 → W x = U (a,x.2)) ∧
    b 0 = 0 ∧ b 1 = (n : ℝ) ∧
    ∀ x : ↥(Set.Icc l r) × I,
      (G (x.1.val,x.2)).val.2 = s₇ (E₇ (π₃ (b x.2))) (W x).val.2

def SelectedV7141Prefix (U G : C(T₈,Z₉)) (t : ℕ → I) (k : ℕ) : Prop :=
  (∀ y, G (0,y) = U (0,y)) ∧
  (∀ x : T₈, x.1 ≤ t k → (G x).val.1 = (U x).val.1) ∧
  (∀ a, a ≤ t k → G (a,0) = z₉ ∧ G (a,1) = z₉) ∧
  ∀ i, i < k → SelectedV7141Piece U G (t i) (t (i+1))

theorem selectedV7141Step (U G : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉)
    (t : ℕ → I) (mono : Monotone t) (k : ℕ) (h : SelectedV7141Prefix U G t k)
    (a : I) (s : Finset ℝ)
    (ov : ∀ r ∈ Set.Icc (t k) (t (k+1)), ∀ y : I,
      selectedV7137Overlap s (U (a,y)).val.1 (U (r,y)).val.1 ≠ 0) :
    ∃ F, SelectedV7141Prefix U F t (k+1) := by
  obtain ⟨left,base,ends,pieces⟩ := h
  let J := Set.Icc (t k) (t (k+1))
  obtain ⟨W,q,d⟩ := selectedV7139Transport U a s J ov
  have m : t k ≤ t (k+1) := mono (Nat.le_succ k)
  let j : ↥J := ⟨t k,le_rfl,m⟩
  have wall (u : ↥J) (y : I) (e : y = 0 ∨ y = 1) : W (u,y) = z₉ := by
    have b := bd (a,y) (.inr e)
    refine (d (u,y) ?_).trans b
    change (U (a,y)).val.1 = (U (u.val,y)).val.1
    rw [b,bd (u.val,y) (.inr e)]
  let A : C(I,Z₉) := ⟨fun y => W (j,y),W.continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨n,b,bz,bo,e⟩ := selectedV7140Edge A (L₁ G (t k))
    (fun y => (q (j,y)).trans (base (t k,y) le_rfl).symm)
    ((wall j 0 (.inl rfl)).trans (ends _ le_rfl).1.symm)
    ((wall j 1 (.inr rfl)).trans (ends _ le_rfl).2.symm)
  obtain ⟨V,p,v,z⟩ := selectedV7140Rotate W ⟨fun x => b x.2,b.continuous.comp continuous_snd⟩
  have eq (y : I) : V (j,y) = G (t k,y) :=
    Subtype.ext (Prod.ext (((p _).trans (q _)).trans (base (t k,y) le_rfl).symm)
      ((v (j,y)).trans (e y)))
  let c : C(I,↥J) := ⟨fun r => ⟨max (t k) (min r (t (k+1))),le_max_left _ _,
    max_le m (min_le_right _ _)⟩,by
      apply Continuous.subtype_mk
      exact continuous_const.max (continuous_id.min continuous_const)⟩
  have onJ (u : ↥J) : c u.val = u := by
    apply Subtype.ext
    exact (max_eq_right (show t k ≤ min u.val (t (k+1)) from le_min u.property.1 m)).trans
      (min_eq_left u.property.2)
  let B : C(T₈,Z₉) := ⟨fun x => V (c x.1,x.2),V.continuous.comp
    ((c.continuous.comp continuous_fst).prodMk continuous_snd)⟩
  have join (x : T₈) (hx : x.1 = t k) : G x = B x := by
    rcases x with ⟨r,y⟩
    change r = t k at hx
    subst r
    change G (t k,y) = V (c j.val,y)
    rw [onJ,eq]
  let F : C(T₈,Z₉) := ⟨fun x => if x.1 ≤ t k then G x else B x,
    continuous_if_le continuous_fst continuous_const G.continuous.continuousOn
      B.continuous.continuousOn join⟩
  have prior (x : T₈) (h : x.1 ≤ t k) : F x = G x := by
    change (if x.1 ≤ t k then G x else B x) = G x
    exact if_pos h
  have nextEq (u : ↥J) (y : I) : F (u.val,y) = V (u,y) := by
    have r : F (u.val,y) = B (u.val,y) := by
      change (if u.val ≤ t k then G (u.val,y) else B (u.val,y)) = B (u.val,y)
      split
      · exact join _ (le_antisymm (by assumption) u.property.1)
      · rfl
    rw [r]
    change V (c u.val,y) = V (u,y)
    rw [onJ]
  refine ⟨F,fun y => (prior (0,y) (show (0 : I) ≤ t k from (t k).property.1)).trans (left y),?_,?_,?_⟩
  · rintro ⟨r,y⟩ hr
    rcases le_total r (t k) with h|h
    · rw [prior (r,y) h]
      exact base _ h
    · let u : ↥J := ⟨r,h,hr⟩
      rw [show F (r,y) = V (u,y) from nextEq u y]
      exact (p _).trans (q _)
  · intro r hr
    rcases le_total r (t k) with h|h
    · rw [prior (r,0) h,prior (r,1) h]
      exact ends r h
    · let u : ↥J := ⟨r,h,hr⟩
      have fix (y : I) (hy : y = 0 ∨ y = 1) : F (r,y) = z₉ := by
        refine (nextEq u y).trans ((z (u,y) ?_).trans (wall u y hy))
        change π₃ (b y) = 0
        rcases hy with rfl|rfl
        · rw [bz,AddCircle.coe_zero]
        · rw [bo,selectedV7131Zero]
      exact ⟨fix 0 (.inl rfl),fix 1 (.inr rfl)⟩
  · intro i hi
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt|rfl
    · obtain ⟨a',s',W',b',n',o',q',d',z',e',f'⟩ := pieces i lt
      refine ⟨a',s',W',b',n',o',q',d',z',e',?_⟩
      intro x
      rw [prior (x.1.val,x.2) (x.1.property.2.trans (mono (show i+1 ≤ k from lt)))]
      exact f' x
    · refine ⟨a,s,W,b,n,fun x => ov _ x.1.property _,q,d,bz,bo,?_⟩
      intro x
      rw [nextEq x.1 x.2]
      exact v x

def SelectedV7141Form (U G : C(T₈,Z₉)) : Prop :=
  ∃ (t : ℕ → I) (k : ℕ), t 0 = 0 ∧ Monotone t ∧ t k = 1 ∧ SelectedV7141Prefix U G t k

theorem selectedV7141Finite (U : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉) :
    ∃ G, SelectedV7141Form U G := by
  obtain ⟨t,z,m,⟨n,f⟩,o⟩ := selectedV7139Strips U
  have build (k : ℕ) : ∃ G, SelectedV7141Prefix U G t k := by
    induction k with
    | zero =>
      exact ⟨U,fun _ => rfl,fun _ _ => rfl,fun a _ =>
        ⟨bd (a,0) (.inr (.inl rfl)),bd (a,1) (.inr (.inr rfl))⟩,
        fun i h => False.elim (Nat.not_lt_zero i h)⟩
    | succ k ih =>
      obtain ⟨G,h⟩ := ih
      obtain ⟨a,s,u⟩ := o k
      exact selectedV7141Step U G bd t m k h a s (fun r hr y => (u r hr y).1)
  obtain ⟨G,g⟩ := build n
  exact ⟨G,t,n,z,m,f n le_rfl,g⟩

theorem selectedV7141Walls (U G : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉)
    (h : SelectedV7141Form U G) :
    (∀ x, (G x).val.1 = (U x).val.1) ∧
    (∀ s, G (s,0) = U (s,0) ∧ G (s,1) = U (s,1)) ∧ ∀ y, G (0,y) = U (0,y) := by
  obtain ⟨t,k,_,_,e,w,p,b,_⟩ := h
  have le (a : I) : a ≤ t k := by rw [e]; exact a.property.2
  refine ⟨fun x => p x (le _),?_,w⟩
  intro s
  rw [bd (s,0) (.inr (.inl rfl)),bd (s,1) (.inr (.inr rfl))]
  exact b s (le s)

theorem selectedV7141Rectify (U G : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉)
    (h : SelectedV7141Form U G) :
    ∃ (b : C(I,ℝ)) (F : C(T₈,Z₉)), b 0 = 0 ∧ b 1 = 0 ∧
      (∀ x, (F x).val.1 = (U x).val.1) ∧ (∀ x ∈ b₉, F x = z₉) ∧
      ∀ x : T₈, (F x).val.2 = s₇ (E₇ (π₃ (x.1.val * b x.2))) (G x).val.2 := by
  obtain ⟨p,e,w⟩ := selectedV7141Walls U G bd h
  obtain ⟨b,z,o,d⟩ := selectedV7141Cancel G U p e w 1
  rw [Int.cast_zero] at o
  let r : C(T₈,ℝ) := ⟨fun x => x.1.val * b x.2,
    (continuous_subtype_val.comp continuous_fst).mul (b.continuous.comp continuous_snd)⟩
  obtain ⟨F,q,v,a⟩ := selectedV7140Rotate G r
  have base (x : T₈) := (q x).trans (p x)
  refine ⟨b,F,z,o,base,?_,v⟩
  rintro ⟨s,y⟩ hy
  refine Eq.trans ?_ (bd (s,y) hy)
  change (s = 0 ∨ s = 1) ∨ (y = 0 ∨ y = 1) at hy
  rcases hy with (rfl|rfl)|(rfl|rfl)
  · exact (a (0,y) (by change π₃ (0 * b y) = 0; rw [zero_mul,AddCircle.coe_zero])).trans (w y)
  · apply Subtype.ext
    refine Prod.ext (base _) ((v _).trans ?_)
    change s₇ (E₇ (π₃ (1 * b y))) (G (1,y)).val.2 = (U (1,y)).val.2
    rw [one_mul]
    exact d y
  · exact (a (s,0) (by change π₃ (s.val * b 0) = 0; rw [z,mul_zero,AddCircle.coe_zero])).trans (e s).1
  · exact (a (s,1) (by change π₃ (s.val * b 1) = 0; rw [o,mul_zero,AddCircle.coe_zero])).trans (e s).2

theorem selectedV7141Relative (U V : C(T₈,Z₉))
    (p : ∀ x, (U x).val.1 = (V x).val.1) (bd : ∀ x ∈ b₉, U x = V x) :
    U.HomotopicRel V b₉ := by
  obtain ⟨u,e,_⟩ := selectedV7140Phase U V p
  let g : C(T₈,A₁) := ⟨fun x => (E₇).symm (u x),(E₇).symm.continuous.comp u.continuous⟩
  have v (x : T₈) : E₇ (g x) = u x := (E₇).apply_symm_apply _
  have eq (x : T₈) (a : x ∈ b₉) : g x = 0 := by
    apply (E₇).injective
    rw [v,selectedV7138Zero]
    exact selectedV7140Identity (U x) _ (by rw [e,bd x a])
  obtain ⟨b,l,z⟩ := selectedV7139Real g eq
  let A : C(I × T₈,Z₉) := ⟨fun x => U x.2,U.continuous.comp continuous_snd⟩
  let r : C(I × T₈,ℝ) := ⟨fun x => x.1.val * b x.2,
    (continuous_subtype_val.comp continuous_fst).mul (b.continuous.comp continuous_snd)⟩
  obtain ⟨R,q,d,h⟩ := selectedV7140Rotate A r
  have fix (t : I) (x : T₈) (a : t.val * b x = 0) : R (t,x) = U x :=
    h (t,x) (by change π₃ (t.val * b x) = 0; rw [a,AddCircle.coe_zero])
  refine ⟨{ toFun := R
            continuous_toFun := R.continuous
            map_zero_left := fun x => fix 0 x (zero_mul _)
            map_one_left := ?_
            prop' := fun t x hx => fix t x (by rw [z x hx,mul_zero]) }⟩
  intro x
  apply Subtype.ext
  refine Prod.ext ((q (1,x)).trans (p x)) ((d (1,x)).trans ?_)
  change s₇ (E₇ (π₃ (1 * b x))) (U x).val.2 = (V x).val.2
  rw [one_mul,l,v,e]

local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "s₀" => selectedV7128Shift (X := X₀) o₀

theorem selectedV7141Normal (U : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉) :
    ∃ (G F : C(T₈,Z₉)) (b : C(I,ℝ)), SelectedV7141Form U G ∧
      b 0 = 0 ∧ b 1 = 0 ∧ (∀ x ∈ b₉, F x = z₉) ∧ U.HomotopicRel F b₉ ∧
      (q₉).comp F = (q₉).comp U ∧
      ∀ x : T₈, (F x).val.2 = s₇ (E₇ (π₃ (x.1.val * b x.2))) (G x).val.2 := by
  obtain ⟨G,h⟩ := selectedV7141Finite U bd
  obtain ⟨b,F,z,o,p,d,v⟩ := selectedV7141Rectify U G bd h
  exact ⟨G,F,b,h,z,o,d,selectedV7141Relative U F (fun x => (p x).symm)
    (fun x a => (bd x a).trans (d x a).symm),ContinuousMap.ext fun x => congrArg p₇ (p x),v⟩

def SelectedV7141Approx : Prop :=
  ∀ U G : C(T₈,Z₉), (∀ x ∈ b₉, U x = z₉) → SelectedV7141Form U G →
    ∃ γ : Γ₈, e₈ γ = (q₉).comp G ∧ SelectedV7130Local w₀ γ

theorem selectedV7141Sphere (γ : Γ₈) (h : SelectedV7139Closed γ)
    (a : SelectedV7130Local w₀ γ) : γ.Homotopic (Path.refl z₀) := by
  have unit : (Path.refl z₀).Homotopic (w₀ 0) := by
    rw [← selectedV7130Eq,← selectedV7130Read,map_zero,toMul_zero,map_one]
    change (1 : FundamentalGroup L₀ z₀)⁻¹ = 1
    exact inv_one
  obtain ⟨n,r⟩ := selectedV7130Approx w₀ ⟨0,unit⟩
    (fun i j => ⟨i+j,selectedV7130Glue i j⟩) γ a
  have d := (selectedV7139Kernel (a₀ n) γ
    ((selectedV7130Read n).trans ((selectedV7130Eq _ _).mpr r.symm))).mpr h
  rw [selectedV7138Retract] at d
  subst n
  exact r.trans unit.symm

theorem selectedV7141Reduction : SelectedV7141Approx ↔ SelectedV7139Null := by
  constructor
  · intro a U bd
    obtain ⟨G,h⟩ := selectedV7141Finite U bd
    obtain ⟨γ,e,l⟩ := a U G bd h
    obtain ⟨p,_,_⟩ := selectedV7141Walls U G bd h
    have eq : e₈ γ = (q₉).comp U := e.trans (ContinuousMap.ext fun x => congrArg p₇ (p x))
    apply (selectedV7139Reflect U bd).mpr
    rw [← eq]
    exact (selectedV7139Null γ).mp (selectedV7141Sphere γ ⟨U,bd,eq.symm⟩ l)
  · intro a U G bd h
    obtain ⟨p,_,_⟩ := selectedV7141Walls U G bd h
    have eq : (q₉).comp G = (q₉).comp U := ContinuousMap.ext fun x => congrArg p₇ (p x)
    obtain ⟨γ,e⟩ := selectedV7139Represent ((q₉).comp U)
      (fun x k => (congrArg q₉ (bd x k)).trans selectedV7138Proj)
    exact ⟨γ,e.trans eq.symm,selectedV7139Local.mp a γ⟩

theorem selectedV7141Kernel : SelectedV7141Approx ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7141Reduction.trans selectedV7139Trivial

theorem selectedV7141Comparison : SelectedV7141Approx ↔ Function.Bijective a₀ :=
  selectedV7141Reduction.trans selectedV7139Comparison.symm

def selectedV7141Equiv (h : SelectedV7141Approx) : ℤ ≃+ G₀ :=
  selectedV7139Equiv (selectedV7141Reduction.mp h)

#print axioms selectedV7141Line
#print axioms selectedV7141Residual
#print axioms selectedV7141Invariant
#print axioms selectedV7141Cancel
#print axioms SelectedV7141Piece
#print axioms SelectedV7141Prefix
#print axioms selectedV7141Step
#print axioms SelectedV7141Form
#print axioms selectedV7141Finite
#print axioms selectedV7141Walls
#print axioms selectedV7141Rectify
#print axioms selectedV7141Relative
#print axioms selectedV7141Normal
#print axioms SelectedV7141Approx
#print axioms selectedV7141Sphere
#print axioms selectedV7141Reduction
#print axioms selectedV7141Kernel
#print axioms selectedV7141Comparison
#print axioms selectedV7141Equiv
end
end KUOS.Architecture.QiC60KanV7141
