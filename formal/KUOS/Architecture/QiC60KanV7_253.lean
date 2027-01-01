import KUOS.Architecture.QiC60KanV7_252

/-! Finite simplex covers, bar quotients and filtered descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))

local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)

local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ









section Covers
noncomputable def eps253 (n : ℕ) : ℝ := 1 / ((n:ℝ)+2)
noncomputable def ratio253 (n : ℕ) := 1 - eps253 n

theorem selectedV7253Ratio (n : ℕ) : 0 < ratio253 n ∧ ratio253 n < 1 := by
  unfold ratio253 eps253
  have h : 1 / ((n:ℝ)+2) < 1 := by
    rw [div_lt_one (by positivity)]
    linarith [(Nat.cast_nonneg (α := ℝ) n)]
  exact ⟨sub_pos.mpr h,sub_lt_self _ (by positivity)⟩

noncomputable def vertex253 (j : Fin (n+1)) : D n :=
  ⟨fun i => if i = j then 1 else 0,by
    constructor
    · intro i; by_cases e : i = j <;> simp [e]
    simp⟩

noncomputable def step253 (j : Fin (n+1)) (x : D n) : D n :=
  mix252 ⟨ratio253 n,(selectedV7253Ratio n).1.le,(selectedV7253Ratio n).2.le⟩ (vertex253 j) x

theorem selectedV7253Coordinate (j i : Fin (n+1)) (x : D n) :
    (step253 j x).val i = eps253 n * (vertex253 j).val i + ratio253 n * x.val i := by
  simp only [step253,mix252,ratio253]
  ring

theorem selectedV7253Largest (x : D n) : ∃ j, eps253 n ≤ x.val j := by
  by_contra! h
  have e : (∑ j, x.val j) ≤ ∑ _j : Fin (n+1), eps253 n :=
    Finset.sum_le_sum (fun j _ => (h j).le)
  rw [x.property.2,Finset.sum_const,Finset.card_univ,Fintype.card_fin,nsmul_eq_mul,
    eps253,← mul_div_assoc,mul_one,le_div_iff₀ (by positivity)] at e
  push_cast at e
  linarith

