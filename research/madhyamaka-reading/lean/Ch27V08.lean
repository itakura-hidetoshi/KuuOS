import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V08

def Supported {C R : Type} (A : C → R → Prop) (r : R) : Prop :=
  ∃ c, A c r
def Total {C R : Type} (A : C → R → Prop) : Prop :=
  ∀ c, ∃ r, A c r
def Functional {C R : Type} (A : C → R → Prop) : Prop :=
  ∀ c r s, A c r → A c s → r = s
def Section {C R : Type} (A : C → R → Prop) (f : C → R) : Prop :=
  ∀ c, A c (f c)
def Compatible {C R : Type} (A : C → R → Prop) (T : C → C → R → R → Prop)
    (f : C → R) : Prop :=
  Section A f ∧ ∀ c d, T c d (f c) (f d)
def Shared {C R : Type} (A : C → R → Prop) (c d : C) : Prop :=
  ∃ r, A c r ∧ A d r

theorem supported_intro {C R : Type} (A : C → R → Prop) (c : C) (r : R)
    (h : A c r) : Supported A r := ⟨c, h⟩

theorem support_mono {C R : Type} (A B : C → R → Prop)
    (h : ∀ c r, A c r → B c r) (r : R) : Supported A r → Supported B r := by
  rintro ⟨c, hc⟩
  exact ⟨c, h c r hc⟩

theorem total_mono {C R : Type} (A B : C → R → Prop)
    (h : ∀ c r, A c r → B c r) : Total A → Total B := by
  intro ht c
  obtain ⟨r, hr⟩ := ht c
  exact ⟨r, h c r hr⟩

theorem functional_restrict {C R : Type} (A B : C → R → Prop)
    (h : ∀ c r, A c r → B c r) : Functional B → Functional A :=
  fun hf c r s hr hs => hf c r s (h c r hr) (h c s hs)

theorem section_total {C R : Type} (A : C → R → Prop) (f : C → R)
    (h : Section A f) : Total A := fun c => ⟨f c, h c⟩

theorem section_support {C R : Type} (A : C → R → Prop) (f : C → R)
    (h : Section A f) (c : C) : Supported A (f c) := ⟨c, h c⟩

theorem total_has_section {C R : Type} (A : C → R → Prop) (h : Total A) :
    ∃ f, Section A f := by
  exact ⟨fun c => Classical.choose (h c), fun c => Classical.choose_spec (h c)⟩

theorem unique_section_pointwise {C R : Type} (A : C → R → Prop) (f g : C → R)
    (hf : Section A f) (hg : Section A g) (hu : Functional A) : ∀ c, f c = g c :=
  fun c => hu c (f c) (g c) (hf c) (hg c)

theorem compatible_section {C R : Type} (A : C → R → Prop)
    (T : C → C → R → R → Prop) (f : C → R) :
    Compatible A T f → Section A f := fun h => h.1

theorem compatible_relax {C R : Type} (A B : C → R → Prop)
    (T U : C → C → R → R → Prop) (f : C → R)
    (hA : ∀ c r, A c r → B c r) (hT : ∀ c d r s, T c d r s → U c d r s) :
    Compatible A T f → Compatible B U f := by
  intro h
  exact ⟨fun c => hA c (f c) (h.1 c), fun c d => hT c d (f c) (f d) (h.2 c d)⟩

theorem total_nonempty_role {C R : Type} (A : C → R → Prop)
    (h : Total A) (c : C) : ∃ r, Supported A r := by
  obtain ⟨r, hr⟩ := h c
  exact ⟨r, ⟨c, hr⟩⟩

theorem no_condition_no_support {C R : Type} (A : C → R → Prop)
    (h : ∀ _c : C, False) (r : R) : ¬ Supported A r := by
  rintro ⟨c, _⟩
  exact h c

