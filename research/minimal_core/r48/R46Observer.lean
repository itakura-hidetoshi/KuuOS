/- R46. Single-boundary trace model, independent of mathlib.
   The replacement relation is supplied separately from the target observer.
   No assumption that a recorded open is a read. -/
import Init
namespace R46
set_option autoImplicit false
variable {H A B E : Type}

def Respects (r : H → H → Prop) (f : H → A) : Prop :=
  ∀ x y, r x y → f x = f y

def Descends (r : H → H → Prop) (f : H → A) : Prop :=
  ∃ g : Quot r → A, ∀ x, g (Quot.mk r x) = f x

theorem criterion (r : H → H → Prop) (f : H → A) :
    Descends r f ↔ Respects r f := by
  constructor
  · rintro ⟨g, hg⟩ x y h
    exact (hg x).symm.trans ((congrArg g (Quot.sound h)).trans (hg y))
  · intro h
    exact ⟨Quot.lift f (fun {x y} e => h x y e), fun _ => rfl⟩

theorem unique (r : H → H → Prop) (f : H → A) (g k : Quot r → A)
    (hg : ∀ x, g (Quot.mk r x) = f x) (hk : ∀ x, k (Quot.mk r x) = f x) :
    g = k := by
  funext q
  exact Quot.inductionOn q (fun x => (hg x).trans (hk x).symm)

def refineBy (r : H → H → Prop) (o : H → B) (x y : H) : Prop :=
  r x y ∧ o x = o y

theorem repair_iff (r : H → H → Prop) (f : H → A) (o : H → B) :
    Descends (refineBy r o) f ↔ ∀ x y, r x y → f x ≠ f y → o x ≠ o y := by
  rw [criterion]
  constructor
  · exact fun h x y e d eq => d (h x y ⟨e, eq⟩)
  · intro h x y e
    exact Classical.byContradiction (fun d => h x y e.1 d e.2)

theorem monotone (r : H → H → Prop) (f : H → A) (o : H → B)
    (h : Descends r f) : Descends (refineBy r o) f :=
  (criterion _ _).mpr (fun x y e => (criterion _ _).mp h x y e.1)

def contextual (r : List E → List E → Prop) (x y : List E) : Prop :=
  ∀ l u : List E, r (l ++ x ++ u) (l ++ y ++ u)

theorem whisker (r : List E → List E → Prop) {x y : List E}
    (h : contextual r x y) (a b : List E) :
    contextual r (a ++ x ++ b) (a ++ y ++ b) := by
  intro l u
  simpa only [List.append_assoc] using h (l ++ a) (b ++ u)

theorem compose (r : List E → List E → Prop)
    (tr : ∀ a b c, r a b → r b c → r a c) {x y s t : List E}
    (h : contextual r x y) (k : contextual r s t) :
    contextual r (x ++ s) (y ++ t) := by
  intro l u
  apply tr _ (l ++ (y ++ s) ++ u) _
  · simpa only [List.append_assoc] using h l (s ++ u)
  · simpa only [List.append_assoc] using k (l ++ y) u

-- Four possible contents with identical operation skeleton and terminal state.
abbrev Payload := Bool × Bool
def coarse (_ _ : Payload) : Prop := True
def readPart (x : Payload) := x.1

theorem no_read : ¬ Descends coarse readPart := by
  intro h
  have e := (criterion _ _).mp h (true,false) (false,false) trivial
  cases e

theorem read_ok : Descends (refineBy coarse readPart) readPart :=
  (criterion _ _).mpr (fun _ _ e => e.2)

theorem no_full : ¬ Descends (refineBy coarse readPart) (id : Payload → Payload) := by
  intro h
  have e := (criterion _ _).mp h (true,false) (true,true) ⟨trivial,rfl⟩
  cases e

theorem suffix_repairs :
    Descends (refineBy (refineBy coarse readPart) Prod.snd) (id : Payload → Payload) :=
  (criterion _ _).mpr (fun _ _ h => Prod.ext h.1.2 h.2)

#print axioms criterion
#print axioms unique
#print axioms repair_iff
#print axioms monotone
#print axioms whisker
#print axioms compose
#print axioms no_read
#print axioms read_ok
#print axioms no_full
#print axioms suffix_repairs
end R46

namespace R46
-- true uses a duplicate of an inherited descriptor. false reopens a replacement.
-- none denotes the observed replacement marker; it is not a missing value.
structure Run where
  inherited : Bool
  original : Payload

def delivered (x : Run) : Option Bool :=
  if x.inherited then some x.original.1 else none

def available (x y : Run) : Prop :=
  x.inherited = y.inherited ∧ delivered x = delivered y ∧ x.original.2 = y.original.2

theorem reopen_obstruction : ¬ Descends available Run.original := by
  intro h
  have e := (criterion _ _).mp h ⟨false, true, false⟩ ⟨false, false, false⟩
    ⟨rfl, rfl, rfl⟩
  cases e

theorem inherited_sufficient : Descends
    (fun x y => available x y ∧ x.inherited = true) Run.original := by
  apply (criterion _ _).mpr
  intro x y h
  have a := h.1.2.1
  have b := h.1.1.symm.trans h.2
  simp only [delivered, h.2, b, if_true, Option.some.injEq] at a
  exact Prod.ext a h.1.2.2

def extra (x : Run) : Option Bool :=
  if x.inherited then none else some x.original.1

theorem conditional_repair : Descends (refineBy available extra) Run.original := by
  apply (criterion _ _).mpr
  intro x y h
  apply Prod.ext _ h.1.2.2
  have eq := h.1.1
  cases hx : x.inherited with
  | true =>
    have a := h.1.2.1
    simpa [delivered, hx, eq.symm] using a
  | false =>
    have a := h.2
    simpa [extra, hx, eq.symm] using a

#print axioms reopen_obstruction
#print axioms inherited_sufficient
#print axioms conditional_repair
end R46
