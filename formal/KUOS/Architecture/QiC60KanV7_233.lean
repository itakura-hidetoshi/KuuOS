import KUOS.Architecture.QiC60KanV7_232

/-! Integral comparison, transport and twisted evaluation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7230 KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7232 CategoryTheory
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 4800000
noncomputable section

variable {X Y : TopCat.{0}}

def Closed233 (w : Sim231 X 2 → ℤ) : Prop :=
  ∀ t : Sim231 X 3, w (face231 t 0) + w (face231 t 2) =
    w (face231 t 3) + w (face231 t 1)

theorem selectedV7233Closed (w : Sim231 X 2 → ℤ) :
    Closed233 w ↔ (extend231 w).comp (dThree231 X) = 0 := by
  constructor
  · intro h
    apply selectedV7231Ext
    intro t
    simp only [AddMonoidHom.comp_apply,dThree231,selectedV7231Basis,map_sub,map_add,
      AddMonoidHom.zero_apply]
    exact sub_eq_zero.mpr (h t)
  intro h t
  have e := DFunLike.congr_fun h (basis231 t)
  simp only [AddMonoidHom.comp_apply,dThree231,selectedV7231Basis,map_sub,map_add,
    AddMonoidHom.zero_apply] at e
  exact sub_eq_zero.mp e

def pair233 (w : Sim231 X 2 → ℤ) (h : Closed233 w) : H231 X →+ ℤ :=
  QuotientAddGroup.lift (B231 X) ((extend231 w).comp (Z231 X).subtype) (by
    intro c hc
    obtain ⟨u,hu⟩ := hc
    change dThree231 X u = c.val at hu
    change extend231 w c.val = 0
    rw [← hu]
    exact DFunLike.congr_fun ((selectedV7233Closed w).mp h) u)

def eval233 (w : Sim231 X 2 → ℤ) (h : Closed233 w) : functor231.obj X →+ ℤ :=
  (pair233 w h).comp (comparison231 X).symm.toAddMonoidHom

theorem selectedV7233Cycle (w : Sim231 X 2 → ℤ) (h : Closed233 w) (c : Z231 X) :
    eval233 w h (comparison231 X (QuotientAddGroup.mk c)) = extend231 w c.val := by
  change pair233 w h ((comparison231 X).symm (comparison231 X _)) = _
  rw [AddEquiv.symm_apply_apply]
  rfl

theorem selectedV7233Sphere (w : Sim231 X 2 → ℤ) (h : Closed233 w)
    (o : X) (s : Red231 o) :
    eval233 w h (comparison231 X (sphere231 o s)) = w s.val - w (zeroRed231 o).val := by
  rw [sphere231, selectedV7233Cycle]
  change extend231 w (basis231 s.val - basis231 (zeroRed231 o).val) = _
  rw [map_sub,selectedV7231Basis,selectedV7231Basis]

section Connected
variable [SimplyConnectedSpace X]

theorem selectedV7233Cell (o : X) (s : Red231 o) :
    hurewicz232 o (degree232 s) = comparison231 X (sphere231 o s) :=
  congrArg (comparison231 X) (selectedV7232Forward s)

theorem selectedV7233Evaluate (w : Sim231 X 2 → ℤ) (h : Closed233 w)
    (o : X) (s : Red231 o) :
    eval233 w h (hurewicz232 o (degree232 s)) = w s.val - w (zeroRed231 o).val := by
  rw [selectedV7233Cell,selectedV7233Sphere]

omit [SimplyConnectedSpace X] in
theorem selectedV7233Exact (w : Sim231 X 2 → ℤ) (h : Closed233 w)
    (b : Ch231 X 1 →+ ℤ) (e : extend231 w = b.comp (dTwo231 X)) :
    eval233 w h = 0 := by
  apply AddMonoidHom.ext
  intro x
  obtain ⟨u,rfl⟩ := (comparison231 X).surjective x
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (B231 X) u
  change eval233 w h (comparison231 X (QuotientAddGroup.mk z)) = 0
  rw [selectedV7233Cycle,e,AddMonoidHom.comp_apply,show dTwo231 X z.val = 0 from z.property,map_zero]

def move233 (o p : X) : Pi232 o ≃+ Pi232 p :=
  (hurewicz232 o).trans (hurewicz232 p).symm

theorem selectedV7233Move (o p : X) (u : Pi232 o) :
    hurewicz232 p (move233 o p u) = hurewicz232 o u :=
  (hurewicz232 p).apply_symm_apply _

theorem selectedV7233Compose (o p q : X) (u : Pi232 o) :
    move233 p q (move233 o p u) = move233 o q u := by
  apply (hurewicz232 q).injective
  rw [selectedV7233Move,selectedV7233Move,selectedV7233Move]

def act233 (f : X ⟶ X) (o : X) (u : Pi232 o) : Pi232 o :=
  move233 (f o) o (onPi232 f o u)

theorem selectedV7233Equivariant (f : X ⟶ X) (o : X) (u : Pi232 o) :
    hurewicz232 o (act233 f o u) = functor231.map f (hurewicz232 o u) := by
  rw [act233,selectedV7233Move,selectedV7232Natural]

theorem selectedV7233Action (f g : X ⟶ X) (o : X) (u : Pi232 o) :
    act233 (f ≫ g) o u = act233 g o (act233 f o u) := by
  apply (hurewicz232 o).injective
  simp only [selectedV7233Equivariant,Functor.map_comp,ModuleCat.comp_apply]

