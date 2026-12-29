import Lean
namespace Madhyamaka.Ch24V19

-- Domain membership and the admissible comparison are independent inputs.
def Dep (R : C → C → Prop) (f : C → V) : Prop :=
  ∃ a b, R a b ∧ f a ≠ f b
def Inv (R : C → C → Prop) (f : C → V) : Prop :=
  ∀ a b, R a b → f a = f b

theorem dep_not_inv (R : C → C → Prop) (f : C → V) :
    Dep R f → ¬ Inv R f := by
  rintro ⟨a,b,e,d⟩ h
  exact d (h a b e)

theorem universal_bridge (D P Q : O → Prop)
    (cover : ∀ o, D o → P o) (bridge : ∀ o, P o → Q o) :
    ∀ o, D o → Q o := fun o h => bridge o (cover o h)

theorem no_counterexample_in_domain (D P Q : O → Prop)
    (cover : ∀ o, D o → P o) (bridge : ∀ o, P o → Q o) :
    ¬ ∃ o, D o ∧ ¬ Q o := by
  rintro ⟨o,d,n⟩
  exact n (universal_bridge D P Q cover bridge o d)

theorem universal_dependence_excludes_invariant
    (D : O → Prop) (R : O → C → C → Prop) (f : O → C → V)
    (h : ∀ o, D o → Dep (R o) (f o)) :
    ¬ ∃ o, D o ∧ Inv (R o) (f o) := by
  rintro ⟨o,hd,hi⟩
  exact dep_not_inv (R o) (f o) (h o hd) hi

theorem no_counterexample_to_universal_classical (D Q : O → Prop)
    (h : ¬ ∃ o, D o ∧ ¬ Q o) : ∀ o, D o → Q o := by
  classical
  intro o d
  apply Classical.byContradiction
  intro n
  exact h ⟨o,d,n⟩

theorem scope_restrict (D E Q : O → Prop)
    (h : ∀ o, E o → D o) (p : ∀ o, D o → Q o) :
    ∀ o, E o → Q o := fun o e => p o (h o e)

theorem scope_extend_iff (D E Q : O → Prop) :
    (∀ o, D o ∨ E o → Q o) ↔
    (∀ o, D o → Q o) ∧ (∀ o, E o → Q o) := by
  constructor
  · intro h
    exact ⟨fun o d => h o (.inl d), fun o e => h o (.inr e)⟩
  · rintro ⟨a,b⟩ o (d|e)
    · exact a o d
    · exact b o e

theorem finite_cover_transfer (D Q : O → Prop) (sample : List O)
    (covered : ∀ o, D o → o ∈ sample)
    (verified : ∀ o, o ∈ sample → Q o) : ∀ o, D o → Q o :=
  fun o d => verified o (covered o d)

theorem common_pair_implies_individual (R : O → C → C → Prop) (f : O → C → V)
    (h : ∃ a b, ∀ o, R o a b ∧ f o a ≠ f o b) :
    ∀ o, Dep (R o) (f o) := by
  rintro o
  obtain ⟨a,b,w⟩ := h
  exact ⟨a,b,w o⟩

theorem dep_transfer (R : C → C → Prop) (S : D → D → Prop)
    (f : C → V) (g : D → W) (t : C → D) (encode : V → W)
    (edge : ∀ a b, R a b → S (t a) (t b))
    (commute : ∀ a, g (t a) = encode (f a))
    (reflect : ∀ x y, encode x = encode y → x = y) :
    Dep R f → Dep S g := by
  rintro ⟨a,b,e,d⟩
  refine ⟨t a,t b,edge a b e,?_⟩
  intro h
  exact d (reflect _ _ ((commute a).symm.trans (h.trans (commute b))))

theorem actual_pair_transfer (R : C → C → Prop) (S : D → D → Prop)
    (f : C → V) (g : D → W) (t : C → D)
    (a b : C) (h : R a b) (d : f a ≠ f b)
    (edge : R a b → S (t a) (t b))
    (reflection : g (t a) = g (t b) → f a = f b) :
    Dep S g := ⟨t a,t b,edge h,fun e => d (reflection e)⟩

