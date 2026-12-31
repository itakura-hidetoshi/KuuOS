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
    rw [map_zsmul,AddEquiv.apply_symm_apply,zsmul_eq_mul,mul_one,Int.cast_id]
  exact (congrArg a k.symm).trans ((map_zsmul a _ _).trans (zsmul_eq_mul _ _))

local instance : SimplyConnectedSpace target231 := selectedV7230Simply

theorem selectedV7236Pair (w : Sim231 T 2 → ℤ) (h : Closed233 w) (u : P233) :
    localEval236 w h (localHur233 u) = 2 * eval233 w h (new233 u) := by
  change pair233 w h (tr234 (local233 (iso232 (X := T) base230 u))) =
    2 * pair233 w h ((comparison231 T).symm (comparison231 T _))
  rw [selectedV7234Trace,map_add,AddEquiv.symm_apply_apply,two_mul]
  rfl

theorem selectedV7236Even (x : TwH233) :
    x ∈ localHur233.range ↔ ∃ k : ℤ, twisted235 x = 2*k := by
  constructor
  · rintro ⟨u,rfl⟩
    refine ⟨number234 (iso232 (X := T) base230 u),?_⟩
    change number234 (tr234 (local233 (iso232 (X := T) base230 u))) = _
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

section Higher
variable {n : ℕ}

def boundary236 (X : TopCat.{0}) (n : ℕ) : Ch231 X (n+1) →+ Ch231 X n :=
  extend231 fun s => ∑ i : Fin (n+2), (-1:ℤ)^i.val • basis231 (face231 s i)