theorem shared_individual {C R : Type} (A : C → R → Prop) (c d : C) :
    Shared A c d → (∃ r, A c r) ∧ (∃ s, A d s) := by
  rintro ⟨r, hc, hd⟩
  exact ⟨⟨r, hc⟩, ⟨r, hd⟩⟩

theorem shared_symm {C R : Type} (A : C → R → Prop) (c d : C) :
    Shared A c d → Shared A d c := by
  rintro ⟨r, hc, hd⟩
  exact ⟨r, hd, hc⟩

theorem shared_self_iff {C R : Type} (A : C → R → Prop) (c : C) :
    Shared A c c ↔ ∃ r, A c r := by
  constructor
  · rintro ⟨r, hc, _⟩
    exact ⟨r, hc⟩
  · rintro ⟨r, hc⟩
    exact ⟨r, hc, hc⟩

theorem shared_trans_functional {C R : Type} (A : C → R → Prop)
    (h : Functional A) (c d e : C) :
    Shared A c d → Shared A d e → Shared A c e := by
  rintro ⟨r, hc, hd⟩ ⟨s, hd', he⟩
  have hrs := h d r s hd hd'
  exact ⟨r, hc, hrs ▸ he⟩

def GraphRole {C R : Type} (f : C → R) (c : C) (r : R) : Prop := f c = r

theorem graph_total {C R : Type} (f : C → R) : Total (GraphRole f) :=
  fun c => ⟨f c, rfl⟩

theorem graph_functional {C R : Type} (f : C → R) : Functional (GraphRole f) :=
  fun _ _ _ h k => h.symm.trans k

theorem graph_supported_iff {C R : Type} (f : C → R) (r : R) :
    Supported (GraphRole f) r ↔ ∃ c, f c = r := Iff.rfl

theorem graph_from_section {C R : Type} (A : C → R → Prop) (f : C → R)
    (h : Section A f) (hu : Functional A) (c : C) (r : R) :
    A c r ↔ GraphRole f c r := by
  constructor
  · intro hr
    exact hu c (f c) r (h c) hr
  · intro hr
    exact hr ▸ h c

theorem graph_not_all_roles {C R : Type} (f : C → R) (r : R)
    (h : ∀ c, f c ≠ r) : ¬ Supported (GraphRole f) r := by
  rintro ⟨c, hc⟩
  exact h c hc

def allBool : Bool → Bool → Prop := fun _ _ => True
theorem allBool_total : Total allBool := fun _ => ⟨false, trivial⟩
theorem allBool_not_functional : ¬ Functional allBool := by
  intro h
  have he := h false true false trivial trivial
  contradiction
theorem two_sections : Section allBool (fun _ => true) ∧ Section allBool (fun _ => false) :=
  ⟨fun _ => trivial, fun _ => trivial⟩
theorem common_role_distinct_conditions :
    allBool false true ∧ allBool true true ∧ (false : Bool) ≠ true :=
  ⟨trivial, trivial, by decide⟩

def identityRole : Bool → Bool → Prop := GraphRole id
theorem local_without_shared : Total identityRole ∧ ¬ Shared identityRole false true := by
  refine ⟨graph_total id, ?_⟩
  rintro ⟨r, hc, hd⟩
  have he : false = true := hc.trans hd.symm
  contradiction

def middleRole (c : Option Bool) (r : Bool) : Prop :=
  match c with
  | none => True
  | some b => b = r

theorem shared_nontransitive :
    Shared middleRole (some false) none ∧ Shared middleRole none (some true) ∧
    ¬ Shared middleRole (some false) (some true) := by
  refine ⟨⟨false, rfl, trivial⟩, ⟨true, trivial, rfl⟩, ?_⟩
  rintro ⟨r, hc, hd⟩
  have he : false = true := hc.trans hd.symm
  contradiction

theorem restriction_destroys_total :
    Total allBool ∧ ¬ Total (fun (c : Bool) (_ : Bool) => c = true) := by
  refine ⟨allBool_total, ?_⟩
  intro h
  obtain ⟨_, hc⟩ := h false
  contradiction