theorem constant_inv (R : C → C → Prop) (v : V) :
    Inv R (fun _ => v) := fun _ _ _ => rfl
theorem constant_not_dep (R : C → C → Prop) (v : V) :
    ¬ Dep R (fun _ => v) := by
  intro h
  exact dep_not_inv R _ h (constant_inv R v)

theorem equality_comparison_inv (f : C → V) :
    Inv (fun a b => a = b) f := fun _ _ e => congrArg f e

inductive Item where | a | b | rule deriving DecidableEq
inductive Context where | c0 | c1 | c2 deriving DecidableEq
def oneHot : Item → Context → Bool
  | .a, .c0 => true
  | .b, .c1 => true
  | .rule, .c2 => true
  | _, _ => false
def allPairs (_ _ : Context) : Prop := True
def Sample (i : Item) : Prop := i = .a ∨ i = .b
def sampleModel : Item → Context → Bool
  | .rule, _ => false
  | o, c => oneHot o c

theorem every_item_individual_witness (i : Item) : Dep allPairs (oneHot i) := by
  cases i
  · exact ⟨.c0,.c1,True.intro,by decide⟩
  · exact ⟨.c1,.c2,True.intro,by decide⟩
  · exact ⟨.c2,.c0,True.intro,by decide⟩

theorem any_pair_misses_item (x y : Context) : ∃ i, oneHot i x = oneHot i y := by
  cases x <;> cases y <;>
    first | exact ⟨.a,by decide⟩ | exact ⟨.b,by decide⟩ | exact ⟨.rule,by decide⟩

theorem no_common_pair :
    ¬ ∃ x y, ∀ i : Item, allPairs x y ∧ oneHot i x ≠ oneHot i y := by
  rintro ⟨x,y,h⟩
  obtain ⟨i,e⟩ := any_pair_misses_item x y
  exact (h i).2 e

theorem no_uniform_pair_despite_all :
    (∀ i, Dep allPairs (oneHot i)) ∧
    ¬ ∃ x y, ∀ i : Item, allPairs x y ∧ oneHot i x ≠ oneHot i y :=
  ⟨every_item_individual_witness,no_common_pair⟩

theorem sample_has_witnesses (i : Item) (h : Sample i) :
    Dep allPairs (sampleModel i) := by
  rcases h with e|e
  · subst i
    exact ⟨.c0,.c1,True.intro,by decide⟩
  · subst i
    exact ⟨.c1,.c2,True.intro,by decide⟩
theorem rule_omitted : ¬ Sample .rule := by
  intro h
  rcases h with e|e <;> contradiction
theorem unseen_rule_invariant : Inv allPairs (sampleModel .rule) :=
  fun _ _ _ => rfl
theorem sample_not_full : ¬ ∀ i, Dep allPairs (sampleModel i) := by
  intro h
  exact dep_not_inv allPairs _ (h .rule) unseen_rule_invariant

theorem no_cover_even_all_sample : ¬ (∀ i, Sample i) :=
  fun h => rule_omitted (h .rule)

theorem bridge_cannot_be_dropped :
    (∀ _i : Item, True → True) ∧ ¬ (∀ _i : Item, True → False) :=
  ⟨fun _ _ => True.intro,fun h => h .a True.intro⟩
theorem domain_cover_cannot_be_dropped :
    (∀ i, Sample i → Dep allPairs (sampleModel i)) ∧
    ¬ (∀ i, Dep allPairs (sampleModel i)) :=
  ⟨sample_has_witnesses,sample_not_full⟩

theorem collapse_value_map_refutes_transfer :
    Dep allPairs (oneHot .a) ∧ ¬ Dep allPairs (fun _ => false) :=
  ⟨every_item_individual_witness .a,constant_not_dep allPairs false⟩
theorem edge_restriction_refutes_transfer :
    Dep allPairs (oneHot .a) ∧
      ¬ Dep (fun (x y : Context) => x = y) (oneHot .a) := by
  exact ⟨every_item_individual_witness .a,
    fun h => dep_not_inv _ _ h (equality_comparison_inv _)⟩

