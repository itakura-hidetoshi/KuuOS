import KUOS.Architecture.QiC60SharedEdgeNonStrictPseudofunctorDescentV6_43

/-!
Qi v6.44 candidate: exact descent for genuine non-strict pseudofunctor legs.
Compare the actual mapId and mapComp isomorphisms after transporting
their prelax boundaries. Projection/restriction are the genuine C60
coordinate maps. This treats exact incidence compatibility, not weak
transition equivalences, and does not claim a bilimit or hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV644
open CategoryTheory CategoryTheory.Limits Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV643
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v' w'
variable {B : Type u} [Bicategory.{w,v} B]
variable {C : Type u'} [Bicategory.{w',v'} C]

theorem selectedV644Pseudo_ext {F G : Pseudofunctor B C}
    (h : F.toPrelaxFunctor = G.toPrelaxFunctor)
    (hi : ∀ a, HEq (F.mapId a) (G.mapId a))
    (hc : ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
      HEq (F.mapComp f g) (G.mapComp f g)) : F = G := by
  cases F with
  | mk P i k l r a lu ru =>
    cases G with
    | mk Q j k' l' r' a' lu' ru' =>
      change P = Q at h
      subst Q
      have ei : i = j := by
        funext x
        exact eq_of_heq (hi x)
      have ek : @k = @k' := by
        funext x y z f g
        exact eq_of_heq (hc f g)
      subst j
      subst k'
      rfl

theorem selectedV644IdHom_heq {F G : Pseudofunctor B C} (e : F = G) (a : B) :
    HEq (F.mapId a).hom (G.mapId a).hom := by
  subst G
  rfl

theorem selectedV644CompHom_heq {F G : Pseudofunctor B C} (e : F = G)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    HEq (F.mapComp f g).hom (G.mapComp f g).hom := by
  subst G
  rfl

def selectedV644Rebase (F : Pseudofunctor B C) (P : PrelaxFunctor B C)
    (h : F.toPrelaxFunctor = P) : Pseudofunctor B C :=
  let K := selectedV643CoreAt F P h
  { toPrelaxFunctor := P
    mapId := K.mapId
    mapComp := @K.mapComp
    map₂_whisker_left := @K.map₂_whisker_left
    map₂_whisker_right := @K.map₂_whisker_right
    map₂_associator := @K.map₂_associator
    map₂_left_unitor := @K.map₂_left_unitor
    map₂_right_unitor := @K.map₂_right_unitor }

theorem selectedV644Rebase_eq (F : Pseudofunctor B C) (P : PrelaxFunctor B C)
    (h : F.toPrelaxFunctor = P) : selectedV644Rebase F P h = F := by
  subst P
  cases F
  rfl

def selectedV644Normalized (T : SelectedV643WeakCone B) (s : Site) :
    Pseudofunctor B (SelectedV626SiteObject s) :=
  selectedV644Rebase (T.leg s)
    ((selectedV643LiftPrelax T).comp (selectedV627StrictProject s).toPrelaxFunctor)
    (selectedV643LiftPrelax_fac T s).symm

theorem selectedV644Normalized_eq (T : SelectedV643WeakCone B) (s : Site) :
    selectedV644Normalized T s = T.leg s :=
  selectedV644Rebase_eq _ _ _

theorem selectedV644Normalized_restrict (T : SelectedV643WeakCone B)
    {s t : Site} (h : s ≤ t) :
    (selectedV644Normalized T s).comp (selectedV627StrictRestrict h).toPseudofunctor =
      selectedV644Normalized T t := by
  rw [selectedV644Normalized_eq, selectedV644Normalized_eq]
  exact T.commutes h

set_option backward.isDefEq.respectTransparency false in
theorem selectedV644Id_compatible (T : SelectedV643WeakCone B)
    {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t) :
    ((selectedV643LocalCore T s).mapId a).hom (selectedV623Include h q) =
      ((selectedV643LocalCore T t).mapId a).hom q := by
  have E := eq_of_heq (selectedV644IdHom_heq (selectedV644Normalized_restrict T h) a)
  have H := congrArg (fun m => m q) E
  change ((selectedV643LocalCore T s).mapId a).hom (selectedV623Include h q) ≫ 𝟙 _ =
    ((selectedV643LocalCore T t).mapId a).hom q at H
  simpa only [Category.comp_id] using H

set_option backward.isDefEq.respectTransparency false in
theorem selectedV644Comp_compatible (T : SelectedV643WeakCone B)
    {s t : Site} (h : s ≤ t) {a b c : B} (f : a ⟶ b) (g : b ⟶ c)
    (q : SelectedV623Over t) :
    ((selectedV643LocalCore T s).mapComp f g).hom (selectedV623Include h q) =
      ((selectedV643LocalCore T t).mapComp f g).hom q := by
  have E := eq_of_heq (selectedV644CompHom_heq (selectedV644Normalized_restrict T h) f g)
  have H := congrArg (fun m => m q) E
  change ((selectedV643LocalCore T s).mapComp f g).hom (selectedV623Include h q) ≫ 𝟙 _ =
    ((selectedV643LocalCore T t).mapComp f g).hom q at H
  simpa only [Category.comp_id] using H

set_option backward.isDefEq.respectTransparency false in
theorem selectedV644LiftPseudo_fac (T : SelectedV643WeakCone B) (s : Site) :
    (selectedV643LiftPseudo T).comp (selectedV627StrictProject s).toPseudofunctor =
      T.leg s := by
  rw [← selectedV644Normalized_eq T s]
  refine selectedV644Pseudo_ext
    (F := (selectedV643LiftPseudo T).comp (selectedV627StrictProject s).toPseudofunctor)
    (G := selectedV644Normalized T s) rfl ?_ ?_
  · intro a
    apply heq_of_eq
    apply Iso.ext
    funext q
    change ((selectedV643LiftPseudo T).mapId a).hom q.val ≫ 𝟙 _ =
      ((selectedV643LocalCore T s).mapId a).hom q
    rw [Category.comp_id, selectedV643LiftPseudo_id_hom]
    exact (selectedV644Id_compatible T q.property a ⟨q.val, le_rfl⟩).symm
  · intro a b c f g
    apply heq_of_eq
    apply Iso.ext
    funext q
    change ((selectedV643LiftPseudo T).mapComp f g).hom q.val ≫ 𝟙 _ =
      ((selectedV643LocalCore T s).mapComp f g).hom q
    rw [Category.comp_id, selectedV643LiftPseudo_comp_hom]
    exact (selectedV644Comp_compatible T q.property f g ⟨q.val, le_rfl⟩).symm

set_option backward.isDefEq.respectTransparency false in
theorem selectedV644LiftPseudo_uniq (T : SelectedV643WeakCone B)
    (F : Pseudofunctor B SelectedV626GlobalObject)
    (hF : ∀ s : Site, F.comp (selectedV627StrictProject s).toPseudofunctor = T.leg s) :
    F = selectedV643LiftPseudo T := by
  have e : F.toPrelaxFunctor = selectedV643LiftPrelax T :=
    selectedV643LiftPrelax_uniq T F.toPrelaxFunctor
      (fun s => congrArg (fun G : Pseudofunctor B (SelectedV626SiteObject s) =>
        G.toPrelaxFunctor) (hF s))
  let N := selectedV644Rebase F (selectedV643LiftPrelax T) e
  have hn : N = F := selectedV644Rebase_eq _ _ _
  have hp (s : Site) :
      N.comp (selectedV627StrictProject s).toPseudofunctor = selectedV644Normalized T s := by
    rw [hn, selectedV644Normalized_eq]
    exact hF s
  calc
    F = N := hn.symm
    _ = selectedV643LiftPseudo T := by
      refine selectedV644Pseudo_ext (F := N) (G := selectedV643LiftPseudo T) rfl ?_ ?_
      · intro a
        apply heq_of_eq
        apply Iso.ext
        funext q
        let s := Site.face (selectedV623Face q)
        have E := eq_of_heq (selectedV644IdHom_heq (hp s) a)
        have H := congrArg (fun m => m (⟨q, le_rfl⟩ : SelectedV623Over s)) E
        change (N.mapId a).hom q ≫ 𝟙 _ =
          ((selectedV643LocalCore T s).mapId a).hom ⟨q, le_rfl⟩ at H
        rw [selectedV643LiftPseudo_id_hom]
        simpa only [Category.comp_id] using H
      · intro a b c f g
        apply heq_of_eq
        apply Iso.ext
        funext q
        let s := Site.face (selectedV623Face q)
        have E := eq_of_heq (selectedV644CompHom_heq (hp s) f g)
        have H := congrArg (fun m => m (⟨q, le_rfl⟩ : SelectedV623Over s)) E
        change (N.mapComp f g).hom q ≫ 𝟙 _ =
          ((selectedV643LocalCore T s).mapComp f g).hom ⟨q, le_rfl⟩ at H
        rw [selectedV643LiftPseudo_comp_hom]
        simpa only [Category.comp_id] using H

theorem selectedV644LiftPseudo_existsUnique (T : SelectedV643WeakCone B) :
    ∃! F : Pseudofunctor B SelectedV626GlobalObject,
      ∀ s : Site, F.comp (selectedV627StrictProject s).toPseudofunctor = T.leg s :=
  ⟨selectedV643LiftPseudo T, selectedV644LiftPseudo_fac T, selectedV644LiftPseudo_uniq T⟩

set_option backward.isDefEq.respectTransparency false in
def selectedV644ConeOf (F : Pseudofunctor B SelectedV626GlobalObject) :
    SelectedV643WeakCone B where
  leg s := F.comp (selectedV627StrictProject s).toPseudofunctor
  commutes {s t} h := by
    refine selectedV644Pseudo_ext
      (F := (F.comp (selectedV627StrictProject s).toPseudofunctor).comp
        (selectedV627StrictRestrict h).toPseudofunctor)
      (G := F.comp (selectedV627StrictProject t).toPseudofunctor) rfl ?_ ?_
    · intro a
      apply heq_of_eq
      apply Iso.ext
      funext q
      change ((F.mapId a).hom q.val ≫ 𝟙 _) ≫ 𝟙 _ =
        (F.mapId a).hom q.val ≫ 𝟙 _
      simp only [Category.comp_id]
    · intro a b c f g
      apply heq_of_eq
      apply Iso.ext
      funext q
      change ((F.mapComp f g).hom q.val ≫ 𝟙 _) ≫ 𝟙 _ =
        (F.mapComp f g).hom q.val ≫ 𝟙 _
      simp only [Category.comp_id]

theorem selectedV644Cone_ext {T U : SelectedV643WeakCone B}
    (h : T.leg = U.leg) : T = U := by
  cases T with
  | mk f hf =>
    cases U with
    | mk g hg =>
      change f = g at h
      subst g
      rfl

theorem selectedV644ConeOf_lift (T : SelectedV643WeakCone B) :
    selectedV644ConeOf (selectedV643LiftPseudo T) = T := by
  apply selectedV644Cone_ext
  funext s
  exact selectedV644LiftPseudo_fac T s

theorem selectedV644Lift_coneOf (F : Pseudofunctor B SelectedV626GlobalObject) :
    selectedV643LiftPseudo (selectedV644ConeOf F) = F :=
  (selectedV644LiftPseudo_uniq (selectedV644ConeOf F) F (fun _ => rfl)).symm

def selectedV644ObjectEquiv :
    Pseudofunctor B SelectedV626GlobalObject ≃ SelectedV643WeakCone B where
  toFun := selectedV644ConeOf
  invFun := selectedV643LiftPseudo
  left_inv := selectedV644Lift_coneOf
  right_inv := selectedV644ConeOf_lift

#print axioms selectedV644Pseudo_ext
#print axioms selectedV644IdHom_heq
#print axioms selectedV644CompHom_heq
#print axioms selectedV644Rebase
#print axioms selectedV644Rebase_eq
#print axioms selectedV644Normalized
#print axioms selectedV644Normalized_eq
#print axioms selectedV644Normalized_restrict
#print axioms selectedV644Id_compatible
#print axioms selectedV644Comp_compatible
#print axioms selectedV644LiftPseudo_fac
#print axioms selectedV644LiftPseudo_uniq
#print axioms selectedV644LiftPseudo_existsUnique
#print axioms selectedV644ConeOf
#print axioms selectedV644Cone_ext
#print axioms selectedV644ConeOf_lift
#print axioms selectedV644Lift_coneOf
#print axioms selectedV644ObjectEquiv
end
end KUOS.Architecture.QiC60SharedEdgeV644
