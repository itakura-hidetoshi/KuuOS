import KUOS.Architecture.QiC60KanV7_137

/-! The integral boundary invariant for arbitrary double loops.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7138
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

def selectedV7138Point : B₆ := L₇ (b₇ 0) false (V₆ 0)
local notation "p₈" => selectedV7138Point

theorem selectedV7138Proj : p₇ p₈ = o₀ := selectedV7133Vertex (b₇ 0) 0

theorem selectedV7138Anchor : a₇ ∈ D₇ p₈ :=
  selectedV7137CellMem (b₇ 0) false (V₆ 0)

theorem selectedV7138Vertex (z : ℤ) : L₇ (q₇ z) false (Q₇ (0,0)) = p₈ := by
  let f : Fin 1 →o Fin 3 := ⟨fun _ => 0,fun _ _ _ => le_rfl⟩
  have e := selectedV7136LiftMap f (q₇ z) false (V₆ 0)
  rw [_root_.stdSimplex.map_vertex] at e
  change L₇ (q₇ z) false (selectedV7128Cone ((stdSimplexHomeomorphUnitInterval).symm 0) 0) = _
  rw [(selectedV7128Ends _).1]
  exact e.symm

def selectedV7138Eval (γ : Γ₈) : C(T₈,X₀) :=
  ⟨fun x => γ x.1 (fun _ => x.2),by
    have c : Continuous (fun x : T₈ => fun _ : j₇ => x.2) := continuous_pi fun _ => continuous_snd
    exact continuous_eval.comp ((γ.continuous.comp continuous_fst).prodMk c)⟩
local notation "e₈" => selectedV7138Eval

def SelectedV7138Wall (x : T₈) : Prop := x.1 = 0 ∨ x.1 = 1 ∨ x.2 = 0
local notation "wall₈" => SelectedV7138Wall

theorem selectedV7138Bottom (γ : Γ₈) (s : I) : e₈ γ (s,0) = o₀ :=
  GenLoop.boundary (γ s) _ ⟨selectedV7128Index,Or.inl rfl⟩

theorem selectedV7138Top (γ : Γ₈) (s : I) : e₈ γ (s,1) = o₀ :=
  GenLoop.boundary (γ s) _ ⟨selectedV7128Index,Or.inr rfl⟩

theorem selectedV7138Side (γ : Γ₈) (s t : I) (h : s = 0 ∨ s = 1) : e₈ γ (s,t) = o₀ := by
  change γ s (fun _ => t) = _
  rcases h with rfl|rfl
  · rw [Path.source]; rfl
  · rw [Path.target]; rfl

theorem selectedV7138Rim (γ : Γ₈) (P : C(T₈,B₆))
    (hp : ∀ x, p₇ (P x) = e₈ γ x) (a : P (0,0) = p₈) :
    (∀ x, wall₈ x → P x = p₈) ∧ (∀ s, P (s,1) = p₈) := by
  have bot (s : I) : P (s,0) = p₈ := by
    refine Eq.trans ?_ a
    exact selectedV7131Cover.const_of_comp
      (show Continuous (fun u : I => P (u,0)) from P.continuous.comp
        (continuous_id.prodMk continuous_const))
      (fun u v => ((hp _).trans (selectedV7138Bottom γ u)).trans
        ((hp _).trans (selectedV7138Bottom γ v)).symm) s 0
  have side (s t : I) (h : s = 0 ∨ s = 1) : P (s,t) = p₈ := by
    refine Eq.trans ?_ (bot s)
    exact selectedV7131Cover.const_of_comp
      (show Continuous (fun u : I => P (s,u)) from P.continuous.comp
        (continuous_const.prodMk continuous_id))
      (fun u v => ((hp _).trans (selectedV7138Side γ s u h)).trans
        ((hp _).trans (selectedV7138Side γ s v h)).symm) t 0
  constructor
  · rintro ⟨s,t⟩ (h|h|h)
    · exact side s t (.inl h)
    · exact side s t (.inr h)
    · change t = 0 at h
      subst t
      exact bot s
  · intro s
    refine Eq.trans ?_ (side 0 1 (.inl rfl))
    exact selectedV7131Cover.const_of_comp
      (show Continuous (fun u : I => P (u,1)) from P.continuous.comp
        (continuous_id.prodMk continuous_const))
      (fun u v => ((hp _).trans (selectedV7138Top γ u)).trans
        ((hp _).trans (selectedV7138Top γ v)).symm) s 0

