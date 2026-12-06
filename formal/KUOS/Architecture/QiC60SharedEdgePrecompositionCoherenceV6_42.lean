import KUOS.Architecture.QiC60SharedEdgeBicategoricalNaturalityV6_41

/-!
Qi v6.42 R1 candidate: strict test-source identity and composition
at the full global and intrinsic local bicategory level.
Use native global reindexing on objects, strong transformations, and
modifications. Derive local identity/composition by cancellation with
the already certified strict localization inverse and naturality.
This does not assert naturality along transformations of test sources,
weak cones, a bilimit, strictification of the cells, or hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV642
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV628
open KUOS.Architecture.QiC60SharedEdgeV630
open KUOS.Architecture.QiC60SharedEdgeV636
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV640
open KUOS.Architecture.QiC60SharedEdgeV641
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uA vA wA uB vB wB uC vC wC
variable {A : Type uA} [Bicategory.{wA,vA} A]
variable {B : Type uB} [Bicategory.{wB,vB} B]
variable {C : Type uC} [Bicategory.{wC,vC} C]

/-- The native modification wrapper is compared only after its actual
strict endpoints and strong transformation boundaries are identified. -/
theorem selectedV642GlobalHom_heq
    {F G F' G' : SelectedV636Global B}
    (hF : F = F') (hG : G = G')
    {T U : F ⟶ G} {T' U' : F' ⟶ G'}
    (ht : HEq T T') (hu : HEq U U')
    {m : T ⟶ U} {n : T' ⟶ U'}
    (ha : ∀ a, HEq (m.as.app a) (n.as.app a)) : HEq m n := by
  subst F'
  subst G'
  have et : T = T' := eq_of_heq ht
  have eu : U = U' := eq_of_heq hu
  subst T'
  subst U'
  apply heq_of_eq
  cases m with
  | mk m =>
    cases n with
    | mk n =>
      have e : m = n := by
        apply Pseudofunctor.StrongTrans.Modification.ext
        funext a
        exact eq_of_heq (ha a)
      cases e
      rfl

section Identity
theorem selectedV642GlobalId_obj (F : SelectedV636Global B) :
    (selectedV641GlobalPrecompose (StrictPseudofunctor.id B)).obj F = F := by
  cases F with
  | mk f =>
    exact congrArg (fun g : StrictPseudofunctor B SelectedV626GlobalObject =>
      (⟨g⟩ : SelectedV636Global B)) (selectedV630Strict_id_comp f)

