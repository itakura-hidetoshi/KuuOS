import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V31

-- Qualification and realization are predicates with separately stated bridges.
variable {A B : Prop}
def Mutual (A B : Prop) : Prop := (A → B) ∧ (B → A)
theorem mutual_iff : Mutual A B ↔ (A ↔ B) :=
  ⟨fun h => ⟨h.1,h.2⟩,fun h => ⟨h.mp,h.mpr⟩⟩
theorem absent_A_absent_B (h : Mutual A B) (n : ¬ A) : ¬ B := fun b => n (h.2 b)
theorem absent_B_absent_A (h : Mutual A B) (n : ¬ B) : ¬ A := fun a => n (h.1 a)
theorem both_from_A (h : Mutual A B) (a : A) : A ∧ B := ⟨a,h.1 a⟩
theorem both_from_B (h : Mutual A B) (b : B) : A ∧ B := ⟨h.2 b,b⟩
theorem mutual_false : Mutual False False := ⟨id,id⟩
theorem mutual_true : Mutual True True := ⟨id,id⟩
theorem forward_only : (False → True) ∧ ¬ (True → False) :=
  ⟨False.elim,fun h => h trivial⟩
theorem reverse_only : (False → True) ∧ ¬ Mutual True False :=
  ⟨False.elim,fun h => h.1 trivial⟩
theorem absent_both_not_contradiction : Mutual False False ∧ ¬ (False ∨ False) :=
  ⟨mutual_false,fun h => h.elim id id⟩
theorem negative_A (h : ¬ A → ¬ B) (b : B) : ¬ ¬ A :=
  fun n => h n b
theorem positive_A_classical (h : ¬ A → ¬ B) : B → A := by
  classical
  intro b
  exact Classical.byContradiction (fun n => h n b)

variable {P G W : Type}
def Realized (R : P → G → Prop) (p : P) : Prop := ∃ g, R p g
def Qualification (R : P → G → Prop) (valid : G → Prop) (p : P) : Prop :=
  ∃ g, R p g ∧ valid g
theorem qualification_realized {R : P → G → Prop} {v : G → Prop} {p : P}
    (h : Qualification R v p) : Realized R p := by
  obtain ⟨g,r,_⟩ := h
  exact ⟨g,r⟩
theorem qualification_valid_target {R : P → G → Prop} {v : G → Prop} {p : P}
    (h : Qualification R v p) : ∃ g, v g := by
  obtain ⟨g,_,v⟩ := h
  exact ⟨g,v⟩
theorem goal_and_person_not_realization :
    Nonempty Unit ∧ (∃ _ : Unit, True) ∧ ¬ Realized (fun (_ : Unit) (_ : Unit) => False) () :=
  ⟨⟨()⟩,⟨(),trivial⟩,fun ⟨_,h⟩ => h⟩
theorem realized_not_valid :
    Realized (fun (_ : Unit) (_ : Unit) => True) () ∧
    ¬ Qualification (fun (_ : Unit) (_ : Unit) => True) (fun _ => False) () :=
  ⟨⟨(),trivial⟩,fun ⟨_,_,f⟩ => f⟩
theorem same_target_not_same_actor :
    (∃ p q : Bool, p ≠ q ∧ (fun (_ : Bool) (_ : Unit) => True) p () ∧
      (fun (_ : Bool) (_ : Unit) => True) q ()) :=
  ⟨false,true,by decide,trivial,trivial⟩
def SoundLabel (L Q : P → Prop) : Prop := ∀ p, L p → Q p
def CompleteLabel (L Q : P → Prop) : Prop := ∀ p, Q p → L p
theorem label_sound_not_complete :
    SoundLabel (fun _ : Unit => False) (fun _ => True) ∧
    ¬ CompleteLabel (fun _ : Unit => False) (fun _ => True) :=
  ⟨fun _ => False.elim,fun h => h () trivial⟩
