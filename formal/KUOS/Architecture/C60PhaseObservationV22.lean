import KUOS.Architecture.C60PhaseObservationV21
import Mathlib.Tactic.Ring
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: classification of local defects invisible to algebraic laws.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV22
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1800000
set_option maxRecDepth 8192
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

open KUOS.Architecture.C60PhaseObservationV11

open KUOS.Architecture.C60PhaseObservationV12

open KUOS.Architecture.C60PhaseObservationV13

open KUOS.Architecture.C60PhaseObservationV14

open KUOS.Architecture.C60PhaseObservationV15

open KUOS.Architecture.C60PhaseObservationV16

open KUOS.Architecture.C60PhaseObservationV17

open KUOS.Architecture.C60PhaseObservationV18

open KUOS.Architecture.C60PhaseObservationV19
open KUOS.Architecture.WuxingCyclicPaths KUOS.Architecture.WuxingPentagonUnified

open KUOS.Architecture.C60PhaseObservationV20

open KUOS.Architecture.C60PhaseObservationV21

abbrev Pt := ↥(⊤ : Opens base60)

def LocalAtPoints (w : ErrorTerm ⊤) : Prop :=
  ∀ (p : Pt) (a b c d : Sec), a p = c p → b p = d p → w a b p = w c d p

def OpenLocal (w : ErrorTerm ⊤) : Prop :=
  ∀ (U : Opens base60) (j : U ⟶ ⊤) (a b c d : Sec),
    res j a = res j c → res j b = res j d → res j (w a b) = res j (w c d)

variable (w : ErrorTerm ⊤)

theorem pointCriterion : OpenLocal w ↔ LocalAtPoints w := by
  constructor
  · intro h p a b c d ha hb
    let U : Opens base60 := ⟨{p.val}, by trivial⟩
    let j : U ⟶ ⊤ := homOfLE le_top
    have aux (x y : Sec) (e : x p = y p) : res j x = res j y := by
      funext q
      have eq : (⟨q.val, trivial⟩ : Pt) = p := Subtype.ext (show q.val = p.val from q.property)
      change x ⟨q.val, trivial⟩ = y ⟨q.val, trivial⟩
      rw [eq, e]
    exact congrFun (h U j a b c d (aux a c ha) (aux b d hb)) ⟨p.val, rfl⟩
  · intro h U j a b c d ha hb
    funext p
    exact h ⟨p.val, trivial⟩ a b c d (congrFun ha p) (congrFun hb p)

def FirstDist (w : ErrorTerm ⊤) : Prop :=
  ∀ a b c : Sec, product w (a+b) c = product w a c + product w b c

theorem firstCriterion : FirstDist w ↔ ∀ a b c : Sec, w (a+b) c = w a c + w b c := by
  unfold FirstDist product
  refine forall_congr' fun a => forall_congr' fun b => forall_congr' fun c => ?_
  rw [add_mul, add_add_add_comm (a*c) (w a c), add_right_inj]

theorem primeAdd (f : ZMod 5 → ZMod 5) (h : ∀ a b, f (a+b) = f a + f b)
    (x : ZMod 5) : f x = f 1 * x := by
  have hn (n : ℕ) : f n = f 1 * (n : ZMod 5) := by
    induction n with
    | zero =>
      have e := h 0 0
      rw [zero_add] at e
      rw [Nat.cast_zero, mul_zero]
      exact (add_left_cancel ((add_zero (f 0)).trans e)).symm
    | succ n ih => rw [Nat.cast_succ, h, ih, mul_add, mul_one]
  have lift : ∃ n : ℕ, (n : ZMod 5) = x := ⟨x.val, ZMod.natCast_zmod_val x⟩
  rw [← Classical.choose_spec lift]
  exact hn (Classical.choose lift)

def constSec (x : ZMod 5) : Sec := fun _ => x

