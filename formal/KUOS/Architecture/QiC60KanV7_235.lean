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
section Local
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
    have h := stdSimplexHomeomorphUnitInterval.continuous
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
      selectedV7231Basis]
    rw [selectedV7235Flip s]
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
  rw [map_add,map_sub (swap233 1) (join235 v) (swap233 1 (join235 v)),selectedV7235Swap]
  abel

theorem selectedV7235Lift (x : TwH233) :
    ∃ (c : C233 2) (e : C233 1) (h : d c = norm235 1 e), x = QuotientAddGroup.mk (cycle235 c e h) := by
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (d3tw233.range.comap d2tw233.ker.subtype) x
  obtain ⟨c,hc⟩ := QuotientAddGroup.mk'_surjective (rel233 2) z.val
  have t : proj233 1 (d c) = 0 := by
    change d2tw233 ((QuotientAddGroup.mk' (rel233 2)) c) = 0
    rw [hc]
    exact z.property
  obtain ⟨e,he⟩ := show d c ∈ rel233 1 from (QuotientAddGroup.eq_zero_iff _).mp t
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

end Local

section Three
variable {X : TopCat.{0}} {o : X}
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
abbrev Loop235 {Y : TopCat.{0}} (x : Y) := TopCat.of (GenLoop (Fin 1) Y x)
def pt235 (x : X) : Loop235 x := GenLoop.const
abbrev Pi235 {Y : TopCat.{0}} (x : Y) := Additive (HomotopyGroup.Pi 3 Y x)
abbrev Box235 := Fin 3 → I
abbrev Red235 {Y : TopCat.{0}} (x : Y) := {s : Sim231 Y 3 // Reduced234 x s}
def zero235 (x : X) : Red235 x := ⟨ContinuousMap.const _ x,fun _ => rfl⟩
def first235 (z : Box235) := box232 (z 0) (z 1)
def last235 (z : Box235) : Fin 1 → I := fun _ => z 2

theorem selectedV7235First : Continuous first235 := by
  apply continuous_pi
  intro i
  fin_cases i
  · exact continuous_apply 0
  exact continuous_apply 1

theorem selectedV7235Last : Continuous last235 := continuous_pi (fun _ => continuous_apply 2)

def uncurry235 (p : GenLoop (Fin 2) (Loop235 o) (pt235 o)) : GenLoop (Fin 3) X o :=
  ⟨⟨fun z => p (first235 z) (last235 z),
    continuous_eval.comp ((continuous_subtype_val.comp (p.val.continuous.comp
      selectedV7235First)).prodMk selectedV7235Last)⟩,by
    rintro z ⟨i,h⟩
    change p (first235 z) (last235 z) = o
    fin_cases i
    · exact congrArg (fun v : Loop235 o => v (last235 z)) (p.property (first235 z) ⟨0,h⟩)
    · exact congrArg (fun v : Loop235 o => v (last235 z)) (p.property (first235 z) ⟨1,h⟩)
    exact (p (first235 z)).property _ ⟨0,h⟩⟩

theorem selectedV7235Homotopy (p q : GenLoop (Fin 2) (Loop235 o) (pt235 o))
    (h : GenLoop.Homotopic p q) : GenLoop.Homotopic (uncurry235 p) (uncurry235 q) := by
  obtain ⟨H⟩ := h
  refine ⟨{ toFun := fun z => H (z.1,first235 z.2) (last235 z.2)
            continuous_toFun := ?_
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · exact continuous_eval.comp ((continuous_subtype_val.comp (H.continuous.comp
      (continuous_fst.prodMk (selectedV7235First.comp continuous_snd)))).prodMk
      (selectedV7235Last.comp continuous_snd))
  · intro z
    rw [H.apply_zero]
    rfl
  · intro z
    rw [H.apply_one]
    rfl
  rintro t z ⟨i,hi⟩
  change H (t,first235 z) (last235 z) = p (first235 z) (last235 z)
  fin_cases i
  · rw [H.eq_fst t (show first235 z ∈ Cube.boundary (Fin 2) from ⟨0,hi⟩)]
    rfl
  · rw [H.eq_fst t (show first235 z ∈ Cube.boundary (Fin 2) from ⟨1,hi⟩)]
    rfl
  exact ((H (t,first235 z)).property _ ⟨0,hi⟩).trans ((p (first235 z)).property _ ⟨0,hi⟩).symm

def cls235 (p : GenLoop (Fin 3) X o) : Pi235 o := Additive.ofMul ⟦p⟧
def un235 (v : Pi232 (pt235 o)) : Pi235 o :=
  Additive.ofMul (Quotient.map uncurry235 selectedV7235Homotopy v.toMul)

theorem selectedV7235JoinLoop (p q : GenLoop (Fin 2) (Loop235 o) (pt235 o)) :
    uncurry235 (GenLoop.transAt 0 p q) = GenLoop.transAt 0 (uncurry235 p) (uncurry235 q) := by
  apply GenLoop.ext
  intro z
  change GenLoop.transAt 0 p q (box232 (z 0) (z 1)) (last235 z) = _
  rw [selectedV7232Join]
  unfold GenLoop.transAt
  rw [GenLoop.coe_copy]
  have k (u : I) : first235 (Function.update z 0 u) = box232 u (z 1) := by
    rw [first235,Function.update_self,Function.update_of_ne (by decide : (1:Fin 3) ≠ 0)]
  have l (u : I) : last235 (Function.update z 0 u) = last235 z := by
    unfold last235
    rw [Function.update_of_ne (by decide : (2:Fin 3) ≠ 0)]
  split
  · change _ = p (first235 (Function.update z 0 _)) (last235 (Function.update z 0 _))
    rw [k,l]
    rfl
  change _ = q (first235 (Function.update z 0 _)) (last235 (Function.update z 0 _))
  rw [k,l]
  rfl

theorem selectedV7235Add (u v : Pi232 (pt235 o)) :
    un235 (u+v) = un235 u + un235 v := by
  obtain ⟨s,rfl⟩ := selectedV7232OntoDegree (pt235 o) u
  obtain ⟨t,rfl⟩ := selectedV7232OntoDegree (pt235 o) v
  let p := loop232 s
  let q := loop232 t
  have k : degree232 s + degree232 t = cls232 (GenLoop.transAt 0 q p) := by
    apply Additive.toMul.injective
    exact HomotopyGroup.mul_spec
  rw [k]
  change cls235 (uncurry235 (GenLoop.transAt 0 q p)) = _
  rw [selectedV7235JoinLoop]
  apply Additive.toMul.injective
  exact (HomotopyGroup.mul_spec (i := (0:Fin 3)) (p := uncurry235 p) (q := uncurry235 q)).symm

def flatten235 (o : X) : Pi232 (pt235 o) →+ Pi235 o where
  toFun := un235
  map_add' := selectedV7235Add
  map_zero' := rfl

theorem selectedV7235Tip (s : Red235 o) : s.val (V 0) = o := by
  have a : s.val (Face 1 (V 0)) = o := DFunLike.congr_fun (s.property 1) (V 0)
  rw [selectedV7128Vertex] at a
  exact a

def film235 (s : Red235 o) : Red231 (pt235 o) := by
  let g : C(D 2 × (Fin 1 → I),X) := ⟨fun z => s.val (Cone z.1 (z.2 0)),
    s.val.continuous.comp (selectedV7232Cone.comp
      (continuous_fst.prodMk ((continuous_apply 0).comp continuous_snd)))⟩
  have h (y : D 2) : g.curry y ∈ GenLoop (Fin 1) X o := by
    rintro t ⟨i,k⟩
    rw [Subsingleton.elim i 0] at k
    change s.val (Cone y (t 0)) = o
    rcases k with k|k
    · rw [k,(selectedV7128Ends _).1,selectedV7235Tip]
    rw [k,(selectedV7128Ends _).2]
    exact DFunLike.congr_fun (s.property 0) _
  refine ⟨⟨fun y => ⟨_,h y⟩,Continuous.subtype_mk g.curry.continuous h⟩,?_⟩
  intro i
  apply ContinuousMap.ext
  intro y
  apply GenLoop.ext
  intro t
  change s.val (Cone (Face i y) (t 0)) = o
  rw [selectedV7128Natural]
  exact DFunLike.congr_fun (s.property i.succ) _

def loop235 (s : Red235 o) := uncurry235 (loop232 (film235 s))
def degree235 (s : Red235 o) : Pi235 o := cls235 (loop235 s)

theorem selectedV7235Read (s : Red235 o) (z : Box235) :
    loop235 s z = s.val (Cone (disk232 (first235 z)) (z 2)) := rfl

def travel235 (s : Sim231 X 4) (y : D 3) (t : I) : X :=
  if t.val ≤ 1/2 then s (Cone y (clip232 (2*t.val)))
  else face231 s 0 (ray232 y (σ (clip232 (2*t.val-1))))

theorem selectedV7235Travel (s : Sim231 X 4) :
    Continuous (fun z : D 3 × I => travel235 s z.1 z.2) := by
  unfold travel235
  apply continuous_if_le (continuous_subtype_val.comp continuous_snd) continuous_const
  · apply Continuous.continuousOn
    exact s.continuous.comp (selectedV7232Cone.comp (continuous_fst.prodMk
      (selectedV7232Clip.comp (continuous_const.mul (continuous_subtype_val.comp continuous_snd)))))
  · apply Continuous.continuousOn
    exact (face231 s 0).continuous.comp (selectedV7232Ray.comp (continuous_fst.prodMk
      (unitInterval.continuous_symm.comp (selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_snd)).sub continuous_const)))))
  intro z h
  change z.2.val = 1/2 at h
  rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,
    (selectedV7128Ends _).2,unitInterval.symm_zero]
  change face231 s 0 z.1 = face231 s 0 (ray232 z.1 1)
  congr 1
  apply Subtype.ext
  simp [ray232]

