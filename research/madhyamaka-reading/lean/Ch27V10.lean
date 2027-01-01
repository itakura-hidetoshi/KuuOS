import Lean
#eval Lean.versionString

namespace Madhyamaka.Ch27V10

universe u v w x
variable {P : Type u} {M : Type v} {Y : Type w} {C : Type x}

def DirectIndependent (f : P → M → Y) : Prop :=
  ∀ p q m, f p m = f q m

def Trajectory (g : P → M) (f : P → M → Y) (p : P) : Y := f p (g p)

def TotalIndependent (g : P → M) (f : P → M → Y) : Prop :=
  ∀ p q, Trajectory g f p = Trajectory g f q

def MediatorIndependent (f : P → M → Y) : Prop :=
  ∀ p m n, f p m = f p n

def AgreesOn {A : Type u} {B : Type v} (s : A → Prop) (f h : A → B) : Prop :=
  ∀ a, s a → f a = h a

def FeasibleDirectIndependent (s : P → M → Prop) (f : P → M → Y) : Prop :=
  ∀ p q m, s p m → s q m → f p m = f q m

def Retains (g : P → M) (k : P → C) : Prop :=
  ∀ p q, g p = g q → k p = k q

theorem direct_factor_at (f : P → M → Y) (p₀ : P)
    (h : DirectIndependent f) : ∀ p m, f p m = f p₀ m :=
  fun p m => h p p₀ m

theorem direct_of_factor (f : P → M → Y) (h : M → Y)
    (hf : ∀ p m, f p m = h m) : DirectIndependent f :=
  fun p q m => (hf p m).trans (hf q m).symm

theorem direct_iff_factor (f : P → M → Y) (p₀ : P) :
    DirectIndependent f ↔ ∃ h : M → Y, ∀ p m, f p m = h m := by
  constructor
  · intro h
    exact ⟨f p₀, direct_factor_at f p₀ h⟩
  · rintro ⟨h, hh⟩
    exact direct_of_factor f h hh

theorem mediator_factor_at (f : P → M → Y) (m₀ : M)
    (h : MediatorIndependent f) : ∀ p m, f p m = f p m₀ :=
  fun p m => h p m m₀

theorem mediator_iff_factor (f : P → M → Y) (m₀ : M) :
    MediatorIndependent f ↔ ∃ h : P → Y, ∀ p m, f p m = h p := by
  constructor
  · intro h
    exact ⟨fun p => f p m₀, mediator_factor_at f m₀ h⟩
  · rintro ⟨h, hh⟩ p m n
    exact (hh p m).trans (hh p n).symm

theorem direct_total_factor (g : P → M) (f : P → M → Y)
    (p₀ : P) (h : DirectIndependent f) :
    ∀ p, Trajectory g f p = f p₀ (g p) :=
  fun p => h p p₀ (g p)

theorem direct_total_iff (g : P → M) (f : P → M → Y)
    (p₀ : P) (h : DirectIndependent f) :
    TotalIndependent g f ↔ ∀ p q, f p₀ (g p) = f p₀ (g q) := by
  constructor
  · intro ht p q
    exact (h p p₀ (g p)).symm.trans ((ht p q).trans (h q p₀ (g q)))
  · intro ht p q
    exact (h p p₀ (g p)).trans ((ht p q).trans (h q p₀ (g q)).symm)

theorem direct_const_mediator_total (g : P → M) (f : P → M → Y)
    (hd : DirectIndependent f) (hg : ∀ p q, g p = g q) :
    TotalIndependent g f := by
  intro p q
  unfold Trajectory
  rw [hg p q]
  exact hd p q (g q)

theorem both_independent_total (g : P → M) (f : P → M → Y)
    (hd : DirectIndependent f) (hm : MediatorIndependent f) :
    TotalIndependent g f := by
  intro p q
  exact (hd p q (g p)).trans (hm q (g p) (g q))

theorem fixed_mediator_total_iff (m : M) (f : P → M → Y) :
    TotalIndependent (fun _ => m) f ↔ ∀ p q, f p m = f q m := Iff.rfl

