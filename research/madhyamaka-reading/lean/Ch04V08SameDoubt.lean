import Mathlib

namespace Madhyamaka.Ch04V08

-- Synthetic warrant model. A bridge is not a premise witness.
inductive Claim where
  | cause | effect | other

inductive Warrant (base : Claim → Prop) (step : Claim → Claim → Prop) : Claim → Prop where
  | seed {c} : base c → Warrant base step c
  | infer {c e} : Warrant base step c → step c e → Warrant base step e

theorem emptyBase {b : Claim → Prop} {s : Claim → Claim → Prop}
    (h : ∀ c, ¬ b c) {c : Claim} : ¬ Warrant b s c := by
  intro w
  induction w with
  | seed hb => exact h _ hb
  | infer _ _ ih => exact ih

def causeOnly (c : Claim) : Prop := c = .cause

def forward (c e : Claim) : Prop := c = .cause ∧ e = .effect

def cycle (c e : Claim) : Prop := forward c e ∨ forward e c

def rank : Claim → Nat
  | .cause => 0
  | .effect => 1
  | .other => 1

theorem forwardRaisesRank {c e} (h : forward c e) : rank c < rank e := by
  rcases h with ⟨rfl, rfl⟩
  exact Nat.zero_lt_succ 0

theorem acyclicIsNotGrounded : forward .cause .effect ∧
    ¬ Warrant (fun _ => False) forward .effect :=
  ⟨⟨rfl, rfl⟩, emptyBase (fun _ h => h)⟩

theorem cycleCannotSeed : cycle .effect .cause ∧ cycle .cause .effect ∧
    ¬ Warrant (fun _ => False) cycle .effect :=
  ⟨Or.inr ⟨rfl, rfl⟩, Or.inl ⟨rfl, rfl⟩, emptyBase (fun _ h => h)⟩

theorem justifiedBridge : Warrant causeOnly forward .effect :=
  .infer (.seed (c := .cause) rfl) ⟨rfl, rfl⟩

theorem baseWithoutBridge : ¬ Warrant causeOnly (fun _ _ => False) .effect := by
  intro w
  cases w with
  | seed h => cases h
  | infer _ h => exact h

-- Conditional explanation and a settled answer have different requirements.
def MayAnswer (premise relation : Prop) : Prop := premise ∧ relation

theorem relationWithoutPremise : (True : Prop) ∧ ¬ MayAnswer False True :=
  ⟨True.intro, fun h => h.1⟩

-- Agreement with the assertion may coexist with absence of support.
def value (effect : Bool) : Claim → Bool
  | .cause => true
  | .effect => effect
  | .other => true

theorem lackOfWarrantIsNotFalsity :
    value true .effect = true ∧ value false .effect = false ∧
    ¬ Warrant (fun _ => False) forward .effect :=
  ⟨rfl, rfl, acyclicIsNotGrounded.2⟩

-- Irrelevant evidence is not automatically an independent support route.
def elsewhere (c : Claim) : Prop := c = .other

theorem unreachableFromElsewhere : ¬ Warrant elsewhere forward .effect := by
  have h : ∀ {c}, Warrant elsewhere forward c → c = .other := by
    intro c w
    induction w with
    | seed hb => exact hb
    | infer _ hs ih =>
        have clash : Claim.cause = .other := hs.1.symm.trans ih
        cases clash
  intro w
  cases h w

theorem cycleCanCarrySeed : Warrant causeOnly cycle .effect :=
  .infer (.seed (c := .cause) rfl) (Or.inl ⟨rfl, rfl⟩)

theorem warrantSound {b : Claim → Prop} {s : Claim → Claim → Prop}
    (holds : Claim → Prop) (seedSound : ∀ c, b c → holds c)
    (stepSound : ∀ c e, s c e → holds c → holds e)
    {c : Claim} (w : Warrant b s c) : holds c := by
  induction w with
  | seed h => exact seedSound _ h
  | infer _ h ih => exact stepSound _ _ h ih

-- Even a recorded link to a supported premise can be semantically unsound.
theorem supportedPremiseNotEnough : causeOnly .cause ∧ forward .cause .effect ∧
    value false .cause = true ∧ value false .effect = false :=
  ⟨rfl, ⟨rfl, rfl⟩, rfl, rfl⟩

#print axioms emptyBase
#print axioms forwardRaisesRank
#print axioms acyclicIsNotGrounded
#print axioms cycleCannotSeed
#print axioms justifiedBridge
#print axioms baseWithoutBridge
#print axioms relationWithoutPremise
#print axioms lackOfWarrantIsNotFalsity
#print axioms unreachableFromElsewhere
#print axioms cycleCanCarrySeed
#print axioms warrantSound
#print axioms supportedPremiseNotEnough

end Madhyamaka.Ch04V08