section Four
variable (s : Sim231 X 4) (h : ∀ i, Reduced234 o (face231 s i))
def piece235 (i : Fin 5) : Red235 o := ⟨face231 s i,h i⟩

include h in
theorem selectedV7235Based (y : D 3) :
    travel235 s y 0 = o ∧ travel235 s y 1 = o := by
  have a : s (V 0) = o := by
    have b : s (Face 1 (V 0)) = o := selectedV7235Tip (piece235 s h 1)
    rw [selectedV7128Vertex] at b
    exact b
  constructor
  · unfold travel235
    rw [if_pos (by norm_num),show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,
      (selectedV7128Ends _).1,a]
  unfold travel235
  rw [if_neg (by norm_num),show (1:I).val = 1 by rfl,show (2:ℝ)*1-1 = 1 by norm_num,
    selectedV7232Ends.2,unitInterval.symm_one]
  have b : ray232 y 0 = V 0 := by apply Subtype.ext; simp [ray232]
  rw [b]
  exact selectedV7235Tip (piece235 s h 0)

def back235 (i : Fin 4) : Red235 o := if i = 0 then piece235 s h 0 else zero235 o

theorem selectedV7235Back (i : Fin 4) (y : D 2) (t : I) :
    face231 s 0 (ray232 (Face i y) t) = (back235 s h i).val (Cone y t) := by
  unfold back235
  cases i using Fin.cases with
  | zero => rw [if_pos rfl]; rfl
  | succ j =>
    rw [if_neg (Fin.succ_ne_zero j),selectedV7232Side]
    exact DFunLike.congr_fun (h 0 j.succ) _

def trace235 : Sim231 (Loop235 o) 3 := by
  let g : C(D 3 × (Fin 1 → I),X) := ⟨fun z => travel235 s z.1 (z.2 0),
    (selectedV7235Travel s).comp (continuous_fst.prodMk ((continuous_apply 0).comp continuous_snd))⟩
  have a (y : D 3) : g.curry y ∈ GenLoop (Fin 1) X o := by
    rintro t ⟨i,k⟩
    rw [Subsingleton.elim i 0] at k
    change travel235 s y (t 0) = _
    rcases k with k|k
    · rw [k]; exact (selectedV7235Based s h y).1
    rw [k]; exact (selectedV7235Based s h y).2
  exact ⟨fun y => ⟨_,a y⟩,Continuous.subtype_mk g.curry.continuous a⟩

theorem selectedV7235Rim (i : Fin 4) : reduced231 (pt235 o) (face231 (trace235 s h) i) := by
  intro j
  apply ContinuousMap.ext
  intro y
  apply GenLoop.ext
  intro t
  change travel235 s (Face i (Face j y)) (t 0) = o
  unfold travel235
  split
  · rw [selectedV7128Natural,selectedV7128Natural]
    exact DFunLike.congr_fun (h i.succ j.succ) _
  rw [selectedV7235Back s h,selectedV7128Natural]
  exact DFunLike.congr_fun ((back235 s h i).property j.succ) _

def line235 (i : Fin 4) : Red231 (pt235 o) :=
  ⟨face231 (trace235 s h) i,selectedV7235Rim s h i⟩

theorem selectedV7235Line (i : Fin 4) :
    uncurry235 (loop232 (line235 s h i)) =
      GenLoop.transAt 2 (loop235 (piece235 s h i.succ)) (GenLoop.symmAt 2 (loop235 (back235 s h i))) := by
  apply GenLoop.ext
  intro z
  change travel235 s (Face i (disk232 (first235 z))) (z 2) = _
  unfold GenLoop.transAt
  rw [GenLoop.coe_copy]
  have k (u : I) : first235 (Function.update z 2 u) = first235 z := by
    unfold first235
    rw [Function.update_of_ne (by decide : (0:Fin 3) ≠ 2),
      Function.update_of_ne (by decide : (1:Fin 3) ≠ 2)]
  unfold travel235
  split
  · rw [selectedV7128Natural,selectedV7235Read,k,Function.update_self]
    rfl
  rw [selectedV7235Back s h]
  unfold GenLoop.symmAt
  rw [GenLoop.coe_copy,selectedV7235Read]
  simp only [first235,if_neg (by decide : (0:Fin 3) ≠ 2),if_neg (by decide : (1:Fin 3) ≠ 2),
    Function.update_self,Function.update_of_ne (by decide : (0:Fin 3) ≠ 2),
    Function.update_of_ne (by decide : (1:Fin 3) ≠ 2)]
  rfl

