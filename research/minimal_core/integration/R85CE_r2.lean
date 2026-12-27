import R85CD
namespace R85CE
open R85BE R85CB
variable {X I A Y : Type}
abbrev Region (X : Type) := X → Prop
def sub (U V : Region X) := ∀ x, U x → V x
def pair (x y : X) : Region X := fun z => z = x ∨ z = y
-- A sieve on U is represented by a downward predicate on subregions.
-- Values outside U are ignored. Restriction uses the same predicate.
def Down (S : Region X → Prop) :=
  ∀ V W, sub W V → S V → S W
def J (D : X → X → Prop) (U : Region X) (S : Region X → Prop) :=
  ∀ x y, D x y → U x → U y → S (pair x y)

variable (D : X → X → Prop)
theorem maximal (U : Region X) : J D U (fun V => sub V U) := by
  rintro x y _ a b z (rfl|rfl)
  · exact a
  · exact b

theorem restrictJ (U V : Region X) (S : Region X → Prop)
    (i : sub V U) (h : J D U S) : J D V S :=
  fun x y e a b => h x y e (i x a) (i y b)

theorem transJ (U : Region X) (S T : Region X → Prop)
    (h : J D U S) (k : ∀ V, sub V U → S V → J D V T) : J D U T :=
  fun x y e a b => k _ (maximal D U x y e a b) (h x y e a b)
    x y e (Or.inl rfl) (Or.inr rfl)

theorem reverseJ (E : X → X → Prop) (h : ∀ x y, D x y → E x y)
    (U : Region X) (S : Region X → Prop) : J E U S → J D U S :=
  fun j x y e => j x y (h x y e)

def excludingPair (x y : X) (V : Region X) := ¬ (V x ∧ V y)
theorem omitDown (x y : X) : Down (excludingPair x y) :=
  fun _ _ h n p => n ⟨h x p.1,h y p.2⟩

theorem readPair (sym : ∀ x y, D x y → D y x) (x y : X) (ne : x ≠ y) :
    J D (fun _ => True) (excludingPair x y) ↔ ¬ D x y := by
  constructor
  · exact fun j d => j x y d trivial trivial ⟨Or.inl rfl,Or.inr rfl⟩
  · rintro n a b d _ _ ⟨u,v⟩
    change x = a ∨ x = b at u
    change y = a ∨ y = b at v
    rcases u with h|h <;> rcases v with g|g
    · exact ne (h.trans g.symm)
    · apply n
      rw [h,g]
      exact d
    · apply n
      rw [h,g]
      exact sym a b d
    · exact ne (h.trans g.symm)

variable (U : I → Region X)
def generated (P : I → Prop) (V : Region X) :=
  ∃ i, P i ∧ sub V (U i)
def Covers (P : I → Prop) := ∀ x y, D x y → ∃ i, P i ∧ U i x ∧ U i y

theorem downGenerated (P : I → Prop) : Down (generated U P) := by
  rintro _ _ h ⟨i,p,q⟩
  exact ⟨i,p,fun z e => q z (h z e)⟩

theorem familyIff (P : I → Prop) :
    J D (fun _ => True) (generated U P) ↔ Covers D U P := by
  constructor
  · intro h x y d
    obtain ⟨i,p,q⟩ := h x y d trivial trivial
    exact ⟨i,p,q x (Or.inl rfl),q y (Or.inr rfl)⟩
  · intro h x y d _ _
    obtain ⟨i,p,a,b⟩ := h x y d
    refine ⟨i,p,?_⟩
    rintro z (rfl|rfl)
    · exact a
    · exact b

theorem repairIff (L : I → Prop) :
    (∃ P, sub P L ∧ Covers D U P) ↔ Covers D U L := by
  constructor
  · rintro ⟨P,h,c⟩ x y d
    obtain ⟨i,p,a,b⟩ := c x y d
    exact ⟨i,h i p,a,b⟩
  · exact fun h => ⟨L,fun _ a => a,h⟩

def Minimal (P : I → Prop) :=
  Covers D U P ∧ ∀ Q, sub Q P → Covers D U Q → sub P Q

theorem privateIff (P : I → Prop) (c : Covers D U P) :
    Minimal D U P ↔ ∀ i, P i → ∃ x y, D x y ∧
      ∀ j, P j → U j x → U j y → j = i := by
  constructor
  · intro h i p
    apply Classical.byContradiction
    intro n
    have r : Covers D U (fun j => P j ∧ j ≠ i) := by
      intro x y d
      apply Classical.byContradiction
      intro no
      exact n ⟨x,y,d,fun j q a b => Classical.byContradiction
        (fun ne => no ⟨j,⟨q,ne⟩,a,b⟩)⟩
    exact (h.2 _ (fun _ e => e.1) r i p).2 rfl
  · intro h
    refine ⟨c,?_⟩
    intro Q s q i p
    obtain ⟨x,y,d,k⟩ := h i p
    obtain ⟨j,e,a,b⟩ := q x y d
    exact (k j (s j e) a b) ▸ e

theorem alternatives :
    ∃ P Q : Bool → Prop, P ≠ Q ∧
      Minimal (fun (x y : Bool) => x ≠ y) (fun _ _ => True) P ∧
      Minimal (fun (x y : Bool) => x ≠ y) (fun _ _ => True) Q := by
  have m : ∀ b : Bool, Minimal (fun (x y : Bool) => x ≠ y)
      (fun _ _ => True) (fun j => j = b) := by
    intro b
    refine ⟨fun _ _ _ => ⟨b,rfl,trivial,trivial⟩,?_⟩
    rintro Q s q i rfl
    obtain ⟨j,e,_⟩ := q false true (by decide)
    exact (s j e) ▸ e
  refine ⟨_,_,?_,m false,m true⟩
  intro e
  have h := congrFun e false
  have bad : false = true := h.mp rfl
  cases bad

theorem splitDescent (R : X → A → Y) (B C : A → Prop) (P : I → Prop)
    (site : J (Split R B C) (fun _ => True) (generated U P)) :
    (∀ i, P i → R85CD.silent R B C (U i)) ↔
      ∃ f : Q R B → Q R C, Valid R B C f ∧
        ∀ g : Q R B → Q R C, Valid R B C g → g = f := by
  rw [← transportIff]
  unfold Allows
  rw [R85CA.polarity]
  constructor
  · intro h x y e
    apply Classical.byContradiction
    intro n
    obtain ⟨i,p,a,b⟩ := (familyIff _ U P).mp site x y ⟨e,n⟩
    exact n (h i p x y a b e)
  · exact fun h _ _ x y _ _ => h x y

#print axioms maximal
#print axioms restrictJ
#print axioms transJ
#print axioms reverseJ
#print axioms omitDown
#print axioms readPair
#print axioms downGenerated
#print axioms familyIff
#print axioms repairIff
#print axioms privateIff
#print axioms alternatives
#print axioms splitDescent
end R85CE
