import KUOS.Architecture.QiC60KanV7_243

/-! Integral four-periodicity by equivariant cap descent.
The cone in degree n uses C_(n+3) and C_n. Its bottom cycle condition
retains the boundary in C₂. Both signs are needed in the induction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d" => boundary236 U
local notation "D₀" => boundary236 X₀

def F244 := selectedV7243BaseUnit.choose
theorem selectedV7244Fixed : turn243 F244.val = F244.val :=
  selectedV7243BaseUnit.choose_spec.1
theorem selectedV7244Square : class242 4 F244 = cyclic242 2 1 :=
  selectedV7243BaseUnit.choose_spec.2

def cap244 (n : ℕ) : C233 (n+4) →+ C233 n :=
  extend231 (X := U) fun s => win242 F244.val s (adv242 n (ix242 (n+4))) •
    B (pack242 s (fun i : Fin (n+1) => ix242 (n+4) i.val))

theorem selectedV7244Pair (W : Co242 n) (c : C233 (n+4)) :
    W (cap244 n c) = aw242 W F244.val c := by
  have h : W.comp (cap244 n) = aw242 W F244.val := by
    apply selectedV7231Ext; intro s
    rw [AddMonoidHom.comp_apply,cap244,selectedV7231Basis,map_zsmul,zsmul_eq_mul,
      Int.cast_id,aw242,selectedV7231Basis,mul_comm]
    rfl
  exact DFunLike.congr_fun h c

theorem selectedV7244Chain (c : C233 (n+5)) :
    d n (cap244 (n+1) c) = cap244 n (d (n+4) c) := by
  have h (W : Co242 n) : del242 (aw242 W F244.val) = aw242 (del242 W) F244.val := by
    apply selectedV7231Ext; intro s
    rw [← selectedV7242Id,selectedV7242Leibniz,selectedV7242AW W _,
      selectedV7242ClosedWin,mul_zero,mul_zero,add_zero,selectedV7242Id]
  apply Finsupp.ext; intro i
  let W : Co242 n := Finsupp.applyAddHom i
  change del242 W (cap244 (n+1) c) = W (cap244 n (d (n+4) c))
  rw [selectedV7244Pair,selectedV7244Pair,← h]; rfl

theorem selectedV7244Turn (c : C233 (n+4)) :
    cap244 n (τ _ c) = τ n (cap244 n c) := by
  apply Finsupp.ext; intro i
  let W : Co242 n := Finsupp.applyAddHom i
  change W (cap244 n (τ _ c)) = turn243 W (cap244 n c)
  rw [selectedV7244Pair,selectedV7244Pair]
  have e := selectedV7243AW W F244.val
  rw [selectedV7244Fixed] at e
  exact DFunLike.congr_fun e c

theorem selectedV7244Detect (v : C233 (n+1)) (h : d n v = 0) (a : power242 _ v = 0) :
    ∃ b, d (n+1) b = v := by
  cases n with
  | zero =>
    rw [selectedV7242D1] at h
    exact ⟨fill235 v,by rw [selectedV7242D2]; exact selectedV7235Fill _ h⟩
  | succ n =>
    obtain ⟨g,P,e⟩ := selectedV7242Raw n
    have t := e v
    rw [a,h,map_zero,zero_zsmul,zero_add] at t
    exact (QuotientAddGroup.eq_zero_iff _).mp t

theorem selectedV7244OddPower (k : ℕ) : power242 (2*k+1) = 0 := by
  unfold power242 form242
  rw [selectedV7242OddRep]
  apply selectedV7231Ext; intro s
  rw [read242,selectedV7231Basis]; rfl

theorem selectedV7244Evaluate (k : ℕ) (v : Cy236 U (2*k+3)) :
    power242 (2*k) (cap244 _ v.val) = power242 (2*k+4) v.val := by
  have h := selectedV7242Product k 2 (unit242 (2*k) 1) F244 1 1
    (selectedV7242Cycle k 1).symm selectedV7244Square
  rw [mul_one,← sub_eq_zero,← map_sub] at h
  obtain ⟨P,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp h
  change del242 (n := 2*k+3) P = aw242 (power242 (2*k)) F244.val - power242 (2*k+4) at t
  have a := DFunLike.congr_fun t v.val
  rw [del242,AddMonoidHom.comp_apply,show d _ v.val = 0 from v.property,map_zero,
    AddMonoidHom.sub_apply,← selectedV7244Pair] at a
  exact sub_eq_zero.mp a.symm

theorem selectedV7244Onto (n : ℕ) (m : ℤ) (h : ∀ k, n = 2*k+1 → m = 0) :
    ∃ c : C233 (n+4), d _ c = 0 ∧ power242 n (cap244 n c) = m := by
  by_cases e : n = 2*(n/2)
  · generalize n/2 = k at e
    subst n
    obtain ⟨v,a,_⟩ := selectedV7242Generator k
    exact ⟨m • v.val,by rw [map_zsmul,show d _ v.val = 0 from v.property,smul_zero],
      by rw [map_zsmul,map_zsmul,selectedV7244Evaluate,a,zsmul_eq_mul,Int.cast_id,mul_one]⟩
  · exact ⟨0,map_zero _,by rw [map_zero,map_zero,h (n/2) (by omega)]⟩

theorem selectedV7244Inject (n : ℕ) (c : C233 (n+4)) (h : d _ c = 0)
    (b : C233 (n+1)) (e : cap244 n c = d _ b) : ∃ v, d _ v = c := by
  apply selectedV7244Detect c h
  by_cases t : n = 2*(n/2)
  · generalize n/2 = k at t
    subst n
    refine (selectedV7244Evaluate k ⟨c,h⟩).symm.trans ?_
    change power242 (2*k) (cap244 _ c) = _
    rw [e]; exact selectedV7242Closed _ _ _
  · have z : power242 (n+4) = 0 := by
      rw [show n+4 = 2*(n/2+2)+1 by omega,selectedV7244OddPower]
    rw [z]; rfl

abbrev E244 (n : ℕ) := C233 (n+3) × C233 n
def strip244 (n : ℕ) : E244 (n+1) →+ E244 n where
  toFun x := (d _ x.1,cap244 n x.1 - d n x.2)
  map_zero' := by simp
  map_add' x y := by simp only [Prod.fst_add,Prod.snd_add,map_add,Prod.mk_add_mk]; congr 1; abel

def closed244 (n : ℕ) (x : E244 n) := d (n+2) x.1 = 0 ∧
  (∀ (k : ℕ) (h : n = k+1), strip244 k (h ▸ x) = 0)

theorem selectedV7244Next (x : E244 (n+1)) :
    closed244 (n+1) x ↔ strip244 n x = 0 := by
  refine ⟨fun h => h.2 n rfl,fun h => ⟨congrArg Prod.fst h,?_⟩⟩
  rintro k e
  cases Nat.succ.inj e
  exact h

theorem selectedV7244Complex (x : E244 (n+1)) : closed244 n (strip244 n x) := by
  refine ⟨selectedV7236Complex _,?_⟩
  rintro k rfl
  apply Prod.ext
  · exact selectedV7236Complex _
  change cap244 k (d _ x.1) - d k (cap244 (k+1) x.1 - d _ x.2) = 0
  rw [map_sub,selectedV7244Chain,selectedV7236Complex,sub_zero,sub_self]

theorem selectedV7244FillOdd (n : ℕ) (w : C233 n) :
    ∃ c : C233 (n+4), d _ c = 0 ∧ power242 n (cap244 n c) = power242 n w :=
  selectedV7244Onto n _ (by rintro k rfl; rw [selectedV7244OddPower]; rfl)

theorem selectedV7244Up (x : E244 (n+1)) (h : closed244 (n+1) x) :
    ∃ y, strip244 (n+1) y = x := by
  have e : cap244 n x.1 = d n x.2 :=
    sub_eq_zero.mp (congrArg Prod.snd ((selectedV7244Next x).mp h))
  obtain ⟨v,a⟩ := selectedV7244Inject n x.1 h.1 x.2 e
  obtain ⟨c,b,j⟩ := selectedV7244FillOdd (n+1) (x.2 - cap244 (n+1) v)
  obtain ⟨w,r⟩ := selectedV7244Detect (cap244 (n+1) (v+c) - x.2) (by
    rw [map_sub,selectedV7244Chain,map_add,a,b,add_zero,e,sub_self]) (by
    rw [map_sub,map_add,map_add,j,map_sub]; abel)
  refine ⟨(v+c,w),Prod.ext ?_ ?_⟩
  · change d _ (v+c) = _; rw [map_add,a,b,add_zero]
  · change cap244 _ (v+c) - d _ w = _; rw [r]; abel

theorem selectedV7244Bottom (w : C233 0) :
    ∃ v : E244 1, strip244 0 v = (0,w) := by
  obtain ⟨c,b,j⟩ := selectedV7244FillOdd 0 w
  have a : power242 0 = aug235 := by
    apply selectedV7231Ext; intro s
    rw [power242,form242,read242,aug235,selectedV7231Basis,selectedV7231Basis]; rfl
  rw [a] at j
  refine ⟨(c,join235 (w - cap244 0 c)),Prod.ext b ?_⟩
  change cap244 0 c - d 0 (join235 _) = w
  rw [selectedV7242D1,selectedV7235Join,map_sub,j,sub_self,zero_smul]; abel

def sign244 (b : Bool) (n : ℕ) : C233 n →+ C233 n :=
  if b then AddMonoidHom.id _ + τ n else AddMonoidHom.id _ - τ n
def cross244 (b : Bool) (n : ℕ) : E244 n →+ E244 n :=
  (sign244 b (n+3)).prodMap (sign244 b n)

theorem selectedV7244Half (b : Bool) (x : C233 n) (h : sign244 b n x = 0) :
    sign244 (!b) n (half238 n x) = x := by
  cases b
  · change x - τ n x = 0 at h
    exact selectedV7240Fixed _ (sub_eq_zero.mp h).symm
  · exact (selectedV7240NormZero _ h).symm

theorem selectedV7244Zero (b : Bool) (x : C233 n) :
    sign244 b n (sign244 (!b) n x) = 0 := by
  cases b
  · change x + τ n x - τ n (x + τ n x) = 0
    rw [map_add,selectedV7235Swap]; abel
  · change x - τ n x + τ n (x - τ n x) = 0
    rw [map_sub,selectedV7235Swap]; abel

