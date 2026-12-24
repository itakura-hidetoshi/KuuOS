import KUOS.Architecture.QiC60FiveConeObstructionsV7_75

/-! Edge factorizations and residual detection of generator obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV776
open KUOS.Architecture.QiC60SharedEdgeV775
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV756
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV739
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag}
local notation "C₅" => SelectedV685Local L M q
variable (P : Polygon)
local notation "S₅" => Site.face P

variable {U V T : SelectedV685Local L M q}

theorem selectedV776Vertices {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V)
    (e : Edge) (W : SelectedV685At F G q e) (i : selectedV685Object U e ⟶ W)
    (j : selectedV685Object V e ⟶ W) :
    selectedV775Edge P x y e W i j ↔
    ∀ v : Dart, ∀ h : Site.vertex v ≤ S₅, ∃ r : W ⟶ selectedV685Object (X _ h) e,
      i ≫ r = (x.val _ h).app e ∧ j ≫ r = (y.val _ h).app e := by
  constructor
  · exact fun f v h => f _ h
  · intro f s k
    obtain ⟨v,a⟩ := selectedV736Cover s
    obtain ⟨r,hr,hs⟩ := f v (le_trans a k)
    refine ⟨r ≫ (d _ s a k).app e,?_,?_⟩
    · rw [← Category.assoc,hr]
      exact congrArg (fun u : U ⟶ X s k => u.app e) (x.property _ s a k)
    · rw [← Category.assoc,hs]
      exact congrArg (fun u : V ⟶ X s k => u.app e) (y.property _ s a k)

