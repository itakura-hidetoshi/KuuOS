import Lean
namespace Madhyamaka.Ch25V19
#eval Lean.versionString

def Image {A O : Type} (a : A → O) (o : O) : Prop := ∃ x, a x = o
def Covers {A B O : Type} (a : A → O) (b : B → O) : Prop :=
  ∀ x, ∃ y, a x = b y
def SameImage {A B O : Type} (a : A → O) (b : B → O) : Prop :=
  ∀ o, Image a o ↔ Image b o

theorem covers_iff_image {A B O : Type} (a : A → O) (b : B → O) :
    Covers a b ↔ ∀ o, Image a o → Image b o := by
  constructor
  · intro h o ⟨x, hx⟩
    obtain ⟨y, hy⟩ := h x
    exact ⟨y, hy.symm.trans hx⟩
  · intro h x
    obtain ⟨y, hy⟩ := h (a x) ⟨x, rfl⟩
    exact ⟨y, hy.symm⟩

theorem sameImage_iff_mutual {A B O : Type} (a : A → O) (b : B → O) :
    SameImage a b ↔ Covers a b ∧ Covers b a := by
  rw [covers_iff_image, covers_iff_image]
  exact ⟨fun h => ⟨fun o => (h o).mp, fun o => (h o).mpr⟩,
    fun h o => ⟨h.1 o, h.2 o⟩⟩

theorem sameImage_refl {A O : Type} (a : A → O) : SameImage a a :=
  fun _ => Iff.rfl
theorem sameImage_symm {A B O : Type} {a : A → O} {b : B → O}
    (h : SameImage a b) : SameImage b a := fun o => (h o).symm
theorem sameImage_trans {A B C O : Type} {a : A → O} {b : B → O} {c : C → O}
    (h : SameImage a b) (k : SameImage b c) : SameImage a c :=
  fun o => (h o).trans (k o)
theorem covers_trans {A B C O : Type} {a : A → O} {b : B → O} {c : C → O}
    (h : Covers a b) (k : Covers b c) : Covers a c := by
  intro x
  obtain ⟨y,hy⟩ := h x
  obtain ⟨z,hz⟩ := k y
  exact ⟨z,hy.trans hz⟩
def Preserves {A B O : Type} (a : A → O) (b : B → O) (f : A → B) : Prop :=
  ∀ x, a x = b (f x)
theorem map_implies_covers {A B O : Type} {a : A → O} {b : B → O} {f : A → B}
    (h : Preserves a b f) : Covers a b := fun x => ⟨f x,h x⟩
noncomputable def chooseMap {A B O : Type} {a : A → O} {b : B → O}
    (h : Covers a b) : A → B := fun x => Classical.choose (h x)
theorem choose_preserves {A B O : Type} {a : A → O} {b : B → O}
    (h : Covers a b) : Preserves a b (chooseMap h) :=
  fun x => Classical.choose_spec (h x)
theorem maps_unique {A B O : Type} {a : A → O} {b : B → O} {f g : A → B}
    (inj : Function.Injective b) (hf : Preserves a b f) (hg : Preserves a b g) : f = g := by
  funext x
  exact inj ((hf x).symm.trans (hg x))
theorem map_injective {A B O : Type} {a : A → O} {b : B → O} {f : A → B}
    (inj : Function.Injective a) (h : Preserves a b f) : Function.Injective f := by
  intro x y e
  exact inj ((h x).trans ((congrArg b e).trans (h y).symm))
theorem map_surjective {A B O : Type} {a : A → O} {b : B → O} {f : A → B}
    (inj : Function.Injective b) (h : Preserves a b f) (cov : Covers b a) :
    Function.Surjective f := by
  intro y
  obtain ⟨x,hx⟩ := cov y
  exact ⟨x,inj ((h x).symm.trans hx.symm)⟩
theorem map_composite {A B C O : Type} {a : A → O} {b : B → O} {c : C → O}
    {f : A → B} {g : B → C} (h : Preserves a b f) (k : Preserves b c g) :
    Preserves a c (g ∘ f) := fun x => (h x).trans (k (f x))
theorem inverse_left {A B O : Type} {a : A → O} {b : B → O} {f : A → B} {g : B → A}
    (inj : Function.Injective a) (h : Preserves a b f) (k : Preserves b a g) :
    ∀ x, g (f x) = x := fun x => inj ((k (f x)).symm.trans (h x).symm)
