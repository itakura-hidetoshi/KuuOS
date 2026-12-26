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
  cases b <;> cases d <;> norm_num [selectedV7129Sign] at u ⊢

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
      rw [← e,selectedV7136LiftMap,coh]
    · rintro ⟨b,rfl⟩
      refine ⟨c₇ q b (f 0),?_⟩
      rw [selectedV7136LiftMap,coh]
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
    · exact a.symm ▸ zero_lt_one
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
    exact ⟨b / a,by rw [selectedV7137Mul,div_mul_cancel]⟩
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
end
end KUOS.Architecture.QiC60KanV7137