theorem selectedV7244Commute (b : Bool) (x : E244 (n+1)) :
    strip244 n (cross244 b _ x) = cross244 b _ (strip244 n x) := by
  cases b <;> apply Prod.ext
  · change d _ (x.1 - τ _ x.1) = d _ x.1 - τ _ (d _ x.1)
    rw [map_sub,selectedV7243Swap]
  · change cap244 _ (x.1 - τ _ x.1) - d _ (x.2 - τ _ x.2) =
      (cap244 _ x.1 - d _ x.2) - τ _ (cap244 _ x.1 - d _ x.2)
    rw [map_sub,map_sub,selectedV7244Turn,selectedV7243Swap,map_sub]; abel
  · change d _ (x.1 + τ _ x.1) = d _ x.1 + τ _ (d _ x.1)
    rw [map_add,selectedV7243Swap]
  · change cap244 _ (x.1 + τ _ x.1) - d _ (x.2 + τ _ x.2) =
      (cap244 _ x.1 - d _ x.2) + τ _ (cap244 _ x.1 - d _ x.2)
    rw [map_add,map_add,selectedV7244Turn,selectedV7243Swap,map_sub]; abel

theorem selectedV7244Third (b : Bool) (v : C233 3) (h : d 2 v = 0)
    (a : sign244 b 3 v = 0) : ∃ z, d 3 (sign244 (!b) 4 z) = v := by
  cases b
  · let t := half238 3 v
    have e : t + τ 3 t = v := selectedV7244Half false v a
    have u : D₀ 2 (dn 3 t) = 0 := by
      rw [selectedV7240Push]
      have r := congrArg (d 2) e
      rw [map_add,selectedV7243Swap,h] at r
      have k := selectedV7240NormZero (d 2 t) r
      exact (congrArg (dn 2) k).trans (selectedV7238Vanish (proj233 2 _))
    rw [selectedV7236Three] at u
    obtain ⟨c,l⟩ := selectedV7238Down _ u
    let z := lift238 4 c
    have j : dn 3 (d 3 z) = dn 3 t := by
      rw [← selectedV7240Push,show dn 4 z = c from selectedV7238Lift _,selectedV7236Four,l]
    refine ⟨z,?_⟩
    change d 3 (z + τ 4 z) = _
    rw [map_add,selectedV7243Swap,selectedV7243Norm _ _ j,e]
  · rw [selectedV7236Three] at h
    obtain ⟨z,k⟩ := selectedV7240AntiThird _ h a
    exact ⟨z,by rw [selectedV7236Four]; exact k⟩

theorem selectedV7244Signed (n : ℕ) (b : Bool) (x : E244 n)
    (h : closed244 n x) (a : cross244 b n x = 0) :
    ∃ y, strip244 n (cross244 (!b) _ y) = x := by
  induction n generalizing b with
  | zero =>
    obtain ⟨v,e⟩ := selectedV7244Third b x.1 h.1 (congrArg Prod.fst a)
    let u : E244 1 := (v,0)
    let w := x.2 - (strip244 0 (cross244 (!b) 1 u)).2
    have t : sign244 b 0 w = 0 := by
      unfold w
      rw [map_sub,selectedV7244Commute,show sign244 b 0 x.2 = 0 from congrArg Prod.snd a]
      change 0 - sign244 b 0 (sign244 (!b) 0 _) = 0
      rw [selectedV7244Zero,sub_zero]
    obtain ⟨y,r⟩ := selectedV7244Bottom (half238 0 w)
    refine ⟨u+y,?_⟩
    rw [map_add,map_add,selectedV7244Commute (!b) y,r]
    apply Prod.ext
    · change d 3 (sign244 (!b) 4 v) + sign244 (!b) 3 0 = x.1
      rw [map_zero,add_zero,e]
    · change _ + sign244 (!b) 0 (half238 0 w) = x.2
      rw [selectedV7244Half b w t]
      unfold w; abel
  | succ n ih =>
    let v : E244 (n+1) := (half238 _ x.1,half238 _ x.2)
    have e : cross244 (!b) _ v = x :=
      Prod.ext (selectedV7244Half b _ (congrArg Prod.fst a))
        (selectedV7244Half b _ (congrArg Prod.snd a))
    have j : cross244 (!b) _ (strip244 n v) = 0 := by
      rw [← selectedV7244Commute,e]; exact (selectedV7244Next _).mp h
    obtain ⟨u,r⟩ := ih (!b) _ (selectedV7244Complex v) j
    rw [Bool.not_not] at r
    obtain ⟨y,l⟩ := selectedV7244Up (v - cross244 b _ u)
      ((selectedV7244Next _).mpr (by rw [map_sub,r,sub_self]))
    have k : cross244 (!b) _ (cross244 b _ u) = 0 := by
      have p := selectedV7244Zero (!b) u.1
      have q := selectedV7244Zero (!b) u.2
      rw [Bool.not_not] at p q
      exact Prod.ext p q
    exact ⟨y,by rw [selectedV7244Commute,l,map_sub,k,sub_zero,e]⟩

def baseCap244 (n : ℕ) := (dn n).comp ((cap244 n).comp (lift238 (n+4)))
theorem selectedV7244Project (c : C233 (n+4)) :
    baseCap244 n (dn _ c) = dn n (cap244 n c) := by
  let t := lift238 _ (dn _ c) - c
  have h : dn _ t = 0 := by unfold t; rw [map_sub,selectedV7238Lift,sub_self]
  have a := selectedV7240NormZero t (selectedV7238Norm _ h)
  have b : dn n (cap244 n t) = 0 := by
    rw [a,map_sub,selectedV7244Turn,map_sub,selectedV7243Down,sub_self]
  unfold t at b
  rw [map_sub,map_sub] at b
  exact sub_eq_zero.mp b

theorem selectedV7244BaseChain (c : Ch231 X₀ (n+5)) :
    D₀ n (baseCap244 (n+1) c) = baseCap244 n (D₀ (n+4) c) := by
  have h (v : C233 (n+5)) :
      D₀ n (baseCap244 (n+1) (dn _ v)) = baseCap244 n (D₀ (n+4) (dn _ v)) := by
    rw [selectedV7244Project,selectedV7240Push,selectedV7244Chain,selectedV7240Push,
      selectedV7244Project]
  simpa only [selectedV7238Lift] using h (lift238 _ c)

theorem selectedV7244Cone (v : Ch231 X₀ (n+4)) (w : Ch231 X₀ (n+1))
    (h : D₀ _ v = 0) (e : baseCap244 n v = D₀ _ w) :
    ∃ y : Ch231 X₀ (n+5), ∃ z : Ch231 X₀ (n+2),
      D₀ _ y = v ∧ baseCap244 (n+1) y - D₀ _ z = w := by
  let x : E244 (n+1) := (lift238 _ v,lift238 _ w)
  have a : dn _ x.1 = v := selectedV7238Lift _
  have b : dn _ x.2 = w := selectedV7238Lift _
  have s : dn _ (d _ x.1) = 0 := by rw [← selectedV7240Push,a,h]
  have t : dn _ (cap244 n x.1 - d n x.2) = 0 := by
    rw [map_sub,← selectedV7244Project,← selectedV7240Push,a,b,e,sub_self]
  have m : closed244 (n+1) (cross244 true _ x) := by
    rw [selectedV7244Next,selectedV7244Commute]
    exact Prod.ext (selectedV7238Norm _ s) (selectedV7238Norm _ t)
  have k : cross244 false _ (cross244 true _ x) = 0 :=
    Prod.ext (selectedV7244Zero false x.1) (selectedV7244Zero false x.2)
  obtain ⟨y,r⟩ := selectedV7244Signed _ false _ m k
  rw [selectedV7244Commute] at r
  have j (i : ℕ) (p q : C233 i) (u : sign244 true i p = sign244 true i q) : dn i p = dn i q := by
    have l : norm235 i (p-q) = 0 := by
      change sign244 true i (p-q) = 0
      rw [map_sub,u,sub_self]
    have o := selectedV7240NormZero _ l
    apply sub_eq_zero.mp
    rw [← map_sub,o,map_sub,selectedV7243Down,sub_self]
  refine ⟨dn _ y.1,dn _ y.2,?_,?_⟩
  · rw [selectedV7240Push,← a]
    exact j _ _ _ (congrArg Prod.fst r)
  · rw [selectedV7244Project,selectedV7240Push,← map_sub,← b]
    exact j _ _ _ (congrArg Prod.snd r)

def shift244 (n : ℕ) : Cy236 X₀ (n+4) →+ Cy236 X₀ n where
  toFun v := ⟨baseCap244 (n+1) v.val,by
    change D₀ n _ = 0
    rw [selectedV7244BaseChain,show D₀ _ v.val = 0 from v.property,map_zero]⟩
  map_zero' := Subtype.ext (map_zero _)
  map_add' _ _ := Subtype.ext (map_add _ _ _)

def trace244 (n : ℕ) := (val243 X₀ n).comp (shift244 n)
theorem selectedV7244Kernel (n : ℕ) : (trace244 n).ker = Bd236 X₀ (n+4) := by
  ext v
  change val243 X₀ n (shift244 n v) = 0 ↔ ∃ b, D₀ (n+5) b = v.val
  rw [selectedV7243Zero]
  constructor
  · rintro ⟨w,h⟩
    obtain ⟨y,z,e,_⟩ := selectedV7244Cone v.val w v.property h.symm
    exact ⟨y,e⟩
  · rintro ⟨b,e⟩
    exact ⟨baseCap244 (n+2) b,by rw [selectedV7244BaseChain,e]; rfl⟩

theorem selectedV7244Surjective (n : ℕ) : Function.Surjective (trace244 n) := by
  intro x
  obtain ⟨c,rfl⟩ := (comparison236 _ _).surjective x
  obtain ⟨w,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 X₀ n) c
  obtain ⟨y,z,e,t⟩ := selectedV7244Cone (n := n) 0 w.val (map_zero _)
    ((map_zero _).trans (show D₀ _ w.val = 0 from w.property).symm)
  let u : Cy236 X₀ (n+4) := ⟨y,e⟩
  refine ⟨u,?_⟩
  change val243 X₀ n (shift244 n u) = val243 X₀ n w
  rw [← sub_eq_zero,← map_sub,selectedV7243Zero]
  refine ⟨z,?_⟩
  change D₀ _ z = baseCap244 _ y - w.val
  rw [← t]; abel