theorem mediator_independent_total_iff_direct (g : P → M) (f : P → M → Y)
    (hm : MediatorIndependent f) :
    TotalIndependent g f ↔ DirectIndependent f := by
  constructor
  · intro ht p q m
    exact (hm p m (g p)).trans ((ht p q).trans (hm q (g q) m))
  · intro hd
    exact both_independent_total g f hd hm

theorem total_difference_or (g : P → M) (f : P → M → Y)
    (p q : P) (h : Trajectory g f p ≠ Trajectory g f q) :
    f p (g p) ≠ f q (g p) ∨ f q (g p) ≠ f q (g q) := by
  classical
  by_cases he : f p (g p) = f q (g p)
  · right
    intro h₂
    exact h (he.trans h₂)
  · exact Or.inl he

theorem direct_difference_cancels (g : P → M) (f : P → M → Y)
    (p q : P) (ht : Trajectory g f p = Trajectory g f q)
    (hd : f p (g p) ≠ f q (g p)) :
    f q (g p) ≠ f q (g q) := by
  intro hm
  exact hd (ht.trans hm.symm)

theorem total_difference_without_direct (g : P → M) (f : P → M → Y)
    (hd : DirectIndependent f) (p q : P)
    (ht : Trajectory g f p ≠ Trajectory g f q) :
    g p ≠ g q := by
  intro h
  apply ht
  unfold Trajectory
  rw [h]
  exact hd p q (g q)

theorem retains_trajectory (g : P → M) (f : P → M → Y)
    (hd : DirectIndependent f) :
    ∀ p q, g p = g q → Trajectory g f p = Trajectory g f q := by
  intro p q h
  unfold Trajectory
  rw [h]
  exact hd p q (g q)

theorem retains_comp (g : P → M) (k : P → C) (h : M → Y)
    (hr : ∀ p q, h (g p) = h (g q) → k p = k q) : Retains g k :=
  fun p q e => hr p q (congrArg h e)

theorem direct_feasible (s : P → M → Prop) (f : P → M → Y)
    (h : DirectIndependent f) : FeasibleDirectIndependent s f :=
  fun p q m _ _ => h p q m

theorem feasible_full_iff (s : P → M → Prop) (f : P → M → Y)
    (hs : ∀ p m, s p m) :
    FeasibleDirectIndependent s f ↔ DirectIndependent f :=
  ⟨fun h p q m => h p q m (hs p m) (hs q m), direct_feasible s f⟩

theorem feasible_restrict (s t : P → M → Prop) (f : P → M → Y)
    (h : FeasibleDirectIndependent s f) (hst : ∀ p m, t p m → s p m) :
    FeasibleDirectIndependent t f :=
  fun p q m hp hq => h p q m (hst p m hp) (hst q m hq)

theorem diagonal_feasible_any (g : P → M) (f : P → M → Y)
    (hg : Function.Injective g) : FeasibleDirectIndependent (fun p m => g p = m) f := by
  intro p q m hp hq
  have e := hg (hp.trans hq.symm)
  subst q
  rfl

theorem agrees_trajectory (g : P → M) (f h : P → M → Y)
    (ha : ∀ p, f p (g p) = h p (g p)) :
    ∀ p, Trajectory g f p = Trajectory g h p := ha

theorem agrees_total (g : P → M) (f h : P → M → Y)
    (ha : ∀ p, f p (g p) = h p (g p)) :
    TotalIndependent g f ↔ TotalIndependent g h := by
  constructor
  · intro hf p q
    exact (ha p).symm.trans ((hf p q).trans (ha q))
  · intro hh p q
    exact (ha p).trans ((hh p q).trans (ha q).symm)

def via (_p : Bool) (m : Bool) : Bool := m
def raw (p : Bool) (_m : Bool) : Bool := p
def cancel (p m : Bool) : Bool := p != m
def bit (p : Bool × Bool) : Bool := p.1
def carry (_p : Bool × Bool) (m : Bool) : Bool := m

