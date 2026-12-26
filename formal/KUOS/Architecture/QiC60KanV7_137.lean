import KUOS.Architecture.QiC60KanV7_136

/-! Homotopy lifting and explicit circle torsors on the parity cover.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7137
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
local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "p₀" => selectedV7128Parity
local notation "e₀" => HomotopyGroup.pi1MulEquivFundamentalGroup
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere


local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

theorem selectedV7137Homotopy {Z : Type} [TopologicalSpace Z]
    (H : C(I × Z,X₀)) (f : C(Z,B₆)) (h : ∀ a, H (0,a) = p₇ (f a)) :
    ∃! G : C(I × Z,B₆), p₇ ∘ G = H ∧ ∀ a, G (0,a) = f a := by
  let c := selectedV7131Cover
  exact ⟨c.liftHomotopy H f h,⟨c.liftHomotopy_lifts H f h,c.liftHomotopy_zero H f h⟩,
    fun G e => (c.eq_liftHomotopy_iff' h G).mpr e⟩

theorem selectedV7137Fixed {Z : Type} [TopologicalSpace Z] (G : C(I × Z,B₆))
    (a : Z) (h : ∀ s t : I, p₇ (G (s,a)) = p₇ (G (t,a))) (t : I) :
    G (t,a) = G (0,a) :=
  selectedV7131Cover.const_of_comp
    (show Continuous (fun u : I => G (u,a)) from G.continuous.comp
      (continuous_id.prodMk continuous_const)) h t 0

theorem selectedV7137Distinct (q : D₆ n) (x : S₆ n) :
    Function.Injective (fun b => L₇ q b x) := by
  obtain ⟨t,ht⟩ := selectedV7129Nonzero (selectedV7129Color q) x
  intro b d e
  have h := congrArg (fun p : B₆ => p.val.2.val t) e
  change selectedV7129Signal (c₇ q b) x.val t = selectedV7129Signal (c₇ q d) x.val t at h
  unfold selectedV7136Color at h
  rw [selectedV7129Flip,selectedV7129Flip] at h
  have u := mul_right_cancel₀ ht h
  cases b <;> cases d
  · rfl
  · norm_num [selectedV7129Sign] at u
  · norm_num [selectedV7129Sign] at u
  · rfl

theorem selectedV7137Fiber (q : D₆ n) (x : S₆ n) (p : B₆) (e : p₇ p = A₇ q x) :
    ∃ b, L₇ q b x = p := by
  let a := (selectedV7131Double (A₇ q x)).fiberHomeomorph
  let f : Bool → ↥(p₇ ⁻¹' {A₇ q x}) := fun b => ⟨L₇ q b x,rfl⟩
  have inj : Function.Injective (a.symm ∘ f) :=
    a.symm.injective.comp (fun _ _ h => selectedV7137Distinct q x (congrArg Subtype.val h))
  obtain ⟨b,hb⟩ := Finite.surjective_of_injective inj (a.symm ⟨p,e⟩)
  exact ⟨b,congrArg Subtype.val (a.symm.injective hb)⟩

theorem selectedV7137Present (p : B₆) :
    ∃ (k : ℕ) (q : D₆ k) (b : Bool) (x : S₆ k), L₇ q b x = p := by
  obtain ⟨k,q,x,h⟩ := selectedV7133Present (p₇ p)
  obtain ⟨b,e⟩ := selectedV7137Fiber q x p h.symm
  exact ⟨k,q,b,x,e⟩

theorem selectedV7137Open (W : Set B₆)
    (h : ∀ k (q : D₆ k) (b : Bool), IsOpen ((L₇ q b) ⁻¹' W)) : IsOpen W := by
  apply isOpen_iff_mem_nhds.mpr
  intro p hp
  obtain ⟨V,o,pv,inj⟩ := selectedV7131Cover.isLocalHomeomorph.isLocallyInjective p
  have a : IsOpen (p₇ '' (V ∩ W)) := by
    apply selectedV7133Open
    intro k q
    have eq : (A₇ q) ⁻¹' (p₇ '' (V ∩ W)) = ⋃ b : Bool, (L₇ q b) ⁻¹' (V ∩ W) := by
      ext x
      constructor
      · rintro ⟨y,hy,e⟩
        obtain ⟨b,rfl⟩ := selectedV7137Fiber q x y e
        exact Set.mem_iUnion.mpr ⟨b,hy⟩
      · intro e
        obtain ⟨b,hb⟩ := Set.mem_iUnion.mp e
        exact ⟨L₇ q b x,hb,rfl⟩
    rw [eq]
    exact isOpen_iUnion fun b => (o.preimage (L₇ q b).continuous).inter (h k q b)
  refine Filter.mem_of_superset ((o.inter (a.preimage selectedV7131Cover.continuous)).mem_nhds
    (show p ∈ V ∩ (p₇ ⁻¹' (p₇ '' (V ∩ W))) from ⟨pv,p,⟨pv,hp⟩,rfl⟩)) ?_
  rintro y ⟨hy,z,⟨hz,hw⟩,e⟩
  exact (inj hz hy e) ▸ hw

theorem selectedV7137Descend {T : Type}
    (d : ∀ k, D₆ k → Bool → S₆ k → T)
    (coh : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : D₆ j) (b : Bool) (x : S₆ i),
      d i (P₆ f q) (c₇ q b (f 0)) x = d j q b (M₆ f x)) :
    ∃ D : B₆ → T, ∀ k (q : D₆ k) (b : Bool) (x : S₆ k), D (L₇ q b x) = d k q b x := by
  let graph (k : ℕ) (q : D₆ k) (x : S₆ k) : Set (B₆ × T) :=
    Set.range (fun b => (L₇ q b x,d k q b x))
  have nat : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : D₆ j) (x : S₆ i),
      graph i (P₆ f q) x = graph j q (M₆ f x) := by
    intro i j f q x
    ext y
    constructor
    · rintro ⟨a,rfl⟩
      let b := xor a (selectedV7129Color q (f 0))
      have e : c₇ q b (f 0) = a := by
        unfold selectedV7136Color b
        cases a <;> cases selectedV7129Color q (f 0) <;> rfl
      refine ⟨b,?_⟩
      rw [← e]
      exact Prod.ext (selectedV7136LiftMap f q b x).symm (coh f q b x).symm
    · rintro ⟨b,rfl⟩
      refine ⟨c₇ q b (f 0),?_⟩
      exact Prod.ext (selectedV7136LiftMap f q b x) (coh f q b x)
  obtain ⟨G,h⟩ := selectedV7133Descend graph nat
  have ex (p : B₆) : ∃ t, (p,t) ∈ G (p₇ p) := by
    obtain ⟨k,q,b,x,rfl⟩ := selectedV7137Present p
    change ∃ t, (L₇ q b x,t) ∈ G (A₇ q x)
    rw [h]
    exact ⟨_,b,rfl⟩
  choose D hd using ex
  refine ⟨D,?_⟩
  intro k q b x
  have a : (L₇ q b x,D (L₇ q b x)) ∈ G (A₇ q x) := hd (L₇ q b x)
  rw [h] at a
  obtain ⟨b',e⟩ := a
  have eq : b' = b := selectedV7137Distinct q x (congrArg Prod.fst e)
  subst b'
  exact (congrArg Prod.snd e).symm

section Signal
variable {A B : Type} [Fintype A] [LinearOrder A] [Fintype B] [LinearOrder B]

/-- The weight of previous, different phases varies continuously even at coincidences. -/
def selectedV7137Delay (c : A → Circle) (x : A → ℝ) (i : A) : ℝ :=
  ∑ j, x j * (if j < i then ‖(c j : ℂ) - c i‖ else 0)

local notation "H₇" => selectedV7137Delay

def selectedV7137Wave (c : A → Circle) (x : A → ℝ) (t : ℝ) : ℂ :=
  ∑ i, ((x i * max (t - H₇ c x i) 0 : ℝ) : ℂ) * (c i : ℂ)

local notation "V₇" => selectedV7137Wave

theorem selectedV7137Nonzero (c : A → Circle) (x : _root_.stdSimplex ℝ A) :
    ∃ t, V₇ c x.val t ≠ 0 := by
  let S := Finset.univ.filter (fun i => 0 < x.val i)
  have ne : S.Nonempty := by
    by_contra e
    have z : ∑ i, x.val i = 0 := Finset.sum_eq_zero fun i _ =>
      le_antisymm (le_of_not_gt fun h => e ⟨i,Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩⟩)
        (x.property.1 i)
    exact zero_ne_one (z.symm.trans x.property.2)
  let k := S.min' ne
  have pos : 0 < x.val k := (Finset.mem_filter.mp (S.min'_mem ne)).2
  have lo (j : A) (hj : 0 < x.val j) : k ≤ j :=
    S.min'_le _ (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hj⟩)
  have first : H₇ c x.val k = 0 := by
    apply Finset.sum_eq_zero
    intro j _
    by_cases h : j < k
    · rw [show x.val j = 0 from le_antisymm (le_of_not_gt fun hj => h.not_ge (lo j hj))
        (x.property.1 j),zero_mul]
    · rw [if_neg h,mul_zero]
  have cut (i : A) (hi : 0 < x.val i) (e : c i ≠ c k) : 0 < H₇ c x.val i := by
    have a : k < i := lt_of_le_of_ne (lo i hi) (fun h => e (congrArg c h.symm))
    unfold selectedV7137Delay
    refine Finset.sum_pos' ?_ ⟨k,Finset.mem_univ _,?_⟩
    · intro j _
      exact mul_nonneg (x.property.1 j) (by split <;> positivity)
    · rw [if_pos a]
      exact mul_pos pos (norm_pos_iff.mpr (sub_ne_zero.mpr (fun h => e (Subtype.ext h.symm))))
  let D := insert 1 ((Finset.univ.image (H₇ c x.val)).filter (0 < ·))
  have neD : D.Nonempty := ⟨1,Finset.mem_insert_self _ _⟩
  let t := D.min' neD
  have ht : 0 < t := by
    rcases Finset.mem_insert.mp (D.min'_mem neD) with a|a
    · exact lt_of_lt_of_eq zero_lt_one a.symm
    · exact (Finset.mem_filter.mp a).2
  let r := fun i => x.val i * max (t - H₇ c x.val i) 0
  have eq : V₇ c x.val t = ((∑ i, r i : ℝ) : ℂ) * (c k : ℂ) := by
    rw [Complex.ofReal_sum,Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro i _
    by_cases e : c i = c k
    · exact congrArg (fun z : Circle => ((r i : ℝ) : ℂ) * (z : ℂ)) e
    by_cases hi : 0 < x.val i
    · have le : t ≤ H₇ c x.val i := D.min'_le _ (Finset.mem_insert_of_mem
        (Finset.mem_filter.mpr ⟨Finset.mem_image_of_mem _ (Finset.mem_univ i),cut i hi e⟩))
      unfold r
      rw [max_eq_right (sub_nonpos.mpr le),mul_zero,Complex.ofReal_zero,zero_mul,zero_mul]
    · unfold r
      rw [le_antisymm (le_of_not_gt hi) (x.property.1 i),zero_mul,Complex.ofReal_zero,
        zero_mul,zero_mul]
  have hr : 0 < ∑ i, r i := by
    refine Finset.sum_pos' (fun i _ => mul_nonneg (x.property.1 i) (le_max_right _ _))
      ⟨k,Finset.mem_univ _,?_⟩
    unfold r
    rw [first,sub_zero,max_eq_left ht.le]
    exact mul_pos pos ht
  exact ⟨t,eq.symm ▸ mul_ne_zero (Complex.ofReal_ne_zero.mpr hr.ne') (Circle.coe_ne_zero _)⟩

theorem selectedV7137Group (f : A → B) (hf : Monotone f) (c : B → Circle)
    (x : _root_.stdSimplex ℝ A) (i : A) :
    H₇ c (M₆ f x).val (f i) = H₇ (c ∘ f) x.val i := by
  unfold selectedV7137Delay
  rw [selectedV7129Sum]
  apply Finset.sum_congr rfl
  intro j _
  simp only [Function.comp_apply]
  by_cases h : j < i
  · rw [if_pos h]
    rcases (hf h.le).eq_or_lt with e|e
    · simp [e]
    · rw [if_pos e]
  · rw [if_neg h,if_neg (not_lt.mpr (hf (not_lt.mp h)))]

theorem selectedV7137Push (f : A → B) (hf : Monotone f) (c : B → Circle)
    (x : _root_.stdSimplex ℝ A) (t : ℝ) :
    V₇ c (M₆ f x).val t = V₇ (c ∘ f) x.val t := by
  let g := fun j => ((max (t - H₇ c (M₆ f x).val j) 0 : ℝ) : ℂ) * (c j : ℂ)
  have eq : (∑ i, (((M₆ f x).val i : ℝ) : ℂ) * g i) =
      ∑ j, ((x.val j : ℝ) : ℂ) * g (f j) := by
    classical
    rw [← Finset.sum_fiberwise Finset.univ f (fun j => ((x.val j : ℝ) : ℂ) * g (f j))]
    apply Finset.sum_congr rfl
    intro i _
    change ((FunOnFinite.linearMap ℝ ℝ f x.val i : ℝ) : ℂ) * g i = _
    rw [FunOnFinite.linearMap_apply_apply,Complex.ofReal_sum,Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro j hj
    rw [(Finset.mem_filter.mp hj).2]
  unfold g at eq
  simp only [selectedV7137Wave,Complex.ofReal_mul,mul_assoc]
  exact eq.trans (Finset.sum_congr rfl (fun i _ => by rw [selectedV7137Group f hf]; rfl))

theorem selectedV7137Rotate (a : Circle) (c : A → Circle) (x : A → ℝ) (t : ℝ) :
    V₇ (fun i => a * c i) x t = (a : ℂ) * V₇ c x t := by
  have h (i : A) : H₇ (fun j => a * c j) x i = H₇ c x i := by
    unfold selectedV7137Delay
    simp only [Circle.coe_mul,← mul_sub,norm_mul,Circle.norm_coe,one_mul]
  unfold selectedV7137Wave
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [h,Circle.coe_mul,mul_left_comm]

end Signal
local notation "H₇" => selectedV7137Delay
local notation "V₇" => selectedV7137Wave

def selectedV7137Phase (q : D₆ n) (b : Bool) (x : S₆ n) (i : Fin (n+1)) : Circle :=
  AddCircle.toCircle (U₇ q b 0 i x)

local notation "Z₇" => selectedV7137Phase

theorem selectedV7137Shift (f : Fin (m+1) →o Fin (n+1)) (q : D₆ n) (b : Bool) (x : S₆ m) :
    (Z₇ q b (M₆ f x)) ∘ f = fun i =>
      Z₇ q b (M₆ f x) (f 0) * Z₇ (P₆ f q) (c₇ q b (f 0)) x i := by
  funext i
  have eq : U₇ (P₆ f q) (c₇ q b (f 0)) 0 i x = U₇ q b (f 0) (f i) (M₆ f x) :=
    congrArg π₃ (selectedV7136Pull f q b 0 i x)
  simp only [Function.comp_apply,selectedV7137Phase,eq,← AddCircle.toCircle_add,
    selectedV7136Compose q b 0 (f 0) (f i) (Fin.zero_le _) (f.monotone (Fin.zero_le _))]

def selectedV7137Vector (q : D₆ n) (b : Bool) : C(S₆ n,ℝ → ℂ) where
  toFun x := V₇ (Z₇ q b x) x.val
  continuous_toFun := by
    have c (i : Fin (n+1)) : Continuous (fun x : S₆ n => (Z₇ q b x i : ℂ)) :=
      continuous_subtype_val.comp (AddCircle.continuous_toCircle.comp (U₇ q b 0 i).continuous)
    have d (i : Fin (n+1)) : Continuous (fun x : S₆ n => H₇ (Z₇ q b x) x.val i) := by
      unfold selectedV7137Delay
      apply continuous_finset_sum
      intro j _
      apply ((continuous_apply j).comp continuous_subtype_val).mul
      by_cases h : j < i
      · simp only [if_pos h]
        exact ((c j).sub (c i)).norm
      · simp only [if_neg h]
        exact continuous_const
    apply continuous_pi
    intro t
    unfold selectedV7137Wave
    apply continuous_finset_sum
    intro i _
    exact (Complex.continuous_ofReal.comp (((continuous_apply i).comp
      continuous_subtype_val).mul ((continuous_const.sub (d i)).max continuous_const))).mul (c i)

local notation "v₇" => selectedV7137Vector

def selectedV7137Scale (a : Circle) (v : ℝ → ℂ) (t : ℝ) : ℂ := (a : ℂ) * v t
local notation "s₇" => selectedV7137Scale

theorem selectedV7137Map (f : Fin (m+1) →o Fin (n+1)) (q : D₆ n) (b : Bool) (x : S₆ m) :
    v₇ q b (M₆ f x) = s₇ (Z₇ q b (M₆ f x) (f 0)) (v₇ (P₆ f q) (c₇ q b (f 0)) x) := by
  funext t
  change V₇ (Z₇ q b (M₆ f x)) (M₆ f x).val t = _
  rw [selectedV7137Push f f.monotone,selectedV7137Shift,selectedV7137Rotate]
  rfl

def selectedV7137Orbit (v : ℝ → ℂ) : Set (ℝ → ℂ) := Set.range (fun a => s₇ a v)
local notation "O₇" => selectedV7137Orbit

theorem selectedV7137Mul (a b : Circle) (v : ℝ → ℂ) : s₇ a (s₇ b v) = s₇ (a*b) v := by
  funext t
  exact (mul_assoc (a : ℂ) (b : ℂ) (v t)).symm

theorem selectedV7137Same (a : Circle) (v : ℝ → ℂ) : O₇ v = O₇ (s₇ a v) := by
  ext w
  constructor
  · rintro ⟨b,rfl⟩
    exact ⟨b / a,by change s₇ (b/a) (s₇ a v) = s₇ b v; rw [selectedV7137Mul,div_mul_cancel]⟩
  · rintro ⟨b,rfl⟩
    exact ⟨b*a,(selectedV7137Mul b a v).symm⟩

theorem selectedV7137Global :
    ∃ D : B₆ → Set (ℝ → ℂ), ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      D (L₇ q b x) = O₇ (v₇ q b x) := by
  apply selectedV7137Descend (fun _ q b x => O₇ (v₇ q b x))
  intro i j f q b x
  rw [selectedV7137Map,← selectedV7137Same]

def selectedV7137FiberSet := Classical.choose selectedV7137Global
local notation "D₇" => selectedV7137FiberSet

theorem selectedV7137Cell (q : D₆ n) (b : Bool) (x : S₆ n) :
    D₇ (L₇ q b x) = O₇ (v₇ q b x) :=
  Classical.choose_spec selectedV7137Global n q b x

theorem selectedV7137Model (p : B₆) :
    ∃ v : ℝ → ℂ, D₇ p = O₇ v ∧ ∃ t, v t ≠ 0 := by
  obtain ⟨k,q,b,x,rfl⟩ := selectedV7137Present p
  exact ⟨v₇ q b x,selectedV7137Cell q b x,selectedV7137Nonzero (Z₇ q b x) x⟩

theorem selectedV7137Regular (p : B₆) (v : ℝ → ℂ) (hv : v ∈ D₇ p) :
    D₇ p = O₇ v ∧ ∃ t, v t ≠ 0 := by
  obtain ⟨w,e,t,ht⟩ := selectedV7137Model p
  rw [e] at hv
  obtain ⟨a,rfl⟩ := hv
  exact ⟨e.trans (selectedV7137Same a w),t,mul_ne_zero a.coe_ne_zero ht⟩

theorem selectedV7137Torsor (p : B₆) (v w : ℝ → ℂ) (hv : v ∈ D₇ p) (hw : w ∈ D₇ p) :
    ∃! a : Circle, s₇ a v = w := by
  obtain ⟨e,t,ht⟩ := selectedV7137Regular p v hv
  rw [e] at hw
  obtain ⟨a,rfl⟩ := hw
  refine ⟨a,rfl,?_⟩
  intro b h
  exact Subtype.ext (mul_right_cancel₀ ht (congrFun h t))

theorem selectedV7137Member (p : B₆) : (D₇ p).Nonempty := by
  obtain ⟨v,e,_⟩ := selectedV7137Model p
  rw [e]
  exact ⟨_,1,rfl⟩

def selectedV7137Pick (p : B₆) : ℝ → ℂ := Classical.choose (selectedV7137Member p)
local notation "r₇" => selectedV7137Pick

theorem selectedV7137PickMem (p : B₆) : r₇ p ∈ D₇ p :=
  Classical.choose_spec (selectedV7137Member p)

theorem selectedV7137PickCell (q : D₆ n) (b : Bool) (x : S₆ n) :
    ∃ a, r₇ (L₇ q b x) = s₇ a (v₇ q b x) := by
  have h := selectedV7137PickMem (L₇ q b x)
  rw [selectedV7137Cell] at h
  obtain ⟨a,e⟩ := h
  exact ⟨a,e.symm⟩

def selectedV7137Radius (t : ℝ) (p : B₆) : ℝ := ‖r₇ p t‖
local notation "R₇" => selectedV7137Radius

theorem selectedV7137Norm (t : ℝ) (p : B₆) (v : ℝ → ℂ) (h : v ∈ D₇ p) :
    ‖v t‖ = R₇ t p := by
  obtain ⟨a,e,_⟩ := selectedV7137Torsor p (r₇ p) v (selectedV7137PickMem p) h
  rw [← e,selectedV7137Scale,norm_mul,Circle.norm_coe,one_mul]
  rfl

theorem selectedV7137CellMem (q : D₆ n) (b : Bool) (x : S₆ n) :
    v₇ q b x ∈ D₇ (L₇ q b x) := by
  rw [selectedV7137Cell]
  exact ⟨1,by funext t; simp [selectedV7137Scale]⟩

theorem selectedV7137Cont {Y : Type} [TopologicalSpace Y] (g : B₆ → Y)
    (h : ∀ k (q : D₆ k) (b : Bool), Continuous (fun x => g (L₇ q b x))) : Continuous g := by
  apply continuous_def.mpr
  intro W o
  exact selectedV7137Open _ (fun k q b => o.preimage (h k q b))

theorem selectedV7137RadiusCont (t : ℝ) : Continuous (R₇ t) := by
  apply selectedV7137Cont
  intro k q b
  exact ((continuous_apply t).comp (v₇ q b).continuous).norm.congr
    (fun x => selectedV7137Norm t _ _ (selectedV7137CellMem q b x))

def selectedV7137Matrix (t u : ℝ) (p : B₆) : ℂ :=
  r₇ p u * star (r₇ p t)
local notation "M₇" => selectedV7137Matrix

theorem selectedV7137Entry (t u : ℝ) (p : B₆) (v : ℝ → ℂ) (h : v ∈ D₇ p) :
    M₇ t u p = v u * star (v t) := by
  obtain ⟨a,e,_⟩ := selectedV7137Torsor p v (r₇ p) h (selectedV7137PickMem p)
  have ha : (a : ℂ) * star (a : ℂ) = 1 := by
    change (a : ℂ) * (starRingEnd ℂ) (a : ℂ) = 1
    rw [← Circle.coe_inv_eq_conj,← Circle.coe_mul,mul_inv_cancel]
    rfl
  rw [selectedV7137Matrix,← e,selectedV7137Scale,selectedV7137Scale,star_mul]
  calc
    _ = ((a : ℂ) * star (a : ℂ)) * (v u * star (v t)) := by ring
    _ = _ := by rw [ha,one_mul]

theorem selectedV7137MatrixCont (t u : ℝ) : Continuous (M₇ t u) := by
  apply selectedV7137Cont
  intro k q b
  have c (i : ℝ) := (continuous_apply i).comp (v₇ q b).continuous
  exact ((c u).mul (c t).star).congr
    (fun x => (selectedV7137Entry t u _ _ (selectedV7137CellMem q b x)).symm)

def selectedV7137Patch (t : ℝ) : Set B₆ := {p | 0 < R₇ t p}
local notation "P₇" => selectedV7137Patch

theorem selectedV7137PatchOpen (t : ℝ) : IsOpen (P₇ t) :=
  isOpen_lt continuous_const (selectedV7137RadiusCont t)

theorem selectedV7137Cover (p : B₆) : ∃ t, p ∈ P₇ t := by
  obtain ⟨t,ht⟩ := (selectedV7137Regular p _ (selectedV7137PickMem p)).2
  exact ⟨t,norm_pos_iff.mpr ht⟩

def selectedV7137Section (t : ℝ) : C(↥(P₇ t),ℝ → ℂ) where
  toFun p u := M₇ t u p.val / (R₇ t p.val : ℂ)
  continuous_toFun := by
    apply continuous_pi
    intro u
    exact ((selectedV7137MatrixCont t u).comp continuous_subtype_val).div
      (Complex.continuous_ofReal.comp ((selectedV7137RadiusCont t).comp continuous_subtype_val))
      (fun p => Complex.ofReal_ne_zero.mpr (ne_of_gt (show 0 < R₇ t p.val from p.property)))

local notation "S₇" => selectedV7137Section

theorem selectedV7137SectionMem (t : ℝ) (p : ↥(P₇ t)) : S₇ t p ∈ D₇ p.val := by
  have h : 0 < ‖r₇ p.val t‖ := p.property
  let a : Circle := ⟨star (r₇ p.val t) / (R₇ t p.val : ℂ),mem_sphere_zero_iff_norm.mpr (by
    rw [norm_div,norm_star,Complex.norm_real,Real.norm_eq_abs,selectedV7137Radius,
      abs_of_pos h,div_self h.ne'])⟩
  rw [(selectedV7137Regular p.val _ (selectedV7137PickMem p.val)).1]
  refine ⟨a,?_⟩
  funext u
  change star (r₇ p.val t) / (R₇ t p.val : ℂ) * r₇ p.val u =
    r₇ p.val u * star (r₇ p.val t) / (R₇ t p.val : ℂ)
  ring

/-- An actual product chart on the restriction of the total space to each patch. -/
def selectedV7137Chart (t : ℝ) :
    {w : ↥(P₇ t) × (ℝ → ℂ) // w.2 ∈ D₇ w.1.val} ≃ₜ (↥(P₇ t) × Circle) := by
  let E := {w : ↥(P₇ t) × (ℝ → ℂ) // w.2 ∈ D₇ w.1.val}
  have nz (p : ↥(P₇ t)) : S₇ t p t ≠ 0 := by
    apply norm_pos_iff.mp
    rw [selectedV7137Norm t _ _ (selectedV7137SectionMem t p)]
    exact p.property
  let a (w : E) : Circle := Classical.choose
    (selectedV7137Torsor _ _ _ (selectedV7137SectionMem t w.val.1) w.property).exists
  have ha (w : E) : s₇ (a w) (S₇ t w.val.1) = w.val.2 := Classical.choose_spec
    (selectedV7137Torsor _ _ _ (selectedV7137SectionMem t w.val.1) w.property).exists
  have cp : Continuous (fun w : E => w.val.1) := continuous_fst.comp continuous_subtype_val
  have ca : Continuous a := by
    apply continuous_induced_rng.mpr
    have e : (fun w : E => w.val.2 t / S₇ t w.val.1 t) = (fun w : E => (a w : ℂ)) := by
      funext w
      exact (div_eq_iff (nz _)).mpr (congrFun (ha w) t).symm
    exact (show Continuous (fun w : E => w.val.2 t / S₇ t w.val.1 t) from
      ((continuous_apply t).comp (continuous_snd.comp continuous_subtype_val)).div
        ((continuous_apply t).comp ((S₇ t).continuous.comp cp)) (fun w => nz _)).congr (congrFun e)
  let back (u : ↥(P₇ t) × Circle) : E :=
    ⟨(u.1,s₇ u.2 (S₇ t u.1)),by
      change s₇ u.2 (S₇ t u.1) ∈ D₇ u.1.val
      rw [(selectedV7137Regular _ _ (selectedV7137SectionMem t u.1)).1]
      exact ⟨u.2,rfl⟩⟩
  refine { toFun := fun w => (w.val.1,a w)
           invFun := back
           left_inv := fun w => Subtype.ext (Prod.ext rfl (ha w))
           right_inv := ?_
           continuous_toFun := cp.prodMk ca
           continuous_invFun := ?_ }
  · intro u
    refine Prod.ext rfl (Subtype.ext ?_)
    exact mul_right_cancel₀ (nz u.1) (congrFun (ha (back u)) t)
  · apply Continuous.subtype_mk
    refine continuous_fst.prodMk ?_
    apply continuous_pi
    intro i
    exact (continuous_subtype_val.comp continuous_snd).mul
      ((continuous_apply i).comp ((S₇ t).continuous.comp continuous_fst))

open ComplexConjugate
section Transfer
variable (s : Finset ℝ)

def selectedV7137Dot (v w : ℝ → ℂ) : ℂ := ∑ i ∈ s, v i * conj (w i)
local notation "d₇" => selectedV7137Dot

def selectedV7137Overlap (p q : B₆) : ℂ :=
  ∑ i ∈ s, ∑ j ∈ s, M₇ j i p * M₇ i j q
local notation "F₇" => selectedV7137Overlap

theorem selectedV7137Factor (p q : B₆) (v w : ℝ → ℂ)
    (hv : v ∈ D₇ p) (hw : w ∈ D₇ q) :
    F₇ s p q = d₇ s v w * conj (d₇ s v w) := by
  unfold selectedV7137Overlap selectedV7137Dot
  rw [map_sum,Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro j _
  rw [selectedV7137Entry j i p v hv,selectedV7137Entry i j q w hw,map_mul,
    starRingEnd_self_apply]
  change v i * conj (v j) * (w j * conj (w i)) = _
  ring

theorem selectedV7137Self (v : ℝ → ℂ) :
    d₇ s v v = ((∑ i ∈ s, ‖v i‖ ^ 2 : ℝ) : ℂ) := by
  unfold selectedV7137Dot
  rw [Complex.ofReal_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [Complex.mul_conj,Complex.normSq_eq_norm_sq]

theorem selectedV7137Positive (p : B₆) (i : ℝ) (hi : i ∈ s) (h : p ∈ P₇ i) :
    F₇ s p p ≠ 0 := by
  have hp : 0 < ∑ j ∈ s, ‖r₇ p j‖ ^ 2 :=
    Finset.sum_pos' (fun _ _ => sq_nonneg _) ⟨i,hi,pow_pos (show 0 < ‖r₇ p i‖ from h) _⟩
  rw [selectedV7137Factor s p p _ _ (selectedV7137PickMem p) (selectedV7137PickMem p),
    selectedV7137Self,Complex.conj_ofReal]
  exact mul_ne_zero (Complex.ofReal_ne_zero.mpr hp.ne') (Complex.ofReal_ne_zero.mpr hp.ne')

theorem selectedV7137OverlapCont {Y : Type} [TopologicalSpace Y] {f g : Y → B₆}
    (hf : Continuous f) (hg : Continuous g) : Continuous (fun y => F₇ s (f y) (g y)) := by
  unfold selectedV7137Overlap
  apply continuous_finset_sum
  intro i _
  apply continuous_finset_sum
  intro j _
  exact ((selectedV7137MatrixCont j i).comp hf).mul ((selectedV7137MatrixCont i j).comp hg)

def selectedV7137Move (p q : B₆) (v : ℝ → ℂ) (t : ℝ) : ℂ :=
  (∑ i ∈ s, v i * M₇ i t q) / (Real.sqrt ‖F₇ s p q‖ : ℂ)

local notation "T₇" => selectedV7137Move

theorem selectedV7137Formula (p q : B₆) (v w : ℝ → ℂ)
    (hv : v ∈ D₇ p) (hw : w ∈ D₇ q) (t : ℝ) :
    T₇ s p q v t = d₇ s v w / (‖d₇ s v w‖ : ℂ) * w t := by
  rw [selectedV7137Move,selectedV7137Factor s p q v w hv hw,norm_mul,RCLike.norm_conj,
    Real.sqrt_mul_self (norm_nonneg _),div_mul_eq_mul_div,selectedV7137Dot,Finset.sum_mul]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  rw [selectedV7137Entry i t q w hw]
  change v i * (w t * conj (w i)) = _
  ring

theorem selectedV7137MoveMem (p q : B₆) (v : ℝ → ℂ)
    (hv : v ∈ D₇ p) (e : F₇ s p q ≠ 0) : T₇ s p q v ∈ D₇ q := by
  have hw := selectedV7137PickMem q
  have hd : d₇ s v (r₇ q) ≠ 0 := by
    intro h
    apply e
    rw [selectedV7137Factor s p q v _ hv hw,h,zero_mul]
  let a : Circle := ⟨d₇ s v (r₇ q) / (‖d₇ s v (r₇ q)‖ : ℂ),mem_sphere_zero_iff_norm.mpr
    (by rw [norm_div,Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (norm_nonneg _),
      div_self (norm_ne_zero_iff.mpr hd)])⟩
  rw [(selectedV7137Regular _ _ hw).1]
  exact ⟨a,funext fun t => (selectedV7137Formula s p q v _ hv hw t).symm⟩

theorem selectedV7137Stationary (p : B₆) (v : ℝ → ℂ)
    (hv : v ∈ D₇ p) (e : F₇ s p p ≠ 0) : T₇ s p p v = v := by
  have hd : d₇ s v v ≠ 0 := by
    intro h
    apply e
    rw [selectedV7137Factor s p p v v hv hv,h,zero_mul]
  have eq : (‖d₇ s v v‖ : ℂ) = d₇ s v v := by
    rw [selectedV7137Self,Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (by positivity)]
  funext t
  rw [selectedV7137Formula s p p v v hv hv,eq,div_self hd,one_mul]

variable {Y : Type} [TopologicalSpace Y]

theorem selectedV7137Transport {f g : Y → B₆} (hf : Continuous f) (hg : Continuous g)
    (h : ∀ x, F₇ s (f x) (g x) ≠ 0) :
    ∀ v : C(Y,ℝ → ℂ), (∀ x, v x ∈ D₇ (f x)) →
      ∃ w : C(Y,ℝ → ℂ), (∀ x, w x ∈ D₇ (g x)) ∧ ∀ x, f x = g x → w x = v x := by
  intro v hv
  have c : Continuous (fun x => T₇ s (f x) (g x) (v x)) := by
    apply continuous_pi
    intro t
    refine Continuous.div ?_
      (Complex.continuous_ofReal.comp (selectedV7137OverlapCont s hf hg).norm.sqrt)
      (fun x => Complex.ofReal_ne_zero.mpr (Real.sqrt_pos.2 (norm_pos_iff.mpr (h x))).ne')
    apply continuous_finset_sum
    intro i _
    exact ((continuous_apply i).comp v.continuous).mul ((selectedV7137MatrixCont i t).comp hg)
  refine ⟨⟨_,c⟩,fun x => selectedV7137MoveMem s _ _ _ (hv x) (h x),?_⟩
  intro x e
  change T₇ s (f x) (g x) (v x) = v x
  have a := h x
  rw [← e] at a ⊢
  exact selectedV7137Stationary s _ _ (hv x) a

end Transfer

local notation "F₇" => selectedV7137Overlap

theorem selectedV7137Tube {Y : Type} [TopologicalSpace Y] [CompactSpace Y]
    (a : I) (u v : I × Y → ℂ) (cu : Continuous u) (cv : Continuous v)
    (h : ∀ y, u (a,y) ≠ 0 ∧ v (a,y) ≠ 0) :
    ∃ U : Set I, IsOpen U ∧ a ∈ U ∧ ∀ t ∈ U, ∀ y, u (t,y) ≠ 0 ∧ v (t,y) ≠ 0 := by
  let W := {x | u x ≠ 0} ∩ {x | v x ≠ 0}
  have o : IsOpen W := (isOpen_ne_fun cu continuous_const).inter (isOpen_ne_fun cv continuous_const)
  have d : ({a} : Set I) ×ˢ (Set.univ : Set Y) ⊆ W := by
    rintro ⟨t,y⟩ ⟨ht,_⟩
    change t = a at ht
    subst t
    exact h y
  obtain ⟨U,V,oU,_,ha,hV,hUV⟩ := generalized_tube_lemma isCompact_singleton isCompact_univ o d
  exact ⟨U,oU,ha rfl,fun t ht y => hUV (show (t,y) ∈ U ×ˢ V from ⟨ht,hV (Set.mem_univ y)⟩)⟩

set_option maxHeartbeats 12000000 in
theorem selectedV7137Compact {Y : Type} [TopologicalSpace Y] [CompactSpace Y]
    (G : C(I × Y,B₆)) (a : I) :
    ∃ (s : Finset ℝ) (U : Set I), IsOpen U ∧ a ∈ U ∧
      ∀ t ∈ U, ∀ y, F₇ s (G (a,y)) (G (t,y)) ≠ 0 ∧ F₇ s (G (t,y)) (G (a,y)) ≠ 0 := by
  have c : Continuous (fun y => G (a,y)) := G.continuous.comp (continuous_const.prodMk continuous_id)
  obtain ⟨s,hs⟩ := isCompact_univ.elim_finite_subcover
    (fun i => (fun y => G (a,y)) ⁻¹' P₇ i)
    (fun i => (selectedV7137PatchOpen i).preimage c)
    (fun y _ => Set.mem_iUnion.mpr (selectedV7137Cover (G (a,y))))
  let u := fun x : I × Y => F₇ s (G (a,x.2)) (G x)
  let v := fun x : I × Y => F₇ s (G x) (G (a,x.2))
  have cu : Continuous u := selectedV7137OverlapCont s (c.comp continuous_snd) G.continuous
  have cv : Continuous v := selectedV7137OverlapCont s G.continuous (c.comp continuous_snd)
  refine ⟨s,selectedV7137Tube a u v cu cv ?_⟩
  intro y
  obtain ⟨i,hi,h⟩ := Set.mem_iUnion₂.mp (hs (Set.mem_univ y))
  have e := selectedV7137Positive s (G (a,y)) i hi h
  exact ⟨e,e⟩

theorem selectedV7137Relative {Y : Type} [TopologicalSpace Y] [CompactSpace Y]
    (G : C(I × Y,B₆)) (V : C(Y,ℝ → ℂ)) (h : ∀ y, V y ∈ D₇ (G (0,y))) :
    ∃ W : C(Y,ℝ → ℂ), (∀ y, W y ∈ D₇ (G (1,y))) ∧
      ∀ y, (∀ t : I, G (t,y) = G (0,y)) → W y = V y := by
  let good : Set I := {t | ∃ W : C(Y,ℝ → ℂ), (∀ y, W y ∈ D₇ (G (t,y))) ∧
    ∀ y, (∀ s : I, G (s,y) = G (0,y)) → W y = V y}
  have c (a : I) : Continuous (fun y => G (a,y)) := G.continuous.comp (continuous_const.prodMk continuous_id)
  have step (a b : I) (s : Finset ℝ) (e : ∀ y, F₇ s (G (a,y)) (G (b,y)) ≠ 0) :
      a ∈ good → b ∈ good := by
    rintro ⟨v,hv,fix⟩
    obtain ⟨w,hw,eq⟩ := selectedV7137Transport s (c a) (c b) e v hv
    exact ⟨w,hw,fun y hy => (eq y ((hy a).trans (hy b).symm)).trans (fix y hy)⟩
  have op : IsOpen good := by
    apply isOpen_iff_mem_nhds.mpr
    intro a ha
    obtain ⟨s,U,o,u,e⟩ := selectedV7137Compact G a
    exact Filter.mem_of_superset (o.mem_nhds u) fun t ht => step a t s (fun y => (e t ht y).1) ha
  have oc : IsOpen goodᶜ := by
    apply isOpen_iff_mem_nhds.mpr
    intro a ha
    obtain ⟨s,U,o,u,e⟩ := selectedV7137Compact G a
    exact Filter.mem_of_superset (o.mem_nhds u) fun t ht hb =>
      ha (step t a s (fun y => (e t ht y).2) hb)
  have z : (0 : I) ∈ good := ⟨V,h,fun _ _ => rfl⟩
  change (1 : I) ∈ good
  by_contra bad
  obtain ⟨t,_,u,v⟩ := isPreconnected_univ good goodᶜ op oc
    (by rw [Set.union_compl_self]) ⟨0,Set.mem_univ _,z⟩ ⟨1,Set.mem_univ _,bad⟩
  exact v u

local notation "δ₇" => SimplexCategory.δ
local notation "f₇" => selectedV7128Face
local notation "q₇" => selectedV7120Sphere
local notation "b₇" => selectedV7124Base
local notation "J₇" => stdSimplexHomeomorphUnitInterval
local notation "K₇" => selectedV7128Cone
local notation "W₇" => selectedV7136Clutch
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))

theorem selectedV7137Unit (q : D₆ n) (x : S₆ n) :
    Z₇ q false x 0 = 1 := by
  have h := selectedV7136Compose q false 0 0 0 le_rfl le_rfl x
  have e : U₇ q false 0 0 x = 0 := add_left_cancel (h.trans (add_zero _).symm)
  rw [selectedV7137Phase,e]
  have a := AddCircle.toCircle_add (0 : A₁) 0
  rw [zero_add] at a
  exact mul_left_cancel (a.symm.trans (mul_one _).symm)

def selectedV7137Anchor : ℝ → ℂ :=
  v₇ (b₇ 0) false (V₆ 0)

local notation "a₇" => selectedV7137Anchor

theorem selectedV7137Base (x : S₆ 1) : v₇ (b₇ 1) false x = a₇ := by
  let f : Fin 2 →o Fin 1 := ⟨fun _ => 0,fun _ _ _ => le_rfl⟩
  have h := selectedV7137Map f (b₇ 0) false x
  change v₇ (b₇ 0) false (M₆ f x) = s₇ (Z₇ (b₇ 0) false (M₆ f x) 0)
    (v₇ (b₇ 1) false x) at h
  rw [selectedV7137Unit,show M₆ f x = (V₆ 0 : S₆ 0) from Subsingleton.elim _ _] at h
  funext t
  simpa only [selectedV7137Scale,Circle.coe_one,one_mul,selectedV7137Anchor] using
    (congrFun h t).symm

theorem selectedV7137Boundary (z : ℤ) (i : Fin 3) (x : S₆ 1) :
    v₇ (q₇ z) false (f₇ i x) =
      s₇ (Z₇ (q₇ z) false (f₇ i x) ((δ₇ i) 0)) a₇ := by
  have h := selectedV7137Map (δ₇ i).toOrderHom (q₇ z) false x
  have e : P₆ (δ₇ i).toOrderHom (q₇ z) = b₇ 1 := selectedV7124SphereFaces z i
  rw [e,show c₇ (q₇ z) false ((δ₇ i).toOrderHom 0) = false from rfl,
    selectedV7137Base] at h
  exact h

theorem selectedV7137Side (z : ℤ) (i : Fin 2) (x : S₆ 1) :
    v₇ (q₇ z) false (f₇ i.succ x) = a₇ := by
  rw [selectedV7137Boundary,show (δ₇ i.succ) 0 = 0 from Fin.succ_succAbove_zero i,
    selectedV7137Unit]
  funext t
  simp [selectedV7137Scale]

theorem selectedV7137Coordinate (x : S₆ 1) :
    (f₇ (0 : Fin 3) x).val 2 = (J₇ x).val := by
  let f := (δ₇ (0 : Fin 3)).toOrderHom
  have e := selectedV7129Sum f x (fun i => if i = 2 then 1 else 0)
  have u : f 0 ≠ 2 := by decide
  have v : f 1 = 2 := rfl
  rw [Fin.sum_univ_two,if_neg u,if_pos v,mul_zero,zero_add,mul_one] at e
  change (M₆ f x).val 2 = x.val 1
  simpa using e

theorem selectedV7137Top (z : ℤ) (t : I) :
    v₇ (q₇ z) false (f₇ 0 ((J₇).symm t)) = s₇ (E₇ (W₇ z t)) a₇ := by
  rw [selectedV7137Boundary]
  have e : U₇ (q₇ z) false 0 1 (f₇ 0 ((J₇).symm t)) = W₇ z t := by
    change π₃ (selectedV7136Phase (q₇ z) false 0 1 (f₇ 0 ((J₇).symm t))) = _
    rw [selectedV7136Trace,selectedV7137Coordinate,Homeomorph.apply_symm_apply,selectedV7136Degree]
  rw [selectedV7137Phase,show (δ₇ (0 : Fin 3)) 0 = 1 from rfl,e,
    AddCircle.homeomorphCircle_apply]

def selectedV7137Square : C(I × I,S₆ 2) where
  toFun x := K₇ ((J₇).symm x.1) x.2
  continuous_toFun := by
    unfold selectedV7128Cone
    apply Continuous.subtype_mk
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_snd)).smul continuous_const).add
      ((continuous_subtype_val.comp continuous_snd).smul
        (continuous_subtype_val.comp ((f₇ 0).continuous.comp ((J₇).symm.continuous.comp continuous_fst))))

local notation "Q₇" => selectedV7137Square

theorem selectedV7137Frame (z : ℤ) (t : I) :
    v₇ (q₇ z) false (Q₇ (t,0)) = a₇ ∧
    v₇ (q₇ z) false (Q₇ (0,t)) = a₇ ∧
    v₇ (q₇ z) false (Q₇ (1,t)) = a₇ ∧
    v₇ (q₇ z) false (Q₇ (t,1)) = s₇ (E₇ (W₇ z t)) a₇ := by
  simp only [selectedV7137Square,ContinuousMap.coe_mk]
  rw [(selectedV7128Ends ((J₇).symm t)).1,(selectedV7128Ends ((J₇).symm t)).2]
  refine ⟨?_,?_,?_,selectedV7137Top z t⟩
  · have h := selectedV7137Side z 0 (V₆ 0)
    rw [selectedV7128Vertex] at h
    exact h
  · rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
    have h := selectedV7128Natural (1 : Fin 2) (V₆ 0) t
    rw [selectedV7128Vertex] at h
    exact (congrArg (v₇ (q₇ z) false) h).trans (selectedV7137Side z _ _)
  · rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    have h := selectedV7128Natural (0 : Fin 2) (V₆ 0) t
    rw [selectedV7128Vertex] at h
    exact (congrArg (v₇ (q₇ z) false) h).trans (selectedV7137Side z _ _)

theorem selectedV7137Collapse (z : ℤ) (W : C(I × I,ℝ → ℂ))
    (bd : ∀ x : I × I, (x.1 = 0 ∨ x.1 = 1) ∨ (x.2 = 0 ∨ x.2 = 1) →
      W x = v₇ (q₇ z) false (Q₇ x))
    (p : B₆) (hw : ∀ x, W x ∈ D₇ p) : z = 0 := by
  have bot (t : I) : W (t,0) = a₇ := (bd _ (.inr (.inl rfl))).trans (selectedV7137Frame z t).1
  have left (t : I) : W (0,t) = a₇ := (bd _ (.inl (.inl rfl))).trans (selectedV7137Frame z t).2.1
  have right (t : I) : W (1,t) = a₇ := (bd _ (.inl (.inr rfl))).trans (selectedV7137Frame z t).2.2.1
  have top (t : I) : W (t,1) = s₇ (E₇ (W₇ z t)) a₇ :=
    (bd _ (.inr (.inr rfl))).trans (selectedV7137Frame z t).2.2.2
  have ha : a₇ ∈ D₇ p := (bot 0) ▸ hw (0,0)
  obtain ⟨i,hi⟩ := (selectedV7137Regular p a₇ ha).2
  let u : C(I × I,Circle) := ⟨fun x => ⟨W x i / a₇ i,mem_sphere_zero_iff_norm.mpr (by
    rw [norm_div,selectedV7137Norm i p _ (hw x),← selectedV7137Norm i p _ ha,
      div_self (norm_ne_zero_iff.mpr hi)])⟩,
    Continuous.subtype_mk (((continuous_apply i).comp W.continuous).div_const _) _⟩
  let g := fun x => (E₇).symm (u x)
  have zero (x : I × I) (h : W x = a₇) : g x = 0 := by
    apply (E₇).injective
    rw [show E₇ (g x) = u x from (E₇).apply_symm_apply _]
    have e : E₇ 0 = 1 := by
      rw [AddCircle.homeomorphCircle_apply]
      have a := AddCircle.toCircle_add (0 : A₁) 0
      rw [zero_add] at a
      exact mul_left_cancel (a.symm.trans (mul_one _).symm)
    rw [e]
    apply Subtype.ext
    change W x i / a₇ i = 1
    rw [h,div_self hi]
  have one (t : I) : g (t,1) = W₇ z t := by
    apply (E₇).injective
    rw [show E₇ (g (t,1)) = u (t,1) from (E₇).apply_symm_apply _]
    apply Subtype.ext
    change W (t,1) i / a₇ i = _
    rw [top,selectedV7137Scale,mul_div_cancel_right₀ _ hi]
  have r : (selectedV7136Loop z).Homotopic (selectedV7136Loop 0) := by
    apply Path.Homotopic.symm
    refine ⟨{ toFun := fun x => g (x.2,x.1)
              continuous_toFun := (E₇).symm.continuous.comp (u.continuous.comp continuous_swap)
              map_zero_left := ?_
              map_one_left := one
              prop' := ?_ }⟩
    · intro t
      change g (t,0) = W₇ 0 t
      rw [zero _ (bot t),selectedV7136Degree,Int.cast_zero,mul_zero,AddCircle.coe_zero]
    · intro t s hs
      change g (s,t) = W₇ 0 s
      rw [selectedV7136Degree,Int.cast_zero,mul_zero,AddCircle.coe_zero]
      rcases hs with h|h
      · change s = 0 at h
        subst s
        exact zero _ (left t)
      · change s = 1 at h
        subst s
        exact zero _ (right t)
  exact (selectedV7136Classify z 0).mp r

local notation "j₇" => { j : Fin 2 // j ≠ i₀ }

theorem selectedV7137Read (z : ℤ) (x : I × I) :
    w₀ z x.1 (fun _ => x.2) = A₇ (q₇ z) (Q₇ x) := by
  change selectedV7128Eval (selectedV7124Unit (selectedV7124Sphere z)).map (Q₇ x) = _
  have e : SSet.yonedaEquiv (selectedV7124Unit (selectedV7124Sphere z)).map =
      (sSetTopAdj.unit.app N₆).app _ (q₇ z) :=
    congrArg ((sSetTopAdj.unit.app N₆).app _) (selectedV7124ReadSphere z)
  unfold selectedV7128Eval
  rw [e]
  rfl

theorem selectedV7137Null (z : ℤ) (e : (w₀ z).Homotopic (Path.refl z₀)) : z = 0 := by
  obtain ⟨H⟩ := e
  let h : C(I × (I × I),X₀) :=
    ⟨fun x => H (x.1,x.2.1) (fun _ => x.2.2),by
      have c : Continuous (fun x : I × (I × I) => fun _ : j₇ => x.2.2) :=
        continuous_pi fun _ => continuous_snd.comp continuous_snd
      exact continuous_eval.comp ((H.continuous.comp
        (continuous_fst.prodMk (continuous_fst.comp continuous_snd))).prodMk c)⟩
  let f := (L₇ (q₇ z) false).comp Q₇
  have init (x : I × I) : h (0,x) = p₇ (f x) := by
    change H (0,x.1) (fun _ => x.2) = A₇ (q₇ z) (Q₇ x)
    rw [H.apply_zero]
    exact selectedV7137Read z x
  obtain ⟨G,⟨proj,start⟩,_⟩ := selectedV7137Homotopy h f init
  have last (x : I × I) : p₇ (G (1,x)) = o₀ := by
    refine (congrFun proj (1,x)).trans ?_
    change H (1,x.1) (fun _ => x.2) = _
    rw [H.apply_one]
    rfl
  let V := (v₇ (q₇ z) false).comp Q₇
  have mem (x : I × I) : V x ∈ D₇ (G (0,x)) := by
    rw [start]
    exact selectedV7137CellMem _ _ _
  obtain ⟨W,hw,fix⟩ := selectedV7137Relative G V mem
  refine selectedV7137Collapse z W ?_ (G (1,(0,0))) ?_
  · intro x hx
    refine fix x (fun t => selectedV7137Fixed G x ?_ t)
    intro s u
    have a (r : I) : h (r,x) = o₀ := by
      change H (r,x.1) (fun _ => x.2) = o₀
      rcases hx with l|l
      · have d : x.1 ∈ ({0,1} : Set I) := l
        have ep : H (r,x.1) = w₀ z x.1 := H.prop r x.1 d
        rw [ep]
        rcases l with h₁|h₁
        · rw [h₁,Path.source]; rfl
        · rw [h₁,Path.target]; rfl
      · exact GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩
    exact ((congrFun proj (s,x)).trans (a s)).trans ((congrFun proj (u,x)).trans (a u)).symm
  · intro x
    have c : Continuous (fun y : I × I => G (1,y)) := G.continuous.comp
      (continuous_const.prodMk continuous_id)
    have r : G (1,x) = G (1,(0,0)) :=
      selectedV7131Cover.const_of_comp c (fun y w => (last y).trans (last w).symm) x (0,0)
    rw [← r]
    exact hw x

theorem selectedV7137Injective : Function.Injective a₀ := by
  intro n m h
  apply sub_eq_zero.mp
  apply selectedV7137Null
  rw [← selectedV7130Eq,← selectedV7130Read,map_sub,h,sub_self,toMul_zero,map_one]
  change (1 : FundamentalGroup L₀ z₀) = (1 : FundamentalGroup L₀ z₀)⁻¹
  exact (inv_one).symm

theorem selectedV7137Infinite : selectedV7130Period = 0 :=
  selectedV7130Kernel.mp selectedV7137Injective

theorem selectedV7137Invariant (z d : ℤ) :
    (w₀ z).Homotopic (w₀ d) ↔ (selectedV7136Loop z).Homotopic (selectedV7136Loop d) := by
  rw [selectedV7130RelPeriod,selectedV7137Infinite,Nat.cast_zero,Int.emod_zero,
    Int.emod_zero,selectedV7136Classify]

theorem selectedV7137Reflect (z d : ℤ) :
    (w₀ z).Homotopic (w₀ d) ↔ Nonempty
      (SSet.PtSimplex.RelStruct (selectedV7124Sphere z) (selectedV7124Sphere d) 2) :=
  (selectedV7137Invariant z d).trans (selectedV7136Relative z d)

theorem selectedV7137LocalIff :
    Function.Bijective a₀ ↔ ∀ γ : Path z₀ z₀, SelectedV7130Local w₀ γ := by
  constructor
  · intro h γ
    exact selectedV7131Local w₀ (selectedV7132Represent h.2 _) γ (selectedV7132Represent h.2 γ)
  · exact fun h => ⟨selectedV7137Injective,selectedV7130SphereSpan h⟩

def selectedV7137Equiv (h : ∀ γ : Path z₀ z₀, SelectedV7130Local w₀ γ) :
    ℤ ≃+ G₀ := AddEquiv.ofBijective a₀ (selectedV7137LocalIff.mpr h)

theorem selectedV7137Integer (F : C(L₀,A₁)) (h : F z₀ = 0) (b : C(I,ℝ))
    (s : b 0 = 0) (t : b 1 = 1) (l : ∀ u, π₃ (b u) = F (w₀ 1 u)) :
    SelectedV7131Null (selectedV7131Labels F h 0).val ↔
      ∀ γ : Path z₀ z₀, SelectedV7130Local w₀ γ := by
  constructor
  · exact fun u => selectedV7131Approx F h b s l t u
  · intro a
    have e : b 1 = ((1 : ℤ) : ℝ) := t.trans Int.cast_one.symm
    exact ((selectedV7132Criterion F h b s e l one_ne_zero).mp (selectedV7130SphereSpan a)).1

#print axioms selectedV7137Homotopy
#print axioms selectedV7137Fixed
#print axioms selectedV7137Distinct
#print axioms selectedV7137Fiber
#print axioms selectedV7137Present
#print axioms selectedV7137Open
#print axioms selectedV7137Descend
#print axioms selectedV7137Delay
#print axioms selectedV7137Wave
#print axioms selectedV7137Nonzero
#print axioms selectedV7137Group
#print axioms selectedV7137Push
#print axioms selectedV7137Rotate
#print axioms selectedV7137Phase
#print axioms selectedV7137Shift
#print axioms selectedV7137Vector
#print axioms selectedV7137Scale
#print axioms selectedV7137Map
#print axioms selectedV7137Orbit
#print axioms selectedV7137Mul
#print axioms selectedV7137Same
#print axioms selectedV7137Global
#print axioms selectedV7137FiberSet
#print axioms selectedV7137Cell
#print axioms selectedV7137Model
#print axioms selectedV7137Regular
#print axioms selectedV7137Torsor
#print axioms selectedV7137Member
#print axioms selectedV7137Pick
#print axioms selectedV7137PickMem
#print axioms selectedV7137PickCell
#print axioms selectedV7137Radius
#print axioms selectedV7137Norm
#print axioms selectedV7137CellMem
#print axioms selectedV7137Cont
#print axioms selectedV7137RadiusCont
#print axioms selectedV7137Matrix
#print axioms selectedV7137Entry
#print axioms selectedV7137MatrixCont
#print axioms selectedV7137Patch
#print axioms selectedV7137PatchOpen
#print axioms selectedV7137Cover
#print axioms selectedV7137Section
#print axioms selectedV7137SectionMem
#print axioms selectedV7137Chart
#print axioms selectedV7137Dot
#print axioms selectedV7137Overlap
#print axioms selectedV7137Factor
#print axioms selectedV7137Self
#print axioms selectedV7137Positive
#print axioms selectedV7137OverlapCont
#print axioms selectedV7137Move
#print axioms selectedV7137Formula
#print axioms selectedV7137MoveMem
#print axioms selectedV7137Stationary
#print axioms selectedV7137Transport
#print axioms selectedV7137Tube
#print axioms selectedV7137Compact
#print axioms selectedV7137Relative
#print axioms selectedV7137Unit
#print axioms selectedV7137Anchor
#print axioms selectedV7137Base
#print axioms selectedV7137Boundary
#print axioms selectedV7137Side
#print axioms selectedV7137Coordinate
#print axioms selectedV7137Top
#print axioms selectedV7137Square
#print axioms selectedV7137Frame
#print axioms selectedV7137Collapse
#print axioms selectedV7137Read
#print axioms selectedV7137Null
#print axioms selectedV7137Injective
#print axioms selectedV7137Infinite
#print axioms selectedV7137Invariant
#print axioms selectedV7137Reflect
#print axioms selectedV7137LocalIff
#print axioms selectedV7137Equiv
#print axioms selectedV7137Integer
end
end KUOS.Architecture.QiC60KanV7137