theorem inverse_right {A B O : Type} {a : A → O} {b : B → O} {f : A → B} {g : B → A}
    (inj : Function.Injective b) (h : Preserves a b f) (k : Preserves b a g) :
    ∀ y, f (g y) = y := inverse_left inj k h
theorem unique_bijective_map {A B O : Type} {a : A → O} {b : B → O}
    (ha : Function.Injective a) (hb : Function.Injective b) (h : SameImage a b) :
    ∃ f : A → B, Preserves a b f ∧ (Function.Injective f ∧ Function.Surjective f) ∧
      ∀ g : A → B, Preserves a b g → g = f := by
  obtain ⟨ab,ba⟩ := (sameImage_iff_mutual a b).mp h
  let f := chooseMap ab
  have hf := choose_preserves ab
  exact ⟨f,hf,⟨map_injective ha hf,map_surjective hb hf ba⟩,
    fun g hg => maps_unique hb hg hf⟩
theorem bijective_preserves_image {A B O : Type} {a : A → O} {b : B → O}
    {f : A → B} (h : Preserves a b f) (surj : Function.Surjective f) : SameImage a b := by
  apply (sameImage_iff_mutual a b).mpr
  refine ⟨map_implies_covers h, ?_⟩
  intro y
  obtain ⟨x,hx⟩ := surj y
  exact ⟨x, (congrArg b hx).symm.trans (h x).symm⟩

def obsA : Unit → Unit := fun _ => ()
def obsB : Bool → Unit := fun _ => ()
theorem unequal_fiber_same_image : SameImage obsA obsB := by
  intro o
  cases o
  exact ⟨fun _ => ⟨false,rfl⟩,fun _ => ⟨(),rfl⟩⟩
theorem no_injective_BA : ¬ ∃ f : Bool → Unit, Function.Injective f := by
  intro ⟨f,h⟩
  have e : f false = f true := Subsingleton.elim _ _
  have bad := h e
  cases bad
theorem no_surjective_AB : ¬ ∃ f : Unit → Bool, Function.Surjective f := by
  intro ⟨f,h⟩
  obtain ⟨x,hx⟩ := h false
  obtain ⟨y,hy⟩ := h true
  cases x
  cases y
  have bad := hx.symm.trans hy
  cases bad
theorem preserving_maps_both_directions :
    Preserves obsA obsB (fun _ => false) ∧ Preserves obsB obsA (fun _ => ()) :=
  ⟨fun _ => rfl,fun _ => rfl⟩
theorem collapse_not_inverse : (fun _ : Bool => false) true ≠ true := by decide

def taggedObs {A B O : Type} (a : A → O) (b : B → O) : A ⊕ B → O
  | .inl x => a x
  | .inr y => b y
def TagRel {A B O : Type} (a : A → O) (b : B → O) (x y : A ⊕ B) : Prop :=
  taggedObs a b x = taggedObs a b y
theorem tag_refl {A B O : Type} (a : A → O) (b : B → O) (x : A ⊕ B) : TagRel a b x x := rfl
theorem tag_symm {A B O : Type} {a : A → O} {b : B → O} {x y : A ⊕ B}
    (h : TagRel a b x y) : TagRel a b y x := Eq.symm h
theorem tag_trans {A B O : Type} {a : A → O} {b : B → O} {x y z : A ⊕ B}
    (h : TagRel a b x y) (k : TagRel a b y z) : TagRel a b x z := Eq.trans h k
theorem tags_related : TagRel obsA obsB (.inl ()) (.inr true) := rfl
theorem tags_distinct : (Sum.inl () : Unit ⊕ Bool) ≠ Sum.inr true := by
  intro h
  cases h

def PathPreserves {A B O : Type} (a : A → O) (b : B → O)
    (u : A → A) (v : B → B) : Prop :=
  ∀ x y, a x = b y → a (u x) = b (v y)
theorem two_steps {A B O : Type} {a : A → O} {b : B → O}
    {u u' : A → A} {v v' : B → B}
    (h : PathPreserves a b u v) (k : PathPreserves a b u' v') :
    PathPreserves a b (u' ∘ u) (v' ∘ v) :=
  fun x y e => k (u x) (v y) (h x y e)
