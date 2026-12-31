import KUOS.Architecture.QiC60KanV7_224
import KUOS.Architecture.DependentOriginationEtaPrimePrism
import KUOS.Architecture.DependentOriginationEtaPrimeTorsion

/-! Six-block windows, torsion and signed prism chains.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7225
open KUOS.Architecture.QiC60KanV7224
open KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeTorsion
open KUOS.Architecture.DependentOriginationEtaPrimeBoundary
open KUOS.Architecture.DependentOriginationEtaPrimeWeight
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV183 (frame183 chain183)
open KUOS.Architecture.DependentOriginationEtaV189 (squares189)
open KUOS.Architecture.DependentOriginationEtaPrimeOverlap
open KUOS.Architecture.DependentOriginationEtaPrimeIncidence
open KUOS.Architecture.DependentOriginationEtaPrimeRelay
open KUOS.Architecture.DependentOriginationEtaPrimeDescent
open KUOS.Architecture.DependentOriginationEtaPrimeNorm
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible)
open KUOS.Architecture.DependentOriginationEtaV118 (generators)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions restriction inverseRestriction)
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV143
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146 (observe)
open KUOS.Architecture.DependentOriginationEtaV158
open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV165
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV183 (face183)
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeFocus

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j



local notation "Joint" => joint199


def secondary225 (t : List ℕ) (k : Fin 5) : ℕ :=
  ((phasePB k)^2 * (1 + t[3]!^2 + 10*(t[1]!^2 + t[6]!^2))) % 11

theorem selectedV7225Ten : ∀ k : Fin 5,
    secondary225 [1,3,4,5,1,5,3,9,4,9] k ≠ 0 ∧
    secondary225 [1,9,3,1,5,9,4,3,4,5] k ≠ 0 := by decide

theorem selectedV7225Full (a b c d e k : Fin 5)
    (h : fullPP (tablePP (digitPP a) (digitPP b) (digitPP c) (digitPP d) (digitPP e)) = true) :
    secondary225 (tablePP (digitPP a) (digitPP b) (digitPP c) (digitPP d) (digitPP e)) k ≠ 0 := by
  rcases (classifyPP a b c d e).mp h with r|r
  · rw [r]
    exact (selectedV7225Ten k).1
  · rw [r]
    exact (selectedV7225Ten k).2

theorem selectedV7225Windows (x : Obs) (long : x.s+6 ≤ x.t) :
    ∃ u v w y t : Fin 4 → Joint hc f x.le x.root,
    windowPO hc f x u ∧ windowPO hc f x v ∧ windowPO hc f x w ∧
    windowPO hc f x y ∧ windowPO hc f x t ∧
    u 0 = v 0 ∧ v 1 = w 1 ∧ w 2 = y 2 ∧ y 3 = t 3 ∧ u 3 = t 0 := by
  obtain ⟨z⟩ := (generated158 (x.s+5) x.t).mpr (by omega)
  let a := DependentOriginationEtaV158.Bracket.tip x.s
  let b := DependentOriginationEtaV158.Bracket.tip (x.s+1)
  let c := DependentOriginationEtaV158.Bracket.tip (x.s+2)
  let d := DependentOriginationEtaV158.Bracket.tip (x.s+3)
  let e := DependentOriginationEtaV158.Bracket.tip (x.s+4)
  let U := foldPI hc f x.le x.root (.fork a b) c d e z
  let V := foldPI hc f x.le x.root a (.fork b c) d e z
  let W := foldPI hc f x.le x.root a b (.fork c d) e z
  let Y := foldPI hc f x.le x.root a b c (.fork d e) z
  let T := foldPI hc f x.le x.root a b c d (.fork e z)
  obtain ⟨u,hu,eu⟩ := liftPB hc f x U ⟨x.s+2,x.s+3,x.s+4,x.s+5,.fork a b,c,d,e,z,rfl⟩
  obtain ⟨v,hv,ev⟩ := liftPB hc f x V ⟨x.s+1,x.s+3,x.s+4,x.s+5,a,.fork b c,d,e,z,rfl⟩
  obtain ⟨w,hw,ew⟩ := liftPB hc f x W ⟨x.s+1,x.s+2,x.s+4,x.s+5,a,b,.fork c d,e,z,rfl⟩
  obtain ⟨y,hy,ey⟩ := liftPB hc f x Y ⟨x.s+1,x.s+2,x.s+3,x.s+5,a,b,c,.fork d e,z,rfl⟩
  obtain ⟨t,ht,et⟩ := liftPB hc f x T ⟨x.s+1,x.s+2,x.s+3,x.s+4,a,b,c,d,.fork e z,rfl⟩
  obtain ⟨p,q,r,s⟩ := seamPP hc f x.le x.root a b c d e z
  have m : U 3 = T 0 := by
    unfold U T foldPI
    rw [if_neg (by decide : (3 : Fin 4) ≠ 0),if_neg (by decide : (3 : Fin 4) ≠ 1),
      if_neg (by decide : (3 : Fin 4) ≠ 2),if_pos rfl]
  exact ⟨u,v,w,y,t,hu,hv,hw,hy,ht,Subtype.ext ((eu 0).trans (p.trans (ev 0).symm)),
    Subtype.ext ((ev 1).trans (q.trans (ew 1).symm)),Subtype.ext ((ew 2).trans (r.trans (ey 2).symm)),
    Subtype.ext ((ey 3).trans (s.trans (et 3).symm)),Subtype.ext ((eu 3).trans (m.trans (et 0).symm))⟩