def period244 (n : ℕ) : (functor236 (n+4)).obj X₀ ≃+ (functor236 n).obj X₀ :=
  (comparison236 _ _).symm.trans (show H236 X₀ (n+4) ≃+ (functor236 n).obj X₀ by
    unfold H236
    rw [← selectedV7244Kernel]
    exact QuotientAddGroup.quotientKerEquivOfSurjective _ (selectedV7244Surjective n))

theorem selectedV7244Period (n : ℕ) :
    Nonempty ((functor236 (n+4)).obj X₀ ≃+ (functor236 n).obj X₀) := ⟨period244 n⟩

theorem selectedV7244Seven : Subsingleton ((functor236 6).obj X₀) := by
  have h : Subsingleton ((functor236 2).obj X₀) := selectedV7238Integral.2
  exact ⟨fun x y => (period244 2).injective (h.elim _ _)⟩

theorem selectedV7244Eight : Nonempty ((functor236 7).obj X₀ ≃+ ℤ) :=
  ⟨(period244 3).trans down241⟩

section Diagonal
/- Simplicial Borel construction. A simplex is a word in C₂ and a
singular simplex upstairs, with the leading vertex in the identity
sheet. The first face changes the sheet and transports the sign line.
The normalized base filtration counts nonidentity edges. -/
local notation "M₀" => _root_.stdSimplex.map
def atZero244 (F : Co242 0) (s : Sim231 U n) (i : Fin (n+1)) :=
  F (B (pack242 s ![i]))
def atOne244 (F : Co242 1) (s : Sim231 U n) (i j : Fin (n+1)) :=
  F (B (pack242 s ![i,j]))
def atTwo244 (F : Co242 2) (s : Sim231 U n) (i j k : Fin (n+1)) :=
  F (B (pack242 s ![i,j,k]))

theorem selectedV7244Pack (s : Sim231 U n) (f : Fin (p+1) → Fin (n+1))
    (g : Fin (q+1) → Fin (p+1)) (l : Fin (q+1) → Fin (n+1)) (e : f ∘ g = l) :
    pack242 (pack242 s f) g = pack242 s l := by
  subst l
  apply ContinuousMap.ext; intro z
  change s (M₀ f (M₀ g z)) = s (M₀ (f ∘ g) z)
  rw [_root_.stdSimplex.map_comp_apply]

theorem selectedV7244DZero (F : Co242 0) (s : Sim231 U n) (i j : Fin (n+1)) :
    del242 F (B (pack242 s ![i,j])) =
      atZero244 F s j - atZero244 F s i := by
  rw [del242,AddMonoidHom.comp_apply,selectedV7242D1,bd235,selectedV7231Basis]
  rw [selectedV7242Pack _ _ 0,show ![i,j] ∘ (0 : Fin 2).succAbove = ![j] by
    funext u; fin_cases u; rfl]
  rw [selectedV7242Pack _ _ 1,show ![i,j] ∘ (1 : Fin 2).succAbove = ![i] by
    funext u; fin_cases u; rfl]
  simp only [atZero244,map_sub]
  

theorem selectedV7244DOne (F : Co242 1) (s : Sim231 U n) (i j k : Fin (n+1)) :
    del242 F (B (pack242 s ![i,j,k])) =
      atOne244 F s j k - atOne244 F s i k + atOne244 F s i j := by
  rw [del242,AddMonoidHom.comp_apply,selectedV7242D2,dTwo231,selectedV7231Basis]
  rw [selectedV7242Pack _ _ 0,show ![i,j,k] ∘ (0 : Fin 3).succAbove = ![j,k] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 1,show ![i,j,k] ∘ (1 : Fin 3).succAbove = ![i,k] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 2,show ![i,j,k] ∘ (2 : Fin 3).succAbove = ![i,j] by
    funext u; fin_cases u <;> rfl]
  simp only [atOne244,map_add,map_sub]
  abel

theorem selectedV7244DTwo (F : Co242 2) (s : Sim231 U n) (i j k l : Fin (n+1)) :
    del242 F (B (pack242 s ![i,j,k,l])) =
      atTwo244 F s j k l - atTwo244 F s i k l + atTwo244 F s i j l - atTwo244 F s i j k := by
  rw [del242,AddMonoidHom.comp_apply,selectedV7236Three,dThree231,selectedV7231Basis]
  rw [selectedV7242Pack _ _ 0,show ![i,j,k,l] ∘ (0 : Fin 4).succAbove = ![j,k,l] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 1,show ![i,j,k,l] ∘ (1 : Fin 4).succAbove = ![i,k,l] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 2,show ![i,j,k,l] ∘ (2 : Fin 4).succAbove = ![i,j,l] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 3,show ![i,j,k,l] ∘ (3 : Fin 4).succAbove = ![i,j,k] by
    funext u; fin_cases u <;> rfl]
  simp only [atTwo244,map_add,map_sub]
  abel

abbrev Sheet244 := Bool → Bool → Co242 2

def diagonal244 (C : Sheet244) (r : ℤ) :=
  ∀ (n : ℕ) (s : Sim231 U n) (a b c e : Fin (n+1)) (i j k : Bool),
    atTwo244 (act243 i (C j k)) s b c e - atTwo244 (C (xor i j) k) s a c e +
      atTwo244 (C i (xor j k)) s a b e - atTwo244 (C i j) s a b c =
        if i && j && k then r else 0

def assemble244 (W : Co242 2) (L : Bool → Co242 1) (A : Bool → Bool → Co242 0) :
    Sheet244 := fun i j => extend231 (X := U) fun s =>
      W (B s) + atOne244 (L i) s 1 2 + atZero244 (A i j) s 2

theorem selectedV7244Assemble (W : Co242 2) (L : Bool → Co242 1) (A : Bool → Bool → Co242 0)
    (i j : Bool) (s : Sim231 U n) (a b c : Fin (n+1)) :
    atTwo244 (assemble244 W L A i j) s a b c =
      atTwo244 W s a b c + atOne244 (L i) s b c + atZero244 (A i j) s c := by
  simp only [atTwo244,assemble244,selectedV7231Basis,atOne244,atZero244]
  rw [selectedV7244Pack _ _ _ ![b,c] (by funext u; fin_cases u <;> rfl),
    selectedV7244Pack _ _ _ ![c] (by funext u; fin_cases u; rfl)]

theorem selectedV7244Act (W : Co242 2) (L : Bool → Co242 1) (A : Bool → Bool → Co242 0)
    (i j k : Bool) (s : Sim231 U n) (b c e : Fin (n+1)) :
    atTwo244 (act243 i (assemble244 W L A j k)) s b c e =
      atTwo244 (act243 i W) s b c e + atOne244 (act243 i (L j)) s c e +
        atZero244 (act243 i (A j k)) s e := by
  cases i
  · exact selectedV7244Assemble _ _ _ _ _ _ _ _ _
  · have h := selectedV7244Assemble W L A j k (deck233.hom.comp s) b c e
    simp only [act243,if_true,atTwo244,atOne244,atZero244,AddMonoidHom.neg_apply,
      turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis]
    exact (congrArg Neg.neg h).trans (by abel)

theorem selectedV7244AW (W : closed242 2) (L : Bool → Co242 1) (A : Bool → Bool → Co242 0)
    (r : ℤ) (h : normBar243 L A) (t : filtered243 W.val L A (r • aug235)) :
    assemble244 W.val L A false false = W.val ∧ diagonal244 (assemble244 W.val L A) r := by
  constructor
  · apply selectedV7231Ext; intro s
    simp only [assemble244,selectedV7231Basis,h.1,h.2.1,atOne244,atZero244,
      AddMonoidHom.zero_apply,add_zero]
  intro n s a b c e i j k
  rw [selectedV7244Act,selectedV7244Assemble,selectedV7244Assemble,selectedV7244Assemble]
  have h₀ := DFunLike.congr_fun t.1 (B (pack242 s ![a,b,c,e]))
  have h₁ := DFunLike.congr_fun (t.2.1 i) (B (pack242 s ![b,c,e]))
  have h₂ := DFunLike.congr_fun (t.2.2.1 i j) (B (pack242 s ![c,e]))
  have h₃ := DFunLike.congr_fun (t.2.2.2 i j k) (B (pack242 s ![e]))
  rw [selectedV7244DTwo,AddMonoidHom.zero_apply] at h₀
  rw [AddMonoidHom.sub_apply,selectedV7244DOne,AddMonoidHom.zero_apply] at h₁
  rw [AddMonoidHom.add_apply,selectedV7244DZero,AddMonoidHom.zero_apply] at h₂
  rw [apply_ite (fun f : Co242 0 => f (B (pack242 s ![e]))),AddMonoidHom.smul_apply,aug235,selectedV7231Basis,zsmul_eq_mul,
    Int.cast_id,mul_one,AddMonoidHom.zero_apply] at h₃
  simp only [barOne243,barTwo243,barThree243,AddMonoidHom.add_apply,AddMonoidHom.sub_apply,
    atTwo244,atOne244,atZero244] at h₀ h₁ h₂ h₃ ⊢
  linear_combination h₀ + h₁ + h₂ + h₃

def shuffle244 (C : Sheet244) : Co242 1 := extend231 (X := U) fun s =>
  atTwo244 (C true false) s 0 0 1 - atTwo244 (C false true) s 0 1 1
def corner244 (C : Sheet244) : Co242 0 := extend231 (X := U) fun s =>
  atTwo244 (C true true) s 0 0 0 + atTwo244 (C false false) s 0 0 0

theorem selectedV7244Identity (s : Sim231 U n) (f : Fin (n+1) → Fin (n+1)) (e : f = id) :
    pack242 s f = s := by
  subst f
  apply ContinuousMap.ext; intro y
  change s (M₀ id y) = _
  rw [_root_.stdSimplex.map_id_apply]

theorem selectedV7244Shuffle (C : Sheet244) (s : Sim231 U n) (i j : Fin (n+1)) :
    atOne244 (shuffle244 C) s i j =
      atTwo244 (C true false) s i i j - atTwo244 (C false true) s i j j := by
  simp only [atOne244,shuffle244,selectedV7231Basis,atTwo244]
  rw [selectedV7244Pack _ _ _ ![i,i,j] (by funext u; fin_cases u <;> rfl),
    selectedV7244Pack _ _ _ ![i,j,j] (by funext u; fin_cases u <;> rfl)]