/-- An edge solution family already lifts on one side, with no shared square assumed. -/
theorem selectedV776Lift {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    (∀ e, ∃ W i j, selectedV775Edge P x y e W i j) ↔
    ∃ T : C₅, ∃ z : selectedV739Cone P X d T, ∃ i : U ⟶ T,
      ∃ j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e,
      (∀ s k, i ≫ z.val s k = x.val s k) ∧
      ∀ s k e, j e ≫ (z.val s k).app e = (y.val s k).app e := by
  constructor
  · intro h
    choose W i j he using h
    have bound (g : SelectedV658Generator) :
        selectedV761Div (i g.2.1) (selectedV765Cap (U.squares g)).2 := by
      obtain ⟨r,hr,_⟩ := he g.2.1 S₅ le_rfl
      exact selectedV766Trans (b := (x.val S₅ le_rfl).app g.2.1)
        ⟨r,hr⟩ (selectedV765Incidence (x.val S₅ le_rfl) g)
    obtain ⟨t,u,hu⟩ := selectedV766Build U W i bound
    let R : C₅ := ⟨fun e => (W e).as.val,t⟩
    obtain ⟨z,hz,_⟩ := (selectedV775Residual P x x u u (by
      intro s k e
      obtain ⟨r,hr,_⟩ := he e s k
      refine ⟨r,?_,?_⟩ <;> rw [hu,hr])).exists
    refine ⟨R,z,u,j,hz,?_⟩
    intro s k e
    obtain ⟨r,hr,hs⟩ := he e s k
    haveI := (selectedV756Stable u e).1
    have eq : (z.val s k).app e = r := by
      apply (cancel_epi (u.app e)).mp
      exact (congrArg (fun f : U ⟶ X s k => f.app e) (hz s k)).trans
        (by rw [hu,hr])
    rw [eq,hs]
  · rintro ⟨R,z,u,j,hz,hj⟩ e
    exact ⟨selectedV685Object R e,u.app e,j e,fun s k => ⟨(z.val s k).app e,
      congrArg (fun f : U ⟶ X s k => f.app e) (hz s k),hj s k e⟩⟩

def selectedV776Comm (V T : C₅) (j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e)
    (g : SelectedV658Generator) : Prop :=
  selectedV685Square V g ≫ (selectedV685Outgoing F M g q).map (j g.1) =
    (selectedV685Incoming L G g q).map (j g.2.1) ≫ selectedV685Square T g

theorem selectedV776Match (i : U ⟶ T) (j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e) (g : SelectedV658Generator) :
    selectedV775Match U V (selectedV685Object T) i.app j g ↔ selectedV776Comm V T j g := by
  constructor
  · rintro ⟨t,hi,hj⟩
    haveI := (selectedV756Stable i g.2.1).2 g rfl
    have eq : selectedV675Step t = selectedV685Square T g :=
      (cancel_epi ((selectedV685Incoming L G g q).map (i.app g.2.1))).mp
        (hi.symm.trans (i.comm g))
    unfold selectedV776Comm
    exact hj.trans (congrArg (fun w => (selectedV685Incoming L G g q).map (j g.2.1) ≫ w) eq)
  · exact fun h => ⟨T.squares g,i.comm g,h⟩

theorem selectedV776Observe {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (y : selectedV739Cone P X d V)
    (z : selectedV739Cone P X d T) (j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e)
    (hz : ∀ s k e, j e ≫ (z.val s k).app e = (y.val s k).app e) (g : SelectedV658Generator)
    (s : Site) (k : s ≤ S₅) :
    (selectedV685Square V g ≫ (selectedV685Outgoing F M g q).map (j g.1)) ≫
      (selectedV685Outgoing F M g q).map ((z.val s k).app g.1) =
    ((selectedV685Incoming L G g q).map (j g.2.1) ≫ selectedV685Square T g) ≫
      (selectedV685Outgoing F M g q).map ((z.val s k).app g.1) := by
  rw [Category.assoc, ← Functor.map_comp, hz, (y.val s k).comm,
    Category.assoc, (z.val s k).comm, ← Category.assoc, ← Functor.map_comp, hz]

theorem selectedV776Collision {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (y : selectedV739Cone P X d V)
    (z : selectedV739Cone P X d T) (j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e)
    (hz : ∀ s k e, j e ≫ (z.val s k).app e = (y.val s k).app e) (g : SelectedV658Generator)
    (h : ¬ selectedV776Comm V T j g) (s : Site) (k : s ≤ S₅) :
    ¬ Mono ((selectedV685Outgoing F M g q).map ((z.val s k).app g.1)) := by
  intro hm
  letI := hm
  exact h ((cancel_mono ((selectedV685Outgoing F M g q).map ((z.val s k).app g.1))).mp (selectedV776Observe P y z j hz g s k))

theorem selectedV776Detect {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V)
    (z : selectedV739Cone P X d T) (i : U ⟶ T) (j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e)
    (hi : ∀ s k, i ≫ z.val s k = x.val s k) (hz : ∀ s k e, j e ≫ (z.val s k).app e = (y.val s k).app e)
    (hm : ∀ g : SelectedV658Generator, ∃ s k,
      Mono ((selectedV685Outgoing F M g q).map ((z.val s k).app g.1))) :
    selectedV774Common P x y := by
  have hc (g : SelectedV658Generator) : selectedV776Comm V T j g := by
    obtain ⟨s,k,h⟩ := hm g
    letI := h
    exact (cancel_mono ((selectedV685Outgoing F M g q).map ((z.val s k).app g.1))).mp (selectedV776Observe P y z j hz g s k)
  let v : V ⟶ T := ⟨j,hc⟩
  exact ⟨T,z,i,v,hi,fun s k => selectedV685Hom_ext (hz s k)⟩

theorem selectedV776Iso {C : Type} [Category.{0} C] {A B D : C}
    (i : A ⟶ B) (r : B ⟶ D) [Epi i] [IsIso (i ≫ r)] : IsIso r := by
  refine ⟨⟨inv (i ≫ r) ≫ i,?_,?_⟩⟩
  · apply (cancel_epi i).mp
    rw [← Category.assoc, ← Category.assoc, IsIso.hom_inv_id, Category.id_comp, Category.comp_id]
  · rw [Category.assoc,IsIso.inv_hom_id]

theorem selectedV776Anchor {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V)
    (ha : ∀ g : SelectedV658Generator, ∃ s k, IsIso ((x.val s k).app g.1)) :
    selectedV774Common P x y ↔ ∀ e, ∃ W i j, selectedV775Edge P x y e W i j := by
  constructor
  · intro h
    obtain ⟨W,i,j,he,_⟩ := (selectedV775Common P x y).mp h
    exact fun e => ⟨_,_,_,he e⟩
  · intro h
    obtain ⟨R,z,i,j,hi,hj⟩ := (selectedV776Lift P x y).mp h
    apply selectedV776Detect P x y z i j hi hj
    intro g
    obtain ⟨s,k,hk⟩ := ha g
    haveI := (selectedV756Stable i g.1).1
    haveI : IsIso (i.app g.1 ≫ (z.val s k).app g.1) := by
      have eq : i.app g.1 ≫ (z.val s k).app g.1 = (x.val s k).app g.1 :=
        congrArg (fun f : U ⟶ X s k => f.app g.1) (hi s k)
      rw [eq]
      exact hk
    haveI := selectedV776Iso (i.app g.1) ((z.val s k).app g.1)
    exact ⟨s,k,inferInstance⟩

theorem selectedV776Failure {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V)
    (he : ∀ e, ∃ W i j, selectedV775Edge P x y e W i j)
    (hn : ¬ selectedV774Common P x y) :
    ∃ T : C₅, ∃ z : selectedV739Cone P X d T, ∃ i : U ⟶ T,
      ∃ j : ∀ e, selectedV685Object V e ⟶ selectedV685Object T e,
      (∀ s k, i ≫ z.val s k = x.val s k) ∧
      (∀ s k e, j e ≫ (z.val s k).app e = (y.val s k).app e) ∧
      ∃ g : SelectedV658Generator, ¬ selectedV776Comm V T j g ∧
        ∀ s k, ¬ Mono ((selectedV685Outgoing F M g q).map ((z.val s k).app g.1)) := by
  obtain ⟨R,z,i,j,hi,hj⟩ := (selectedV776Lift P x y).mp he
  have bad : ¬ ∀ g, selectedV776Comm V R j g := by
    intro hc
    let v : V ⟶ R := ⟨j,hc⟩
    exact hn ⟨R,z,i,v,hi,fun s k => selectedV685Hom_ext (hj s k)⟩
  obtain ⟨g,hg⟩ := not_forall.mp bad
  exact ⟨R,z,i,j,hi,hj,g,hg,selectedV776Collision P y z j hj g hg⟩

#print axioms selectedV776Vertices
#print axioms selectedV776Lift
#print axioms selectedV776Comm
#print axioms selectedV776Match
#print axioms selectedV776Observe
#print axioms selectedV776Collision
#print axioms selectedV776Detect
#print axioms selectedV776Iso
#print axioms selectedV776Anchor
#print axioms selectedV776Failure
end
end KUOS.Architecture.QiC60SharedEdgeV776
