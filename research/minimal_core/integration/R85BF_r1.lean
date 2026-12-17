import R85BE
namespace R85BF
open R85BE
variable {X A Y M : Type} (T : A → X → X) (O : X → Y)

def out (x : X) : List A → Y
  | [] => O x
  | a :: w => out (T a x) w

abbrev Beh := W (out T O) (fun _ => True)
abbrev Depth (k : Nat) := W (out T O) (fun w => w.length ≤ k)

theorem finer (k : Nat) (x y : X) (h : (Depth T O (k+1)).r x y) :
    (Depth T O k).r x y :=
  forget (out T O) (fun w => w.length ≤ k) (C := fun w => w.length ≤ k+1)
    (fun _ e => Nat.le.step e) x y h

theorem congruent (a : A) (x y : X) (h : (Beh T O).r x y) :
    (Beh T O).r (T a x) (T a y) :=
  stable (out T O) (fun _ => True) T a
    (fun b _ => ⟨a :: b,trivial,fun _ => rfl⟩) x y h

theorem greatest (S : Setoid X)
    (obs : ∀ x y, S.r x y → O x = O y)
    (step : ∀ a x y, S.r x y → S.r (T a x) (T a y))
    (x y : X) (e : S.r x y) : (Beh T O).r x y := by
  intro w _
  induction w generalizing x y with
  | nil => exact obs x y e
  | cons a w ih => exact ih _ _ (step a x y e)

theorem plateau (k : Nat)
    (eq : ∀ x y, (Depth T O k).r x y → (Depth T O (k+1)).r x y)
    (x y : X) : (Depth T O k).r x y ↔ (Beh T O).r x y := by
  constructor
  · refine greatest T O (Depth T O k) ?_ ?_ x y
    · exact fun u v h => h [] (Nat.zero_le k)
    · intro a u v h w b
      exact eq u v h (a :: w) (Nat.succ_le_succ b)
  · exact fun h w _ => h w trivial

theorem descentIff (S : Setoid X) :
    (∃ U : A → Quotient S → Quotient S, ∀ a x,
      U a (Quotient.mk S x) = Quotient.mk S (T a x)) ↔
    (∀ a x y, S.r x y → S.r (T a x) (T a y)) := by
  constructor
  · rintro ⟨U,h⟩ a x y e
    apply Quotient.exact
    rw [← h a x, ← h a y]
    exact congrArg (U a) (Quotient.sound e)
  · intro h
    exact ⟨fun a => WCore.presentationDescend S (fun x => Quotient.mk S (T a x))
      (fun x y e => Quotient.sound (h a x y e)), fun _ _ => rfl⟩

theorem quotientStep :
    ∃ U : A → Quotient (Beh T O) → Quotient (Beh T O), ∀ a x,
      U a (Quotient.mk (Beh T O) x) = Quotient.mk (Beh T O) (T a x) :=
  (descentIff T (Beh T O)).mpr (congruent T O)

inductive Test (A Y : Type) where
  | stop
  | ask (act : Y → A) (next : Y → Test A Y)

def trace (x : X) : Test A Y → List Y
  | .stop => [O x]
  | .ask f k => O x :: trace (T (f (O x)) x) (k (O x))

def preset : List A → Test A Y
  | [] => .stop
  | a :: w => .ask (fun _ => a) (fun _ => preset w)

theorem feedback (x y : X) (e : (Beh T O).r x y) (p : Test A Y) :
    trace T O x p = trace T O y p := by
  induction p generalizing x y with
  | stop =>
    have h : O x = O y := e [] trivial
    simp only [trace,h]
  | ask f k ih =>
    have h : O x = O y := e [] trivial
    simp only [trace,h]
    exact congrArg (List.cons (O y)) (ih (O y) _ _ (congruent T O (f (O y)) x y e))

theorem readLast (w : List A) (x y : X)
    (e : trace T O x (preset w) = trace T O y (preset w)) :
    out T O x w = out T O y w := by
  induction w generalizing x y with
  | nil => exact (List.cons.inj e).1
  | cons a w ih =>
    exact ih (T a x) (T a y) (List.cons.inj e).2

theorem adaptiveIff (x y : X) :
    (Beh T O).r x y ↔ ∀ p : Test A Y, trace T O x p = trace T O y p :=
  ⟨feedback T O x y, fun h w _ => readLast T O w x y (h (preset w))⟩

theorem memory (s : X → M) :
    (∀ x y, s x = s y → ∀ p : Test A Y, trace T O x p = trace T O y p) ↔
    ∃ D : R85AX.Realized s → {w : List A // True} → Y,
      ∀ x, D (R85AX.record s x) = profile (out T O) (fun _ => True) x := by
  rw [← imageDecode (out T O) (fun _ => True) s]
  exact ⟨fun h x y e => (adaptiveIff T O x y).mpr (h x y e),
    fun h x y e => (adaptiveIff T O x y).mp (h x y e)⟩

end R85BF
#print axioms R85BF.finer
#print axioms R85BF.congruent
#print axioms R85BF.greatest
#print axioms R85BF.plateau
#print axioms R85BF.descentIff
#print axioms R85BF.quotientStep
#print axioms R85BF.feedback
#print axioms R85BF.readLast
#print axioms R85BF.adaptiveIff
#print axioms R85BF.memory
