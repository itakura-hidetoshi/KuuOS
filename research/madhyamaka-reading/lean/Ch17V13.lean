namespace Madhyamaka.Ch17V13

inductive Account where
  | earlier | alternative

inductive Scope where
  | localQuestion | anotherQuestion

structure Ledger where
  rejected : Account → Scope → Prop
  announced : Account → Prop
  claimedFit : Account → Scope → Prop
  praised : Account → Prop
  valid : Account → Scope → Prop
  checkedFit : Account → Scope → Prop

def exampleLedger : Ledger where
  rejected := fun a s => a = .earlier ∧ s = .localQuestion
  announced := fun a => a = .alternative
  claimedFit := fun a s => a = .alternative ∧ s = .localQuestion
  praised := fun a => a = .alternative
  valid := fun a s => a = .alternative ∧ s = .localQuestion
  checkedFit := fun _ _ => False

theorem announcement_and_praise_without_check :
    exampleLedger.rejected .earlier .localQuestion ∧
    exampleLedger.announced .alternative ∧
    exampleLedger.claimedFit .alternative .localQuestion ∧
    exampleLedger.praised .alternative ∧
    ¬ exampleLedger.checkedFit .alternative .localQuestion :=
  ⟨⟨rfl, rfl⟩, rfl, ⟨rfl, rfl⟩, rfl, fun h => h⟩

def localCheck : Ledger := { exampleLedger with
  checkedFit := fun a s => a = .alternative ∧ s = .localQuestion }

theorem local_check_without_transport :
    localCheck.checkedFit .alternative .localQuestion ∧
    ¬ localCheck.checkedFit .alternative .anotherQuestion := by
  exact ⟨⟨rfl, rfl⟩, fun h => Scope.noConfusion h.2⟩

theorem matching_check (l : Ledger) {a b : Account} {s t : Scope}
    (ha : a = b) (hs : s = t) (e : l.checkedFit a s) : l.checkedFit b t := by
  cases ha
  cases hs
  exact e

theorem valid_yet_unverified :
    exampleLedger.valid .alternative .localQuestion ∧
    ¬ exampleLedger.checkedFit .alternative .localQuestion :=
  ⟨⟨rfl, rfl⟩, fun e => e⟩

def unsoundPraise : Ledger := { exampleLedger with valid := fun _ _ => False }

theorem praise_without_validity :
    unsoundPraise.praised .alternative ∧
    ¬ unsoundPraise.valid .alternative .localQuestion :=
  ⟨rfl, fun e => e⟩

theorem checked_here_invalid_there :
    localCheck.checkedFit .alternative .localQuestion ∧
    ¬ localCheck.valid .alternative .anotherQuestion :=
  ⟨⟨rfl, rfl⟩, fun e => Scope.noConfusion e.2⟩

theorem sound_check (l : Ledger)
    (sound : ∀ a s, l.checkedFit a s → l.valid a s)
    {a : Account} {s : Scope} (e : l.checkedFit a s) : l.valid a s :=
  sound a s e

theorem applicable_testimony (l : Ledger) {a : Account} {s : Scope}
    (applies : l.praised a → l.valid a s) (e : l.praised a) : l.valid a s :=
  applies e

#print axioms valid_yet_unverified
#print axioms praise_without_validity
#print axioms checked_here_invalid_there
#print axioms sound_check
#print axioms applicable_testimony
#print axioms announcement_and_praise_without_check
#print axioms local_check_without_transport
#print axioms matching_check

end Madhyamaka.Ch17V13
