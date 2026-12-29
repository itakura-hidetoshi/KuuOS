import Lean
namespace Madhyamaka.Ch24V16

def IndepA (f : A → B → Y) : Prop := ∀ a a' b, f a b = f a' b
def IndepB (f : A → B → Y) : Prop := ∀ a b b', f a b = f a b'
def Constant (f : A → B → Y) : Prop := ∀ a a' b b', f a b = f a' b'
def InfluenceA (f : A → B → Y) : Prop := ∃ a a' b, f a b ≠ f a' b
def InfluenceB (f : A → B → Y) : Prop := ∃ a b b', f a b ≠ f a b'
def Stable (f : X → Y) (S : X → Prop) : Prop :=
  ∀ x y, S x → S y → f x = f y

theorem coordinates_iff_constant (f : A → B → Y) :
    IndepA f ∧ IndepB f ↔ Constant f := by
  constructor
  · rintro ⟨ha,hb⟩ a a' b b'
    exact (ha a a' b).trans (hb a' b b')
  · intro h
    exact ⟨fun a a' b => h a a' b b, fun a b b' => h a a b b'⟩

theorem influenceA_excludes_independence (f : A → B → Y) :
    InfluenceA f → ¬ IndepA f := by
  rintro ⟨a,a',b,h⟩ hi
  exact h (hi a a' b)

theorem influenceB_excludes_independence (f : A → B → Y) :
    InfluenceB f → ¬ IndepB f := by
  rintro ⟨a,b,b',h⟩ hi
  exact h (hi a b b')

theorem influenceA_excludes_constant (f : A → B → Y) :
    InfluenceA f → ¬ Constant f := by
  intro h hc
  exact influenceA_excludes_independence f h ((coordinates_iff_constant f).mpr hc).1

theorem influenceB_excludes_constant (f : A → B → Y) :
    InfluenceB f → ¬ Constant f := by
  intro h hc
  exact influenceB_excludes_independence f h ((coordinates_iff_constant f).mpr hc).2

theorem constant_restrict (f : A → B → Y) (S : A × B → Prop) :
    Constant f → Stable (fun p : A × B => f p.1 p.2) S := by
  intro h x y _ _
  exact h x.1 y.1 x.2 y.2

theorem stable_restrict (f : X → Y) (S T : X → Prop)
    (h : ∀ x, T x → S x) : Stable f S → Stable f T := by
  intro hs x y hx hy
  exact hs x y (h x hx) (h y hy)

theorem empty_scope_stable (f : X → Y) : Stable f (fun _ => False) := by
  intro x y hx _
  exact False.elim hx

theorem singleton_stable (f : X → Y) (x : X) : Stable f (· = x) := by
  intro a b ha hb
  rw [ha,hb]

theorem constant_value_given_point (f : A → B → Y) (a : A) (b : B) :
    Constant f ↔ ∀ a' b', f a' b' = f a b := by
  constructor
  · intro h a' b'
    exact h a' a b' b
  · intro h a' a'' b' b''
    exact (h a' b').trans (h a'' b'').symm

def bx (a b : Bool) : Bool := a != b
def ba (a b : Bool) : Bool := a && b
def bo (a b : Bool) : Bool := a || b

theorem xor_diagonal_stable :
    Stable (fun p : Bool × Bool => bx p.1 p.2) (fun p => p.1 = p.2) := by
  rintro ⟨a,b⟩ ⟨c,d⟩ hab hcd
  cases a <;> cases b <;> cases c <;> cases d <;> simp_all [bx]

theorem xor_influence_a : InfluenceA bx := ⟨false,true,false,by decide⟩
theorem xor_influence_b : InfluenceB bx := ⟨false,false,true,by decide⟩
theorem xor_not_constant : ¬ Constant bx := influenceA_excludes_constant bx xor_influence_a
theorem xor_joint_flip : bx false false = bx true true := by decide
theorem xor_single_flip : bx false false ≠ bx true false := by decide

theorem diagonal_observation_not_global :
    ¬ (∀ f : Bool → Bool → Bool,
      Stable (fun p : Bool × Bool => f p.1 p.2) (fun p => p.1 = p.2) →
      Constant f) := by
  intro h
  exact xor_not_constant (h bx xor_diagonal_stable)

theorem and_masked (a a' : Bool) : ba a false = ba a' false := by
  simp [ba]
theorem and_exposed : ba false true ≠ ba true true := by decide
theorem and_influence_a : InfluenceA ba := ⟨false,true,true,by decide⟩
theorem and_influence_b : InfluenceB ba := ⟨true,false,true,by decide⟩
theorem or_alternative_left : bo true false = true := by decide
theorem or_alternative_right : bo false true = true := by decide
theorem or_neither_fails : bo false false = false := by decide
theorem or_influence_a : InfluenceA bo := ⟨false,true,false,by decide⟩
theorem or_influence_b : InfluenceB bo := ⟨false,false,true,by decide⟩
theorem or_true_not_unique_conditions :
    ∃ x y : Bool × Bool, x ≠ y ∧ bo x.1 x.2 = true ∧ bo y.1 y.2 = true :=
  ⟨(true,false),(false,true),by decide,by decide,by decide⟩

-- Independently specified allowed edges, not inferred from any observations.
inductive Path (R : X → X → Prop) : X → X → Prop where
  | id (x) : Path R x x
  | snoc : Path R x y → R y z → Path R x z

theorem edge_invariant_path (R : X → X → Prop) (f : X → Y)
    (h : ∀ x y, R x y → f x = f y) {x y} (p : Path R x y) :
    f x = f y := by
  induction p with
  | id => rfl
  | snoc p e ih => exact ih.trans (h _ _ e)

theorem path_invariant_iff_edge (R : X → X → Prop) (f : X → Y) :
    (∀ x y, Path R x y → f x = f y) ↔
    (∀ x y, R x y → f x = f y) := by
  constructor
  · intro h x y e
    exact h x y (.snoc (.id x) e)
  · intro h x y p
    exact edge_invariant_path R f h p

theorem connected_invariant_global (R : X → X → Prop) (f : X → Y)
    (h : ∀ x y, R x y → f x = f y)
    (conn : ∀ x y, Path R x y) : ∀ x y, f x = f y :=
  fun x y => edge_invariant_path R f h (conn x y)

theorem no_edges_local_not_global :
    (∀ x y : Bool, False → x = y) ∧ ¬ (∀ x y : Bool, x = y) :=
  ⟨fun _ _ h => False.elim h, fun h => Bool.noConfusion (h false true)⟩

structure Gate where
  supports : Bool
  authority : Bool
  executed : Bool
  deriving DecidableEq
def available (g : Gate) : Bool := g.supports
def eligible (g : Gate) : Bool := g.supports && g.authority
def actual (g : Gate) : Bool := eligible g && g.executed
def output (_ : Gate) : Bool := true
def observed (g : Gate) : Option Bool := if actual g then some (output g) else none

theorem constant_output (g h : Gate) : output g = output h := rfl
theorem availability_changes : available ⟨true,true,true⟩ ≠ available ⟨false,true,true⟩ := by decide
theorem eligible_needs_support (g : Gate) : eligible g = true → g.supports = true := by
  cases g with
  | mk a b c => cases a <;> cases b <;> simp [eligible]
theorem actual_needs_eligibility (g : Gate) : actual g = true → eligible g = true := by
  unfold actual
  cases eligible g <;> simp
theorem eligibility_not_execution :
    eligible ⟨true,true,false⟩ = true ∧ actual ⟨true,true,false⟩ = false := by decide
theorem support_not_authority :
    available ⟨true,false,true⟩ = true ∧ eligible ⟨true,false,true⟩ = false := by decide
theorem same_value_different_availability :
    output ⟨true,true,true⟩ = output ⟨false,true,true⟩ ∧
    observed ⟨true,true,true⟩ ≠ observed ⟨false,true,true⟩ := by decide
theorem missing_not_false (g : Gate) : observed g ≠ some false := by
  simp [observed,output]
theorem no_support_no_observation (g : Gate) (h : g.supports = false) :
    observed g = none := by simp [observed,actual,eligible,h]

inductive Origin where
  | left | right
  deriving DecidableEq
def current (_ : Origin) : Bool := true
def ancestry (h : Origin) : Bool := match h with | .left => false | .right => true

theorem same_present_different_origin :
    current .left = current .right ∧ ancestry .left ≠ ancestry .right := by decide
theorem no_origin_decoder :
    ¬ ∃ decode : Bool → Origin, ∀ h, decode (current h) = h := by
  rintro ⟨d,h⟩
  have e : Origin.left = Origin.right := (h .left).symm.trans (h .right)
  exact Origin.noConfusion e
theorem origin_recoverable_with_history : ∃ decode : Bool → Origin, ∀ h, decode (ancestry h) = h := by
  refine ⟨fun b => if b then .right else .left, ?_⟩
  intro h
  cases h <;> rfl
theorem nonconstant_hidden_origin : ancestry .left ≠ ancestry .right := by decide

-- Row-only interventions are genuinely available but do not connect the rows.
def rowEdge (x y : Bool × Bool) : Prop := x.1 = y.1 ∧ x.2 ≠ y.2
theorem row_edge_exists : rowEdge (false,false) (false,true) :=
  ⟨rfl,by decide⟩
theorem row_edge_invariant (x y : Bool × Bool) (h : rowEdge x y) :
    x.1 = y.1 := h.1
theorem row_path_invariant (x y : Bool × Bool) (p : Path rowEdge x y) :
    x.1 = y.1 := edge_invariant_path rowEdge Prod.fst row_edge_invariant p
theorem row_path_not_cross :
    ¬ Path rowEdge (false,false) (true,false) := by
  intro p
  exact Bool.noConfusion (row_path_invariant _ _ p)
theorem row_output_not_global :
    ¬ Constant (fun a (_ : Bool) => (a : Bool)) := by
  intro h
  exact Bool.noConfusion (h false true false false)
theorem support_change_not_output_change :
    ∃ g h : Gate, output g = output h ∧ available g ≠ available h :=
  ⟨⟨true,true,true⟩,⟨false,true,true⟩,rfl,by decide⟩
theorem same_available_different_execution :
    ∃ g h : Gate, available g = available h ∧ eligible g = eligible h ∧
      observed g ≠ observed h :=
  ⟨⟨true,true,true⟩,⟨true,true,false⟩,rfl,rfl,by decide⟩

#eval Lean.versionString
#print axioms coordinates_iff_constant
#print axioms influenceA_excludes_independence
#print axioms influenceB_excludes_independence
#print axioms influenceA_excludes_constant
#print axioms influenceB_excludes_constant
#print axioms constant_restrict
#print axioms stable_restrict
#print axioms empty_scope_stable
#print axioms singleton_stable
#print axioms constant_value_given_point
#print axioms xor_diagonal_stable
#print axioms xor_influence_a
#print axioms xor_influence_b
#print axioms xor_not_constant
#print axioms xor_joint_flip
#print axioms xor_single_flip
#print axioms diagonal_observation_not_global
#print axioms and_masked
#print axioms and_exposed
#print axioms and_influence_a
#print axioms and_influence_b
#print axioms or_alternative_left
#print axioms or_alternative_right
#print axioms or_neither_fails
#print axioms or_influence_a
#print axioms or_influence_b
#print axioms or_true_not_unique_conditions
#print axioms edge_invariant_path
#print axioms path_invariant_iff_edge
#print axioms connected_invariant_global
#print axioms no_edges_local_not_global
#print axioms constant_output
#print axioms availability_changes
#print axioms eligible_needs_support
#print axioms actual_needs_eligibility
#print axioms eligibility_not_execution
#print axioms support_not_authority
#print axioms same_value_different_availability
#print axioms missing_not_false
#print axioms no_support_no_observation
#print axioms same_present_different_origin
#print axioms no_origin_decoder
#print axioms origin_recoverable_with_history
#print axioms nonconstant_hidden_origin
#print axioms row_edge_exists
#print axioms row_edge_invariant
#print axioms row_path_invariant
#print axioms row_path_not_cross
#print axioms row_output_not_global
#print axioms support_change_not_output_change
#print axioms same_available_different_execution
end Madhyamaka.Ch24V16
