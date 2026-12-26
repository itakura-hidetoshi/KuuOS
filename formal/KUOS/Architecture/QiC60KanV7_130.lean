import KUOS.Architecture.QiC60KanV7_129
import Mathlib.Topology.Subpath
import Mathlib.GroupTheory.OrderOfElement

/-! Local replacement of subpaths relative to their endpoints. The same
argument applies to the realization and its based loop space. Integer
monodromy needs only the action of the unit generator on the sheets.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7130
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

local notation "Q₀" => selectedV7128Class

section Approximation
variable {Z : Type} [TopologicalSpace Z] {z : Z}

theorem selectedV7130Eq (p q : Path z z) : Q₀ p = Q₀ q ↔ p.Homotopic q := by
  unfold selectedV7128Class
  rw [inv_inj]
  exact Path.Homotopic.Quotient.eq

theorem selectedV7130Onto : Function.Surjective (fun p : Path z z => Q₀ p) := by
  intro y
  obtain ⟨p,h⟩ := Path.Homotopic.Quotient.mk_surjective (FundamentalGroup.toPath y⁻¹)
  refine ⟨p,?_⟩
  have e : FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p) = y⁻¹ := h
  exact (congrArg Inv.inv e).trans (inv_inv y)

theorem selectedV7130Product (p q : Path z z) : Q₀ (p.trans q) = Q₀ p * Q₀ q := by
  unfold selectedV7128Class
  rw [← mul_inv_rev]
  rfl

def SelectedV7130Local {A : Type} (g : A → Path z z) (γ : Path z z) : Prop :=
  ∃ (a : ∀ t : I, Path z (γ t)) (U : I → Set I),
    (a 0).cast rfl γ.source.symm = Path.refl z ∧
    (a 1).cast rfl γ.target.symm = Path.refl z ∧
    (∀ t, IsOpen (U t)) ∧ (∀ t, t ∈ U t) ∧
    ∀ t u v, u ≤ v → Set.Icc u v ⊆ U t →
      ∃ b, ((a u).trans (γ.subpath u v)).Homotopic ((g b).trans (a v))

def selectedV7130Prefix (γ : Path z z) (t : I) : Path z (γ t) :=
  (γ.subpath 0 t).cast γ.source.symm rfl

local notation "P₀" => selectedV7130Prefix

theorem selectedV7130Step (γ : Path z z) (u v : I) :
    ((P₀ γ u).trans (γ.subpath u v)).Homotopic (P₀ γ v) :=
  (Path.Homotopic.pathCast (show ((γ.subpath 0 u).trans (γ.subpath u v)).Homotopic
    (γ.subpath 0 v) from ⟨Path.Homotopy.subpathTransSubpath γ 0 u v⟩) γ.source.symm rfl)