theorem label_complete_not_sound :
    CompleteLabel (fun _ : Unit => True) (fun _ => False) ∧
    ¬ SoundLabel (fun _ : Unit => True) (fun _ => False) :=
  ⟨fun _ => False.elim,fun h => h () trivial⟩
theorem labels_equivalent {L Q : P → Prop} (h : SoundLabel L Q) (k : CompleteLabel L Q)
    (p : P) : L p ↔ Q p := ⟨h p,k p⟩
theorem qualification_not_authority : ¬ (True ∧ False) := fun h => h.2

-- Co-variation depends on the comparison relation (background held fixed).
def Invariant (E : W → W → Prop) (f : W → Bool) : Prop :=
  ∀ x y, E x y → f x = f y
def Varies (E : W → W → Prop) (f : W → Bool) : Prop :=
  ∃ x y, E x y ∧ f x ≠ f y
theorem invariant_no_variation {E : W → W → Prop} {f : W → Bool}
    (h : Invariant E f) : ¬ Varies E f :=
  fun ⟨x,y,e,n⟩ => n (h x y e)
theorem no_variation_invariant {E : W → W → Prop} {f : W → Bool}
    (h : ¬ Varies E f) : Invariant E f := by
  intro x y e
  by_cases hEq : f x = f y
  · exact hEq
  · exact False.elim (h ⟨x,y,e,hEq⟩)
theorem variation_restricted {E F : W → W → Prop} {f : W → Bool}
    (sub : ∀ x y, E x y → F x y) (h : Varies E f) : Varies F f :=
  by
  obtain ⟨x,y,e,n⟩ := h
  exact ⟨x,y,sub x y e,n⟩
theorem invariant_restricted {E F : W → W → Prop} {f : W → Bool}
    (sub : ∀ x y, E x y → F x y) (h : Invariant F f) : Invariant E f :=
  fun x y e => h x y (sub x y e)
theorem variation_not_same_background :
    Varies (fun _ _ : Bool => True) id ∧ ¬ Varies (fun x y : Bool => x = y) id :=
  ⟨⟨true,false,trivial,by decide⟩,fun ⟨_,_,e,n⟩ => n e⟩
theorem fixed_observed_not_global :
    Invariant (fun x y : Bool => x = y) id ∧ ¬ Invariant (fun _ _ : Bool => True) id :=
  ⟨fun _ _ e => e,fun h => (by decide : true ≠ false) (h true false trivial)⟩
theorem same_values_variation {E : W → W → Prop} {f g : W → Bool}
    (eq : ∀ w, f w = g w) (h : Varies E f) : Varies E g := by
  obtain ⟨x,y,e,n⟩ := h
  refine ⟨x,y,e,?_⟩
  intro hEq
  exact n ((eq x).trans (hEq.trans (eq y).symm))
theorem same_values_invariant {E : W → W → Prop} {f g : W → Bool}
    (eq : ∀ w, f w = g w) (h : Invariant E f) : Invariant E g :=
  fun x y e => (eq x).symm.trans ((h x y e).trans (eq y))
theorem local_evidence_not_all_contexts :
    (∀ x : Bool, x = false → id x = false) ∧
    ¬ (∀ x : Bool, id x = false) :=
  ⟨fun _ h => h,fun h => (by decide : true ≠ false) (h true)⟩

-- Two causal toy models agree observationally but interventions disagree.
inductive Dir where | aToB | bToA deriving DecidableEq
def observe (_ : Dir) (u : Bool) : Bool × Bool := (u,u)
def doA (d : Dir) (u a : Bool) : Bool × Bool :=
  match d with
  | .aToB => (a,a)
  | .bToA => (a,u)
def doB (d : Dir) (u b : Bool) : Bool × Bool :=
  match d with
  | .aToB => (u,b)
  | .bToA => (b,b)
theorem obs_agree (u : Bool) : observe .aToB u = observe .bToA u := rfl
theorem obs_diagonal (d : Dir) (u : Bool) : (observe d u).1 = (observe d u).2 := rfl
theorem doA_disagrees (u a : Bool) (h : a ≠ u) :
    doA .aToB u a ≠ doA .bToA u a :=
  fun e => h (congrArg Prod.snd e)