theorem selectedV7225Torsion {A : Type*} [Group A] (ab : ∀ a b : A, a*b = b*a) :
    Function.Injective (fun a : A => a^11) ↔ ∀ a : A, a^11 = 1 → a = 1 := by
  constructor
  · intro h a e
    exact h (show a^11 = (1 : A)^11 by rw [e,one_pow])
  intro h a b e
  change a^11 = b^11 at e
  apply div_eq_one.mp
  apply h
  rw [div_eq_mul_inv,(show Commute a b⁻¹ from ab _ _).mul_pow,inv_pow,e,mul_inv_cancel]

theorem selectedV7225Coprime {A : Type*} [Group A] {a b : A}
    (h : a^11 = b^11) (k : a^60 = b^60) : a = b := by
  have r : a^121 = b^121 := by
    rw [show 121 = 11*11 by decide,pow_mul,pow_mul,h]
  have t : a^120 = b^120 := by
    rw [show 120 = 60*2 by decide,pow_mul,pow_mul,k]
  change a^(120+1) = b^(120+1) at r
  rw [pow_succ a 120,pow_succ b 120,t] at r
  exact mul_left_cancel r

theorem selectedV7225Root (x : Obs) {a b c d e : Joint hc f x.le x.root}
    {u v : Fin 5} (ne : u ≠ v)
    (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (t : copiesPT hc f x a b c d e)
    (sep : ¬ hiddenPT hc f x) (eq : a^60 = b^60) : rootH hc f x 11 :=
  rootPT hc f x ne ha hb t sep (fun h => selectedV7225Coprime h eq)

theorem selectedV7225Residual (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) {a b c d e : Joint hc f x.le x.root}
    {u v : Fin 5} (ne : u ≠ v)
    (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (t : copiesPT hc f x a b c d e) :
    hiddenPT hc f x ∨ (a^11 = b^11 ∧ a^60 ≠ b^60) := by
  rcases residualPT hc f x χ h ne ha hb t with z|⟨n,k⟩
  · exact Or.inl z
  exact Or.inr ⟨k,fun e => n (selectedV7225Coprime k e)⟩

variable (h : i ≤ j) (r : Br i j)
include r in
theorem selectedV7225Global (rule : ∀ {a b : ℕ}, i ≤ a → b ≤ j →
    ∀ x : Sample209 hc f a b, scan hc f x = x → ∀ p, requestH hc f x p →
    testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨
    ∃ l m n o s t : Fin 5, probe224 hc f x l m n o s t ∧
      probe224 hc f x (dbl224 l) (dbl224 m) (dbl224 n) (dbl224 o) (dbl224 s) (dbl224 t) ∧
      ¬ perm224 l m n o s t)))
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact allPB hc f h r ((exactPP hc f).mpr (selectedV7224Pent hc f rule)) F

end Compare
end


open KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7222
open KUOS.Architecture.QiC60SharedEdgeV7122
open KUOS.Architecture.QiC60KanV7221
open KUOS.Architecture.QiC60KanV7220
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7219
open KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 900000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆


local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "J₈" => stdSimplexHomeomorphUnitInterval


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "δ₆" => SimplexCategory.δ
local notation "par₆" => selectedV7120Parity
local notation "vec₆" => selectedV7120Vector
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "d₈" => selectedV7138Winding

variable (L : Layer219) (x : Y₇ _⦋2⦌)


def delta225 := prism224 L x 1 - prism224 L x 0

