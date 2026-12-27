import R85CU
import R85CTX
open CategoryTheory
namespace R85CU
universe u v w z
variable {C : Type u} {D : Type v} [Category.{w} C] [Category.{z} D]
  (L : C ⥤ D) (R : D ⥤ C) (W : ∀ ⦃X Y : C⦄, (X ⟶ Y) → Prop)

def Inverts (F : C ⥤ D) : Prop := ∀ ⦃X Y : C⦄ (f : X ⟶ Y), W f → IsIso (F.map f)

-- Only the factorization half of localization for target D is needed.
def Factors : Prop := ∀ F : C ⥤ D, Inverts W F → ∃ G : D ⥤ D, Nonempty (F ≅ L ⋙ G)

theorem protectedIff (inv : Inverts W L) (fac : Factors L W)
    {X Y : C} (a : X ⟶ Y) :
    ¬ IsIso (L.map a) ↔ ∃ F : C ⥤ D, Inverts W F ∧ ¬ IsIso (F.map a) := by
  constructor
  · exact fun h => ⟨L,inv,h⟩
  · rintro ⟨F,h,n⟩ iso
    obtain ⟨G,⟨e⟩⟩ := fac F h
    letI : IsIso (L.map a) := iso
    let i : G.obj (L.obj X) ≅ F.obj X := e.symm.app X
    let j : G.obj (L.obj Y) ≅ F.obj Y := e.symm.app Y
    let t := G.mapIso (asIso (L.map a))
    exact n (R85CT.Extension.cancelIso (F.map a) i j t.hom (e.inv.naturality a))

theorem simultaneous (inv : Inverts W L) (fac : Factors L W)
    (P : ∀ ⦃X Y : C⦄, (X ⟶ Y) → Prop) :
    (∀ ⦃X Y : C⦄ (a : X ⟶ Y), P a → ¬ IsIso (L.map a)) ↔
    ∃ F : C ⥤ D, Inverts W F ∧ ∀ ⦃X Y : C⦄ (a : X ⟶ Y), P a → ¬ IsIso (F.map a) := by
  constructor
  · exact fun h => ⟨L,inv,h⟩
  · rintro ⟨F,h,p⟩ X Y a ha
    exact (protectedIff L W inv fac a).mpr ⟨F,h,p a ha⟩

theorem returnIff (inv : Inverts W L)
    (liftId : ∀ F : C ⥤ C, (∀ ⦃X Y : C⦄ (f : X ⟶ Y), W f → IsIso (F.map f)) →
      ∃ S : D ⥤ C, Nonempty (L ⋙ S ≅ F)) :
    (∃ S : D ⥤ C, Nonempty (L ⋙ S ≅ 𝟭 C)) ↔
      ∀ ⦃X Y : C⦄ (f : X ⟶ Y), W f → IsIso f := by
  refine ⟨?_,fun h => liftId (𝟭 C) h⟩
  rintro ⟨S,e⟩ X Y f hf
  letI : IsIso (L.map f) := inv f hf
  exact Classical.byContradiction (fun n => R85CT.Extension.noGlobalReturn L S f n e)

section Domain
variable {T : C ⥤ C} (c : T ⟶ 𝟭 C)

structure Domain where
  obj : C
  good : IsIso (c.app obj)

instance domainCategory : Category.{w} (Domain c) where
  Hom x y := x.obj ⟶ y.obj
  id x := 𝟙 x.obj
  comp f g := f ≫ g
  id_comp := by intros; apply Category.id_comp
  comp_id := by intros; apply Category.comp_id
  assoc := by intros; apply Category.assoc

def inclusion : Domain c ⥤ C where
  obj x := x.obj
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

variable {B : Type v} [Category.{z} B] (J : B ⥤ C)
def restrict (good : ∀ b, IsIso (c.app (J.obj b))) : B ⥤ Domain c where
  obj b := ⟨J.obj b,good b⟩
  map f := J.map f
  map_id b := J.map_id b
  map_comp f g := J.map_comp f g

theorem largest :
    (∀ b, IsIso (c.app (J.obj b))) ↔ ∃ K : B ⥤ Domain c, K ⋙ inclusion c = J := by
  constructor
  · intro h
    exact ⟨restrict c J h,rfl⟩
  · rintro ⟨K,rfl⟩ b
    exact (K.obj b).good