theorem selectedV7253Inverse (j : Fin (n+1)) (x : D n) (h : eps253 n ≤ x.val j) :
    ∃ y, step253 j y = x ∧ ∀ i, x.val i = 0 → y.val i = 0 := by
  let z (i : Fin (n+1)) := (x.val i - eps253 n * (vertex253 j).val i) / ratio253 n
  have t := (selectedV7253Ratio n).1
  have hz : z ∈ D n := by
    constructor
    · intro i
      apply div_nonneg _ t.le
      by_cases e : i = j
      · subst i; simpa [vertex253] using sub_nonneg.mpr h
      simpa [vertex253,e] using x.property.1 i
    simp only [z,← Finset.sum_div,Finset.sum_sub_distrib,← Finset.mul_sum,
      x.property.2,(vertex253 j).property.2,mul_one]
    exact div_self t.ne'
  refine ⟨⟨z,hz⟩,?_,?_⟩
  · apply Subtype.ext
    funext i
    rw [selectedV7253Coordinate]
    change eps253 n * (vertex253 j).val i + ratio253 n * z i = _
    unfold z
    rw [mul_div_cancel₀ _ t.ne']
    ring
  intro i a
  have e : i ≠ j := by
    rintro rfl
    exact (show 0 < eps253 n by unfold eps253; positivity).not_ge (a ▸ h)
  change z i = 0
  simp [z,vertex253,e,a]

noncomputable def tile253 : List (Fin (n+1)) → D n → D n
  | [],x => x
  | j::l,x => step253 j (tile253 l x)

theorem selectedV7253Cover (x : D n) (m : ℕ) :
    ∃ l : List (Fin (n+1)), l.length = m ∧ ∃ y, tile253 l y = x ∧
      ∀ i, x.val i = 0 → i ∉ l ∧ y.val i = 0 := by
  induction m generalizing x with
  | zero => exact ⟨[],rfl,x,rfl,fun _ a => ⟨by simp,a⟩⟩
  | succ m ih =>
    obtain ⟨j,h⟩ := selectedV7253Largest x
    obtain ⟨z,g,a⟩ := selectedV7253Inverse j x h
    obtain ⟨l,t,y,r,b⟩ := ih z
    refine ⟨j::l,by simp [t],y,by rw [tile253,r,g],?_⟩
    intro i e
    have u : i ≠ j := by
      rintro rfl
      exact (show 0 < eps253 n by unfold eps253; positivity).not_ge (e ▸ h)
    obtain ⟨v,w⟩ := b i (a i e)
    exact ⟨by simp [u,v],w⟩

theorem selectedV7253Continuous (l : List (Fin (n+1))) : Continuous (tile253 l) := by
  induction l with
  | nil => exact continuous_id
  | cons j l ih =>
    change Continuous (fun x => step253 j (tile253 l x))
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact continuous_const.add (continuous_const.mul
      ((continuous_apply i).comp (continuous_subtype_val.comp ih)))

theorem selectedV7253Face (l : List (Fin (n+1))) (x : D n) (i : Fin (n+1))
    (h : i ∉ l) (e : x.val i = 0) : (tile253 l x).val i = 0 := by
  induction l with
  | nil => exact e
  | cons j l ih =>
    simp only [List.mem_cons,not_or] at h
    rw [tile253,selectedV7253Coordinate,ih h.2]
    simp [vertex253,h.1]

theorem selectedV7253Difference (l : List (Fin (n+1))) (x y : D n) (i : Fin (n+1)) :
    (tile253 l x).val i - (tile253 l y).val i =
      ratio253 n ^ l.length * (x.val i - y.val i) := by
  induction l with
  | nil => simp [tile253]
  | cons j l ih =>
    rw [tile253,tile253,selectedV7253Coordinate,selectedV7253Coordinate,
      add_sub_add_left_eq_sub,← mul_sub,ih,List.length_cons,pow_succ]
    ring

theorem selectedV7253Mesh (l : List (Fin (n+1))) (x y : D n) :
    dist (tile253 l x) (tile253 l y) ≤ ratio253 n ^ l.length := by
  have t := pow_nonneg (selectedV7253Ratio n).1.le l.length
  change dist (tile253 l x).val (tile253 l y).val ≤ _
  apply (dist_pi_le_iff t).mpr
  intro i
  rw [Real.dist_eq,selectedV7253Difference,abs_mul,abs_of_nonneg t]
  apply mul_le_of_le_one_right t
  rw [abs_le]
  constructor <;> linarith [selectedV7252Unit x i,selectedV7252Unit y i,
    x.property.1 i,y.property.1 i]

variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7253Small {J : Type} (s : C(D n,Z)) (V : J → Set Z)
    (h : ∀ j, IsOpen (V j)) (a : ∀ x, ∃ j, s x ∈ V j) :
    ∃ m : ℕ, ∀ l : List (Fin (n+1)), m ≤ l.length →
      ∃ j, Set.range (s ∘ tile253 l) ⊆ V j := by
  have c : (Set.univ : Set (D n)) ⊆ ⋃ j, s ⁻¹' V j := by
    intro x _
    exact Set.mem_iUnion.mpr (a x)
  obtain ⟨d,hd,g⟩ := lebesgue_number_lemma_of_metric isCompact_univ
    (fun j => (h j).preimage s.continuous) c
  obtain ⟨m,b⟩ := Filter.eventually_atTop.1
    ((tendsto_pow_atTop_nhds_zero_of_lt_one (selectedV7253Ratio n).1.le
      (selectedV7253Ratio n).2).eventually (gt_mem_nhds hd))
  refine ⟨m,?_⟩
  intro l e
  obtain ⟨j,r⟩ := g (tile253 l (center251 n)) (Set.mem_univ _)
  refine ⟨j,?_⟩
  rintro _ ⟨x,rfl⟩
  exact r (Metric.mem_ball.mpr ((selectedV7253Mesh l x _).trans_lt (b _ e)))

theorem selectedV7253Relative (s : C(D n,Z)) (l : List (Fin (n+1))) :
    ∃ H : C(I × D n,Z), (∀ x, H (0,x) = s x) ∧ (∀ x, H (1,x) = s (tile253 l x)) ∧
      (∀ t x, tile253 l x = x → H (t,x) = s x) ∧ Set.range H ⊆ Set.range s := by
  exact selectedV7252Homotopy s (ContinuousMap.id _) ⟨_,selectedV7253Continuous l⟩
    {x | tile253 l x = x} (fun _ e => Eq.symm e)
end Covers

section Edges
abbrev Cell253 := Σ m : ℕ, Σ _e : Labels252, D m
noncomputable def read253 (z : Cell253) : Real252 :=
  chart252 z.1 (path252 z.2.1) z.2.2
def nerve253 := Quotient (Setoid.ker read253)
noncomputable def edgeCell253 (m : ℕ) (e : Labels252) (t : D m) : nerve253 :=
  Quotient.mk (Setoid.ker read253) ⟨m,e,t⟩
noncomputable def forget253 : nerve253 → Real252 :=
  Quotient.lift read253 (fun _ _ h => h)

theorem selectedV7253Identify (x y : Cell253) :
    Quotient.mk (Setoid.ker read253) x = Quotient.mk (Setoid.ker read253) y ↔
      read253 x = read253 y := ⟨fun h => Quotient.exact h,fun h => Quotient.sound h⟩

theorem selectedV7253Bijective : Function.Bijective forget253 := by
  constructor
  · intro x y
    refine Quotient.inductionOn₂ x y ?_
    intro u v h
    exact Quotient.sound h
  intro z
  obtain ⟨m,e,t,h⟩ := selectedV7252Coverage z
  exact ⟨edgeCell253 m e t,h⟩

instance : TopologicalSpace nerve253 where
  IsOpen s := ∀ m e, IsOpen (edgeCell253 m e ⁻¹' s)
  isOpen_univ := by intro m e; simp
  isOpen_inter := by intro s t h g m e; exact (h m e).inter (g m e)
  isOpen_sUnion := by
    intro S h m e
    rw [Set.preimage_sUnion]
    exact isOpen_biUnion (fun s a => h s a m e)

noncomputable def edgeEquiv253 : nerve253 ≃ Real252 :=
  Equiv.ofBijective forget253 selectedV7253Bijective

theorem selectedV7253Chart (m : ℕ) (b : Labels252) :
    edgeEquiv253.symm ∘ chart252 m b = edgeCell253 m (edge252 b) := by
  funext t
  apply edgeEquiv253.injective
  rw [Function.comp_apply,Equiv.apply_symm_apply]
  exact (congrFun (selectedV7252Normalize m b) t).symm

noncomputable def edgeHomeo253 : nerve253 ≃ₜ Real252 where
  toEquiv := edgeEquiv253
  continuous_toFun := by
    apply continuous_def.mpr
    intro s h m e
    exact (selectedV7252Continuous m (path252 e)).isOpen_preimage s h
  continuous_invFun := by
    apply continuous_def.mpr
    intro s h m b
    change IsOpen (chart252 m b ⁻¹' (edgeEquiv253.symm ⁻¹' s))
    rw [← Set.preimage_comp,selectedV7253Chart]
    exact h m (edge252 b)

theorem selectedV7253Skeletal (m p : ℕ) (e : Labels252) :
    Set.range (edgeCell253 m e) ⊆ edgeHomeo253 ⁻¹' layer252 p ↔
      skeleton248 p (trace249 (m+1) (path252 e)) := by
  rw [← selectedV7252Level]
  constructor
  · rintro h _ ⟨t,rfl⟩
    exact h ⟨t,rfl⟩
  rintro h _ ⟨t,rfl⟩
  exact h ⟨t,rfl⟩

theorem selectedV7253Tiles (m p r : ℕ) (b : Labels252) :
    (∀ l : List (Fin (m+1)), l.length = r →
      Set.range (chart252 m b ∘ tile253 l) ⊆ layer252 p) ↔
      skeleton248 p (trace249 (m+1) b) := by
  rw [← selectedV7252Level]
  constructor
  · rintro h _ ⟨t,rfl⟩
    obtain ⟨l,g,y,rfl,_⟩ := selectedV7253Cover t r
    exact h l g ⟨y,rfl⟩
  rintro h l _ _ ⟨t,rfl⟩
  exact h ⟨tile253 l t,rfl⟩

theorem selectedV7253Test (k i : ℤ) (F : sections251 k) (r : ℕ) :
    F ∈ relative251 k i ↔
      ∀ m s b (p : ℕ), (p:ℤ) < i →
        (∀ l : List (Fin (m+1)), l.length = r →
          Set.range (chart252 m b ∘ tile253 l) ⊆ layer252 p) → F.val m s b = 0 := by
  rw [selectedV7252Relative]
  simp only [selectedV7253Tiles,selectedV7252Level]
end Edges

section Comparison
variable {M N : Type} [AddCommGroup M] [AddCommGroup N]
variable {S : Tower245 M} {T : Tower245 N} (F : FilterMap245 S T)

def coneExact253 (i : ℤ) :=
  ∀ x : cycle245 S 0 i, ∀ y ∈ T.level i, F.f x.val - T.delta y ∈ T.level (i+1) →
    ∃ u ∈ S.level i, ∃ v ∈ T.level i,
      x.val - S.delta u ∈ S.level (i+1) ∧ y - F.f u - T.delta v ∈ T.level (i+1)

theorem selectedV7253Mono (i : ℤ) (h : coneExact253 F i) :
    Function.Injective (pageMap245 F 0 i) := by
  apply (injective_iff_map_eq_zero _).mpr
  intro x e
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 S 0 i) x
  change pageClass245 T 0 i (onCycle245 F 0 i z) = 0 at e
  change pageClass245 S 0 i z = 0
  rw [selectedV7245Boundary] at e ⊢
  obtain ⟨y,a,b⟩ := e
  obtain ⟨u,c,_,_,d,_⟩ := h z y (by simpa using a) b
  exact ⟨u,by simpa using c,d⟩