theorem doB_disagrees (u b : Bool) (h : b ≠ u) :
    doB .aToB u b ≠ doB .bToA u b :=
  fun e => h (congrArg Prod.fst e).symm
theorem doA_same_value (u : Bool) : doA .aToB u u = doA .bToA u u := rfl
theorem doB_same_value (u : Bool) : doB .aToB u u = doB .bToA u u := rfl
theorem interventionA_target (d : Dir) (u a : Bool) : (doA d u a).1 = a := by
  cases d <;> rfl
theorem interventionB_target (d : Dir) (u b : Bool) : (doB d u b).2 = b := by
  cases d <;> rfl
theorem passive_no_decoder (dec : (Bool → Bool × Bool) → Dir)
    (h : ∀ d, dec (observe d) = d) : False := by
  have e : dec (observe .aToB) = dec (observe .bToA) := rfl
  rw [h .aToB,h .bToA] at e
  cases e
theorem readA_intervention (d : Dir) :
    (if (doA d false true).2 then Dir.aToB else Dir.bToA) = d := by
  cases d <;> rfl
theorem readB_intervention (d : Dir) :
    (if (doB d false true).1 then Dir.bToA else Dir.aToB) = d := by
  cases d <;> rfl
theorem missing_not_negative : (none : Option Bool) ≠ some false := by
  intro h; cases h

-- Mutual rules support one another only when an independent seed exists.
inductive Node where | a | b deriving DecidableEq
inductive Grounded (rA rB : Prop) : Node → Prop where
  | rootA : rA → Grounded rA rB .a
  | rootB : rB → Grounded rA rB .b
  | makeA : Grounded rA rB .b → Grounded rA rB .a
  | makeB : Grounded rA rB .a → Grounded rA rB .b
variable {rA rB : Prop}
theorem grounded_root {n : Node} (h : Grounded rA rB n) : rA ∨ rB := by
  induction h with
  | rootA h => exact Or.inl h
  | rootB h => exact Or.inr h
  | makeA h ih => exact ih
  | makeB h ih => exact ih
theorem root_both (h : rA ∨ rB) : Grounded rA rB .a ∧ Grounded rA rB .b := by
  cases h with
  | inl a => exact ⟨.rootA a,.makeB (.rootA a)⟩
  | inr b => exact ⟨.makeA (.rootB b),.rootB b⟩
theorem grounded_a_iff : Grounded rA rB .a ↔ rA ∨ rB :=
  ⟨grounded_root,fun h => (root_both h).1⟩
theorem grounded_b_iff : Grounded rA rB .b ↔ rA ∨ rB :=
  ⟨grounded_root,fun h => (root_both h).2⟩
theorem grounded_mutual : Mutual (Grounded rA rB .a) (Grounded rA rB .b) :=
  ⟨Grounded.makeB,Grounded.makeA⟩
theorem no_roots_no_derivation {n : Node} (a : ¬ rA) (b : ¬ rB) :
    ¬ Grounded rA rB n := fun h => (grounded_root h).elim a b
theorem root_removal_alternative : Grounded False True .a ∧ Grounded False True .b :=
  root_both (Or.inr trivial)
theorem root_removal_all : ¬ Grounded False False .a :=
  no_roots_no_derivation id id
theorem same_fixed_valuation_no_ground :
    Mutual True True ∧ ¬ Grounded False False .b :=
  ⟨mutual_true,no_roots_no_derivation id id⟩
theorem root_transport {rA' rB' : Prop} (a : rA → rA') (b : rB → rB')
    {n : Node} (h : Grounded rA rB n) : Grounded rA' rB' n := by
  have e := (grounded_root h).elim (fun x => Or.inl (a x)) (fun x => Or.inr (b x))
  cases n
  · exact (root_both e).1
  · exact (root_both e).2

