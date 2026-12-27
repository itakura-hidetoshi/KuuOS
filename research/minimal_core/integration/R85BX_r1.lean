import R85BW
namespace R85BX
open R85BI R85BF
variable {X A Y : Type} (T : A → X → X) (O : X → Y)

theorem cut (x : X) (u v : List A) :
    advance T x (u ++ v) = advance T (advance T x u) v := by
  induction u generalizing x with
  | nil => rfl
  | cons a u ih => exact ih (T a x)

def restore (z : X × List A) := advance T z.1 z.2

def cycle (a : A × Bool) (z : X × List A) : X × List A :=
  if a.2 then (T a.1 (restore T z), []) else (z.1, z.2 ++ [a.1])

theorem resume (a : A × Bool) (z : X × List A) :
    restore T (cycle T a z) = T a.1 (restore T z) := by
  unfold cycle
  split
  · rfl
  · exact cut T z.1 z.2 [a.1]

theorem scheduled (x : X) (u v : List A) (p : Test (A × Bool) Y) :
    trace (fun a : A × Bool => T a.1) O (advance T x (u ++ v)) p =
    trace (cycle T) (fun z => O (restore T z)) (advance T x u,v) p := by
  refine R85BO.transfer (fun a : A × Bool => T a.1) (cycle T) O
    (fun z => O (restore T z)) (fun q z => q = restore T z) ?_ ?_ _ _ ?_ p
  · exact fun _ _ h => congrArg O h
  · intro a q z h
    exact (congrArg (T a.1) h).trans (resume T a z).symm
  · exact cut T x u v

theorem incompatible {M : Type} (encode : X → M) (x y : X)
    (same : encode x = encode y) (v : List A)
    (diff : O (advance T x v) ≠ O (advance T y v)) :
    ¬ ∃ decode : M → List A → Y, ∀ z w, decode (encode z) w = O (advance T z w) := by
  rintro ⟨decode,h⟩
  apply diff
  rw [← h x v, ← h y v, same]

#print axioms cut
#print axioms resume
#print axioms scheduled
#print axioms incompatible
end R85BX