theorem selectedV7130Approx {A : Type} (g : A → Path z z)
    (unit : ∃ b, (Path.refl z).Homotopic (g b))
    (comp : ∀ b c, ∃ d, ((g b).trans (g c)).Homotopic (g d))
    (γ : Path z z) (h : SelectedV7130Local g γ) :
    ∃ b, γ.Homotopic (g b) := by
  obtain ⟨a,U,h₀,h₁,o,m,r⟩ := h
  obtain ⟨t,s,mono,⟨n,en⟩,sub⟩ := exists_monotone_Icc_subset_open_cover_unitInterval o
    (fun u _ => Set.mem_iUnion.mpr ⟨u,m u⟩)
  have fold (k : ℕ) : ∃ b, (P₀ γ (t k)).Homotopic ((g b).trans (a (t k))) := by
    induction k with
    | zero =>
      rw [s]
      obtain ⟨b,hb⟩ := unit
      refine ⟨b,?_⟩
      have q : ((P₀ γ 0).cast rfl γ.source.symm) = Path.refl z := by
        unfold selectedV7130Prefix
        rw [Path.subpath_self]
        exact Path.ext (funext fun _ => γ.source)
      have w := hb.trans (Path.Homotopic.trans_refl (g b)).symm
      have j : ((P₀ γ 0).cast rfl γ.source.symm).Homotopic
          ((g b).trans ((a 0).cast rfl γ.source.symm)) := by
        rw [q,h₀]
        exact w
      exact j.pathCast rfl γ.source
    | succ k ih =>
      obtain ⟨b,hb⟩ := ih
      obtain ⟨i,hi⟩ := sub k
      obtain ⟨c,hc⟩ := r i _ _ (mono (Nat.le_succ k)) hi
      obtain ⟨d,hd⟩ := comp b c
      refine ⟨d,?_⟩
      exact (selectedV7130Step γ (t k) (t (k+1))).symm.trans
        ((hb.hcomp (Path.Homotopic.refl _)).trans
          ((Path.Homotopic.trans_assoc _ _ _).trans
            (((Path.Homotopic.refl _).hcomp hc).trans
              ((Path.Homotopic.trans_assoc _ _ _).symm.trans
                (hd.hcomp (Path.Homotopic.refl _))))))
  obtain ⟨b,w⟩ := fold n
  rw [en n le_rfl] at w
  have e : (P₀ γ 1).cast rfl γ.target.symm = γ := by
    unfold selectedV7130Prefix
    rw [Path.subpath_zero_one]
    rfl
  have j := w.pathCast rfl γ.target.symm
  change ((P₀ γ 1).cast rfl γ.target.symm).Homotopic
    ((g b).trans ((a 1).cast rfl γ.target.symm)) at j
  rw [e,h₁] at j
  exact ⟨b,j.trans (Path.Homotopic.trans_refl _)⟩

end Approximation

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "p₀" => selectedV7128Parity
local notation "e₀" => HomotopyGroup.pi1MulEquivFundamentalGroup

theorem selectedV7130Edge (b : Bool) : e₀ (p₀ b) = Q₀ (g₀ b) :=
  MulEquiv.apply_symm_apply _ _

theorem selectedV7130Path (γ : Path o₀ o₀) (h : SelectedV7130Local g₀ γ) :
    ∃! b, γ.Homotopic (g₀ b) := by
  have u : p₀ false = 1 := by
    have e : p₀ false = p₀ false * p₀ false := selectedV7128Xor false false
    exact (mul_left_cancel ((mul_one _).trans e)).symm
  obtain ⟨b,hb⟩ := selectedV7130Approx g₀ ⟨false,by
    rw [← selectedV7130Eq,← selectedV7130Edge,u,map_one]
    change (1 : FundamentalGroup X₀ o₀)⁻¹ = 1
    exact inv_one⟩ (fun i j => ⟨xor i j,by
      rw [← selectedV7130Eq,selectedV7130Product,← selectedV7130Edge,← selectedV7130Edge,
        ← selectedV7130Edge,selectedV7128Xor,map_mul]⟩) γ h
  refine ⟨b,hb,fun c hc => selectedV7129Injective ?_⟩
  apply HomotopyGroup.pi1MulEquivFundamentalGroup.injective
  rw [selectedV7130Edge,selectedV7130Edge,selectedV7130Eq]
  exact hc.symm.trans hb

theorem selectedV7130Span (h : ∀ γ : Path o₀ o₀, SelectedV7130Local g₀ γ) :
    Function.Surjective p₀ := by
  intro y
  obtain ⟨γ,e⟩ := selectedV7130Onto (e₀ y)
  obtain ⟨b,hb,_⟩ := selectedV7130Path γ (h γ)
  refine ⟨b,HomotopyGroup.pi1MulEquivFundamentalGroup.injective ?_⟩
  rw [selectedV7130Edge,← e,selectedV7130Eq]
  exact hb.symm

local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)

def selectedV7130Sphere (n : ℤ) : Path z₀ z₀ :=
  selectedV7128Double (selectedV7124Unit (selectedV7124Sphere n))

local notation "w₀" => selectedV7130Sphere

theorem selectedV7130Read (n : ℤ) : s₀ (a₀ n).toMul = Q₀ (w₀ n) := by
  rw [selectedV7128IntegerValue]
  exact (s₀).apply_symm_apply (Q₀ (w₀ n))