theorem via_direct : DirectIndependent via := fun _ _ _ => rfl
theorem via_total_dep : ¬ TotalIndependent id via := by
  intro h
  have e := h false true
  change false = true at e
  cases e

theorem raw_not_direct : ¬ DirectIndependent raw := by
  intro h
  have e := h false true false
  change false = true at e
  cases e

theorem raw_via_same_trajectory : ∀ p : Bool, Trajectory id raw p = Trajectory id via p :=
  fun _ => rfl

theorem raw_via_intervention_diff : raw false true ≠ via false true := by decide

theorem cancel_total_independent : TotalIndependent id cancel := by
  intro p q
  cases p <;> cases q <;> rfl

theorem cancel_direct_dep : ¬ DirectIndependent cancel := by
  intro h
  have e := h false true false
  change false = true at e
  cases e

theorem raw_diagonal_feasible : FeasibleDirectIndependent (fun p m : Bool => p = m) raw :=
  diagonal_feasible_any id raw (by intro _ _ h; exact h)

theorem bit_not_injective : ¬ Function.Injective bit := by
  intro h
  have e : (false, false) = (false, true) := h rfl
  cases e

theorem carry_direct : DirectIndependent carry := fun _ _ _ => rfl

theorem carry_total_dep : ¬ TotalIndependent bit carry := by
  intro h
  have e := h (false, false) (true, false)
  change false = true at e
  cases e

theorem carry_no_decoder : ¬ ∃ d : Bool → Bool × Bool,
    ∀ p, d (Trajectory bit carry p) = p := by
  rintro ⟨d, hd⟩
  have e : (false, false) = (false, true) := (hd (false,false)).symm.trans (hd (false,true))
  cases e

theorem empty_direct_no_factor :
    DirectIndependent (fun (p : Empty) (_m : Unit) => (p.elim : Empty))
    ∧ ¬ ∃ h : Unit → Empty, ∀ (p : Empty) (m : Unit), p.elim = h m := by
  constructor
  · intro p
    exact p.elim
  · rintro ⟨h, _⟩
    exact (h ()).elim

theorem direct_factor_unique (f : P → M → Y) (p₀ : P)
    (h k : M → Y) (hh : ∀ p m, f p m = h m)
    (hk : ∀ p m, f p m = k m) : h = k := by
  funext m
  exact (hh p₀ m).symm.trans (hk p₀ m)