theorem oneSide (hl : LocalAtPoints w) (hd : DistLaw w) (a b : Sec) :
    w a b = w a 1 * b := by
  funext p
  have h := primeAdd (fun x => w a (constSec x) p)
    (fun x y => congrFun ((distCriterion w).mp hd a (constSec x) (constSec y)) p) (b p)
  exact (hl p a b a (constSec (b p)) rfl rfl).trans h

def row (t : Sec → Sec) : ErrorTerm ⊤ := fun a b => t a * b - a*b

theorem rowProduct (t : Sec → Sec) (a b : Sec) : product (row t) a b = t a * b := by
  unfold product row
  ring

theorem rowCriterion (t : Sec → Sec) :
    AssocLaw (row t) ∧ DistLaw (row t) ↔ ∀ a b, t (t a * b) = t a * t b := by
  simp only [AssocLaw, DistLaw, rowProduct]
  constructor
  · intro h a b
    simpa only [mul_one] using h.1 a b 1
  · intro h
    exact ⟨fun a b c => by rw [h, mul_assoc], fun a b c => mul_add _ _ _⟩

theorem oneSidedClass (hl : LocalAtPoints w) :
    AssocLaw w ∧ DistLaw w ↔
      ∃! t : Sec → Sec, w = row t ∧ ∀ a b, t (t a * b) = t a * t b := by
  constructor
  · intro h
    let t : Sec → Sec := fun a => product w a 1
    have e : w = row t := by
      funext a b
      change w a b = (a*1 + w a 1)*b - a*b
      rw [oneSide w hl h.2 a b]
      ring
    refine ⟨t, ⟨e, (rowCriterion t).mp (e ▸ h)⟩, ?_⟩
    intro u hu
    funext a
    change u a = product w a 1
    rw [hu.1, rowProduct, mul_one]
  · rintro ⟨t, ⟨rfl, h⟩, _⟩
    exact (rowCriterion t).mpr h

def scaled (k : Sec) : ErrorTerm ⊤ := fun a b => k * a * b

theorem coefficient (k : Sec) : scaled k 1 1 = k := by
  unfold scaled
  rw [mul_one, mul_one]

theorem scaledLaws (k : Sec) :
    OpenLocal (scaled k) ∧ AssocLaw (scaled k) ∧ DistLaw (scaled k) ∧ FirstDist (scaled k) := by
  refine ⟨(pointCriterion _).mpr ?_, ?_, ?_, ?_⟩
  · intro p a b c d ha hb
    change k p * a p * b p = k p * c p * d p
    rw [ha, hb]
  · intro a b c
    unfold product scaled
    ring
  · intro a b c
    unfold product scaled
    ring
  · intro a b c
    unfold product scaled
    ring

theorem diagonal (hl : OpenLocal w) (hd : DistLaw w) (hf : FirstDist w) :
    w = scaled (w 1 1) := by
  have hp := (pointCriterion w).mp hl
  funext a b
  rw [oneSide w hp hd a b]
  have e : w a 1 = w 1 1 * a := by
    funext p
    have h := primeAdd (fun x => w (constSec x) 1 p)
      (fun x y => congrFun ((firstCriterion w).mp hf (constSec x) (constSec y) 1) p) (a p)
    exact (hp p a 1 (constSec (a p)) 1 rfl rfl).trans h
  rw [e]
  rfl

theorem fullClass :
    OpenLocal w ∧ AssocLaw w ∧ DistLaw w ∧ FirstDist w ↔ ∃! k : Sec, w = scaled k := by
  constructor
  · rintro ⟨hl, _, hd, hf⟩
    refine ⟨w 1 1, diagonal w hl hd hf, ?_⟩
    intro k hk
    rw [hk, coefficient]
  · rintro ⟨k, rfl, _⟩
    exact scaledLaws k

theorem forcedAssoc (hl : OpenLocal w) (hd : DistLaw w) (hf : FirstDist w) :
    AssocLaw w := by
  rw [diagonal w hl hd hf]
  exact (scaledLaws _).2.1

