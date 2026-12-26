import KUOS.Architecture.QiC60KanV7_138

/-! Closed lifts and relative contraction in the circle bundle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7139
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


local notation "v₇" => selectedV7137Vector
local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "q₇" => selectedV7120Sphere
local notation "b₇" => selectedV7124Base
local notation "W₇" => selectedV7136Clutch
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "a₇" => selectedV7137Anchor
local notation "Q₇" => selectedV7137Square
local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)
local notation "Γ₈" => Path z₀ z₀
local notation "cl₈" => selectedV7128Class

local notation "p₈" => selectedV7138Point
local notation "e₈" => selectedV7138Eval
local notation "wall₈" => SelectedV7138Wall
local notation "F₈" => SelectedV7138Frame
local notation "D₈" => SelectedV7138Degree
local notation "d₈" => selectedV7138Winding

def selectedV7139Boundary : Set T₈ :=
  {x | (x.1 = 0 ∨ x.1 = 1) ∨ (x.2 = 0 ∨ x.2 = 1)}
local notation "b₉" => selectedV7139Boundary
local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}
def selectedV7139Base : Z₉ := ⟨(p₈,a₇),selectedV7138Anchor⟩
local notation "z₉" => selectedV7139Base
def selectedV7139Proj : C(Z₉,X₀) :=
  ⟨fun u => p₇ u.val.1,selectedV7131Cover.continuous.comp
    (continuous_fst.comp continuous_subtype_val)⟩
local notation "q₉" => selectedV7139Proj

def SelectedV7139Closed (γ : Γ₈) : Prop :=
  ∃ U : C(T₈,Z₉), (∀ x ∈ b₉, U x = z₉) ∧ (q₉).comp U = e₈ γ

theorem selectedV7139ClosedIff (γ : Γ₈) : SelectedV7139Closed γ ↔ F₈ γ 0 := by
  have u (t : I) : s₇ (E₇ (W₇ 0 t)) a₇ = a₇ := by
    rw [selectedV7136Degree,Int.cast_zero,mul_zero,AddCircle.coe_zero,selectedV7138Zero]
    funext x
    simp [selectedV7137Scale]
  constructor
  · rintro ⟨U,h,e⟩
    let P : C(T₈,B₆) := ⟨fun x => (U x).val.1,continuous_fst.comp
      (continuous_subtype_val.comp U.continuous)⟩
    let V : C(T₈,Y₈) := ⟨fun x => (U x).val.2,continuous_snd.comp
      (continuous_subtype_val.comp U.continuous)⟩
    have v (x : T₈) (k : x ∈ b₉) : V x = a₇ :=
      congrArg (fun y : Z₉ => y.val.2) (h x k)
    refine ⟨P,V,fun x => DFunLike.congr_fun e x,
      congrArg (fun y : Z₉ => y.val.1) (h (0,0) (.inl (.inl rfl))),
      fun x => (U x).property,?_,fun t => (v (t,1) (.inr (.inr rfl))).trans (u t).symm⟩
    intro x k
    rcases k with k|k|k
    · exact v x (.inl (.inl k))
    · exact v x (.inl (.inr k))
    · exact v x (.inr (.inl k))
  · rintro ⟨P,V,e,a,m,h,t⟩
    obtain ⟨l,r⟩ := selectedV7138Rim γ P e a
    refine ⟨⟨fun x => ⟨(P x,V x),m x⟩,(P.continuous.prodMk V.continuous).subtype_mk _⟩,
      ?_,ContinuousMap.ext e⟩
    rintro ⟨i,j⟩ k
    apply Subtype.ext
    change (P (i,j),V (i,j)) = (p₈,a₇)
    change (i = 0 ∨ i = 1) ∨ (j = 0 ∨ j = 1) at k
    rcases k with (d|d)|(d|rfl)
    · exact Prod.ext (l _ (.inl d)) (h _ (.inl d))
    · exact Prod.ext (l _ (.inr (.inl d))) (h _ (.inr (.inl d)))
    · exact Prod.ext (l _ (.inr (.inr d))) (h _ (.inr (.inr d)))
    · exact Prod.ext (r i) ((t i).trans (u i))

theorem selectedV7139ReadFrame (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ) (n : ℤ) :
    F₈ γ n ↔ d₈ y = n := by
  refine ⟨fun h => (selectedV7138Spec y n).mpr ⟨γ,e,h⟩,fun a => ?_⟩
  obtain ⟨m,h⟩ := selectedV7138Exists γ
  have b := (selectedV7138Spec y m).mpr ⟨γ,e,h⟩
  rw [← a,b]
  exact h

