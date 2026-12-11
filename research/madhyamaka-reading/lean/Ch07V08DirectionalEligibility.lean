/- Synthetic model of direction-specific eligibility, not a proof of MMK. -/
namespace Madhyamaka.Ch07V08

inductive Direction where
  | basicToDerivative | derivativeToBasic

structure Trial where
  support : Prop
  evidence : Direction → Prop
  fit : Direction → Prop
  realized : Direction → Prop

def Eligible (s : Trial) (d : Direction) : Prop :=
  s.support ∧ s.evidence d ∧ s.fit d

def BothRealized (s : Trial) : Prop :=
  s.realized .basicToDerivative ∧ s.realized .derivativeToBasic

def forwardOnly : Trial where
  support := True
  evidence := fun _ => True
  fit := fun d => match d with
    | .basicToDerivative => True
    | .derivativeToBasic => False
  realized := fun _ => False

def qualifiedWithoutEffect : Trial where
  support := True
  evidence := fun _ => True
  fit := fun _ => True
  realized := fun _ => False

theorem forward_only : Eligible forwardOnly .basicToDerivative ∧
    ¬ Eligible forwardOnly .derivativeToBasic :=
  ⟨⟨True.intro, True.intro, True.intro⟩, fun h => h.2.2⟩

theorem forward_not_universal_reverse :
    ¬ (∀ s : Trial, Eligible s .basicToDerivative →
      Eligible s .derivativeToBasic) :=
  fun h => forward_only.2 (h forwardOnly forward_only.1)

theorem separate_bridges_suffice (s : Trial)
    (ev : s.evidence .basicToDerivative → s.evidence .derivativeToBasic)
    (fp : s.fit .basicToDerivative → s.fit .derivativeToBasic)
    (h : Eligible s .basicToDerivative) : Eligible s .derivativeToBasic :=
  ⟨h.1, ev h.2.1, fp h.2.2⟩

theorem evidence_alone_not_enough :
    ¬ (∀ s : Trial,
      (s.evidence .basicToDerivative → s.evidence .derivativeToBasic) →
      Eligible s .basicToDerivative → Eligible s .derivativeToBasic) :=
  fun h => forward_only.2 (h forwardOnly (fun x => x) forward_only.1)

theorem both_eligible_without_effect :
    Eligible qualifiedWithoutEffect .basicToDerivative ∧
    Eligible qualifiedWithoutEffect .derivativeToBasic ∧
    ¬ BothRealized qualifiedWithoutEffect :=
  ⟨⟨True.intro, True.intro, True.intro⟩, ⟨True.intro, True.intro, True.intro⟩,
    fun h => h.1⟩

theorem exclusive_condition_without_collapse (s : Trial)
    (d : Direction) (h : ¬ s.fit d) : ¬ Eligible s d := fun q => h q.2.2

structure PhaseClaims where
  laterMutual : Prop
  initialBasic : Prop
  initialDerivative : Prop

def laterOnly : PhaseClaims := ⟨True, False, False⟩

theorem later_without_initial : laterOnly.laterMutual ∧
    ¬ (laterOnly.initialBasic ∨ laterOnly.initialDerivative) :=
  ⟨True.intro, fun h => h.elim (fun x => x) (fun x => x)⟩

theorem later_not_universal_initial :
    ¬ (∀ p : PhaseClaims, p.laterMutual → p.initialBasic) :=
  fun h => later_without_initial.2 (Or.inl (h laterOnly True.intro))

#print axioms later_without_initial
#print axioms later_not_universal_initial
#print axioms forward_only
#print axioms forward_not_universal_reverse
#print axioms separate_bridges_suffice
#print axioms evidence_alone_not_enough
#print axioms both_eligible_without_effect
#print axioms exclusive_condition_without_collapse

end Madhyamaka.Ch07V08