theorem unitTest (hl : OpenLocal w) (hd : DistLaw w) (hf : FirstDist w) :
    product w 1 1 = 1 ↔ w = (fun _ _ => 0) := by
  constructor
  · intro h
    have e := recoverInput w 1 1
    rw [h, mul_one, sub_self] at e
    rw [diagonal w hl hd hf, ← e]
    funext a b
    unfold scaled
    rw [zero_mul, zero_mul]
  · intro h
    rw [h]
    change (1 : Sec)*1 + 0 = 1
    rw [mul_one, add_zero]

theorem scaledRestriction {U : Opens base60} (j : U ⟶ ⊤) (k a b : Sec) :
    res j (scaled k a b) = res j k * res j a * res j b := rfl

theorem probeClass (hl : OpenLocal w) (hd : DistLaw w) (hf : FirstDist w)
    (k : Sec) (s : Site) (g : NativeC60FivePhaseGauge) :
    w = scaled k ↔ ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      Nonempty (((sectionEvaluation s ⊤).inverse.obj ⟨k⟩ ≫ restrictStack i) ≅
        ((sectionEvaluation s ⊤).inverse.obj ⟨w 1 1⟩ ≫ restrictStack i)) := by
  rw [← probeDetection (w 1 1) k s g, restoresIff]
  exact ⟨fun h => by rw [h, coefficient], fun h => by rw [h]; exact diagonal w hl hd hf⟩

theorem chartClass (hl : OpenLocal w) (hd : DistLaw w) (hf : FirstDist w)
    (k : Sec) (s : Site) (g : NativeC60FivePhaseGauge) :
    w = scaled k ↔ ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      readChart g v (observations.map i.op k) =
        readChart g v (observations.map i.op (w 1 1)) := by
  rw [← chartDetection (w 1 1) k s g, restoresIff]
  exact ⟨fun h => by rw [h, coefficient], fun h => by rw [h]; exact diagonal w hl hd hf⟩

theorem nonlocalExample :
    ∃ u : ErrorTerm ⊤, AssocLaw u ∧ DistLaw u ∧ FirstDist u ∧ product u 1 1 = 1 ∧
      ¬ OpenLocal u := by
  classical
  let p : Pt := ⟨Dart.first (.northSpoke 0), trivial⟩
  let q : Pt := ⟨Dart.first (.northSpoke 1), trivial⟩
  have hqp : q ≠ p := by
    intro h
    exact (by decide : Dart.first (.northSpoke 1) ≠ Dart.first (.northSpoke 0))
      (congrArg Subtype.val h)
  let t : Sec → Sec := fun a => constSec (a p)
  have h := (rowCriterion t).mpr (fun _ _ => rfl)
  refine ⟨row t, h.1, h.2, ?_, ?_, ?_⟩
  · intro a b c
    rw [rowProduct, rowProduct, rowProduct]
    exact add_mul (t a) (t b) c
  · rw [rowProduct, mul_one]
    rfl
  · intro hl
    let a : Sec := fun r => if r = p then 1 else 0
    have e := (pointCriterion _).mp hl q a 1 0 1 (if_neg hqp) rfl
    change a p * (1 : ZMod 5) - a q * 1 = 0 * 1 - 0 * 1 at e
    simp only [a, if_pos, if_neg hqp, mul_one, sub_zero] at e
    exact (by decide : (1 : ZMod 5) ≠ 0) e

def tableDefect (L : Sec → Sec → Sec) : ErrorTerm ⊤ := fun a b => L a b - a*b

theorem tableProduct (L : Sec → Sec → Sec) (a b : Sec) :
    product (tableDefect L) a b = L a b := by
  unfold product tableDefect
  ring

