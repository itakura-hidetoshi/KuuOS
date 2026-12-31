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
  rw [selectedV7233Equivariant,functor231.map_id]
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
  rw [map_zsmul,gen233,AddEquiv.apply_symm_apply,zsmul_eq_mul,mul_one,Int.cast_id]

theorem selectedV7233Unit (a : ℤ ≃+ ℤ) : a 1 = 1 ∨ a 1 = -1 := by
  have e : a 1 * a.symm 1 = 1 := by
    have h := map_zsmul a (a.symm 1) (1 : ℤ)
    simp only [zsmul_eq_mul,Int.cast_id,mul_one,AddEquiv.apply_symm_apply] at h
    exact (mul_comm _ _).trans h.symm
  exact Int.isUnit_iff.mp ⟨⟨a 1,a.symm 1,e,(mul_comm _ _).trans e⟩,rfl⟩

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
    rfl
  right
  rw [h,map_neg,map_neg] at e
  intro u
  rw [← selectedV7233Span u,map_zsmul,map_zsmul,← e,gen233,zsmul_neg]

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

open KUOS.Architecture.QiC60KanV7209 KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7128

def deck233 : target231 ⟶ target231 :=
  TopCat.ofHom (⟨deck209,by
    apply Continuous.subtype_mk
    exact (continuous_fst.comp continuous_subtype_val).prodMk
      (selectedV7209NegCont.comp (continuous_snd.comp continuous_subtype_val))⟩ :
      C(Cover230,Cover230))

theorem selectedV7233Deck : deck233 ≫ deck233 = 𝟙 target231 := by
  apply ConcreteCategory.hom_ext
  intro x
  change deck209 (deck209 x) = x
  apply Subtype.ext
  refine Prod.ext rfl (Subtype.ext ?_)
  change - -x.val.2.val = x.val.2.val
  exact neg_neg _

theorem selectedV7233Cover (u : P233) :
    new233 (act233 deck233 base230 u) = functor231.map deck233 (new233 u) :=
  selectedV7233Equivariant deck233 base230 u

theorem selectedV7233Involution (u : P233) :
    act233 deck233 base230 (act233 deck233 base230 u) = u :=
  selectedV7233Square deck233 selectedV7233Deck base230 u

def monodromy233 (b : Bool) (u : P233) : P233 :=
  liftIso230.symm (action206 (selectedV7128Parity b) (liftIso230 u))

theorem selectedV7233Parity (b : Bool) (u : P233) :
    monodromy233 b u = if b then -u else u := by
  change liftIso230.symm (act206 (selectedV7128Parity b) (liftIso230 u)) = _
  rw [selectedV7206Sign]
  cases b <;> simp

theorem selectedV7233Local (a : P233 ≃+ functor231.obj target231) (b : Bool) (u : P233) :
    a (monodromy233 b u) = if b then -a u else a u := by
  rw [selectedV7233Parity]
  cases b <;> simp

theorem selectedV7233DeckTest :
    (∀ u : P233, act233 deck233 base230 u = monodromy233 true u) ↔
      functor231.map deck233 (new233 gen233) = -new233 gen233 := by
  constructor
  · intro h
    rw [← selectedV7233Cover,h,selectedV7233Local]
    rfl
  intro h u
  apply new233.injective
  rw [selectedV7233Cover,selectedV7233Local,← selectedV7233Span u,map_zsmul,
      map_zsmul,h,zsmul_neg]
  rfl

theorem selectedV7233DiskDet (t r : ℝ) (hr : 0 < r) :
    (-r) * t - r * (1-t) < 0 := by
  nlinarith

theorem selectedV7233PanelDet (r z : ℝ) (hr : 0 < r) (hg : 0 < r+2*z) :
    let g := r+2*z
    let a := (1+z/g)/3 - 1/2
    let b := (1+(r+z)/g)/3 - 1/2
    let c := (1+z/g)/2 - 3/4
    0 < a*c - b*c := by
  dsimp only
  have e : ((1+z/(r+2*z))/3 - 1/2) * ((1+z/(r+2*z))/2 - 3/4) -
      ((1+(r+z)/(r+2*z))/3 - 1/2) * ((1+z/(r+2*z))/2 - 3/4) =
      r^2 / (12*(r+2*z)^2) := by
    generalize hd : r+2*z = d at *
    field_simp [ne_of_gt hg]
    rw [← hd]
    ring
  rw [e]
  positivity

open KUOS.Architecture.QiC60KanV7223 KUOS.Architecture.QiC60KanV7224
open KUOS.Architecture.QiC60KanV7212 KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7215

def flux233 (s : simplexSpace230 2) := integral223 (code230 s).1 (code230 s).2

