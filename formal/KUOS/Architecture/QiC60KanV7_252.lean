import KUOS.Architecture.QiC60KanV7_251

/-! Polynomial presentation, bar cells and polygon gluing.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7252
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








section Presentation
abbrev Poly252 := MvPolynomial (Fin 3) ℤ
noncomputable def gen252 (i : Fin 3) : Poly252 := MvPolynomial.X i
noncomputable def rel252 : Set Poly252 :=
  {2 * gen252 1, gen252 1 ^ 3, gen252 1 * gen252 2, gen252 2 ^ 2 - 4 * gen252 0}
noncomputable def ideal252 := Ideal.span rel252
abbrev Ring252 := Poly252 ⧸ ideal252
noncomputable def proj252 := Ideal.Quotient.mk ideal252
noncomputable def x252 (i : Fin 3) := proj252 (gen252 i)

theorem selectedV7252Zero (f : Poly252) (h : f ∈ rel252) : proj252 f = 0 :=
  Ideal.Quotient.eq_zero_iff_mem.mpr (Ideal.subset_span h)

theorem selectedV7252Relations :
    x252 1 + x252 1 = 0 ∧ x252 1 ^ 3 = 0 ∧ x252 1 * x252 2 = 0 ∧
    x252 2 ^ 2 = 4 * x252 0 := by
  unfold x252
  refine ⟨?_,?_,?_,?_⟩
  · rw [← two_mul,← map_ofNat proj252 2,← map_mul]
    exact selectedV7252Zero _ (by simp [rel252])
  · rw [← map_pow]
    exact selectedV7252Zero _ (by simp [rel252])
  · rw [← map_mul]
    exact selectedV7252Zero _ (by simp [rel252])
  apply sub_eq_zero.mp
  rw [← map_pow,← map_ofNat proj252 4,← map_mul,← map_sub]
  exact selectedV7252Zero _ (by simp [rel252])

theorem selectedV7252Lift :
    ∃! f : Form248 →+* Ring252, f b248 = x252 1 ∧ f c248 = x252 2 ∧ f v248 = x252 0 := by
  obtain ⟨a,b,c,d⟩ := selectedV7252Relations
  let E := Polynomial.eval₂RingHom (Int.castRingHom Ring252) (x252 0)
  have e : E Polynomial.X = x252 0 := by simp [E]
  rw [← e] at d ⊢
  exact selectedV7248Universal E _ _ a b c d

noncomputable def encode252 := selectedV7252Lift.exists.choose
noncomputable def eval252 : Poly252 →+* Form248 :=
  MvPolynomial.eval₂Hom (Int.castRingHom Form248) ![v248,b248,c248]

theorem selectedV7252Eval (i : Fin 3) : eval252 (gen252 i) = ![v248,b248,c248] i := by
  simp [eval252,gen252]

theorem selectedV7252Kernel : ideal252 ≤ RingHom.ker eval252 := by
  obtain ⟨a,_,b,c,d⟩ := selectedV7248Relations
  apply Ideal.span_le.mpr
  intro f h
  simp only [rel252,Set.mem_insert_iff,Set.mem_singleton_iff] at h
  rw [SetLike.mem_coe,RingHom.mem_ker]
  rcases h with rfl|rfl|rfl|rfl
  · rw [map_mul,map_ofNat,two_mul,selectedV7252Eval]
    exact a
  · rw [map_pow,selectedV7252Eval]
    exact b
  · rw [map_mul,selectedV7252Eval,selectedV7252Eval]
    exact c
  rw [map_sub,map_pow,map_mul,map_ofNat,selectedV7252Eval,selectedV7252Eval]
  change c248 ^ 2 - 4 * v248 = 0
  rw [d]
  ring

noncomputable def decode252 : Ring252 →+* Form248 :=
  Ideal.Quotient.lift ideal252 eval252 (fun _ h => selectedV7252Kernel h)

theorem selectedV7252Decode (i : Fin 3) : decode252 (x252 i) = ![v248,b248,c248] i :=
  selectedV7252Eval i

theorem selectedV7252Encode :
    encode252 b248 = x252 1 ∧ encode252 c248 = x252 2 ∧ encode252 v248 = x252 0 :=
  selectedV7252Lift.exists.choose_spec