theorem selectedV7235Sub (i : Fin 4) :
    flatten235 o (degree232 (line235 s h i)) =
      degree235 (piece235 s h i.succ) - degree235 (back235 s h i) := by
  change cls235 (uncurry235 (loop232 (line235 s h i))) = _
  rw [selectedV7235Line,sub_eq_add_neg,add_comm]
  let p := loop235 (piece235 s h i.succ)
  let q := loop235 (back235 s h i)
  apply Additive.toMul.injective
  change (⟦GenLoop.transAt 2 p (GenLoop.symmAt 2 q)⟧ : HomotopyGroup.Pi 3 X o) =
    (cls235 q).toMul⁻¹ * (cls235 p).toMul
  have a : (cls235 q).toMul⁻¹ = (cls235 (GenLoop.symmAt 2 q)).toMul := HomotopyGroup.inv_spec
  rw [a]
  exact (HomotopyGroup.mul_spec (i := (2:Fin 3)) (p := GenLoop.symmAt 2 q) (q := p)).symm

theorem selectedV7235Four :
    degree235 (piece235 s h 0) + degree235 (piece235 s h 2) + degree235 (piece235 s h 4) =
      degree235 (piece235 s h 1) + degree235 (piece235 s h 3) := by
  have e := congrArg (flatten235 o) (selectedV7232Tetra (trace235 s h) (selectedV7235Rim s h))
  change flatten235 o (degree232 (line235 s h 0) + degree232 (line235 s h 2)) =
    flatten235 o (degree232 (line235 s h 3) + degree232 (line235 s h 1)) at e
  rw [map_add,map_add,selectedV7235Sub,selectedV7235Sub,selectedV7235Sub,selectedV7235Sub,
    show back235 s h 0 = piece235 s h 0 from rfl,show back235 s h 1 = zero235 o from rfl,
    show back235 s h 2 = zero235 o from rfl,show back235 s h 3 = zero235 o from rfl,
    show degree235 (zero235 o) = 0 from rfl,sub_zero,sub_zero,sub_zero] at e
  change degree235 (piece235 s h 1) - degree235 (piece235 s h 0) + degree235 (piece235 s h 3) =
    degree235 (piece235 s h 4) + degree235 (piece235 s h 2) at e
  rw [add_assoc,add_comm (degree235 (piece235 s h 2)),← e]
  abel

end Four
end Three

section Homology
open CategoryTheory.Limits AlgebraicTopology
variable {X : TopCat.{0}} {o : X}
abbrev functor235 := (singularHomologyFunctor (ModuleCat.{0} ℤ) 3).obj (ModuleCat.of ℤ ℤ)
def dFour235 (X : TopCat.{0}) : Ch231 X 4 →+ Ch231 X 3 := extend231 fun s =>
  basis231 (face231 s 0) + basis231 (face231 s 2) + basis231 (face231 s 4) -
    (basis231 (face231 s 1) + basis231 (face231 s 3))

theorem selectedV7235Boundary (c : Ch231 X 4) :
    (K231 X).d 4 3 (send231 X 4 c) = send231 X 3 (dFour235 X c) := by
  have e : ((K231 X).d 4 3).hom.toAddMonoidHom.comp (send231 X 4) =
      (send231 X 3).comp (dFour235 X) := by
    apply selectedV7231Ext
    intro s
    have r := selectedV7231Alternating (n := 3) s
    norm_num [Fin.sum_univ_succ] at r
    simp only [AddMonoidHom.comp_apply,dFour235,send231,selectedV7231Basis,map_sub,map_add]
    change (K231 X).d 4 3 (inc231 s (1 : ℤ)) = _
    rw [← ModuleCat.comp_apply,r]
    change inc231 (face231 s 0) (1 : ℤ) + (-inc231 (face231 s 1) (1 : ℤ) +
      (inc231 (face231 s 2) (1 : ℤ) + (-inc231 (face231 s 3) (1 : ℤ) + inc231 (face231 s 4) (1 : ℤ)))) = _
    abel
  exact DFunLike.congr_fun e c


abbrev short235 (X : TopCat.{0}) := (K231 X).sc' 4 3 2
abbrev Z235 (X : TopCat.{0}) := (dThree231 X).ker
abbrev B235 (X : TopCat.{0}) := (dFour235 X).range.comap (Z235 X).subtype
abbrev H235 (X : TopCat.{0}) := (Z235 X) ⧸ B235 X

theorem selectedV7235Complex (c : Ch231 X 4) : dThree231 X (dFour235 X c) = 0 := by
  apply (selectedV7231Left X 2).injective
  rw [← selectedV7231Three,← selectedV7235Boundary,map_zero]
  exact (short235 X).moduleCat_zero_apply _

def cycles235 (X : TopCat.{0}) : Z235 X →+ LinearMap.ker (short235 X).g.hom :=
  ((send231 X 3).comp (Z235 X).subtype).codRestrict _ (by
    intro x
    change (K231 X).d 3 2 (send231 X 3 x.val) = 0
    rw [selectedV7231Three,show dThree231 X x.val = 0 from x.property,map_zero])

theorem selectedV7235Cycles (X : TopCat.{0}) : Function.Surjective (cycles235 X) := by
  rintro ⟨y,h⟩
  change (K231 X).d 3 2 y = 0 at h
  obtain ⟨c,rfl⟩ := (selectedV7231Right X 3).surjective y
  rw [selectedV7231Three] at h
  have k : dThree231 X c = 0 := (selectedV7231Left X 2).injective (h.trans (map_zero _).symm)
  exact ⟨⟨c,k⟩,rfl⟩

abbrev image235 (X : TopCat.{0}) := boundaries231 (short235 X)

def class235 (X : TopCat.{0}) :
    Z235 X →+ (LinearMap.ker (short235 X).g.hom ⧸ image235 X) :=
  (proj231 (short235 X)).comp (cycles235 X)

theorem selectedV7235Onto (X : TopCat.{0}) : Function.Surjective (class235 X) :=
  (selectedV7231Proj (short235 X)).comp (selectedV7235Cycles X)

theorem selectedV7235BoundaryKernel (X : TopCat.{0}) : (class235 X).ker = B235 X := by
  ext c
  change proj231 (short235 X) (cycles235 X c) = 0 ↔ c.val ∈ (dFour235 X).range
  rw [selectedV7231Zero]
  constructor
  · rintro ⟨y,h⟩
    obtain ⟨a,rfl⟩ := (selectedV7231Right X 4).surjective y
    refine ⟨a,(selectedV7231Left X 3).injective ?_⟩
    rw [← selectedV7235Boundary]
    exact congrArg Subtype.val h
  rintro ⟨a,h⟩
  refine ⟨send231 X 4 a,Subtype.ext ?_⟩
  change (K231 X).d 4 3 (send231 X 4 a) = send231 X 3 c.val
  rw [selectedV7235Boundary,h]

def quotient235 (X : TopCat.{0}) (K : AddSubgroup (Z235 X)) (h : (class235 X).ker = K) :
    (Z235 X ⧸ K) ≃+ (LinearMap.ker (short235 X).g.hom ⧸ image235 X) := by
  subst K
  exact QuotientAddGroup.quotientKerEquivOfSurjective _ (selectedV7235Onto X)