theorem selectedV7244Corner (C : Sheet244) (s : Sim231 U n) (i : Fin (n+1)) :
    atZero244 (corner244 C) s i =
      atTwo244 (C true true) s i i i + atTwo244 (C false false) s i i i := by
  simp only [atZero244,corner244,selectedV7231Basis,atTwo244]
  rw [selectedV7244Pack _ _ _ ![i,i,i] (by funext u; fin_cases u <;> rfl)]

theorem selectedV7244DeckPack (s : Sim231 U n) (f : Fin (p+1) → Fin (n+1)) :
    pack242 (deck233.hom.comp s) f = deck233.hom.comp (pack242 s f) := rfl

theorem selectedV7244Back (C : Sheet244) (r : ℤ) (h : diagonal244 C r) (W : closed242 2)
    (w : C false false = W.val) :
    total243 (W.val,-shuffle244 C,corner244 C) = last243 (-r) := by
  simp only [total243,last243,Prod.mk.injEq,sub_eq_zero]
  refine ⟨AddMonoidHom.ext fun c => W.property c,?_,?_,?_⟩
  · apply selectedV7231Ext; intro s
    have iden : pack242 s ![0,1,2] = s := selectedV7244Identity s _ (by funext u; fin_cases u <;> rfl)
    have e0 := h 2 s 0 0 1 2 true false false
    have e1 := h 2 s 0 1 1 2 false true false
    have e2 := h 2 s 0 1 2 2 false false true
    simp [act243,atTwo244,turn243,swap233,selectedV7231Basis,iden] at e0 e1 e2
    have t := selectedV7244DOne (shuffle244 C) s 0 1 2
    rw [iden,selectedV7244Shuffle,selectedV7244Shuffle,selectedV7244Shuffle] at t
    rw [← w,N243,AddMonoidHom.add_apply,show del242 (-shuffle244 C) = -del242 (shuffle244 C) from rfl,
      AddMonoidHom.neg_apply,t]
    simp only [atTwo244,turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis]
    linarith only [e0,e1,e2]
  · apply selectedV7231Ext; intro s
    have iden : pack242 s ![0,1] = s := selectedV7244Identity s _ (by funext u; fin_cases u <;> rfl)
    have e0 := h 1 s 0 0 0 1 true true false
    have e1 := h 1 s 0 0 1 1 true false true
    have e2 := h 1 s 0 1 1 1 false true true
    have e3 := h 1 s 0 0 0 1 false false false
    have e4 := h 1 s 0 1 1 1 false false false
    simp [act243,atTwo244,turn243,swap233,selectedV7231Basis] at e0 e1 e2 e3 e4
    have t := selectedV7244DZero (corner244 C) s 0 1
    rw [iden,selectedV7244Corner,selectedV7244Corner] at t
    rw [t]
    simp only [M243,turn243,AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,AddMonoidHom.neg_apply,
      swap233,selectedV7231Basis,shuffle244,atTwo244]
    rw [← selectedV7244DeckPack] at e0 e1
    linarith! only [e0,e1,e2,e3,e4]
  · apply selectedV7231Ext; intro s
    have e0 := h 0 s 0 0 0 0 true true true
    have e1 := h 0 s 0 0 0 0 false false true
    have e2 := h 0 s 0 0 0 0 true false false
    simp [act243,atTwo244,turn243,swap233,selectedV7231Basis] at e0 e1 e2
    simp only [N243,turn243,AddMonoidHom.comp_apply,AddMonoidHom.add_apply,swap233,
      selectedV7231Basis,corner244,atTwo244,AddMonoidHom.smul_apply,aug235,zsmul_eq_mul,Int.cast_id]
    rw [← selectedV7244DeckPack] at e0 e2
    linarith! only [e0,e1,e2]

theorem selectedV7244Comparison (W : closed242 2) (r : ℤ) :
    (∃ C : Sheet244, C false false = W.val ∧ diagonal244 C r) ↔
      (∃ L A, normBar243 L A ∧ filtered243 W.val L A (r • aug235)) := by
  constructor
  · rintro ⟨C,w,h⟩
    rw [selectedV7243BarPage]
    have t := selectedV7244Back C r h W w
    rw [last243,neg_smul] at t
    exact ⟨_,_,t⟩
  · rintro ⟨L,A,h,t⟩
    exact ⟨_,selectedV7244AW W L A r h t⟩

theorem selectedV7244Dthree (W : closed242 2) (r : ℤ) :
    (∃ C : Sheet244, C false false = W.val ∧ diagonal244 C r) ↔
      r • postnikov207 = edgeMap243 (class242 2 W) :=
  (selectedV7244Comparison W r).trans (selectedV7243BarDifferential W r)
end Diagonal

section Dual
local notation "C₀" => Ch231 X₀
abbrev Pair244 (n : ℕ) := C₀ (n+3) × C₀ n
def line244 (n : ℕ) : Pair244 (n+1) →+ Pair244 n where
  toFun x := (D₀ _ x.1,baseCap244 n x.1 - D₀ n x.2)
  map_zero' := by simp
  map_add' x y := by simp only [Prod.fst_add,Prod.snd_add,map_add,Prod.mk_add_mk]; congr 1; abel

theorem selectedV7244Line (x : Pair244 (n+2)) : line244 n (line244 _ x) = 0 := by
  apply Prod.ext
  · exact selectedV7236Complex _
  change baseCap244 n (D₀ _ x.1) - D₀ n (baseCap244 (n+1) x.1 - D₀ _ x.2) = 0
  rw [map_sub,selectedV7244BaseChain,selectedV7236Complex,sub_zero,sub_self]

