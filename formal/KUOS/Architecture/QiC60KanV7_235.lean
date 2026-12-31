import KUOS.Architecture.QiC60KanV7_234

/-! Integral transfer on the orientation cover and conical degree three.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232 KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230 KUOS.Architecture.QiC60KanV7228
open KUOS.Architecture.QiC60KanV7224 KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7212 KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7128
open CategoryTheory Topology unitInterval Homeomorph
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 1200000
noncomputable section
local notation "V" => _root_.stdSimplex.vertex
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "M" => _root_.stdSimplex.map
local notation "δ" => SimplexCategory.δ
local notation "B" => basis231 (X := target231)
local notation "E" => extend231 (X := target231)
local notation "d" => dTwo231 target231
local instance : SimplyConnectedSpace target231 := selectedV7230Simply

abbrev S235 := Sim231 target231
def bd235 : C233 1 →+ C233 0 := E fun s => B (face231 s 0) - B (face231 s 1)
def aug235 : C233 0 →+ ℤ := E fun _ => 1
def root235 : S235 0 := ContinuousMap.const _ base230

theorem selectedV7235Vertex (s : S235 1) (i : Fin 2) :
    (face231 s i) (V 0) = s (V ((δ i).toOrderHom 0)) := by
  change s (selectedV7128Face i (V 0)) = _
  rw [selectedV7128Vertex]
  rfl

theorem selectedV7235Point (s t : S235 0) (h : s (V 0) = t (V 0)) : s = t := by
  apply ContinuousMap.ext
  intro y
  rw [Subsingleton.elim y (V 0)]
  exact h

theorem selectedV7235Zero (c : C233 2) : bd235 (d c) = 0 := by
  have a : bd235.comp d = 0 := by
    apply selectedV7231Ext
    intro s
    have k (i j : Fin 2) (h : i ≤ j) :
        face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
      ContinuousMap.ext fun y => congrArg s (selectedV7228Square i j h y)
    have l : face231 (face231 s 1) 0 = face231 (face231 s 0) 0 := k 0 0 le_rfl
    have m : face231 (face231 s 2) 0 = face231 (face231 s 0) 1 := k 0 1 (by decide)
    have r : face231 (face231 s 2) 1 = face231 (face231 s 1) 1 := k 1 1 le_rfl
    simp only [AddMonoidHom.comp_apply,bd235,dTwo231,selectedV7231Basis,map_add,map_sub,
      l,m,r,AddMonoidHom.zero_apply]
    abel
  exact DFunLike.congr_fun a c

def spoke235 (s : S235 0) : S235 1 :=
  ⟨fun y => route231 (X := target231) base230 (s (V 0)) (last231 (J y)),by
    refine (route231 (X := target231) base230 (s (V 0))).continuous.comp (show Continuous (fun y : D 1 => last231 (J y)) from ?_)
    apply Continuous.subtype_mk
    unfold last231
    fun_prop⟩

def join235 : C233 0 →+ C233 1 := E fun s => B (spoke235 s)

theorem selectedV7235Spoke (s : S235 0) :
    bd235 (B (spoke235 s)) = B root235 - B s := by
  have a : face231 (spoke235 s) 0 = root235 := by
    apply selectedV7235Point
    rw [selectedV7235Vertex]
    change route231 (X := target231) base230 (s (V 0)) (last231 (J (V 1))) = base230
    rw [stdSimplexHomeomorphUnitInterval_one,show last231 1 = 1 by
      apply Subtype.ext; norm_num [last231],Path.target]
  have b : face231 (spoke235 s) 1 = s := by
    apply selectedV7235Point
    rw [selectedV7235Vertex]
    change route231 (X := target231) base230 (s (V 0)) (last231 (J (V 0))) = s (V 0)
    rw [stdSimplexHomeomorphUnitInterval_zero,show last231 0 = 0 by
      apply Subtype.ext; norm_num [last231],Path.source]
  rw [bd235,selectedV7231Basis,a,b]