theorem selectedV7252Left (y : Form248) : decode252 (encode252 y) = y := by
  obtain ⟨b,c,v⟩ := selectedV7252Encode
  have e : decode252.comp encode252 = RingHom.id Form248 := by
    apply selectedV7248Generators
    · rw [RingHom.comp_apply,b,selectedV7252Decode]; rfl
    · rw [RingHom.comp_apply,c,selectedV7252Decode]; rfl
    · rw [RingHom.comp_apply,v,selectedV7252Decode]; rfl
  exact DFunLike.congr_fun e y

theorem selectedV7252Right (y : Ring252) : encode252 (decode252 y) = y := by
  obtain ⟨f,rfl⟩ := Ideal.Quotient.mk_surjective y
  have e : (encode252.comp decode252).comp proj252 = proj252 := by
    ext i
    · simp only [RingHom.comp_apply]
      rw [show MvPolynomial.C i = (i : Poly252) from map_intCast (MvPolynomial.C : ℤ →+* Poly252) i]
      simp only [map_intCast]
    change encode252 (decode252 (x252 i)) = x252 i
    rw [selectedV7252Decode]
    obtain ⟨b,c,v⟩ := selectedV7252Encode
    fin_cases i
    · exact v
    · exact b
    · exact c
  exact DFunLike.congr_fun e f

noncomputable def normal252 : Form248 ≃+* Ring252 :=
  { encode252 with invFun := decode252
                   left_inv := selectedV7252Left
                   right_inv := selectedV7252Right }

noncomputable def mixed252 : Mixed251 ≃+* Ring252 := ring251.trans normal252

theorem selectedV7252AW (x y : Mixed251) :
    mixed252 (cup251 x y) = mixed252 x * mixed252 y := by
  change normal252 (ring251 (cup251 x y)) = _
  exact (congrArg normal252 (selectedV7251Multiply x y)).trans (map_mul normal252 _ _)

theorem selectedV7252List (l : List Atom251) :
    mixed252 (realize251 l) = encode252 (sum251 l) :=
  congrArg encode252 (selectedV7251Realize l)

theorem selectedV7252Detect {R : Type} [CommRing R] (f g : Ring252 →+* R)
    (h : ∀ i, f (x252 i) = g (x252 i)) : f = g := by
  obtain ⟨b,c,v⟩ := selectedV7252Encode
  have e : f.comp encode252 = g.comp encode252 := by
    apply selectedV7248Generators
    · simp only [RingHom.comp_apply,b,h]
    · simp only [RingHom.comp_apply,c,h]
    · simp only [RingHom.comp_apply,v,h]
  apply DFunLike.ext
  intro y
  have t : f (encode252 (decode252 y)) = g (encode252 (decode252 y)) := DFunLike.congr_fun e _
  rwa [selectedV7252Right] at t

theorem selectedV7252Natural {R S : Type} [CommRing R] [CommRing S]
    (f : Ring252 →+* R) (g : Ring252 →+* S) (u : R →+* S)
    (h : ∀ i, u (f (x252 i)) = g (x252 i)) (z : Mixed251) :
    u (f (mixed252 z)) = g (mixed252 z) :=
  DFunLike.congr_fun (selectedV7252Detect (u.comp f) g h) _
end Presentation

section Bar
abbrev Labels252 := ℕ → Bool
def edge252 (b : Labels252) (i : ℕ) := decide (b i ≠ b (i+1))
def path252 (e : Labels252) : Labels252
  | 0 => false
  | i+1 => if e i then !(path252 e i) else path252 e i

theorem selectedV7252Edges (e : Labels252) : edge252 (path252 e) = e := by
  funext i
  unfold edge252
  rw [path252]
  cases e i <;> cases path252 e i <;> rfl

theorem selectedV7252Path (b : Labels252) :
    path252 (edge252 b) = if b 0 then Bool.not ∘ b else b := by
  funext i
  induction i with
  | zero => cases h : b 0 <;> simp [path252,h]
  | succ i ih =>
    rw [path252,ih]
    unfold edge252
    cases b 0 <;> simp only [Bool.false_eq_true,↓reduceIte,Function.comp_apply] <;>
      cases b i <;> cases b (i+1) <;> rfl