theorem generalClass :
    AssocLaw w ∧ DistLaw w ∧ FirstDist w ↔
      ∃! L : Sec → Sec → Sec, w = tableDefect L ∧
        (∀ a b c, L a (b+c) = L a b + L a c) ∧
        (∀ a b c, L (a+b) c = L a c + L b c) ∧
        ∀ a b c, L (L a b) c = L a (L b c) := by
  constructor
  · rintro ⟨ha, hd, hf⟩
    refine ⟨product w, ⟨?_, hd, hf, ha⟩, ?_⟩
    · funext a b
      exact (recoverInput w a b).symm
    · intro L h
      funext a b
      rw [h.1, tableProduct]
  · rintro ⟨L, ⟨rfl, hd, hf, ha⟩, _⟩
    simp only [AssocLaw, DistLaw, FirstDist, tableProduct]
    exact ⟨ha, hd, hf⟩

def fiber (p : Pt) (x : ZMod 5) : ZMod 5 := product w (constSec x) 1 p

theorem readFiber (hl : OpenLocal w) (hd : DistLaw w) (p : Pt) (a b : Sec) :
    product w a b p = fiber w p (a p) * b p := by
  have hp := (pointCriterion w).mp hl
  have e := hp p a 1 (constSec (a p)) 1 rfl rfl
  unfold fiber product
  rw [oneSide w hp hd a b]
  change a p * b p + w a 1 p * b p = (a p * 1 + w (constSec (a p)) 1 p) * b p
  rw [e, mul_one, add_mul]

theorem fiberClass :
    OpenLocal w ∧ AssocLaw w ∧ DistLaw w ↔
      ∃! f : Pt → ZMod 5 → ZMod 5,
        (∀ (p : Pt) (a b : Sec), product w a b p = f p (a p) * b p) ∧
        ∀ p x y, f p (f p x * y) = f p x * f p y := by
  constructor
  · rintro ⟨hl, ha, hd⟩
    have h := readFiber w hl hd
    refine ⟨fiber w, ⟨h, ?_⟩, ?_⟩
    · intro p x y
      have e := congrFun (ha (constSec x) (constSec y) 1) p
      rw [h p (product w (constSec x) (constSec y)) 1, h p (constSec x) (constSec y),
        h p (constSec x) (product w (constSec y) 1)] at e
      change fiber w p (fiber w p x * y) * 1 = fiber w p x * fiber w p y at e
      exact (mul_one _).symm.trans e
    · intro f hf
      funext p x
      exact (mul_one _).symm.trans (hf.1 p (constSec x) 1).symm
  · rintro ⟨f, ⟨h, he⟩, _⟩
    refine ⟨(pointCriterion w).mpr ?_, ?_, ?_⟩
    · intro p a b c d ha hb
      rw [← recoverInput w a b, ← recoverInput w c d]
      change product w a b p - a p * b p = product w c d p - c p * d p
      rw [h, h, ha, hb]
    · intro a b c
      funext p
      rw [h, h, h, h, he, mul_assoc]
    · intro a b c
      funext p
      change product w a (b+c) p = product w a b p + product w a c p
      rw [h, h, h]
      exact mul_add _ (b p) (c p)

end
#print axioms Pt
#print axioms LocalAtPoints
#print axioms OpenLocal
#print axioms pointCriterion
#print axioms FirstDist
#print axioms firstCriterion
#print axioms primeAdd
#print axioms constSec
#print axioms oneSide
#print axioms row
#print axioms rowProduct
#print axioms rowCriterion
#print axioms oneSidedClass
#print axioms scaled
#print axioms coefficient
#print axioms scaledLaws
#print axioms diagonal
#print axioms fullClass
#print axioms forcedAssoc
#print axioms unitTest
#print axioms scaledRestriction
#print axioms probeClass
#print axioms chartClass
#print axioms nonlocalExample
#print axioms tableDefect
#print axioms tableProduct
#print axioms generalClass
#print axioms fiber
#print axioms readFiber
#print axioms fiberClass
end KUOS.Architecture.C60PhaseObservationV22
