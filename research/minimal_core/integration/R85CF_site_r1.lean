import R85CF
import Mathlib.CategoryTheory.Sites.Grothendieck
open CategoryTheory R85CE R85CB
namespace R85CFSite
variable {X I : Type}
def asSet (V : Region X) : Set X := V
def incl {A B : Set X} (h : sub A B) : A ⟶ B :=
  homOfLE (show A ≤ B from fun {z} hz => h z hz)
def view {A : Set X} (S : Sieve A) (B : Region X) : Prop :=
  ∃ f : asSet B ⟶ A, S f

def topology (D : X → X → Prop) : GrothendieckTopology (Set X) where
  sieves A := {S | J D A (view S)}
  top_mem' A := by
    intro x y d a b
    exact ⟨incl (A := asSet (pair x y)) (maximal D A x y d a b),trivial⟩
  pullback_stable' := by
    intro A B S f h x y d a b
    have i : B ≤ A := leOfHom f
    obtain ⟨g,e⟩ := h x y d (i a) (i b)
    let k : asSet (pair x y) ⟶ B := incl (maximal D B x y d a b)
    refine ⟨k,?_⟩
    change S (k ≫ f)
    rw [Subsingleton.elim (k ≫ f) g]
    exact e
  transitive' := by
    intro A S h R r x y d a b
    obtain ⟨f,hf⟩ := h x y d a b
    obtain ⟨g,hg⟩ := r hf x y d (Or.inl rfl) (Or.inr rfl)
    exact ⟨g ≫ f,hg⟩

variable (D : X → X → Prop) (U : I → Region X)
def atlas (P : I → Prop) : Sieve (Set.univ : Set X) where
  arrows := fun {Y} _ => generated U P Y
  downward_closed := by
    intro Y Z f h g
    have i : Z ≤ Y := leOfHom g
    exact downGenerated U P Y Z (fun _ e => i e) h

theorem viewAtlas (P : I → Prop) : view (atlas U P) = generated U P := by
  funext V
  exact propext ⟨fun ⟨_,h⟩ => h,fun h => ⟨homOfLE (show asSet V ≤ Set.univ from Set.subset_univ _),h⟩⟩

theorem atlasIff (P : I → Prop) :
    atlas U P ∈ topology D (Set.univ : Set X) ↔ Covers D U P := by
  change J D (fun _ => True) (view (atlas U P)) ↔ _
  rw [viewAtlas]
  exact familyIff D U P

theorem reservedSite (P : I → Prop) (f : X → X → I)
    (ok : ∀ x y, D x y → R85CF.Holds U P x y (f x y)) :
    atlas U (R85CF.Owner D f) ∈ topology D (Set.univ : Set X) :=
  (atlasIff D U _).mpr ((familyIff D U _).mp (R85CF.localSite D U P f ok).2)

theorem descent {A Y : Type} (R : X → A → Y) (B C : A → Prop) (P : I → Prop)
    (site : atlas U P ∈ topology (Split R B C) (Set.univ : Set X)) :
    (∀ i, P i → R85CD.silent R B C (U i)) ↔
      ∃ f : Q R B → Q R C, R85CB.Valid R B C f ∧
        ∀ g : Q R B → Q R C, R85CB.Valid R B C g → g = f :=
  splitDescent U R B C P ((familyIff _ U P).mpr ((atlasIff _ U P).mp site))

#print axioms topology
#print axioms atlas
#print axioms viewAtlas
#print axioms atlasIff
#print axioms reservedSite
#print axioms descent
end R85CFSite
