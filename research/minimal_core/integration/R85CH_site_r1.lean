import R85CH
import R85CGSite
import Mathlib.CategoryTheory.Types.Basic
open CategoryTheory R85CE R85CFSite R85CG R85CB
namespace R85CH
namespace V150
section Transport
universe a b
variable {C : Type a} [Category.{b} C]
  {P Q R S T P' Q' R' S' T' : C}

def along (p : P ≅ P') (q : Q ≅ Q') (e : P' ≅ Q') : P ≅ Q :=
  p ≪≫ e ≪≫ q.symm
#print axioms along

theorem acrossTriangle (p : P ≅ P') (q : Q ≅ Q') (a' : P' ≅ R) (b' : Q' ≅ R) :
    (along p q (a' ≪≫ b'.symm)).hom ≫ (q ≪≫ b').hom = (p ≪≫ a').hom := by
  simp [along, Category.assoc]
#print axioms acrossTriangle

theorem acrossPentagon (p : P ≅ P') (q : Q ≅ Q') (r : R ≅ R') (s : S ≅ S') (t' : T ≅ T')
    (a' : P' ≅ Q') (b' : Q' ≅ R') (c' : R' ≅ S') (d' : P' ≅ T') (e' : T' ≅ S')
    (h : a' ≪≫ b' ≪≫ c' = d' ≪≫ e') :
    (along p q a').hom ≫ (along q r b').hom ≫ (along r s c').hom =
    (along p t' d').hom ≫ (along t' s e').hom := by
  have m := congrArg (fun z : P' ≅ S' => p.hom ≫ z.hom ≫ s.inv) h
  simpa [along,Category.assoc] using m
#print axioms acrossPentagon

end Transport
end V150

variable {I X : Type} (D : X → X → Prop) (U : I → Region X)
theorem pruneAtlas (E F : I → I → Prop)
    (subgraph : ∀ i j, F i j → E i j) (h : Detours E F) (P : I → Prop) (i : I) :
    atlas U (Visible E P i) = atlas U (Visible F P i) :=
  (unchanged F U P i E subgraph (replacement E F h)).symm

theorem universalAtlas (E F : I → I → Prop)
    (subgraph : ∀ i j, F i j → E i j) :
    (∀ (P : I → Prop) i, atlas (fun k : I => pair k k) (Visible E P i) =
      atlas (fun k : I => pair k k) (Visible F P i)) ↔ Detours E F := by
  constructor
  · intro eq i j e _
    let W : I → Region I := fun k => pair k k
    have t := congrArg (fun s => view s (pair j j)) (eq (fun _ => True) i)
    change view (atlas W _) (pair j j) = view (atlas W _) (pair j j) at t
    rw [viewAtlas,viewAtlas] at t
    have v : Visible E (fun _ => True) i j :=
      (discovery E _ i j).mpr ⟨.step e (.stay _),trivial⟩
    have a : generated W (Visible E (fun _ => True) i) (pair j j) :=
      ⟨j,v,fun _ u => u⟩
    rw [t] at a
    obtain ⟨k,w,h⟩ := a
    have jk : j = k := (h j (Or.inl rfl)).elim id id
    subst k
    exact ((discovery F _ i j).mp w).1
  · exact fun h P i => pruneAtlas _ E F subgraph h P i

def Good (P : I → Prop) := atlas U P ∈ topology D (Set.univ : Set X)

theorem shrink (L : X → X → Prop) (le : ∀ x y, L x y → D x y)
    {P : I → Prop} (h : Good D U P) : Good L U P :=
  (atlasIff L U P).mpr ((familyIff L U P).mp
    (reverseJ D L le _ _ ((familyIff D U P).mpr ((atlasIff D U P).mp h))))

variable (Y : Type)
noncomputable def chart {P : I → Prop} (a : Good D U P) :
    Local D U Y P ≅ Global D Y :=
  let h := (atlasIff D U P).mp a
  Equiv.toIso (⟨glue D U Y P h, restrictData D U Y P,
    reconstruct D U Y P h, globalRound D U Y P h⟩ : Local D U Y P ≃ Global D Y)

open V150
variable {P Q R S T : I → Prop}
theorem coverTriangle (p : Good D U P) (q : Good D U Q) :
    (along (chart D U Y p) (chart D U Y q) ((Iso.refl _) ≪≫ (Iso.refl _).symm)).hom ≫
      (chart D U Y q ≪≫ Iso.refl _).hom = (chart D U Y p ≪≫ Iso.refl _).hom :=
  acrossTriangle _ _ (Iso.refl _) (Iso.refl _)

theorem coverPentagon (p : Good D U P) (q : Good D U Q) (r : Good D U R)
    (s : Good D U S) (t : Good D U T)
    (a b c d e : Global D Y ≅ Global D Y) :
    (along (chart D U Y p) (chart D U Y q) a).hom ≫
      (along (chart D U Y q) (chart D U Y r) b).hom ≫
      (along (chart D U Y r) (chart D U Y s) c).hom =
    (along (chart D U Y p) (chart D U Y t) d).hom ≫
      (along (chart D U Y t) (chart D U Y s) e).hom ↔
    a ≪≫ b ≪≫ c = d ≪≫ e := by
  constructor
  · intro h
    have z := congrArg (fun m : Local D U Y P ⟶ Local D U Y S =>
      (chart D U Y p).inv ≫ m ≫ (chart D U Y s).hom) h
    apply Iso.ext
    simpa [along,Category.assoc] using z
  · exact acrossPentagon _ _ _ _ _ a b c d e

theorem canonicalFive (p : Good D U P) (q : Good D U Q) (r : Good D U R)
    (s : Good D U S) (t : Good D U T) :
    (along (chart D U Y p) (chart D U Y q) (Iso.refl _)).hom ≫
      (along (chart D U Y q) (chart D U Y r) (Iso.refl _)).hom ≫
      (along (chart D U Y r) (chart D U Y s) (Iso.refl _)).hom =
    (along (chart D U Y p) (chart D U Y t) (Iso.refl _)).hom ≫
      (along (chart D U Y t) (chart D U Y s) (Iso.refl _)).hom :=
  (coverPentagon D U Y p q r s t (Iso.refl _) (Iso.refl _) (Iso.refl _) (Iso.refl _) (Iso.refl _)).mpr (by simp)

theorem changingSplit {A : Type} (obs : X → A → Y) (B C L : A → Prop)
    (p : Good (Split obs B C) U P) (q : Good (Split obs C L) U Q)
    (sp : ∀ i, P i → R85CD.silent obs B C (U i))
    (sq : ∀ i, Q i → R85CD.silent obs C L (U i)) :
    ∃ f : R85CB.Q obs B → R85CB.Q obs C, ∃ g : R85CB.Q obs C → R85CB.Q obs L,
      Valid obs B C f ∧ Valid obs C L g ∧ Valid obs B L (g ∘ f) ∧
      ∀ h, Valid obs B L h → h = g ∘ f := by
  obtain ⟨f,hf,_⟩ := (R85CFSite.descent U obs B C P p).mp sp
  obtain ⟨g,hg,_⟩ := (R85CFSite.descent U obs C L Q q).mp sq
  have h := R85CB.comp obs B C L hf hg
  exact ⟨f,g,hf,hg,h,fun _ v => R85CB.agree obs B L v h⟩

#print axioms changingSplit

#print axioms pruneAtlas
#print axioms universalAtlas
#print axioms shrink
#print axioms chart
#print axioms coverTriangle
#print axioms coverPentagon
#print axioms canonicalFive
end R85CH