theorem selectedV7130Glue (n m : ℤ) : ((w₀ n).trans (w₀ m)).Homotopic (w₀ (n+m)) := by
  rw [← selectedV7130Eq,selectedV7130Product,← selectedV7130Read,← selectedV7130Read,
    ← selectedV7130Read,map_add,toMul_add,map_mul]

theorem selectedV7130SphereSpan (h : ∀ γ : Path z₀ z₀, SelectedV7130Local w₀ γ) :
    Function.Surjective a₀ := by
  intro y
  obtain ⟨γ,e⟩ := selectedV7130Onto (s₀ y.toMul)
  obtain ⟨n,r⟩ := selectedV7130Approx w₀ ⟨0,by
    rw [← selectedV7130Eq,← selectedV7130Read,map_zero,toMul_zero,map_one]
    change (1 : FundamentalGroup L₀ z₀)⁻¹ = 1
    exact inv_one⟩ (fun i j => ⟨i+j,selectedV7130Glue i j⟩) γ (h γ)
  refine ⟨n,?_⟩
  change (a₀ n).toMul = y.toMul
  apply (s₀).injective
  rw [selectedV7130Read,← e,selectedV7130Eq]
  exact r.symm

def selectedV7130Period : ℕ := addOrderOf (a₀ 1)

theorem selectedV7130Multiple (n : ℤ) : a₀ n = n • a₀ 1 := by
  simpa only [zsmul_eq_mul,mul_one] using (map_zsmul a₀ (1 : ℤ) n)

theorem selectedV7130Residue (n m : ℤ) :
    a₀ n = a₀ m ↔ n % (selectedV7130Period : ℤ) = m % (selectedV7130Period : ℤ) := by
  rw [selectedV7130Multiple n,selectedV7130Multiple m]
  exact zsmul_eq_zsmul_iff_modEq

theorem selectedV7130RelPeriod (n m : ℤ) :
    (w₀ n).Homotopic (w₀ m) ↔ n % (selectedV7130Period : ℤ) = m % (selectedV7130Period : ℤ) := by
  rw [← selectedV7130Eq,← selectedV7130Read,← selectedV7130Read,← selectedV7130Residue]
  exact (s₀).injective.eq_iff

theorem selectedV7130Kernel : Function.Injective a₀ ↔ selectedV7130Period = 0 := by
  constructor
  · intro h
    have u : a₀ (selectedV7130Period : ℤ) = a₀ 0 := (selectedV7130Residue _ _).mpr
      ((Int.emod_self _).trans (Int.zero_emod _).symm)
    exact_mod_cast h u
  · intro h n m e
    have k := (selectedV7130Residue n m).mp e
    simpa only [h,Nat.cast_zero,Int.emod_zero] using k

