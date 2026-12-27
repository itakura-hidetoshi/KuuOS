import K10Delay
open KanshoK8 KanshoK9 KanshoK10
namespace K10Pressure
set_option autoImplicit false

-- none = no distinguishing word; some true = hit; some false = miss.
def advance (p : Nat) : Option Bool → Nat
  | none => p
  | some true => p - 1
  | some false => min 63 (p+7)

def clock (p : Nat) : Bool := decide (32 ≤ p)

def adjust (p score : Nat) (tick miss hit : Bool) :=
  let aging := if clock p then tick else miss
  let aged := score - (if aging then 1 else 0)
  if hit then min 7 (aged+2) else aged

theorem six (p : Nat) (h : p ≤ 63) (o : Option Bool) : advance p o ≤ 63 := by
  cases o with
  | none => exact h
  | some b => cases b <;> simp only [advance] <;> omega

theorem three (p s : Nat) (h : s ≤ 7) (tick miss hit : Bool) :
    adjust p s tick miss hit ≤ 7 := by
  cases hit <;> simp [adjust] <;> omega

def repeatObs (o : Option Bool) (p : Nat) : Nat → Nat
  | 0 => p
  | n+1 => advance (repeatObs o p n) o

theorem misses (p : Nat) (h : p ≤ 63) (n : Nat) :
    repeatObs (some false) p n = min 63 (p+7*n) := by
  induction n with
  | zero => rw [repeatObs, Nat.mul_zero, Nat.add_zero, Nat.min_eq_right h]
  | succ n ih =>
    rw [repeatObs,ih,advance,Nat.mul_succ]
    omega

theorem hits (p n : Nat) : repeatObs (some true) p n = p-n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [repeatObs,ih,advance]
    omega

theorem switchBounds (p : Nat) (h : p ≤ 63) :
    clock (repeatObs (some false) p 5) = true ∧
    clock (repeatObs (some true) p 32) = false ∧
    clock (repeatObs (some false) 0 4) = false ∧
    clock (repeatObs (some true) 63 31) = true := by
  rw [misses p h,hits]
  refine ⟨decide_eq_true (by omega : 32 ≤ min 63 (p+7*5)),?_,by decide,by decide⟩
  exact decide_eq_false (by omega : ¬ 32 ≤ p-32)

section Replace
variable {W X : Type} (tests : W → X → Prop) (stock : W → Prop)
def swap (w q v : W) := (stock v ∧ v ≠ w) ∨ v = q

theorem lost (x y : X) (w q : W) :
    (splits tests stock x y ∧ ¬ splits tests (swap stock w q) x y) ↔
    (essential tests stock x y w ∧ (tests q x ↔ tests q y)) := by
  rw [deletion]
  constructor
  · rintro ⟨before,no⟩
    refine ⟨⟨before,?_⟩,?_⟩
    · rintro ⟨v,h,d⟩
      exact no ⟨v,Or.inl h,d⟩
    · by_contra d
      exact no ⟨q,Or.inr rfl,d⟩
  · rintro ⟨⟨before,no⟩,same⟩
    refine ⟨before,?_⟩
    rintro ⟨v,h,d⟩
    rcases h with hv|rfl
    · exact no ⟨v,hv,d⟩
    · exact d same

theorem unrecoverable (x y : X) (w q : W) (before : splits tests stock x y)
    (after : ¬ splits tests (swap stock w q) x y) :
    ¬ ∃ f : (W → Prop) → Prop, ∀ a, f (fun v => swap stock w q v ∧ tests v a) = tests w a := by
  have e := ((lost tests stock x y w q).mp ⟨before,after⟩).1
  have same : (fun v => swap stock w q v ∧ tests v x) =
      (fun v => swap stock w q v ∧ tests v y) := by
    funext v
    apply propext
    have k (hv : swap stock w q v) : tests v x ↔ tests v y := by
      by_contra d
      exact after ⟨v,hv,d⟩
    exact ⟨fun ⟨a,b⟩ => ⟨a,(k a).mp b⟩,fun ⟨a,b⟩ => ⟨a,(k a).mpr b⟩⟩
  exact R85CT.noGo (fun a v => swap stock w q v ∧ tests v a) (tests w) x y same
    (fun eq => e.2.1 (Iff.of_eq eq)) id
end Replace

open Kuu.F112.Physical KanshoK3
theorem sharedFeedback (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (i d D : Nat) (bd : d ≤ D)
    (tag : (i+d) % (D+1) = i % (D+1)) (s : Nat) (o : Option Bool)
    (pick : Nat → Nat → List Step → Bool) :
    i+d = i ∧ ∃ b : Bool, l ∈ k8Branches env p [b] ∧ pick (advance s o) (i+d) l ≠ b :=
  K10Delay.freshConflict env p l h i d D bd tag (pick (advance s o))
end K10Pressure
#print axioms K10Pressure.six
#print axioms K10Pressure.three
#print axioms K10Pressure.misses
#print axioms K10Pressure.hits
#print axioms K10Pressure.switchBounds
#print axioms K10Pressure.lost
#print axioms K10Pressure.unrecoverable
#print axioms K10Pressure.sharedFeedback
