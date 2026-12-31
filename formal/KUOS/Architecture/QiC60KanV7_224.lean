import KUOS.Architecture.DependentOriginationEtaPrimeBoundary
import KUOS.Architecture.QiC60KanV7_223

/-! Two independent phase tests and an oriented winding comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7224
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

def dbl224 (a : Fin 5) : Fin 5 := ⟨2*a.val % 5, Nat.mod_lt _ (by decide)⟩

theorem selectedV7224Square : ∀ a : Fin 5,
    phasePB (dbl224 a) % 11 = phasePB a ^ 2 % 11 := by decide

theorem selectedV7224NoLinear :
    ¬ ∃ p : ℕ →+ ℕ, ∀ a : Fin 5, p (phasePB a) % 11 = phasePB a ^ 2 % 11 := by
  rintro ⟨p,h⟩
  have t := h 0
  have u := h 1
  change p 1 % 11 = 1 at t
  change p 4 % 11 = 5 at u
  have e : p 4 = p 1 + p 1 + p 1 + p 1 := by
    rw [← map_add, ← map_add, ← map_add]
  omega

def perm224 (a b c d e g : Fin 5) : Prop :=
  (a = d ∧ ((b = e ∧ c = g) ∨ (b = g ∧ c = e))) ∨
  (a = e ∧ ((b = d ∧ c = g) ∨ (b = g ∧ c = d))) ∨
  (a = g ∧ ((b = d ∧ c = e) ∨ (b = e ∧ c = d)))

def clash224 (a b c d e g : Fin 5) : Prop :=
  ¬ 11 ∣ phasePB a + phasePB b + phasePB c + 10*(phasePB d + phasePB e + phasePB g)

instance (a b c d e g : Fin 5) : Decidable (perm224 a b c d e g) := by
  unfold perm224
  infer_instance

instance (a b c d e g : Fin 5) : Decidable (clash224 a b c d e g) := by
  unfold clash224
  infer_instance

theorem selectedV7224Separate : ∀ a b c d e g : Fin 5,
    ¬ perm224 a b c d e g → clash224 a b c d e g ∨
    clash224 (dbl224 a) (dbl224 b) (dbl224 c) (dbl224 d) (dbl224 e) (dbl224 g) := by
  decide +kernel

theorem selectedV7224Blind : ¬ clash224 0 0 0 0 1 3 ∧
    clash224 0 0 0 0 2 1 := by decide

def probe224 (x : Obs) (a b c d e g : Fin 5) : Prop :=
  ∃ w v : Fin 4 → Joint hc f x.le x.root,
    windowPO hc f x w ∧ windowPO hc f x v ∧ w 3 = v 0 ∧
    stagePO hc f x a.val (w 0) ∧ stagePO hc f x b.val (w 2) ∧ stagePO hc f x c.val (v 2) ∧
    stagePO hc f x d.val (w 1) ∧ stagePO hc f x e.val (v 1) ∧ stagePO hc f x g.val (v 3)

theorem selectedV7224Probe (x : Obs) {a b c d e g : Fin 5}
    (p : probe224 hc f x a b c d e g) (k : clash224 a b c d e g) : testPB hc f x := by
  obtain ⟨w,v,h,t,r,u⟩ := p
  exact Or.inr ⟨w,v,h,t,r,a,b,c,d,e,g,u.1,u.2.1,u.2.2.1,u.2.2.2.1,
    u.2.2.2.2.1,u.2.2.2.2.2,k⟩

theorem selectedV7224Two (x : Obs) {a b c d e g : Fin 5}
    (p : probe224 hc f x a b c d e g)
    (q : probe224 hc f x (dbl224 a) (dbl224 b) (dbl224 c) (dbl224 d) (dbl224 e) (dbl224 g))
    (h : ¬ perm224 a b c d e g) : testPB hc f x := by
  exact (selectedV7224Separate a b c d e g h).elim
    (selectedV7224Probe hc f x p) (selectedV7224Probe hc f x q)

theorem selectedV7224Pent (r : ∀ {a b : ℕ}, i ≤ a → b ≤ j →
    ∀ x : Sample209 hc f a b, scan hc f x = x → ∀ p, requestH hc f x p →
    testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨
    ∃ l m n o s t : Fin 5, probe224 hc f x l m n o s t ∧
      probe224 hc f x (dbl224 l) (dbl224 m) (dbl224 n) (dbl224 o) (dbl224 s) (dbl224 t) ∧
      ¬ perm224 l m n o s t))) : pent188 hc f i j := by
  apply pentPB hc f
  intro a b u v x h p k
  rcases r u v x h p k with z|⟨e,z|z|⟨_,_,_,_,_,_,y,w,d⟩⟩
  · exact Or.inl z
  · exact Or.inr ⟨e,Or.inl z⟩
  · exact Or.inr ⟨e,Or.inr (Or.inl z)⟩
  · exact Or.inr ⟨e,Or.inr (Or.inr (selectedV7224Two hc f x y w d))⟩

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

def compare224 : M₂ →+ ℤ :=
  (wind221 L x 1 - wind221 L x 0) • d₈

theorem selectedV7224Eval (z : ℤ) :
    compare224 L x (defect221 L x z) = (wind221 L x 1 - wind221 L x 0) * wind221 L x z := by
  simp only [compare224, AddMonoidHom.smul_apply, zsmul_eq_mul, wind221]

theorem selectedV7224Period (h : straight221 (wind221 L x)) :
    ∀ z, flux223 L x z = (compare224 L x (defect221 L x z) : ℝ) := by
  let r := -(wind221 L x 1 - wind221 L x 0)*wind221 L x 0
  have a := selectedV7223Necessary L x r ((selectedV7221Oriented L x r h).mpr rfl)
  intro z
  have e := selectedV7223Linear L x r (z-r)
  rw [show r+(z-r) = z by omega,a,zero_add] at e
  rw [e,selectedV7224Eval,selectedV7221Signed _ h z]
  congr 1
  unfold r
  have b := (h 0).1
  norm_num at b
  rcases b with k|k <;> rw [k] <;> ring

theorem selectedV7224Iff : period223 L x ↔ straight221 (wind221 L x) :=
  ⟨selectedV7223Straight L x,fun h => ⟨compare224 L x,selectedV7224Period L x h⟩⟩

theorem selectedV7224Local (bound : ∀ n, -1 ≤ wind221 L x (n+1) - wind221 L x n ∧
    wind221 L x (n+1) - wind221 L x n ≤ 1)
    (sep : ∀ n, ∀ k : ℤ, 1 ≤ k → k ≤ 2 → defect221 L x (n+k) ≠ defect221 L x n) :
    period223 L x := by
  apply (selectedV7224Iff L x).mpr
  intro n
  have neq (k : ℤ) (u : 1 ≤ k) (v : k ≤ 2) : wind221 L x (n+k) ≠ wind221 L x n :=
    fun t => sep n k u v (selectedV7205Winding.1 t)
  have a := bound n
  have b := neq 1 le_rfl (by decide)
  exact ⟨by omega,neq 2 (by decide) le_rfl⟩

end
#print axioms selectedV7224Square
#print axioms selectedV7224NoLinear
#print axioms selectedV7224Separate
#print axioms selectedV7224Blind
#print axioms selectedV7224Probe
#print axioms selectedV7224Two
#print axioms selectedV7224Pent
#print axioms selectedV7224Eval
#print axioms selectedV7224Period
#print axioms selectedV7224Iff
#print axioms selectedV7224Local
end KUOS.Architecture.QiC60KanV7224