def flipEdge (c d r s : Bool) : Prop :=
  if c = false ∧ d = true then s = Bool.not r else s = r

theorem flip_edge_forward : ∀ r, ∃ s, flipEdge false true r s := by
  intro r
  exact ⟨Bool.not r, by simp [flipEdge]⟩

theorem flip_edge_backward : ∀ s, ∃ r, flipEdge false true r s := by
  intro s
  exact ⟨Bool.not s, by cases s <;> simp [flipEdge]⟩

theorem all_pairs_locally_compatible :
    ∀ c d r, ∃ s, allBool c r ∧ allBool d s ∧ flipEdge c d r s := by
  intro c d r
  refine ⟨if c = false ∧ d = true then Bool.not r else r, trivial, trivial, ?_⟩
  cases c <;> cases d <;> cases r <;> simp [flipEdge]

theorem local_backward_compatible :
    ∀ c d s, ∃ r, allBool c r ∧ allBool d s ∧ flipEdge c d r s := by
  intro c d s
  refine ⟨if c = false ∧ d = true then Bool.not s else s, trivial, trivial, ?_⟩
  cases c <;> cases d <;> cases s <;> simp [flipEdge]

theorem flip_no_fixed (b : Bool) : Bool.not b ≠ b := by cases b <;> decide

theorem flip_no_global : ¬ ∃ f, Compatible allBool flipEdge f := by
  rintro ⟨f, h⟩
  have h1 := h.2 false true
  have h2 := h.2 true false
  simp [flipEdge] at h1 h2
  exact flip_no_fixed (f false) (h1.symm.trans h2.symm)

def sameEdge (_c _d r s : Bool) : Prop := s = r
theorem same_has_global : ∃ f, Compatible allBool sameEdge f :=
  ⟨fun _ => false, ⟨fun _ => trivial, fun _ _ => rfl⟩⟩

def flipOption (r : Option Bool) : Option Bool :=
  match r with
  | none => none
  | some b => some (Bool.not b)

theorem flipOption_involutive (r : Option Bool) : flipOption (flipOption r) = r := by
  cases r with
  | none => rfl
  | some b => cases b <;> rfl

theorem flipOption_nonidentity : flipOption (some false) ≠ some false := by decide
theorem flipOption_fixed : flipOption none = none := rfl

def optionEdge (c d : Bool) (r s : Option Bool) : Prop :=
  if c = false ∧ d = true then s = flipOption r else s = r

theorem nonidentity_has_global : ∃ f, Compatible (fun (_ : Bool) (_ : Option Bool) => True) optionEdge f := by
  refine ⟨fun _ => none, fun _ => trivial, ?_⟩
  intro c d
  cases c <;> cases d <;> simp [optionEdge, flipOption]

theorem support_not_identity :
    Supported (fun (_ : Unit) (r : Bool) => r = true) true ∧
    ¬ Supported (fun (_ : Unit) (r : Bool) => r = true) false := by
  refine ⟨⟨(), rfl⟩, ?_⟩
  rintro ⟨_, h⟩
  contradiction

theorem selection_not_exhaustive :
    Section allBool (fun _ => false) ∧ Supported allBool true ∧
    ¬ (∃ c : Bool, (fun _ : Bool => false) c = true) := by
  refine ⟨fun _ => trivial, ⟨false, trivial⟩, ?_⟩
  rintro ⟨_, h⟩
  contradiction

theorem two_way_selection_iff {R : Type} (A : Bool → R → Prop) (p q : R → R) :
    (∃ f : Bool → R, Section A f ∧ f true = p (f false) ∧ f false = q (f true)) ↔
      ∃ r, A false r ∧ A true (p r) ∧ q (p r) = r := by
  constructor
  · rintro ⟨f, hf, hp, hq⟩
    refine ⟨f false, hf false, hp ▸ hf true, ?_⟩
    rw [← hp, ← hq]
  · rintro ⟨r, hr, hs, hq⟩
    refine ⟨fun b => if b then p r else r, ?_, rfl, hq.symm⟩
    intro b
    cases b
    · exact hr
    · exact hs

