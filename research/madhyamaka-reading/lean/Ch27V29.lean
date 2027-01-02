import Lean
namespace Madhyamaka.Ch27V29

/-! Conditional view-occurrence and validity, not a formalization of universal emptiness. -/
def FiberConst {A B : Type} (q : A → B) (P : A → Prop) : Prop :=
  ∀ a b, q a = q b → (P a ↔ P b)

def Factored {A B : Type} (q : A → B) (P : A → Prop) : Prop :=
  ∃ R : B → Prop, ∀ a, P a ↔ R (q a)

def Image {A B : Type} (q : A → B) (P : A → Prop) (b : B) : Prop :=
  ∃ a, q a = b ∧ P a

def Joint {A : Type} (P Q : A → Prop) (a : A) : Prop := P a ∧ Q a

theorem factor_implies_fiber {A B : Type} {q : A → B} {P : A → Prop}
    (h : Factored q P) : FiberConst q P := by
  obtain ⟨R, hR⟩ := h
  intro a b hab
  rw [hR a, hR b, hab]

theorem fiber_image_exact {A B : Type} {q : A → B} {P : A → Prop}
    (h : FiberConst q P) (a : A) : P a ↔ Image q P (q a) := by
  constructor
  · intro ha
    exact ⟨a, rfl, ha⟩
  · rintro ⟨b, hb, hp⟩
    exact (h b a hb).mp hp

theorem fiber_implies_factor {A B : Type} {q : A → B} {P : A → Prop}
    (h : FiberConst q P) : Factored q P :=
  ⟨Image q P, fiber_image_exact h⟩

theorem factor_iff_fiber {A B : Type} (q : A → B) (P : A → Prop) :
    Factored q P ↔ FiberConst q P :=
  ⟨factor_implies_fiber, fiber_implies_factor⟩

theorem image_joint_forward {A B : Type} (q : A → B) (P Q : A → Prop) (b : B) :
    Image q (Joint P Q) b → Image q P b ∧ Image q Q b := by
  rintro ⟨a, h, hp, hq⟩
  exact ⟨⟨a,h,hp⟩,⟨a,h,hq⟩⟩

theorem image_joint_back_of_left_fiber {A B : Type} {q : A → B} {P Q : A → Prop}
    (h : FiberConst q P) (b : B) :
    Image q P b ∧ Image q Q b → Image q (Joint P Q) b := by
  rintro ⟨⟨a,ha,hp⟩,⟨c,hc,hq⟩⟩
  exact ⟨c,hc,(h a c (ha.trans hc.symm)).mp hp,hq⟩

theorem image_joint_back_of_right_fiber {A B : Type} {q : A → B} {P Q : A → Prop}
    (h : FiberConst q Q) (b : B) :
    Image q P b ∧ Image q Q b → Image q (Joint P Q) b := by
  rintro ⟨⟨a,ha,hp⟩,⟨c,hc,hq⟩⟩
  exact ⟨a,ha,hp,(h c a (hc.trans ha.symm)).mp hq⟩

theorem joint_fiber {A B : Type} {q : A → B} {P Q : A → Prop}
    (hp : FiberConst q P) (hq : FiberConst q Q) : FiberConst q (Joint P Q) := by
  intro a b h
  unfold Joint
  rw [hp a b h, hq a b h]

theorem image_comp {A B C : Type} (q : A → B) (r : B → C) (P : A → Prop) (c : C) :
    Image (r ∘ q) P c ↔ Image r (Image q P) c := by
  constructor
  · rintro ⟨a,h,hp⟩
    exact ⟨q a,h,a,rfl,hp⟩
  · rintro ⟨b,hb,a,ha,hp⟩
    exact ⟨a,(congrArg r ha).trans hb,hp⟩

theorem factor_refinement {A B C : Type} {q : A → B} {r : B → C} {P : A → Prop}
    (h : Factored (r ∘ q) P) : Factored q P := by
  obtain ⟨S,hS⟩ := h
  exact ⟨fun b => S (r b),hS⟩

