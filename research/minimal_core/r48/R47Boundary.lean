/- R47. Checked core model. Requires R46Observer.lean in LEAN_PATH.
   Endpoint-indexed histories. The caller supplies the declared relation.
   This file has no dependency on the unverified mathlib bridge. -/
import R46Observer
namespace R47
open R46
set_option autoImplicit false
variable {V : Type} {P : V → V → Type} {A B : Type}

def Factors (r : ∀ i j, P i j → P i j → Prop)
    (F : ∀ i j, P i j → A) : Prop :=
  ∀ i j, Descends (r i j) (F i j)

theorem boundary_repair (r : ∀ i j, P i j → P i j → Prop)
    (F : ∀ i j, P i j → A) (O : ∀ i j, P i j → B) :
    Factors (P := P) (fun i j => refineBy (r i j) (O i j)) F ↔
      ∀ i j x y, r i j x y → F i j x ≠ F i j y → O i j x ≠ O i j y := by
  constructor
  · exact fun h i j => (repair_iff _ _ _).mp (h i j)
  · exact fun h i j => (repair_iff _ _ _).mpr (h i j)

-- Concatenation of observation sequences. The observation's compatibility
-- with composition and the declared relation's closure are hypotheses.
theorem comp_refine (r : ∀ i j, P i j → P i j → Prop)
    (O : ∀ i j, P i j → List A)
    (join : ∀ i j k, P i j → P j k → P i k)
    (hr : ∀ i j k x y u v, r i j x y → r j k u v →
      r i k (join i j k x u) (join i j k y v))
    (ho : ∀ i j k x u, O i k (join i j k x u) = O i j x ++ O j k u)
    (i j k : V) (x y : P i j) (u v : P j k)
    (hx : refineBy (r i j) (O i j) x y) (hu : refineBy (r j k) (O j k) u v) :
    refineBy (r i k) (O i k) (join i j k x u) (join i j k y v) := by
  refine ⟨hr i j k x y u v hx.1 hu.1, ?_⟩
  rw [ho, ho, hx.2, hu.2]

structure Event where
  slot : Nat
  generation : Nat
  pattern : List Nat

def samePattern (a b : Event) := a.pattern = b.pattern
def localKey (e : Event) := (e.slot,e.generation)

theorem pattern_loses_key : ¬ Descends samePattern localKey := by
  intro h
  have e := (criterion _ _).mp h ⟨0,1,[8,3399]⟩ ⟨1,1,[8,3399]⟩ rfl
  cases e

-- Missing observations cannot license a statement about every completion.
def compatible (s : Option Bool) (b : Bool) := s = none ∨ s = some b

theorem missing_ambiguous :
    ¬ ∀ a b, compatible none a → compatible none b → a = b := by
  intro h
  cases h true false (.inl rfl) (.inl rfl)

theorem known_unique (s a b : Bool) (ha : compatible (some s) a)
    (hb : compatible (some s) b) : a = b := by
  simp [compatible] at ha hb
  exact ha.symm.trans hb

#print axioms boundary_repair
#print axioms comp_refine
#print axioms pattern_loses_key
#print axioms missing_ambiguous
#print axioms known_unique
end R47