-- Least inductively generated support. Edges do not generate seeds.
inductive Derived (seed : O → Prop) (edge : O → O → Prop) : O → Prop where
  | base {x} : seed x → Derived seed edge x
  | step {x y} : Derived seed edge x → edge x y → Derived seed edge y

theorem derived_has_seed (seed : O → Prop) (edge : O → O → Prop) {x}
    (h : Derived seed edge x) : ∃ r, seed r := by
  induction h with
  | base s => exact ⟨_,s⟩
  | step _ _ ih => exact ih

theorem no_seed_no_derivation (seed : O → Prop) (edge : O → O → Prop)
    (empty : ∀ o, ¬ seed o) (x : O) : ¬ Derived seed edge x := by
  intro h
  obtain ⟨r,s⟩ := derived_has_seed seed edge h
  exact empty r s

theorem derived_sound (seed : O → Prop) (edge : O → O → Prop) (Q : O → Prop)
    (base : ∀ x, seed x → Q x) (preserve : ∀ x y, edge x y → Q x → Q y)
    {x} (d : Derived seed edge x) : Q x := by
  induction d with
  | base h => exact base _ h
  | step _ e ih => exact preserve _ _ e ih

theorem least_closed (seed : O → Prop) (edge : O → O → Prop) (Q : O → Prop)
    (h : ∀ x, seed x → Q x) (k : ∀ x y, Q x → edge x y → Q y) :
    ∀ x, Derived seed edge x → Q x :=
  fun _ d => derived_sound seed edge Q h (fun x y e p => k x y p e) d

theorem derive_mono (seed seed' : O → Prop) (edge edge' : O → O → Prop)
    (s : ∀ x, seed x → seed' x) (e : ∀ x y, edge x y → edge' x y)
    {x} (d : Derived seed edge x) : Derived seed' edge' x := by
  induction d with
  | base h => exact .base (s _ h)
  | step _ h ih => exact .step ih (e _ _ h)

theorem all_scope_if_covered_by_sound_derivations
    (D Q seed : O → Prop) (edge : O → O → Prop)
    (cover : ∀ x, D x → Derived seed edge x)
    (base : ∀ x, seed x → Q x) (preserve : ∀ x y, edge x y → Q x → Q y) :
    ∀ x, D x → Q x :=
  fun x hx => derived_sound seed edge Q base preserve (cover x hx)

def cycleEdges : Item → Item → Prop
  | .a, .rule => True
  | .rule, .b => True
  | .b, .rule => True
  | .rule, .rule => True
  | _, _ => False
def outsideSeed (i : Item) : Prop := i = .a
def emptySeed (_ : Item) : Prop := False

theorem rule_seed_not_assumed : ¬ outsideSeed .rule := by
  intro h
  contradiction
theorem rule_has_self_loop : cycleEdges .rule .rule := True.intro
theorem rule_mutual_cycle :
    cycleEdges .rule .b ∧ cycleEdges .b .rule := ⟨True.intro,True.intro⟩
theorem rule_supported_from_outside : Derived outsideSeed cycleEdges .rule :=
  .step (.base rfl) True.intro
theorem peer_supported_from_rule : Derived outsideSeed cycleEdges .b :=
  .step rule_supported_from_outside True.intro
theorem all_items_derived_with_seed (i : Item) : Derived outsideSeed cycleEdges i := by
  cases i
  · exact .base rfl
  · exact peer_supported_from_rule
  · exact rule_supported_from_outside
theorem all_items_unsupported_without_seed (i : Item) : ¬ Derived emptySeed cycleEdges i :=
  no_seed_no_derivation emptySeed cycleEdges (fun _ h => h) i
theorem self_loop_not_enough : cycleEdges .rule .rule ∧ ¬ Derived emptySeed cycleEdges .rule :=
  ⟨rule_has_self_loop,all_items_unsupported_without_seed .rule⟩
