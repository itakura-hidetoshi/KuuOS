import Mathlib
namespace Madhyamaka.Ch22V15

inductive Result where
  | missing | wrongTarget | pending | supported

structure Report where
  arrived : Bool
  matched : Bool
  grounded : Bool
  label : Nat

def inspect (r : Report) : Result :=
  match r.arrived, r.matched, r.grounded with
  | false, _, _ => .missing
  | true, false, _ => .wrongTarget
  | true, true, false => .pending
  | true, true, true => .supported

def missing : Report := ⟨false, false, false, 7⟩
def wrong : Report := ⟨true, false, true, 7⟩
def lucky : Report := ⟨true, true, false, 7⟩
def checked : Report := ⟨true, true, true, 7⟩

theorem receiptIsNotIdentification :
    inspect missing = .missing ∧ inspect wrong = .wrongTarget := ⟨rfl, rfl⟩

theorem correctLabelIsNotGrounding :
    lucky.label = checked.label ∧
    inspect lucky = .pending ∧ inspect checked = .supported := ⟨rfl, rfl, rfl⟩

inductive Policy where
  | fixed | revisable
inductive Counter where
  | absent | elsewhere | unsupported | verifiedHere

def update (p : Policy) (old : Nat) (counter : Counter) : Option Nat :=
  match p with
  | .fixed => some old
  | .revisable =>
    match counter with
    | .verifiedHere => none
    | .absent => some old
    | .elsewhere => some old
    | .unsupported => some old

theorem initialAgreement (a : Nat) :
    update .fixed a .absent = update .revisable a .absent := rfl

theorem fixedCanRetainError (old truth : Nat) (h : old ≠ truth) :
    update .fixed old .verifiedHere ≠ some truth :=
  fun e => h (Option.some.inj e)

theorem verifiedCounterWithdraws (a : Nat) :
    update .revisable a .verifiedHere = none := rfl

theorem otherTargetOrUnsupportedCannotOverturn (a : Nat) :
    update .revisable a .elsewhere = some a ∧
    update .revisable a .unsupported = some a := ⟨rfl, rfl⟩

def globalGate (localSupport overlap : Bool) : Bool :=
  match localSupport with
  | true => overlap
  | false => false

theorem localNotGlobal :
    inspect checked = .supported ∧ globalGate true false = false := ⟨rfl, rfl⟩

theorem fixedCanBeLucky (truth : Nat) :
    update .fixed truth .unsupported = some truth ∧ inspect lucky = .pending := ⟨rfl, rfl⟩

end Madhyamaka.Ch22V15

#eval Lean.versionString
#print axioms Madhyamaka.Ch22V15.receiptIsNotIdentification
#print axioms Madhyamaka.Ch22V15.correctLabelIsNotGrounding
#print axioms Madhyamaka.Ch22V15.initialAgreement
#print axioms Madhyamaka.Ch22V15.fixedCanRetainError
#print axioms Madhyamaka.Ch22V15.verifiedCounterWithdraws
#print axioms Madhyamaka.Ch22V15.otherTargetOrUnsupportedCannotOverturn
#print axioms Madhyamaka.Ch22V15.localNotGlobal
#print axioms Madhyamaka.Ch22V15.fixedCanBeLucky