theorem selectedV7139Kernel (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ) :
    d₈ y = 0 ↔ SelectedV7139Closed γ :=
  ((selectedV7139ClosedIff γ).trans (selectedV7139ReadFrame y γ e 0)).symm

theorem selectedV7139Projection :
    Function.Bijective a₀ ↔ ∀ γ : Γ₈, SelectedV7139Closed γ → γ.Homotopic (Path.refl z₀) := by
  rw [selectedV7138Complete]
  constructor
  · intro k γ h
    let y : G₀ := Additive.ofMul ((s₀).symm (cl₈ γ))
    have e : s₀ y.toMul = cl₈ γ := (s₀).apply_symm_apply (cl₈ γ)
    have z := k y ((selectedV7139Kernel y γ e).mpr h)
    rw [← selectedV7130Eq,← e,z,toMul_zero,map_one]
    exact (inv_one : (1 : FundamentalGroup L₀ z₀)⁻¹ = 1).symm
  · intro k y h
    obtain ⟨γ,e,f⟩ := (selectedV7138Spec y 0).mp h
    have u := (selectedV7130Eq _ _).mpr (k γ ((selectedV7139ClosedIff γ).mpr f))
    have w : y.toMul = (0 : G₀).toMul := by
      apply (s₀).injective
      rw [e,u,toMul_zero,map_one]
      exact (inv_one : (1 : FundamentalGroup L₀ z₀)⁻¹ = 1)
    exact congrArg Additive.ofMul w

theorem selectedV7139Index (j : j₇) : selectedV7128Index = j := by
  apply Subtype.ext
  have a₁ := selectedV7128Index.property
  have a₂ := j.property
  omega

def selectedV7139Row (f : C(T₈,X₀)) (h : ∀ x ∈ b₉, f x = o₀) (s : I) : L₀ :=
  ⟨⟨fun t => f (s,t selectedV7128Index),
    f.continuous.comp (continuous_const.prodMk (continuous_apply _))⟩,by
    rintro t ⟨j,hj⟩
    change f (s,t selectedV7128Index) = _
    rw [selectedV7139Index j]
    exact h _ (.inr hj)⟩

theorem selectedV7139Family {Y : Type} [TopologicalSpace Y] (f : Y → C(T₈,X₀))
    (h : ∀ y, ∀ x ∈ b₉, f y x = o₀) (s : Y → I) (hs : Continuous s)
    (c : Continuous (fun x : Y × T₈ => f x.1 x.2)) :
    Continuous (fun y => selectedV7139Row (f y) (h y) (s y)) := by
  apply Continuous.subtype_mk
  apply ContinuousMap.continuous_of_continuous_uncurry
  exact c.comp (continuous_fst.prodMk ((hs.comp continuous_fst).prodMk
    ((continuous_apply selectedV7128Index).comp continuous_snd)))

theorem selectedV7139Represent (f : C(T₈,X₀)) (h : ∀ x ∈ b₉, f x = o₀) :
    ∃ γ : Γ₈, e₈ γ = f := by
  refine ⟨⟨⟨selectedV7139Row f h,
    selectedV7139Family (fun _ : I => f) (fun _ => h) id continuous_id
      (f.continuous.comp continuous_snd)⟩,?_,?_⟩,?_⟩
  · exact GenLoop.ext _ _ fun t => h (0,t selectedV7128Index) (.inl (.inl rfl))
  · exact GenLoop.ext _ _ fun t => h (1,t selectedV7128Index) (.inl (.inr rfl))
  · rfl

