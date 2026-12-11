import KUOS.Architecture.QiC60StrictLocalBicategoryDescentV6_69
import KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37

/-! Qi v6.70 R1 bounded authored proposal.
Exact inverse strict pseudofunctors on the fixed C60 receiver objects.
Both 1-cell boundaries and dependent 2-cell maps are retained.
No strictification of either bicategory, arbitrary local-object descent,
or equality of unrelated raw witnesses is asserted. -/
namespace KUOS.Architecture.QiC60SharedEdgeV670
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV668
open KUOS.Architecture.QiC60SharedEdgeV669
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
variable {a b c : Fin 9}

/-- The explicit inverse on each actual Hom category uses Read. -/
def selectedV670ReadHom (a b : Fin 9) :
    SelectedV665Receiver a b ⥤ SelectedV668LocalReceiver a b where
  obj F := ⟨F⟩
  map α := selectedV665Read α
  map_id _ := rfl
  map_comp α β := by
    change selectedV665Read (α ≫ β) =
      selectedV665Comp (selectedV665Read α) (selectedV665Read β)
    apply selectedV669Reflect
    simp only [selectedV665Lift_read, selectedV665Lift_comp]

theorem selectedV670ReadHorizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : F ⟶ G) (β : H ⟶ I) :
    selectedV665Read (selectedV666GlobalHorizontal α β) =
      selectedV666LocalHorizontal (selectedV665Read α) (selectedV665Read β) := by
  apply selectedV669Reflect
  simp only [selectedV665Lift_read, selectedV666Lift_horizontal]

/-- The previously certified descent is already strict on its comparison
isomorphisms. Native associators and unitors are not replaced. -/
def selectedV670Lift : StrictPseudofunctor SelectedV669Object SelectedV668Object where
  toStrictlyUnitaryPseudofunctor :=
    { toPseudofunctor := selectedV669Descent
      map_id := fun _ => rfl
      mapId_eq_eqToIso := by intro X; rfl }
  map_comp := fun _ _ => rfl
  mapComp_eq_eqToIso := by intro a b c f g; rfl

theorem selectedV670Lift_underlying :
    selectedV670Lift.toPseudofunctor = selectedV669Descent := rfl

set_option backward.isDefEq.respectTransparency false in
/-- The inverse core retains exactly the actual local composition,
identity, whiskers and native coherence isomorphisms. -/
def selectedV670ReadCore : StrictPseudofunctorCore SelectedV668Object SelectedV669Object where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors (fun X => ⟨X.index⟩)
    (fun X Y => selectedV670ReadHom X.index Y.index)
  map_id _ := rfl
  map_comp _ _ := rfl
  map₂_whisker_left := by
    intro a b c f g h η
    change selectedV665Read (selectedV666GlobalHorizontal (𝟙 f) η) =
      selectedV665Comp (selectedV665Id _) (selectedV665Comp
        (selectedV666LocalHorizontal (selectedV665Id f) (selectedV665Read η))
        (selectedV665Id _))
    apply selectedV669Reflect
    simp only [selectedV665Lift_read, selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, Category.id_comp, Category.comp_id]
  map₂_whisker_right := by
    intro a b c f g η h
    change selectedV665Read (selectedV666GlobalHorizontal η (𝟙 h)) =
      selectedV665Comp (selectedV665Id _) (selectedV665Comp
        (selectedV666LocalHorizontal (selectedV665Read η) (selectedV665Id h))
        (selectedV665Id _))
    apply selectedV669Reflect
    simp only [selectedV665Lift_read, selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, Category.id_comp, Category.comp_id]
  map₂_left_unitor := by
    intro a b f
    change selectedV665Read (selectedV667Left f).hom =
      selectedV665Comp (selectedV665Id _) (selectedV665Read (selectedV667Left f).hom)
    apply selectedV669Reflect
    simp only [selectedV665Lift_read, selectedV665Lift_comp, selectedV665Lift_id, Category.id_comp]
  map₂_right_unitor := by
    intro a b f
    change selectedV665Read (selectedV667Right f).hom =
      selectedV665Comp (selectedV665Id _) (selectedV665Read (selectedV667Right f).hom)
    apply selectedV669Reflect
    simp only [selectedV665Lift_read, selectedV665Lift_comp, selectedV665Lift_id, Category.id_comp]
  map₂_associator := by
    intro a b c d f g h
    change selectedV665Read (selectedV667Assoc f g h).hom =
      selectedV665Comp (selectedV665Id _) (selectedV665Comp
        (selectedV665Read (selectedV667Assoc f g h).hom) (selectedV665Id _))
    apply selectedV669Reflect
    simp only [selectedV665Lift_read, selectedV665Lift_comp, selectedV665Lift_id,
      Category.id_comp, Category.comp_id]