theorem no_factor_of_collision {A B : Type} {q : A → B} {P : A → Prop}
    (a b : A) (heq : q a = q b) (ha : P a) (hb : ¬ P b) : ¬ Factored q P := by
  intro h
  exact hb ((factor_implies_fiber h a b heq).mp ha)

theorem no_image_implies_local_not {A B : Type} {q : A → B} {P : A → Prop}
    (a : A) (h : ¬ Image q P (q a)) : ¬ P a :=
  fun hp => h ⟨a,rfl,hp⟩

structure Record where
  uttered : Bool
  valid : Bool
  evidence : Bool

def Occ (r : Record) : Prop := r.uttered = true
def Val (r : Record) : Prop := r.valid = true
def Ev (r : Record) : Prop := r.evidence = true
def TrueEvidencedOccurrence (r : Record) : Prop := Occ r ∧ Val r ∧ Ev r

theorem trueEvidencedOccurrence_occ {r : Record} (h : TrueEvidencedOccurrence r) : Occ r := h.1
theorem trueEvidencedOccurrence_val {r : Record} (h : TrueEvidencedOccurrence r) : Val r := h.2.1
theorem trueEvidencedOccurrence_ev {r : Record} (h : TrueEvidencedOccurrence r) : Ev r := h.2.2

theorem occurrence_without_validity : ∃ r, Occ r ∧ ¬ Val r :=
  ⟨⟨true,false,true⟩,rfl,fun h => Bool.noConfusion h⟩

theorem validity_without_occurrence : ∃ r, Val r ∧ ¬ Occ r :=
  ⟨⟨false,true,true⟩,rfl,fun h => Bool.noConfusion h⟩

theorem occurrence_with_validity_without_evidence :
    ∃ r, Occ r ∧ Val r ∧ ¬ TrueEvidencedOccurrence r :=
  ⟨⟨true,true,false⟩,rfl,rfl,fun h => Bool.noConfusion h.2.2⟩

theorem evidence_without_validity : ∃ r, Ev r ∧ ¬ Val r :=
  ⟨⟨true,false,true⟩,rfl,fun h => Bool.noConfusion h⟩

theorem occurrence_factor_by_uttered : Factored Record.uttered Occ :=
  ⟨fun b => b = true,fun _ => Iff.rfl⟩

theorem validity_factor_by_valid : Factored Record.valid Val :=
  ⟨fun b => b = true,fun _ => Iff.rfl⟩

theorem uttered_no_validity_decoder : ¬ Factored Record.uttered Val :=
  no_factor_of_collision ⟨true,true,true⟩ ⟨true,false,true⟩ rfl rfl (fun h => Bool.noConfusion h)

theorem valid_no_occurrence_decoder : ¬ Factored Record.valid Occ :=
  no_factor_of_collision ⟨true,true,true⟩ ⟨false,true,true⟩ rfl rfl (fun h => Bool.noConfusion h)

def OccVal (r : Record) : Bool × Bool := (r.uttered,r.valid)

theorem occval_no_trueEvidencedOccurrence_decoder : ¬ Factored OccVal TrueEvidencedOccurrence :=
  no_factor_of_collision ⟨true,true,true⟩ ⟨true,true,false⟩ rfl ⟨rfl,rfl,rfl⟩
    (fun h => Bool.noConfusion h.2.2)

def constantLabel (_ : Bool) : Unit := ()

theorem separated_witnesses_not_joint :
    Image constantLabel (fun b => b = true) () ∧
    Image constantLabel (fun b => b = false) () ∧
    ¬ Image constantLabel (Joint (fun b => b = true) (fun b => b = false)) () := by
  refine ⟨⟨true,rfl,rfl⟩,⟨false,rfl,rfl⟩,?_⟩
  rintro ⟨b,_,ht,hf⟩
  exact Bool.noConfusion (ht.symm.trans hf)

structure Context where
  subject : Bool
  object : Bool
  time : Bool
  support : Bool

def Enabled (c : Context) : Prop :=
  c.subject = true ∧ c.object = true ∧ c.time = true ∧ c.support = true