def idObs : Bool → Bool := id
theorem same_before : SameImage idObs idObs := sameImage_refl _
theorem different_after : ¬ PathPreserves idObs idObs id not := by
  intro h
  have bad := h false false rfl
  cases bad
theorem identity_map_not_intertwining : ¬ ∀ x : Bool, id (id x) = not (id x) := by
  intro h
  have bad := h false
  cases bad
theorem intertwining_preserves_comparison {A B O : Type} {a : A → O} {b : B → O}
    {f : A → B} {u : A → A} {v : B → B}
    (h : Preserves a b f) (k : ∀ x, f (u x) = v (f x)) :
    ∀ x, a (u x) = b (v (f x)) := fun x => (h (u x)).trans (congrArg b (k x))
theorem same_image_different_eligibility :
    SameImage obsA obsB ∧ (∀ _x : Unit, True) ∧ ¬ (∀ y : Bool, y = false) := by
  refine ⟨unequal_fiber_same_image,fun _ => True.intro,?_⟩
  intro h
  have bad := h true
  cases bad

def Refines {A O P : Type} (a : A → O) (p : A → P) : A → O × P := fun x => (a x,p x)
theorem refined_same_implies_coarse {A B O P : Type} {a : A → O} {b : B → O}
    {p : A → P} {q : B → P} (h : SameImage (Refines a p) (Refines b q)) : SameImage a b := by
  apply (sameImage_iff_mutual a b).mpr
  obtain ⟨ab,ba⟩ := (sameImage_iff_mutual (Refines a p) (Refines b q)).mp h
  constructor
  · intro x
    obtain ⟨y,hy⟩ := ab x
    exact ⟨y,congrArg Prod.fst hy⟩
  · intro y
    obtain ⟨x,hx⟩ := ba y
    exact ⟨x,congrArg Prod.fst hx⟩
theorem refined_distinguishes :
    ¬ SameImage (Refines obsA (fun _ => false)) (Refines obsB id) := by
  intro h
  obtain ⟨x,hx⟩ := (h ((),true)).mpr ⟨true,rfl⟩
  have bad := congrArg Prod.snd hx
  cases bad