-- Limited reductio; the bridges are hypotheses, never axioms.
theorem joint_fixed_reductio {sA sB depAB depBA : Prop}
    (bridge : sA ∧ sB → ¬ depAB ∧ ¬ depBA)
    (d : depBA) : ¬ (sA ∧ sB) := fun h => (bridge h).2 d
theorem individual_fixed_reductio {sA sB depAB depBA : Prop}
    (hA : sA → ¬ depAB) (hB : sB → ¬ depBA)
    (a : depAB) (b : depBA) : ¬ sA ∧ ¬ sB :=
  ⟨fun h => hA h a,fun h => hB h b⟩
theorem joint_not_individual :
    ¬ (True ∧ False) ∧ True :=
  ⟨fun h => h.2,trivial⟩
theorem fixed_with_no_dep_consistent : (True → ¬ False) ∧ True :=
  ⟨fun _ h => h,trivial⟩
theorem witness_rejects_fixed {E : W → W → Prop} {f : W → Bool} {fixed : Prop}
    (h : fixed → Invariant E f) (w : Varies E f) : ¬ fixed :=
  fun p => invariant_no_variation (h p) w

-- Same observation image, including a common-cause model.
inductive Model where | forward | reverse | common deriving DecidableEq
def obs3 (_ : Model) (u : Bool) : Bool × Bool := (u,u)
def interveneA (m : Model) (u a : Bool) : Bool × Bool :=
  match m with | .forward => (a,a) | _ => (a,u)
def interveneB (m : Model) (u b : Bool) : Bool × Bool :=
  match m with | .reverse => (b,b) | _ => (u,b)
def fingerprint (m : Model) : Bool × Bool :=
  ((interveneA m false true).2,(interveneB m false true).1)
theorem obs3_agree (m n : Model) : obs3 m = obs3 n := rfl
theorem common_no_cross_A (u a : Bool) : (interveneA .common u a).2 = u := rfl
theorem common_no_cross_B (u b : Bool) : (interveneB .common u b).1 = u := rfl
theorem common_covariation :
    obs3 .common true ≠ obs3 .common false := by decide
theorem one_probe_A_not_enough :
    interveneA .reverse false true = interveneA .common false true := rfl
theorem one_probe_B_not_enough :
    interveneB .forward false true = interveneB .common false true := rfl
def decode3 (p : Bool × Bool) : Model :=
  if p.1 then .forward else if p.2 then .reverse else .common
theorem two_probes_decode (m : Model) : decode3 (fingerprint m) = m := by
  cases m <;> rfl
theorem fingerprint_injective {m n : Model} (h : fingerprint m = fingerprint n) : m = n :=
  (two_probes_decode m).symm.trans ((congrArg decode3 h).trans (two_probes_decode n))
theorem no_factor {M O D : Type} {o : M → O} {d : M → D} {m n : M}
    (h : o m = o n) (diff : d m ≠ d n) :
    ¬ ∃ r : O → D, ∀ m, r (o m) = d m := by
  rintro ⟨r,hr⟩
  exact diff ((hr m).symm.trans ((congrArg r h).trans (hr n)))
theorem obs3_no_decoder :
    ¬ ∃ r : (Bool → Bool × Bool) → Model, ∀ m, r (obs3 m) = m :=
  no_factor (o := obs3) (d := id) (m := .forward) (n := .common)
    rfl (by decide : Model.forward ≠ Model.common)

-- Fixed-point equations do not prescribe a synchronous evolution.
def swap (p : Bool × Bool) : Bool × Bool := (p.2,p.1)
theorem swap_fixed_iff (p : Bool × Bool) : swap p = p ↔ p.1 = p.2 := by
  rcases p with ⟨a,b⟩
  constructor
  · intro h; exact (congrArg Prod.fst h).symm
  · intro h; change a = b at h; subst b; rfl
theorem swap_twice (p : Bool × Bool) : swap (swap p) = p := by
  cases p; rfl
