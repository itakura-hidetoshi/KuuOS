import R85CC
namespace R85CD
open R85BE R85BF R85CB
variable {X A Y I : Type} (T : A → X → X) (O : X → Y)

theorem expand (k : Nat) (x y : X) :
    (Depth T O (k+1)).r x y ↔
    O x = O y ∧ ∀ a, (Depth T O k).r (T a x) (T a y) := by
  constructor
  · intro h
    exact ⟨h [] (Nat.zero_le _),fun a w e => h (a::w) (Nat.succ_le_succ e)⟩
  · rintro ⟨e,h⟩ w l
    cases w with
    | nil => exact e
    | cons a w => exact h a w (Nat.le_of_succ_le_succ l)

theorem deeper (k : Nat) (x y : X) (old : (Depth T O k).r x y)
    (new : ¬ (Depth T O (k+1)).r x y) :
    ∃ (a : A) (w : List A), w.length = k ∧ out T O x (a::w) ≠ out T O y (a::w) := by
  apply Classical.byContradiction
  intro h
  apply new
  apply (expand T O k x y).mpr
  refine ⟨old [] (Nat.zero_le _),?_⟩
  intro a w l
  by_cases e : w.length = k
  · apply Classical.byContradiction
    exact fun n => h ⟨a,w,e,n⟩
  · have small : w.length + 1 ≤ k := by omega
    exact old (a::w) small

variable (R : X → A → Y) (B C : A → Prop)
def silent (U : X → Prop) :=
  ∀ x y, U x → U y → (W R B).r x y → (W R C).r x y

theorem sleep (U V : X → Prop) (h : silent R B C U)
    (i : ∀ x, V x → U x) : silent R B C V :=
  fun x y a b => h x y (i x a) (i y b)

theorem covered (U : I → X → Prop)
    (pairs : ∀ x y, (W R B).r x y → ∃ i, U i x ∧ U i y) :
    (∀ i, silent R B C (U i)) ↔ Allows R B C := by
  unfold Allows
  rw [R85CA.polarity]
  constructor
  · intro h x y e
    obtain ⟨i,a,b⟩ := pairs x y e
    exact h i x y a b e
  · exact fun h _ x y _ _ => h x y

theorem descend (U : I → X → Prop)
    (pairs : ∀ x y, (W R B).r x y → ∃ i, U i x ∧ U i y) :
    (∀ i, silent R B C (U i)) ↔
    ∃ f : Q R B → Q R C, Valid R B C f ∧
      ∀ g : Q R B → Q R C, Valid R B C g → g = f :=
  (covered R B C U pairs).trans (transportIff R B C)

theorem generator (U : I → X → Prop) (t : A → Bool)
    (ok : R85CC.Detects R B t) (l : List A)
    (pairs : ∀ x y, (W R B).r x y → ∃ i, U i x ∧ U i y) :
    (∀ i, silent R B (fun a => a ∈ l) (U i)) ↔ R85CC.scan t l = none :=
  (covered R B _ U pairs).trans (R85CC.quiet R B ok l).symm

theorem glue (U : I → X → Prop) (s : I → X → Y)
    (pairs : ∀ x y, (W R B).r x y → ∃ i, U i x ∧ U i y)
    (agree : R85BC.Agrees U s)
    (localRule : ∀ i x y, U i x → U i y → (W R B).r x y → s i x = s i y) :
    ∃ g, R85BC.Restricts U s g ∧
      ∃ F : Q R B → Y, ∀ x, F (Quotient.mk (W R B) x) = g x := by
  have cover : ∀ x, ∃ i, U i x := by
    intro x
    obtain ⟨i,h,_⟩ := pairs x x (fun _ _ => rfl)
    exact ⟨i,h⟩
  obtain ⟨g,r,_⟩ := (R85BC.glueUnique U s cover).mp agree
  have h : ∀ x y, profile R B x = profile R B y → g x = g y := by
    intro x y e
    have b := (kernel R B x y).mpr e
    obtain ⟨i,u,v⟩ := pairs x y b
    exact (r i x u).trans ((localRule i x y u v b).trans (r i y v).symm)
  obtain ⟨F,f,_⟩ := universal R B g h
  exact ⟨g,r,F,f⟩

def bit (x : Bool) (_ : Unit) := x
theorem pointFailure :
    (∀ x : Bool, ∃ i : Bool, x = i) ∧
    (∀ i : Bool, silent bit (fun _ => False) (fun _ => True) (fun x => x = i)) ∧
    ¬ Allows bit (fun _ => False) (fun _ => True) := by
  refine ⟨fun x => ⟨x,rfl⟩,fun _ _ _ a b _ _ _ => a.trans b.symm,?_⟩
  intro h
  have e : false = true := h () trivial false true (fun _ p => False.elim p)
  cases e

#print axioms expand
#print axioms deeper
#print axioms sleep
#print axioms covered
#print axioms descend
#print axioms generator
#print axioms glue
#print axioms pointFailure
end R85CD
