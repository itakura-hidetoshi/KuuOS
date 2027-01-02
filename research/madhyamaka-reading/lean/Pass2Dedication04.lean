import Lean

namespace Madhyamaka.Pass2Dedication04

def total : List Int → Int
  | [] => 0
  | x :: xs => x + total xs

theorem total_append (xs ys : List Int) :
    total (xs ++ ys) = total xs + total ys := by
  induction xs with
  | nil => simp [total]
  | cons x xs ih => simp [total, ih]; omega

theorem total_zero_of_all (xs : List Int)
    (h : ∀ x ∈ xs, x = 0) : total xs = 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    have hx := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    simp [total, hx, ht]

theorem missing_one_unique (xs ys : List Int) (a b : Int)
    (ha : total (xs ++ a :: ys) = 0)
    (hb : total (xs ++ b :: ys) = 0) : a = b := by
  simp [total_append, total] at ha hb
  omega

theorem missing_one_flat (xs ys : List Int) (a : Int)
    (hx : ∀ x ∈ xs, x = 0) (hy : ∀ y ∈ ys, y = 0)
    (h : total (xs ++ a :: ys) = 0) : a = 0 := by
  have h1 := total_zero_of_all xs hx
  have h2 := total_zero_of_all ys hy
  simp [total_append, total, h1, h2] at h
  exact h

theorem missing_two_distinct (xs ys zs : List Int) :
    total (xs ++ 1 :: ys ++ (-1) :: zs) =
      total (xs ++ 0 :: ys ++ 0 :: zs) := by
  simp [total_append, total]
  omega

theorem balanced_not_flat : total [1,-1] = 0 ∧ (1 : Int) ≠ 0 := by
  decide

def endpoint (a : α) : List α → α
  | [] => a
  | b :: bs => endpoint b bs

def impulse [DecidableEq α] (a b v : α) : Int :=
  (if v = a then 1 else 0) - (if v = b then 1 else 0)

def routeFlux [DecidableEq α] (a : α) (v : α) : List α → Int
  | [] => 0
  | b :: bs => impulse a b v + routeFlux b v bs

theorem impulse_self [DecidableEq α] (a v : α) : impulse a a v = 0 := by
  simp [impulse]

theorem impulse_comp [DecidableEq α] (a b c v : α) :
    impulse a b v + impulse b c v = impulse a c v := by
  unfold impulse
  omega

theorem route_telescopes [DecidableEq α] (bs : List α) (a v : α) :
    routeFlux a v bs = impulse a (endpoint a bs) v := by
  induction bs generalizing a with
  | nil => simp [routeFlux, endpoint, impulse_self]
  | cons b bs ih =>
    simp only [routeFlux, endpoint, ih]
    exact impulse_comp a b (endpoint b bs) v

theorem impulse_left [DecidableEq α] (a b : α) (h : a ≠ b) :
    impulse a b a = 1 := by simp [impulse, h]

theorem impulse_right [DecidableEq α] (a b : α) (h : a ≠ b) :
    impulse a b b = -1 := by simp [impulse, Ne.symm h]

theorem impulse_elsewhere [DecidableEq α] (a b v : α)
    (ha : v ≠ a) (hb : v ≠ b) : impulse a b v = 0 := by
  simp [impulse, ha, hb]

theorem closed_route_invisible [DecidableEq α] (bs : List α) (a v : α)
    (h : endpoint a bs = a) : routeFlux a v bs = 0 := by
  rw [route_telescopes, h, impulse_self]

theorem route_hidden [DecidableEq α] (bs : List α) (a : α)
    (read : α → Prop) (ha : ¬ read a) (hb : ¬ read (endpoint a bs)) :
    ∀ v, read v → routeFlux a v bs = 0 := by
  intro v hv
  rw [route_telescopes]
  apply impulse_elsewhere
  · intro e; exact ha (e ▸ hv)
  · intro e; exact hb (e ▸ hv)

theorem route_nonflat [DecidableEq α] (bs : List α) (a : α)
    (h : a ≠ endpoint a bs) : routeFlux a a bs = 1 := by
  rw [route_telescopes]
  exact impulse_left _ _ h

theorem no_flat_classifier [DecidableEq α] (a b : α) (h : a ≠ b)
    (obs : (α → Int) → β) (same : obs (impulse a b) = obs (fun _ => 0)) :
    ¬ ∃ decideFlat : β → Bool,
      (∀ f : α → Int, decideFlat (obs f) = true ↔ ∀ v, f v = 0) := by
  intro ⟨d, hd⟩
  have hz : d (obs (fun _ => 0)) = true := (hd _).2 (fun _ => rfl)
  have hf : d (obs (impulse a b)) = true := same.symm ▸ hz
  have bad := (hd _).1 hf a
  rw [impulse_left a b h] at bad
  omega

theorem different_related (R : α → α → Prop) (a b : α)
    (different : a ≠ b) (related : R a b) : a ≠ b ∧ R a b :=
  ⟨different, related⟩

theorem same_read_not_identity (obs : α → β) (x y : α)
    (h : obs x = obs y) (hne : x ≠ y) : ¬ Function.Injective obs := by
  intro inj; exact hne (inj h)

end Madhyamaka.Pass2Dedication04

#print axioms Madhyamaka.Pass2Dedication04.total_append
#print axioms Madhyamaka.Pass2Dedication04.total_zero_of_all
#print axioms Madhyamaka.Pass2Dedication04.missing_one_unique
#print axioms Madhyamaka.Pass2Dedication04.missing_one_flat
#print axioms Madhyamaka.Pass2Dedication04.missing_two_distinct
#print axioms Madhyamaka.Pass2Dedication04.balanced_not_flat
#print axioms Madhyamaka.Pass2Dedication04.impulse_self
#print axioms Madhyamaka.Pass2Dedication04.impulse_comp
#print axioms Madhyamaka.Pass2Dedication04.route_telescopes
#print axioms Madhyamaka.Pass2Dedication04.impulse_left
#print axioms Madhyamaka.Pass2Dedication04.impulse_right
#print axioms Madhyamaka.Pass2Dedication04.impulse_elsewhere
#print axioms Madhyamaka.Pass2Dedication04.closed_route_invisible
#print axioms Madhyamaka.Pass2Dedication04.route_hidden
#print axioms Madhyamaka.Pass2Dedication04.route_nonflat
#print axioms Madhyamaka.Pass2Dedication04.no_flat_classifier
#print axioms Madhyamaka.Pass2Dedication04.different_related
#print axioms Madhyamaka.Pass2Dedication04.same_read_not_identity
