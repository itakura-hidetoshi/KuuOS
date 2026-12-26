import KUOS.Architecture.QiC60KanV7_130
import Mathlib.Topology.Algebra.Order.ArchimedeanDiscrete
import Mathlib.Topology.Covering.AddCircle
import Mathlib.Topology.Instances.AddCircle.Real

/-! Pullbacks of the real parity detector and of the circle cover.
The geometric inputs for surjectivity are separated from those for
infinite order. No identification of different histories is imposed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7131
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

section Pullback
variable {X Y E : Type} [TopologicalSpace X] [TopologicalSpace Y] [TopologicalSpace E]
    (F : C(X,Y)) (p : E → Y)

def selectedV7131Proj (v : {w : X × E // p w.2 = F w.1}) : X := v.val.1

local notation "P₁" => selectedV7131Proj

theorem selectedV7131Even {x : X} {D : Type} [TopologicalSpace D]
    (h : IsEvenlyCovered p (F x) D) : IsEvenlyCovered (P₁ F p) x D := by
  obtain ⟨d,U,hx,o,_,H,a⟩ := h
  let V := F ⁻¹' U
  let T := P₁ F p ⁻¹' V
  let u : T → ↥(p ⁻¹' U) := fun v => ⟨v.val.val.2,by
    change p v.val.val.2 ∈ U
    rw [v.val.property]
    exact v.property⟩
  let b : (↥V × D) → (↥U × D) := fun w => (⟨F w.1.val,w.1.property⟩,w.2)
  have lift (w : ↥V × D) : p (H.symm (b w)).val = F w.1.val := by
    have k := a (H.symm (b w))
    rw [H.apply_symm_apply] at k
    exact k.symm
  let back : (↥V × D) → ↥T := fun w => ⟨⟨(w.1.val,(H.symm (b w)).val),lift w⟩,w.1.property⟩
  let front : T → (↥V × D) := fun v => (⟨P₁ F p v.val,v.property⟩,(H (u v)).2)
  have coord (v : T) : b (front v) = H (u v) := by
    refine Prod.ext (Subtype.ext ?_) rfl
    exact v.val.property.symm.trans (a (u v)).symm
  have opV : IsOpen V := o.preimage F.continuous
  have cp : Continuous (P₁ F p) := continuous_fst.comp continuous_subtype_val
  refine ⟨d,V,hx,opV,opV.preimage cp,⟨⟨front,back,?_,?_⟩,?_,?_⟩,fun _ => rfl⟩
  · intro v
    refine Subtype.ext (Subtype.ext (Prod.ext rfl ?_))
    change (H.symm (b (front v))).val = _
    rw [coord,H.symm_apply_apply]
  · intro w
    refine Prod.ext rfl ?_
    change (H (H.symm (b w))).2 = w.2
    rw [H.apply_symm_apply]
  · have cu : Continuous u :=
      (continuous_snd.comp (continuous_subtype_val.comp continuous_subtype_val)).subtype_mk _
    exact ((cp.comp continuous_subtype_val).subtype_mk _).prodMk
      (continuous_snd.comp (H.continuous.comp cu))
  · have cb : Continuous b :=
      ((F.continuous.comp (continuous_subtype_val.comp continuous_fst)).subtype_mk _).prodMk
        continuous_snd
    exact (((continuous_subtype_val.comp continuous_fst).prodMk
      (continuous_subtype_val.comp (H.symm.continuous.comp cb))).subtype_mk _).subtype_mk _

theorem selectedV7131Pull (h : IsCoveringMap p) : IsCoveringMap (P₁ F p) :=
  fun x => (selectedV7131Even F p (x := x) (h (F x))).to_isEvenlyCovered_preimage

def selectedV7131Graph {x : X} (γ : Path x x) (v : C(I,E)) (h : ∀ t, p (v t) = F (γ t)) :
    C(I,{w : X × E // p w.2 = F w.1}) :=
  ⟨fun t => ⟨(γ t,v t),h t⟩,(γ.continuous.prodMk v.continuous).subtype_mk h⟩

end Pullback

section Lifts
variable {X E : Type} [TopologicalSpace X] [TopologicalSpace E] {p : E → X}
    (c : IsCoveringMap p) {x : X}

local notation "mk₁" => Path.Homotopic.Quotient.mk

theorem selectedV7131End (γ : Path x x) (v : C(I,E)) (h : ∀ t, p (v t) = γ t)
    (a : ↥(p ⁻¹' {x})) (ha : v 0 = a.val) :
    (c.monodromy (mk₁ γ) a).val = v 1 := by
  have e : v = c.liftPath γ.toContinuousMap a.val (γ.source.trans a.property.symm) := (c.eq_liftPath_iff' (γ := γ.toContinuousMap) (γ.source.trans a.property.symm)).mpr
    ⟨funext h,ha⟩
  exact DFunLike.congr_fun e.symm 1

def SelectedV7131Null {Y : Type} [TopologicalSpace Y] (y : Y) : Prop :=
  ∀ γ : Path y y, γ.Homotopic (Path.refl y)

theorem selectedV7131Compare (a : ↥(p ⁻¹' {x})) (h : SelectedV7131Null a.val)
    (γ δ : Path x x) (e : c.monodromy (mk₁ γ) a = c.monodromy (mk₁ δ) a) :
    γ.Homotopic δ := by
  let L := fun w : Path x x => c.liftPath w.toContinuousMap a.val (w.source.trans a.property.symm)
  have t : L γ 1 = L δ 1 := congrArg Subtype.val e
  let u : Path a.val (L γ 1) := ⟨L γ,c.liftPath_zero ..,rfl⟩
  let v : Path a.val (L γ 1) := ⟨L δ,c.liftPath_zero ..,t.symm⟩
  have r : u.Homotopic v := by
    have k := (h (u.trans v.symm)).hcomp (Path.Homotopic.refl v)
    exact (Path.Homotopic.trans_refl u).symm.trans
      (((Path.Homotopic.refl u).hcomp (Path.Homotopic.symm_trans v).symm).trans
        ((Path.Homotopic.trans_assoc u v.symm v).symm.trans
          (k.trans (Path.Homotopic.refl_trans v))))
  have l (w : Path x x) : p ∘ (L w) = w := c.liftPath_lifts ..
  have u' : (u.map c.continuous).cast a.property.symm
      ((congrFun (l γ) 1).trans γ.target).symm = γ := Path.ext (l γ)
  have v' : (v.map c.continuous).cast a.property.symm
      ((congrFun (l γ) 1).trans γ.target).symm = δ := Path.ext (l δ)
  rw [← u',← v']
  exact (r.map ⟨p,c.continuous⟩).pathCast _ _

theorem selectedV7131Return (a : ↥(p ⁻¹' {x}))
    (h : ∀ γ δ : Path x x, c.monodromy (mk₁ γ) a = c.monodromy (mk₁ δ) a → γ.Homotopic δ) :
    SelectedV7131Null a.val := by
  intro γ
  let w := (γ.map c.continuous).cast a.property.symm a.property.symm
  have e : c.monodromy (mk₁ w) a = a := Subtype.ext
    ((selectedV7131End c w γ.toContinuousMap (fun _ => rfl) a γ.source).trans γ.target)
  have k := h w (Path.refl x) (e.trans (congrFun (c.monodromy_refl (x := x)) a).symm)
  have r : (γ.map c.continuous).Homotopic ((Path.refl a.val).map c.continuous) := by
    have q := k.pathCast (show p a.val = x from a.property) (show p a.val = x from a.property)
    have j : (Path.refl x).cast (show p a.val = x from a.property) a.property =
        (Path.refl a.val).map c.continuous := Path.ext (funext fun _ => a.property.symm)
    rw [j] at q
    exact q
  exact (c.homotopicRel_iff_comp (f₀ := γ.toContinuousMap)
    (f₁ := (Path.refl a.val).toContinuousMap) (S := {0,1}) ⟨0,.inl rfl,γ.source⟩).mpr r

end Lifts


local notation "Q₀" => selectedV7128Class
local notation "P₀" => selectedV7130Prefix

theorem selectedV7131Local {Z A : Type} [TopologicalSpace Z] {z : Z}
    (g : A → Path z z) (unit : ∃ b, (Path.refl z).Homotopic (g b))
    (γ : Path z z) (h : ∃ b, γ.Homotopic (g b)) : SelectedV7130Local g γ := by
  classical
  obtain ⟨d,hd⟩ := unit
  obtain ⟨b,hb⟩ := h
  let a := fun t : I => if ht : t = 1 then
    (Path.refl z).cast rfl ((congrArg γ ht).trans γ.target) else P₀ γ t
  have one : (a 1).cast rfl γ.target.symm = Path.refl z := by
    dsimp only [a]
    rw [dif_pos rfl]
    rfl
  refine ⟨a,fun _ => Set.univ,?_,one,fun _ => isOpen_univ,fun _ => Set.mem_univ _,?_⟩
  · dsimp only [a]
    rw [dif_neg zero_ne_one]
    unfold selectedV7130Prefix
    rw [Path.subpath_self]
    exact Path.ext (funext fun _ => γ.source)
  intro _ u v uv _
  have idle (t : I) : (a t).Homotopic ((g d).trans (a t)) :=
    (Path.Homotopic.refl_trans _).symm.trans (hd.hcomp (Path.Homotopic.refl _))
  by_cases hu : u = 1
  · subst u
    have hv : v = 1 := le_antisymm (unitInterval.le_one v) uv
    subst v
    rw [Path.subpath_self]
    exact ⟨d,(Path.Homotopic.trans_refl _).trans (idle 1)⟩
  rw [show a u = P₀ γ u from dif_neg hu]
  by_cases hv : v = 1
  · subst v
    refine ⟨b,(selectedV7130Step γ u 1).trans ?_⟩
    have e : (P₀ γ 1).cast rfl γ.target.symm = γ := by
      unfold selectedV7130Prefix
      rw [Path.subpath_zero_one]
      rfl
    have j : ((P₀ γ 1).cast rfl γ.target.symm).Homotopic
        ((g b).trans ((a 1).cast rfl γ.target.symm)) := by
      rw [e,one]
      exact hb.trans (Path.Homotopic.trans_refl _).symm
    exact j.pathCast rfl γ.target
  refine ⟨d,?_⟩
  have k := selectedV7130Step γ u v
  rw [← show a v = P₀ γ v from dif_neg hv] at k
  exact k.trans (idle v)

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

def selectedV7131Real : C(X₀,↥(Set.range selectedV7129Matrix)) :=
  ⟨selectedV7129Real,selectedV7129Real.hom.continuous⟩

local notation "p₁" => selectedV7131Proj selectedV7131Real selectedV7129Proj

theorem selectedV7131Double (x : X₀) : IsEvenlyCovered p₁ x Bool :=
  selectedV7131Even _ _ (selectedV7129Double _)

theorem selectedV7131Cover : IsCoveringMap p₁ :=
  selectedV7131Pull _ _ selectedV7129Cover

def selectedV7131Lift (b : Bool) :=
  selectedV7131Graph selectedV7131Real selectedV7129Proj (g₀ b)
    (selectedV7129Lift b) (selectedV7129Over b)

local notation "B₁" => ↥(p₁ ⁻¹' {o₀})
local notation "c₁" => selectedV7131Cover
local notation "q₁" => Path.Homotopic.Quotient.mk

def selectedV7131Origin : B₁ := ⟨selectedV7131Lift false 0,(g₀ false).source⟩

local notation "r₁" => selectedV7131Origin

def selectedV7131Sheet (b : Bool) : B₁ := (c₁).monodromy (q₁ (g₀ b)) r₁

local notation "j₁" => selectedV7131Sheet

theorem selectedV7131Point (b : Bool) : (j₁ b).val = selectedV7131Lift b 1 := by
  apply selectedV7131End c₁ (g₀ b) (selectedV7131Lift b) (fun _ => rfl) r₁
  refine Subtype.ext (Prod.ext ((g₀ b).source.trans (g₀ false).source.symm) (Subtype.ext ?_))
  exact funext fun t => (selectedV7129Start b t).trans (selectedV7129Start false t).symm

theorem selectedV7131Sheets : Function.Bijective j₁ := by
  have inj : Function.Injective j₁ := by
    intro a b h
    have eq := congrArg Subtype.val h
    rw [selectedV7131Point,selectedV7131Point] at eq
    have t : (selectedV7129Lift a 1).val 1 = (selectedV7129Lift b 1).val 1 :=
      congrArg (fun v => v.val.2.val 1) eq
    rw [selectedV7129Finish,selectedV7129Finish] at t
    cases a <;> cases b <;> first | rfl | norm_num [selectedV7129Sign] at t
  refine ⟨inj,?_⟩
  let e := (selectedV7131Double o₀).fiberHomeomorph.toEquiv
  have i : Function.Injective (fun b => e.symm (j₁ b)) := e.symm.injective.comp inj
  intro y
  obtain ⟨b,hb⟩ := Finite.surjective_of_injective i (e.symm y)
  exact ⟨b,e.symm.injective hb⟩

theorem selectedV7131Parity (γ : Path o₀ o₀) :
    ∃! b, j₁ b = (c₁).monodromy (q₁ γ) r₁ := by
  obtain ⟨b,hb⟩ := selectedV7131Sheets.2 ((c₁).monodromy (q₁ γ) r₁)
  exact ⟨b,hb,fun _ h => selectedV7131Sheets.1 (h.trans hb.symm)⟩

theorem selectedV7131Paths (h : SelectedV7131Null (r₁).val) (γ : Path o₀ o₀) :
    SelectedV7130Local g₀ γ := by
  have rep (w : Path o₀ o₀) : ∃ b, w.Homotopic (g₀ b) := by
    obtain ⟨b,hb,_⟩ := selectedV7131Parity w
    exact ⟨b,selectedV7131Compare c₁ r₁ h w (g₀ b) hb.symm⟩
  exact selectedV7131Local g₀ (rep _) γ (rep γ)

theorem selectedV7131Criterion : Function.Surjective p₀ ↔ SelectedV7131Null (r₁).val := by
  refine ⟨fun h => selectedV7131Return c₁ r₁ ?_,fun h => selectedV7130Span (selectedV7131Paths h)⟩
  have rep (γ : Path o₀ o₀) : ∃ b, γ.Homotopic (g₀ b) := by
    obtain ⟨b,hb⟩ := h ((e₀).symm (Q₀ γ))
    refine ⟨b,?_⟩
    rw [← selectedV7130Eq,← selectedV7130Edge,hb,MulEquiv.apply_symm_apply]
  intro γ δ t
  obtain ⟨b,hb⟩ := rep γ
  obtain ⟨d,hd⟩ := rep δ
  rw [Path.Homotopic.Quotient.eq.mpr hb,Path.Homotopic.Quotient.eq.mpr hd] at t
  have e : b = d := selectedV7131Sheets.1 t
  subst d
  exact hb.trans hd.symm


section Phase
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)
variable (F : C(L₀,A₁)) (h : F z₀ = 0)
local notation "p₂" => selectedV7131Proj F π₃
local notation "B₂" => ↥(p₂ ⁻¹' {z₀})

theorem selectedV7131IntegerCover : IsCoveringMap p₂ :=
  selectedV7131Pull _ _ (AddCircle.isCoveringMap_coe (1 : ℝ))

theorem selectedV7131Zero (j : ℤ) : π₃ (j : ℝ) = 0 :=
  (AddCircle.coe_eq_zero_iff (1 : ℝ)).mpr ⟨j,by rw [zsmul_eq_mul,mul_one]⟩

def selectedV7131Index (j : ℤ) : B₂ :=
  ⟨⟨(z₀,(j : ℝ)),(selectedV7131Zero j).trans h.symm⟩,rfl⟩

theorem selectedV7131Fiber : Function.Bijective (selectedV7131Index F h) := by
  constructor
  · intro i j e
    have u : (i : ℝ) = (j : ℝ) := congrArg (fun x : B₂ => x.val.val.2) e
    exact_mod_cast u
  · intro x
    have a : x.val.val.1 = z₀ := x.property
    have b : π₃ x.val.val.2 = 0 := x.val.property.trans ((congrArg F a).trans h)
    obtain ⟨j,hj⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp b
    rw [zsmul_eq_mul,mul_one] at hj
    exact ⟨j,Subtype.ext (Subtype.ext (Prod.ext a.symm hj))⟩

def selectedV7131Labels : ℤ ≃ B₂ :=
  Equiv.ofBijective (selectedV7131Index F h) (selectedV7131Fiber F h)

local notation "c₂" => (selectedV7131IntegerCover F)
local notation "e₂" => (selectedV7131Labels F h)
local notation "T₀" => selectedV7130Travel

include h in
theorem selectedV7131LiftPhase (γ : Path z₀ z₀) :
    ∃ (b : C(I,ℝ)) (k : ℤ), b 0 = 0 ∧ b 1 = (k : ℝ) ∧ ∀ t, π₃ (b t) = F (γ t) := by
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  let u := F.comp γ.toContinuousMap
  have s : u 0 = π₃ 0 := ((congrArg F γ.source).trans h).trans (AddCircle.coe_zero _).symm
  let b := c.liftPath u 0 s
  have l : π₃ ∘ b = u := c.liftPath_lifts ..
  have t : π₃ (b 1) = 0 := (congrFun l 1).trans ((congrArg F γ.target).trans h)
  obtain ⟨k,hk⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp t
  rw [zsmul_eq_mul,mul_one] at hk
  exact ⟨b,k,c.liftPath_zero ..,hk.symm,congrFun l⟩

theorem selectedV7131Shift (γ : Path z₀ z₀) (b : C(I,ℝ)) (k : ℤ)
    (s : b 0 = 0) (t : b 1 = (k : ℝ)) (l : ∀ u, π₃ (b u) = F (γ u)) (j : ℤ) :
    (c₂).monodromy (q₁ γ) (e₂ j) = e₂ (j+k) := by
  let v : C(I,ℝ) := ⟨fun u => b u + j,b.continuous.add continuous_const⟩
  have a (u : I) : π₃ (v u) = F (γ u) := by
    change π₃ (b u + j) = _
    rw [AddCircle.coe_add,selectedV7131Zero,add_zero,l]
  let w := selectedV7131Graph F π₃ γ v a
  have i : w 0 = (e₂ j).val := by
    refine Subtype.ext (Prod.ext γ.source ?_)
    change b 0 + (j : ℝ) = (j : ℝ)
    rw [s,zero_add]
  apply Subtype.ext
  refine (selectedV7131End c₂ γ w (fun _ => rfl) (e₂ j) i).trans ?_
  refine Subtype.ext (Prod.ext γ.target ?_)
  change b 1 + (j : ℝ) = ((j+k : ℤ) : ℝ)
  rw [t,Int.cast_add,add_comm]

theorem selectedV7131Travel (n : ℤ) :
    T₀ c₂ (a₀ n) = (c₂).monodromy (q₁ (w₀ n)) := by
  unfold selectedV7130Travel
  rewrite [selectedV7130Read,selectedV7128Class,inv_inv]
  rfl

theorem selectedV7131Degree :
    ∃! k : ℤ, ∀ j, T₀ c₂ (a₀ 1) (e₂ j) = e₂ (j+k) := by
  obtain ⟨b,k,s,t,l⟩ := selectedV7131LiftPhase F h (w₀ 1)
  have u (j : ℤ) : T₀ c₂ (a₀ 1) (e₂ j) = e₂ (j+k) := by
    rw [selectedV7131Travel]
    exact selectedV7131Shift F h _ b k s t l j
  exact ⟨k,u,fun _ v => add_left_cancel ((e₂).injective ((v 0).symm.trans (u 0)))⟩

variable {k : ℤ} (b : C(I,ℝ)) (s : b 0 = 0) (t : b 1 = (k : ℝ))
    (l : ∀ u, π₃ (b u) = F (w₀ 1 u))

include s t l in
theorem selectedV7131Power (n j : ℤ) : T₀ c₂ (a₀ n) (e₂ j) = e₂ (j+n*k) := by
  have step (i : ℤ) : T₀ c₂ (a₀ 1) (e₂ i) = e₂ (i+k) := by
    rw [selectedV7131Travel]
    exact selectedV7131Shift F h _ b k s t l i
  induction n using Int.induction_on with
  | zero => rw [map_zero,selectedV7130Stationary,zero_mul,add_zero]
  | succ n ih =>
    rw [map_add,selectedV7130Move,ih,step,add_mul,one_mul,add_assoc]
  | pred n ih =>
    apply ((c₂).monodromy_bijective (FundamentalGroup.toPath (s₀ (a₀ 1).toMul)⁻¹)).injective
    change T₀ c₂ (a₀ 1) (T₀ c₂ (a₀ (-(n : ℤ)-1)) (e₂ j)) =
      T₀ c₂ (a₀ 1) (e₂ (j+(-(n : ℤ)-1)*k))
    rw [← selectedV7130Move,← map_add,sub_add_cancel,ih,step,sub_mul,one_mul,
      add_assoc,sub_add_cancel]

include h s t l in
theorem selectedV7131Infinite (hk : k ≠ 0) : selectedV7130Period = 0 := by
  apply selectedV7130Kernel.mp
  intro n m e
  have q := selectedV7131Power F h b s t l n 0
  rw [e,selectedV7131Power F h b s t l] at q
  exact (mul_right_cancel₀ hk (add_left_cancel ((e₂).injective q))).symm

include h s t l in
theorem selectedV7131Relative (hk : k ≠ 0) (n m : ℤ) :
    (w₀ n).Homotopic (w₀ m) ↔ Nonempty (SSet.PtSimplex.RelStruct
      (selectedV7124Sphere n) (selectedV7124Sphere m) 2) := by
  rw [selectedV7130RelPeriod,selectedV7131Infinite F h b s t l hk,Nat.cast_zero,
    Int.emod_zero,Int.emod_zero,selectedV7124Rel]

variable (t₁ : b 1 = 1)

include s t₁ l in
theorem selectedV7131Unit (j : ℤ) : T₀ c₂ (a₀ 1) (e₂ j) = e₂ (j+1) := by
  rw [selectedV7131Travel]
  exact selectedV7131Shift F h _ b 1 s (by rw [t₁,Int.cast_one]) l j

include s t₁ l in
theorem selectedV7131Approx (u : SelectedV7131Null (e₂ 0).val) (γ : Path z₀ z₀) :
    SelectedV7130Local w₀ γ := by
  have rep (δ : Path z₀ z₀) : ∃ n, δ.Homotopic (w₀ n) := by
    obtain ⟨n,hn⟩ := (e₂).surjective ((c₂).monodromy (q₁ δ) (e₂ 0))
    refine ⟨n,selectedV7131Compare c₂ (e₂ 0) u δ (w₀ n) ?_⟩
    rw [← selectedV7131Travel,selectedV7130Translate c₂ e₂ (selectedV7131Unit F h b s l t₁),
      zero_add,hn]
  exact selectedV7131Local w₀ (rep _) γ (rep γ)

include s t₁ l in
theorem selectedV7131Comparison (one : SelectedV7131Null (r₁).val)
    (two : SelectedV7131Null (e₂ 0).val) :
    Function.Bijective p₀ ∧ Function.Bijective a₀ ∧
      Function.RightInverse (selectedV7130Winding c₂ e₂) a₀ :=
  selectedV7130Comparison c₂ e₂ (selectedV7131Unit F h b s l t₁)
    (selectedV7131Paths one) (selectedV7131Approx F h b s l t₁ two)

end Phase

#print axioms selectedV7131Proj
#print axioms selectedV7131Even
#print axioms selectedV7131Pull
#print axioms selectedV7131Graph
#print axioms selectedV7131End
#print axioms SelectedV7131Null
#print axioms selectedV7131Compare
#print axioms selectedV7131Return
#print axioms selectedV7131Local
#print axioms selectedV7131Real
#print axioms selectedV7131Double
#print axioms selectedV7131Cover
#print axioms selectedV7131Lift
#print axioms selectedV7131Origin
#print axioms selectedV7131Sheet
#print axioms selectedV7131Point
#print axioms selectedV7131Sheets
#print axioms selectedV7131Parity
#print axioms selectedV7131Paths
#print axioms selectedV7131Criterion
#print axioms selectedV7131IntegerCover
#print axioms selectedV7131Zero
#print axioms selectedV7131Index
#print axioms selectedV7131Fiber
#print axioms selectedV7131Labels
#print axioms selectedV7131LiftPhase
#print axioms selectedV7131Shift
#print axioms selectedV7131Travel
#print axioms selectedV7131Degree
#print axioms selectedV7131Power
#print axioms selectedV7131Infinite
#print axioms selectedV7131Relative
#print axioms selectedV7131Unit
#print axioms selectedV7131Approx
#print axioms selectedV7131Comparison
end
end KUOS.Architecture.QiC60KanV7131
