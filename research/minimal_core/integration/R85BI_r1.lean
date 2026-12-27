import R85BH
namespace R85BI
variable {Q A M X Y : Type}
variable (step : A → Q → Q) (code : A → Q → M) (undo : A → Q → M → Q)

def advance (q : Q) : List A → Q
  | [] => q
  | a :: w => advance (step a q) w

def logOf (q : Q) : List A → List (A × M)
  | [] => []
  | a :: w => (a,code a q) :: logOf (step a q) w

def rewind (z : Q) : List (A × M) → Q
  | [] => z
  | (a,m) :: tail => undo a (rewind z tail) m

theorem rollback (one : ∀ a q, undo a (step a q) (code a q) = q)
    (q : Q) (w : List A) :
    rewind undo (advance step q w) (logOf step code q w) = q := by
  induction w generalizing q with
  | nil => rfl
  | cons a w ih =>
    change undo a (rewind undo (advance step (step a q) w)
      (logOf step code (step a q) w)) (code a q) = q
    rw [ih, one]

theorem exactIff :
    (∀ a q, undo a (step a q) (code a q) = q) ↔
    (∀ q w, rewind undo (advance step q w) (logOf step code q w) = q) :=
  ⟨rollback step code undo, fun h a q => h q [a]⟩

theorem localSafe (one : ∀ a q, undo a (step a q) (code a q) = q) (a : A) :
    R85BH.Safe (step a) id (code a) := by
  intro x y e
  have h := congrArg (fun p : Q × M => undo a p.1 p.2) e
  exact (one a x).symm.trans (h.trans (one a y))

theorem collision (a : A) (x y : Q) (n : x ≠ y)
    (s : step a x = step a y) (m : code a x = code a y) :
    ¬ ∃ back : A → Q → M → Q, ∀ b q, back b (step b q) (code b q) = q := by
  rintro ⟨back,h⟩
  exact n (localSafe step code back h a x y (Prod.ext s m))

def publish (cur next : Q) (old staged : List (A × M)) (ok : Bool) :=
  R85BC.commit ok (cur,old) (next,staged)

theorem hold (cur next : Q) (old staged : List (A × M)) :
    publish cur next old staged false = (cur,old) :=
  R85BC.abortSafe _ _

open R85BF
theorem replay (T : A → X → X) (O : X → Y)
    (U : A → Quotient (Beh T O) → Quotient (Beh T O))
    (enc : A → Quotient (Beh T O) → M)
    (back : A → Quotient (Beh T O) → M → Quotient (Beh T O))
    (one : ∀ a q, back a (U a q) (enc a q) = q)
    (x y : X) (w : List A)
    (r : Quotient.mk (Beh T O) y =
      rewind back (advance U (Quotient.mk (Beh T O) x) w)
        (logOf U enc (Quotient.mk (Beh T O) x) w)) :
    ∀ p, trace T O y p = trace T O x p := by
  rw [rollback U enc back one] at r
  exact (adaptiveIff T O y x).mp (Quotient.exact r)

end R85BI
#print axioms R85BI.rollback
#print axioms R85BI.exactIff
#print axioms R85BI.localSafe
#print axioms R85BI.collision
#print axioms R85BI.hold
#print axioms R85BI.replay