theorem mutual_cycle_not_enough :
    (cycleEdges .rule .b ∧ cycleEdges .b .rule) ∧
    (¬ Derived emptySeed cycleEdges .rule ∧ ¬ Derived emptySeed cycleEdges .b) :=
  ⟨rule_mutual_cycle,all_items_unsupported_without_seed .rule,all_items_unsupported_without_seed .b⟩
theorem supporting_rule_needs_outside_root {seed : Item → Prop}
    (noSelf : ¬ seed .rule) (d : Derived seed cycleEdges .rule) :
    ∃ x, x ≠ Item.rule ∧ seed x := by
  obtain ⟨x,h⟩ := derived_has_seed seed cycleEdges d
  exact ⟨x,fun e => noSelf (e ▸ h),h⟩

theorem validity_not_automatic :
    ¬ ∀ Q : Item → Prop, Derived outsideSeed cycleEdges .rule → Q .rule :=
  fun h => h (fun _ => False) rule_supported_from_outside

-- A closed or even fixed set of circular claims need not be the least support.
def StepOp (seed : O → Prop) (edge : O → O → Prop) (S : O → Prop) (y : O) : Prop :=
  seed y ∨ ∃ x, S x ∧ edge x y
theorem derivation_fixed (seed : O → Prop) (edge : O → O → Prop) (y : O) :
    Derived seed edge y ↔ StepOp seed edge (Derived seed edge) y := by
  constructor
  · intro d
    cases d with
    | base h => exact .inl h
    | step d e => exact .inr ⟨_,d,e⟩
  · rintro (h|⟨x,d,e⟩)
    · exact .base h
    · exact .step d e
theorem fixed_set_contains_least (seed : O → Prop) (edge : O → O → Prop)
    (S : O → Prop) (fixed : ∀ y, S y ↔ StepOp seed edge S y)
    (y : O) (d : Derived seed edge y) : S y := by
  exact derived_sound seed edge S
    (fun x h => (fixed x).mpr (.inl h))
    (fun x z e s => (fixed z).mpr (.inr ⟨x,s,e⟩)) d
def cycleOnly (i : Item) : Prop := i = .b ∨ i = .rule
theorem circular_set_fixed (i : Item) :
    cycleOnly i ↔ StepOp emptySeed cycleEdges cycleOnly i := by
  constructor
  · rintro (h|h)
    · subst i
      exact .inr ⟨.rule,.inr rfl,True.intro⟩
    · subst i
      exact .inr ⟨.b,.inl rfl,True.intro⟩
  · rintro (h|⟨x,h,e⟩)
    · exact False.elim h
    · cases i
      · cases x <;> simp_all [cycleEdges,cycleOnly]
      · exact .inl rfl
      · exact .inr rfl
theorem circular_fixed_not_supported :
    cycleOnly .rule ∧ ¬ Derived emptySeed cycleEdges .rule :=
  ⟨.inr rfl,all_items_unsupported_without_seed .rule⟩
theorem fixed_points_need_not_be_least :
    (∀ i, cycleOnly i ↔ StepOp emptySeed cycleEdges cycleOnly i) ∧
    ∃ i, cycleOnly i ∧ ¬ Derived emptySeed cycleEdges i :=
  ⟨circular_set_fixed,.rule,circular_fixed_not_supported⟩
theorem unknown_domain_extension_can_fail :
    (∀ i, Sample i → Dep allPairs (sampleModel i)) ∧
    (¬ Sample .rule ∧ ¬ Dep allPairs (sampleModel .rule)) :=
  ⟨sample_has_witnesses,rule_omitted,
    fun h => dep_not_inv allPairs _ h unseen_rule_invariant⟩
theorem soundness_missing_edge_preservation :
    Derived outsideSeed cycleEdges .rule ∧
    (∀ i, outsideSeed i → i = Item.a) ∧ ¬ (Item.rule = Item.a) :=
  ⟨rule_supported_from_outside,fun _ h => h,by decide⟩
theorem rule_not_automatic_truth_when_supported :
    ∃ Q : Item → Prop, Derived outsideSeed cycleEdges .rule ∧ ¬ Q .rule :=
  ⟨fun i => i = .a,rule_supported_from_outside,by decide⟩