def out235 (X : TopCat.{0}) : functor235.obj X ≅ (short235 X).moduleCatLeftHomologyData.H :=
  (K231 X).homologyIsoSc' 4 3 2 ((ComplexShape.down ℕ).prev_eq' (by rfl))
    ((ComplexShape.down ℕ).next_eq' (by rfl)) ≪≫ (short235 X).moduleCatHomologyIso

def comparison235 (X : TopCat.{0}) : H235 X ≃+ functor235.obj X :=
  (quotient235 X _ (selectedV7235BoundaryKernel X)).trans
    (out235 X).symm.toLinearEquiv.toAddEquiv

def wall235 (H : C(Cylinder231 3,X)) (i : Fin 4) : C(Cylinder231 2,X) :=
  ⟨fun z => H (z.1,face228 i z.2),H.continuous.comp
    (continuous_fst.prodMk ((face228 i).continuous.comp continuous_snd))⟩

theorem selectedV7235Cut (H : C(Cylinder231 3,X)) (f : Fin 5 →o Fin 4) (g : Fin 5 →o Fin 2)
    (i : Fin 5) : face231 (graph231 H f g) i =
    graph231 H (f.comp (δ i).toOrderHom) (g.comp (δ i).toOrderHom) := by
  apply ContinuousMap.ext
  intro z
  change H (J (M g (M (δ i).toOrderHom z)),M f (M (δ i).toOrderHom z)) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

theorem selectedV7235Wall (H : C(Cylinder231 3,X)) (i : Fin 4)
    (f : Fin 4 →o Fin 3) (g : Fin 4 →o Fin 2) :
    graph231 (wall235 H i) f g = graph231 H ((δ i).toOrderHom.comp f) g := by
  apply ContinuousMap.ext
  intro z
  change H (J (M g z),M (δ i).toOrderHom (M f z)) = _
  rw [_root_.stdSimplex.map_comp_apply]
  rfl

def q00123 : Fin 5 →o Fin 4 := ⟨![0,0,1,2,3],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q01123 : Fin 5 →o Fin 4 := ⟨![0,1,1,2,3],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q01223 : Fin 5 →o Fin 4 := ⟨![0,1,2,2,3],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q01233 : Fin 5 →o Fin 4 := ⟨![0,1,2,3,3],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q01111 : Fin 5 →o Fin 2 := ⟨![0,1,1,1,1],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q00111 : Fin 5 →o Fin 2 := ⟨![0,0,1,1,1],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q00011 : Fin 5 →o Fin 2 := ⟨![0,0,0,1,1],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩
def q00001 : Fin 5 →o Fin 2 := ⟨![0,0,0,0,1],by intro i j; fin_cases i <;> fin_cases j <;> decide⟩

def prism235 (H : C(Cylinder231 3,X)) :=
  basis231 (graph231 H q00123 q01111) - basis231 (graph231 H q01123 q00111) +
  basis231 (graph231 H q01223 q00011) - basis231 (graph231 H q01233 q00001)

set_option maxHeartbeats 4200000 in
theorem selectedV7235Prism (H : C(Cylinder231 3,X)) (s t : Sim231 X 3)
    (a : ∀ y, H (0,y) = s y) (b : ∀ y, H (1,y) = t y) :
    dFour235 X (prism235 H) = basis231 t - basis231 s -
      (prism231 (wall235 H 0) + prism231 (wall235 H 2) -
        (prism231 (wall235 H 3) + prism231 (wall235 H 1))) := by
  have l : graph231 H (OrderHom.id : Fin 4 →o Fin 4) (OrderHom.const (Fin 4) (0 : Fin 2)) = s := by
    apply ContinuousMap.ext
    intro z
    change H (J (M (OrderHom.const (Fin 4) (0 : Fin 2)) z),M id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero,a]
  have r : graph231 H (OrderHom.id : Fin 4 →o Fin 4) (OrderHom.const (Fin 4) (1 : Fin 2)) = t := by
    apply ContinuousMap.ext
    intro z
    change H (J (M (OrderHom.const (Fin 4) (1 : Fin 2)) z),M id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one,b]
  simp only [prism235,map_add,map_sub,dFour235,selectedV7231Basis,selectedV7235Cut,prism231,
    selectedV7235Wall,
    show q00123.comp (δ (0:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q01111.comp (δ (0:Fin 5)).toOrderHom = OrderHom.const (Fin 4) (1:Fin 2) by ext i; fin_cases i <;> rfl,
    show q00123.comp (δ (1:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q01111.comp (δ (1:Fin 5)).toOrderHom = p1_0111 by ext i; fin_cases i <;> rfl,
    show q00123.comp (δ (2:Fin 5)).toOrderHom = (δ (1:Fin 4)).toOrderHom.comp p2_0012 by ext i; fin_cases i <;> rfl,
    show q01111.comp (δ (2:Fin 5)).toOrderHom = p1_0111 by ext i; fin_cases i <;> rfl,
    show q00123.comp (δ (3:Fin 5)).toOrderHom = (δ (2:Fin 4)).toOrderHom.comp p2_0012 by ext i; fin_cases i <;> rfl,
    show q01111.comp (δ (3:Fin 5)).toOrderHom = p1_0111 by ext i; fin_cases i <;> rfl,
    show q00123.comp (δ (4:Fin 5)).toOrderHom = (δ (3:Fin 4)).toOrderHom.comp p2_0012 by ext i; fin_cases i <;> rfl,
    show q01111.comp (δ (4:Fin 5)).toOrderHom = p1_0111 by ext i; fin_cases i <;> rfl,
    show q01123.comp (δ (0:Fin 5)).toOrderHom = (δ (0:Fin 4)).toOrderHom.comp p2_0012 by ext i; fin_cases i <;> rfl,
    show q00111.comp (δ (0:Fin 5)).toOrderHom = p1_0111 by ext i; fin_cases i <;> rfl,
    show q01123.comp (δ (1:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q00111.comp (δ (1:Fin 5)).toOrderHom = p1_0111 by ext i; fin_cases i <;> rfl,
    show q01123.comp (δ (2:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q00111.comp (δ (2:Fin 5)).toOrderHom = p1_0011 by ext i; fin_cases i <;> rfl,
    show q01123.comp (δ (3:Fin 5)).toOrderHom = (δ (2:Fin 4)).toOrderHom.comp p2_0112 by ext i; fin_cases i <;> rfl,
    show q00111.comp (δ (3:Fin 5)).toOrderHom = p1_0011 by ext i; fin_cases i <;> rfl,
    show q01123.comp (δ (4:Fin 5)).toOrderHom = (δ (3:Fin 4)).toOrderHom.comp p2_0112 by ext i; fin_cases i <;> rfl,
    show q00111.comp (δ (4:Fin 5)).toOrderHom = p1_0011 by ext i; fin_cases i <;> rfl,
    show q01223.comp (δ (0:Fin 5)).toOrderHom = (δ (0:Fin 4)).toOrderHom.comp p2_0112 by ext i; fin_cases i <;> rfl,
    show q00011.comp (δ (0:Fin 5)).toOrderHom = p1_0011 by ext i; fin_cases i <;> rfl,
    show q01223.comp (δ (1:Fin 5)).toOrderHom = (δ (1:Fin 4)).toOrderHom.comp p2_0112 by ext i; fin_cases i <;> rfl,
    show q00011.comp (δ (1:Fin 5)).toOrderHom = p1_0011 by ext i; fin_cases i <;> rfl,
    show q01223.comp (δ (2:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q00011.comp (δ (2:Fin 5)).toOrderHom = p1_0011 by ext i; fin_cases i <;> rfl,
    show q01223.comp (δ (3:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q00011.comp (δ (3:Fin 5)).toOrderHom = p1_0001 by ext i; fin_cases i <;> rfl,
    show q01223.comp (δ (4:Fin 5)).toOrderHom = (δ (3:Fin 4)).toOrderHom.comp p2_0122 by ext i; fin_cases i <;> rfl,
    show q00011.comp (δ (4:Fin 5)).toOrderHom = p1_0001 by ext i; fin_cases i <;> rfl,
    show q01233.comp (δ (0:Fin 5)).toOrderHom = (δ (0:Fin 4)).toOrderHom.comp p2_0122 by ext i; fin_cases i <;> rfl,
    show q00001.comp (δ (0:Fin 5)).toOrderHom = p1_0001 by ext i; fin_cases i <;> rfl,
    show q01233.comp (δ (1:Fin 5)).toOrderHom = (δ (1:Fin 4)).toOrderHom.comp p2_0122 by ext i; fin_cases i <;> rfl,
    show q00001.comp (δ (1:Fin 5)).toOrderHom = p1_0001 by ext i; fin_cases i <;> rfl,
    show q01233.comp (δ (2:Fin 5)).toOrderHom = (δ (2:Fin 4)).toOrderHom.comp p2_0122 by ext i; fin_cases i <;> rfl,
    show q00001.comp (δ (2:Fin 5)).toOrderHom = p1_0001 by ext i; fin_cases i <;> rfl,
    show q01233.comp (δ (3:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q00001.comp (δ (3:Fin 5)).toOrderHom = p1_0001 by ext i; fin_cases i <;> rfl,
    show q01233.comp (δ (4:Fin 5)).toOrderHom = (OrderHom.id : Fin 4 →o Fin 4) by ext i; fin_cases i <;> rfl,
    show q00001.comp (δ (4:Fin 5)).toOrderHom = OrderHom.const (Fin 4) (0:Fin 2) by ext i; fin_cases i <;> rfl,
    l,r]
  abel

section Normalization
variable (o : X) [SimplyConnectedSpace X] [Subsingleton (Pi232 o)]

def side235 (s : Sim231 X 1) (t : I) (y : D 1) : X :=
  if t.val ≤ 1/2 then E231 o s (clip232 (2*t.val),y) else o

theorem selectedV7235Triangle (s : Sim231 X 2) :
    ∃ H : C(Cylinder231 2,X), (∀ y, H (0,y) = s y) ∧ (∀ y, H (1,y) = o) ∧
      (∀ i t y, H (t,face228 i y) = side235 o (face231 s i) t y) ∧
      (s = ContinuousMap.const _ o → ∀ z, H z = o) := by
  by_cases k : s = ContinuousMap.const _ o
  · subst s
    refine ⟨ContinuousMap.const _ o,fun _ => rfl,fun _ => rfl,?_,fun _ _ => rfl⟩
    intro i t y
    unfold side235
    split
    · exact ((selectedV7231Edge o _).choose_spec.2 rfl _).symm
    rfl
  let a := F231 o s
  obtain ⟨b,l,r,e⟩ := selectedV7234Shrink o (red231 o s)
  let f (z : Cylinder231 2) := if z.1.val ≤ 1/2 then a (clip232 (2*z.1.val),z.2)
    else b (clip232 (2*z.1.val-1),z.2)
  have c : Continuous f := by
    unfold f
    apply continuous_if_le (continuous_subtype_val.comp continuous_fst) continuous_const
    · exact (a.continuous.comp ((selectedV7232Clip.comp
        (continuous_const.mul (continuous_subtype_val.comp continuous_fst))).prodMk continuous_snd)).continuousOn
    · exact (b.continuous.comp ((selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const)).prodMk
        continuous_snd)).continuousOn
    intro z h
    change z.1.val = 1/2 at h
    rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,l]
    rfl
  refine ⟨⟨f,c⟩,?_,?_,?_,fun u => (k u).elim⟩
  · intro y
    change f (0,y) = _
    simp only [f,show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,if_pos (by norm_num : (0:ℝ) ≤ 1/2)]
    exact (selectedV7231Triangle o s).choose_spec.1 _
  · intro y
    change f (1,y) = _
    simp only [f,show (1:I).val = 1 by rfl,if_neg (by norm_num : ¬(1:ℝ) ≤ 1/2),
      show (2:ℝ)*1-1 = 1 by norm_num,selectedV7232Ends.2,r]
  intro i t y
  change f (t,face228 i y) = _
  dsimp only [f,side235]
  split
  · exact (selectedV7231Triangle o s).choose_spec.2.1 _ _ _
  exact e _ _ _

def tri235 (s : Sim231 X 2) := (selectedV7235Triangle o s).choose

theorem selectedV7235Tetra (s : Sim231 X 3) :
    ∃ H : C(Cylinder231 3,X), (∀ y, H (0,y) = s y) ∧
      (∀ i t y, H (t,face228 i y) = tri235 o (face231 s i) (t,y)) ∧
      (Reduced234 o s → ∀ y, H (1,y) = s y) := by
  by_cases a : Reduced234 o s
  · refine ⟨⟨fun z => s z.2,s.continuous.comp continuous_snd⟩,fun _ => rfl,?_,fun _ _ => rfl⟩
    intro i t y
    exact (DFunLike.congr_fun (a i) y).trans
      ((selectedV7235Triangle o (face231 s i)).choose_spec.2.2.2 (a i) _).symm
  have e (i j : Fin 3) (h : i ≤ j) :
      face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  obtain ⟨H,l,r⟩ := selectedV7231Extend s (fun i => tri235 o (face231 s i))
    (fun i => (selectedV7235Triangle o _).choose_spec.1) (by
      intro i j h t y
      unfold tri235
      rw [(selectedV7235Triangle o _).choose_spec.2.2.1,(selectedV7235Triangle o _).choose_spec.2.2.1,e i j h])
  exact ⟨H,l,r,fun b => (a b).elim⟩

def tetra235 (s : Sim231 X 3) := (selectedV7235Tetra o s).choose
def red235 (s : Sim231 X 3) : Red235 o :=
  ⟨end234 (tetra235 o s),fun i => ContinuousMap.ext fun y =>
    ((selectedV7235Tetra o s).choose_spec.2.1 i 1 y).trans
      ((selectedV7235Triangle o _).choose_spec.2.1 y)⟩

theorem selectedV7235Fix (s : Red235 o) : red235 o s.val = s :=
  Subtype.ext (ContinuousMap.ext ((selectedV7235Tetra o s.val).choose_spec.2.2 s.property))

theorem selectedV7235Normalize (s : Sim231 X 4) :
    ∃ q : Sim231 X 4, ∀ i, face231 q i = (red235 o (face231 s i)).val := by
  have e (i j : Fin 4) (h : i ≤ j) :
      face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  obtain ⟨H,l,r⟩ := selectedV7231Extend s (fun i => tetra235 o (face231 s i))
    (fun i => (selectedV7235Tetra o _).choose_spec.1) (by
      intro i j h t y
      unfold tetra235
      rw [(selectedV7235Tetra o _).choose_spec.2.1,(selectedV7235Tetra o _).choose_spec.2.1,e i j h])
  exact ⟨end234 H,fun i => ContinuousMap.ext fun y => r i 1 y⟩

def read235 : Ch231 X 3 →+ Pi235 o := extend231 fun s => degree235 (red235 o s)

theorem selectedV7235Closed : (read235 o).comp (dFour235 X) = 0 := by
  apply selectedV7231Ext
  intro s
  obtain ⟨q,e⟩ := selectedV7235Normalize o s
  have a (i : Fin 5) : Reduced234 o (face231 q i) := by
    rw [e]
    exact (red235 o _).property
  have b (i : Fin 5) : piece235 q a i = red235 o (face231 s i) := Subtype.ext (e i)
  have k := selectedV7235Four q a
  simp only [b] at k
  simp only [AddMonoidHom.comp_apply,dFour235,selectedV7231Basis,read235,map_sub,map_add,
    AddMonoidHom.zero_apply]
  exact sub_eq_zero.mpr k

def inverse235 : H235 X →+ Pi235 o :=
  QuotientAddGroup.lift (B235 X) ((read235 o).comp (Z235 X).subtype) (by
    intro c hc
    obtain ⟨u,hu⟩ := hc
    change dFour235 X u = c.val at hu
    change read235 o c.val = 0
    rw [← hu]
    exact DFunLike.congr_fun (selectedV7235Closed o) u)

end Normalization

local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face

def ball235 : C(Box235,D 3) :=
  ⟨fun z => Cone (disk232 (first235 z)) (z 2),
    selectedV7232Cone.comp ((disk232.continuous.comp selectedV7235First).prodMk (continuous_apply 2))⟩

theorem selectedV7235Ball (z : Box232) (t : I) :
    ball235 ![z 0,z 1,t] = Cone (disk232 z) t := by
  have h : first235 ![z 0,z 1,t] = z := by funext i; fin_cases i <;> rfl
  change Cone (disk232 (first235 ![z 0,z 1,t])) t = _
  rw [h]

theorem selectedV7235BallOnto (y : D 3) : ∃ z, ball235 z = y := by
  obtain ⟨x,t,rfl⟩ := selectedV7232Onto y
  obtain ⟨z,rfl⟩ := selectedV7232DiskOnto x
  exact ⟨_,selectedV7235Ball z t⟩

theorem selectedV7235Face (i : Fin 4) (y : D 2) :
    ∃ z ∈ Cube.boundary (Fin 3), ball235 z = Face i y := by
  cases i using Fin.cases with
  | zero =>
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
    exact ⟨![z 0,z 1,1],⟨2,Or.inr rfl⟩,(selectedV7235Ball z 1).trans (selectedV7128Ends _).2⟩
  | succ j =>
    obtain ⟨x,t,rfl⟩ := selectedV7232Onto y
    obtain ⟨z,⟨k,h⟩,r⟩ := selectedV7232Edge j x
    refine ⟨![z 0,z 1,t],?_,?_⟩
    · fin_cases k
      · exact ⟨0,h⟩
      exact ⟨1,h⟩
    rw [selectedV7235Ball,r,selectedV7128Natural]

theorem selectedV7235Family (g : C(I × Box235,X))
    (h : ∀ t z, z ∈ Cube.boundary (Fin 3) → g (t,z) = o) :
    ∃ H : C(Cylinder231 3,X), (∀ t z, H (t,ball235 z) = g (t,z)) ∧
      ∀ i t y, H (t,face228 i y) = o := by
  let f : C(I × Box235,Cylinder231 3) :=
    ⟨fun z => (z.1,ball235 z.2),continuous_fst.prodMk (ball235.continuous.comp continuous_snd)⟩
  have a : Function.Surjective f := by
    rintro ⟨t,y⟩
    obtain ⟨z,rfl⟩ := selectedV7235BallOnto y
    exact ⟨(t,z),rfl⟩
  obtain ⟨H,e⟩ := selectedV7231Descend f a g (by
    rintro ⟨t,z⟩ ⟨u,w⟩ k
    have b : t = u := congrArg Prod.fst k
    subst u
    obtain ⟨c,l⟩ := selectedV7232Fibres (disk232 (first235 z)) (disk232 (first235 w))
      (z 2) (w 2) (congrArg Prod.snd k)
    rcases l with l|l
    · exact (h t z ⟨2,Or.inl l⟩).trans (h t w ⟨2,Or.inl (c.symm.trans l)⟩).symm
    obtain ⟨i,j⟩ := selectedV7232Fibres ((J).symm (z 0)) ((J).symm (w 0)) (z 1) (w 1) l
    rcases j with j|j
    · exact (h t z ⟨1,Or.inl j⟩).trans (h t w ⟨1,Or.inl (i.symm.trans j)⟩).symm
    have v : z = w := by
      funext m
      fin_cases m
      · exact (J).symm.injective j
      · exact i
      exact c
    rw [v])
  refine ⟨H,fun t z => e (t,z),?_⟩
  intro i t y
  obtain ⟨z,b,r⟩ := selectedV7235Face i y
  change H (t,Face i y) = o
  rw [← r]
  exact (e (t,z)).trans (h _ _ b)

theorem selectedV7235Represent (p : GenLoop (Fin 3) X o) :
    ∃ s : Red235 o, loop235 s = p := by
  obtain ⟨H,e,h⟩ := selectedV7235Family (o := o)
    (show C(I × Box235,X) from ⟨fun z => p z.2,p.val.continuous.comp continuous_snd⟩)
    (fun _ => p.property)
  exact ⟨⟨⟨fun y => H (0,y),H.continuous.comp (continuous_const.prodMk continuous_id)⟩,
    fun i => ContinuousMap.ext (h i 0)⟩,GenLoop.ext _ _ (fun z => e 0 z)⟩

theorem selectedV7235Surjective (o : X) : Function.Surjective (degree235 (o := o)) := by
  intro u
  obtain ⟨p,h⟩ := Quotient.exists_rep u.toMul
  obtain ⟨s,rfl⟩ := selectedV7235Represent p
  exact ⟨s,congrArg Additive.ofMul h⟩

def cell235 (s : Red235 o) : Z235 X :=
  ⟨basis231 s.val,by
    change dThree231 X (basis231 s.val) = 0
    rw [dThree231,selectedV7231Basis,s.property 0,s.property 1,s.property 2,s.property 3,sub_self]⟩

def sphere235 (s : Red235 o) : H235 X := QuotientAddGroup.mk (cell235 s)

theorem selectedV7235SphereZero : sphere235 (zero235 o) = 0 := by
  unfold sphere235
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨basis231 (X := X) (n := 4) (ContinuousMap.const _ o),?_⟩
  change dFour235 X (basis231 _) = (cell235 (zero235 o)).val
  rw [dFour235,selectedV7231Basis]
  let c := (cell235 (zero235 o)).val
  change c + c + c - (c + c) = c
  abel

theorem selectedV7235Equal (s t : Red235 o) (a : degree235 s = degree235 t) :
    sphere235 s = sphere235 t := by
  have b : GenLoop.Homotopic (loop235 s) (loop235 t) :=
    Quotient.exact (show (⟦loop235 s⟧ : HomotopyGroup.Pi 3 X o) = ⟦loop235 t⟧ from
      congrArg Additive.toMul a)
  obtain ⟨H⟩ := b
  obtain ⟨G,e,h⟩ := selectedV7235Family (o := o) H.toContinuousMap (fun u z hz =>
    (H.eq_fst u hz).trans ((loop235 s).property z hz))
  have l (y : D 3) : G (0,y) = s.val y := by
    obtain ⟨z,rfl⟩ := selectedV7235BallOnto y
    exact (e 0 z).trans (H.apply_zero z)
  have r (y : D 3) : G (1,y) = t.val y := by
    obtain ⟨z,rfl⟩ := selectedV7235BallOnto y
    exact (e 1 z).trans (H.apply_one z)
  have w (i : Fin 4) : wall235 G i = ContinuousMap.const _ o :=
    ContinuousMap.ext (fun z => h i z.1 z.2)
  unfold sphere235
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨-prism235 G,?_⟩
  change dFour235 X (-prism235 G) = basis231 s.val - basis231 t.val
  rw [map_neg,selectedV7235Prism G s.val t.val l r,w,w,w,w,sub_self,sub_zero,neg_sub]

def forward235 (o : X) (u : Pi235 o) : H235 X :=
  sphere235 ((selectedV7235Surjective o u).choose)

theorem selectedV7235Forward (s : Red235 o) : forward235 o (degree235 s) = sphere235 s :=
  selectedV7235Equal _ _ (selectedV7235Surjective o _).choose_spec

theorem selectedV7235Relation (s : Sim231 X 4) (h : ∀ i, Reduced234 o (face231 s i)) :
    sphere235 (piece235 s h 0) + sphere235 (piece235 s h 2) + sphere235 (piece235 s h 4) =
      sphere235 (piece235 s h 1) + sphere235 (piece235 s h 3) := by
  let c := fun i => cell235 (piece235 s h i)
  change (QuotientAddGroup.mk (c 0 + c 2 + c 4) : H235 X) = QuotientAddGroup.mk (c 1 + c 3)
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨basis231 s,?_⟩
  change dFour235 X (basis231 s) = (c 0 + c 2 + c 4 - (c 1 + c 3)).val
  rw [dFour235,selectedV7231Basis]
  rfl

section Connected
variable (o : X) [SimplyConnectedSpace X] [Subsingleton (Pi232 o)]

theorem selectedV7235Left (u : Pi235 o) : inverse235 o (forward235 o u) = u := by
  obtain ⟨s,rfl⟩ := selectedV7235Surjective o u
  rw [selectedV7235Forward]
  change read235 o (basis231 s.val) = _
  rw [read235,selectedV7231Basis,selectedV7235Fix]

def words235 : Ch231 X 3 →+ Z235 X := extend231 fun s => cell235 (red235 o s)
def sweep235 : Ch231 X 3 →+ Ch231 X 4 := extend231 fun s => prism235 (tetra235 o s)
def sides235 : Ch231 X 2 →+ Ch231 X 3 := extend231 fun s => prism231 (tri235 o s)

theorem selectedV7235Chain (c : Ch231 X 3) :
    dFour235 X (sweep235 o c) = (words235 o c).val - c - sides235 o (dThree231 X c) := by
  have h : (dFour235 X).comp (sweep235 o) =
      (Z235 X).subtype.comp (words235 o) - AddMonoidHom.id _ - (sides235 o).comp (dThree231 X) := by
    apply selectedV7231Ext
    intro s
    have w (i : Fin 4) : wall235 (tetra235 o s) i = tri235 o (face231 s i) :=
      ContinuousMap.ext fun y => (selectedV7235Tetra o s).choose_spec.2.1 i y.1 y.2
    have k := selectedV7235Prism (tetra235 o s) s (red235 o s).val
      (selectedV7235Tetra o s).choose_spec.1 (fun _ => rfl)
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,
      sweep235,words235,sides235,dThree231,selectedV7231Basis,k,w,map_add,map_sub]
    rfl
  exact DFunLike.congr_fun h c

theorem selectedV7235Word (c : Z235 X) :
    (QuotientAddGroup.mk (words235 o c.val) : H235 X) = QuotientAddGroup.mk c := by
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨sweep235 o c.val,?_⟩
  change dFour235 X _ = (words235 o c.val).val - c.val
  rw [selectedV7235Chain,show dThree231 X c.val = 0 from c.property,map_zero,sub_zero]

end Connected

theorem selectedV7235Cap (s t r : Red231 o)
    (a : loop232 r = GenLoop.transAt 0 (loop232 s) (loop232 t)) :
    ∃ v : Sim231 X 3, ∀ i : Fin 4, face231 v i = (![zeroRed231 o,t,r,s] i).val := by
  obtain ⟨v,b,e⟩ := selectedV7232Cap (GenLoop.transAt 0 (loop232 s) (loop232 t))
  let w : Fin 4 → Red231 o := ![zeroRed231 o,t,r,s]
  have k (i : Fin 4) : face231 v i = (w i).val := by
    cases i using Fin.cases with
    | zero => exact b
    | succ j =>
      apply ContinuousMap.ext
      intro x
      obtain ⟨y,u,rfl⟩ := selectedV7232Onto x
      change v (Face j.succ (Cone y u)) = _
      rw [← selectedV7128Natural,e]
      have l (m : Red231 o) : loop232 m (pair232 y u) = m.val (Cone y u) :=
        congrArg m.val (selectedV7232Disk y u)
      have d := selectedV7232Halves (loop232 s) (loop232 t) y u
      fin_cases j
      · exact d.2.trans (l t)
      · change GenLoop.transAt 0 (loop232 s) (loop232 t) (box232 (height232 (Face 1 y)) u) = r.val _
        rw [← a,(selectedV7232Height y).2.1]
        exact l r
      exact d.1.trans (l s)
  exact ⟨v,k⟩

theorem selectedV7235Uncurry (p q : GenLoop (Fin 2) (Loop235 o) (pt235 o))
    (h : uncurry235 p = uncurry235 q) : p = q := by
  apply GenLoop.ext
  intro z
  apply GenLoop.ext
  intro t
  let y : Box235 := ![z 0,z 1,t 0]
  have a : first235 y = z := by funext i; fin_cases i <;> rfl
  have b : last235 y = t := by funext i; fin_cases i; rfl
  have k : p (first235 y) (last235 y) = q (first235 y) (last235 y) :=
    congrArg (fun w : GenLoop (Fin 3) X o => w y) h
  rw [a,b] at k
  exact k

theorem selectedV7235Cone (v : Sim231 (Loop235 o) 3) :
    ∃ u : Sim231 X 4, face231 u 0 = (zero235 o).val ∧
      ∀ y : D 3, ∀ t : I, u (Cone y t) = v y (fun _ => t) := by
  let f : C(D 3 × I,D 4) := ⟨fun z => Cone z.1 z.2,selectedV7232Cone⟩
  have a : Function.Surjective f := by
    intro y
    obtain ⟨z,t,rfl⟩ := selectedV7232Onto y
    exact ⟨(z,t),rfl⟩
  let g : C(D 3 × I,X) := ⟨fun z => v z.1 (fun _ => z.2),continuous_eval.comp
    ((continuous_subtype_val.comp (v.continuous.comp continuous_fst)).prodMk
      (continuous_pi fun _ => continuous_snd))⟩
  obtain ⟨u,e⟩ := selectedV7231Descend f a g (by
    rintro ⟨y,t⟩ ⟨z,w⟩ h
    obtain ⟨rfl,b⟩ := selectedV7232Fibres y z t w h
    rcases b with rfl|rfl
    · exact ((v y).property (fun _ => 0) ⟨0,Or.inl rfl⟩).trans
        ((v z).property (fun _ => 0) ⟨0,Or.inl rfl⟩).symm
    rfl)
  refine ⟨u,?_,fun y t => e (y,t)⟩
  apply ContinuousMap.ext
  intro y
  change u (Face 0 y) = o
  rw [← (selectedV7128Ends y).2]
  exact (e (y,1)).trans ((v y).property (fun _ => 1) ⟨0,Or.inr rfl⟩)

theorem selectedV7235Sum (s t r : Red235 o)
    (a : loop235 r = GenLoop.transAt 0 (loop235 s) (loop235 t)) :
    sphere235 r = sphere235 s + sphere235 t := by
  have k : loop232 (film235 r) = GenLoop.transAt 0 (loop232 (film235 s)) (loop232 (film235 t)) := by
    apply selectedV7235Uncurry
    rw [selectedV7235JoinLoop]
    exact a
  obtain ⟨v,b⟩ := selectedV7235Cap _ _ _ k
  obtain ⟨u,l,e⟩ := selectedV7235Cone v
  let w : Fin 5 → Red235 o := ![zero235 o,zero235 o,t,r,s]
  have m (i : Fin 4) : face231 v i = (film235 (w i.succ)).val := by
    rw [b]
    fin_cases i <;> rfl
  have h (i : Fin 5) : face231 u i = (w i).val := by
    cases i using Fin.cases with
    | zero => exact l
    | succ j =>
      apply ContinuousMap.ext
      intro x
      obtain ⟨y,z,rfl⟩ := selectedV7232Onto x
      change u (Face j.succ (Cone y z)) = _
      rw [← selectedV7128Natural,e]
      exact congrArg (fun f : Sim231 (Loop235 o) 2 => f y (fun _ => z)) (m j)
  have g (i : Fin 5) : Reduced234 o (face231 u i) := by rw [h]; exact (w i).property
  have j (i : Fin 5) : piece235 u g i = w i := Subtype.ext (h i)
  have p := selectedV7235Relation u g
  rw [j,j,j,j,j] at p
  change sphere235 (zero235 o) + sphere235 t + sphere235 s = sphere235 (zero235 o) + sphere235 r at p
  rw [selectedV7235SphereZero,zero_add,zero_add,add_comm] at p
  exact p.symm

theorem selectedV7235ForwardAdd (u v : Pi235 o) :
    forward235 o (u+v) = forward235 o u + forward235 o v := by
  obtain ⟨s,rfl⟩ := selectedV7235Surjective o u
  obtain ⟨t,rfl⟩ := selectedV7235Surjective o v
  obtain ⟨r,a⟩ := selectedV7235Represent (GenLoop.transAt 0 (loop235 s) (loop235 t))
  have k : degree235 s + degree235 t = degree235 r := by
    rw [add_comm]
    apply Additive.toMul.injective
    change (cls235 (loop235 t)).toMul * (cls235 (loop235 s)).toMul = (cls235 (loop235 r)).toMul
    rw [a]
    exact HomotopyGroup.mul_spec
  rw [k,selectedV7235Forward,selectedV7235Forward,selectedV7235Forward]
  exact selectedV7235Sum s t r a

def hur235 (o : X) : Pi235 o →+ H235 X where
  toFun := forward235 o
  map_add' := selectedV7235ForwardAdd
  map_zero' := by
    have e : degree235 (zero235 o) = 0 := rfl
    rw [← e,selectedV7235Forward,selectedV7235SphereZero]

variable (o : X) [SimplyConnectedSpace X] [Subsingleton (Pi232 o)]

theorem selectedV7235Right (x : H235 X) : hur235 o (inverse235 o x) = x := by
  have h : (hur235 o).comp (read235 o) =
      (QuotientAddGroup.mk' (B235 X)).comp (words235 o) := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,read235,selectedV7231Basis,AddMonoidHom.comp_apply,words235,
      selectedV7231Basis]
    exact selectedV7235Forward _
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (B235 X) x
  exact (DFunLike.congr_fun h c.val).trans (selectedV7235Word o c)

def iso235 : Pi235 o ≃+ H235 X where
  toFun := hur235 o
  invFun := inverse235 o
  left_inv := selectedV7235Left o
  right_inv := selectedV7235Right o
  map_add' := map_add (hur235 o)

def hurewicz235 : Pi235 o ≃+ functor235.obj X := (iso235 o).trans (comparison235 X)

theorem selectedV7235Hurewicz :
    ∃ f : Additive (HomotopyGroup.Pi 3 X o) ≃+ functor235.obj X,
      ∀ s : Red235 o, f (degree235 s) = comparison235 X (sphere235 s) :=
  ⟨hurewicz235 o,fun s => congrArg (comparison235 X) (selectedV7235Forward s)⟩

end Homology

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
#print axioms selectedV7235First
#print axioms selectedV7235Last
#print axioms selectedV7235Homotopy
#print axioms selectedV7235JoinLoop
#print axioms selectedV7235Add
#print axioms selectedV7235Tip
#print axioms selectedV7235Read
#print axioms selectedV7235Travel
#print axioms selectedV7235Based
#print axioms selectedV7235Back
#print axioms selectedV7235Rim
#print axioms selectedV7235Line
#print axioms selectedV7235Sub
#print axioms selectedV7235Four
#print axioms selectedV7235Boundary
#print axioms selectedV7235Complex
#print axioms selectedV7235Cycles
#print axioms selectedV7235Onto
#print axioms selectedV7235BoundaryKernel
#print axioms selectedV7235Cut
#print axioms selectedV7235Wall
#print axioms selectedV7235Prism
#print axioms selectedV7235Triangle
#print axioms selectedV7235Tetra
#print axioms selectedV7235Fix
#print axioms selectedV7235Normalize
#print axioms selectedV7235Closed
#print axioms selectedV7235Ball
#print axioms selectedV7235BallOnto
#print axioms selectedV7235Face
#print axioms selectedV7235Family
#print axioms selectedV7235Represent
#print axioms selectedV7235Surjective
#print axioms selectedV7235SphereZero
#print axioms selectedV7235Equal
#print axioms selectedV7235Forward
#print axioms selectedV7235Relation
#print axioms selectedV7235Left
#print axioms selectedV7235Chain
#print axioms selectedV7235Word
#print axioms selectedV7235Cap
#print axioms selectedV7235Uncurry
#print axioms selectedV7235Cone
#print axioms selectedV7235Sum
#print axioms selectedV7235ForwardAdd
#print axioms selectedV7235Right
#print axioms selectedV7235Hurewicz
end
end KUOS.Architecture.QiC60KanV7235