def mapFromWitness {A B O : Type} {a : A → O} {b : B → O}
    (w : ∀ x, {y : B // a x = b y}) : A → B := fun x => (w x).1
theorem witness_map_preserves {A B O : Type} {a : A → O} {b : B → O}
    (w : ∀ x, {y : B // a x = b y}) : Preserves a b (mapFromWitness w) :=
  fun x => (w x).2
theorem witness_inverse {A B O : Type} {a : A → O} {b : B → O}
    (ha : Function.Injective a) (hb : Function.Injective b)
    (w : ∀ x, {y : B // a x = b y}) (z : ∀ y, {x : A // b y = a x}) :
    (∀ x, mapFromWitness z (mapFromWitness w x) = x) ∧
    (∀ y, mapFromWitness w (mapFromWitness z y) = y) :=
  ⟨inverse_left ha (witness_map_preserves w) (witness_map_preserves z),
   inverse_right hb (witness_map_preserves w) (witness_map_preserves z)⟩

theorem same_image_injective_unnecessary :
    SameImage obsB obsB ∧ ¬ Function.Injective obsB ∧
      Preserves obsB obsB id ∧ Function.Injective (id : Bool → Bool) ∧
      Function.Surjective (id : Bool → Bool) := by
  refine ⟨sameImage_refl _, ?_, fun _ => rfl, fun _ _ h => h, fun x => ⟨x,rfl⟩⟩
  intro h
  have bad := h (show obsB false = obsB true from rfl)
  cases bad

def largeObs : Bool × Bool → Bool := Prod.fst
theorem two_values_same_image : SameImage largeObs idObs := by
  intro o
  constructor
  · intro _
    exact ⟨o,rfl⟩
  · intro _
    exact ⟨(o,false),rfl⟩
theorem large_fiber_distinct : largeObs (false,false) = largeObs (false,true) ∧
    (false,false) ≠ (false,true) := by
  refine ⟨rfl,?_⟩
  intro h
  have bad := congrArg Prod.snd h
  cases bad
theorem no_injective_preserving_large : ¬ ∃ f : Bool × Bool → Bool,
    Preserves largeObs idObs f ∧ Function.Injective f := by
  intro ⟨f,h,inj⟩
  have eq : f (false,false) = f (false,true) :=
    (h (false,false)).symm.trans (h (false,true))
  exact large_fiber_distinct.2 (inj eq)
theorem no_surjective_preserving_small : ¬ ∃ f : Bool → Bool × Bool,
    Preserves idObs largeObs f ∧ Function.Surjective f := by
  intro ⟨f,h,sur⟩
  obtain ⟨x,hx⟩ := sur (false,false)
  obtain ⟨y,hy⟩ := sur (false,true)
  have ex : x = false := (h x).trans (congrArg largeObs hx)
  have ey : y = false := (h y).trans (congrArg largeObs hy)
  exact large_fiber_distinct.2 (hx.symm.trans ((congrArg f (ex.trans ey.symm)).trans hy))
theorem same_image_transfers_observable_predicate {A B O : Type} {a : A → O} {b : B → O}
    (h : SameImage a b) (P : O → Prop) :
    (∀ x, P (a x)) ↔ (∀ y, P (b y)) := by
  obtain ⟨ab,ba⟩ := (sameImage_iff_mutual a b).mp h
  constructor
  · intro hp y
    obtain ⟨x,e⟩ := ba y
    exact e.symm ▸ hp x
  · intro hp x
    obtain ⟨y,e⟩ := ab x
    exact e.symm ▸ hp y
end Madhyamaka.Ch25V19
#print axioms Madhyamaka.Ch25V19.covers_iff_image
#print axioms Madhyamaka.Ch25V19.sameImage_iff_mutual
#print axioms Madhyamaka.Ch25V19.sameImage_refl
#print axioms Madhyamaka.Ch25V19.sameImage_symm
#print axioms Madhyamaka.Ch25V19.sameImage_trans
#print axioms Madhyamaka.Ch25V19.covers_trans
#print axioms Madhyamaka.Ch25V19.map_implies_covers
#print axioms Madhyamaka.Ch25V19.choose_preserves
#print axioms Madhyamaka.Ch25V19.maps_unique
#print axioms Madhyamaka.Ch25V19.map_injective
#print axioms Madhyamaka.Ch25V19.map_surjective
#print axioms Madhyamaka.Ch25V19.map_composite
#print axioms Madhyamaka.Ch25V19.inverse_left
#print axioms Madhyamaka.Ch25V19.inverse_right
#print axioms Madhyamaka.Ch25V19.unique_bijective_map
#print axioms Madhyamaka.Ch25V19.bijective_preserves_image
#print axioms Madhyamaka.Ch25V19.unequal_fiber_same_image
#print axioms Madhyamaka.Ch25V19.no_injective_BA
#print axioms Madhyamaka.Ch25V19.no_surjective_AB
#print axioms Madhyamaka.Ch25V19.preserving_maps_both_directions
#print axioms Madhyamaka.Ch25V19.collapse_not_inverse
#print axioms Madhyamaka.Ch25V19.tag_refl
#print axioms Madhyamaka.Ch25V19.tag_symm
#print axioms Madhyamaka.Ch25V19.tag_trans
#print axioms Madhyamaka.Ch25V19.tags_related
#print axioms Madhyamaka.Ch25V19.tags_distinct
#print axioms Madhyamaka.Ch25V19.two_steps
#print axioms Madhyamaka.Ch25V19.same_before
#print axioms Madhyamaka.Ch25V19.different_after
#print axioms Madhyamaka.Ch25V19.identity_map_not_intertwining
#print axioms Madhyamaka.Ch25V19.intertwining_preserves_comparison
#print axioms Madhyamaka.Ch25V19.same_image_different_eligibility
#print axioms Madhyamaka.Ch25V19.refined_same_implies_coarse
#print axioms Madhyamaka.Ch25V19.refined_distinguishes
#print axioms Madhyamaka.Ch25V19.witness_map_preserves
#print axioms Madhyamaka.Ch25V19.witness_inverse
#print axioms Madhyamaka.Ch25V19.same_image_injective_unnecessary
#print axioms Madhyamaka.Ch25V19.two_values_same_image
#print axioms Madhyamaka.Ch25V19.large_fiber_distinct
#print axioms Madhyamaka.Ch25V19.no_injective_preserving_large
#print axioms Madhyamaka.Ch25V19.no_surjective_preserving_small
#print axioms Madhyamaka.Ch25V19.same_image_transfers_observable_predicate
