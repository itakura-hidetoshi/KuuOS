import R85CB
namespace R85CC
open R85BE R85CB
-- Hidetoshi Itakura, Apache-2.0. DO eta v135 at abf1853ef8c4718387d5e0ead49b794d5b748f19
-- formal/KUOS/Architecture/DependentOriginationEtaV135.lean
-- The following block is verbatim. Abstract only its ambient Link type.
section Selector
variable {Link : Type}
def scan (test : Link → Bool) : List Link → Option Link
  | [] => none
  | c::l => if test c then some c else scan test l

theorem scanSound (test : Link → Bool) (l : List Link) (c : Link)
    (h : scan test l = some c) : test c = true := by
  induction l with
  | nil => cases h
  | cons a l ih =>
    rw [scan] at h
    split at h
    · rename_i e
      exact (Option.some.inj h) ▸ e
    · exact ih h

theorem scanNone (test : Link → Bool) (l : List Link) :
    scan test l = none ↔ ∀ c ∈ l, test c = false := by
  induction l with
  | nil => simp [scan]
  | cons a l ih =>
    rw [scan]
    cases h : test a <;> simp [ih,h]

end Selector

-- X can be a subtype of the current viable histories.
variable {X A Y : Type} (R : X → A → Y) (B : A → Prop)
def extend (a : A) (i : A) := B i ∨ i = a
def Detects (t : A → Bool) :=
  ∀ a, t a = true ↔ ∃ x y, (W R B).r x y ∧ R x a ≠ R y a

theorem picked {t : A → Bool} (ok : Detects R B t) (l : List A) (a : A)
    (h : scan t l = some a) :
    ∃ x y, Split R B (extend B a) x y := by
  obtain ⟨x,y,e,n⟩ := (ok a).mp (scanSound t l a h)
  exact ⟨x,y,e,fun v => n (v a (Or.inr rfl))⟩

theorem needsRecord {t : A → Bool} (ok : Detects R B t) (l : List A) (a : A)
    (h : scan t l = some a) :
    ¬ ∃ f : Q R B → Q R (extend B a), Valid R B (extend B a) f := by
  obtain ⟨x,y,e,n⟩ := picked R B ok l a h
  rintro ⟨f,hf⟩
  apply n
  apply Quotient.exact
  exact (hf x).symm.trans ((congrArg f (Quotient.sound e)).trans (hf y))

theorem quiet {t : A → Bool} (ok : Detects R B t) (l : List A) :
    scan t l = none ↔ Allows R B (fun a => a ∈ l) := by
  rw [scanNone]
  constructor
  · intro h a ha x y e
    apply Classical.byContradiction
    intro n
    have v := (ok a).mpr ⟨x,y,e,n⟩
    rw [h a ha] at v
    cases v
  · intro h a ha
    cases v : t a with
    | false => rfl
    | true =>
      obtain ⟨x,y,e,n⟩ := (ok a).mp v
      exact False.elim (n (h a ha x y e))

theorem stopIff {t : A → Bool} (ok : Detects R B t) (l : List A) :
    scan t l = none ↔
    ∃ f : Q R B → Q R (fun a => a ∈ l), Valid R B (fun a => a ∈ l) f ∧
      ∀ g : Q R B → Q R (fun a => a ∈ l), Valid R B (fun a => a ∈ l) g → g = f :=
  (quiet R B ok l).trans (transportIff R B _)

def viable (x y : X) := (W R B).r x y

theorem update (x y : X) (a : A) :
    viable R (extend B a) x y ↔ viable R B x y ∧ R x a = R y a := by
  constructor
  · intro h
    exact ⟨fun i b => h i (Or.inl b),h a (Or.inr rfl)⟩
  · rintro ⟨h,e⟩ i (b|rfl)
    · exact h i b
    · exact e

theorem progress {t : A → Bool} (ok : Detects R B t) (l : List A) (a : A)
    (h : scan t l = some a) (x : X) (same : ∀ y, viable R B x y) :
    viable R (extend B a) x x ∧ ∃ y, viable R B x y ∧ ¬ viable R (extend B a) x y := by
  obtain ⟨u,v,_,n⟩ := (ok a).mp (scanSound t l a h)
  refine ⟨fun _ _ => rfl,?_⟩
  by_cases e : R x a = R u a
  · exact ⟨v,same v,fun p => n (e.symm.trans (p a (Or.inr rfl)))⟩
  · exact ⟨u,same u,fun p => e (p a (Or.inr rfl))⟩

theorem pruneFuture (C D : A → Prop) (x : X)
    (h : ∀ y, viable R B x y ↔ viable R C x y) (y : X) :
    viable R (fun i => B i ∨ D i) x y ↔ viable R (fun i => C i ∨ D i) x y := by
  constructor
  · intro v i p
    cases p with
    | inl c => exact (h y).mp (fun j b => v j (Or.inl b)) i c
    | inr d => exact v i (Or.inr d)
  · intro v i p
    cases p with
    | inl b => exact (h y).mpr (fun j c => v j (Or.inl c)) i b
    | inr d => exact v i (Or.inr d)

#print axioms scanSound
#print axioms scanNone
#print axioms picked
#print axioms needsRecord
#print axioms quiet
#print axioms stopIff
#print axioms update
#print axioms progress
#print axioms pruneFuture
end R85CC