theorem two_way_unrestricted_iff {R : Type} (p q : R → R) :
    (∃ f : Bool → R, f true = p (f false) ∧ f false = q (f true)) ↔
      ∃ r, q (p r) = r := by
  constructor
  · rintro ⟨f, hp, hq⟩
    exact ⟨f false, hp ▸ hq.symm⟩
  · rintro ⟨r, hr⟩
    exact ⟨fun b => if b then p r else r, rfl, hr.symm⟩

end Madhyamaka.Ch27V08
#print axioms Madhyamaka.Ch27V08.supported_intro
#print axioms Madhyamaka.Ch27V08.support_mono
#print axioms Madhyamaka.Ch27V08.total_mono
#print axioms Madhyamaka.Ch27V08.functional_restrict
#print axioms Madhyamaka.Ch27V08.section_total
#print axioms Madhyamaka.Ch27V08.section_support
#print axioms Madhyamaka.Ch27V08.total_has_section
#print axioms Madhyamaka.Ch27V08.unique_section_pointwise
#print axioms Madhyamaka.Ch27V08.compatible_section
#print axioms Madhyamaka.Ch27V08.compatible_relax
#print axioms Madhyamaka.Ch27V08.total_nonempty_role
#print axioms Madhyamaka.Ch27V08.no_condition_no_support
#print axioms Madhyamaka.Ch27V08.shared_individual
#print axioms Madhyamaka.Ch27V08.shared_symm
#print axioms Madhyamaka.Ch27V08.shared_self_iff
#print axioms Madhyamaka.Ch27V08.shared_trans_functional
#print axioms Madhyamaka.Ch27V08.graph_total
#print axioms Madhyamaka.Ch27V08.graph_functional
#print axioms Madhyamaka.Ch27V08.graph_supported_iff
#print axioms Madhyamaka.Ch27V08.graph_from_section
#print axioms Madhyamaka.Ch27V08.graph_not_all_roles
#print axioms Madhyamaka.Ch27V08.allBool_total
#print axioms Madhyamaka.Ch27V08.allBool_not_functional
#print axioms Madhyamaka.Ch27V08.two_sections
#print axioms Madhyamaka.Ch27V08.common_role_distinct_conditions
#print axioms Madhyamaka.Ch27V08.local_without_shared
#print axioms Madhyamaka.Ch27V08.shared_nontransitive
#print axioms Madhyamaka.Ch27V08.restriction_destroys_total
#print axioms Madhyamaka.Ch27V08.flip_edge_forward
#print axioms Madhyamaka.Ch27V08.flip_edge_backward
#print axioms Madhyamaka.Ch27V08.all_pairs_locally_compatible
#print axioms Madhyamaka.Ch27V08.local_backward_compatible
#print axioms Madhyamaka.Ch27V08.flip_no_fixed
#print axioms Madhyamaka.Ch27V08.flip_no_global
#print axioms Madhyamaka.Ch27V08.same_has_global
#print axioms Madhyamaka.Ch27V08.flipOption_involutive
#print axioms Madhyamaka.Ch27V08.flipOption_nonidentity
#print axioms Madhyamaka.Ch27V08.flipOption_fixed
#print axioms Madhyamaka.Ch27V08.nonidentity_has_global
#print axioms Madhyamaka.Ch27V08.support_not_identity
#print axioms Madhyamaka.Ch27V08.selection_not_exhaustive
#print axioms Madhyamaka.Ch27V08.two_way_selection_iff
#print axioms Madhyamaka.Ch27V08.two_way_unrestricted_iff