theorem selectedV7253Onto (i : ℤ) (h : coneExact253 F i) :
    Function.Surjective (pageMap245 F 0 i) := by
  intro y
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 T 0 i) y
  have a : F.f (0 : cycle245 S 0 i).val - T.delta z.val ∈ T.level (i+1) := by
    change F.f 0 - T.delta z.val ∈ _
    rw [map_zero,zero_sub]
    exact (T.level _).neg_mem (by simpa using z.property.2)
  obtain ⟨u,c,v,d,e,g⟩ := h 0 z.val z.property.1 a
  have b : S.delta u ∈ S.level (i+1) := by
    change 0 - S.delta u ∈ S.level (i+1) at e
    simpa using e
  let x : cycle245 S 0 i := ⟨u,c,by change S.delta u ∈ S.level _; simpa using b⟩
  refine ⟨pageClass245 S 0 i x,?_⟩
  change pageClass245 T 0 i (onCycle245 F 0 i x) = pageClass245 T 0 i z
  symm
  rw [← sub_eq_zero,← map_sub,selectedV7245Boundary]
  exact ⟨v,by simpa using d,g⟩

theorem selectedV7253Pages (h : ∀ i, coneExact253 F i) (r : ℕ) :
    ∃ e : ∀ i, Page245 S r i ≃+ Page245 T r i,
      (∀ i x, e i x = pageMap245 F r i x) ∧
      ∀ i x, pageD245 T r i (e i x) = e (i+r+1) (pageD245 S r i x) :=
  selectedV7246Comparison F 0
    (fun i => ⟨selectedV7253Mono F i (h i),selectedV7253Onto F i (h i)⟩) r (Nat.zero_le _)
end Comparison

section Detection
theorem selectedV7253NoFour (y : Form248) (h : (y+y)+(y+y) = 0) : y+y = 0 := by
  have a : (y.scalar+y.scalar)+(y.scalar+y.scalar) = 0 := congrArg Form248.scalar h
  have b : (y.even+y.even)+(y.even+y.even) = 0 := congrArg Form248.even h
  have d (p : P248) (e : p+p = 0) : p = 0 :=
    (mul_eq_zero.mp ((two_mul p).trans e)).resolve_left (by norm_num)
  have t (p : Q248) : p+p = 0 := by
    have u : (1:ZMod 2)+1 = 0 := by decide
    have k : (1:Q248)+1 = 0 := by simpa using congrArg (Polynomial.C : ZMod 2 →+* Q248) u
    simpa only [add_mul,one_mul,zero_mul] using congrArg (fun z => z*p) k
  exact vec248.injective (Prod.ext (d _ a) (Prod.ext (t _) (Prod.ext (t _) (d _ b))))

