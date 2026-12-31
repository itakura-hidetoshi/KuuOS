import KUOS.Architecture.QiC60KanV7_235

/-! Naturality, integral evaluation, kernel witnesses and higher relations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235 KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233 KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231 KUOS.Architecture.QiC60KanV7230
open CategoryTheory CategoryTheory.Limits AlgebraicTopology HomologicalComplex
open Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 1200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}

theorem selectedV7236Class (c : Z235 X) :
    (out235 X).hom (comparison235 X (QuotientAddGroup.mk c)) =
      class235 X c := by
  have e (B : AddSubgroup (Z235 X)) (h : (class235 X).ker = B) :
      quotient235 X B h (QuotientAddGroup.mk c) = class235 X c := by
    subst B
    rfl
  exact (ModuleCat.hom_inv_apply (out235 X) _).trans
    (e _ (selectedV7235BoundaryKernel X))

def push235 (f : X ⟶ Y) (s : Red235 o) : Red235 (f o) :=
  ⟨f.hom.comp s.val,fun i => ContinuousMap.ext fun p => congrArg f (DFunLike.congr_fun (s.property i) p)⟩

def cyc235 (X : TopCat.{0}) : (short235 X).moduleCatLeftHomologyData.K ⟶ (K231 X).cycles 3 :=
  (short235 X).moduleCatCyclesIso.inv ≫
    ((K231 X).cyclesIsoSc' 4 3 2 ((ComplexShape.down ℕ).prev_eq' (by rfl))
      ((ComplexShape.down ℕ).next_eq' (by rfl))).inv

theorem selectedV7236Inclusion (z : Z235 X) :
    (K231 X).iCycles 3 (cyc235 X (cycles235 X z)) = send231 X 3 z.val := by
  rw [← ModuleCat.comp_apply,cyc235,Category.assoc,cyclesIsoSc'_inv_iCycles]
  change ((short235 X).moduleCatCyclesIso.inv ≫ (short235 X).iCycles) _ = _
  rw [ShortComplex.moduleCatCyclesIso_inv_iCycles]
  rfl

theorem selectedV7236Projection (z : Z235 X) :
    (K231 X).homologyπ 3 (cyc235 X (cycles235 X z)) =
      comparison235 X (QuotientAddGroup.mk z) := by
  have a : cyc235 X ≫ (K231 X).homologyπ 3 =
      (short235 X).moduleCatLeftHomologyData.π ≫ (out235 X).inv := by
    unfold cyc235 out235
    rw [Category.assoc,← π_homologyIsoSc'_inv,Iso.trans_inv,← Category.assoc]
    change ((short235 X).moduleCatCyclesIso.inv ≫ (short235 X).homologyπ) ≫ _ = _
    rw [ShortComplex.moduleCatCyclesIso_inv_π,Category.assoc]
    rfl
  rw [← ModuleCat.comp_apply,a]
  change (out235 X).inv (class235 X z) = _
  exact (congrArg (fun v => (out235 X).inv v) (selectedV7236Class z).symm).trans
    (ModuleCat.inv_hom_apply (out235 X) _)

theorem selectedV7236NaturalCell (f : X ⟶ Y) (s : Red235 o) :
    functor235.map f (comparison235 X (sphere235 s)) =
      comparison235 Y (sphere235 (push235 f s)) := by
  let z := cell235 s
  let w := cell235 (push235 f s)
  have a : cyclesMap (chain232 f) 3 (cyc235 X (cycles235 X z)) = cyc235 Y (cycles235 Y w) := by
    apply (ModuleCat.mono_iff_injective ((K231 Y).iCycles 3)).mp inferInstance
    rw [← ModuleCat.comp_apply,cyclesMap_i,ModuleCat.comp_apply,
      selectedV7236Inclusion,selectedV7236Inclusion]
    dsimp only [z,w,cell235]
    rw [send231,send231,selectedV7231Basis,selectedV7231Basis,selectedV7232Map]
    rfl
  change homologyMap (chain232 f) 3 (comparison235 X (QuotientAddGroup.mk z)) =
    comparison235 Y (QuotientAddGroup.mk w)
  rw [← selectedV7236Projection,← ModuleCat.comp_apply,homologyπ_naturality,
    ModuleCat.comp_apply,a,selectedV7236Projection]

def post235 (f : X ⟶ Y) (p : GenLoop (Fin 3) X o) : GenLoop (Fin 3) Y (f o) :=
  ⟨f.hom.comp p.val,fun z hz => congrArg f (p.property z hz)⟩

def onPi235 (f : X ⟶ Y) (o : X) (u : Pi235 o) : Pi235 (f o) :=
  Additive.ofMul (Quotient.map (post235 (o := o) f)
    (fun _ _ h => ContinuousMap.HomotopicRel.comp_continuousMap h f.hom) u.toMul)

theorem selectedV7236Post (f : X ⟶ Y) (p : GenLoop (Fin 3) X o) :
    onPi235 f o (cls235 p) = cls235 (post235 f p) := rfl

theorem selectedV7236Commute (f : X ⟶ Y) (o : X) (u : Pi235 o) :
    functor235.map f (comparison235 X (hur235 o u)) =
      comparison235 Y (hur235 (f o) (onPi235 f o u)) := by
  obtain ⟨s,rfl⟩ := selectedV7235Surjective o u
  change functor235.map f (comparison235 X (forward235 o (degree235 s))) =
    comparison235 Y (forward235 (f o) (degree235 (push235 f s)))
  rw [selectedV7235Forward,selectedV7235Forward,selectedV7236NaturalCell]

theorem selectedV7236Natural (f : X ⟶ Y) [SimplyConnectedSpace X] [SimplyConnectedSpace Y]
    (o : X) [Subsingleton (Pi232 o)] [Subsingleton (Pi232 (f o))] (u : Pi235 o) :
    functor235.map f (hurewicz235 o u) = hurewicz235 (f o) (onPi235 f o u) :=
  selectedV7236Commute f o u


section Integral
local notation "T" => target231
local notation "d" => dTwo231 T

def localEval236 (w : Sim231 T 2 → ℤ) (h : Closed233 w) : TwH233 →+ ℤ :=
  (pair233 w h).comp tr234

theorem selectedV7236Lift (w : Sim231 T 2 → ℤ) (h : Closed233 w)
    (c : C233 2) (e : C233 1) (a : d c = norm235 1 e) :
    localEval236 w h (QuotientAddGroup.mk (cycle235 c e a)) =
      extend231 w c - extend231 w (swap233 2 c) := by
  change extend231 w (c - swap233 2 c) = _
  rw [map_sub]

theorem selectedV7236Flux : Closed233 (X := T) flux233 := by
  apply (selectedV7233Closed _).mpr
  apply DFunLike.ext
  intro c
  let z : Z231 T := ⟨dThree231 T c,by
    change d (dThree231 T c) = 0
    exact selectedV7231Complex c⟩
  have k : (QuotientAddGroup.mk z : H231 T) = 0 :=
    (QuotientAddGroup.eq_zero_iff _).mpr ⟨c,rfl⟩
  change eval235 z.val = 0
  rw [← selectedV7235Value,k,map_zero]

theorem selectedV7236Primitive :
    localEval236 flux233 selectedV7236Flux = twisted235.toAddMonoidHom := by
  apply DFunLike.ext
  intro x
  obtain ⟨c,e,h,rfl⟩ := selectedV7235Lift x
  exact (selectedV7235Value (back234 (cycle235 c e h))).symm

theorem selectedV7236Period (a : TwH233 →+ ℤ) (x : TwH233) :
    a x = twisted235 x * a (twisted235.symm 1) := by
  have k : twisted235 x • twisted235.symm 1 = x := by
    apply twisted235.injective
    rw [map_zsmul,AddEquiv.apply_symm_apply,zsmul_eq_mul,mul_one]
  exact (congrArg a k.symm).trans ((map_zsmul a _ _).trans (zsmul_eq_mul _ _))

theorem selectedV7236Pair (w : Sim231 T 2 → ℤ) (h : Closed233 w) (u : P233) :
    localEval236 w h (localHur233 u) = 2 * eval233 w h (new233 u) := by
  change pair233 w h (tr234 (local233 (iso232 (X := T) base230 u))) =
    2 * pair233 w h ((comparison231 T).symm (comparison231 T _))
  rw [selectedV7234Trace,map_add,AddEquiv.symm_apply_apply,two_mul]

theorem selectedV7236Even (x : TwH233) :
    x ∈ localHur233.range ↔ ∃ k : ℤ, twisted235 x = 2*k := by
  constructor
  · rintro ⟨u,rfl⟩
    refine ⟨number234 (iso232 (X := T) base230 u),?_⟩
    change number234 (tr234 (local233 _)) = _
    rw [selectedV7234Trace,map_add,two_mul]
  rintro ⟨k,h⟩
  refine ⟨(iso232 (X := T) base230).symm (number234.symm k),?_⟩
  apply twisted235.injective
  rw [h]
  change number234 (tr234 (local233 ((iso232 (X := T) base230) _))) = _
  rw [AddEquiv.apply_symm_apply,selectedV7234Trace,map_add,AddEquiv.apply_symm_apply,two_mul]

theorem selectedV7236Missing : twisted235.symm 1 ∉ localHur233.range := by
  rw [selectedV7236Even,AddEquiv.apply_symm_apply]
  omega

end Integral

theorem selectedV7236Kernel (s : Red235 o) :
    degree235 s ∈ (hur235 o).ker ↔ ∃ c : Ch231 X 4, dFour235 X c = basis231 s.val := by
  change forward235 o (degree235 s) = 0 ↔ _
  rw [selectedV7235Forward,sphere235,QuotientAddGroup.eq_zero_iff]
  rfl

theorem selectedV7236Detect (s t : Red235 o) :
    hur235 o (degree235 s) = hur235 o (degree235 t) ↔
      ∃ c : Ch231 X 4, dFour235 X c = basis231 s.val - basis231 t.val := by
  change forward235 o (degree235 s) = forward235 o (degree235 t) ↔ _
  rw [selectedV7235Forward,selectedV7235Forward,sphere235,sphere235,← sub_eq_zero,
    ← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  rfl

theorem selectedV7236Obstruction (o : X) :
    ¬ Function.Injective (hur235 o) ↔
      ∃ s : Red235 o, degree235 s ≠ 0 ∧ ∃ c : Ch231 X 4, dFour235 X c = basis231 s.val := by
  constructor
  · intro h
    by_contra b
    apply h
    intro u v e
    obtain ⟨s,a⟩ := selectedV7235Surjective o (u-v)
    by_contra k
    apply b
    refine ⟨s,by rw [a]; exact sub_ne_zero.mpr k,(selectedV7236Kernel s).mp ?_⟩
    rw [AddMonoidHom.mem_ker,a,map_sub,e,sub_self]
  rintro ⟨s,a,b⟩ h
  exact a (h (((selectedV7236Kernel s).mpr b : hur235 o (degree235 s) = 0).trans (map_zero _).symm))

#print axioms selectedV7236Class
#print axioms selectedV7236Inclusion
#print axioms selectedV7236Projection
#print axioms selectedV7236NaturalCell
#print axioms selectedV7236Post
#print axioms selectedV7236Commute
#print axioms selectedV7236Natural
#print axioms selectedV7236Lift
#print axioms selectedV7236Flux
#print axioms selectedV7236Primitive
#print axioms selectedV7236Period
#print axioms selectedV7236Pair
#print axioms selectedV7236Even
#print axioms selectedV7236Missing
#print axioms selectedV7236Kernel
#print axioms selectedV7236Detect
#print axioms selectedV7236Obstruction
end
end KUOS.Architecture.QiC60KanV7236