theorem domainIso (x : Domain c) : IsIso (c.app ((inclusion c).obj x)) :=
  x.good

noncomputable def onDomain : inclusion c ⋙ T ≅ inclusion c :=
  NatIso.ofComponents (fun x => by
    letI : IsIso (c.app x.obj) := x.good
    let k := asIso (c.app x.obj)
    exact k) (by
      intro x y f
      exact c.naturality ((inclusion c).map f))

theorem onDomainComponent (x : Domain c) :
    (onDomain c).hom.app x = c.app x.obj := rfl

theorem liftMap (x y : Domain c) (f : x.obj ⟶ y.obj) :
    ∃! g : x ⟶ y, (inclusion c).map g = f :=
  ⟨f,rfl,fun _ h => h⟩

theorem uniqueObject (x y : Domain c) (h : x.obj = y.obj) : x = y := by
  cases x
  cases y
  cases h
  rfl
end Domain

open R85CI R85CL R85CM R85CN R85CO
variable {X A Y I : Type} {U V : X → A → Y}
theorem siblingIff (step : X → A → X) (out : X → Bool) (x y : X) (d : Nat) :
    (Agree step out (d+1) x y ∧ ¬ Agree step out (d+2) x y) ↔
    out x = out y ∧ (∀ a, Agree step out d (step x a) (step y a)) ∧
      ∃ b, ¬ Agree step out (d+1) (step x b) (step y b) := by
  constructor
  · rintro ⟨h,n⟩
    refine ⟨h [] (Nat.zero_le _),fun a l e => h (a::l) (Nat.succ_le_succ e),?_⟩
    by_contra none
    apply n
    intro l e
    cases l with
    | nil => exact h [] (Nat.zero_le _)
    | cons b l =>
      have hb : Agree step out (d+1) (step x b) (step y b) :=
        Classical.byContradiction (fun bad => none ⟨b,bad⟩)
      exact hb l (Nat.le_of_succ_le_succ e)
  · rintro ⟨h,all,⟨b,n⟩⟩
    exact R85CT.predecessor step out x y d b h all n

theorem sectionRecovery (p : Stage U I) (q : Stage V I) (h : Link p q)
    (H : Sections p → Type) (extraObs : Sections p → A) :
    (∃ d : Sections q × A → Prop, ∀ x, d (ship p q h x,extraObs x) = IsEmpty (H x)) ↔
    ∀ x y, ship p q h x = ship p q h y → IsEmpty (H x) ≠ IsEmpty (H y) →
      extraObs x ≠ extraObs y :=
  R85CT.sideInfo (ship p q h) (fun x => IsEmpty (H x)) extraObs False

theorem retainRoute (p : Stage U I) (q : Stage V I) (h : Link p q)
    (H : Sections p → Type) (newObs : Sections p → A)
    (keep : ∀ x y, newObs x = newObs y → ship p q h x = ship p q h y)
    (safe : ∀ x, IsEmpty (H x) →
      IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x))) :
    ∃ d : A → Prop, ∀ x, d (newObs x) = IsEmpty (H x) :=
  restricted _ _ _ False ((R85CT.noGoDescent p q h H).mpr safe) keep

theorem leastCost {B : Type} (valid : B → Prop) (cost : B → Nat)
    (h : ∃ b, valid b) : ∃ b, valid b ∧ ∀ c, valid c → cost b ≤ cost c := by
  classical
  have ex : ∃ n, ∃ b, valid b ∧ cost b = n := by
    obtain ⟨b,hb⟩ := h
    exact ⟨cost b,b,hb,rfl⟩
  obtain ⟨b,hb,e⟩ := Nat.find_spec ex
  exact ⟨b,hb,fun c hc => e.trans_le (Nat.find_min' ex ⟨c,hc,rfl⟩)⟩
#print axioms protectedIff
#print axioms simultaneous
#print axioms returnIff
#print axioms largest
#print axioms domainIso
#print axioms onDomainComponent
#print axioms liftMap
#print axioms uniqueObject
#print axioms siblingIff
#print axioms sectionRecovery
#print axioms retainRoute
#print axioms leastCost
end R85CU
