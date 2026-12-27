import K11
open KanshoK8 KanshoK10 KanshoK2 Kansho K11
namespace K11Replay
set_option autoImplicit false

-- Reobservation is generated from residual uncertainty. Validation, veto and
-- permission remain external. A generation equality here uses full counters.
section Review
variable {X Q A : Type} (present : X → Prop) (pool : X → Prop)
  (reply : X → Q → A) (actual : X) (q : Q)
def demand := investigate (learn reply actual pool q) (fun _ => ()) (fun w b => b ↔ present w) ()
def propose (x y : Subject) (valid spent : Bool) :=
  demand present pool reply actual q ∧ (inspectPair x y valid spent).proposed = true

theorem eligibleIff (live : pool actual) (x y : Subject) (valid spent : Bool) :
    propose present pool reply actual q x y valid spent ↔
      (∃ w, pool w ∧ reply w q = reply actual q ∧ ¬ (present w ↔ present actual)) ∧
      pending (classify x y) = true ∧ valid = true ∧ spent = false ∧
      (x.basis = heldBasis ∨ y.basis = heldBasis ∨
       (unresolvedWorld (classify x y) = true ∧
       (x.worldState = "held" ∨ y.worldState = "held"))) := by
  unfold propose demand
  rw [secondOrder present pool reply actual q live,bornIff,proposalIff]

theorem obstructed (x y : Subject) (v s : Bool)
    (h : classify x y = .obstructed ∨ meaning (classify x y) = some false) :
    ¬ propose present pool reply actual q x y v s := by
  intro k
  have bad := (blockedStops x y v s h).symm.trans k.2
  cases bad

theorem once (x y : Subject) (v : Bool) :
    ¬ propose present pool reply actual q x y v true := fun h => spentStops x y v h.2

theorem inducedStep (live : pool actual) (x y : Subject) (v s : Bool)
    (p : propose present pool reply actual q x y v s)
    (sep : ∀ w, pool w → ¬ (present w ↔ present actual) → ∃ u, reply w u ≠ reply actual u) :
    ∃ u w, u ≠ q ∧ learn reply actual pool q w ∧
      ¬ learn reply actual (learn reply actual pool q) u w ∧
      learn reply actual (learn reply actual pool q) u actual :=
  nextObserver present pool reply actual q live
    ((secondOrder present pool reply actual q live).mp p.1) sep
end Review

def safe (want grant veto : Bool) (i t b : Nat) :=
  matched t i b ∧ execute want grant veto i t = true

theorem safeIff (want grant veto : Bool) (i t b : Nat) :
    safe want grant veto i t b ↔ want = true ∧ grant = true ∧ veto = false ∧ i = t := by
  unfold safe
  rw [executeIff]
  exact ⟨fun h => h.2,fun h => ⟨congrArg (fun z => z % (b+1)) h.2.2.2.symm,h⟩⟩

theorem delayedBlock (b : Nat → Nat) (i : Nat) :
    ∃ d, 0 < d ∧ matched (i+d) i (b i) ∧ ¬ safe true true false i (i+d) (b i) := by
  obtain ⟨d,pos,k⟩ := noForecast b i
  refine ⟨d,pos,k,?_⟩
  intro h
  have e := ((safeIff _ _ _ _ _ _).mp h).2.2.2
  omega

def mistakes (age : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => mistakes age n + if age n > 0 ∧ (n+age n) % (envelope age n+1) = n % (envelope age n+1) then 1 else 0

theorem countBound (age : Nat → Nat) (n : Nat) : mistakes age n ≤ envelope age n := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    rw [mistakes,envelope]
    split
    · rename_i h
      have gt : envelope age n < age n := by
        by_contra no
        have eq := (K10Delay.window n (age n) (envelope age n+1) (by omega)).mp h.2
        omega
      omega
    · omega

open Kuu.F112.Physical KanshoK3
theorem directionBlocked (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (t : Nat)
    (pick : Nat → List Step → Bool) :
    safe true true false t t t ∧
    ∃ b : Bool, l ∈ k8Branches env p [b] ∧ pick t l ≠ b :=
  ⟨(safeIff _ _ _ _ _ _).mpr ⟨rfl,rfl,rfl,rfl⟩,
    (K10Delay.freshConflict env p l h t 0 t (Nat.zero_le _) rfl pick).2⟩
end K11Replay

#print axioms K11Replay.eligibleIff
#print axioms K11Replay.obstructed
#print axioms K11Replay.once
#print axioms K11Replay.inducedStep
#print axioms K11Replay.safeIff
#print axioms K11Replay.delayedBlock
#print axioms K11Replay.countBound
#print axioms K11Replay.directionBlocked