theorem selectedV7233Flip (s : simplexSpace230 2) :
    (flux233 (deck233.hom.comp s) : ℝ) + flux233 s = -2 * cob223 (code230 s).1 := by
  have a : (code230 (deck233.hom.comp s)).1 = (code230 s).1 := rfl
  have b : (code230 (deck233.hom.comp s)).2 = !(code230 s).2 :=
    selectedV7212Flip (over209 (s (_root_.stdSimplex.vertex 0)))
  unfold flux233
  rw [a,b]
  have p (v : Bool) : (integral223 (code230 s).1 v : ℝ) =
      sign213 v (oriented215 (code230 s).1) - cob223 (code230 s).1 :=
    (selectedV7223Period _ _).choose_spec
  rw [p,p]
  cases (code230 s).2 <;> simp [sign213] <;> ring

theorem selectedV7233Correction (o : target231) (s : Red231 o) :
    cob223 (code230 s.val).1 = cob223 (code230 (zeroRed231 o).val).1 := by
  let y := (code230 s.val).1
  let z := (code230 (zeroRed231 o).val).1
  have e (i : Fin 3) : sub209 y (SimplexCategory.δ i).toOrderHom =
      sub209 z (SimplexCategory.δ i).toOrderHom := by
    have a : face230 s.val i = face230 (zeroRed231 o).val i :=
      (s.property i).trans ((zeroRed231 o).property i).symm
    have b := congrArg (fun t => (code230 t).1) a
    simp only [selectedV7230Face] at b
    exact b
  have h (i j : Fin 3) (u : i ≤ j) (k : Fin 3)
      (v : line223 i j u = (SimplexCategory.δ k).toOrderHom) :
      (at209 parity212 y).val i j = (at209 parity212 z).val i j := by
    rw [← selectedV7223Bit y i j u,← selectedV7223Bit z i j u,v,e]
  change cob223 y = cob223 z
  rw [cob223,cob223,h 0 1 (by decide) 2 (by ext i; fin_cases i <;> rfl),
    h 1 2 (by decide) 0 (by ext i; fin_cases i <;> rfl),
    h 0 2 (by decide) 1 (by ext i; fin_cases i <;> rfl)]

def metric233 : functor231.obj target231 ≃+ ℤ :=
  categorical231.symm.trans (compare230.trans degree230)

theorem selectedV7233Flux (o : target231) (s : Red231 o) :
    metric233 (comparison231 target231 (sphere231 o s)) =
      flux233 s.val - flux233 (zeroRed231 o).val := by
  change degree230 (compare230 (categorical231.symm (categorical231
    (QuotientAddGroup.mk (cell231 o s))))) = _
  rw [AddEquiv.symm_apply_apply,selectedV7230Class]
  change evaluate224 (encode230 (basis230 s.val - basis230 (zeroRed231 o).val)) = _
  rw [map_sub,map_sub,encode230,selectedV7230Basis,selectedV7230Basis]
  rfl

theorem selectedV7233Anti (x : functor231.obj target231) :
    functor231.map deck233 x = -x := by
  obtain ⟨u,rfl⟩ := new233.surjective x
  obtain ⟨s,rfl⟩ := selectedV7232OntoDegree (X := target231) base230 u
  unfold new233
  rw [selectedV7233Cell,selectedV7232NaturalCell]
  apply metric233.injective
  rw [map_neg,selectedV7233Flux,selectedV7233Flux]
  change flux233 (deck233.hom.comp s.val) - flux233 (deck233.hom.comp (zeroRed231
    (X := target231) base230).val) = _
  have a := selectedV7233Flip s.val
  rw [selectedV7233Correction _ s] at a
  have b := selectedV7233Flip (zeroRed231 (X := target231) base230).val
  apply Int.cast_injective (α := ℝ)
  push_cast
  linarith

theorem selectedV7233Monodromy (u : P233) :
    act233 deck233 base230 u = monodromy233 true u :=
  selectedV7233DeckTest.mpr (selectedV7233Anti _) u

/- Chains with the sign relation for the orientation double cover. -/
abbrev C233 (n : ℕ) := Ch231 target231 n
def swap233 (n : ℕ) : C233 n →+ C233 n :=
  extend231 (X := target231) fun s => basis231 (X := target231) (deck233.hom.comp s)
def rel233 (n : ℕ) := (AddMonoidHom.id (C233 n) + swap233 n).range
abbrev Tw233 (n : ℕ) := C233 n ⧸ rel233 n
def proj233 (n : ℕ) : C233 n →+ Tw233 n := QuotientAddGroup.mk' (rel233 n)

theorem selectedV7233Relation (n : ℕ) (c : C233 n) :
    proj233 n (swap233 n c) = -proj233 n c := by
  rw [eq_neg_iff_add_eq_zero,add_comm,← map_add]
  exact (QuotientAddGroup.eq_zero_iff _).mpr ⟨c,rfl⟩

theorem selectedV7233Two :
    (dTwo231 target231).comp (swap233 2) = (swap233 1).comp (dTwo231 target231) := by
  apply selectedV7231Ext
  intro s
  simp only [AddMonoidHom.comp_apply,swap233,dTwo231,selectedV7231Basis,map_add,map_sub]
  rfl