theorem selectedV7138Lift (γ : Γ₈) :
    ∃ P : C(T₈,B₆), (∀ x, p₇ (P x) = e₈ γ x) ∧ P (0,0) = p₈ := by
  let H : C(T₈,X₀) := ⟨fun x => e₈ γ x.swap,(e₈ γ).continuous.comp continuous_swap⟩
  obtain ⟨G,⟨pr,start⟩,_⟩ := selectedV7137Homotopy H (ContinuousMap.const _ p₈)
    (fun s => (selectedV7138Bottom γ s).trans selectedV7138Proj.symm)
  exact ⟨⟨fun x => G x.swap,G.continuous.comp continuous_swap⟩,fun x => congrFun pr x.swap,start 0⟩

theorem selectedV7138Section (P : C(T₈,B₆)) (h : ∀ x, wall₈ x → P x = p₈) :
    ∃ V : C(T₈,Y₈), (∀ x, V x ∈ D₇ (P x)) ∧ ∀ x, wall₈ x → V x = a₇ := by
  let G : C(I × T₈,B₆) := ⟨fun x => P (x.2.1,x.1*x.2.2),by fun_prop⟩
  have init (x : T₈) : a₇ ∈ D₇ (G (0,x)) := by
    change a₇ ∈ D₇ (P (x.1,0*x.2))
    rw [zero_mul,h _ (.inr (.inr rfl))]
    exact selectedV7138Anchor
  obtain ⟨V,mem,fix⟩ := selectedV7137Relative G (ContinuousMap.const _ a₇) init
  refine ⟨V,?_,?_⟩
  · intro x
    have e : G (1,x) = P x := by change P (x.1,1*x.2) = _; rw [one_mul]
    rw [← e]
    exact mem x
  · intro x hx
    apply fix x
    intro t
    have k (r : I) : G (r,x) = p₈ := by
      apply h (x.1,r*x.2)
      rcases hx with e|e|e
      · exact .inl e
      · exact .inr (.inl e)
      · exact .inr (.inr (show r*x.2 = 0 by rw [e,mul_zero]))
    exact (k t).trans (k 0).symm

theorem selectedV7138Zero : E₇ 0 = 1 := by
  rw [AddCircle.homeomorphCircle_apply]
  have a := AddCircle.toCircle_add (0 : A₁) 0
  rw [zero_add] at a
  exact mul_left_cancel (a.symm.trans (mul_one _).symm)

theorem selectedV7138Angle (V : C(T₈,Y₈)) (h : ∀ t, V (t,1) ∈ D₇ p₈)
    (wall : ∀ x, wall₈ x → V x = a₇) :
    ∃ (n : ℤ) (b : Path (0 : ℝ) (n : ℝ)),
      ∀ t, V (t,1) = s₇ (E₇ (π₃ (b t))) a₇ := by
  obtain ⟨i,hi⟩ := (selectedV7137Regular p₈ _ selectedV7138Anchor).2
  let u : C(I,Circle) := ⟨fun t => ⟨V (t,1) i / a₇ i,mem_sphere_zero_iff_norm.mpr (by
    rw [norm_div,selectedV7137Norm i p₈ _ (h t),← selectedV7137Norm i p₈ _ selectedV7138Anchor,
      div_self (norm_ne_zero_iff.mpr hi)])⟩,
    Continuous.subtype_mk (((continuous_apply i).comp
      (V.continuous.comp (continuous_id.prodMk continuous_const))).div_const _) _⟩
  let g : C(I,A₁) := ⟨fun t => (E₇).symm (u t),(E₇).symm.continuous.comp u.continuous⟩
  have val (t : I) : E₇ (g t) = u t := (E₇).apply_symm_apply _
  have zero (t : I) (e : wall₈ (t,1)) : g t = 0 := by
    apply (E₇).injective
    rw [val,selectedV7138Zero]
    apply Subtype.ext
    change V (t,1) i / a₇ i = 1
    rw [wall _ e,div_self hi]
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  have start : g 0 = π₃ 0 := (zero 0 (.inl rfl)).trans (AddCircle.coe_zero _).symm
  let b := c.liftPath g 0 start
  have l : π₃ ∘ b = g := c.liftPath_lifts ..
  have z : π₃ (b 1) = 0 := (congrFun l 1).trans (zero 1 (.inr (.inl rfl)))
  obtain ⟨n,hn⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp z
  rw [zsmul_eq_mul,mul_one] at hn
  refine ⟨n,⟨b,c.liftPath_zero ..,hn.symm⟩,?_⟩
  intro t
  obtain ⟨a,e,_⟩ := selectedV7137Torsor p₈ _ _ selectedV7138Anchor (h t)
  have eq : u t = a := by
    apply Subtype.ext
    exact (div_eq_iff hi).mpr (congrFun e i).symm
  have f : π₃ (b t) = g t := congrFun l t
  change V (t,1) = s₇ (E₇ (π₃ (b t))) a₇
  rw [f,val,eq,e]