theorem selectedV7139Null (γ : Γ₈) :
    γ.Homotopic (Path.refl z₀) ↔
      (e₈ γ).HomotopicRel (ContinuousMap.const _ o₀) b₉ := by
  constructor
  · rintro ⟨H⟩
    refine ⟨{ toFun := fun x => H (x.1,x.2.1) (fun _ => x.2.2)
              continuous_toFun := ?_
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · have c : Continuous (fun x : I × T₈ => fun _ : j₇ => x.2.2) :=
        continuous_pi fun _ => continuous_snd.comp continuous_snd
      exact continuous_eval.comp ((H.continuous.comp
        (continuous_fst.prodMk (continuous_fst.comp continuous_snd))).prodMk c)
    · intro x
      rw [H.apply_zero]
      rfl
    · intro x
      rw [H.apply_one]
      rfl
    · intro t x hx
      change H (t,x.1) (fun _ => x.2) = γ x.1 (fun _ => x.2)
      rcases hx with l|l
      · have ep : H (t,x.1) = γ x.1 := H.prop t x.1 l
        rw [ep]
      · exact (GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩).trans
          (GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩).symm
  · rintro ⟨H⟩
    let f : I × I → C(T₈,X₀) := fun p => ⟨fun x => H (p.1,x),
      H.continuous.comp (continuous_const.prodMk continuous_id)⟩
    have h (p : I × I) (x : T₈) (a : x ∈ b₉) : f p x = o₀ := H.eq_snd p.1 a
    refine ⟨{ toFun := fun p => selectedV7139Row (f p) (h p) p.2
              continuous_toFun := selectedV7139Family f h Prod.snd continuous_snd
                (H.continuous.comp ((continuous_fst.comp continuous_fst).prodMk continuous_snd))
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro s
      apply GenLoop.ext
      intro t
      change H (0,(s,t selectedV7128Index)) = γ s t
      rw [H.apply_zero]
      exact congrArg (fun u => γ s u) (funext fun j => congrArg t (selectedV7139Index j))
    · intro s
      exact GenLoop.ext _ _ fun t => H.apply_one (s,t selectedV7128Index)
    · intro r s a
      apply GenLoop.ext
      intro t
      change H (r,(s,t selectedV7128Index)) = γ s t
      refine (H.eq_snd r (x := (s,t selectedV7128Index)) (.inl a)).trans ?_
      change o₀ = γ s t
      rcases a with a|a
      · change s = 0 at a
        rw [a,Path.source]; rfl
      · change s = 1 at a
        rw [a,Path.target]; rfl

theorem selectedV7139Real (g : C(T₈,A₁)) (h : ∀ x ∈ b₉, g x = 0) :
    ∃ b : C(T₈,ℝ), (∀ x, π₃ (b x) = g x) ∧ ∀ x ∈ b₉, b x = 0 := by
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  let H : C(T₈,A₁) := ⟨fun x => g x.swap,g.continuous.comp continuous_swap⟩
  let f := ContinuousMap.const I (0 : ℝ)
  have a (s : I) : H (0,s) = π₃ (f s) :=
    (h (s,0) (.inr (.inl rfl))).trans (AddCircle.coe_zero _).symm
  let G := c.liftHomotopy H f a
  let b : C(T₈,ℝ) := ⟨fun x => G x.swap,G.continuous.comp continuous_swap⟩
  have l (x : T₈) : π₃ (b x) = g x := congrFun (c.liftHomotopy_lifts H f a) x.swap
  have z (s : I) : b (s,0) = 0 := c.liftHomotopy_zero H f a s
  have side (s t : I) (p : s = 0 ∨ s = 1) : b (s,t) = 0 := by
    refine Eq.trans ?_ (z s)
    exact c.const_of_comp (show Continuous (fun r => b (s,r)) from
      b.continuous.comp (continuous_const.prodMk continuous_id))
      (fun r u => ((l (s,r)).trans (h _ (.inl p))).trans
        ((l (s,u)).trans (h _ (.inl p))).symm) t 0
  refine ⟨b,l,?_⟩
  rintro ⟨s,t⟩ p
  change (s = 0 ∨ s = 1) ∨ (t = 0 ∨ t = 1) at p
  rcases p with p|(rfl|rfl)
  · exact side s t p
  · exact z s
  · refine Eq.trans ?_ (side 0 1 (.inl rfl))
    exact c.const_of_comp (show Continuous (fun r => b (r,1)) from
      b.continuous.comp (continuous_id.prodMk continuous_const))
      (fun r u => ((l (r,1)).trans (h _ (.inr (.inr rfl)))).trans
        ((l (u,1)).trans (h _ (.inr (.inr rfl)))).symm) s 0

theorem selectedV7139Fiber (U : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉)
    (p : ∀ x, (U x).val.1 = p₈) :
    U.HomotopicRel (ContinuousMap.const _ z₉) b₉ := by
  let V : C(T₈,Y₈) := ⟨fun x => (U x).val.2,continuous_snd.comp
    (continuous_subtype_val.comp U.continuous)⟩
  have m (x : T₈) : V x ∈ D₇ p₈ := by rw [← p x]; exact (U x).property
  obtain ⟨i,hi⟩ := (selectedV7137Regular p₈ _ selectedV7138Anchor).2
  let u : C(T₈,Circle) := ⟨fun x => ⟨V x i / a₇ i,mem_sphere_zero_iff_norm.mpr (by
    rw [norm_div,selectedV7137Norm i p₈ _ (m x),← selectedV7137Norm i p₈ _ selectedV7138Anchor,
      div_self (norm_ne_zero_iff.mpr hi)])⟩,
    Continuous.subtype_mk (((continuous_apply i).comp V.continuous).div_const _) _⟩
  let g : C(T₈,A₁) := ⟨fun x => (E₇).symm (u x),(E₇).symm.continuous.comp u.continuous⟩
  have val (x : T₈) : E₇ (g x) = u x := (E₇).apply_symm_apply _
  have zero (x : T₈) (e : x ∈ b₉) : g x = 0 := by
    apply (E₇).injective
    rw [val,selectedV7138Zero]
    apply Subtype.ext
    change V x i / a₇ i = 1
    rw [show V x = a₇ from congrArg (fun y : Z₉ => y.val.2) (bd x e),div_self hi]
  obtain ⟨b,l,z⟩ := selectedV7139Real g zero
  let r := fun y : I × T₈ => E₇ (π₃ (y.1.val * b y.2))
  have cr : Continuous r := (E₇).continuous.comp ((AddCircle.isCoveringMap_coe (1 : ℝ)).continuous.comp
    ((continuous_subtype_val.comp continuous_fst).mul (b.continuous.comp continuous_snd)))
  have mem (y : I × T₈) : s₇ (r y) a₇ ∈ D₇ p₈ := by
    rw [(selectedV7137Regular _ _ selectedV7138Anchor).1]
    exact ⟨r y,rfl⟩
  let R : C(I × T₈,Z₉) := ⟨fun y => ⟨(p₈,s₇ (r y) a₇),mem y⟩,by
    apply Continuous.subtype_mk
    exact continuous_const.prodMk (continuous_pi fun j =>
      (continuous_subtype_val.comp cr).mul continuous_const)⟩
  have eq (t : I) (x : T₈) (e : t.val * b x = 0) : R (t,x) = z₉ := by
    apply Subtype.ext
    refine Prod.ext rfl ?_
    change s₇ (E₇ (π₃ (t.val * b x))) a₇ = a₇
    rw [e,AddCircle.coe_zero,selectedV7138Zero]
    funext j
    simp [selectedV7137Scale]
  apply ContinuousMap.HomotopicRel.symm
  refine ⟨{ toFun := R
            continuous_toFun := R.continuous
            map_zero_left := fun x => eq 0 x (zero_mul _)
            map_one_left := ?_
            prop' := fun t x h => eq t x (by rw [z x h,mul_zero]) }⟩
  intro x
  obtain ⟨a,e,_⟩ := selectedV7137Torsor p₈ _ _ selectedV7138Anchor (m x)
  have d : u x = a := by
    apply Subtype.ext
    exact (div_eq_iff hi).mpr (congrFun e i).symm
  apply Subtype.ext
  refine Prod.ext (p x).symm ?_
  change s₇ (E₇ (π₃ (1 * b x))) a₇ = V x
  rw [one_mul,l,val,d,e]

theorem selectedV7139Reflect (U : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉) :
    U.HomotopicRel (ContinuousMap.const _ z₉) b₉ ↔
    ((q₉).comp U).HomotopicRel (ContinuousMap.const _ o₀) b₉ := by
  constructor
  · intro e
    have a : (q₉).comp (ContinuousMap.const T₈ z₉) = ContinuousMap.const _ o₀ :=
      ContinuousMap.ext fun _ => selectedV7138Proj
    have u := e.comp_continuousMap q₉
    rw [a] at u
    exact u
  rintro ⟨H⟩
  let P : C(T₈,B₆) := ⟨fun x => (U x).val.1,continuous_fst.comp
    (continuous_subtype_val.comp U.continuous)⟩
  let V : C(T₈,Y₈) := ⟨fun x => (U x).val.2,continuous_snd.comp
    (continuous_subtype_val.comp U.continuous)⟩
  let A : C(I × T₈,X₀) := ⟨H,H.continuous⟩
  obtain ⟨G,⟨pr,start⟩,_⟩ := selectedV7137Homotopy A P (fun x => H.apply_zero x)
  let K : C(I × (I × T₈),B₆) := ⟨fun y => G (y.1*y.2.1,y.2.2),by fun_prop⟩
  let W : C(I × T₈,Y₈) := ⟨fun y => V y.2,V.continuous.comp continuous_snd⟩
  have m (y : I × T₈) : W y ∈ D₇ (K (0,y)) := by
    change V y.2 ∈ D₇ (G (0*y.1,y.2))
    rw [zero_mul,start]
    exact (U y.2).property
  obtain ⟨R,mem,fix⟩ := selectedV7137Relative K W m
  have v (y : I × T₈) : R y ∈ D₇ (G y) := by
    have a := mem y
    change R y ∈ D₇ (G (1*y.1,y.2)) at a
    rw [one_mul] at a
    exact a
  let B : C(I × T₈,Z₉) := ⟨fun y => ⟨(G y,R y),v y⟩,
    (G.continuous.prodMk R.continuous).subtype_mk _⟩
  have side (t : I) (x : T₈) (h : x ∈ b₉) : G (t,x) = G (0,x) := by
    refine selectedV7137Fixed G x (fun r s => ?_) t
    exact ((congrFun pr (r,x)).trans (H.eq_fst r h)).trans
      ((congrFun pr (s,x)).trans (H.eq_fst s h)).symm
  have rim (t : I) (x : T₈) (h : x ∈ b₉) : B (t,x) = U x := by
    apply Subtype.ext
    refine Prod.ext ((side t x h).trans (start x)) (fix (t,x) (fun r => ?_))
    exact (side (r*t) x h).trans (side (0*t) x h).symm
  let C₁ : C(T₈,Z₉) := ⟨fun x => B (1,x),B.continuous.comp (continuous_const.prodMk continuous_id)⟩
  have e : U.HomotopicRel C₁ b₉ := by
    refine ⟨{ toFun := B
              continuous_toFun := B.continuous
              map_zero_left := ?_
              map_one_left := fun _ => rfl
              prop' := rim }⟩
    intro x
    apply Subtype.ext
    refine Prod.ext (start x) (fix (0,x) (fun r => ?_))
    change G (r*0,x) = G (0*0,x)
    rw [mul_zero,mul_zero]
  refine e.trans (selectedV7139Fiber C₁ (fun x h => (rim 1 x h).trans (bd x h)) ?_)
  intro x
  have a (y : T₈) : p₇ (G (1,y)) = o₀ := (congrFun pr (1,y)).trans (H.apply_one y)
  have k : (0,0) ∈ b₉ := .inl (.inl rfl)
  have t : G (1,(0,0)) = p₈ :=
    congrArg (fun y : Z₉ => y.val.1) ((rim 1 _ k).trans (bd _ k))
  refine Eq.trans ?_ t
  exact selectedV7131Cover.const_of_comp
    (show Continuous (fun y : T₈ => G (1,y)) from G.continuous.comp
      (continuous_const.prodMk continuous_id)) (fun y w => (a y).trans (a w).symm) x (0,0)

def SelectedV7139Null : Prop :=
  ∀ U : C(T₈,Z₉), (∀ x ∈ b₉, U x = z₉) → U.HomotopicRel (ContinuousMap.const _ z₉) b₉

theorem selectedV7139Comparison : Function.Bijective a₀ ↔ SelectedV7139Null := by
  rw [selectedV7139Projection]
  constructor
  · intro h U b
    have u (x : T₈) (k : x ∈ b₉) : ((q₉).comp U) x = o₀ :=
      (congrArg q₉ (b x k)).trans selectedV7138Proj
    obtain ⟨γ,e⟩ := selectedV7139Represent _ u
    apply (selectedV7139Reflect U b).mpr
    rw [← e]
    exact (selectedV7139Null γ).mp (h γ ⟨U,b,e.symm⟩)
  · rintro h γ ⟨U,b,e⟩
    apply (selectedV7139Null γ).mpr
    rw [← e]
    exact (selectedV7139Reflect U b).mp (h U b)

theorem selectedV7139Trivial :
    SelectedV7139Null ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7139Comparison.symm.trans selectedV7138Complete

theorem selectedV7139Local :
    SelectedV7139Null ↔ ∀ γ : Γ₈, SelectedV7130Local w₀ γ :=
  selectedV7139Comparison.symm.trans selectedV7137LocalIff

theorem selectedV7139Integer (F : C(L₀,A₁)) (h : F z₀ = 0) (b : C(I,ℝ))
    (s : b 0 = 0) (t : b 1 = 1) (l : ∀ u, π₃ (b u) = F (w₀ 1 u)) :
    SelectedV7131Null (selectedV7131Labels F h 0).val ↔ SelectedV7139Null :=
  (selectedV7137Integer F h b s t l).trans selectedV7139Local.symm

def selectedV7139Equiv (h : SelectedV7139Null) : ℤ ≃+ G₀ :=
  AddEquiv.ofBijective a₀ (selectedV7139Comparison.mpr h)

theorem selectedV7139Strips (U : C(T₈,Z₉)) :
    ∃ t : ℕ → I, t 0 = 0 ∧ Monotone t ∧ (∃ n, ∀ m ≥ n, t m = 1) ∧
      ∀ k, ∃ (a : I) (s : Finset ℝ), ∀ r ∈ Set.Icc (t k) (t (k+1)), ∀ y : I,
        selectedV7137Overlap s (U (a,y)).val.1 (U (r,y)).val.1 ≠ 0 ∧
        selectedV7137Overlap s (U (r,y)).val.1 (U (a,y)).val.1 ≠ 0 := by
  let P : C(T₈,B₆) := ⟨fun x => (U x).val.1,continuous_fst.comp
    (continuous_subtype_val.comp U.continuous)⟩
  choose s V op mem e using selectedV7137Compact P
  obtain ⟨t,z,m,f,d⟩ := exists_monotone_Icc_subset_open_cover_unitInterval op
    (fun r _ => Set.mem_iUnion.mpr ⟨r,mem r⟩)
  refine ⟨t,z,m,f,?_⟩
  intro k
  obtain ⟨a,h⟩ := d k
  exact ⟨a,s a,fun r hr => e a r (h hr)⟩

theorem selectedV7139Transport (U : C(T₈,Z₉)) (a : I) (s : Finset ℝ) (J : Set I)
    (h : ∀ r ∈ J, ∀ y : I, selectedV7137Overlap s (U (a,y)).val.1 (U (r,y)).val.1 ≠ 0) :
    ∃ W : C(↥J × I,Z₉), (∀ x, (W x).val.1 = (U (x.1.val,x.2)).val.1) ∧
      ∀ x, (U (a,x.2)).val.1 = (U (x.1.val,x.2)).val.1 → W x = U (a,x.2) := by
  let A : C(↥J × I,Z₉) := ⟨fun x => U (a,x.2),U.continuous.comp
    (continuous_const.prodMk continuous_snd)⟩
  let B : C(↥J × I,Z₉) := ⟨fun x => U (x.1.val,x.2),U.continuous.comp
    ((continuous_subtype_val.comp continuous_fst).prodMk continuous_snd)⟩
  have c (F : C(↥J × I,Z₉)) : Continuous (fun x => (F x).val.1) :=
    continuous_fst.comp (continuous_subtype_val.comp F.continuous)
  let V : C(↥J × I,Y₈) := ⟨fun x => (A x).val.2,continuous_snd.comp
    (continuous_subtype_val.comp A.continuous)⟩
  obtain ⟨W,m,e⟩ := selectedV7137Transport s (c A) (c B)
    (fun x => h _ x.1.property x.2) V (fun x => (A x).property)
  exact ⟨⟨fun x => ⟨((B x).val.1,W x),m x⟩,((c B).prodMk W.continuous).subtype_mk _⟩,
    fun _ => rfl,fun x d => Subtype.ext (Prod.ext d.symm (e x d))⟩

#print axioms selectedV7139Boundary
#print axioms selectedV7139Base
#print axioms selectedV7139Proj
#print axioms SelectedV7139Closed
#print axioms selectedV7139ClosedIff
#print axioms selectedV7139ReadFrame
#print axioms selectedV7139Kernel
#print axioms selectedV7139Projection
#print axioms selectedV7139Index
#print axioms selectedV7139Row
#print axioms selectedV7139Family
#print axioms selectedV7139Represent
#print axioms selectedV7139Null
#print axioms selectedV7139Real
#print axioms selectedV7139Fiber
#print axioms selectedV7139Reflect
#print axioms SelectedV7139Null
#print axioms selectedV7139Comparison
#print axioms selectedV7139Trivial
#print axioms selectedV7139Local
#print axioms selectedV7139Integer
#print axioms selectedV7139Equiv
#print axioms selectedV7139Strips
#print axioms selectedV7139Transport
end
end KUOS.Architecture.QiC60KanV7139