theorem selectedV7236Boundary (c : Ch231 X (n+1)) :
    (K231 X).d (n+1) n (send231 X (n+1) c) = send231 X n (boundary236 X n c) := by
  let ev : (ModuleCat.of ℤ ℤ ⟶ (K231 X).X n) →+ (K231 X).X n :=
    { toFun := fun f => f (1 : ℤ)
      map_zero' := rfl
      map_add' := fun _ _ => rfl }
  have e : ((K231 X).d (n+1) n).hom.toAddMonoidHom.comp (send231 X (n+1)) =
      (send231 X n).comp (boundary236 X n) := by
    apply selectedV7231Ext
    intro s
    have h := congrArg ev (selectedV7231Alternating s)
    rw [map_sum] at h
    simp only [map_zsmul] at h
    simp only [AddMonoidHom.comp_apply,boundary236,send231,selectedV7231Basis,map_sum,map_zsmul]
    exact h
  exact DFunLike.congr_fun e c

theorem selectedV7236Complex (c : Ch231 X (n+2)) :
    boundary236 X n (boundary236 X (n+1) c) = 0 := by
  apply (selectedV7231Left X n).injective
  rw [← selectedV7236Boundary,← selectedV7236Boundary,map_zero]
  exact ((K231 X).sc' (n+2) (n+1) n).moduleCat_zero_apply _

def delta236 (o : X) (s : Sim231 X n) : Ch231 X n :=
  basis231 s - basis231 (ContinuousMap.const _ o)

theorem selectedV7236Alternating (o : X) (s : Sim231 X (n+1)) :
    boundary236 X n (delta236 o s) =
      ∑ i : Fin (n+2), (-1:ℤ)^i.val • delta236 o (face231 s i) := by
  simp only [delta236,map_sub,boundary236,selectedV7231Basis,smul_sub,Finset.sum_sub_distrib]
  rfl

theorem selectedV7236Reduced (s : Sim231 X (n+1))
    (a : ∀ i, face231 s i = ContinuousMap.const _ o) :
    boundary236 X n (delta236 o s) = 0 := by
  rw [selectedV7236Alternating]
  exact Finset.sum_eq_zero fun i _ => by rw [a,delta236,sub_self,smul_zero]

abbrev Cy236 (X : TopCat.{0}) (n : ℕ) := (boundary236 X n).ker
abbrev Bd236 (X : TopCat.{0}) (n : ℕ) :=
  (boundary236 X (n+1)).range.comap (Cy236 X n).subtype
abbrev H236 (X : TopCat.{0}) (n : ℕ) := Cy236 X n ⧸ Bd236 X n

abbrev reduced236 (o : X) (n : ℕ) :=
  {s : Sim231 X (n+1) // ∀ i, face231 s i = ContinuousMap.const _ o}

def cell236 (s : reduced236 o n) : Cy236 X n :=
  ⟨delta236 o s.val,selectedV7236Reduced _ s.property⟩

def cl236 (s : reduced236 o n) : H236 X n := QuotientAddGroup.mk (cell236 s)

theorem selectedV7236Faces (s : Sim231 X (n+2)) (f : Fin (n+3) → reduced236 o n)
    (h : ∀ i, (f i).val = face231 s i) :
    ∑ i : Fin (n+3), (-1:ℤ)^i.val • cl236 (f i) = 0 := by
  let q := QuotientAddGroup.mk' (Bd236 X n)
  change ∑ i : Fin (n+3), (-1:ℤ)^i.val • q (cell236 (f i)) = 0
  simp only [← map_zsmul,← map_sum]
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨delta236 o s,?_⟩
  rw [selectedV7236Alternating,map_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [map_zsmul,← h]
  rfl

theorem selectedV7236Three (c : Ch231 X 3) : boundary236 X 2 c = dThree231 X c := by
  apply (selectedV7231Left X 2).injective
  rw [← selectedV7236Boundary,← selectedV7231Three]

theorem selectedV7236Four (c : Ch231 X 4) : boundary236 X 3 c = dFour235 X c := by
  apply (selectedV7231Left X 3).injective
  rw [← selectedV7236Boundary,← selectedV7235Boundary]

end Higher

section Whitehead
def weight236 (z : Box232) : ℝ :=
  (z 0).val * (1-(z 0).val) * ((z 1).val * (1-(z 1).val))

theorem selectedV7236Weight : Continuous weight236 := by
  unfold weight236
  fun_prop

theorem selectedV7236Nonneg (z : Box232) : 0 ≤ weight236 z :=
  mul_nonneg (mul_nonneg (z 0).property.1 (sub_nonneg.mpr (z 0).property.2))
    (mul_nonneg (z 1).property.1 (sub_nonneg.mpr (z 1).property.2))

theorem selectedV7236Edge (z : Box232) : weight236 z = 0 ↔ z ∈ Cube.boundary (Fin 2) := by
  simp only [weight236,mul_eq_zero,sub_eq_zero]
  constructor
  · rintro ((h|h)|(h|h))
    · exact ⟨0,Or.inl (Subtype.ext h)⟩
    · exact ⟨0,Or.inr (Subtype.ext h.symm)⟩
    · exact ⟨1,Or.inl (Subtype.ext h)⟩
    exact ⟨1,Or.inr (Subtype.ext h.symm)⟩
  rintro ⟨i,h⟩
  fin_cases i
  · left
    exact h.imp (fun e => congrArg Subtype.val e) (fun e => (congrArg Subtype.val e).symm)
  right
  exact h.imp (fun e => congrArg Subtype.val e) (fun e => (congrArg Subtype.val e).symm)

abbrev Shell236 := {z : Box232 × Box232 //
  z.1 ∈ Cube.boundary (Fin 2) ∨ z.2 ∈ Cube.boundary (Fin 2)}

def left236 (z : Shell236) := z.val.1
def right236 (z : Shell236) := z.val.2

variable (p q : GenLoop (Fin 2) X o)

def attach236 : C(Shell236,X) where
  toFun z := if weight236 (left236 z) ≤ weight236 (right236 z)
    then q (right236 z) else p (left236 z)
  continuous_toFun := by
    have l : Continuous left236 := continuous_fst.comp continuous_subtype_val
    have r : Continuous right236 := continuous_snd.comp continuous_subtype_val
    apply continuous_if_le (selectedV7236Weight.comp l) (selectedV7236Weight.comp r)
      (q.val.continuous.comp r).continuousOn (p.val.continuous.comp l).continuousOn
    intro z h
    change weight236 (left236 z) = weight236 (right236 z) at h
    have a : weight236 (left236 z) = 0 := by
      rcases z.property with e|e
      · exact (selectedV7236Edge _).mpr e
      exact h.trans ((selectedV7236Edge _).mpr e)
    exact (q.property _ ((selectedV7236Edge _).mp (h.symm.trans a))).trans
      (p.property _ ((selectedV7236Edge _).mp a)).symm

theorem selectedV7236Left (z : Shell236) (h : left236 z ∈ Cube.boundary (Fin 2)) :
    attach236 p q z = q (right236 z) := by
  exact if_pos (((selectedV7236Edge _).mpr h).le.trans (selectedV7236Nonneg _))

theorem selectedV7236Right (z : Shell236) (h : right236 z ∈ Cube.boundary (Fin 2)) :
    attach236 p q z = p (left236 z) := by
  by_cases a : weight236 (left236 z) ≤ weight236 (right236 z)
  · have e := (selectedV7236Edge _).mp (le_antisymm
      (a.trans ((selectedV7236Edge _).mpr h).le) (selectedV7236Nonneg _))
    exact (selectedV7236Left p q z e).trans ((q.property _ h).trans (p.property _ e).symm)
  exact if_neg a

def Opposite236 (s t : C(Box235,Shell236)) : Prop :=
  (∀ z, left236 (s z) ∈ Cube.boundary (Fin 2) ∧ left236 (t z) ∈ Cube.boundary (Fin 2) ∧
    right236 (s z) = right236 (t z)) ∨
  (∀ z, right236 (s z) ∈ Cube.boundary (Fin 2) ∧ right236 (t z) ∈ Cube.boundary (Fin 2) ∧
    left236 (s z) = left236 (t z))

theorem selectedV7236Opposite (s t : C(Box235,Shell236)) (h : Opposite236 s t) :
    (attach236 p q).comp s = (attach236 p q).comp t := by
  apply ContinuousMap.ext
  intro z
  change attach236 p q (s z) = attach236 p q (t z)
  rcases h with a|a
  · rw [selectedV7236Left _ _ _ (a z).1,selectedV7236Left _ _ _ (a z).2.1,(a z).2.2]
  rw [selectedV7236Right _ _ _ (a z).1,selectedV7236Right _ _ _ (a z).2.1,(a z).2.2]


def edge236 (b : Bool) (t u : I) := if b then box232 u t else box232 t u

theorem selectedV7236Wall (b : Bool) (t : I) (ht : t = 0 ∨ t = 1) (u : I) :
    edge236 b t u ∈ Cube.boundary (Fin 2) := by
  cases b
  · exact ⟨0,ht⟩
  exact ⟨1,ht⟩

def panel236 (a b : Bool) (t : I) (ht : t = 0 ∨ t = 1) : C(Box235,Shell236) where
  toFun z := if a then
    ⟨(box232 (z 0) (z 1),edge236 b t (z 2)),Or.inr (selectedV7236Wall b t ht _)⟩
    else ⟨(edge236 b t (z 0),box232 (z 1) (z 2)),Or.inl (selectedV7236Wall b t ht _)⟩
  continuous_toFun := by
    cases a <;> cases b <;> apply Continuous.subtype_mk <;> apply Continuous.prodMk <;>
      apply continuous_pi <;> intro i <;> fin_cases i <;>
      first | exact continuous_const | exact continuous_apply 0 | exact continuous_apply 1 | exact continuous_apply 2

theorem selectedV7236Panels (a b : Bool) :
    Opposite236 (panel236 a b 1 (.inr rfl)) (panel236 a b 0 (.inl rfl)) := by
  cases a
  · exact Or.inl fun z => ⟨selectedV7236Wall b 1 (.inr rfl) (z 0),
      selectedV7236Wall b 0 (.inl rfl) (z 0),rfl⟩
  exact Or.inr fun z => ⟨selectedV7236Wall b 1 (.inr rfl) (z 2),
    selectedV7236Wall b 0 (.inl rfl) (z 2),rfl⟩


def push236 (f : C(X,Y)) (n : ℕ) : Ch231 X n →+ Ch231 Y n :=
  extend231 fun s => basis231 (X := Y) (f.comp s)

theorem selectedV7236Push (f : C(X,Y)) (c : Ch231 X 4) :
    dFour235 Y (push236 f 4 c) = push236 f 3 (dFour235 X c) := by
  have e : (dFour235 Y).comp (push236 f 4) = (push236 f 3).comp (dFour235 X) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,push236,dFour235,selectedV7231Basis,map_sub,map_add]
    rfl
  exact DFunLike.congr_fun e c

local notation "Shell" => TopCat.of Shell236
local notation "Box" => TopCat.of Box235

def diff236 (u : Ch231 Box 3) (a b : Bool) : Ch231 Shell 3 :=
  push236 (X := Box) (Y := Shell) (panel236 a b 1 (.inr rfl)) 3 u -
    push236 (X := Box) (Y := Shell) (panel236 a b 0 (.inl rfl)) 3 u

def shell236 (u : Ch231 Box 3) : Ch231 Shell 3 :=
  diff236 u false false - diff236 u false true + diff236 u true false - diff236 u true true

def attachMap236 : Shell ⟶ X := TopCat.ofHom (attach236 p q)

theorem selectedV7236Shell (u : Ch231 Box 3) :
    push236 (X := Shell) (Y := X) (attach236 p q) 3 (shell236 u) = 0 := by
  let F := push236 (X := Shell) (Y := X) (attach236 p q) 3
  have h (a b : Bool) : F (diff236 u a b) = 0 := by
    have e : F.comp (push236 (X := Box) (Y := Shell) (panel236 a b 1 (.inr rfl)) 3) =
        F.comp (push236 (X := Box) (Y := Shell) (panel236 a b 0 (.inl rfl)) 3) := by
      apply selectedV7231Ext
      intro s
      simp only [AddMonoidHom.comp_apply,F,push236,selectedV7231Basis]
      exact congrArg (fun g : C(Box235,X) => basis231 (X := X) (g.comp s))
        (selectedV7236Opposite p q _ _ (selectedV7236Panels a b))
    rw [diff236,map_sub]
    exact sub_eq_zero.mpr (DFunLike.congr_fun e u)
  change F (shell236 u) = _
  rw [shell236,map_sub,map_add,map_sub,h,h,h,h,sub_zero,add_zero,sub_zero]

theorem selectedV7236Whitehead {b : Shell} (s : Red235 (Y := Shell) b)
    (u : Ch231 Box 3) (c : Ch231 Shell 4) (hc : dFour235 Shell c = basis231 s.val - shell236 u) :
    onPi235 (attachMap236 p q) b (degree235 s) ∈ (hur235 (X := X) (attachMap236 p q b)).ker := by
  change degree235 (push235 (attachMap236 p q) s) ∈ (hur235 (X := X) (attachMap236 p q b)).ker
  rw [selectedV7236Kernel]
  refine ⟨push236 (X := Shell) (Y := X) (attach236 p q) 4 c,?_⟩
  rw [selectedV7236Push,hc,map_sub,selectedV7236Shell,sub_zero,push236,selectedV7231Basis]
  rfl

end Whitehead

section Mixed
open scoped Classical
variable (o : X)

def read236 : Ch231 X 3 →+ Pi235 o := extend231 fun s =>
  if h : Reduced234 o s then degree235 ⟨s,h⟩ else 0

def clean236 : Ch231 X 4 →+ Ch231 X 4 := extend231 fun s =>
  if ∀ i, Reduced234 o (face231 s i) then basis231 s else 0

def mixed236 : Ch231 X 4 →+ Ch231 X 4 := AddMonoidHom.id _ - clean236 o

theorem selectedV7236Read (s : Sim231 X 3) (h : Reduced234 o s) :
    read236 o (basis231 s) = degree235 ⟨s,h⟩ := by
  rw [read236,selectedV7231Basis,dif_pos h]

theorem selectedV7236Clean (c : Ch231 X 4) :
    read236 o (dFour235 X (clean236 o c)) = 0 := by
  have e : (read236 o).comp ((dFour235 X).comp (clean236 o)) = 0 := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,clean236,selectedV7231Basis,
      AddMonoidHom.zero_apply]
    split
    · rename_i h
      rw [dFour235,selectedV7231Basis,map_sub,map_add,map_add,map_add,
        selectedV7236Read o _ (h 0),selectedV7236Read o _ (h 2),selectedV7236Read o _ (h 4),
        selectedV7236Read o _ (h 1),selectedV7236Read o _ (h 3)]
      exact sub_eq_zero.mpr (selectedV7235Four s h)
    rw [map_zero,map_zero]
  exact DFunLike.congr_fun e c

theorem selectedV7236Mixed (s : Red235 o) (c : Ch231 X 4)
    (h : dFour235 X c = basis231 s.val) :
    read236 o (dFour235 X (mixed236 o c)) = degree235 s := by
  change read236 o (dFour235 X (c - clean236 o c)) = _
  rw [map_sub,map_sub,selectedV7236Clean,sub_zero,h,selectedV7236Read o _ s.property]

theorem selectedV7236Necessary (s : Red235 o) (a : degree235 s ≠ 0)
    (c : Ch231 X 4) (h : dFour235 X c = basis231 s.val) :
    mixed236 o c ≠ 0 ∧ dFour235 X (mixed236 o c) ≠ 0 := by
  have k := selectedV7236Mixed o s c h
  constructor
  · intro e
    rw [e,map_zero,map_zero] at k
    exact a k.symm
  intro e
  rw [e,map_zero] at k
  exact a k.symm
end Mixed

section Comparison
variable (n : ℕ)
abbrev functor236 := (singularHomologyFunctor (ModuleCat.{0} ℤ) (n+1)).obj (ModuleCat.of ℤ ℤ)
abbrev short236 (X : TopCat.{0}) := (K231 X).sc' (n+2) (n+1) n
def cycles236 (X : TopCat.{0}) : Cy236 X n →+ LinearMap.ker (short236 n X).g.hom :=
  ((send231 X (n+1)).comp (Cy236 X n).subtype).codRestrict _ (by
    intro x
    change (K231 X).d (n+1) n (send231 X (n+1) x.val) = 0
    rw [selectedV7236Boundary,show boundary236 X n x.val = 0 from x.property,map_zero])

theorem selectedV7236Cycles (X : TopCat.{0}) : Function.Surjective (cycles236 n X) := by
  rintro ⟨y,h⟩
  change (K231 X).d (n+1) n y = 0 at h
  obtain ⟨c,rfl⟩ := (selectedV7231Right X (n+1)).surjective y
  rw [selectedV7236Boundary] at h
  have k : boundary236 X n c = 0 := (selectedV7231Left X n).injective (h.trans (map_zero _).symm)
  exact ⟨⟨c,k⟩,rfl⟩

abbrev image236 (X : TopCat.{0}) := boundaries231 (short236 n X)

def class236 (X : TopCat.{0}) :
    Cy236 X n →+ (LinearMap.ker (short236 n X).g.hom ⧸ image236 n X) :=
  (proj231 (short236 n X)).comp (cycles236 n X)

theorem selectedV7236Onto (X : TopCat.{0}) : Function.Surjective (class236 n X) :=
  (selectedV7231Proj (short236 n X)).comp (selectedV7236Cycles n X)

theorem selectedV7236BoundaryKernel (X : TopCat.{0}) : (class236 n X).ker = Bd236 X n := by
  ext c
  change proj231 (short236 n X) (cycles236 n X c) = 0 ↔ c.val ∈ (boundary236 X (n+1)).range
  rw [selectedV7231Zero]
  constructor
  · rintro ⟨y,h⟩
    obtain ⟨a,rfl⟩ := (selectedV7231Right X (n+2)).surjective y
    refine ⟨a,(selectedV7231Left X (n+1)).injective ?_⟩
    rw [← selectedV7236Boundary]
    exact congrArg Subtype.val h
  rintro ⟨a,h⟩
  refine ⟨send231 X (n+2) a,Subtype.ext ?_⟩
  change (K231 X).d (n+2) (n+1) (send231 X (n+2) a) = send231 X (n+1) c.val
  rw [selectedV7236Boundary,h]

def quotient236 (X : TopCat.{0}) (K : AddSubgroup (Cy236 X n)) (h : (class236 n X).ker = K) :
    (Cy236 X n ⧸ K) ≃+ (LinearMap.ker (short236 n X).g.hom ⧸ image236 n X) := by
  subst K
  exact QuotientAddGroup.quotientKerEquivOfSurjective _ (selectedV7236Onto n X)

def out236 (X : TopCat.{0}) : (functor236 n).obj X ≅ (short236 n X).moduleCatLeftHomologyData.H :=
  (K231 X).homologyIsoSc' (n+2) (n+1) n ((ComplexShape.down ℕ).prev_eq' (by rfl))
    ((ComplexShape.down ℕ).next_eq' (by rfl)) ≪≫ (short236 n X).moduleCatHomologyIso

def comparison236 (X : TopCat.{0}) : H236 X n ≃+ (functor236 n).obj X :=
  (quotient236 n X _ (selectedV7236BoundaryKernel n X)).trans
    (out236 n X).symm.toLinearEquiv.toAddEquiv

end Comparison

section Criterion
variable {n : ℕ} {G : Type} [AddCommGroup G]

theorem selectedV7236Criterion (D : reduced236 o n → G)
    (onto : Function.Surjective D)
    (same : ∀ s t, D s = D t → cl236 s = cl236 t)
    (join : ∀ s t r, D r = D s + D t → cl236 r = cl236 s + cl236 t)
    (R : Sim231 X (n+1) → reduced236 o n)
    (fix : ∀ s : reduced236 o n, R s.val = s)
    (zero : D (R (ContinuousMap.const _ o)) = 0)
    (alt : ∀ s : Sim231 X (n+2),
      ∑ i : Fin (n+3), (-1:ℤ)^i.val • D (R (face231 s i)) = 0)
    (sweep : ∀ z : Cy236 X n, ∃ c : Ch231 X (n+2),
      boundary236 X (n+1) c = (extend231 (fun s => cell236 (R s)) z.val).val - z.val) :
    ∃ e : G ≃+ (functor236 n).obj X, ∀ s, e (D s) = comparison236 n X (cl236 s) := by
  let F (x : G) := cl236 (onto x).choose
  have rep (s : reduced236 o n) : F (D s) = cl236 s := same _ _ (onto (D s)).choose_spec
  have add (x y : G) : F (x+y) = F x + F y :=
    join (onto x).choose (onto y).choose (onto (x+y)).choose (by rw [(onto x).choose_spec,(onto y).choose_spec,(onto (x+y)).choose_spec])
  have fzero : F 0 = 0 := by
    have e := add 0 0
    rw [zero_add] at e
    exact add_left_cancel (e.symm.trans (add_zero _).symm)
  let f : G →+ H236 X n := { toFun := F, map_add' := add, map_zero' := fzero }
  let L := extend231 (fun s => D (R s))
  have kill : L.comp (boundary236 X (n+1)) = 0 := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
      L,AddMonoidHom.zero_apply]
    exact alt s
  let g : H236 X n →+ G := QuotientAddGroup.lift (Bd236 X n) (L.comp (Cy236 X n).subtype) (by
    intro z hz
    obtain ⟨c,e⟩ := hz
    change boundary236 X (n+1) c = z.val at e
    change L z.val = 0
    rw [← e]
    exact DFunLike.congr_fun kill c)
  have left : Function.LeftInverse g f := by
    intro x
    obtain ⟨s,rfl⟩ := onto x
    change g (F (D s)) = _
    rw [rep]
    change L (delta236 o s.val) = _
    dsimp only [L]
    rw [delta236,map_sub,selectedV7231Basis,selectedV7231Basis,fix,zero,sub_zero]
  let W := extend231 (fun s => cell236 (R s))
  let Q := QuotientAddGroup.mk' (Bd236 X n)
  have e : f.comp L = Q.comp W := by
    apply selectedV7231Ext
    intro s
    dsimp only [L,W]
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,selectedV7231Basis,selectedV7231Basis]
    exact rep _
  have right : Function.RightInverse g f := by
    intro x
    obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 X n) x
    refine (DFunLike.congr_fun e z.val).trans ?_
    change Q (W z.val) = Q z
    rw [← sub_eq_zero,← map_sub]
    exact (QuotientAddGroup.eq_zero_iff _).mpr (sweep z)
  let E : G ≃+ H236 X n := { toFun := f, invFun := g, left_inv := left, right_inv := right, map_add' := map_add f }
  exact ⟨E.trans (comparison236 n X),fun s => congrArg (comparison236 n X) (rep s)⟩
end Criterion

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
#print axioms selectedV7236Boundary
#print axioms selectedV7236Complex
#print axioms selectedV7236Alternating
#print axioms selectedV7236Reduced
#print axioms selectedV7236Faces
#print axioms selectedV7236Three
#print axioms selectedV7236Four
#print axioms selectedV7236Weight
#print axioms selectedV7236Nonneg
#print axioms selectedV7236Edge
#print axioms selectedV7236Left
#print axioms selectedV7236Right
#print axioms selectedV7236Opposite
#print axioms selectedV7236Wall
#print axioms selectedV7236Panels
#print axioms selectedV7236Push
#print axioms selectedV7236Shell
#print axioms selectedV7236Whitehead
#print axioms selectedV7236Read
#print axioms selectedV7236Clean
#print axioms selectedV7236Mixed
#print axioms selectedV7236Necessary
#print axioms selectedV7236Cycles
#print axioms selectedV7236Onto
#print axioms selectedV7236BoundaryKernel
#print axioms selectedV7236Criterion
end
end KUOS.Architecture.QiC60KanV7236