theorem selectedV7252Flip (l : List Bool) (w : ℕ → ℝ) :
    weighted251 (l.map Bool.not) w = (weighted251 l w).map (Prod.map Bool.not id) := by
  induction l generalizing w with
  | nil => rfl
  | cons b l ih =>
    simp only [List.map_cons,weighted251,ih]
    split <;> rfl

theorem selectedV7252Deck (m : ℕ) (b : Labels252) (t : D m) :
    baseMap251 m (Bool.not ∘ b) t = baseMap251 m b t := by
  unfold baseMap251
  rw [← selectedV7250MapTrace,selectedV7252Flip]
  exact Quot.sound (.flip _)

def Real252 := {z : Bar251 // ∃ m b t, baseMap251 m b t = z}
noncomputable def chart252 (m : ℕ) (b : Labels252) (t : D m) : Real252 :=
  ⟨baseMap251 m b t,m,b,t,rfl⟩

theorem selectedV7252Normalize (m : ℕ) (b : Labels252) :
    chart252 m (path252 (edge252 b)) = chart252 m b := by
  rw [selectedV7252Path]
  split
  · funext t
    exact Subtype.ext (selectedV7252Deck _ _ _)
  rfl

@[reducible] noncomputable def final252 (u : Labels252 → Labels252) : TopologicalSpace Real252 where
  IsOpen s := ∀ m b, IsOpen (chart252 m (u b) ⁻¹' s)
  isOpen_univ := by intro m b; simp
  isOpen_inter := by
    intro s t h g m b
    exact (h m b).inter (g m b)
  isOpen_sUnion := by
    intro S h m b
    rw [Set.preimage_sUnion]
    exact isOpen_biUnion (fun s a => h s a m b)

theorem selectedV7252Topology : final252 id = final252 path252 := by
  apply TopologicalSpace.ext
  funext s
  apply propext
  constructor
  · intro h m b
    exact h m (path252 b)
  intro h m b
  have e := h m (edge252 b)
  rw [selectedV7252Normalize] at e
  exact e

instance : TopologicalSpace Real252 := final252 id

theorem selectedV7252Continuous (m : ℕ) (b : Labels252) : Continuous (chart252 m b) :=
  continuous_def.mpr (fun _ h => h m b)

theorem selectedV7252Coverage (z : Real252) : ∃ m e t, chart252 m (path252 e) t = z := by
  obtain ⟨m,b,t,h⟩ := (show {z : Bar251 // ∃ m b t, baseMap251 m b t = z} from z).property
  exact ⟨m,edge252 b,t,by rw [selectedV7252Normalize]; exact Subtype.ext h⟩

noncomputable def layer252 (p : ℕ) : Set Real252 := {z | skeletal251 p (show {z : Bar251 // ∃ m b t, baseMap251 m b t = z} from z).val}

theorem selectedV7252Level (p m : ℕ) (b : Labels252) :
    Set.range (chart252 m b) ⊆ layer252 p ↔ skeleton248 p (trace249 (m+1) b) := by
  rw [← selectedV7251Preimage]
  constructor
  · intro h t
    exact (selectedV7251Short _ _).mp (h ⟨t,rfl⟩)
  rintro h _ ⟨t,rfl⟩
  exact (selectedV7251Short _ _).mpr (h t)

theorem selectedV7252Relative (k i : ℤ) (F : sections251 k) :
    F ∈ relative251 k i ↔
      ∀ m s b (p : ℕ), (p:ℤ) < i →
        Set.range (chart252 m b) ⊆ layer252 p → F.val m s b = 0 := by
  rw [selectedV7251RelativeBase]
  simp only [selectedV7252Level,selectedV7251Preimage]

noncomputable def tower252 (k : ℤ) : Tower245 (sections251 k) where
  level i := {
    carrier := { F | ∀ m s b (p : ℕ), (p:ℤ) < i →
        Set.range (chart252 m b) ⊆ layer252 p → F.val m s b = 0 }
    zero_mem' := (selectedV7252Relative k i _).mp (relative251 k i).zero_mem
    add_mem' := fun a b => (selectedV7252Relative k i _).mp ((relative251 k i).add_mem
      ((selectedV7252Relative k i _).mpr a) ((selectedV7252Relative k i _).mpr b))
    neg_mem' := fun a => (selectedV7252Relative k i _).mp ((relative251 k i).neg_mem
      ((selectedV7252Relative k i _).mpr a)) }
  lower := by intro i j h f e m s b p t; exact e m s b p (lt_of_lt_of_le t h)
  delta := (singularTower251 k).delta
  square := (singularTower251 k).square
  preserves := by
    intro i x h
    exact (selectedV7252Relative k i _).mp ((singularTower251 k).preserves i x
      ((selectedV7252Relative k i x).mpr h))

theorem selectedV7252Tower (k : ℤ) : tower252 k = singularTower251 k := by
  have e : (tower252 k).level = (singularTower251 k).level := by
    funext i
    exact SetLike.ext (fun x => (selectedV7252Relative k i x).symm)
  have aux (A B' : Tower245 (sections251 k)) (h : A.level = B'.level)
      (d : A.delta = B'.delta) : A = B' := by
    cases A; cases B'; cases h; cases d; rfl
  exact aux _ _ e rfl

theorem selectedV7252Pages (k : ℤ) :
    ∃ f : FilterMap245 (tower252 k) (image250 (double250 k)),
      (∀ i, Function.Bijective (pageMap245 f 0 i)) ∧
      ∀ r : ℕ, ∃ e : ∀ i, Page245 (tower252 k) r i ≃+ Page245 (image250 (double250 k)) r i,
        (∀ i x, e i x = pageMap245 f r i x) ∧
        ∀ i x, pageD245 (image250 (double250 k)) r i (e i x) =
          e (i+r+1) (pageD245 (tower252 k) r i x) := by
  rw [selectedV7252Tower]
  exact ⟨comparison251 k,selectedV7251Initial k,selectedV7251Pages k⟩
end Bar

section Singular
noncomputable def mix252 (t : I) (x y : D n) : D n :=
  ⟨fun i => (1-t.val)*x.val i + t.val*y.val i,by
    constructor
    · intro i
      exact add_nonneg (mul_nonneg (sub_nonneg.mpr t.property.2) (x.property.1 i))
        (mul_nonneg t.property.1 (y.property.1 i))
    rw [Finset.sum_add_distrib,← Finset.mul_sum,← Finset.mul_sum,x.property.2,y.property.2]
    ring⟩

theorem selectedV7252Start (x y : D n) : mix252 0 x y = x := by
  ext i
  simp [mix252]

theorem selectedV7252End (x y : D n) : mix252 1 x y = y := by
  ext i
  simp [mix252]

theorem selectedV7252Fixed (t : I) (x : D n) : mix252 t x x = x := by
  apply Subtype.ext
  funext i
  change (1-t.val)*x.val i + t.val*x.val i = x.val i
  ring

theorem selectedV7252Face (t : I) (x y : D n) (i : Fin (n+1))
    (a : x.val i = 0) (b : y.val i = 0) : (mix252 t x y).val i = 0 := by
  simp [mix252,a,b]

variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7252Homotopy (s : C(D n,Z)) (u v : C(D p,D n)) (A : Set (D p))
    (h : Set.EqOn u v A) :
    ∃ H : C(I × D p,Z), (∀ x, H (0,x) = s (u x)) ∧ (∀ x, H (1,x) = s (v x)) ∧
      (∀ t x, x ∈ A → H (t,x) = s (u x)) ∧ Set.range H ⊆ Set.range s := by
  let F : I × D p → D n := fun z => mix252 z.1 (u z.2) (v z.2)
  have c : Continuous F := by
    unfold F mix252
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    have ct : Continuous (fun z : I × D p => z.1.val) := continuous_subtype_val.comp continuous_fst
    have cu : Continuous (fun z : I × D p => (u z.2).val i) :=
      (continuous_apply i).comp (continuous_subtype_val.comp (u.continuous.comp continuous_snd))
    have cv : Continuous (fun z : I × D p => (v z.2).val i) :=
      (continuous_apply i).comp (continuous_subtype_val.comp (v.continuous.comp continuous_snd))
    exact ((continuous_const.sub ct).mul cu).add (ct.mul cv)
  refine ⟨⟨s ∘ F,s.continuous.comp c⟩,?_,?_,?_,?_⟩
  · intro x
    exact congrArg s (selectedV7252Start _ _)
  · intro x
    exact congrArg s (selectedV7252End _ _)
  · intro t x a
    change s (mix252 t (u x) (v x)) = _
    rw [← h a,selectedV7252Fixed]
  rintro _ ⟨z,rfl⟩
  exact ⟨F z,rfl⟩

noncomputable def shrink252 (a : D n) : ℕ → D n → D n
  | 0,x => x
  | m+1,x => mix252 ⟨1/2,by constructor <;> norm_num⟩ a (shrink252 a m x)

theorem selectedV7252Shrink (a x y : D n) (m : ℕ) (i : Fin (n+1)) :
    (shrink252 a m x).val i - (shrink252 a m y).val i =
      (1/2:ℝ)^m * (x.val i - y.val i) := by
  induction m with
  | zero => simp [shrink252]
  | succ m ih =>
    simp only [shrink252,mix252,pow_succ]
    linear_combination ih / 2

theorem selectedV7252Small (s : C(D n,Z)) (a : D n) (V : Set Z) (h : IsOpen V)
    (e : s a ∈ V) (x : D n) :
    ∀ᶠ m in Filter.atTop, s (shrink252 a m x) ∈ V := by
  have f (m : ℕ) : shrink252 a m a = a := by
    induction m with
    | zero => rfl
    | succ m ih => rw [shrink252,ih,selectedV7252Fixed]
  have t : Filter.Tendsto (fun m => shrink252 a m x) Filter.atTop (𝓝 a) := by
    apply tendsto_subtype_rng.mpr
    apply tendsto_pi_nhds.mpr
    intro i
    have b := (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0:ℝ) ≤ 1/2)
      (by norm_num : (1:ℝ)/2 < 1)).mul_const (x.val i - a.val i)
    have d := b.add_const (a.val i)
    rw [zero_mul,zero_add] at d
    apply d.congr'
    filter_upwards with m
    have g := selectedV7252Shrink a x a m i
    rw [f] at g
    exact (sub_eq_iff_eq_add.mp g).symm
  exact (s.continuous.continuousAt.tendsto.comp t).eventually (h.mem_nhds e)

theorem selectedV7252Unit (x : D n) (i : Fin (n+1)) : x.val i ≤ 1 := by
  have h := Finset.single_le_sum (f := x.val) (fun j _ => x.property.1 j) (Finset.mem_univ i)
  exact h.trans_eq x.property.2

theorem selectedV7252Limit (a : D n) (x : ℕ → D n) :
    Filter.Tendsto (fun m => shrink252 a m (x m)) Filter.atTop (𝓝 a) := by
  have f (m : ℕ) : shrink252 a m a = a := by
    induction m with
    | zero => rfl
    | succ m ih => rw [shrink252,ih,selectedV7252Fixed]
  apply tendsto_subtype_rng.mpr
  apply tendsto_pi_nhds.mpr
  intro i
  apply tendsto_iff_dist_tendsto_zero.mpr
  apply squeeze_zero (fun _ => dist_nonneg) _ (tendsto_pow_atTop_nhds_zero_of_lt_one
    (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num : (1:ℝ)/2 < 1))
  intro m
  change dist ((shrink252 a m (x m)).val i) (a.val i) ≤ _
  have e := selectedV7252Shrink a (x m) a m i
  rw [f] at e
  rw [Real.dist_eq,e,abs_mul,abs_of_nonneg (by positivity : (0:ℝ) ≤ (1/2:ℝ)^m)]
  apply mul_le_of_le_one_right (by positivity)
  have u := selectedV7252Unit (x m) i
  have v := selectedV7252Unit a i
  have h := (x m).property.1 i
  have g := a.property.1 i
  rw [abs_le]
  constructor <;> linarith

theorem selectedV7252Uniform (s : C(D n,Z)) (a : D n) (V : Set Z) (h : IsOpen V)
    (e : s a ∈ V) :
    ∀ᶠ m in Filter.atTop, ∀ x : D n, s (shrink252 a m x) ∈ V := by
  classical
  let x (m : ℕ) : D n := if g : ∃ y, s (shrink252 a m y) ∉ V then g.choose else a
  have t := (s.continuous.continuousAt.tendsto.comp (selectedV7252Limit a x)).eventually
    (h.mem_nhds e)
  filter_upwards [t] with m hm y
  change s (shrink252 a m (x m)) ∈ V at hm
  by_contra b
  have g : ∃ z, s (shrink252 a m z) ∉ V := ⟨y,b⟩
  exact g.choose_spec (by simpa only [x,dif_pos g] using hm)
end Singular

section Polygon
variable {m : ℕ}
structure Side252 (i : Chord248 n) (b : Bool) (m : ℕ) where
  f : Fin (m+2) → Fin (n+2)
  mono : StrictMono f
  valid : ∀ j, proper248 j ↔ proper248 (chordMap251 f j) ∧ chordMap251 f j ≠ i
  region : ∀ j, proper248 j → inner250 i (chordMap251 f j) = b ∧
    ¬interlace248 i (chordMap251 f j) ∧ ¬interlace248 (chordMap251 f j) i
  covers : ∀ j, proper248 j → j ≠ i → inner250 i j = b →
    ¬interlace248 i j → ¬interlace248 j i → ∃ l, chordMap251 f l = j

variable {i : Chord248 n} {b : Bool} (S : Side252 i b m)
noncomputable def extend252 (w : Metric248 m) (j : Chord248 n) : I := by
  classical
  exact if h : ∃ l, chordMap251 S.f l = j then w.val h.choose else 0

theorem selectedV7252Read (w : Metric248 m) (l : Chord248 m) :
    extend252 S w (chordMap251 S.f l) = w.val l := by
  have a : ∃ u, chordMap251 S.f u = chordMap251 S.f l := ⟨l,rfl⟩
  have e : a.choose = l := Prod.ext (S.mono.injective (congrArg Prod.fst a.choose_spec))
    (S.mono.injective (congrArg Prod.snd a.choose_spec))
  unfold extend252
  rw [dif_pos a,e]

theorem selectedV7252Support (w : Metric248 m) (j : Chord248 n)
    (h : extend252 S w j ≠ 0) :
    ∃ l, chordMap251 S.f l = j ∧ w.val l ≠ 0 := by
  unfold extend252 at h
  split at h
  · rename_i a
    exact ⟨_,a.choose_spec,h⟩
  exact (h rfl).elim

noncomputable def expand252 (hi : proper248 i) (w : Metric248 m) : piece250 i b := by
  have a (j) (h : extend252 S w j ≠ 0) :
      (proper248 j ∧ j ≠ i) ∧ inner250 i j = b ∧ ¬interlace248 i j ∧ ¬interlace248 j i := by
    obtain ⟨l,rfl,t⟩ := selectedV7252Support S w j h
    exact ⟨(S.valid l).mp (w.property.1 _ t),S.region l (w.property.1 _ t)⟩
  have c : compatible248 (extend252 S w) := by
    refine ⟨fun j h => (a j h).1.1,?_⟩
    intro j l h g
    obtain ⟨u,rfl,t⟩ := selectedV7252Support S w j h
    obtain ⟨v,rfl,r⟩ := selectedV7252Support S w l g
    exact fun e => w.property.2 u v t r ((selectedV7251Crossing S.f S.mono u v).mp e)
  exact ⟨⟨⟨extend252 S w,c⟩,⟨hi,fun j h => (a j h).2.2⟩,
    by exact Classical.byContradiction (fun h => (a i h).1.2 rfl)⟩,
    fun j h => Classical.byContradiction (fun g => h (a j g).2.1)⟩

noncomputable def contract252 (w : piece250 i b) : Metric248 m :=
  restrictMetric251 S.f S.mono w.val.val (fun l h => (S.valid l).mpr
    ⟨w.val.val.property.1 _ h,fun e => h (e.symm ▸ w.val.property.2)⟩)

theorem selectedV7252Undo (hi : proper248 i) (w : Metric248 m) :
    contract252 S (expand252 S hi w) = w :=
  Subtype.ext (funext (selectedV7252Read S w))

theorem selectedV7252Recover (hi : proper248 i) (w : piece250 i b) :
    expand252 S hi (contract252 S w) = w := by
  apply Subtype.ext
  apply Subtype.ext
  apply Subtype.ext
  funext j
  change extend252 S (contract252 S w) j = w.val.val.val j
  by_cases h : ∃ l, chordMap251 S.f l = j
  · obtain ⟨l,rfl⟩ := h
    exact selectedV7252Read S _ l
  rw [extend252,dif_neg h]
  symm
  by_contra g
  have r := w.val.property.1.2 j g
  exact h (S.covers j (w.val.val.property.1 _ g) (fun e => g (e.symm ▸ w.val.property.2))
    (by by_contra t; exact g (w.property j t)) r.1 r.2)

noncomputable def sideHomeo252 (hi : proper248 i) : piece250 i b ≃ₜ Metric248 m where
  toFun := contract252 S
  invFun := expand252 S hi
  left_inv := selectedV7252Recover S hi
  right_inv := selectedV7252Undo S hi
  continuous_toFun := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro j
    exact (continuous_apply (chordMap251 S.f j)).comp
      (continuous_subtype_val.comp (continuous_subtype_val.comp continuous_subtype_val))
  continuous_invFun := by
    apply Continuous.subtype_mk
    apply Continuous.subtype_mk
    apply Continuous.subtype_mk
    apply continuous_pi
    intro j
    change Continuous (fun w : Metric248 m => extend252 S w j)
    unfold extend252
    by_cases e : ∃ l, chordMap251 S.f l = j
    · simp only [dif_pos e]
      exact (continuous_apply _).comp continuous_subtype_val
    simp only [dif_neg e]
    exact continuous_const

def inside252 (a : Fin (q+1)) (p : ℕ) : Side252 (seam251 a p) true p where
  f := innerIndex251 a
  mono := by intro x y e; change a.val+x.val < a.val+y.val; omega
  valid := selectedV7251InnerProper a
  region := by
    intro j _
    simp only [inner250,decide_eq_true_eq,interlace248,chordMap251,innerIndex251,seam251,
      Fin.le_def,Fin.lt_def]
    omega
  covers := by
    intro j h _ r _ _
    simp only [inner250,decide_eq_true_eq,seam251,Fin.le_def] at r
    unfold proper248 at h
    refine ⟨(⟨j.1.val-a.val,by omega⟩,⟨j.2.val-a.val,by omega⟩),?_⟩
    apply Prod.ext <;> apply Fin.ext <;> simp only [chordMap251,innerIndex251] <;> omega

theorem selectedV7252Skip (a : Fin (q+1)) (p : ℕ) (j : Fin (p+q+2))
    (h : j.val ≤ a.val ∨ a.val+p+1 ≤ j.val) :
    ∃ l, outerIndex251 (p := p) a l = j := by
  rcases h with h|h
  · exact ⟨⟨j.val,by omega⟩,Fin.ext (if_pos h)⟩
  refine ⟨⟨j.val-p,by omega⟩,?_⟩
  apply Fin.ext
  simp only [outerIndex251,skip251]
  split <;> omega

def outside252 (a : Fin (q+1)) (p : ℕ) : Side252 (seam251 a p) false q where
  f := outerIndex251 a
  mono := fun _ _ e => (selectedV7251Outer _ _ _ _).mpr e
  valid := selectedV7251OuterProper a p
  region := by
    intro j h
    unfold proper248 at h
    simp only [inner250,decide_eq_false_iff_not,interlace248,chordMap251,outerIndex251,
      seam251,Fin.le_def,Fin.lt_def,skip251]
    split_ifs <;> omega
  covers := by
    intro j h _ r u v
    simp only [inner250,decide_eq_false_iff_not,interlace248,seam251,Fin.le_def,Fin.lt_def] at r u v
    unfold proper248 at h
    obtain ⟨x,hx⟩ := selectedV7252Skip a p j.1 (by omega)
    obtain ⟨y,hy⟩ := selectedV7252Skip a p j.2 (by omega)
    exact ⟨(x,y),Prod.ext hx hy⟩

theorem selectedV7252Seam (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q) :
    proper248 (seam251 a p) := by
  simp only [proper248,seam251]
  omega

noncomputable def cut252 (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q) :
    facet249 (seam251 a p) ≃ₜ Metric248 p × Metric248 q :=
  (facetHomeo250 _).trans ((sideHomeo252 (inside252 a p) (selectedV7252Seam a hp hq)).prodCongr
    (sideHomeo252 (outside252 a p) (selectedV7252Seam a hp hq)))

theorem selectedV7252Restrict (w : link249 i) (l : Chord248 m) :
    (contract252 S (restrict250 i b w)).val l = w.val.val (chordMap251 S.f l) := by
  by_cases e : inner250 i (chordMap251 S.f l) = b
  · exact if_pos e
  have z : w.val.val (chordMap251 S.f l) = 0 := by
    by_contra h
    exact e (S.region l ((S.valid l).mpr
      ⟨w.val.property.1 _ h,fun g => h (g.symm ▸ w.property.2)⟩)).1
  exact (if_neg e).trans z.symm

theorem selectedV7252Split (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q)
    (w : facet249 (seam251 a p)) : cut252 a hp hq w = split251 a w := by
  apply Prod.ext
  · exact Subtype.ext (funext (selectedV7252Restrict (inside252 a p) (detach249 _ w)))
  · exact Subtype.ext (funext (selectedV7252Restrict (outside252 a p) (detach249 _ w)))

theorem selectedV7252Glue (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q) :
    Continuous (split251 (p := p) a) ∧
    ∃ glue : C(Metric248 p × Metric248 q,facet249 (seam251 a p)),
      (∀ w, glue (split251 a w) = w) ∧ ∀ z, split251 a (glue z) = z := by
  have e : split251 a = ⇑(cut252 a hp hq) := (funext (selectedV7252Split a hp hq)).symm
  rw [e]
  exact ⟨(cut252 a hp hq).continuous,⟨_,(cut252 a hp hq).symm.continuous⟩,
    (cut252 a hp hq).symm_apply_apply,(cut252 a hp hq).apply_symm_apply⟩
end Polygon


#print axioms selectedV7252Zero
#print axioms selectedV7252Relations
#print axioms selectedV7252Lift
#print axioms selectedV7252Eval
#print axioms selectedV7252Kernel
#print axioms selectedV7252Decode
#print axioms selectedV7252Encode
#print axioms selectedV7252Left
#print axioms selectedV7252Right
#print axioms selectedV7252AW
#print axioms selectedV7252List
#print axioms selectedV7252Detect
#print axioms selectedV7252Natural
#print axioms selectedV7252Edges
#print axioms selectedV7252Path
#print axioms selectedV7252Flip
#print axioms selectedV7252Deck
#print axioms selectedV7252Normalize
#print axioms selectedV7252Topology
#print axioms selectedV7252Continuous
#print axioms selectedV7252Coverage
#print axioms selectedV7252Level
#print axioms selectedV7252Relative
#print axioms selectedV7252Tower
#print axioms selectedV7252Pages
#print axioms selectedV7252Start
#print axioms selectedV7252End
#print axioms selectedV7252Fixed
#print axioms selectedV7252Face
#print axioms selectedV7252Homotopy
#print axioms selectedV7252Shrink
#print axioms selectedV7252Small
#print axioms selectedV7252Unit
#print axioms selectedV7252Limit
#print axioms selectedV7252Uniform
#print axioms selectedV7252Read
#print axioms selectedV7252Support
#print axioms selectedV7252Undo
#print axioms selectedV7252Recover
#print axioms selectedV7252Skip
#print axioms selectedV7252Seam
#print axioms selectedV7252Restrict
#print axioms selectedV7252Split
#print axioms selectedV7252Glue
end
end KUOS.Architecture.QiC60KanV7252