-- A finite prefix of even an arbitrarily large observation range is not coverage.
def late (N n : Nat) : Bool := decide (N < n)
theorem late_agrees_on_prefix (N n : Nat) (h : n ≤ N) :
    late N n = false := by simp [late, Nat.not_lt_of_ge h]
theorem late_differs_after_prefix (N : Nat) :
    late N (N+1) = true := by simp [late]
theorem late_has_dependency (N : Nat) : Dep (fun (_ _ : Nat) => True) (late N) := by
  refine ⟨N,N+1,True.intro,?_⟩
  rw [late_agrees_on_prefix N N (Nat.le_refl N),late_differs_after_prefix]
  decide
theorem prefix_same_but_dependency_differs (N : Nat) :
    ∃ f g : Nat → Bool, (∀ n, n ≤ N → f n = g n) ∧
      (¬ Dep (fun (_ _ : Nat) => True) f) ∧ Dep (fun (_ _ : Nat) => True) g := by
  refine ⟨fun _ => false,late N,?_,constant_not_dep _ false,late_has_dependency N⟩
  intro n h
  exact (late_agrees_on_prefix N n h).symm
theorem no_prefix_decider_for_dependency (N : Nat) :
    ¬ ∃ d : (Nat → Bool) → Bool,
      (∀ f g, (∀ n, n ≤ N → f n = g n) → d f = d g) ∧
      (∀ f, d f = true ↔ Dep (fun (_ _ : Nat) => True) f) := by
  rintro ⟨d,scope,correct⟩
  obtain ⟨f,g,h,nf,dg⟩ := prefix_same_but_dependency_differs N
  have hg := (correct g).mpr dg
  have hf := (scope f g h).trans hg
  exact nf ((correct f).mp hf)

#eval Lean.versionString
#print axioms dep_not_inv
#print axioms universal_bridge
#print axioms no_counterexample_in_domain
#print axioms universal_dependence_excludes_invariant
#print axioms no_counterexample_to_universal_classical
#print axioms scope_restrict
#print axioms scope_extend_iff
#print axioms finite_cover_transfer
#print axioms common_pair_implies_individual
#print axioms dep_transfer
#print axioms actual_pair_transfer
#print axioms constant_inv
#print axioms constant_not_dep
#print axioms equality_comparison_inv
#print axioms every_item_individual_witness
#print axioms any_pair_misses_item
#print axioms no_common_pair
#print axioms no_uniform_pair_despite_all
#print axioms sample_has_witnesses
#print axioms rule_omitted
#print axioms unseen_rule_invariant
#print axioms sample_not_full
#print axioms no_cover_even_all_sample
#print axioms bridge_cannot_be_dropped
#print axioms domain_cover_cannot_be_dropped
#print axioms collapse_value_map_refutes_transfer
#print axioms edge_restriction_refutes_transfer
#print axioms derived_has_seed
#print axioms no_seed_no_derivation
#print axioms derived_sound
#print axioms least_closed
#print axioms derive_mono
#print axioms all_scope_if_covered_by_sound_derivations
#print axioms rule_seed_not_assumed
#print axioms rule_has_self_loop
#print axioms rule_mutual_cycle
#print axioms rule_supported_from_outside
#print axioms peer_supported_from_rule
#print axioms all_items_derived_with_seed
#print axioms all_items_unsupported_without_seed
#print axioms self_loop_not_enough
#print axioms mutual_cycle_not_enough
#print axioms supporting_rule_needs_outside_root
#print axioms validity_not_automatic
#print axioms derivation_fixed
#print axioms fixed_set_contains_least
#print axioms circular_set_fixed
#print axioms circular_fixed_not_supported
#print axioms fixed_points_need_not_be_least
#print axioms unknown_domain_extension_can_fail
#print axioms soundness_missing_edge_preservation
#print axioms rule_not_automatic_truth_when_supported
#print axioms late_agrees_on_prefix
#print axioms late_differs_after_prefix
#print axioms late_has_dependency
#print axioms prefix_same_but_dependency_differs
#print axioms no_prefix_decider_for_dependency
end Madhyamaka.Ch24V19