theorem selectedV7233Three :
    (dThree231 target231).comp (swap233 3) = (swap233 2).comp (dThree231 target231) := by
  apply selectedV7231Ext
  intro s
  simp only [AddMonoidHom.comp_apply,swap233,dThree231,selectedV7231Basis,map_add,map_sub]
  rfl

def descend233 {m n : ℕ} (d : C233 m →+ C233 n)
    (h : d.comp (swap233 m) = (swap233 n).comp d) : Tw233 m →+ Tw233 n :=
  QuotientAddGroup.lift (rel233 m) ((proj233 n).comp d) (by
    rintro _ ⟨c,rfl⟩
    change proj233 n (d (c + swap233 m c)) = 0
    have e : d (swap233 m c) = swap233 n (d c) := DFunLike.congr_fun h c
    rw [map_add,e,map_add,selectedV7233Relation,add_neg_cancel])

def d2tw233 := descend233 (dTwo231 target231) selectedV7233Two
def d3tw233 := descend233 (dThree231 target231) selectedV7233Three

theorem selectedV7233Complex : d3tw233.range ≤ d2tw233.ker := by
  rintro _ ⟨x,rfl⟩
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 3) x
  change proj233 1 (dTwo230 (dThree230 c)) = 0
  have a : dTwo230 (dThree230 c) = 0 := selectedV7230Complex ⟨c,rfl⟩
  rw [a,map_zero]

abbrev TwH233 := d2tw233.ker ⧸ d3tw233.range.comap d2tw233.ker.subtype

def pushCycle233 : Z231 target231 →+ d2tw233.ker :=
  ((proj233 2).comp (Z231 target231).subtype).codRestrict _ (by
    intro c
    change proj233 1 (dTwo231 target231 c.val) = 0
    rw [show dTwo231 target231 c.val = 0 from c.property,map_zero])

def local233 : H231 target231 →+ TwH233 :=
  QuotientAddGroup.lift (B231 target231)
    ((QuotientAddGroup.mk' (d3tw233.range.comap d2tw233.ker.subtype)).comp pushCycle233) (by
      intro c hc
      obtain ⟨u,hu⟩ := hc
      change dThree231 target231 u = c.val at hu
      change QuotientAddGroup.mk (pushCycle233 c) = (0 : TwH233)
      apply (QuotientAddGroup.eq_zero_iff _).mpr
      refine ⟨proj233 3 u,?_⟩
      change proj233 2 (dThree231 target231 u) = proj233 2 c.val
      rw [hu])

def localHur233 : P233 →+ TwH233 :=
  local233.comp (iso232 (X := target231) base230).toAddMonoidHom

theorem selectedV7233LocalCell (s : Red231 (X := target231) base230) :
    localHur233 (degree232 s) = QuotientAddGroup.mk (pushCycle233 (cell231 (X := target231) base230 s)) := by
  change local233 (forward232 (X := target231) base230 (degree232 s)) = _
  rw [selectedV7232Forward]
  rfl

theorem selectedV7233Calibration (u : P233) :
    metric233 (hurewicz231 u) = coord233 u := by
  change degree230 (compare230 (categorical231.symm (categorical231
    (compare230.symm (hurewicz230 u))))) = degree230 (hurewicz230 u)
  rw [AddEquiv.symm_apply_apply,AddEquiv.apply_symm_apply]

theorem selectedV7233Orientation (s : Red231 (X := target231) base230)
    (hs : degree232 s = gen233) :
    new233 = hurewicz231 ↔
      flux233 s.val - flux233 (zeroRed231 (X := target231) base230).val = 1 := by
  have e : new233 gen233 = comparison231 target231 (sphere231 (X := target231) base230 s) := by
    rw [← hs]
    exact selectedV7233Cell _ _
  rw [selectedV7233Criterion,← metric233.injective.eq_iff,selectedV7233Calibration,e,
    selectedV7233Flux,gen233,AddEquiv.apply_symm_apply]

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
#print axioms selectedV7233Deck
#print axioms selectedV7233Cover
#print axioms selectedV7233Involution
#print axioms selectedV7233Parity
#print axioms selectedV7233Local
#print axioms selectedV7233DeckTest
#print axioms selectedV7233DiskDet
#print axioms selectedV7233PanelDet
#print axioms selectedV7233Flip
#print axioms selectedV7233Correction
#print axioms selectedV7233Flux
#print axioms selectedV7233Anti
#print axioms selectedV7233Monodromy
#print axioms selectedV7233Relation
#print axioms selectedV7233Two
#print axioms selectedV7233Three
#print axioms selectedV7233Complex
#print axioms selectedV7233LocalCell
#print axioms selectedV7233Calibration
#print axioms selectedV7233Orientation
end
end KUOS.Architecture.QiC60KanV7233
