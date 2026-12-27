import R85BS
namespace R85BT
variable {X Y D : Type} [DecidableEq Y]

def rows (xs : List X) (f : X → Y) (y : Y) :=
  xs.filter (fun x => decide (f x = y))

theorem stable (xs : List X) (f g : X → Y)
    (h : ∀ x ∈ xs, f x = g x) (y : Y) : rows xs f y = rows xs g y := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    have hx := h x (by simp)
    have ht := ih (fun z hz => h z (by simp [hz]))
    unfold rows at ht ⊢
    simp only [List.filter_cons, hx, ht]

theorem changed (xs : List X) (f g : X → Y) (x : X) (mem : x ∈ xs)
    (ne : f x ≠ g x) : rows xs f (f x) ≠ rows xs g (f x) := by
  intro e
  have h : x ∈ rows xs f (f x) := by simp [rows, mem]
  rw [e] at h
  have bad : g x = f x := by simpa [rows, mem] using h
  exact ne bad.symm

theorem iffRows (xs : List X) (f g : X → Y) :
    (∀ y, rows xs f y = rows xs g y) ↔ ∀ x ∈ xs, f x = g x := by
  constructor
  · intro h x mem
    apply Decidable.byContradiction
    intro ne
    exact changed xs f g x mem ne (h (f x))
  · exact stable xs f g

theorem regenerate (xs : List X) (f g : X → Y) (cert : Y → List X → D)
    (h : ∀ x ∈ xs, f x = g x) (y : Y) :
    cert y (rows xs f y) = cert y (rows xs g y) :=
  congrArg (cert y) (stable xs f g h y)

theorem demandRank (xs : List X) (f g : X → Y) (y : Y) (i : Nat)
    (keep : X → Bool) (agree : ∀ x ∈ xs, f x = g x)
    (allHits : ∀ x, g x = y → keep x = true) :
    (rows (xs.filter keep) g y)[i]? = (rows xs f y)[i]? := by
  rw [stable xs f g agree y]
  exact R85BS.rank keep (fun x => decide (g x = y))
    (fun x h => allHits x (of_decide_eq_true h)) xs i

theorem sameDigest :
    ∃ cert : List Bool → Bool, ∃ a b : List Bool, cert a = cert b ∧ a ≠ b :=
  ⟨fun _ => true, [true], [false], rfl, by decide⟩

end R85BT
#print axioms R85BT.stable
#print axioms R85BT.changed
#print axioms R85BT.iffRows
#print axioms R85BT.regenerate
#print axioms R85BT.demandRank
#print axioms R85BT.sameDigest