def SelectedV7138Frame (γ : Γ₈) (n : ℤ) : Prop :=
  ∃ (P : C(T₈,B₆)) (V : C(T₈,Y₈)), (∀ x, p₇ (P x) = e₈ γ x) ∧ P (0,0) = p₈ ∧
    (∀ x, V x ∈ D₇ (P x)) ∧ (∀ x, wall₈ x → V x = a₇) ∧
    ∀ t, V (t,1) = s₇ (E₇ (W₇ n t)) a₇

local notation "F₈" => SelectedV7138Frame

theorem selectedV7138Normalize (γ : Γ₈) (n : ℤ) (P : C(T₈,B₆)) (V : C(T₈,Y₈))
    (pr : ∀ x, p₇ (P x) = e₈ γ x) (pt : P (0,0) = p₈)
    (mem : ∀ x, V x ∈ D₇ (P x)) (wall : ∀ x, wall₈ x → V x = a₇)
    (b : Path (0 : ℝ) (n : ℝ)) (top : ∀ t, V (t,1) = s₇ (E₇ (π₃ (b t))) a₇) :
    F₈ γ n := by
  let r := fun x : T₈ => x.2.val * (x.1.val * (n : ℝ) - b x.1)
  have cr : Continuous r := by unfold r; fun_prop
  let a := fun x => E₇ (π₃ (r x))
  have ca : Continuous a := (E₇).continuous.comp ((AddCircle.isCoveringMap_coe (1 : ℝ)).continuous.comp cr)
  let W : C(T₈,Y₈) := ⟨fun x => s₇ (a x) (V x),by
    apply continuous_pi
    intro i
    exact (continuous_subtype_val.comp ca).mul ((continuous_apply i).comp V.continuous)⟩
  refine ⟨P,W,pr,pt,?_,?_,?_⟩
  · intro x
    rw [(selectedV7137Regular _ _ (mem x)).1]
    exact ⟨a x,rfl⟩
  · intro x h
    have z : r x = 0 := by
      unfold r
      rcases h with e|e|e
      · rw [e,Path.source,show (0 : I).val = 0 from rfl,zero_mul,sub_zero,mul_zero]
      · rw [e,Path.target,show (1 : I).val = 1 from rfl,one_mul,sub_self,mul_zero]
      · rw [e,show (0 : I).val = 0 from rfl,zero_mul]
    change s₇ (E₇ (π₃ (r x))) (V x) = _
    rw [z,AddCircle.coe_zero,selectedV7138Zero,wall x h]
    funext t
    simp [selectedV7137Scale]
  · intro t
    change s₇ (E₇ (π₃ (r (t,1)))) (V (t,1)) = _
    have e : r (t,1) + b t = t.val * (n : ℝ) := by
      change 1 * (t.val * (n : ℝ) - b t) + b t = _
      rw [one_mul,sub_add_cancel]
    rw [top,selectedV7137Mul,selectedV7136Degree]
    simp only [AddCircle.homeomorphCircle_apply,← AddCircle.toCircle_add,← AddCircle.coe_add,e]

theorem selectedV7138Exists (γ : Γ₈) : ∃ n, F₈ γ n := by
  obtain ⟨P,pr,pt⟩ := selectedV7138Lift γ
  obtain ⟨w,u⟩ := selectedV7138Rim γ P pr pt
  obtain ⟨V,mem,wall⟩ := selectedV7138Section P w
  have h (t : I) : V (t,1) ∈ D₇ p₈ := by rw [← u t]; exact mem _
  obtain ⟨n,b,l⟩ := selectedV7138Angle V h wall
  exact ⟨n,selectedV7138Normalize γ n P V pr pt mem wall b l⟩