def FeasibleImage (s : P → M → Prop) := {m : M // ∃ p, s p m}

noncomputable def feasibleFactor (s : P → M → Prop) (f : P → M → Y)
    (m : FeasibleImage s) : Y := f (Classical.choose m.property) m.val

theorem feasible_factor_at (s : P → M → Prop) (f : P → M → Y)
    (h : FeasibleDirectIndependent s f) (p : P) (m : M) (hp : s p m) :
    f p m = feasibleFactor s f ⟨m, ⟨p, hp⟩⟩ :=
  h p _ m hp (Classical.choose_spec (⟨p, hp⟩ : ∃ q, s q m))

theorem feasible_factor_iff (s : P → M → Prop) (f : P → M → Y) :
    FeasibleDirectIndependent s f ↔
      ∃ h : FeasibleImage s → Y, ∀ p m (hp : s p m), f p m = h ⟨m, ⟨p, hp⟩⟩ := by
  constructor
  · intro h
    exact ⟨feasibleFactor s f, feasible_factor_at s f h⟩
  · rintro ⟨h, hh⟩ p q m hp hq
    exact (hh p m hp).trans (hh q m hq).symm

def Survives (r : P → M → Bool) (g : P → M) : Prop :=
  ∀ p, r p (g p) = true

theorem survival_without_total_dependence :
    Survives (fun (_ : Bool) (_ : Bool) => true) id ∧
    TotalIndependent id (fun (_ : Bool) (_ : Bool) => false) :=
  ⟨fun _ => rfl, fun _ _ => rfl⟩

theorem non_survival_without_total_dependence :
    ¬ Survives (fun (_ : Bool) (_ : Bool) => false) id ∧
    TotalIndependent id (fun (_ : Bool) (_ : Bool) => false) := by
  constructor
  · intro h
    have e := h false
    change false = true at e
    cases e
  · exact fun _ _ => rfl

theorem survival_with_total_dependence :
    Survives (fun (_ : Bool) (_ : Bool) => true) id ∧ ¬ TotalIndependent id via :=
  ⟨fun _ => rfl, via_total_dep⟩

theorem non_survival_with_total_dependence :
    ¬ Survives (fun (_ : Bool) (_ : Bool) => false) id ∧ ¬ TotalIndependent id via := by
  constructor
  · intro h
    have e := h false
    change false = true at e
    cases e
  · exact via_total_dep

end Madhyamaka.Ch27V10

#print axioms Madhyamaka.Ch27V10.direct_factor_at
#print axioms Madhyamaka.Ch27V10.direct_of_factor
#print axioms Madhyamaka.Ch27V10.direct_iff_factor
#print axioms Madhyamaka.Ch27V10.mediator_factor_at
#print axioms Madhyamaka.Ch27V10.mediator_iff_factor
#print axioms Madhyamaka.Ch27V10.direct_total_factor
#print axioms Madhyamaka.Ch27V10.direct_total_iff
#print axioms Madhyamaka.Ch27V10.direct_const_mediator_total
#print axioms Madhyamaka.Ch27V10.both_independent_total
#print axioms Madhyamaka.Ch27V10.fixed_mediator_total_iff
#print axioms Madhyamaka.Ch27V10.mediator_independent_total_iff_direct
#print axioms Madhyamaka.Ch27V10.total_difference_or
#print axioms Madhyamaka.Ch27V10.direct_difference_cancels
#print axioms Madhyamaka.Ch27V10.total_difference_without_direct
#print axioms Madhyamaka.Ch27V10.retains_trajectory
#print axioms Madhyamaka.Ch27V10.retains_comp
#print axioms Madhyamaka.Ch27V10.direct_feasible
#print axioms Madhyamaka.Ch27V10.feasible_full_iff
#print axioms Madhyamaka.Ch27V10.feasible_restrict
#print axioms Madhyamaka.Ch27V10.diagonal_feasible_any
#print axioms Madhyamaka.Ch27V10.agrees_trajectory
#print axioms Madhyamaka.Ch27V10.agrees_total
#print axioms Madhyamaka.Ch27V10.via_direct
#print axioms Madhyamaka.Ch27V10.via_total_dep
#print axioms Madhyamaka.Ch27V10.raw_not_direct
#print axioms Madhyamaka.Ch27V10.raw_via_same_trajectory
#print axioms Madhyamaka.Ch27V10.raw_via_intervention_diff
#print axioms Madhyamaka.Ch27V10.cancel_total_independent
#print axioms Madhyamaka.Ch27V10.cancel_direct_dep
#print axioms Madhyamaka.Ch27V10.raw_diagonal_feasible
#print axioms Madhyamaka.Ch27V10.bit_not_injective
#print axioms Madhyamaka.Ch27V10.carry_direct
#print axioms Madhyamaka.Ch27V10.carry_total_dep
#print axioms Madhyamaka.Ch27V10.carry_no_decoder
#print axioms Madhyamaka.Ch27V10.empty_direct_no_factor
#print axioms Madhyamaka.Ch27V10.direct_factor_unique
#print axioms Madhyamaka.Ch27V10.feasible_factor_at
#print axioms Madhyamaka.Ch27V10.feasible_factor_iff
#print axioms Madhyamaka.Ch27V10.survival_without_total_dependence
#print axioms Madhyamaka.Ch27V10.non_survival_without_total_dependence
#print axioms Madhyamaka.Ch27V10.survival_with_total_dependence
#print axioms Madhyamaka.Ch27V10.non_survival_with_total_dependence