theorem selectedV7253Detect (x y : Mixed251) (a : x+x = y+y)
    (b : ∃ z, x-y = z+z) : x = y := by
  apply sub_eq_zero.mp
  obtain ⟨z,e⟩ := b
  have g : (x-y)+(x-y) = 0 := by rw [sub_add_sub_comm,a,sub_self]
  rw [e] at g ⊢
  apply ring251.injective
  rw [map_zero,map_add]
  apply selectedV7253NoFour
  simpa only [map_add,map_zero] using congrArg ring251 g

variable {R A B' : Type} [CommRing R] [CommRing A] [CommRing B']
theorem selectedV7253Reflect (f : Mixed251 →+* A) (g : Mixed251 →+* B')
    (u : ∀ x, f x = 0 → x+x = 0) (v : ∀ x, g x = 0 → ∃ z, x = z+z)
    (x y : Mixed251) (a : f x = f y) (b : g x = g y) : x = y := by
  apply selectedV7253Detect
  · have e := u (x-y) (by rw [map_sub,a,sub_self])
    rwa [sub_add_sub_comm,sub_eq_zero] at e
  exact v _ (by rw [map_sub,b,sub_self])

theorem selectedV7253Mixed (f : Mixed251 →+* A) (g : Mixed251 →+* B')
    (u : ∀ x, f x = 0 → x+x = 0) (v : ∀ x, g x = 0 → ∃ z, x = z+z)
    (e : R ≃+ Mixed251) (a : R →+* A) (b : R →+* B')
    (s : ∀ x, f (e x) = a x) (t : ∀ x, g (e x) = b x) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ x = mixed252 (e x) := by
  have m (x y : R) : e (x*y) = e x * e y := by
    apply selectedV7253Reflect f g u v
    · rw [s,map_mul,map_mul,s,s]
    rw [t,map_mul,map_mul,t,t]
  let w : R ≃+* Mixed251 := { e with map_mul' := m }
  exact ⟨w.trans mixed252,fun _ => rfl⟩
end Detection

section Substitution
abbrev Label253 := ℕ × ℕ × I
abbrev Graph253 := Set Label253
def move253 (f : ℕ → ℕ) (z : Label253) : Label253 := (f z.1,f z.2.1,z.2.2)
def shift253 (a : ℕ) (t : ℕ) := a+t
def seamMark253 (a p : ℕ) : Label253 := (a,a+p+1,1)
def plug253 (a p : ℕ) (x y : Graph253) : Graph253 :=
  insert (seamMark253 a p) ((move253 (shift253 a) '' x) ∪ (move253 (skip251 a p) '' y))

theorem selectedV7253Move (f g : ℕ → ℕ) :
    move253 f ∘ move253 g = move253 (f ∘ g) := rfl

theorem selectedV7253Image (f g : ℕ → ℕ) (x : Graph253) :
    move253 f '' (move253 g '' x) = move253 (f ∘ g) '' x := by
  rw [Set.image_image]
  rfl

theorem selectedV7253Nested (a p b r : ℕ) (h : b ≤ p) (x y z : Graph253) :
    plug253 (a+b) r z (plug253 a p x y) =
      plug253 a (p+r) (plug253 b r z x) y := by
  have e : skip251 (a+b) r ∘ skip251 a p = skip251 a (p+r) :=
    funext fun i => (selectedV7251Nested a p b r i h).1
  have d : skip251 (a+b) r ∘ shift253 a = shift253 a ∘ skip251 b r :=
    funext fun i => (selectedV7251Nested a p b r i h).2
  have g : shift253 a ∘ shift253 b = shift253 (a+b) := by
    funext i; simp [shift253,Nat.add_assoc]
  have u : move253 (skip251 (a+b) r) (seamMark253 a p) = seamMark253 a (p+r) := by
    simp only [move253,seamMark253,skip251,Prod.mk.injEq]
    split_ifs <;> (refine ⟨?_,?_,True.intro⟩ <;> omega)
  have v : move253 (shift253 a) (seamMark253 b r) = seamMark253 (a+b) r := by
    simp [move253,seamMark253,shift253,Nat.add_assoc]
  simp only [plug253,Set.image_insert_eq,Set.image_union,selectedV7253Image,e,d,g,u,v]
  ext w
  simp only [Set.mem_insert_iff,Set.mem_union]
  tauto

theorem selectedV7253Disjoint (a p b r : ℕ) (h : a < b) (x y z : Graph253)
    (bound : ∀ w ∈ x, w.1 ≤ p+1 ∧ w.2.1 ≤ p+1) :
    plug253 (p+b) r z (plug253 a p x y) =
      plug253 a p x (plug253 b r z y) := by
  have e : skip251 (p+b) r ∘ skip251 a p = skip251 a p ∘ skip251 b r :=
    funext fun i => selectedV7251Disjoint a p b r i h
  have u : move253 (skip251 (p+b) r) (seamMark253 a p) = seamMark253 a p := by
    simp only [move253,seamMark253,skip251,Prod.mk.injEq]
    split_ifs <;> (refine ⟨?_,?_,True.intro⟩ <;> omega)
  have v : move253 (skip251 a p) (seamMark253 b r) = seamMark253 (p+b) r := by
    simp only [move253,seamMark253,skip251,Prod.mk.injEq]
    split_ifs <;> (refine ⟨?_,?_,True.intro⟩ <;> omega)
  have g : skip251 a p ∘ shift253 b = shift253 (p+b) := by
    funext i
    simp only [Function.comp_apply,shift253,skip251]
    split <;> omega
  have d : move253 (skip251 (p+b) r ∘ shift253 a) '' x = move253 (shift253 a) '' x := by
    apply Set.image_congr
    intro w hw
    have t := bound w hw
    simp only [move253,Function.comp_apply,shift253,skip251,Prod.mk.injEq]
    split_ifs <;> (refine ⟨?_,?_,True.intro⟩ <;> omega)
  simp only [plug253,Set.image_insert_eq,Set.image_union,selectedV7253Image,e,d,g,u,v]
  ext w
  simp only [Set.mem_insert_iff,Set.mem_union]
  tauto

def tag253 (j : Chord248 n) (t : I) : Label253 := (j.1.val,j.2.val,t)
def graph253 (w : Metric248 n) : Graph253 :=
  {z | ∃ j, w.val j ≠ 0 ∧ tag253 j (w.val j) = z}

theorem selectedV7253Bound (x : Metric248 p) (w : Label253) (h : w ∈ graph253 x) :
    w.1 ≤ p+1 ∧ w.2.1 ≤ p+1 := by
  obtain ⟨j,_,rfl⟩ := h
  simp only [tag253]
  omega

theorem selectedV7253Faithful : Function.Injective (graph253 (n := n)) := by
  have a (x y : Metric248 n) (e : graph253 x = graph253 y) (j : Chord248 n)
      (h : x.val j ≠ 0) : x.val j = y.val j := by
    have t : tag253 j (x.val j) ∈ graph253 y := e ▸ (show tag253 j (x.val j) ∈ graph253 x from ⟨j,h,rfl⟩)
    obtain ⟨l,_,g⟩ := t
    simp only [tag253,Prod.mk.injEq] at g
    have r : l = j := Prod.ext (Fin.ext g.1) (Fin.ext g.2.1)
    subst l
    exact g.2.2.symm
  intro x y e
  apply Subtype.ext
  funext j
  by_cases h : x.val j = 0
  · by_cases g : y.val j = 0
    · exact h.trans g.symm
    exact (a y x e.symm j g).symm
  exact a x y e j h

theorem selectedV7253Piece {m : ℕ} {i : Chord248 n} {b : Bool}
    (S : Side252 i b m) (f : ℕ → ℕ) (e : ∀ t, (S.f t).val = f t.val)
    (w : link249 i) :
    move253 f '' graph253 (contract252 S (restrict250 i b w)) =
      {z | ∃ j, w.val.val j ≠ 0 ∧ inner250 i j = b ∧ tag253 j (w.val.val j) = z} := by
  ext z
  constructor
  · rintro ⟨_,⟨l,h,rfl⟩,rfl⟩
    rw [selectedV7252Restrict] at h ⊢
    have t := (S.valid l).mpr ⟨w.val.property.1 _ h,fun g => h (g.symm ▸ w.property.2)⟩
    exact ⟨_,h,(S.region l t).1,by simp only [tag253,chordMap251,move253,e]⟩
  rintro ⟨j,h,t,rfl⟩
  have a := w.property.1.2 j h
  obtain ⟨l,rfl⟩ := S.covers j (w.val.property.1 _ h) (fun g => h (g.symm ▸ w.property.2)) t a.1 a.2
  exact ⟨_,⟨l,by rw [selectedV7252Restrict]; exact h,rfl⟩,
    by rw [selectedV7252Restrict]; simp only [tag253,chordMap251,move253,e]⟩

theorem selectedV7253Join (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q)
    (x : Metric248 p) (y : Metric248 q) :
    graph253 ((cut252 a hp hq).symm (x,y)).val =
      plug253 a.val p (graph253 x) (graph253 y) := by
  let w := (cut252 a hp hq).symm (x,y)
  let i := seam251 a p
  let z := detach249 i w
  have g : (contract252 (inside252 a p) (restrict250 i true z),
      contract252 (outside252 a p) (restrict250 i false z)) = (x,y) :=
    (cut252 a hp hq).apply_symm_apply _
  have u := selectedV7253Piece (inside252 a p) (shift253 a.val) (fun _ => rfl) z
  have v := selectedV7253Piece (outside252 a p) (skip251 a.val p) (fun _ => rfl) z
  rw [show contract252 (inside252 a p) (restrict250 i true z) = x from congrArg Prod.fst g] at u
  rw [show contract252 (outside252 a p) (restrict250 i false z) = y from congrArg Prod.snd g] at v
  have d (j) (h : j ≠ i) : z.val.val j = w.val.val j := if_neg h
  have s : w.val.val i = 1 := w.property
  change graph253 w.val = _
  rw [plug253,u,v]
  ext l
  constructor
  · rintro ⟨j,h,rfl⟩
    by_cases e : j = i
    · subst j; rw [s]; exact Set.mem_insert _ _
    rw [← d j e] at h ⊢
    cases t : inner250 i j with
    | true => exact Set.mem_insert_of_mem _ (Or.inl ⟨j,h,t,rfl⟩)
    | false => exact Set.mem_insert_of_mem _ (Or.inr ⟨j,h,t,rfl⟩)
  rw [Set.mem_insert_iff,Set.mem_union]
  rintro (rfl|⟨j,h,_,rfl⟩|⟨j,h,_,rfl⟩)
  · exact ⟨i,by rw [s]; exact one_ne_zero,by rw [s]; rfl⟩
  all_goals
    have e : j ≠ i := fun g => h (g.symm ▸ z.property.2)
    rw [d j e] at h ⊢
    exact ⟨j,h,rfl⟩

noncomputable def graft253 (a : Fin (q+1)) (x : Metric248 p) (y : Metric248 q) : Metric248 (p+q) :=
  if hp : 0 < p then
    if hq : 0 < q then ((cut252 a hp hq).symm (x,y)).val
    else cast (congrArg Metric248 (show p = p+q by omega)) x
  else cast (congrArg Metric248 (show q = p+q by omega)) y

theorem selectedV7253Graft (a : Fin (q+1)) (x : Metric248 p) (y : Metric248 q) :
    graph253 (graft253 a x y) =
      if 0 < p then (if 0 < q then plug253 a.val p (graph253 x) (graph253 y) else graph253 x)
      else graph253 y := by
  by_cases hp : 0 < p
  · by_cases hq : 0 < q
    · simp only [graft253,dif_pos hp,dif_pos hq,if_pos hp,if_pos hq,selectedV7253Join]
    obtain rfl : q = 0 := by omega
    simp [graft253,hp]
  obtain rfl : p = 0 := by omega
  have t {j k : ℕ} (e : j = k) (w : Metric248 j) :
      graph253 (cast (congrArg Metric248 e) w) = graph253 w := by cases e; rfl
  rw [graft253,dif_neg hp,if_neg hp]
  exact t (show q = 0+q by omega) y

theorem selectedV7253NestedMetric (a : Fin (q+1)) (b : Fin (p+1))
    (x : Metric248 p) (y : Metric248 q) (z : Metric248 n) :
    graph253 (graft253 (p := n) (q := p+q) ⟨a.val+b.val,by omega⟩ z (graft253 a x y)) =
      graph253 (graft253 a (graft253 b z x) y) := by
  simp only [selectedV7253Graft]
  by_cases hp : 0 < p
  · by_cases hq : 0 < q
    · by_cases hn : 0 < n
      · simp only [if_pos hp,if_pos hq,if_pos hn,if_pos (show 0 < p+q by omega),
          if_pos (show 0 < p+n by omega),Nat.add_comm n p]
        exact selectedV7253Nested a.val p b.val n (by omega) _ _ _
      obtain rfl : n = 0 := by omega
      simp [hp,hq]
    obtain rfl : q = 0 := by omega
    simp [hp]
  obtain rfl : p = 0 := by omega
  by_cases hn : 0 < n <;> simp [hn]

theorem selectedV7253SeparateMetric (a b : Fin (q+1)) (h : a < b)
    (x : Metric248 p) (y : Metric248 q) (z : Metric248 n) :
    graph253 (graft253 (q := p+q) ⟨p+b.val,by omega⟩ z (graft253 a x y)) =
      graph253 (graft253 (q := n+q) ⟨a.val,by omega⟩ x (graft253 b z y)) := by
  have hq : 0 < q := by omega
  simp only [selectedV7253Graft,if_pos hq,if_pos (show 0 < p+q by omega),
    if_pos (show 0 < n+q by omega)]
  by_cases hp : 0 < p
  · by_cases hn : 0 < n
    · simp only [if_pos hp,if_pos hn]
      exact selectedV7253Disjoint _ _ _ _ h _ _ _ (selectedV7253Bound x)
    simp [hn]
  obtain rfl : p = 0 := by omega
  simp

theorem selectedV7253Unit (a : Fin (q+1)) (x : Metric248 0) (y : Metric248 q) :
    graph253 (graft253 a x y) = graph253 y ∧ graph253 (graft253 0 y x) = graph253 y := by
  rw [selectedV7253Graft,selectedV7253Graft]
  by_cases h : 0 < q
  · simp [h]
  obtain rfl : q = 0 := by omega
  have e (w : Metric248 0) : graph253 w = ∅ := by
    apply Set.eq_empty_of_forall_notMem
    rintro _ ⟨j,t,_⟩
    have u := w.property.1 _ t
    unfold proper248 at u
    omega
  simp [e]

theorem selectedV7253GraftContinuous (a : Fin (q+1)) :
    Continuous (fun w : Metric248 p × Metric248 q => graft253 a w.1 w.2) := by
  have t {j k : ℕ} (e : j = k) : Continuous (fun w : Metric248 j => cast (congrArg Metric248 e) w) := by
    cases e; exact continuous_id
  by_cases hp : 0 < p
  · by_cases hq : 0 < q
    · simp only [graft253,dif_pos hp,dif_pos hq]
      exact continuous_subtype_val.comp (cut252 a hp hq).symm.continuous
    simp only [graft253,dif_pos hp,dif_neg hq]
    exact (t (show p = p+q by omega)).comp continuous_fst
  simp only [graft253,dif_neg hp]
  exact (t (show q = p+q by omega)).comp continuous_snd
end Substitution

section Local
variable {M N : Type} [AddCommGroup M] [AddCommGroup N]
variable {S : Tower245 M} {T : Tower245 N} (F : FilterMap245 S T)
def fill253 (i : ℤ) :=
  ∀ z ∈ S.level i, S.delta z ∈ S.level (i+1) → F.f z ∈ T.level (i+1) →
    ∃ w ∈ S.level i, z - S.delta w ∈ S.level (i+1) ∧ F.f w ∈ T.level (i+1)

theorem selectedV7253Local (i : ℤ)
    (lift : ∀ y ∈ T.level i, ∃ x ∈ S.level i, y - F.f x ∈ T.level (i+1))
    (fill : fill253 F i) : coneExact253 F i := by
  intro x y a b
  obtain ⟨t,h,r⟩ := lift y a
  have d : S.delta (x.val - S.delta t) ∈ S.level (i+1) := by
    rw [map_sub,S.square,sub_zero]
    exact S.lower (by omega : i+1 ≤ i+(0:ℕ)+1) x.property.2
  have g : F.f (x.val - S.delta t) ∈ T.level (i+1) := by
    have j := (T.level (i+1)).add_mem b (T.preserves _ _ r)
    rw [map_sub,F.chain]
    rw [map_sub] at j
    convert j using 1
    abel
  obtain ⟨w,c,u,v⟩ := fill _ ((S.level i).sub_mem x.property.1 (S.preserves _ _ h)) d g
  refine ⟨t+w,(S.level i).add_mem h c,0,(T.level i).zero_mem,?_,?_⟩
  · rw [map_add,← sub_sub]
    exact u
  rw [map_zero,sub_zero,map_add,← sub_sub]
  exact (T.level _).sub_mem r v

theorem selectedV7253Kernel (G : FilterMap245 T S) (i : ℤ)
    (r : ∀ y, F.f (G.f y) = y) (h : layer249 F G i) : fill253 F i := by
  obtain ⟨H,a,b,c⟩ := h
  intro z u v t
  have d := (S.level _).add_mem (c z u) (b _ v)
  rw [sub_add_cancel] at d
  have e := (S.level _).sub_mem (G.levels _ _ t) d
  have j : z + S.delta (H z) ∈ S.level (i+1) := by
    convert e using 1
    abel
  have k := (S.level _).sub_mem (G.levels _ _ (F.levels _ _ j)) (G.levels _ _ t)
  rw [map_add,map_add,add_sub_cancel_left,F.chain,G.chain] at k
  refine ⟨G.f (F.f (H z)) - H z,
    (S.level _).sub_mem (G.levels _ _ (F.levels _ _ (a _ u))) (a _ u),?_,?_⟩
  · rw [map_sub]
    convert (S.level _).sub_mem j k using 1
    abel
  rw [map_sub,r,sub_self]
  exact (T.level _).zero_mem

theorem selectedV7253Double (k i : ℤ) :
    coneExact253 (project250 (double250 k)) i := by
  let P := double250 k
  have r (x) : (project250 P).f ((include250 P).f x) = x := by
    obtain ⟨y,h⟩ := x.property
    apply Subtype.ext
    change P.f x.val = x.val
    rw [← h]
    exact selectedV7250DoubleIdem _ _
  apply selectedV7253Local
  · intro y h
    exact ⟨_,(include250 P).levels _ _ h,by rw [r,sub_self]; exact AddSubgroup.zero_mem _⟩
  exact selectedV7253Kernel _ _ _ r (selectedV7250DoubleLayer k i)
end Local

section Integral
variable {R : Type} [CommRing R]

theorem selectedV7253TwoStep (f : R →+* Mixed251)
    (mono : ∀ u, f (u+u) = 0 → u+u = 0)
    (reflect : ∀ x z, f x = z+z → ∃ u, x = u+u)
    (onto : ∀ z, ∃ u, f (u+u) = z+z)
    (lift : ∀ y, ∃ x z, y - f x = z+z) :
    Function.Bijective f := by
  constructor
  · intro x y e
    have a : f (x-y) = 0 := by rw [map_sub,e,sub_self]
    obtain ⟨u,b⟩ := reflect (x-y) 0 (by rw [a,zero_add])
    rw [b] at a
    exact sub_eq_zero.mp (b.trans (mono u a))
  intro y
  obtain ⟨x,z,h⟩ := lift y
  obtain ⟨u,g⟩ := onto z
  exact ⟨u+u+x,by rw [map_add,g,← h,sub_add_cancel]⟩

theorem selectedV7253Integral (f : R →+* Mixed251)
    (mono : ∀ u, f (u+u) = 0 → u+u = 0)
    (reflect : ∀ x z, f x = z+z → ∃ u, x = u+u)
    (onto : ∀ z, ∃ u, f (u+u) = z+z)
    (lift : ∀ y, ∃ x z, y - f x = z+z) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ x = mixed252 (f x) :=
  ⟨(RingEquiv.ofBijective f (selectedV7253TwoStep f mono reflect onto lift)).trans mixed252,
    fun _ => rfl⟩
end Integral

section Reduction
abbrev Letter253 := Bool × ℝ
def turn253 (w : Word251) := w.map (Prod.map Bool.not id)
noncomputable def cons253 (x : Letter253) : Word251 → Word251
  | [] => [x]
  | y::l => if x.1 = y.1 then (x.1,x.2+y.2)::l else x::y::l
noncomputable def reduce253 : Word251 → Word251
  | [] => []
  | x::l => cons253 x (reduce253 l)

theorem selectedV7253Combine (a : Bool) (x y : ℝ) (w : Word251) :
    cons253 (a,x) (cons253 (a,y) w) = cons253 (a,x+y) w := by
  cases w with
  | nil => simp [cons253]
  | cons t w =>
    obtain ⟨b,z⟩ := t
    by_cases e : a = b <;> simp [cons253,e,add_assoc]

theorem selectedV7253Merge (l : Word251) (a : Bool) (x y : ℝ) (t : Word251) :
    reduce253 (l ++ (a,x)::(a,y)::t) = reduce253 (l ++ (a,x+y)::t) := by
  induction l with
  | nil => exact selectedV7253Combine _ _ _ _
  | cons b l ih => exact congrArg (cons253 b) ih

theorem selectedV7253Turn (w : Word251) : turn253 (turn253 w) = w := by
  induction w with
  | nil => rfl
  | cons x l ih =>
    obtain ⟨a,b⟩ := x
    change ((!(!a)),b)::turn253 (turn253 l) = _
    rw [ih,Bool.not_not]

theorem selectedV7253Equivariant (w : Word251) :
    reduce253 (turn253 w) = turn253 (reduce253 w) := by
  induction w with
  | nil => rfl
  | cons x l ih =>
    obtain ⟨a,b⟩ := x
    change cons253 (!a,b) (reduce253 (turn253 l)) = turn253 (cons253 (a,b) (reduce253 l))
    rw [ih]
    cases reduce253 l with
    | nil => rfl
    | cons y t =>
      obtain ⟨c,d⟩ := y
      cases a <;> cases c <;> simp [turn253,cons253]

theorem selectedV7253Reduce (w l : Word251) :
    point251 (l ++ w) = point251 (l ++ reduce253 w) := by
  induction w generalizing l with
  | nil => rfl
  | cons x w ih =>
    obtain ⟨a,b⟩ := x
    have e : point251 (l ++ (a,b)::w) = point251 (l ++ (a,b)::reduce253 w) := by
      simpa only [List.append_assoc,List.singleton_append] using ih (l ++ [(a,b)])
    refine e.trans ?_
    rw [reduce253]
    cases reduce253 w with
    | nil => rfl
    | cons y t =>
      obtain ⟨c,d⟩ := y
      by_cases h : a = c
      · subst c
        simp only [cons253,↓reduceIte]
        exact Quot.sound (Move251.join l a b d t)
      simp only [cons253,if_neg h]

noncomputable def orbit253 : Bar251 → Set Word251 :=
  Quot.lift (fun w => {reduce253 w,turn253 (reduce253 w)}) (by
    intro x y h
    cases h with
    | join l a u v t =>
      exact congrArg (fun z => ({z,turn253 z} : Set Word251)) (selectedV7253Merge l a u v t)
    | flip =>
      change ({reduce253 (turn253 y),turn253 (reduce253 (turn253 y))} : Set Word251) =
        {reduce253 y,turn253 (reduce253 y)}
      rw [selectedV7253Equivariant,selectedV7253Turn]
      ext w
      simp only [Set.mem_insert_iff,Set.mem_singleton_iff]
      tauto)

theorem selectedV7253Orbit (x y : Word251) :
    point251 x = point251 y ↔
      reduce253 x = reduce253 y ∨ reduce253 x = turn253 (reduce253 y) := by
  constructor
  · intro h
    have a : reduce253 x ∈ orbit253 (point251 x) := Or.inl rfl
    rw [h] at a
    exact a
  have a (z : Word251) : point251 z = point251 (reduce253 z) := selectedV7253Reduce z []
  rw [a x,a y]
  rintro (e|e)
  · rw [e]
  rw [e]
  exact Quot.sound (.flip _)

noncomputable def word253 (z : Cell253) :=
  weighted251 (trace249 (z.1+1) (path252 z.2.1)) (fun i => z.2.2.val (ix242 z.1 i))

theorem selectedV7253CellEq (x y : Cell253) :
    read253 x = read253 y ↔
      reduce253 (word253 x) = reduce253 (word253 y) ∨
      reduce253 (word253 x) = turn253 (reduce253 (word253 y)) := by
  rw [← selectedV7253Orbit]
  exact ⟨fun h => congrArg (fun z : Real252 =>
    (show {z : Bar251 // ∃ m b t, baseMap251 m b t = z} from z).val) h,fun h => Subtype.ext h⟩
end Reduction


#print axioms selectedV7253Ratio
#print axioms selectedV7253Coordinate
#print axioms selectedV7253Largest
#print axioms selectedV7253Inverse
#print axioms selectedV7253Cover
#print axioms selectedV7253Continuous
#print axioms selectedV7253Face
#print axioms selectedV7253Difference
#print axioms selectedV7253Mesh
#print axioms selectedV7253Small
#print axioms selectedV7253Relative
#print axioms selectedV7253Identify
#print axioms selectedV7253Bijective
#print axioms selectedV7253Chart
#print axioms selectedV7253Skeletal
#print axioms selectedV7253Tiles
#print axioms selectedV7253Test
#print axioms selectedV7253Mono
#print axioms selectedV7253Onto
#print axioms selectedV7253Pages
#print axioms selectedV7253NoFour
#print axioms selectedV7253Detect
#print axioms selectedV7253Reflect
#print axioms selectedV7253Mixed
#print axioms selectedV7253Move
#print axioms selectedV7253Image
#print axioms selectedV7253Nested
#print axioms selectedV7253Disjoint
#print axioms selectedV7253Bound
#print axioms selectedV7253Faithful
#print axioms selectedV7253Piece
#print axioms selectedV7253Join
#print axioms selectedV7253Graft
#print axioms selectedV7253NestedMetric
#print axioms selectedV7253SeparateMetric
#print axioms selectedV7253Unit
#print axioms selectedV7253GraftContinuous
#print axioms selectedV7253Local
#print axioms selectedV7253Kernel
#print axioms selectedV7253Double
#print axioms selectedV7253TwoStep
#print axioms selectedV7253Integral
#print axioms selectedV7253Combine
#print axioms selectedV7253Merge
#print axioms selectedV7253Turn
#print axioms selectedV7253Equivariant
#print axioms selectedV7253Reduce
#print axioms selectedV7253Orbit
#print axioms selectedV7253CellEq
end
end KUOS.Architecture.QiC60KanV7253
