import R85CG
import R85CFSite
open R85CE R85CF R85CFSite R85CB
namespace R85CG
variable {I X : Type} (E : I → I → Prop) (D : X → X → Prop)
    (U : I → Region X) (P : I → Prop) (i : I)
theorem visibleSite :
    atlas U (Visible E P i) ∈ topology D (Set.univ : Set X) ↔
      ∀ x y, D x y → ∃ k, Route E i k ∧ Holds U P x y k := by
  rw [atlasIff]
  constructor
  · intro h x y d
    obtain ⟨k,v,s⟩ := h x y d
    obtain ⟨r,p⟩ := (discovery E P i k).mp v
    exact ⟨k,r,p,s⟩
  · intro h x y d
    obtain ⟨k,r,p,s⟩ := h x y d
    exact ⟨k,(discovery E P i k).mpr ⟨r,p⟩,s⟩

theorem unchanged (F : I → I → Prop) (keep : ∀ u v, E u v → F u v)
    (known : ∀ u v, F u v → Route E u v) :
    atlas U (Visible E P i) = atlas U (Visible F P i) := by
  have h : Visible E P i = Visible F P i := by
    funext k
    apply propext
    unfold Visible
    rw [discovery,discovery,shortcuts E F keep known]
  rw [h]

theorem localDescent {A Y : Type} (R : X → A → Y) (B C : A → Prop)
    (h : ∀ x y, Split R B C x y → ∃ k, Route E i k ∧ Holds U P x y k) :
    (∀ k, Visible E P i k → R85CD.silent R B C (U k)) ↔
      ∃ f : Q R B → Q R C, R85CB.Valid R B C f ∧
        ∀ g : Q R B → Q R C, R85CB.Valid R B C g → g = f :=
  R85CFSite.descent U R B C _ ((visibleSite E _ U P i).mpr h)
#print axioms visibleSite
#print axioms unchanged
#print axioms localDescent
end R85CG