theorem selectedV7233Identity (o : X) (u : Pi232 o) :
    act233 (𝟙 X) o u = u := by
  apply (hurewicz232 o).injective
  rw [selectedV7233Equivariant,Functor.map_id]
  rfl

theorem selectedV7233Square (f : X ⟶ X) (e : f ≫ f = 𝟙 X) (o : X) (u : Pi232 o) :
    act233 f o (act233 f o u) = u := by
  rw [← selectedV7233Action,e,selectedV7233Identity]

theorem selectedV7233Twist (f : X ⟶ X) (o : X) (k : ℤ) (a : functor231.obj X →+ ℤ) :
    (∀ x, a (functor231.map f x) = k * a x) ↔
    ∀ u, a (hurewicz232 o (act233 f o u)) = k * a (hurewicz232 o u) := by
  simp only [selectedV7233Equivariant]
  constructor
  · exact fun h u => h _
  intro h x
  obtain ⟨u,rfl⟩ := (hurewicz232 o).surjective x
  exact h u

theorem selectedV7233ThirdGate (o : X) :
    Subsingleton (Pi232 o) ↔ Subsingleton (functor231.obj X) := by
  constructor
  · intro h
    exact (hurewicz232 o).symm.injective.subsingleton
  intro h
  exact (hurewicz232 o).injective.subsingleton

end Connected

local instance : SimplyConnectedSpace target231 := selectedV7230Simply
abbrev P233 := Pi232 (X := target231) base230
def new233 : P233 ≃+ functor231.obj target231 := hurewicz232 (X := target231) base230
def coord233 : P233 ≃+ ℤ := hurewicz230.trans degree230
def gen233 : P233 := coord233.symm 1

theorem selectedV7233Span (u : P233) : coord233 u • gen233 = u := by
  apply coord233.injective
  rw [map_zsmul,gen233,AddEquiv.apply_symm_apply,zsmul_eq_mul,mul_one]

theorem selectedV7233Unit (a : ℤ ≃+ ℤ) : a 1 = 1 ∨ a 1 = -1 := by
  have e : a 1 * a.symm 1 = 1 := by
    rw [mul_comm,← zsmul_eq_mul,← map_zsmul,zsmul_eq_mul,mul_one,AddEquiv.apply_symm_apply]
  exact Int.isUnit_iff.mp (isUnit_of_mul_eq_one _ _ e)

theorem selectedV7233Sign (a : P233 ≃+ functor231.obj target231) :
    (∀ u, a u = hurewicz231 u) ∨ (∀ u, a u = -hurewicz231 u) := by
  let b := (coord233.symm.trans a).trans (hurewicz231.symm.trans coord233)
  have e : hurewicz231 (coord233.symm (b 1)) = a gen233 := by
    change hurewicz231 (coord233.symm (coord233 (hurewicz231.symm (a gen233)))) = _
    rw [AddEquiv.symm_apply_apply,AddEquiv.apply_symm_apply]
  rcases selectedV7233Unit b with h|h
  · left
    rw [h] at e
    intro u
    rw [← selectedV7233Span u,map_zsmul,map_zsmul,← e]
  right
  rw [h,map_neg,map_neg] at e
  intro u
  rw [← selectedV7233Span u,map_zsmul,map_zsmul,← e,smul_neg]

theorem selectedV7233Criterion :
    new233 = hurewicz231 ↔ new233 gen233 = hurewicz231 gen233 := by
  constructor
  · intro e
    rw [e]
  intro e
  apply AddEquiv.ext
  intro u
  rw [← selectedV7233Span u,map_zsmul,map_zsmul,e]

theorem selectedV7233BoundaryTest (s : Red231 (X := target231) base230)
    (hs : degree232 s = gen233) (z : Z231 target231)
    (hz : hurewicz231 gen233 = comparison231 target231 (QuotientAddGroup.mk z)) :
    new233 = hurewicz231 ↔ cell231 (X := target231) base230 s - z ∈ B231 target231 := by
  have e : new233 gen233 = comparison231 target231 (sphere231 (X := target231) base230 s) := by
    rw [← hs]
    exact selectedV7233Cell _ _
  rw [selectedV7233Criterion,e,hz,(comparison231 target231).injective.eq_iff,sphere231]
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]

theorem selectedV7233HigherObstruction : ¬ Subsingleton (functor231.obj target231) := by
  intro h
  haveI : Subsingleton P233 := (selectedV7233ThirdGate (X := target231) base230).mpr h
  have e := congrArg coord233 (Subsingleton.elim gen233 0)
  rw [gen233,AddEquiv.apply_symm_apply,map_zero] at e
  exact one_ne_zero e

#print axioms selectedV7233Closed
#print axioms selectedV7233Cycle
#print axioms selectedV7233Sphere
#print axioms selectedV7233Cell
#print axioms selectedV7233Evaluate
#print axioms selectedV7233Exact
#print axioms selectedV7233Move
#print axioms selectedV7233Compose
#print axioms selectedV7233Equivariant
#print axioms selectedV7233Action
#print axioms selectedV7233Identity
#print axioms selectedV7233Square
#print axioms selectedV7233Twist
#print axioms selectedV7233ThirdGate
#print axioms selectedV7233Span
#print axioms selectedV7233Unit
#print axioms selectedV7233Sign
#print axioms selectedV7233Criterion
#print axioms selectedV7233BoundaryTest
#print axioms selectedV7233HigherObstruction
end
end KUOS.Architecture.QiC60KanV7233
