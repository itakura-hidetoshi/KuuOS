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
    rw [a,h,map_zero,zero_smul,zero_add] at t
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
end
end KUOS.Architecture.QiC60KanV7244