theorem selectedV7138Standard (z : ℤ) : F₈ (w₀ z) z := by
  refine ⟨(L₇ (q₇ z) false).comp Q₇,(v₇ (q₇ z) false).comp Q₇,
    fun x => (selectedV7137Read z x).symm,selectedV7138Vertex z,
    fun x => selectedV7137CellMem _ _ _,?_,fun t => (selectedV7137Frame z t).2.2.2⟩
  rintro ⟨s,t⟩ h
  change s = 0 ∨ s = 1 ∨ t = 0 at h
  rcases h with rfl|rfl|rfl
  · exact (selectedV7137Frame z t).2.1
  · exact (selectedV7137Frame z t).2.2.1
  · exact (selectedV7137Frame z s).1

theorem selectedV7138Null {γ : Γ₈} {z : ℤ} (fr : F₈ γ z)
    (e : γ.Homotopic (Path.refl z₀)) : z = 0 := by
  obtain ⟨f,V,pr,_,hv,wall,top⟩ := fr
  obtain ⟨H⟩ := e
  let h : C(I × (I × I),X₀) :=
    ⟨fun x => H (x.1,x.2.1) (fun _ => x.2.2),by
      have c : Continuous (fun x : I × (I × I) => fun _ : j₇ => x.2.2) :=
        continuous_pi fun _ => continuous_snd.comp continuous_snd
      exact continuous_eval.comp ((H.continuous.comp
        (continuous_fst.prodMk (continuous_fst.comp continuous_snd))).prodMk c)⟩
  have init (x : I × I) : h (0,x) = p₇ (f x) := by
    change H (0,x.1) (fun _ => x.2) = p₇ (f x)
    rw [H.apply_zero]
    exact (pr x).symm
  obtain ⟨G,⟨proj,start⟩,_⟩ := selectedV7137Homotopy h f init
  have last (x : I × I) : p₇ (G (1,x)) = o₀ := by
    refine (congrFun proj (1,x)).trans ?_
    change H (1,x.1) (fun _ => x.2) = _
    rw [H.apply_one]
    rfl
  have mem (x : I × I) : V x ∈ D₇ (G (0,x)) := by
    rw [start]
    exact hv x
  obtain ⟨W,hw,fix⟩ := selectedV7137Relative G V mem
  refine selectedV7137Collapse z W ?_ (G (1,(0,0))) ?_
  · intro x hx
    refine Eq.trans (b := V x) ?_ ?_
    swap
    ·
      rcases x with ⟨i,j⟩
      change (i = 0 ∨ i = 1) ∨ (j = 0 ∨ j = 1) at hx
      rcases hx with (rfl|rfl)|(rfl|rfl)
      · exact (wall _ (.inl rfl)).trans (selectedV7137Frame z j).2.1.symm
      · exact (wall _ (.inr (.inl rfl))).trans (selectedV7137Frame z j).2.2.1.symm
      · exact (wall _ (.inr (.inr rfl))).trans (selectedV7137Frame z i).1.symm
      · exact (top i).trans (selectedV7137Frame z i).2.2.2.symm
    refine fix x (fun t => selectedV7137Fixed G x ?_ t)
    intro s u
    have a (r : I) : h (r,x) = o₀ := by
      change H (r,x.1) (fun _ => x.2) = o₀
      rcases hx with l|l
      · have d : x.1 ∈ ({0,1} : Set I) := l
        have ep : H (r,x.1) = γ x.1 := H.prop r x.1 d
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


def selectedV7138Row {Y : Type} [TopologicalSpace Y] {y : Y}
    (P : C(T₈,Y)) (w : ∀ x, wall₈ x → P x = y) :
    Path (ContinuousMap.const I y) (ContinuousMap.const I y) where
  toFun := P.curry
  continuous_toFun := P.curry.continuous
  source' := ContinuousMap.ext (fun t => w (0,t) (.inl rfl))
  target' := ContinuousMap.ext (fun t => w (1,t) (.inr (.inl rfl)))

def selectedV7138Line (i j : ℤ) : Path (i : ℝ) (j : ℝ) where
  toFun t := (i : ℝ) + t.val * ((j : ℝ) - (i : ℝ))
  continuous_toFun := by fun_prop
  source' := by change (i : ℝ) + 0 * _ = _; ring
  target' := by change (i : ℝ) + 1 * _ = _; ring

theorem selectedV7138LineValue (i j : ℤ) (t : I) :
    π₃ (selectedV7138Line i (i+j) t) = W₇ j t := by
  change π₃ ((i : ℝ) + t.val * (((i+j : ℤ) : ℝ) - (i : ℝ))) = _
  rw [Int.cast_add,add_sub_cancel_left,AddCircle.coe_add,selectedV7131Zero,zero_add,
    selectedV7136Degree]