def selectedV670Read : StrictPseudofunctor SelectedV668Object SelectedV669Object :=
  StrictPseudofunctor.mk' selectedV670ReadCore

theorem selectedV670ReadHom_eq (X Y : SelectedV668Object) :
    selectedV670Read.mapFunctor X Y = selectedV670ReadHom X.index Y.index := rfl

set_option backward.isDefEq.respectTransparency false in
/-- Global roundtrip: object and 1-cell boundaries are definitionally equal;
the 2-cell equation is exactly the certified lift/read inverse. -/
theorem selectedV670Read_comp_lift :
    selectedV670Read.comp selectedV670Lift = StrictPseudofunctor.id SelectedV668Object := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext X
    cases X
    rfl
  · intro X Y f
    rfl
  · intro X Y f g η
    change HEq (selectedV665Lift (selectedV665Read η)) η
    exact heq_of_eq (selectedV665Lift_read η)

set_option backward.isDefEq.respectTransparency false in
/-- Local roundtrip is an equality of actual strict pseudofunctors,
not just an equivalence of individual Hom categories. -/
theorem selectedV670Lift_comp_read :
    selectedV670Lift.comp selectedV670Read = StrictPseudofunctor.id SelectedV669Object := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext X
    cases X
    rfl
  · intro X Y f
    change HEq (⟨f.receiver⟩ : SelectedV668LocalReceiver X.index Y.index) f
    rfl
  · intro X Y f g η
    change HEq (selectedV665Read (selectedV665Lift η)) η
    exact heq_of_eq (selectedV665Read_lift η)

/-- Actual inverse data with the certified v6.69 pseudofunctor retained. -/
structure SelectedV670Isomorphism where
  lift : StrictPseudofunctor SelectedV669Object SelectedV668Object
  read : StrictPseudofunctor SelectedV668Object SelectedV669Object
  lift_underlying : lift.toPseudofunctor = selectedV669Descent
  lift_read : lift.comp read = StrictPseudofunctor.id SelectedV669Object
  read_lift : read.comp lift = StrictPseudofunctor.id SelectedV668Object

def selectedV670Isomorphism : SelectedV670Isomorphism where
  lift := selectedV670Lift
  read := selectedV670Read
  lift_underlying := selectedV670Lift_underlying
  lift_read := selectedV670Lift_comp_read
  read_lift := selectedV670Read_comp_lift

theorem selectedV670LocalObstruction {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G) (h : ¬ SelectedV665GeneratorNatural η) :
    ¬ ∃ α : (⟨F⟩ : SelectedV668LocalReceiver a b) ⟶ ⟨G⟩, α.val = η :=
  selectedV669LocalObstruction η h

#print axioms selectedV670ReadHom
#print axioms selectedV670ReadHorizontal
#print axioms selectedV670Lift
#print axioms selectedV670Lift_underlying
#print axioms selectedV670ReadCore
#print axioms selectedV670Read
#print axioms selectedV670ReadHom_eq
#print axioms selectedV670Read_comp_lift
#print axioms selectedV670Lift_comp_read
#print axioms SelectedV670Isomorphism
#print axioms selectedV670Isomorphism
#print axioms selectedV670LocalObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV670