theorem enabled_subject {c : Context} (h : Enabled c) : c.subject = true := h.1
theorem enabled_object {c : Context} (h : Enabled c) : c.object = true := h.2.1
theorem enabled_time {c : Context} (h : Enabled c) : c.time = true := h.2.2.1
theorem enabled_support {c : Context} (h : Enabled c) : c.support = true := h.2.2.2

theorem subject_can_be_missing : ∃ c, c.object = true ∧ c.time = true ∧ c.support = true ∧ ¬ Enabled c :=
  ⟨⟨false,true,true,true⟩,rfl,rfl,rfl,fun h => Bool.noConfusion h.1⟩

theorem object_can_be_missing : ∃ c, c.subject = true ∧ c.time = true ∧ c.support = true ∧ ¬ Enabled c :=
  ⟨⟨true,false,true,true⟩,rfl,rfl,rfl,fun h => Bool.noConfusion h.2.1⟩

theorem time_can_be_missing : ∃ c, c.subject = true ∧ c.object = true ∧ c.support = true ∧ ¬ Enabled c :=
  ⟨⟨true,true,false,true⟩,rfl,rfl,rfl,fun h => Bool.noConfusion h.2.2.1⟩

theorem support_can_be_missing : ∃ c, c.subject = true ∧ c.object = true ∧ c.time = true ∧ ¬ Enabled c :=
  ⟨⟨true,true,true,false⟩,rfl,rfl,rfl,fun h => Bool.noConfusion h.2.2.2⟩

def ForgetSupport (c : Context) : Bool × Bool × Bool := (c.subject,c.object,c.time)

theorem forgotten_support_collision : ¬ Factored ForgetSupport Enabled :=
  no_factor_of_collision ⟨true,true,true,true⟩ ⟨true,true,true,false⟩ rfl
    ⟨rfl,rfl,rfl,rfl⟩ (fun h => Bool.noConfusion h.2.2.2)

def Admissible {A : Type} (U : A → Prop) (R : A → A → Prop) : Prop :=
  ∀ a b, R a b → U a ∧ U b

theorem closed_model_no_external_cause {A : Type} {U : A → Prop} {R : A → A → Prop}
    (h : Admissible U R) (a b : A) (ha : ¬ U a) : ¬ R a b :=
  fun hr => ha (h a b hr).1

theorem closed_model_no_external_effect {A : Type} {U : A → Prop} {R : A → A → Prop}
    (h : Admissible U R) (a b : A) (hb : ¬ U b) : ¬ R a b :=
  fun hr => hb (h a b hr).2

theorem closed_model_allows_internal_edge :
    ∃ R : Bool → Bool → Prop, Admissible (fun x => x = true) R ∧ R true true := by
  exact ⟨fun a b => a = true ∧ b = true,fun _ _ h => h,rfl,rfl⟩

theorem domain_closure_requires_condition :
    ¬ Admissible (fun x : Bool => x = true) (fun _ _ => True) := by
  intro h
  exact Bool.noConfusion (h false true True.intro).1

theorem nonempty_fiber_constant_not_empty :
    FiberConst (fun _ : Bool => ()) (fun _ => True) ∧ ∃ _a : Bool, True := by
  exact ⟨fun _ _ _ => Iff.rfl, true, True.intro⟩

theorem same_scope_does_not_force_same_validity :
    ∃ r s : Record, r.uttered = s.uttered ∧ r.evidence = s.evidence ∧ Val r ∧ ¬ Val s :=
  ⟨⟨true,true,true⟩,⟨true,false,true⟩,rfl,rfl,rfl,fun h => Bool.noConfusion h⟩

theorem factor_unique_on_image {A B : Type} {q : A → B} {P : A → Prop}
    {R S : B → Prop} (hr : ∀ a, P a ↔ R (q a)) (hs : ∀ a, P a ↔ S (q a))
    (a : A) : R (q a) ↔ S (q a) :=
  (hr a).symm.trans (hs a)

theorem factor_unique_if_surjective {A B : Type} {q : A → B} {P : A → Prop}
    {R S : B → Prop} (hr : ∀ a, P a ↔ R (q a)) (hs : ∀ a, P a ↔ S (q a))
    (surj : ∀ b, ∃ a, q a = b) (b : B) : R b ↔ S b := by
  obtain ⟨a,ha⟩ := surj b
  rw [← ha]
  exact factor_unique_on_image hr hs a