section Winding
variable {E : Type} [TopologicalSpace E] {p : E → L₀} (c : IsCoveringMap p)
    (e : ℤ ≃ ↥(p ⁻¹' {z₀}))

def selectedV7130Travel (y : G₀) : ↥(p ⁻¹' {z₀}) → ↥(p ⁻¹' {z₀}) :=
  c.monodromy (FundamentalGroup.toPath (s₀ y.toMul)⁻¹)

local notation "T₀" => selectedV7130Travel

theorem selectedV7130Move (y v : G₀) (x : ↥(p ⁻¹' {z₀})) :
    T₀ c (y+v) x = T₀ c v (T₀ c y x) := by
  unfold selectedV7130Travel
  rw [toMul_add,map_mul,mul_inv_rev]
  exact c.monodromy_trans_apply (FundamentalGroup.toPath (s₀ y.toMul)⁻¹)
    (FundamentalGroup.toPath (s₀ v.toMul)⁻¹) x

theorem selectedV7130Stationary (x : ↥(p ⁻¹' {z₀})) : T₀ c 0 x = x := by
  unfold selectedV7130Travel
  rw [toMul_zero,map_one,inv_one]
  exact congrFun (c.monodromy_refl (x := z₀)) x

def selectedV7130Winding (y : G₀) : ℤ := e.symm (T₀ c y (e 0))

variable (step : ∀ j, T₀ c (a₀ 1) (e j) = e (j+1))

include step in
theorem selectedV7130Translate (n j : ℤ) : T₀ c (a₀ n) (e j) = e (j+n) := by
  induction n using Int.induction_on with
  | zero => rw [map_zero,selectedV7130Stationary,add_zero]
  | succ n ih =>
    rw [map_add,selectedV7130Move,ih,step,add_assoc]
  | pred n ih =>
    apply (c.monodromy_bijective (FundamentalGroup.toPath (s₀ (a₀ 1).toMul)⁻¹)).injective
    change T₀ c (a₀ 1) (T₀ c (a₀ (-(n : ℤ)-1)) (e j)) = T₀ c (a₀ 1) (e (j+(-(n : ℤ)-1)))
    rw [← selectedV7130Move,← map_add,sub_add_cancel,ih,step]
    congr 1
    omega

include step in
theorem selectedV7130Detect (n : ℤ) : selectedV7130Winding c e (a₀ n) = n := by
  rw [selectedV7130Winding,selectedV7130Translate c e step,zero_add,Equiv.symm_apply_apply]

include step in
theorem selectedV7130Relative (n m : ℤ) :
    (w₀ n).Homotopic (w₀ m) ↔ n = m := by
  constructor
  · intro h
    rw [← selectedV7130Eq,← selectedV7130Read,← selectedV7130Read] at h
    have a : a₀ n = a₀ m := (s₀).injective h
    exact (selectedV7130Detect c e step n).symm.trans
      ((congrArg (selectedV7130Winding c e) a).trans (selectedV7130Detect c e step m))
  · rintro rfl
    exact Path.Homotopic.refl _

include step in
theorem selectedV7130Boundary (n m : ℤ) :
    (w₀ n).Homotopic (w₀ m) ↔ Nonempty (SSet.PtSimplex.RelStruct
      (selectedV7124Sphere n) (selectedV7124Sphere m) 2) := by
  rw [selectedV7130Relative c e step,selectedV7124Rel]

include step in
theorem selectedV7130Comparison
    (one : ∀ γ : Path o₀ o₀, SelectedV7130Local g₀ γ)
    (two : ∀ γ : Path z₀ z₀, SelectedV7130Local w₀ γ) :
    Function.Bijective p₀ ∧ Function.Bijective a₀ ∧
      Function.RightInverse (selectedV7130Winding c e) a₀ := by
  have h : Function.LeftInverse (selectedV7130Winding c e) a₀ := selectedV7130Detect c e step
  have s := selectedV7130SphereSpan two
  exact ⟨⟨selectedV7129Injective,selectedV7130Span one⟩,⟨h.injective,s⟩,
    fun y => by obtain ⟨n,rfl⟩ := s y; rw [h n]⟩

end Winding

#print axioms selectedV7130Eq
#print axioms selectedV7130Onto
#print axioms selectedV7130Product
#print axioms SelectedV7130Local
#print axioms selectedV7130Prefix
#print axioms selectedV7130Step
#print axioms selectedV7130Approx
#print axioms selectedV7130Edge
#print axioms selectedV7130Path
#print axioms selectedV7130Span
#print axioms selectedV7130Sphere
#print axioms selectedV7130Read
#print axioms selectedV7130Glue
#print axioms selectedV7130SphereSpan
#print axioms selectedV7130Period
#print axioms selectedV7130Multiple
#print axioms selectedV7130Residue
#print axioms selectedV7130RelPeriod
#print axioms selectedV7130Kernel
#print axioms selectedV7130Travel
#print axioms selectedV7130Move
#print axioms selectedV7130Stationary
#print axioms selectedV7130Winding
#print axioms selectedV7130Translate
#print axioms selectedV7130Detect
#print axioms selectedV7130Relative
#print axioms selectedV7130Boundary
#print axioms selectedV7130Comparison
end
end KUOS.Architecture.QiC60KanV7130
