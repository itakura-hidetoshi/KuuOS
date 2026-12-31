import Lean
namespace Madhyamaka.Ch26V03
-- Operational model: the predicates are stipulated, not doctrinal definitions.
def Contact {C : Type} (window object recognition : C → Prop) :=
  ∃ c, window c ∧ object c ∧ recognition c
def Overlap {C : Type} (p q : C → Prop) := ∃ c, p c ∧ q c
theorem contact_window {C : Type} (w o r : C → Prop) (h : Contact w o r) : ∃ c, w c := by
  obtain ⟨c,hw,_,_⟩ := h; exact ⟨c,hw⟩
theorem contact_object {C : Type} (w o r : C → Prop) (h : Contact w o r) : ∃ c, o c := by
  obtain ⟨c,_,ho,_⟩ := h; exact ⟨c,ho⟩
theorem contact_recognition {C : Type} (w o r : C → Prop) (h : Contact w o r) : ∃ c, r c := by
  obtain ⟨c,_,_,hr⟩ := h; exact ⟨c,hr⟩
theorem contact_pairs {C : Type} (w o r : C → Prop) (h : Contact w o r) :
    Overlap w o ∧ Overlap o r ∧ Overlap w r := by
  obtain ⟨c,hw,ho,hr⟩ := h
  exact ⟨⟨c,hw,ho⟩,⟨c,ho,hr⟩,⟨c,hw,hr⟩⟩