theorem selectedV7138Trans {γ δ : Γ₈} {i j : ℤ} (a : F₈ γ i) (b : F₈ δ j) :
    F₈ (γ.trans δ) (i+j) := by
  obtain ⟨P,V,p,p0,v,r,h⟩ := a
  obtain ⟨Q,W,q,q0,w,s,k⟩ := b
  let P' := selectedV7138Row P (selectedV7138Rim γ P p p0).1
  let Q' := selectedV7138Row Q (selectedV7138Rim δ Q q q0).1
  let V' := selectedV7138Row V r
  let W' := selectedV7138Row W s
  let A := (P'.trans Q').toContinuousMap.uncurry
  let B := (V'.trans W').toContinuousMap.uncurry
  let l : Path (0 : ℝ) (i : ℝ) := (selectedV7138Line 0 i).cast Int.cast_zero.symm rfl
  let m := selectedV7138Line i (i+j)
  have hl (t : I) : π₃ (l t) = W₇ i t := by
    have e := selectedV7138LineValue 0 i t
    rw [zero_add] at e
    exact e
  have step (t : I) :
      (∃ u, (γ.trans δ) t = γ u ∧ (P'.trans Q') t = P' u ∧ (V'.trans W') t = V' u ∧
        π₃ ((l.trans m) t) = W₇ i u) ∨
      (∃ u, (γ.trans δ) t = δ u ∧ (P'.trans Q') t = Q' u ∧ (V'.trans W') t = W' u ∧
        π₃ ((l.trans m) t) = W₇ j u) := by
    rw [Path.trans_apply,Path.trans_apply,Path.trans_apply,Path.trans_apply]
    split
    · exact .inl ⟨_,rfl,rfl,rfl,hl _⟩
    · exact .inr ⟨_,rfl,rfl,rfl,selectedV7138LineValue i j _⟩
  refine selectedV7138Normalize (γ.trans δ) (i+j) A B ?_ ?_ ?_ ?_ (l.trans m) ?_
  · rintro ⟨t,u⟩
    change p₇ ((P'.trans Q') t u) = (γ.trans δ) t (fun _ => u)
    rcases step t with ⟨a,e,d,_⟩|⟨a,e,d,_⟩
    · rw [e,d]; exact p (a,u)
    · rw [e,d]; exact q (a,u)
  · change (P'.trans Q') 0 0 = _
    rw [Path.source]; rfl
  · rintro ⟨t,u⟩
    change (V'.trans W') t u ∈ D₇ ((P'.trans Q') t u)
    rcases step t with ⟨a,_,d,e,_⟩|⟨a,_,d,e,_⟩
    · rw [d,e]; exact v (a,u)
    · rw [d,e]; exact w (a,u)
  · rintro ⟨t,u⟩ e
    change (V'.trans W') t u = _
    change t = 0 ∨ t = 1 ∨ u = 0 at e
    rcases e with rfl | rfl | rfl
    · rw [Path.source]; rfl
    · rw [Path.target]; rfl
    · rcases step t with ⟨a,_,_,d,_⟩|⟨a,_,_,d,_⟩
      · rw [d]; exact r (a,0) (.inr (.inr rfl))
      · rw [d]; exact s (a,0) (.inr (.inr rfl))
  · intro t
    change (V'.trans W') t 1 = _
    rcases step t with ⟨a,_,_,d,e⟩|⟨a,_,_,d,e⟩
    · rw [d,e]; exact h a
    · rw [d,e]; exact k a

def SelectedV7138Degree (y : G₀) (n : ℤ) : Prop :=
  ∃ γ : Γ₈, s₀ y.toMul = cl₈ γ ∧ F₈ γ n

local notation "D₈" => SelectedV7138Degree
theorem selectedV7138Total (y : G₀) : ∃ n, D₈ y n := by
  obtain ⟨γ,e⟩ := selectedV7130Onto (s₀ y.toMul)
  obtain ⟨n,h⟩ := selectedV7138Exists γ
  exact ⟨n,γ,e.symm,h⟩

theorem selectedV7138Add {x y : G₀} {i j : ℤ} (a : D₈ x i) (b : D₈ y j) :
    D₈ (x+y) (i+j) := by
  obtain ⟨γ,h,d⟩ := a
  obtain ⟨δ,g,e⟩ := b
  refine ⟨γ.trans δ,?_,selectedV7138Trans d e⟩
  rw [toMul_add,map_mul,h,g,selectedV7130Product]