set_option backward.isDefEq.respectTransparency false in
theorem selectedV642GlobalId_map {F G : SelectedV636Global B} (T : F ⟶ G) :
    HEq ((selectedV641GlobalPrecompose (StrictPseudofunctor.id B)).map T) T := by
  apply selectedV641Strong_heq
    (congrArg (fun H : StrictPseudofunctor B SelectedV626GlobalObject => H.toPseudofunctor)
      (selectedV630Strict_id_comp F.strict))
    (congrArg (fun H : StrictPseudofunctor B SelectedV626GlobalObject => H.toPseudofunctor)
      (selectedV630Strict_id_comp G.strict))
  · intro a
    rfl
  · intro a b f
    rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV642GlobalId_mapTwo {F G : SelectedV636Global B}
    {T U : F ⟶ G} (m : T ⟶ U) :
    HEq ((selectedV641GlobalPrecompose (StrictPseudofunctor.id B)).map₂ m) m := by
  apply selectedV642GlobalHom_heq (selectedV642GlobalId_obj F)
    (selectedV642GlobalId_obj G) (selectedV642GlobalId_map T) (selectedV642GlobalId_map U)
  intro a
  rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV642Global_id :
    selectedV641GlobalPrecompose (StrictPseudofunctor.id B) =
      StrictPseudofunctor.id (SelectedV636Global B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext F
    exact selectedV642GlobalId_obj F
  · intro F G T
    exact selectedV642GlobalId_map T
  · intro F G T U m
    exact selectedV642GlobalId_mapTwo m
end Identity

section Composition
variable (K : StrictPseudofunctor A B) (H : StrictPseudofunctor B C)
theorem selectedV642GlobalComp_obj (F : SelectedV636Global C) :
    (selectedV641GlobalPrecompose (K.comp H)).obj F =
      (selectedV641GlobalPrecompose K).obj ((selectedV641GlobalPrecompose H).obj F) := by
  exact congrArg (fun g : StrictPseudofunctor A SelectedV626GlobalObject =>
    (⟨g⟩ : SelectedV636Global A)) (selectedV630Strict_comp_assoc K H F.strict)

set_option backward.isDefEq.respectTransparency false in
theorem selectedV642GlobalComp_map {F G : SelectedV636Global C} (T : F ⟶ G) :
    HEq ((selectedV641GlobalPrecompose (K.comp H)).map T)
      ((selectedV641GlobalPrecompose K).map ((selectedV641GlobalPrecompose H).map T)) := by
  apply selectedV641Strong_heq
    (congrArg (fun J : StrictPseudofunctor A SelectedV626GlobalObject => J.toPseudofunctor)
      (selectedV630Strict_comp_assoc K H F.strict))
    (congrArg (fun J : StrictPseudofunctor A SelectedV626GlobalObject => J.toPseudofunctor)
      (selectedV630Strict_comp_assoc K H G.strict))
  · intro a
    rfl
  · intro a b f
    rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV642GlobalComp_mapTwo {F G : SelectedV636Global C}
    {T U : F ⟶ G} (m : T ⟶ U) :
    HEq ((selectedV641GlobalPrecompose (K.comp H)).map₂ m)
      ((selectedV641GlobalPrecompose K).map₂ ((selectedV641GlobalPrecompose H).map₂ m)) := by
  apply selectedV642GlobalHom_heq (selectedV642GlobalComp_obj K H F)
    (selectedV642GlobalComp_obj K H G)
    (selectedV642GlobalComp_map K H T) (selectedV642GlobalComp_map K H U)
  intro a
  rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV642Global_comp :
    selectedV641GlobalPrecompose (K.comp H) =
      (selectedV641GlobalPrecompose H).comp (selectedV641GlobalPrecompose K) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext F
    exact selectedV642GlobalComp_obj K H F
  · intro F G T
    exact selectedV642GlobalComp_map K H T
  · intro F G T U m
    exact selectedV642GlobalComp_mapTwo K H m
end Composition

/-- Cancel a precomposed strict pseudofunctor using an actual section.
No reflection of an unproved equivalence is used. -/
theorem selectedV642CancelLeft
    (L : StrictPseudofunctor A B) (D : StrictPseudofunctor B A)
    (h : D.comp L = StrictPseudofunctor.id B)
    {F G : StrictPseudofunctor B C} (e : L.comp F = L.comp G) : F = G := by
  calc
    F = (D.comp L).comp F := by rw [h, selectedV630Strict_id_comp]
    _ = D.comp (L.comp F) := selectedV630Strict_comp_assoc D L F
    _ = D.comp (L.comp G) := congrArg (fun J : StrictPseudofunctor A C => D.comp J) e
    _ = (D.comp L).comp G := (selectedV630Strict_comp_assoc D L G).symm
    _ = G := by rw [h, selectedV630Strict_id_comp]

theorem selectedV642Local_id :
    selectedV641LocalPrecompose (StrictPseudofunctor.id B) =
      StrictPseudofunctor.id (SelectedV628StrictCone B) := by
  apply selectedV642CancelLeft (selectedV640Localization (B := B))
    (selectedV640Descent (B := B)) selectedV640Descent_comp_localization
  rw [← selectedV641Localization_natural (StrictPseudofunctor.id B),
    selectedV642Global_id, selectedV630Strict_id_comp, selectedV630Strict_comp_id]

theorem selectedV642Local_comp (K : StrictPseudofunctor A B)
    (H : StrictPseudofunctor B C) :
    selectedV641LocalPrecompose (K.comp H) =
      (selectedV641LocalPrecompose H).comp (selectedV641LocalPrecompose K) := by
  let Lc := selectedV640Localization (B := C)
  let Lb := selectedV640Localization (B := B)
  let La := selectedV640Localization (B := A)
  let Pk := selectedV641GlobalPrecompose K
  let Ph := selectedV641GlobalPrecompose H
  let Qk := selectedV641LocalPrecompose K
  let Qh := selectedV641LocalPrecompose H
  let Pkh := selectedV641GlobalPrecompose (K.comp H)
  let Qkh := selectedV641LocalPrecompose (K.comp H)
  have nk : Pk.comp La = Lb.comp Qk := selectedV641Localization_natural K
  have nh : Ph.comp Lb = Lc.comp Qh := selectedV641Localization_natural H
  have nkh : Pkh.comp La = Lc.comp Qkh := selectedV641Localization_natural (K.comp H)
  have pc : Pkh = Ph.comp Pk := selectedV642Global_comp K H
  apply selectedV642CancelLeft Lc (selectedV640Descent (B := C))
    selectedV640Descent_comp_localization
  change Lc.comp Qkh = Lc.comp (Qh.comp Qk)
  calc
    Lc.comp Qkh = Pkh.comp La := nkh.symm
    _ = (Ph.comp Pk).comp La := congrArg
      (fun J : StrictPseudofunctor (SelectedV636Global C) (SelectedV636Global A) =>
        J.comp La) pc
    _ = Ph.comp (Pk.comp La) := selectedV630Strict_comp_assoc Ph Pk La
    _ = Ph.comp (Lb.comp Qk) := congrArg
      (fun J : StrictPseudofunctor (SelectedV636Global B) (SelectedV628StrictCone A) =>
        Ph.comp J) nk
    _ = (Ph.comp Lb).comp Qk := (selectedV630Strict_comp_assoc Ph Lb Qk).symm
    _ = (Lc.comp Qh).comp Qk := congrArg
      (fun J : StrictPseudofunctor (SelectedV636Global C) (SelectedV628StrictCone B) =>
        J.comp Qk) nh
    _ = Lc.comp (Qh.comp Qk) := selectedV630Strict_comp_assoc Lc Qh Qk

#print axioms selectedV642GlobalHom_heq
#print axioms selectedV642GlobalId_obj
#print axioms selectedV642GlobalId_map
#print axioms selectedV642GlobalId_mapTwo
#print axioms selectedV642Global_id
#print axioms selectedV642GlobalComp_obj
#print axioms selectedV642GlobalComp_map
#print axioms selectedV642GlobalComp_mapTwo
#print axioms selectedV642Global_comp
#print axioms selectedV642CancelLeft
#print axioms selectedV642Local_id
#print axioms selectedV642Local_comp
end
end KUOS.Architecture.QiC60SharedEdgeV642