theorem selectedV7244Lift (P : Pair244 n →+ Pair244 n)
    (h : ∀ v, ∃ x, line244 n x = P v) :
    ∃ J : Pair244 n →+ Pair244 (n+1), ∀ x, line244 n (J x) = P x := by
  choose f e using h
  let A : C₀ (n+3) →+ Pair244 (n+1) := extend231 (X := X₀) fun s => f (basis231 s,0)
  let B' : C₀ n →+ Pair244 (n+1) := extend231 (X := X₀) fun s => f (0,basis231 s)
  have a : (line244 n).comp A = P.comp (AddMonoidHom.inl _ _) := by
    apply selectedV7231Ext; intro s
    unfold A; rw [AddMonoidHom.comp_apply,selectedV7231Basis]; exact e _
  have b : (line244 n).comp B' = P.comp (AddMonoidHom.inr _ _) := by
    apply selectedV7231Ext; intro s
    unfold B'; rw [AddMonoidHom.comp_apply,selectedV7231Basis]; exact e _
  refine ⟨A.coprod B',?_⟩
  intro x
  change line244 n (A x.1 + B' x.2) = P x
  rw [map_add,show line244 n (A x.1) = P (x.1,0) from DFunLike.congr_fun a _,
    show line244 n (B' x.2) = P (0,x.2) from DFunLike.congr_fun b _,← map_add]
  simp

theorem selectedV7244Split (n : ℕ) :
    ∃ J : Pair244 n →+ Pair244 (n+1), ∀ x, line244 n (J (line244 n x)) = line244 n x := by
  induction n with
  | zero =>
    obtain ⟨R,h⟩ := selectedV7241Retract X₀ 2
    let P : Pair244 0 →+ Pair244 0 := ((Cy236 X₀ 2).subtype.comp R).prodMap (AddMonoidHom.id _)
    have a (x : Pair244 0) : ∃ y, line244 0 y = P x := by
      obtain ⟨v,e⟩ := selectedV7238Down (R x.1).val (by rw [← selectedV7236Three]; exact (R x.1).property)
      obtain ⟨u,k⟩ := selectedV7244Bottom (lift238 _ (x.2 - baseCap244 0 v))
      have b : d 3 u.1 = 0 := congrArg Prod.fst k
      have c : cap244 0 u.1 - d 0 u.2 = lift238 _ (x.2 - baseCap244 0 v) := congrArg Prod.snd k
      refine ⟨(v + dn 4 u.1,dn 1 u.2),Prod.ext ?_ ?_⟩
      · change D₀ 3 (v + dn 4 u.1) = (R x.1).val
        rw [map_add,selectedV7240Push,b,map_zero,add_zero,selectedV7236Four,e]
      · change baseCap244 0 (v + dn 4 u.1) - D₀ 0 (dn 1 u.2) = x.2
        rw [map_add,selectedV7244Project,selectedV7240Push,add_sub_assoc,← map_sub,c,selectedV7238Lift]
        abel
    obtain ⟨J,j⟩ := selectedV7244Lift P a
    refine ⟨J,fun x => (j _).trans (Prod.ext ?_ rfl)⟩
    exact congrArg Subtype.val (h ⟨D₀ 3 x.1,selectedV7236Complex _⟩)
  | succ n ih =>
    obtain ⟨K,h⟩ := ih
    let P := AddMonoidHom.id _ - K.comp (line244 n)
    have a (x : Pair244 (n+1)) : ∃ y, line244 (n+1) y = P x := by
      have b : line244 n (P x) = 0 := by
        change line244 n (x - K (line244 n x)) = 0
        rw [map_sub,h,sub_self]
      obtain ⟨y,z,e,t⟩ := selectedV7244Cone (P x).1 (P x).2 (congrArg Prod.fst b)
        (sub_eq_zero.mp (congrArg Prod.snd b))
      exact ⟨(y,z),Prod.ext e t⟩
    obtain ⟨J,j⟩ := selectedV7244Lift P a
    refine ⟨J,fun x => (j _).trans ?_⟩
    change line244 (n+1) x - K (line244 n (line244 (n+1) x)) = _
    rw [selectedV7244Line,map_zero,sub_zero]

variable {G : Type} [AddCommGroup G]
theorem selectedV7244Dual (W : Pair244 (n+1) →+ G)
    (h : ∀ y, W (line244 (n+1) y) = 0) :
    ∃ P : Pair244 n →+ G, ∀ x, W x = P (line244 n x) := by
  obtain ⟨J,j⟩ := selectedV7244Split n
  refine ⟨W.comp J,fun x => ?_⟩
  let v := x - J (line244 n x)
  have b : line244 n v = 0 := by unfold v; rw [map_sub,j,sub_self]
  obtain ⟨y,z,e,t⟩ := selectedV7244Cone v.1 v.2 (congrArg Prod.fst b)
    (sub_eq_zero.mp (congrArg Prod.snd b))
  have u : line244 _ (y,z) = v := Prod.ext e t
  have r := h (y,z)
  rw [u,show v = x - J (line244 n x) from rfl,map_sub] at r
  exact sub_eq_zero.mp r

theorem selectedV7244CupOnto (W : C₀ (n+4) →+ G) (h : ∀ y, W (D₀ _ y) = 0) :
    ∃ (A : C₀ n →+ G) (Q : C₀ (n+3) →+ G), (∀ y, A (D₀ n y) = 0) ∧
      ∀ x, W x = A (baseCap244 n x) + Q (D₀ _ x) := by
  let dualMap : Pair244 (n+1) →+ G := W.comp (AddMonoidHom.fst _ _)
  obtain ⟨P,e⟩ := selectedV7244Dual dualMap (fun y => h y.1)
  refine ⟨P.comp (AddMonoidHom.inr _ _),P.comp (AddMonoidHom.inl _ _),?_,?_⟩
  · intro y
    have b := e (0,y)
    change W 0 = P (D₀ _ 0,baseCap244 n 0 - D₀ _ y) at b
    rw [map_zero,map_zero,map_zero,zero_sub] at b
    change P (0,D₀ n y) = 0
    rw [← neg_eq_zero,← map_neg P,Prod.neg_mk,neg_zero]; exact b.symm
  · intro x
    have b := e (x,0)
    change W x = P (D₀ _ x,baseCap244 n x - D₀ n 0) at b
    change W x = P (0,baseCap244 n x) + P (D₀ _ x,0)
    rw [b,← map_add]; simp

theorem selectedV7244CupInject (A : C₀ (n+1) →+ G) (h : ∀ y, A (D₀ _ y) = 0)
    (Q : C₀ (n+4) →+ G) (e : ∀ x, A (baseCap244 (n+1) x) = Q (D₀ _ x)) :
    ∃ R : C₀ n →+ G, ∀ y, A y = R (D₀ _ y) := by
  let W : Pair244 (n+1) →+ G :=
    Q.comp (AddMonoidHom.fst _ _) - A.comp (AddMonoidHom.snd _ _)
  have a (y : Pair244 (n+2)) : W (line244 _ y) = 0 := by
    change Q (D₀ _ y.1) - A (baseCap244 (n+1) y.1 - D₀ _ y.2) = 0
    rw [map_sub,e,h,sub_zero,sub_self]
  obtain ⟨P,k⟩ := selectedV7244Dual W a
  refine ⟨P.comp (AddMonoidHom.inr _ _),fun y => ?_⟩
  have b := k (0,y)
  change Q 0 - A y = P (D₀ _ 0,baseCap244 n 0 - D₀ _ y) at b
  rw [map_zero,zero_sub,map_zero,map_zero,zero_sub] at b
  change A y = P (0,D₀ _ y)
  rw [← neg_inj,← map_neg P,Prod.neg_mk,neg_zero]; exact b

theorem selectedV7244Cup (A : C₀ n →+ ℤ) (s : Sim231 U (n+4)) :
    A (baseCap244 n (dn _ (B s))) =
      A (dn n (B (pack242 s (fun i : Fin (n+1) => ix242 (n+4) i.val)))) *
        win242 F244.val s (adv242 n (ix242 (n+4))) := by
  rw [selectedV7244Project,cap244,selectedV7231Basis,map_zsmul,map_zsmul,zsmul_eq_mul,
    Int.cast_id,mul_comm]
end Dual

section Faces
local notation "Z" => (SSet.toTop.obj K208)
def run244 : List I → Z → Cover230
  | [],x => deck233.hom (inc209 x)
  | t :: ts,x => deck233.hom (bridge239 t (run244 ts x))

def eval244 (ts : List I) (x : Z) := red209 (run244 ts x)

theorem selectedV7244List (k : ℕ) (t : Fin k → I) (x : Z) :
    run244 (List.ofFn t) x = cube243 k t x := by
  induction k with
  | zero => rw [List.ofFn_zero]; rfl
  | succ k ih => rw [List.ofFn_succ,run244,cube243,ih]

theorem selectedV7244Motion (k : ℕ) (t : Fin k → I) (x : Z) :
    eval244 (List.ofFn t) x = motion243 k t x := by
  rw [eval244,selectedV7244List]; rfl

theorem selectedV7244Cut (p q : List I) (x : Z) :
    run244 (p ++ 1 :: q) x = run244 p (eval244 q x) := by
  induction p with
  | nil => rw [List.nil_append,run244,run244,Path.target]; rfl
  | cons t p ih => rw [List.cons_append,run244,ih,run244]

theorem selectedV7244Collapse (p q : List I) (x : Z) :
    run244 (p ++ 0 :: 0 :: q) x = run244 (p ++ q) x := by
  induction p with
  | nil =>
    rw [List.nil_append,List.nil_append,run244,run244,Path.source]
    exact selectedV7239Involution _
  | cons t p ih => rw [List.cons_append,List.cons_append,run244,ih,run244]

inductive Tree244
  | leaf
  | node (l : Tree244) (u : I) (r : Tree244)

def gaps244 : Tree244 → List I
  | .leaf => []
  | .node l u r => gaps244 l ++ u :: gaps244 r

theorem selectedV7244Rotation (l m r : Tree244) (u v : I) :
    gaps244 (.node (.node l u m) v r) = gaps244 (.node l u (.node m v r)) := by
  simp [gaps244]

theorem selectedV7244Graft (l r : Tree244) (x : Z) :
    eval244 (gaps244 (.node l 1 r)) x = eval244 (gaps244 l) (eval244 (gaps244 r) x) := by
  rw [eval244,gaps244,selectedV7244Cut]; rfl

theorem selectedV7244Multiple (p q r : List I) (x : Z) :
    eval244 ((p ++ 1 :: q) ++ 1 :: r) x = eval244 p (eval244 q (eval244 r x)) := by
  rw [eval244,selectedV7244Cut,selectedV7244Cut]; rfl

theorem selectedV7244Continuous (n : ℕ) :
    Continuous (fun y : (Fin n → I) × Z => eval244 (List.ofFn y.1) y.2) := by
  simp only [selectedV7244Motion]
  exact red209.continuous.comp (selectedV7243Continuous n)
end Faces

section Filtration
def residual244 (C : Sheet244) (s : Sim231 U n)
    (a b c e : Fin (n+1)) (i j k : Bool) :=
  atTwo244 (act243 i (C j k)) s b c e - atTwo244 (C (xor i j) k) s a c e +
    atTwo244 (C i (xor j k)) s a b e - atTwo244 (C i j) s a b c

def third244 (C : Sheet244) :=
  ∀ (n : ℕ) (s : Sim231 U n) (a b c e : Fin (n+1)) (i j k : Bool),
    (i && j && k) = false → residual244 C s a b c e i j k = 0

theorem selectedV7244Twice (W : Co242 2) (s : Sim231 U n) (a b c : Fin (n+1)) :
    atTwo244 (act243 true W) (deck233.hom.comp s) a b c = -atTwo244 W s a b c := by
  have t : τ 2 (B (pack242 s ![a,b,c])) = B (pack242 (deck233.hom.comp s) ![a,b,c]) := by
    rw [swap233,selectedV7231Basis]; rfl
  change -W (τ 2 (B (pack242 (deck233.hom.comp s) ![a,b,c]))) = _
  rw [← t,selectedV7235Swap]; rfl

theorem selectedV7244Once (W : Co242 2) (s : Sim231 U n) (a b c : Fin (n+1)) :
    atTwo244 (act243 true W) s a b c = -atTwo244 W (deck233.hom.comp s) a b c := by
  change -W (τ 2 (B (pack242 s ![a,b,c]))) = _
  rw [swap233,selectedV7231Basis]; rfl

def top244 (C : Sheet244) (s : Sim231 U n) (a b c e : Fin (n+1)) :=
  residual244 C s a b c e true true true

theorem selectedV7244Faces (C : Sheet244) (h : third244 C) (s : Sim231 U n)
    (a b c e f : Fin (n+1)) :
    top244 C s b c e f = top244 C s a c e f ∧
    top244 C s a c e f = top244 C s a b e f ∧
    top244 C s a b e f = top244 C s a b c f ∧
    top244 C s a b c f = top244 C s a b c e := by
  refine ⟨?_,?_,?_,?_⟩
  · have h0 := h _ s a b e f false false true rfl
    have h1 := h _ s a b c f false true false rfl
    have h2 := h _ s a b c e false true true rfl
    simp [top244,residual244,selectedV7244Once,
      show ∀ W : Co242 2, act243 false W = W from fun _ => rfl] at h0 h1 h2 ⊢
    linarith only [h0,h1,h2]
  · have h0 := h _ (deck233.hom.comp s) b c e f false true true rfl
    have h1 := h _ s a b c f true false false rfl
    have h2 := h _ s a b c e true false true rfl
    simp [top244,residual244,selectedV7244Once,
      show ∀ W : Co242 2, act243 false W = W from fun _ => rfl] at h0 h1 h2 ⊢
    linarith only [h0,h1,h2]
  · have h0 := h _ (deck233.hom.comp s) b c e f true false true rfl
    have h1 := h _ s a c e f false false true rfl
    have h2 := h _ s a b c e true true false rfl
    rw [residual244,selectedV7244Twice] at h0
    simp [top244,residual244,selectedV7244Once,
      show ∀ W : Co242 2, act243 false W = W from fun _ => rfl] at h0 h1 h2 ⊢
    linarith only [h0,h1,h2]
  · have h0 := h _ (deck233.hom.comp s) b c e f true true false rfl
    have h1 := h _ s a c e f false true false rfl
    have h2 := h _ s a b e f true false false rfl
    rw [residual244,selectedV7244Twice] at h0
    simp [top244,residual244,selectedV7244Once,
      show ∀ W : Co242 2, act243 false W = W from fun _ => rfl] at h0 h1 h2 ⊢
    linarith only [h0,h1,h2]

def scalar244 (C : Sheet244) : Co242 0 :=
  extend231 (X := U) fun s => top244 C s 0 0 0 0

theorem selectedV7244Scalar (C : Sheet244) (s : Sim231 U n) (a : Fin (n+1)) :
    atZero244 (scalar244 C) s a = top244 C s a a a a := by
  rw [atZero244,scalar244,selectedV7231Basis]
  simp only [top244,residual244,atTwo244]
  rw [selectedV7244Pack _ _ _ ![a,a,a] (by funext u; fin_cases u <;> rfl)]

theorem selectedV7244Constant (C : Sheet244) (h : third244 C) :
    diagonal244 C (scalar244 C (B root235)) := by
  have eq (m : ℕ) (t : Sim231 U m) (a b c e v : Fin (m+1)) :
      top244 C t a b c e = top244 C t v v v v := by
    exact (selectedV7244Faces C h t v a b c e).1.trans
      ((selectedV7244Faces C h t v v b c e).2.1.trans
      ((selectedV7244Faces C h t v v v c e).2.2.1.trans
      (selectedV7244Faces C h t v v v v e).2.2.2))
  have z : del242 (scalar244 C) = 0 := by
    apply selectedV7231Ext; intro s
    have t := selectedV7244DZero (scalar244 C) s 0 1
    rw [selectedV7244Identity _ _ (by funext u; fin_cases u <;> rfl),
      selectedV7244Scalar,selectedV7244Scalar,eq _ s 1 1 1 1 0,sub_self] at t
    exact t
  have u := selectedV7242LowZero (scalar244 C) (fun c => DFunLike.congr_fun z c)
  intro m s a b c e i j k
  change residual244 C s a b c e i j k = _
  split
  · rename_i r
    obtain ⟨⟨rfl,rfl⟩,rfl⟩ := (show (i = true ∧ j = true) ∧ k = true by
      simpa only [Bool.and_eq_true] using r)
    change top244 C s a b c e = _
    rw [eq _ s a b c e a,← selectedV7244Scalar,atZero244]
    exact (DFunLike.congr_fun u _).trans (by rw [form242,read242,selectedV7231Basis]; rfl)
  · rename_i r
    exact h _ _ _ _ _ _ _ _ _ (by cases v : (i && j && k) with | false => rfl | true => exact (r v).elim)

theorem selectedV7244Filtered (C : Sheet244) :
    third244 C ↔ ∃ r, diagonal244 C r := by
  refine ⟨fun h => ⟨_,selectedV7244Constant C h⟩,?_⟩
  rintro ⟨r,h⟩ m s a b c e i j k t
  unfold residual244
  rw [h,t]; rfl
end Filtration

section Torsion
local notation "C₀" => Ch231 X₀
theorem selectedV7244One : Nonempty ((functor236 0).obj X₀ ≃+ ZMod 2) := by
  obtain ⟨e⟩ := selectedV7243Five
  exact ⟨(period244 0).symm.trans e⟩

theorem selectedV7244Two : Subsingleton ((functor236 1).obj X₀) :=
  ⟨fun _ _ => (period244 1).symm.injective (selectedV7243Six.elim _ _)⟩

def parity244 := selectedV7244One.some.toAddMonoidHom.comp (val243 X₀ 0)

theorem selectedV7244Parity (x : Cy236 X₀ 0) :
    parity244 x = 0 ↔ ∃ b, D₀ 1 b = x.val := by
  rw [← selectedV7243Zero]
  exact map_eq_zero_iff _ selectedV7244One.some.injective

theorem selectedV7244Even (x : Cy236 X₀ 0) : ∃ b, D₀ 1 b = x.val + x.val := by
  have a : ∀ m : ZMod 2, m + m = 0 := by decide
  exact (selectedV7244Parity (x+x)).mp (by rw [map_add,a])

theorem selectedV7244Primitive (W : C₀ 2 →+ ℤ) (h : ∀ b, W (D₀ 2 b) = 0) :
    ∃ P : Cy236 X₀ 0 →+ ℤ, ∀ b, P ⟨D₀ 1 b,selectedV7236Complex b⟩ = 2 * W b := by
  have eq (a b : C₀ 2) (t : D₀ 1 a = D₀ 1 b) : W a = W b := by
    let x : Cy236 X₀ 1 := ⟨a-b,by change D₀ 1 _ = 0; rw [map_sub,t,sub_self]⟩
    obtain ⟨c,e⟩ := (selectedV7243Zero x).mp (selectedV7244Two.elim _ _)
    exact sub_eq_zero.mp ((map_sub W a b).symm.trans ((congrArg W e.symm).trans (h _)))
  choose f a using selectedV7244Even
  let P : Cy236 X₀ 0 →+ ℤ := {
    toFun x := W (f x)
    map_zero' := by
      refine (eq _ 0 ?_).trans (map_zero _)
      rw [a,map_zero]; exact zero_add _
    map_add' x y := by
      rw [← map_add]; apply eq
      rw [a,map_add,a,a]
      change x.val + y.val + (x.val + y.val) = _
      abel }
  refine ⟨P,fun b => ?_⟩
  rw [two_mul,← map_add]
  exact eq _ _ (by rw [a,map_add])

theorem selectedV7244Generator :
    ∃ (T : C₀ 2 →+ ℤ) (L : C₀ 1 →+ ℤ), (∀ b, T (D₀ 2 b) = 0) ∧
      (∀ b, 2 * T b = L (D₀ 1 b)) ∧
      (¬ ∃ Q : C₀ 1 →+ ℤ, ∀ b, T b = Q (D₀ 1 b)) ∧
      ∀ W : C₀ 2 →+ ℤ, (∀ b, W (D₀ 2 b) = 0) →
        ∃ (m : ℤ) (Q : C₀ 1 →+ ℤ), ∀ b, W b = m * T b + Q (D₀ 1 b) := by
  obtain ⟨R,j⟩ := selectedV7241Retract X₀ 0
  let f := parity244.comp R
  let L : C₀ 1 →+ ℤ := extend231 (X := X₀) fun s =>
    if f (basis231 s) = 0 then (0:ℤ) else 1
  have cases2 : ∀ m : ZMod 2, m = 0 ∨ m = 1 := by decide
  have k : (Int.castAddHom (ZMod 2)).comp L = f := by
    apply selectedV7231Ext; intro s
    unfold L; rw [AddMonoidHom.comp_apply,selectedV7231Basis]
    rcases cases2 (f (basis231 s)) with t|t <;> simp [t]
  have l (x : Cy236 X₀ 0) : (L x.val : ZMod 2) = parity244 x :=
    (DFunLike.congr_fun k x.val).trans (congrArg parity244 (j x))
  have div (m : ℤ) (h : (m : ZMod 2) = 0) : 2 * (m / 2) = m := by
    have t : (2:ℤ) ∣ m := (ZMod.intCast_zmod_eq_zero_iff_dvd m 2).mp h
    omega
  have a (b : C₀ 2) : 2 * (L (D₀ 1 b) / 2) = L (D₀ 1 b) := by
    let x : Cy236 X₀ 0 := ⟨D₀ 1 b,selectedV7236Complex _⟩
    exact div _ ((l x).trans ((selectedV7244Parity x).mpr ⟨b,rfl⟩))
  let T : C₀ 2 →+ ℤ := {
    toFun b := L (D₀ 1 b) / 2
    map_zero' := by simp
    map_add' x y := by
      have z := a (x+y)
      rw [map_add,map_add] at z ⊢
      have := a x
      have := a y
      omega }
  have onto : ∃ x, parity244 x = 1 := by
    obtain ⟨u,e⟩ := selectedV7244One.some.surjective 1
    obtain ⟨v,rfl⟩ := (comparison236 0 X₀).surjective u
    obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 X₀ 0) v
    exact ⟨x,e⟩
  obtain ⟨x,e⟩ := onto
  refine ⟨T,L,fun b => ?_,a,?_,?_⟩
  · change L (D₀ 1 (D₀ 2 b)) / 2 = 0
    rw [selectedV7236Complex,map_zero]; rfl
  · rintro ⟨Q,q⟩
    obtain ⟨b,t⟩ := selectedV7244Even x
    have u : 2 * T b = L (D₀ 1 b) := a b
    rw [q,t,map_add,map_add] at u
    have z := l x
    rw [e,show L x.val = Q x.val + Q x.val by omega,Int.cast_add] at z
    have t' : ∀ m : ZMod 2, m + m ≠ 1 := by decide
    exact t' _ z
  intro W h
  obtain ⟨P,p⟩ := selectedV7244Primitive W h
  have b (v : Cy236 X₀ 0) (u : parity244 v = 0) : (P v : ZMod 2) = 0 := by
    obtain ⟨c,t⟩ := (selectedV7244Parity v).mp u
    have z : P v = 2 * W c := by
      rw [← p]; exact congrArg P (Subtype.ext t.symm)
    rw [z,Int.cast_mul,show ((2:ℤ) : ZMod 2) = 0 by decide,zero_mul]
  let M : Cy236 X₀ 0 →+ ℤ := P - P x • L.comp (Cy236 X₀ 0).subtype
  have even (v : Cy236 X₀ 0) : 2 * (M v / 2) = M v := by
    apply div
    change ((P v - P x • L v.val : ℤ) : ZMod 2) = 0
    rw [zsmul_eq_mul,Int.cast_id,Int.cast_sub,Int.cast_mul,l]
    rcases cases2 (parity244 v) with t|t
    · rw [t,mul_zero,sub_zero]; exact b v t
    · rw [t,mul_one,← Int.cast_sub,← map_sub]
      exact b _ (by rw [map_sub,e,t,sub_self])
  let Q : Cy236 X₀ 0 →+ ℤ := {
    toFun v := M v / 2
    map_zero' := by simp
    map_add' v w := by
      have z := even (v+w)
      rw [map_add] at z ⊢
      have := even v
      have := even w
      omega }
  refine ⟨P x,Q.comp R,fun c => ?_⟩
  let v : Cy236 X₀ 0 := ⟨D₀ 1 c,selectedV7236Complex _⟩
  have u : M v = 2 * W c - P x * L (D₀ 1 c) := by
    change P v - P x • L (D₀ 1 c) = _
    rw [zsmul_eq_mul,Int.cast_id,show P v = 2 * W c from p c]
  have z : 2 * Q v = M v := even v
  rw [u] at z
  rw [AddMonoidHom.comp_apply,show R (D₀ 1 c) = v from j v]
  have t : 2 * T c = L (D₀ 1 c) := a c
  rw [← t] at z
  linarith
theorem selectedV7244Closed (T : C₀ 2 →+ ℤ) (h : ∀ b, T (D₀ 2 b) = 0) :
    Closed233 (X := X₀) (fun s => T (basis231 s)) := by
  intro s
  have a := h (basis231 s)
  rw [selectedV7236Three,dThree231,selectedV7231Basis,map_sub,map_add,map_add] at a
  exact sub_eq_zero.mp a

theorem selectedV7244SquareZero (T : C₀ 2 →+ ℤ) (h : ∀ b, T (D₀ 2 b) = 0) :
    (QuotientAddGroup.mk (product241 _ _ (selectedV7244Closed T h)
      (selectedV7244Closed T h)) : Coh241 X₀) = 0 :=
  selectedV7241ProductZero _ _ _ _

theorem selectedV7244TorsionTower (k : ℕ) :
    ∃ (T : C₀ (4*k+2) →+ ℤ) (L : C₀ (4*k+1) →+ ℤ), (∀ b, T (D₀ _ b) = 0) ∧
      (∀ b, 2 * T b = L (D₀ _ b)) ∧
      (¬ ∃ Q : C₀ (4*k+1) →+ ℤ, ∀ b, T b = Q (D₀ _ b)) ∧
      ∀ W : C₀ (4*k+2) →+ ℤ, (∀ b, W (D₀ _ b) = 0) →
        ∃ (m : ℤ) (Q : C₀ (4*k+1) →+ ℤ), ∀ b, W b = m * T b + Q (D₀ _ b) := by
  induction k with
  | zero => exact selectedV7244Generator
  | succ k ih =>
    obtain ⟨T,L,h,e,a,g⟩ := ih
    rw [Nat.mul_succ]
    refine ⟨T.comp (baseCap244 _),L.comp (baseCap244 _),?_,?_,?_,?_⟩
    · intro b
      rw [AddMonoidHom.comp_apply,← selectedV7244BaseChain,h]
    · intro b
      rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,← selectedV7244BaseChain,e]
    · rintro ⟨Q,t⟩
      exact a (selectedV7244CupInject T h Q t)
    · intro W b
      obtain ⟨A,Q,u,j⟩ := selectedV7244CupOnto (n := 4*k+2) W b
      obtain ⟨m,R,t⟩ := g A u
      refine ⟨m,R.comp (baseCap244 _) + Q,fun v => ?_⟩
      rw [j,t,AddMonoidHom.comp_apply,AddMonoidHom.add_apply,AddMonoidHom.comp_apply,
        selectedV7244BaseChain,add_assoc]
end Torsion

section Augmentation
local notation "C₀" => Ch231 X₀
abbrev Hzero244 := C₀ 0 ⧸ (D₀ 0).range
def zeroClass244 := QuotientAddGroup.mk' (D₀ 0).range

theorem selectedV7244Endpoint : Nonempty ((functor236 3).obj X₀ ≃+ Hzero244) := by
  let M := zeroClass244.comp ((baseCap244 0).comp (Cy236 X₀ 3).subtype)
  have a : M.ker = Bd236 X₀ 3 := by
    ext v
    change (QuotientAddGroup.mk (baseCap244 0 v.val) : Hzero244) = 0 ↔
      ∃ b, D₀ 4 b = v.val
    rw [QuotientAddGroup.eq_zero_iff]
    constructor
    · rintro ⟨w,h⟩
      obtain ⟨y,z,e,_⟩ := selectedV7244Cone v.val w v.property h.symm
      exact ⟨y,e⟩
    · rintro ⟨b,e⟩
      exact ⟨baseCap244 1 b,by rw [selectedV7244BaseChain,e]⟩
  have b : Function.Surjective M := by
    intro x
    obtain ⟨w,rfl⟩ := QuotientAddGroup.mk'_surjective (D₀ 0).range x
    obtain ⟨v,e⟩ := selectedV7244Bottom (lift238 0 w)
    have t : d 3 v.1 = 0 := congrArg Prod.fst e
    have k : cap244 0 v.1 - d 0 v.2 = lift238 0 w := congrArg Prod.snd e
    let u : Cy236 X₀ 3 := ⟨dn _ v.1,by
      change D₀ _ _ = 0; rw [selectedV7240Push,t,map_zero]⟩
    refine ⟨u,?_⟩
    change zeroClass244 (baseCap244 0 (dn _ v.1)) = zeroClass244 w
    rw [selectedV7244Project,← sub_eq_zero,← map_sub]
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨dn _ v.2,?_⟩
    have r := congrArg (dn 0) k
    rw [map_sub,selectedV7238Lift] at r
    change D₀ _ _ = dn _ (cap244 0 v.1) - w
    rw [selectedV7240Push,← r]; abel
  refine ⟨(comparison236 3 X₀).symm.trans ?_⟩
  unfold H236
  rw [← a]
  exact QuotientAddGroup.quotientKerEquivOfSurjective M b

theorem selectedV7244FirstExact (W : C₀ 1 →+ ℤ) (h : ∀ b, W (D₀ 1 b) = 0) :
    ∃ Q : C₀ 0 →+ ℤ, ∀ b, W b = Q (D₀ 0 b) := by
  let J := (dn 1).comp (join235.comp (lift238 0))
  have a : aug235.comp (lift238 0) = extend231 (X := X₀) (fun _ => (1:ℤ)) := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,lift238,aug235,selectedV7231Basis]
  have t : (aug235.comp (lift238 0)).comp (D₀ 0) = 0 := by
    rw [a]; apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
      AddMonoidHom.zero_apply]
    decide
  refine ⟨-(W.comp J),fun b => ?_⟩
  have e : D₀ 0 (b + J (D₀ 0 b)) = 0 := by
    have k : aug235 (lift238 0 (D₀ 0 b)) = 0 := DFunLike.congr_fun t b
    rw [map_add,show J (D₀ 0 b) = dn 1 (join235 (lift238 0 (D₀ 0 b))) from rfl,
      selectedV7240Push,selectedV7242D1,selectedV7235Join,k,zero_zsmul,
      zero_sub,map_neg,selectedV7238Lift,add_neg_cancel]
  obtain ⟨c,j⟩ := selectedV7244Even ⟨_,e⟩
  change D₀ 1 c = b + J (D₀ 0 b) + (b + J (D₀ 0 b)) at j
  have u := h c
  rw [j,map_add,map_add] at u
  change W b = -W (J (D₀ 0 b))
  omega