theorem selectedV7138ZeroClass {n : ℤ} (h : D₈ 0 n) : n = 0 := by
  obtain ⟨γ,e,d⟩ := h
  apply selectedV7138Null d
  rw [← selectedV7130Eq,← e,toMul_zero,map_one]
  exact (inv_one : (1 : FundamentalGroup L₀ z₀)⁻¹ = 1).symm

theorem selectedV7138Unique {y : G₀} {i j : ℤ} (a : D₈ y i) (b : D₈ y j) : i = j := by
  obtain ⟨k,h⟩ := selectedV7138Total (-y)
  have u := selectedV7138Add a h
  have v := selectedV7138Add b h
  rw [add_neg_cancel] at u v
  exact add_right_cancel ((selectedV7138ZeroClass u).trans (selectedV7138ZeroClass v).symm)

def selectedV7138Winding : G₀ →+ ℤ where
  toFun y := Classical.choose (selectedV7138Total y)
  map_zero' := selectedV7138ZeroClass (Classical.choose_spec (selectedV7138Total 0))
  map_add' x y := selectedV7138Unique (Classical.choose_spec (selectedV7138Total (x+y)))
    (selectedV7138Add (Classical.choose_spec (selectedV7138Total x))
      (Classical.choose_spec (selectedV7138Total y)))

local notation "d₈" => selectedV7138Winding

theorem selectedV7138Spec (y : G₀) (n : ℤ) : d₈ y = n ↔ D₈ y n := by
  have h : D₈ y (d₈ y) := Classical.choose_spec (selectedV7138Total y)
  exact ⟨fun e => e ▸ h,fun p => selectedV7138Unique h p⟩

theorem selectedV7138Retract (n : ℤ) : d₈ (a₀ n) = n :=
  (selectedV7138Spec _ _).mpr ⟨w₀ n,selectedV7130Read n,selectedV7138Standard n⟩

theorem selectedV7138UniquePair (y : G₀) :
    ∃! p : ℤ × (d₈).ker, a₀ p.1 + p.2.val = y :=
  selectedV7135Decompose d₈ (selectedV7138Retract 1) y

def selectedV7138Split : (ℤ × (d₈).ker) ≃+ G₀ where
  toFun p := a₀ p.1 + p.2.val
  invFun y := Classical.choose (selectedV7138UniquePair y).exists
  left_inv p := by
    let y := a₀ p.1 + p.2.val
    have t : (fun q : ℤ × (d₈).ker => a₀ q.1 + q.2.val = y) p := rfl
    exact (selectedV7138UniquePair y).unique (Classical.choose_spec (selectedV7138UniquePair y).exists) t
  right_inv y := Classical.choose_spec (selectedV7138UniquePair y).exists
  map_add' p q := by
    change a₀ (p.1+q.1) + (p.2.val + q.2.val) = _
    rw [map_add]
    exact add_add_add_comm _ _ _ _

theorem selectedV7138Complete :
    Function.Bijective a₀ ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7135Complete d₈ (selectedV7138Retract 1)

theorem selectedV7138Local :
    (∀ γ : Γ₈, SelectedV7130Local w₀ γ) ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7137LocalIff.symm.trans selectedV7138Complete

#print axioms selectedV7138Point
#print axioms selectedV7138Proj
#print axioms selectedV7138Anchor
#print axioms selectedV7138Vertex
#print axioms selectedV7138Eval
#print axioms SelectedV7138Wall
#print axioms selectedV7138Bottom
#print axioms selectedV7138Top
#print axioms selectedV7138Side
#print axioms selectedV7138Rim
#print axioms selectedV7138Lift
#print axioms selectedV7138Section
#print axioms selectedV7138Zero
#print axioms selectedV7138Angle
#print axioms SelectedV7138Frame
#print axioms selectedV7138Normalize
#print axioms selectedV7138Exists
#print axioms selectedV7138Standard
#print axioms selectedV7138Null
#print axioms selectedV7138Row
#print axioms selectedV7138Line
#print axioms selectedV7138LineValue
#print axioms selectedV7138Trans
#print axioms SelectedV7138Degree
#print axioms selectedV7138Total
#print axioms selectedV7138Add
#print axioms selectedV7138ZeroClass
#print axioms selectedV7138Unique
#print axioms selectedV7138Winding
#print axioms selectedV7138Spec
#print axioms selectedV7138Retract
#print axioms selectedV7138UniquePair
#print axioms selectedV7138Split
#print axioms selectedV7138Complete
#print axioms selectedV7138Local
end
end KUOS.Architecture.QiC60KanV7138
