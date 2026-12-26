import R85CW
import R85CVSite
open CategoryTheory R85CM R85CO
namespace R85CW
variable {C : Type} [Category C] {X Y A I : Type}

def Visible (J : GrothendieckTopology C) (z : C) := (⊥ : Sieve z) ∉ J z

def Probe {x y : C} (f : x ⟶ y) (z : C) := fun g : z ⟶ x => g ≫ f

theorem twoEnds {x y : C} (f : x ⟶ y)
    (inj : Function.Injective (Probe f x)) (sur : Function.Surjective (Probe f y)) :
    IsIso f := by
  obtain ⟨g,h⟩ := sur (𝟙 y)
  change g ≫ f = 𝟙 y at h
  have k : f ≫ g = 𝟙 x := by
    apply inj
    change (f ≫ g) ≫ f = 𝟙 x ≫ f
    rw [Category.assoc,h,Category.comp_id,Category.id_comp]
  exact ⟨⟨g,k,h⟩⟩

theorem liveRepresentable (J : GrothendieckTopology C) {x y : C} (f : x ⟶ y)
    (hx : Visible J x) (hy : Visible J y) :
    (∀ z, Visible J z → Function.Bijective (Probe f z)) ↔ IsIso f := by
  constructor
  · intro h
    exact twoEnds f (h x hx).1 (h y hy).2
  · intro h z _
    letI : IsIso f := h
    refine ⟨fun a b e => (cancel_mono f).mp e,fun g => ⟨g ≫ inv f,?_⟩⟩
    simp [Probe]

-- Interface of V114.lossIff on discrete representables.
theorem stackTest (J : GrothendieckTopology C) {x y : C} (f : x ⟶ y)
    (hx : Visible J x) (hy : Visible J y)
    (stackEquiv : Prop)
    (loss : stackEquiv ↔ ∀ z, Visible J z → Function.Bijective (Probe f z)) :
    (¬ stackEquiv) ↔ ¬ IsIso f :=
  not_congr (loss.trans (liveRepresentable J f hx hy))

def reflected (J : GrothendieckTopology C) {x y : C} (f : x ⟶ y) (z : C) :
    (Visible J z → (z ⟶ x)) → (Visible J z → (z ⟶ y)) :=
  fun s i => s i ≫ f

theorem reflectedIff (J : GrothendieckTopology C) {x y : C} (f : x ⟶ y) :
    (∀ z, Function.Bijective (reflected J f z)) ↔
    ∀ z, Visible J z → Function.Bijective (Probe f z) := by
  constructor
  · intro h z i
    constructor
    · intro a b eq
      have t : (fun _ : Visible J z => a) = (fun _ => b) :=
        (h z).1 (by funext _; exact eq)
      exact congrFun t i
    · intro g
      obtain ⟨k,e⟩ := (h z).2 (fun _ => g)
      exact ⟨k i,congrFun e i⟩
  · intro h z
    constructor
    · intro a b eq
      funext i
      exact (h z i).1 (congrFun eq i)
    · intro g
      exact ⟨fun i => Classical.choose ((h z i).2 (g i)),
        funext (fun i => Classical.choose_spec ((h z i).2 (g i)))⟩

theorem liveStackProbe (J : GrothendieckTopology C) {x y : C} (f : x ⟶ y)
    (hx : Visible J x) (hy : Visible J y) :
    (∀ z, Function.Bijective (reflected J f z)) ↔ IsIso f :=
  (reflectedIff J f).trans (liveRepresentable J f hx hy)

theorem surviving :
    ¬ ∀ z, Visible R85CV.minimalSite z →
      Function.Bijective (Probe (R85CV.close.map R85CV.advance) z) := by
  intro h
  have vis : ∀ z, Visible R85CV.minimalSite z := by
    intro z e
    have top : (⊥ : Sieve z) = ⊤ := e
    have bad : (⊥ : Sieve z) (𝟙 z) := by rw [top]; trivial
    exact bad
  exact R85CV.irreversible ((liveRepresentable _ _ (vis _) (vis _)).mp h)

section Glue
variable (T : I → C ⥤ C) (c : ∀ i, T i ⟶ 𝟭 C) (pick : C → I)
  (ok : ∀ x, IsIso ((c (pick x)).app x))
include ok in
theorem glueGlobal :
    ∃ G : C ⥤ C, ∃ e : G ≅ 𝟭 C, ∀ x,
      ∃ u : G.obj x ≅ (T (pick x)).obj x, u.hom ≫ (c (pick x)).app x = e.hom.app x := by
  let j : ∀ x, (T (pick x)).obj x ≅ x := fun x => by
    letI : IsIso ((c (pick x)).app x) := ok x
    let a := asIso ((c (pick x)).app x)
    exact a
  let G : C ⥤ C := {
    obj := fun x => (T (pick x)).obj x
    map := fun {x y} f => (j x).hom ≫ f ≫ (j y).inv
    map_id := by intro x; simp
    map_comp := by intros; simp }
  let e : G ≅ 𝟭 C := NatIso.ofComponents j (by
    intro x y f
    change ((j x).hom ≫ f ≫ (j y).inv) ≫ (j y).hom = (j x).hom ≫ f
    simp)
  refine ⟨G,e,fun x => ⟨Iso.refl _,?_⟩⟩
  exact Category.id_comp ((c (pick x)).app x)