theorem selectedV7244ThirdExact (W : C₀ 3 →+ ℤ) (h : ∀ b, W (D₀ 3 b) = 0) :
    ∃ Q : C₀ 2 →+ ℤ, ∀ b, W b = Q (D₀ 2 b) := by
  obtain ⟨R,r⟩ := selectedV7241Retract X₀ 1
  have fill (x : Cy236 X₀ 1) := (selectedV7243Zero x).mp (selectedV7244Two.elim _ _)
  choose f a using fill
  have eq (x y : C₀ 3) (b : D₀ 2 x = D₀ 2 y) : W x = W y := by
    obtain ⟨c,e⟩ := selectedV7238Down (x-y) (by
      rw [← selectedV7236Three,map_sub,b,sub_self])
    have u := h c
    rw [selectedV7236Four,e,map_sub] at u
    exact sub_eq_zero.mp u
  let P : Cy236 X₀ 1 →+ ℤ := {
    toFun v := W (f v)
    map_zero' := (eq _ 0 (by rw [a,map_zero]; rfl)).trans (map_zero _)
    map_add' v w := by rw [← map_add]; apply eq; rw [a,map_add,a,a]; rfl }
  refine ⟨P.comp R,fun b => ?_⟩
  change W b = W (f (R (D₀ 2 b)))
  apply eq
  rw [a]; exact (congrArg Subtype.val (r ⟨_,selectedV7236Complex b⟩)).symm
end Augmentation

section Cohomology
local notation "C₀" => Ch231 X₀
def coc244 (n : ℕ) : AddSubgroup (C₀ n →+ ℤ) where
  carrier := {W | ∀ b, W (D₀ n b) = 0}
  zero_mem' := fun _ => rfl
  add_mem' := by
    intro a b ha hb c
    exact (congrArg₂ (· + ·) (ha c) (hb c)).trans (zero_add _)
  neg_mem' := by
    intro a ha c
    exact (congrArg Neg.neg (ha c)).trans neg_zero

def diff244 (n : ℕ) : (C₀ n →+ ℤ) →+ coc244 (n+1) where
  toFun f := ⟨f.comp (D₀ n),fun c => by rw [AddMonoidHom.comp_apply,selectedV7236Complex,map_zero]⟩
  map_zero' := rfl
  map_add' _ _ := rfl
abbrev Coh244 (n : ℕ) := (coc244 (n+1)) ⧸ (diff244 n).range
def cls244 (n : ℕ) := QuotientAddGroup.mk' (diff244 n).range
theorem selectedV7244Exact (W : coc244 (n+1)) :
    cls244 n W = 0 ↔ ∃ Q : C₀ n →+ ℤ, ∀ b, W.val b = Q (D₀ n b) := by
  change (QuotientAddGroup.mk W : Coh244 n) = 0 ↔ _
  rw [QuotientAddGroup.eq_zero_iff]
  constructor
  · rintro ⟨P,rfl⟩; exact ⟨P,fun _ => rfl⟩
  · rintro ⟨P,h⟩; exact ⟨P,Subtype.ext (AddMonoidHom.ext fun b => (h b).symm)⟩

def times244 (n : ℕ) : coc244 n →+ coc244 (n+4) where
  toFun W := ⟨W.val.comp (baseCap244 n),fun c => by
    rw [AddMonoidHom.comp_apply,← selectedV7244BaseChain]; exact W.property _⟩
  map_zero' := rfl
  map_add' _ _ := rfl

def cupMap244 (n : ℕ) := (cls244 (n+4)).comp (times244 (n+1))
theorem selectedV7244CupKernel (n : ℕ) : (cupMap244 n).ker = (diff244 n).range := by
  ext W
  change cls244 _ (times244 _ W) = 0 ↔ W ∈ (diff244 n).range
  rw [selectedV7244Exact]
  constructor
  · rintro ⟨Q,e⟩
    exact (QuotientAddGroup.eq_zero_iff _).mp ((selectedV7244Exact W).mpr
      (selectedV7244CupInject W.val W.property Q e))
  · rintro ⟨P,rfl⟩
    refine ⟨P.comp (baseCap244 n),fun b => ?_⟩
    change P (D₀ _ (baseCap244 _ b)) = P (baseCap244 _ (D₀ _ b))
    rw [selectedV7244BaseChain]

theorem selectedV7244CupSurjective (n : ℕ) : Function.Surjective (cupMap244 n) := by
  intro v
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (diff244 (n+4)).range v
  obtain ⟨A,P,h,e⟩ := selectedV7244CupOnto (n := n+1) W.val W.property
  let F : coc244 (n+1) := ⟨A,h⟩
  refine ⟨F,?_⟩
  change cls244 _ (times244 _ F) = cls244 _ W
  symm
  rw [← sub_eq_zero,← map_sub,selectedV7244Exact]
  refine ⟨P,fun b => ?_⟩
  change W.val b - A (baseCap244 _ b) = _
  rw [e]; abel

def coPeriod244 (n : ℕ) : Coh244 n ≃+ Coh244 (n+4) := by
  unfold Coh244
  rw [← selectedV7244CupKernel n]
  exact QuotientAddGroup.quotientKerEquivOfSurjective _ (selectedV7244CupSurjective n)

theorem selectedV7244CohTwo : Nonempty (Coh244 1 ≃+ ZMod 2) := by
  obtain ⟨T,L,h,e,a,g⟩ := selectedV7244Generator
  let F : coc244 2 := ⟨T,h⟩
  apply selectedV7243Two (cls244 1 F)
  · exact fun u => a ((selectedV7244Exact _).mp u)
  · rw [← map_add,selectedV7244Exact]
    exact ⟨L,fun b => (two_mul (T b)).symm.trans (e b)⟩
  · intro v
    obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (diff244 1).range v
    obtain ⟨m,P,t⟩ := g W.val W.property
    refine ⟨m,?_⟩
    change cls244 1 W = m • cls244 1 F
    rw [← map_zsmul,← sub_eq_zero,← map_sub,selectedV7244Exact]
    refine ⟨P,fun b => ?_⟩
    change W.val b - m • T b = _
    rw [zsmul_eq_mul,Int.cast_id,t]; abel

theorem selectedV7244CohFour : Nonempty (Coh244 3 ≃+ ℤ) := ⟨coDown241⟩

theorem selectedV7244CohOdd (k : ℕ) : Subsingleton (Coh244 (2*k)) := by
  induction k using Nat.twoStepInduction with
  | zero =>
    have z (v : Coh244 0) : v = 0 := by
      obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (diff244 0).range v
      exact (selectedV7244Exact W).mpr (selectedV7244FirstExact _ W.property)
    exact ⟨fun x y => (z x).trans (z y).symm⟩
  | one =>
    have z (v : Coh244 2) : v = 0 := by
      obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (diff244 2).range v
      exact (selectedV7244Exact W).mpr (selectedV7244ThirdExact _ W.property)
    exact ⟨fun x y => (z x).trans (z y).symm⟩
  | more k ih _ =>
    rw [show 2*(k+2) = 2*k+4 by omega]
    exact ⟨fun _ _ => (coPeriod244 (2*k)).symm.injective (ih.elim _ _)⟩
end Cohomology

section Skeleta
/-- Twisted coboundary on the actual four faces of a singular tetrahedron
in the simplicial Borel model. The three base edges record the word. -/
def tetraD244 (C : Sheet244) (s : Sim231 U 3) (i j k : Bool) :=
  act243 i (C j k) (B (face231 s 0)) - C (xor i j) k (B (face231 s 1)) +
    C i (xor j k) (B (face231 s 2)) - C i j (B (face231 s 3))

theorem selectedV7244Tetra (C : Sheet244) (s : Sim231 U n)
    (a b c e : Fin (n+1)) (i j k : Bool) :
    tetraD244 C (pack242 s ![a,b,c,e]) i j k = residual244 C s a b c e i j k := by
  unfold tetraD244
  rw [selectedV7242Pack _ _ 0,show ![a,b,c,e] ∘ (0 : Fin 4).succAbove = ![b,c,e] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 1,show ![a,b,c,e] ∘ (1 : Fin 4).succAbove = ![a,c,e] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 2,show ![a,b,c,e] ∘ (2 : Fin 4).succAbove = ![a,b,e] by
    funext u; fin_cases u <;> rfl]
  rw [selectedV7242Pack _ _ 3,show ![a,b,c,e] ∘ (3 : Fin 4).succAbove = ![a,b,c] by
    funext u; fin_cases u <;> rfl]
  rfl

def skeleton244 (C : Sheet244) :=
  ∀ (s : Sim231 U 3) (i j k : Bool), (i && j && k) = false → tetraD244 C s i j k = 0

theorem selectedV7244Skeleton (C : Sheet244) : skeleton244 C ↔ third244 C := by
  constructor
  · intro h m s a b c e i j k u
    rw [← selectedV7244Tetra]; exact h _ _ _ _ u
  intro h s i j k u
  have e := selectedV7244Tetra C s 0 1 2 3 i j k
  rw [selectedV7244Identity _ _ (by funext v; fin_cases v <;> rfl)] at e
  exact e.trans (h _ _ _ _ _ _ _ _ _ u)

theorem selectedV7244Serre (W : closed242 2) (C : Sheet244)
    (e : C false false = W.val) (h : skeleton244 C) :
    ∃! r : ℤ, (∀ s, tetraD244 C s true true true = r) ∧
      r • postnikov207 = edgeMap243 (class242 2 W) := by
  obtain ⟨r,t⟩ := (selectedV7244Filtered C).mp ((selectedV7244Skeleton C).mp h)
  have a (s : Sim231 U 3) : tetraD244 C s true true true = r := by
    have j := selectedV7244Tetra C s 0 1 2 3 true true true
    rw [selectedV7244Identity _ _ (by funext v; fin_cases v <;> rfl)] at j
    exact j.trans (t _ _ _ _ _ _ true true true)
  refine ⟨r,⟨a,(selectedV7244Dthree W r).mp ⟨C,e,t⟩⟩,fun l hl => ?_⟩
  let s : Sim231 U 3 := ContinuousMap.const _ base230
  exact (hl.1 s).symm.trans (a s)

theorem selectedV7244Realize (W : closed242 2) (r : ℤ) :
    (∃ C : Sheet244, C false false = W.val ∧ skeleton244 C ∧
      ∀ s, tetraD244 C s true true true = r) ↔
    (∃ L A, normBar243 L A ∧ filtered243 W.val L A (r • aug235)) := by
  rw [← selectedV7244Comparison]
  constructor
  · rintro ⟨C,e,h,a⟩
    obtain ⟨l,⟨b,t⟩,_⟩ := selectedV7244Serre W C e h
    have j : r = l := (a (ContinuousMap.const _ base230)).symm.trans (b _)
    rw [j]; exact (selectedV7244Dthree W l).mpr t
  rintro ⟨C,e,t⟩
  refine ⟨C,e,(selectedV7244Skeleton C).mpr ((selectedV7244Filtered C).mpr ⟨r,t⟩),fun s => ?_⟩
  have j := selectedV7244Tetra C s 0 1 2 3 true true true
  rw [selectedV7244Identity _ _ (by funext v; fin_cases v <;> rfl)] at j
  exact j.trans (t _ _ _ _ _ _ true true true)
end Skeleta
#print axioms selectedV7244Fixed
#print axioms selectedV7244Square
#print axioms selectedV7244Pair
#print axioms selectedV7244Chain
#print axioms selectedV7244Turn
#print axioms selectedV7244Detect
#print axioms selectedV7244OddPower
#print axioms selectedV7244Evaluate
#print axioms selectedV7244Onto
#print axioms selectedV7244Inject
#print axioms selectedV7244Next
#print axioms selectedV7244Complex
#print axioms selectedV7244FillOdd
#print axioms selectedV7244Up
#print axioms selectedV7244Bottom
#print axioms selectedV7244Half
#print axioms selectedV7244Zero
#print axioms selectedV7244Commute
#print axioms selectedV7244Third
#print axioms selectedV7244Signed
#print axioms selectedV7244Project
#print axioms selectedV7244BaseChain
#print axioms selectedV7244Cone
#print axioms selectedV7244Kernel
#print axioms selectedV7244Surjective
#print axioms selectedV7244Period
#print axioms selectedV7244Seven
#print axioms selectedV7244Eight
#print axioms selectedV7244Pack
#print axioms selectedV7244DZero
#print axioms selectedV7244DOne
#print axioms selectedV7244DTwo
#print axioms selectedV7244Assemble
#print axioms selectedV7244Act
#print axioms selectedV7244AW
#print axioms selectedV7244Identity
#print axioms selectedV7244Shuffle
#print axioms selectedV7244Corner
#print axioms selectedV7244DeckPack
#print axioms selectedV7244Back
#print axioms selectedV7244Comparison
#print axioms selectedV7244Dthree
#print axioms selectedV7244Line
#print axioms selectedV7244Lift
#print axioms selectedV7244Split
#print axioms selectedV7244Dual
#print axioms selectedV7244CupOnto
#print axioms selectedV7244CupInject
#print axioms selectedV7244Cup
#print axioms selectedV7244List
#print axioms selectedV7244Motion
#print axioms selectedV7244Cut
#print axioms selectedV7244Collapse
#print axioms selectedV7244Rotation
#print axioms selectedV7244Graft
#print axioms selectedV7244Multiple
#print axioms selectedV7244Continuous
#print axioms selectedV7244Twice
#print axioms selectedV7244Once
#print axioms selectedV7244Faces
#print axioms selectedV7244Scalar
#print axioms selectedV7244Constant
#print axioms selectedV7244Filtered
#print axioms selectedV7244One
#print axioms selectedV7244Two
#print axioms selectedV7244Parity
#print axioms selectedV7244Even
#print axioms selectedV7244Primitive
#print axioms selectedV7244Generator
#print axioms selectedV7244Closed
#print axioms selectedV7244SquareZero
#print axioms selectedV7244TorsionTower
#print axioms selectedV7244Endpoint
#print axioms selectedV7244FirstExact
#print axioms selectedV7244ThirdExact
#print axioms selectedV7244Exact
#print axioms selectedV7244CupKernel
#print axioms selectedV7244CupSurjective
#print axioms selectedV7244CohTwo
#print axioms selectedV7244CohFour
#print axioms selectedV7244CohOdd
#print axioms selectedV7244Tetra
#print axioms selectedV7244Skeleton
#print axioms selectedV7244Serre
#print axioms selectedV7244Realize
end
end KUOS.Architecture.QiC60KanV7244