theorem selectedV7235Join (v : C233 0) :
    bd235 (join235 v) = aug235 v • B root235 - v := by
  let f : ℤ →+ C233 0 := { toFun := fun k => k • B root235, map_zero' := zero_zsmul _, map_add' := fun i j => add_zsmul _ _ _ }
  have h : bd235.comp join235 = f.comp aug235 - AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,join235,selectedV7231Basis,selectedV7235Spoke,
      AddMonoidHom.sub_apply,aug235,AddMonoidHom.id_apply]
    change _ = (1:ℤ) • B root235 - B s
    rw [one_zsmul]
  exact DFunLike.congr_fun h v

theorem selectedV7235Graph (H : C(Cylinder231 1,target231)) (f g : Fin 3 →o Fin 2) (i : Fin 3) :
    face231 (X := target231) (graph231 H f g) i =
      graph231 H (f.comp (δ i).toOrderHom) (g.comp (δ i).toOrderHom) := by
  apply ContinuousMap.ext
  intro z
  change H (J (M g (M (δ i).toOrderHom z)),M f (M (δ i).toOrderHom z)) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

local notation "F" => E231 (X := target231) base230
def flat235 (n : ℕ) : S235 n := ContinuousMap.const _ base230

theorem selectedV7235Panel (s : S235 1) :
    d (panel231 (F s)) = B s - B (flat235 1) + join235 (bd235 (B s)) := by
  let L : Fin 2 →o Fin 2 := OrderHom.id
  let K := fun i : Fin 2 => OrderHom.const (Fin 2) i
  have a : graph231 (F s) L (K 0) = s := by
    apply ContinuousMap.ext
    intro z
    change F s (J (M (OrderHom.const (Fin 2) (0:Fin 2)) z),M id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero]
    exact (selectedV7231Edge _ s).choose_spec.1.1 _
  have b : graph231 (F s) L (K 1) = flat235 1 := by
    apply ContinuousMap.ext
    intro z
    change F s (J (M (OrderHom.const (Fin 2) (1:Fin 2)) z),M id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one]
    exact (selectedV7231Edge _ s).choose_spec.1.2.1 _
  have k (i : Fin 2) : graph231 (F s) (K ((δ i).toOrderHom 0)) L = spoke235 (face231 s i) := by
    apply ContinuousMap.ext
    intro z
    change F s (J (M id z),M (OrderHom.const (Fin 2) ((δ i).toOrderHom 0)) z) =
      route231 (X := target231) base230 (face231 s i (V 0)) (last231 (J z))
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,selectedV7235Vertex]
    exact (selectedV7231Edge _ s).choose_spec.1.2.2 _ _
  have u : graph231 (F s) (K 1) L = spoke235 (face231 s 0) := k 0
  have v : graph231 (F s) (K 0) L = spoke235 (face231 s 1) := k 1
  simp only [panel231,dTwo231,map_sub,selectedV7231Basis,selectedV7235Graph,
    show p1_011.comp (δ (0:Fin 3)).toOrderHom = K 1 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (δ (1:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_011.comp (δ (2:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_001.comp (δ (0:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_001.comp (δ (1:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_001.comp (δ (2:Fin 3)).toOrderHom = K 0 by ext j; fin_cases j <;> rfl,
    a,b,u,v,bd235,join235]
  abel

def fill235 : C233 1 →+ C233 2 := E fun s => panel231 (F s) + B (flat235 2)

theorem selectedV7235Fill (c : C233 1) (h : bd235 c = 0) : d (fill235 c) = c := by
  have a : d (B (flat235 2)) = B (flat235 1) := by
    rw [dTwo231,selectedV7231Basis]
    change B (flat235 1) + B (flat235 1) - B (flat235 1) = _
    abel
  have e : (dTwo231 target231).comp fill235 = AddMonoidHom.id _ + join235.comp bd235 := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,fill235,selectedV7231Basis,map_add,a,selectedV7235Panel,
      AddMonoidHom.add_apply,AddMonoidHom.id_apply,AddMonoidHom.comp_apply]
    abel
  have k := DFunLike.congr_fun e c
  simpa only [AddMonoidHom.comp_apply,AddMonoidHom.add_apply,AddMonoidHom.id_apply,h,map_zero,
    add_zero] using k

def bit235 (s : S235 0) := (code230 s).2
def take235 : C233 0 →+ C233 0 := E fun s => if bit235 s then B s else 0
def num235 (a : Bool) : ℤ := if a then 1 else 0
def step235 (s : S235 1) := num235 (bit223 (code230 s).1)
def cross235 : C233 1 →+ ℤ := E step235
def extra235 : C233 1 →+ ℤ := E fun s => if bit235 (face231 s 1) then step235 s else 0
def eval235 : C233 2 →+ ℤ := E flux233

theorem selectedV7235Flip (s : S235 0) : bit235 (deck233.hom.comp s) = !(bit235 s) :=
  selectedV7212Flip (over209 (s (V 0)))

theorem selectedV7235Bit (s : S235 1) :
    bit235 (face231 s 0) = xor (bit235 (face231 s 1)) (bit223 (code230 s).1) := by
  have h : bit235 (face231 s 1) = (code230 s).2 := by
    change orient212 (over209 (face231 s 1 (V 0))) = _
    rw [selectedV7235Vertex]
    rfl
  rw [h]
  exact congrArg Prod.snd (selectedV7230Face s 0)

theorem selectedV7235Swap (n : ℕ) (c : C233 n) : swap233 n (swap233 n c) = c := by
  have h : (swap233 n).comp (swap233 n) = AddMonoidHom.id (C233 n) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,swap233,selectedV7231Basis,AddMonoidHom.id_apply]
    apply congrArg basis231
    apply ContinuousMap.ext
    intro y
    exact ConcreteCategory.congr_hom selectedV7233Deck (s y)
  exact DFunLike.congr_fun h c

theorem selectedV7235Commute (c : C233 1) :
    bd235 (swap233 1 c) = swap233 0 (bd235 c) := by
  have h : bd235.comp (swap233 1) = (swap233 0).comp bd235 := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,bd235,swap233,selectedV7231Basis,map_sub]
    rfl
  exact DFunLike.congr_fun h c

theorem selectedV7235Half (v : C233 0) (h : v + swap233 0 v = 0) :
    take235 v - swap233 0 (take235 v) = v := by
  have k : take235.comp (swap233 0) = swap233 0 - (swap233 0).comp take235 := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,take235,swap233,
      selectedV7231Basis,selectedV7235Flip]
    cases bit235 s <;> simp [selectedV7231Basis]
  have b := DFunLike.congr_fun k v
  simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply] at b
  have e : swap233 0 v = -v := by rw [eq_neg_iff_add_eq_zero,add_comm,h]
  rw [e,map_neg] at b
  calc
    _ = -(-take235 v) - swap233 0 (take235 v) := by rw [neg_neg]
    _ = v := by rw [b]; abel

theorem selectedV7235Parity (c : C233 1) :
    aug235 (take235 (bd235 c)) = cross235 c - (extra235 c + extra235 c) := by
  have h : aug235.comp (take235.comp bd235) = cross235 - (extra235 + extra235) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,AddMonoidHom.add_apply,
      aug235,take235,bd235,cross235,extra235,selectedV7231Basis,map_sub,selectedV7235Bit,step235]
    cases bit235 (face231 s 1) <;> cases bit223 (code230 s).1 <;>
      norm_num [num235,selectedV7231Basis]
  exact DFunLike.congr_fun h c

theorem selectedV7235Cross (c : C233 1) : cross235 (swap233 1 c) = cross235 c := by
  have h : cross235.comp (swap233 1) = cross235 := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,swap233,selectedV7231Basis,cross235,
      selectedV7231Basis,selectedV7231Basis]
    rfl
  exact DFunLike.congr_fun h c

theorem selectedV7235Faces (s : S235 2) :
    step235 (face231 s 2) + step235 (face231 s 0) - step235 (face231 s 1) =
      2 * (flux233 (deck233.hom.comp s) + flux233 s) := by
  let y := (code230 s).1
  have a (i j : Fin 3) (u : i ≤ j) (k : Fin 3)
      (v : line223 i j u = (δ k).toOrderHom) :
      step235 (face231 s k) = num235 ((at209 parity212 y).val i j) := by
    change num235 (bit223 (code230 (face230 s k)).1) = _
    rw [selectedV7230Face]
    exact congrArg num235 (v ▸ selectedV7223Bit y i j u)
  rw [a 0 1 (by decide) 2 (by ext i; fin_cases i <;> rfl),
    a 1 2 (by decide) 0 (by ext i; fin_cases i <;> rfl),
    a 0 2 (by decide) 1 (by ext i; fin_cases i <;> rfl)]
  have e := selectedV7233Flip s
  change _ = -2 * cob223 y at e
  have w (b : Bool) : (num235 b : ℝ) = -4 * q223 b := by
    cases b <;> norm_num [num235,q223]
  apply Int.cast_injective (α := ℝ)
  push_cast
  rw [w,w,w,e,cob223]
  ring

theorem selectedV7235Balance (c : C233 2) :
    cross235 (d c) = 2 * (eval235 (swap233 2 c) + eval235 c) := by
  let f := eval235.comp (swap233 2) + eval235
  have h : cross235.comp (dTwo231 target231) = f + f := by
    apply selectedV7231Ext
    intro s
    simp only [f,AddMonoidHom.comp_apply,AddMonoidHom.add_apply,cross235,eval235,
      swap233,dTwo231,selectedV7231Basis,map_sub,map_add]
    rw [selectedV7235Faces,two_mul]
  rw [two_mul]
  exact DFunLike.congr_fun h c

theorem selectedV7235Value (z : Z231 target231) :
    number234 (QuotientAddGroup.mk z) = eval235 z.val := by
  change degree230 (compare230 (QuotientAddGroup.mk z)) = _
  rw [selectedV7230Class]
  have h : evaluate224.comp encode230 = eval235 := by
    apply selectedV7230Ext
    intro s
    rw [AddMonoidHom.comp_apply,encode230,selectedV7230Basis]
    change flux233 s = extend230 flux233 (basis230 s)
    exact (selectedV7230Basis _ _).symm
  exact DFunLike.congr_fun h z.val

def norm235 (n : ℕ) (x : C233 n) := x + swap233 n x
def cycle235 (c : C233 2) (e : C233 1) (h : d c = norm235 1 e) : d2tw233.ker :=
  ⟨proj233 2 c,by
    change proj233 1 (d c) = 0
    rw [h,norm235,map_add,selectedV7233Relation,add_neg_cancel]⟩

theorem selectedV7235Count (c : C233 2) (e : C233 1) (h : d c = norm235 1 e) :
    count234 (QuotientAddGroup.mk (cycle235 c e h)) =
      2*eval235 c - cross235 e := by
  change number234 (QuotientAddGroup.mk (back234 (cycle235 c e h))) = _
  rw [selectedV7235Value]
  change eval235 (c - swap233 2 c) = _
  rw [map_sub]
  have a := selectedV7235Balance c
  rw [h,norm235,map_add,selectedV7235Cross] at a
  omega

theorem selectedV7235Adjust (e : C233 1) (h : bd235 (norm235 1 e) = 0)
    (n : ℤ) (k : aug235 (take235 (bd235 e)) = n+n) :
    ∃ w : C233 2, d (norm235 2 w) = norm235 1 e := by
  rw [norm235,map_add,selectedV7235Commute] at h
  let v := take235 (bd235 e) - n • norm235 0 (B root235)
  have a : aug235 v = 0 := by
    unfold v
    rw [map_sub,k,map_zsmul,norm235,map_add,swap233,selectedV7231Basis,
      aug235,selectedV7231Basis,selectedV7231Basis,zsmul_eq_mul,Int.cast_id]
    ring
  have b : v - swap233 0 v = bd235 e := by
    have l : swap233 0 (norm235 0 (B root235)) = norm235 0 (B root235) := by
      rw [norm235,map_add,selectedV7235Swap,add_comm]
    unfold v
    rw [map_sub,map_zsmul,l,sub_sub_sub_cancel_right,selectedV7235Half _ h]
  let t := e + (join235 v - swap233 1 (join235 v))
  have r : bd235 t = 0 := by
    unfold t
    rw [map_add,map_sub,selectedV7235Commute,selectedV7235Join,a,zero_zsmul,zero_sub,map_neg,← b]
    abel
  refine ⟨fill235 t,?_⟩
  have j : d (swap233 2 (fill235 t)) = swap233 1 (d (fill235 t)) :=
    DFunLike.congr_fun selectedV7233Two _
  rw [norm235,map_add,j,selectedV7235Fill _ r,norm235]
  unfold t
  rw [map_add,map_sub,selectedV7235Swap]
  abel

theorem selectedV7235Lift (x : TwH233) :
    ∃ c e (h : d c = norm235 1 e), x = QuotientAddGroup.mk (cycle235 c e h) := by
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (d3tw233.range.comap d2tw233.ker.subtype) x
  obtain ⟨c,hc⟩ := QuotientAddGroup.mk'_surjective (rel233 2) z.val
  have t : proj233 1 (d c) = 0 := by
    change d2tw233 ((QuotientAddGroup.mk' (rel233 2)) c) = 0
    rw [hc]
    exact z.property
  obtain ⟨e,he⟩ := (QuotientAddGroup.eq_zero_iff (rel233 1)).mp t
  have h : d c = norm235 1 e := he.symm
  have l : z = cycle235 c e h := Subtype.ext hc.symm
  exact ⟨c,e,h,congrArg (QuotientAddGroup.mk' (d3tw233.range.comap d2tw233.ker.subtype)) l⟩

theorem selectedV7235Kernel (x : TwH233) (hx : count234 x = 0) : x = 0 := by
  obtain ⟨c,e,h,rfl⟩ := selectedV7235Lift x
  rw [selectedV7235Count] at hx
  obtain ⟨w,k⟩ := selectedV7235Adjust e (by rw [← h,selectedV7235Zero])
    (eval235 c - extra235 e) (by rw [selectedV7235Parity]; omega)
  let z : Z231 target231 := ⟨c - norm235 2 w,by
    change d (c - norm235 2 w) = 0
    rw [map_sub,h,k,sub_self]⟩
  have a : pushCycle233 z = cycle235 c e h := by
    apply Subtype.ext
    change proj233 2 (c - norm235 2 w) = proj233 2 c
    rw [map_sub,norm235,map_add,selectedV7233Relation,add_neg_cancel,sub_zero]
  let y : H231 target231 := QuotientAddGroup.mk z
  have b : local233 y = QuotientAddGroup.mk (cycle235 c e h) :=
    congrArg (QuotientAddGroup.mk' (d3tw233.range.comap d2tw233.ker.subtype)) a
  have t : count234 (local233 y) = 0 := by rw [b,selectedV7235Count]; omega
  change number234 (tr234 (local233 y)) = 0 at t
  rw [selectedV7234Trace,map_add] at t
  have j : y = 0 := number234.injective (by rw [map_zero]; omega)
  rw [← b,j,map_zero]

theorem selectedV7235Odd : ∃ x : TwH233, count234 x = 1 := by
  let p := spoke235 (deck233.hom.comp root235)
  let e := B p
  have a : bd235 (norm235 1 e) = 0 := by
    have b : bd235 e = B root235 - swap233 0 (B root235) := by
      rw [swap233,selectedV7231Basis]
      exact selectedV7235Spoke _
    rw [norm235,map_add,selectedV7235Commute,b,map_sub,selectedV7235Swap]
    abel
  have k : cross235 e = 1 := by
    have h : bit235 (face231 p 0) ≠ bit235 (face231 p 1) := by
      have l : face231 p 0 = root235 := by
        apply selectedV7235Point
        rw [selectedV7235Vertex]
        change route231 (X := target231) base230 _ (last231 (J (V 1))) = base230
        rw [stdSimplexHomeomorphUnitInterval_one,show last231 1 = 1 by
          apply Subtype.ext; norm_num [last231],Path.target]
      have r : face231 p 1 = deck233.hom.comp root235 := by
        apply selectedV7235Point
        rw [selectedV7235Vertex]
        change route231 (X := target231) base230 _ (last231 (J (V 0))) = _
        rw [stdSimplexHomeomorphUnitInterval_zero,show last231 0 = 0 by
          apply Subtype.ext; norm_num [last231],Path.source]
      rw [l,r,selectedV7235Flip]
      cases bit235 root235 <;> decide
    rw [selectedV7235Bit] at h
    unfold e
    rw [cross235,selectedV7231Basis,step235]
    cases j : bit223 (code230 p).1
    · simp [j] at h
    rfl
  let c := fill235 (norm235 1 e)
  have l : d c = norm235 1 e := selectedV7235Fill _ a
  let y : TwH233 := QuotientAddGroup.mk (cycle235 c e l)
  let z := local233 (number234.symm 1)
  have b : count234 z = 2 := by
    change number234 (tr234 (local233 (number234.symm 1))) = 2
    rw [selectedV7234Trace,map_add,AddEquiv.apply_symm_apply]
    norm_num
  refine ⟨eval235 c • z - y,?_⟩
  have t : count234 y = 2*eval235 c - 1 := (selectedV7235Count c e l).trans (by rw [k])
  rw [map_sub,map_zsmul,b,t,zsmul_eq_mul,Int.cast_id]
  ring

theorem selectedV7235Bijective : Function.Bijective count234 := by
  constructor
  · intro x y e
    exact sub_eq_zero.mp (selectedV7235Kernel _ (by rw [map_sub,e,sub_self]))
  intro n
  obtain ⟨x,h⟩ := selectedV7235Odd
  exact ⟨n • x,by rw [map_zsmul,h,zsmul_eq_mul,Int.cast_id,mul_one]⟩

def twisted235 : TwH233 ≃+ ℤ := AddEquiv.ofBijective count234 selectedV7235Bijective

theorem selectedV7235IndexOne : Function.Bijective tr234 := by
  constructor
  · intro x y h
    exact selectedV7235Bijective.1 (congrArg number234 h)
  intro y
  obtain ⟨x,h⟩ := selectedV7235Bijective.2 (number234 y)
  exact ⟨x,number234.injective h⟩

theorem selectedV7235NoTorsion (x : TwH233) (h : x+x = 0) : x = 0 :=
  selectedV7235IndexOne.1 (((selectedV7234Kernel x).mpr h).trans (map_zero _).symm)

#print axioms selectedV7235Vertex
#print axioms selectedV7235Point
#print axioms selectedV7235Zero
#print axioms selectedV7235Spoke
#print axioms selectedV7235Join
#print axioms selectedV7235Graph
#print axioms selectedV7235Panel
#print axioms selectedV7235Fill
#print axioms selectedV7235Flip
#print axioms selectedV7235Bit
#print axioms selectedV7235Swap
#print axioms selectedV7235Commute
#print axioms selectedV7235Half
#print axioms selectedV7235Parity
#print axioms selectedV7235Cross
#print axioms selectedV7235Faces
#print axioms selectedV7235Balance
#print axioms selectedV7235Value
#print axioms selectedV7235Count
#print axioms selectedV7235Adjust
#print axioms selectedV7235Lift
#print axioms selectedV7235Kernel
#print axioms selectedV7235Odd
#print axioms selectedV7235Bijective
#print axioms selectedV7235IndexOne
#print axioms selectedV7235NoTorsion
end
end KUOS.Architecture.QiC60KanV7235