end Glue

theorem physical (f : X → Y) (a : X → A) (s : I → X → Bool) (z : A)
    (avail : I → Prop) (cost : (I → Prop) → Nat)
    (h : ∀ x y, f x = f y → a x ≠ a y → ∃ i, avail i ∧ s i x ≠ s i y) :
    ∃ B : I → Prop, (∀ i, B i → avail i) ∧
      (∃ d : Y × (Subtype B → Bool) → A, ∀ x, d (f x,R85CU.extra s B x) = a x) ∧
      ∀ D : I → Prop, (∀ i, D i → avail i) →
      (∃ d : Y × (Subtype D → Bool) → A, ∀ x, d (f x,R85CU.extra s D x) = a x) →
      cost B ≤ cost D := by
  let valid := fun B : I → Prop => (∀ i, B i → avail i) ∧
      (∃ d : Y × (Subtype B → Bool) → A, ∀ x, d (f x,R85CU.extra s B x) = a x)
  obtain ⟨B,b,m⟩ := R85CU.leastCost valid cost ⟨avail,fun _ e => e,(R85CU.hitIff f a s avail z).mpr h⟩
  exact ⟨B,b.1,b.2,fun D u d => m D ⟨u,d⟩⟩

def tick (x : Nat) (_ : Bool) := x.pred
def signal (x : Nat) := decide (x = 0)

theorem seed : R85CV.Split tick signal 0 1 2 := by
  constructor
  · intro w hw
    have e : w = [] := List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero hw)
    subst w
    rfl
  · intro h
    exact Bool.noConfusion (h [false] (by decide))

theorem closedFamily (n : Nat) : R85CV.Split tick signal n (n+1) (n+2) := by
  let P := fun k x y : Nat => x = k+1 ∧ y = k+2
  have liftP : ∀ k x y, P k x y → R85CV.Split tick signal k x y →
      ∃ u v b, P (k+1) u v ∧ tick u b = x ∧ tick v b = y ∧ signal u = signal v ∧
        ∀ a, Agree tick signal k (tick u a) (tick v a) := by
    rintro k x y ⟨rfl,rfl⟩ s
    exact ⟨k+2,k+3,false,⟨rfl,rfl⟩,rfl,rfl,rfl,fun _ => s.1⟩
  obtain ⟨x,y,p,s⟩ := R85CV.iterateSibling tick signal P liftP 0 ⟨1,2,⟨rfl,rfl⟩,seed⟩ n
  rw [p.1,p.2,Nat.zero_add] at s
  exact s

theorem infinite : ¬ Finite (States tick signal) :=
  infiniteBySplits tick signal (fun n => ⟨n+1,n+2,closedFamily n⟩)

theorem uniqueGlue {G H : C ⥤ C} (e : G ≅ 𝟭 C) (f : H ≅ 𝟭 C) :
    ∃! u : G ⟶ H, u ≫ f.hom = e.hom := by
  refine ⟨e.hom ≫ f.inv,by simp,?_⟩
  intro u h
  rw [← h,Category.assoc,f.hom_inv_id,Category.comp_id]

theorem allPatches {T : C ⥤ C} (c : T ⟶ 𝟭 C)
    {G : C ⥤ C} (e : G ≅ 𝟭 C) :
    Nonempty (R85CU.inclusion c ⋙ G ≅ R85CU.inclusion c ⋙ T) := by
  let a : R85CU.inclusion c ⋙ G ≅ R85CU.inclusion c :=
    NatIso.ofComponents (fun x => e.app x.obj) (by
      intro x y f
      exact e.hom.naturality ((R85CU.inclusion c).map f))
  exact ⟨a.trans (R85CU.onDomain c).symm⟩

theorem finiteNoLift (step : X → A → X) (out : X → Bool)
    (fin : Finite (States step out)) (P : Nat → X → X → Prop)
    (start : ∃ x y, P 0 x y ∧ R85CV.Split step out 0 x y) :
    ¬ ∀ n x y, P n x y → R85CV.Split step out n x y →
      ∃ u v b, P (n+1) u v ∧ step u b = x ∧ step v b = y ∧ out u = out v ∧
        ∀ a, Agree step out n (step u a) (step v a) := by
  intro liftP
  apply infiniteBySplits step out _ fin
  intro n
  obtain ⟨x,y,_,s⟩ := R85CV.iterateSibling step out P liftP 0 start n
  rw [Nat.zero_add] at s
  exact ⟨x,y,s⟩

#print axioms twoEnds
#print axioms liveRepresentable
#print axioms stackTest
#print axioms reflectedIff
#print axioms liveStackProbe
#print axioms surviving
#print axioms glueGlobal
#print axioms physical
#print axioms seed
#print axioms closedFamily
#print axioms infinite
#print axioms uniqueGlue
#print axioms allPatches
#print axioms finiteNoLift
end R85CW