theorem contact_transport {C : Type} (w o r w' o' r' : C → Prop)
    (hw : ∀ c, w c → w' c) (ho : ∀ c, o c → o' c) (hr : ∀ c, r c → r' c)
    (h : Contact w o r) : Contact w' o' r' := by
  obtain ⟨c,a,b,d⟩ := h; exact ⟨c,hw c a,ho c b,hr c d⟩
theorem contact_requires_live {C : Type} (w o r : C → Prop) (h : ∀ c, ¬ w c) :
    ¬ Contact w o r := by
  intro hc; obtain ⟨c,hw,_,_⟩ := hc; exact h c hw
theorem window_not_sufficient : (∃ _c : Unit, True) ∧ ¬ Contact (fun _ : Unit => True) (fun _ => False) (fun _ => True) := by
  refine ⟨⟨(),trivial⟩,?_⟩; intro h; obtain ⟨_,_,f,_⟩ := h; exact f
def w3 (c : Fin 3) : Prop := c.val ≠ 0
def o3 (c : Fin 3) : Prop := c.val ≠ 1
def r3 (c : Fin 3) : Prop := c.val ≠ 2
theorem pairwise_without_common : Overlap w3 o3 ∧ Overlap o3 r3 ∧ Overlap w3 r3 ∧ ¬ Contact w3 o3 r3 := by
  refine ⟨⟨2,by unfold w3; decide,by unfold o3; decide⟩,⟨0,by unfold o3; decide,by unfold r3; decide⟩,⟨1,by unfold w3; decide,by unfold r3; decide⟩,?_⟩
  intro h; obtain ⟨c,hw,ho,hr⟩ := h
  unfold w3 at hw; unfold o3 at ho; unfold r3 at hr
  omega
-- Independently supplied compatibility is an extra condition, not derived from coexistence.
def Aligned {C : Type} (w o r compat : C → Prop) := ∃ c, w c ∧ o c ∧ r c ∧ compat c
theorem aligned_contact {C : Type} (w o r compat : C → Prop) (h : Aligned w o r compat) : Contact w o r := by
  obtain ⟨c,a,b,d,_⟩ := h; exact ⟨c,a,b,d⟩
theorem coexistence_not_alignment : Contact (fun _ : Unit => True) (fun _ => True) (fun _ => True) ∧
    ¬ Aligned (fun _ : Unit => True) (fun _ => True) (fun _ => True) (fun _ => False) := by
  refine ⟨⟨(),trivial,trivial,trivial⟩,?_⟩
  intro h; obtain ⟨_,_,_,_,f⟩ := h; exact f
def Window {N I : Type} (available : N → I → Bool) (n : N) (i : I) := available n i = true
def Recognized {I X R : Type} (f : I → X → Bool → R) (i : I) (x : X) (attend : Bool) := f i x attend
theorem recognition_equal_inputs {I X R : Type} (f : I → X → Bool → R)
    (i j : I) (x y : X) (a b : Bool) (hi : i = j) (hx : x = y) (ha : a = b) :
    Recognized f i x a = Recognized f j y b := by subst j; subst y; subst b; rfl
def toyWindow (n i : Bool) := n == i
def toyRecognition (_i x a : Bool) := x && a
theorem representation_changes_window : Window toyWindow false false ∧ ¬ Window toyWindow true false := by
  unfold Window toyWindow; decide
theorem same_object_different_attention :
    Recognized toyRecognition false true false ≠ Recognized toyRecognition false true true := by decide
theorem different_object_same_recognition :
    Recognized toyRecognition false true false = Recognized toyRecognition false false false := rfl
-- No-data is not observed false.
def report (enabled present : Bool) : Option Bool := if enabled then some present else none
theorem missing_not_negative : report false true ≠ report true false := by decide
theorem missing_world_collision : report false true = report false false := rfl
theorem enabled_separates : report true true ≠ report true false := by decide
theorem report_none_iff (enabled present : Bool) : report enabled present = none ↔ enabled = false := by
  cases enabled <;> cases present <;> decide
theorem false_report_requires_enabled (enabled present : Bool) :
    report enabled present = some false → enabled = true ∧ present = false := by
  cases enabled <;> cases present <;> decide
def refineReport (a b world : Bool) := (report a world, report b world)
theorem refinement_preserves (a b x y : Bool) (h : refineReport a b x = refineReport a b y) :
    report a x = report a y := congrArg Prod.fst h
theorem active_window_splits : report false true = report false false ∧
    refineReport false true true ≠ refineReport false true false := by decide
-- Independent eligibility/compatibility inputs. Probe can open channel but not compel contact.
def actual (enabled present attention compat : Bool) := enabled && present && attention && compat
theorem actual_requires_window (e p a c : Bool) (h : actual e p a c = true) : e = true := by
  cases e <;> cases p <;> cases a <;> cases c <;> simp_all [actual]
theorem actual_requires_present (e p a c : Bool) (h : actual e p a c = true) : p = true := by
  cases e <;> cases p <;> cases a <;> cases c <;> simp_all [actual]
theorem actual_requires_attention (e p a c : Bool) (h : actual e p a c = true) : a = true := by
  cases e <;> cases p <;> cases a <;> cases c <;> simp_all [actual]
theorem actual_requires_compat (e p a c : Bool) (h : actual e p a c = true) : c = true := by
  cases e <;> cases p <;> cases a <;> cases c <;> simp_all [actual]
theorem actual_sufficient : actual true true true true = true := rfl
theorem active_open_not_contact : actual true false true true = false := rfl
theorem open_not_compatible : actual true true true false = false := rfl
theorem no_attention_no_contact : actual true true false true = false := rfl
def nextWindow (old recognized : Bool) := old != recognized
theorem prior_recognition_changes_next : nextWindow false true ≠ nextWindow false false := by decide
theorem time_indexed_feedback (old x a : Bool) :
    nextWindow old (toyRecognition old x a) = (old != (x && a)) := rfl
-- Two different hidden structures agree on natural observations and disagree under intervention.
def causal (u : Bool) := (u,u)
def confounded (u : Bool) := (u,u)
def doCausal (_u x : Bool) := (x,x)
def doConfounded (u x : Bool) := (x,u)
theorem same_observed (u : Bool) : causal u = confounded u := rfl
theorem intervention_separates : doCausal false true ≠ doConfounded false true := by decide
-- Compatibility is not an independently recorded execution.
def Realized {C : Type} (w o r k executed : C → Prop) :=
  ∃ c, w c ∧ o c ∧ r c ∧ k c ∧ executed c
theorem realized_aligned {C : Type} (w o r k e : C → Prop) (h : Realized w o r k e) : Aligned w o r k := by
  obtain ⟨c,a,b,d,j,_⟩ := h; exact ⟨c,a,b,d,j⟩
theorem aligned_not_realized : Aligned (fun _ : Unit => True) (fun _ => True) (fun _ => True) (fun _ => True) ∧
    ¬ Realized (fun _ : Unit => True) (fun _ => True) (fun _ => True) (fun _ => True) (fun _ => False) := by
  refine ⟨⟨(),trivial,trivial,trivial,trivial⟩,?_⟩
  intro h; obtain ⟨_,_,_,_,_,f⟩ := h; exact f
def resultReport (readable executed : Bool) := report readable executed
theorem actual_unobserved : resultReport false true = none := rfl
theorem actual_and_replay_same_value : toyRecognition false true true = toyRecognition false true true ∧
    resultReport true true ≠ resultReport true false := by decide
def mutualSupport (r c : Bool) := r = c ∧ c = r
theorem mutual_two_fixed_points : mutualSupport true true ∧ mutualSupport false false := by
  exact ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
#eval Lean.versionString
#print axioms contact_window
#print axioms contact_object
#print axioms contact_recognition
#print axioms contact_pairs
#print axioms contact_transport
#print axioms contact_requires_live
#print axioms window_not_sufficient
#print axioms pairwise_without_common
#print axioms aligned_contact
#print axioms coexistence_not_alignment
#print axioms recognition_equal_inputs
#print axioms representation_changes_window
#print axioms same_object_different_attention
#print axioms different_object_same_recognition
#print axioms missing_not_negative
#print axioms missing_world_collision
#print axioms enabled_separates
#print axioms report_none_iff
#print axioms false_report_requires_enabled
#print axioms refinement_preserves
#print axioms active_window_splits
#print axioms actual_requires_window
#print axioms actual_requires_present
#print axioms actual_requires_attention
#print axioms actual_requires_compat
#print axioms actual_sufficient
#print axioms active_open_not_contact
#print axioms open_not_compatible
#print axioms no_attention_no_contact
#print axioms prior_recognition_changes_next
#print axioms time_indexed_feedback
#print axioms same_observed
#print axioms intervention_separates
#print axioms realized_aligned
#print axioms aligned_not_realized
#print axioms actual_unobserved
#print axioms actual_and_replay_same_value
#print axioms mutual_two_fixed_points
end Madhyamaka.Ch26V03