theorem swap_not_converged : swap (true,false) ≠ (true,false) := by decide
theorem temporal_not_from_same_time :
    (∀ t : Nat, (t = 0) ↔ (t = 0)) ∧ ¬ (∀ t : Nat, t = 0 → t + 1 = 0) :=
  ⟨fun _ => Iff.rfl,fun h => (by decide : 1 ≠ 0) (h 0 rfl)⟩

theorem all_A_probes_reverse_common (u a : Bool) :
    interveneA .reverse u a = interveneA .common u a := rfl
theorem all_B_probes_forward_common (u b : Bool) :
    interveneB .forward u b = interveneB .common u b := rfl
theorem no_A_only_decoder :
    ¬ ∃ r : (Bool → Bool → Bool × Bool) → Model, ∀ m, r (interveneA m) = m := by
  apply no_factor (o := interveneA) (d := id) (m := .reverse) (n := .common)
  · funext u a
    exact all_A_probes_reverse_common u a
  · decide
theorem no_B_only_decoder :
    ¬ ∃ r : (Bool → Bool → Bool × Bool) → Model, ∀ m, r (interveneB m) = m := by
  apply no_factor (o := interveneB) (d := id) (m := .forward) (n := .common)
  · funext u b
    exact all_B_probes_forward_common u b
  · decide

#print axioms mutual_iff
#print axioms absent_A_absent_B
#print axioms absent_B_absent_A
#print axioms both_from_A
#print axioms both_from_B
#print axioms mutual_false
#print axioms mutual_true
#print axioms forward_only
#print axioms reverse_only
#print axioms absent_both_not_contradiction
#print axioms negative_A
#print axioms positive_A_classical
#print axioms qualification_realized
#print axioms qualification_valid_target
#print axioms goal_and_person_not_realization
#print axioms realized_not_valid
#print axioms same_target_not_same_actor
#print axioms label_sound_not_complete
#print axioms label_complete_not_sound
#print axioms labels_equivalent
#print axioms qualification_not_authority
#print axioms invariant_no_variation
#print axioms no_variation_invariant
#print axioms variation_restricted
#print axioms invariant_restricted
#print axioms variation_not_same_background
#print axioms fixed_observed_not_global
#print axioms same_values_variation
#print axioms same_values_invariant
#print axioms local_evidence_not_all_contexts
#print axioms obs_agree
#print axioms obs_diagonal
#print axioms doA_disagrees
#print axioms doB_disagrees
#print axioms doA_same_value
#print axioms doB_same_value
#print axioms interventionA_target
#print axioms interventionB_target
#print axioms passive_no_decoder
#print axioms readA_intervention
#print axioms readB_intervention
#print axioms missing_not_negative
#print axioms grounded_root
#print axioms root_both
#print axioms grounded_a_iff
#print axioms grounded_b_iff
#print axioms grounded_mutual
#print axioms no_roots_no_derivation
#print axioms root_removal_alternative
#print axioms root_removal_all
#print axioms same_fixed_valuation_no_ground
#print axioms root_transport
#print axioms joint_fixed_reductio
#print axioms individual_fixed_reductio
#print axioms joint_not_individual
#print axioms fixed_with_no_dep_consistent
#print axioms witness_rejects_fixed
#print axioms obs3_agree
#print axioms common_no_cross_A
#print axioms common_no_cross_B
#print axioms common_covariation
#print axioms one_probe_A_not_enough
#print axioms one_probe_B_not_enough
#print axioms two_probes_decode
#print axioms fingerprint_injective
#print axioms no_factor
#print axioms obs3_no_decoder
#print axioms swap_fixed_iff
#print axioms swap_twice
#print axioms swap_not_converged
#print axioms temporal_not_from_same_time
#print axioms all_A_probes_reverse_common
#print axioms all_B_probes_forward_common
#print axioms no_A_only_decoder
#print axioms no_B_only_decoder

end Madhyamaka.Ch24V31
