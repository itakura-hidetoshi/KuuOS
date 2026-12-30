import Std

namespace KanshoGuardV8
set_option autoImplicit false
abbrev Row := Nat × Option Nat

def debt (fee : Nat) (r : Row) : Nat :=
  match r.2 with
  | none => 1
  | some t => fee + t - r.1

def peak (fee : Nat) : List Row → Nat
  | [] => 0
  | r :: rs => max (debt fee r) (peak fee rs)

def covered8 (fee : Nat) (r : Row) : Prop :=
  ∃ t, r.2 = some t ∧ fee + t ≤ r.1

theorem item (fee : Nat) (r : Row) : debt fee r = 0 ↔ covered8 fee r := by
  obtain ⟨b,u⟩ := r
  cases u
  · simp [debt,covered8]
  · simp [debt,covered8,Nat.sub_eq_zero_iff_le]

theorem exactGate (fee : Nat) (rs : List Row) :
    peak fee rs = 0 ↔ ∀ r ∈ rs, covered8 fee r := by
  induction rs with
  | nil => simp [peak]
  | cons r rs ih =>
    rw [peak,List.forall_mem_cons,← ih,← item]
    omega

theorem simultaneous {P : Type} (run : P → List Row) (price : P → Nat)
    (propose : P → Prop) (p : P) (h : propose p ∧ peak (price p) (run p) = 0) :
    ∀ r ∈ run p, covered8 (price p) r :=
  (exactGate _ _).mp h.2

theorem noErase (fee : Nat) (rs : List Row) (b : Nat) (h : (b,none) ∈ rs) :
    peak fee rs ≠ 0 := by
  intro pass
  have bad := (exactGate _ _).mp pass _ h
  simp [covered8] at bad

theorem retain {X : Type} (prior : List X) (due : X → Nat) (now : X → Option Nat)
    (fee : Nat) (h : peak fee (prior.map (fun x => (due x,now x))) = 0) :
    ∀ x ∈ prior, ∃ t, now x = some t ∧ fee + t ≤ due x := by
  intro x m
  exact (exactGate _ _).mp h (due x,now x) (List.mem_map.mpr ⟨x,m,rfl⟩)

theorem offset : peak 0 [(2,some 1),(3,some 4)] ≠ 0 ∧
    (1:Nat)+4 = 2+3 := by decide

#print axioms retain
#print axioms item
#print axioms exactGate
#print axioms simultaneous
#print axioms noErase
#print axioms offset
end KanshoGuardV8
