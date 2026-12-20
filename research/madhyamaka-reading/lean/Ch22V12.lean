namespace Madhyamaka.Ch22V12

inductive Family where
  | permanence | bound

inductive Arm where
  | first | second | both | neither

inductive Applicability where
  | established | missing | failed

inductive Evidence where
  | supports | refutes | missing

inductive Verdict where
  | affirmed | refuted | hold | outside

def judge (a : Applicability) (e : Evidence) : Verdict :=
  match a with
  | .failed => .outside
  | .missing => .hold
  | .established => match e with
    | .supports => .affirmed
    | .refutes => .refuted
    | .missing => .hold

structure Context where
  applies : Family → Applicability
  evidence : Family → Arm → Evidence

def assess (c : Context) (f : Family) (a : Arm) : Verdict :=
  judge (c.applies f) (c.evidence f a)

theorem failedScopeNotRefutation (e : Evidence) :
    judge .failed e = .outside := rfl

theorem missingScopeDoesNotAdmitRefutation (e : Evidence) :
    judge .missing e = .hold := rfl

theorem sameEvidenceDifferentScope :
    judge .failed .refutes = .outside ∧
      judge .missing .refutes = .hold ∧
      judge .established .refutes = .refuted := ⟨rfl, rfl, rfl⟩

theorem refutationRequiresEvidence (a : Applicability) (e : Evidence)
    (h : judge a e = .refuted) :
    a = .established ∧ e = .refutes := by
  cases a <;> cases e <;> cases h <;> exact ⟨rfl, rfl⟩

def mixedContext : Context :=
  ⟨(fun f => match f with | .permanence => .failed | .bound => .established),
   (fun _ _ => .supports)⟩

theorem oneFamilyDoesNotDecideAnother (a : Arm) :
    assess mixedContext .permanence a = .outside ∧
      assess mixedContext .bound a = .affirmed := ⟨rfl, rfl⟩

theorem allArmsOutside (c : Context) (f : Family) (h : c.applies f = .failed) :
    ∀ a, assess c f a = .outside := by
  intro a
  unfold assess
  rw [h]
  rfl

theorem assertingOutsideNotContentNegation (p : Prop) (hp : p) :
    judge .failed .missing = .outside ∧ p := ⟨rfl, hp⟩

def assessRetainingEvidence (c : Context) (f : Family) (a : Arm) : Verdict × Evidence :=
  (assess c f a, c.evidence f a)

def pendingContext : Context := ⟨(fun _ => .missing), (fun _ _ => .refutes)⟩

theorem pendingKeepsConditionalEvidence (f : Family) (a : Arm) :
    assessRetainingEvidence pendingContext f a = (.hold, .refutes) := rfl

theorem applicableWithoutClaimEvidence : judge .established .missing = .hold := rfl

def HasAnswer (v : Verdict) : Prop := v = .affirmed ∨ v = .refuted

theorem validAnswerRequiresScope (a : Applicability) (e : Evidence)
    (h : HasAnswer (judge a e)) : a = .established := by
  rcases h with h | h
  · cases a <;> cases e <;> cases h <;> rfl
  · exact (refutationRequiresEvidence a e h).1

#print axioms failedScopeNotRefutation
#print axioms missingScopeDoesNotAdmitRefutation
#print axioms sameEvidenceDifferentScope
#print axioms refutationRequiresEvidence
#print axioms oneFamilyDoesNotDecideAnother
#print axioms allArmsOutside
#print axioms assertingOutsideNotContentNegation

#print axioms pendingKeepsConditionalEvidence
#print axioms applicableWithoutClaimEvidence
#print axioms validAnswerRequiresScope

end Madhyamaka.Ch22V12