theorem selectedV7225Step (n m : ℤ) :
    evaluate224 (prism224 L x (n+m) - prism224 L x n) = m := by
  have e := selectedV7223Linear L x n m
  rw [← selectedV7224Prism,← selectedV7224Prism] at e
  rw [map_sub,sub_eq_iff_eq_add,add_comm m (evaluate224 (prism224 L x n))]
  exact_mod_cast e

theorem selectedV7225One : evaluate224 (delta225 L x) = 1 := by
  simpa only [delta225,zero_add] using selectedV7225Step L x 0 1

def section225 : ℤ →+ Chain224 where
  toFun n := n • delta225 L x
  map_zero' := zero_smul _ _
  map_add' _ _ := add_smul _ _ _

theorem selectedV7225Split (n : ℤ) : evaluate224 (section225 L x n) = n := by
  change evaluate224 (n • delta225 L x) = n
  rw [map_zsmul,selectedV7225One,zsmul_eq_mul,Int.cast_id,mul_one]

def model225 (s : ℤ) : M₂ →+ Chain224 :=
  (section225 L x).comp (s • d₈)

theorem selectedV7225Read (s : ℤ) (a : M₂) :
    evaluate224 (model225 L x s a) = s * d₈ a := by
  rw [model225,AddMonoidHom.comp_apply,selectedV7225Split,AddMonoidHom.smul_apply,
    zsmul_eq_mul,Int.cast_id]

theorem selectedV7225Faithful (a b : M₂)
    (h : model225 L x 1 a - model225 L x 1 b ∈ fillings224) : a = b := by
  have e : evaluate224 (model225 L x 1 a - model225 L x 1 b) = 0 := selectedV7224Closed h
  rw [map_sub,selectedV7225Read,selectedV7225Read,one_mul,one_mul,sub_eq_zero] at e
  exact selectedV7205Winding.1 e

def remainder225 (c : Chain224) := c - section225 L x (evaluate224 c)

theorem selectedV7225Blind (c : Chain224) : evaluate224 (remainder225 L x c) = 0 := by
  rw [remainder225,map_sub,selectedV7225Split,sub_self]

theorem selectedV7225Decompose (c : Chain224) (n : ℤ) (d : Chain224)
    (h : c = section225 L x n + d) (z : evaluate224 d = 0) :
    n = evaluate224 c ∧ d = remainder225 L x c := by
  rw [h,map_add,selectedV7225Split,z,add_zero]
  exact ⟨rfl,by rw [remainder225,map_add,selectedV7225Split,z,add_zero,add_sub_cancel_left]⟩

theorem selectedV7225NoFold (n : ℤ) :
    prism224 L x (n+2) - prism224 L x n ∉ fillings224 :=
  fun h => (show n+2 ≠ n by omega) (selectedV7224Rigid L x h)

theorem selectedV7225Transfer
    (locality : ∀ n : ℤ, ∀ k : ℤ, 1 ≤ k → k ≤ 2 →
      defect221 L x (n+k) = defect221 L x n →
      prism224 L x (n+k) - prism224 L x n ∈ fillings224)
    (bound : ∀ n, -1 ≤ wind221 L x (n+1) - wind221 L x n ∧
      wind221 L x (n+1) - wind221 L x n ≤ 1) :
    period223 L x := by
  apply selectedV7224Local L x bound
  intro n k u v e
  have h := selectedV7224Rigid L x (locality n k u v e)
  omega

theorem selectedV7225Compare (s : ℤ)
    (geom : ∀ z, model225 L x s (defect221 L x z) - prism224 L x z ∈ fillings224) :
    period223 L x := by
  refine selectedV7224Descent L x (model225 L x s) ?_ geom
  intro a b
  rw [map_add,sub_self]
  exact AddSubgroup.zero_mem _

end
#print axioms selectedV7225Ten
#print axioms selectedV7225Full
#print axioms selectedV7225Windows
#print axioms selectedV7225Torsion
#print axioms selectedV7225Coprime
#print axioms selectedV7225Root
#print axioms selectedV7225Residual
#print axioms selectedV7225Global
#print axioms selectedV7225Step
#print axioms selectedV7225One
#print axioms selectedV7225Split
#print axioms selectedV7225Read
#print axioms selectedV7225Faithful
#print axioms selectedV7225Blind
#print axioms selectedV7225Decompose
#print axioms selectedV7225NoFold
#print axioms selectedV7225Transfer
#print axioms selectedV7225Compare
end KUOS.Architecture.QiC60KanV7225