theorem off_image_unconstrained :
    (∀ _a : Unit, True ↔ (fun _ : Bool => True) true) ∧
    (∀ _a : Unit, True ↔ (fun b : Bool => b = true) true) ∧
    ¬ ((fun _ : Bool => True) false ↔ (fun b : Bool => b = true) false) := by
  exact ⟨fun _ => Iff.rfl,fun _ => ⟨fun _ => rfl,fun _ => True.intro⟩,
    fun h => Bool.noConfusion (h.mp True.intro)⟩

end Madhyamaka.Ch27V29
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V29.factor_implies_fiber
#print axioms Madhyamaka.Ch27V29.fiber_image_exact
#print axioms Madhyamaka.Ch27V29.fiber_implies_factor
#print axioms Madhyamaka.Ch27V29.factor_iff_fiber
#print axioms Madhyamaka.Ch27V29.image_joint_forward
#print axioms Madhyamaka.Ch27V29.image_joint_back_of_left_fiber
#print axioms Madhyamaka.Ch27V29.image_joint_back_of_right_fiber
#print axioms Madhyamaka.Ch27V29.joint_fiber
#print axioms Madhyamaka.Ch27V29.image_comp
#print axioms Madhyamaka.Ch27V29.factor_refinement
#print axioms Madhyamaka.Ch27V29.no_factor_of_collision
#print axioms Madhyamaka.Ch27V29.no_image_implies_local_not
#print axioms Madhyamaka.Ch27V29.trueEvidencedOccurrence_occ
#print axioms Madhyamaka.Ch27V29.trueEvidencedOccurrence_val
#print axioms Madhyamaka.Ch27V29.trueEvidencedOccurrence_ev
#print axioms Madhyamaka.Ch27V29.occurrence_without_validity
#print axioms Madhyamaka.Ch27V29.validity_without_occurrence
#print axioms Madhyamaka.Ch27V29.occurrence_with_validity_without_evidence
#print axioms Madhyamaka.Ch27V29.evidence_without_validity
#print axioms Madhyamaka.Ch27V29.occurrence_factor_by_uttered
#print axioms Madhyamaka.Ch27V29.validity_factor_by_valid
#print axioms Madhyamaka.Ch27V29.uttered_no_validity_decoder
#print axioms Madhyamaka.Ch27V29.valid_no_occurrence_decoder
#print axioms Madhyamaka.Ch27V29.occval_no_trueEvidencedOccurrence_decoder
#print axioms Madhyamaka.Ch27V29.separated_witnesses_not_joint
#print axioms Madhyamaka.Ch27V29.enabled_subject
#print axioms Madhyamaka.Ch27V29.enabled_object
#print axioms Madhyamaka.Ch27V29.enabled_time
#print axioms Madhyamaka.Ch27V29.enabled_support
#print axioms Madhyamaka.Ch27V29.subject_can_be_missing
#print axioms Madhyamaka.Ch27V29.object_can_be_missing
#print axioms Madhyamaka.Ch27V29.time_can_be_missing
#print axioms Madhyamaka.Ch27V29.support_can_be_missing
#print axioms Madhyamaka.Ch27V29.forgotten_support_collision
#print axioms Madhyamaka.Ch27V29.closed_model_no_external_cause
#print axioms Madhyamaka.Ch27V29.closed_model_no_external_effect
#print axioms Madhyamaka.Ch27V29.closed_model_allows_internal_edge
#print axioms Madhyamaka.Ch27V29.domain_closure_requires_condition
#print axioms Madhyamaka.Ch27V29.nonempty_fiber_constant_not_empty
#print axioms Madhyamaka.Ch27V29.same_scope_does_not_force_same_validity
#print axioms Madhyamaka.Ch27V29.factor_unique_on_image
#print axioms Madhyamaka.Ch27V29.factor_unique_if_surjective
#print axioms Madhyamaka.Ch27V29.off_image_unconstrained
