import R85BU
namespace R85BV
open R85BF
variable {K P Y : Type} [DecidableEq K]
abbrev State (K P : Type) := (K → Nat) × P
variable (w : Nat) (zero : P) (update : K → State K P → P)
  (policy : (K → Prop) → Y)

def advance (a : K) (s : State K P) : State K P :=
  (fun i => if i = a then 0 else s.1 i + 1, update a s)

def trim (s : State K P) : State K P :=
  (fun i => min (s.1 i) w, zero)

def decideSize (s : State K P) : Y :=
  policy (fun i => s.1 i < w)

omit [DecidableEq K] in
theorem active (s : State K P) :
    decideSize w policy (trim w zero s) = decideSize w policy s := by
  unfold decideSize
  apply congrArg policy
  funext i
  apply propext
  change min (s.1 i) w < w ↔ s.1 i < w
  omega

theorem clippedStep : R85BN.Stable (advance update) (trim w zero) := by
  intro a s
  apply Prod.ext
  · funext i
    change min (if i = a then 0 else min (s.1 i) w + 1) w =
      min (if i = a then 0 else s.1 i + 1) w
    split <;> omega
  · rfl

theorem eraseForecast (s : State K P) (test : Test K Y) :
    trace (fun a u => trim w zero (advance update a u)) (decideSize w policy)
      (trim w zero s) test =
    trace (advance update) (decideSize w policy) s test :=
  R85BN.repeated (advance update) (decideSize w policy) (trim w zero)
    (active w zero policy) (clippedStep w zero update) s test

theorem separate (ages : K → Nat) (p q : P) (diff : p ≠ q) :
    (Beh (advance update) (decideSize w policy)).r (ages,p) (ages,q) ∧
    ¬ (Beh (advance update) (fun s => (decideSize w policy s, s.2))).r
      (ages,p) (ages,q) := by
  constructor
  · exact R85BN.kernel (advance update) (decideSize w policy) (trim w p)
      (active w p policy) (clippedStep w p update) _ _ rfl
  · intro h
    exact diff (congrArg (fun z : Y × P => z.2) (h [] trivial))

#print axioms active
#print axioms clippedStep
#print axioms eraseForecast
#print axioms separate
end R85BV
