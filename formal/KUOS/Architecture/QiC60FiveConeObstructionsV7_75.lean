import KUOS.Architecture.QiC60FlagConePairsV7_74

/-! Local flag cones, simultaneous Five squares and exact pair obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV775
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

theorem selectedV775Cone (X : ∀ s : Site, s ≤ S₅ → C₅) (d : SelectedV739Arrows P X)
    (T : C₅) :
    Nonempty (selectedV739Cone P X d T) ↔
    ∃ l : ∀ v : Dart, ∀ h : Site.vertex v ≤ S₅, ∀ e : Edge,
        selectedV685Object T e ⟶ selectedV685Object (X (Site.vertex v) h) e,
      (∀ v h (g : SelectedV658Generator),
        selectedV685Square T g ≫ (selectedV685Outgoing F M g q).map (l v h g.1) =
        (selectedV685Incoming L G g q).map (l v h g.2.1) ≫ selectedV685Square (X _ h) g) ∧
      ∀ (s t : Site) (h : s ≤ t) (k : t ≤ S₅)
        (v : Dart) (i : Site.vertex v ≤ s) (w : Dart) (j : Site.vertex w ≤ t) (e : Edge),
        (l v (le_trans i (le_trans h k)) e ≫ (d _ s i (le_trans h k)).app e) ≫ (d s t h k).app e =
          l w (le_trans j k) e ≫ (d _ t j k).app e := by
  rw [selectedV774Vertices P X d T]
  constructor
  · rintro ⟨l,hl⟩
    refine ⟨fun v h => (l v h).app,fun v h => (l v h).comm,?_⟩
    intro s t h k v i w j e
    exact congrArg (fun f : T ⟶ X t k => f.app e) (hl s t h k v i w j)
  · rintro ⟨l,hg,he⟩
    exact ⟨fun v h => ⟨l v h,hg v h⟩,fun s t h k v i w j =>
      selectedV685Hom_ext (he s t h k v i w j)⟩

section Pair
variable {U V T : SelectedV685Local L M q}

theorem selectedV775Residual {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (i : U ⟶ T) (j : V ⟶ T)
    (h : ∀ s k e, ∃ r : selectedV685Object T e ⟶ selectedV685Object (X s k) e,
      i.app e ≫ r = (x.val s k).app e ∧ j.app e ≫ r = (y.val s k).app e) :
    ∃! z : selectedV739Cone P X d T, (∀ s k, i ≫ z.val s k = x.val s k) ∧
      (∀ s k, j ≫ z.val s k = y.val s k) := by
  haveI := selectedV756Flag i
  have div (s : Site) (k : s ≤ S₅) : selectedV761Div i (x.val s k) := by
    apply (selectedV761FlagDiv i (x.val s k)).mpr
    intro e
    obtain ⟨r,hr,_⟩ := h s k e
    exact ⟨r,hr⟩
  choose l hl using div
  have hc : ∀ s t (u : s ≤ t) (k : t ≤ S₅), l s (le_trans u k) ≫ d s t u k = l t k := by
    intro s t u k
    apply (cancel_epi i).mp
    rw [← Category.assoc,hl,hl,x.property]
  refine ⟨⟨l,hc⟩,⟨hl,?_⟩,?_⟩
  · intro s k
    apply selectedV685Hom_ext
    intro e
    obtain ⟨r,hr,hs⟩ := h s k e
    haveI := (selectedV756Stable i e).1
    have eq : (l s k).app e = r := (cancel_epi (i.app e)).mp
      ((congrArg (fun f : U ⟶ X s k => f.app e) (hl s k)).trans hr.symm)
    change j.app e ≫ (l s k).app e = _
    rw [eq,hs]
  · intro z hz
    apply Subtype.ext
    funext s k
    exact (cancel_epi i).mp ((hz.1 s k).trans (hl s k).symm)

def selectedV775Edge {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (e : Edge) (W : SelectedV685At F G q e)
    (i : selectedV685Object U e ⟶ W) (j : selectedV685Object V e ⟶ W) : Prop :=
  ∀ s k, ∃ r : W ⟶ selectedV685Object (X s k) e,
    i ≫ r = (x.val s k).app e ∧ j ≫ r = (y.val s k).app e

def selectedV775Match (U V : C₅) (W : ∀ e, SelectedV685At F G q e)
    (i : ∀ e, selectedV685Object U e ⟶ W e) (j : ∀ e, selectedV685Object V e ⟶ W e)
    (g : SelectedV658Generator) : Prop :=
  ∃ t : NativeV621Five (.trans (L.step g q) (W g.2.1).as.val)
      (.trans (W g.1).as.val (M.step g q)),
    selectedV685Square U g ≫ (selectedV685Outgoing F M g q).map (i g.1) =
      (selectedV685Incoming L G g q).map (i g.2.1) ≫ selectedV675Step t ∧
    selectedV685Square V g ≫ (selectedV685Outgoing F M g q).map (j g.1) =
      (selectedV685Incoming L G g q).map (j g.2.1) ≫ selectedV675Step t

theorem selectedV775Common {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    selectedV774Common P x y ↔
    ∃ W : ∀ e, SelectedV685At F G q e,
      ∃ i : ∀ e, selectedV685Object U e ⟶ W e, ∃ j : ∀ e, selectedV685Object V e ⟶ W e,
        (∀ e, selectedV775Edge P x y e (W e) (i e) (j e)) ∧
        ∀ g, selectedV775Match U V W i j g := by
  constructor
  · rintro ⟨T,z,i,j,hi,hj⟩
    refine ⟨selectedV685Object T,i.app,j.app,?_,fun g => ⟨T.squares g,i.comm g,j.comm g⟩⟩
    intro e s k
    exact ⟨(z.val s k).app e,congrArg (fun f : U ⟶ X s k => f.app e) (hi s k),
      congrArg (fun f : V ⟶ X s k => f.app e) (hj s k)⟩
  · rintro ⟨W,i,j,he,hg⟩
    unfold selectedV775Match at hg
    choose t ht using hg
    let T : C₅ := ⟨fun e => (W e).as.val,t⟩
    let u : U ⟶ T := ⟨i,fun g => (ht g).1⟩
    let v : V ⟶ T := ⟨j,fun g => (ht g).2⟩
    obtain ⟨z,hz⟩ := (selectedV775Residual P x y u v (fun s k e => he e s k)).exists
    exact ⟨T,z,u,v,hz⟩

theorem selectedV775Obstruction {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    ¬ selectedV774Common P x y ↔
      (∃ e, ∀ W i j, ¬ selectedV775Edge P x y e W i j) ∨
      ((∀ e, ∃ W i j, selectedV775Edge P x y e W i j) ∧
        ∀ (W : ∀ e, SelectedV685At F G q e)
          (i : ∀ e, selectedV685Object U e ⟶ W e) (j : ∀ e, selectedV685Object V e ⟶ W e),
          (∀ e, selectedV775Edge P x y e (W e) (i e) (j e)) →
          ∃ g, ¬ selectedV775Match U V W i j g) := by
  classical
  rw [selectedV775Common P x y]
  constructor
  · intro h
    rcases Classical.em (∀ e, ∃ W i j, selectedV775Edge P x y e W i j) with he | he
    · refine Or.inr ⟨he,?_⟩
      intro W i j hw
      exact not_forall.mp (fun hg => h ⟨W,i,j,hw,hg⟩)
    · left
      obtain ⟨e,hn⟩ := not_forall.mp he
      exact ⟨e,fun W i j => fun h => hn ⟨W,i,j,h⟩⟩
  · rintro (⟨e,h⟩ | ⟨_,h⟩) ⟨W,i,j,he,hg⟩
    · exact h _ _ _ (he e)
    · obtain ⟨g,hg'⟩ := h W i j he
      exact hg' (hg g)

/-- A common source compatible with every leg rules out both obstructions. -/
theorem selectedV775Peak {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (f : T ⟶ U) (g : T ⟶ V)
    (h : ∀ s k, f ≫ x.val s k = g ≫ y.val s k) :
    selectedV774Common P x y := by
  let I := {s : Site // s ≤ S₅}
  letI : Nonempty I := ⟨⟨S₅,le_rfl⟩⟩
  let R := fun a : I => X a.val a.property
  let l : ∀ a : I, T ⟶ R a := fun a => f ≫ x.val a.val a.property
  obtain ⟨W,w,⟨i,hi⟩,⟨j,hj⟩,hw⟩ := selectedV771Flag f g R l
    (fun a => ⟨⟨x.val a.val a.property,rfl⟩,⟨y.val a.val a.property,(h _ _).symm⟩⟩)
  haveI := selectedV756Flag f
  haveI := selectedV756Flag g
  have fac (s : Site) (k : s ≤ S₅) :
      ∃ r : W ⟶ X s k, i ≫ r = x.val s k ∧ j ≫ r = y.val s k := by
    obtain ⟨r,hr⟩ := hw ⟨s,k⟩
    change w ≫ r = f ≫ x.val s k at hr
    refine ⟨r,?_,?_⟩
    · apply (cancel_epi f).mp
      rw [← Category.assoc,hi,hr]
    · apply (cancel_epi g).mp
      rw [← Category.assoc,hj,hr,h]
  apply Exists.elim (selectedV775Residual P x y i j (by
    intro s k e
    obtain ⟨r,hr,hs⟩ := fac s k
    exact ⟨r.app e,congrArg (fun u : U ⟶ X s k => u.app e) hr,
      congrArg (fun u : V ⟶ X s k => u.app e) hs⟩)).exists
  intro z hz
  exact ⟨W,z,i,j,hz⟩
end Pair

#print axioms selectedV775Cone
#print axioms selectedV775Residual
#print axioms selectedV775Edge
#print axioms selectedV775Match
#print axioms selectedV775Common
#print axioms selectedV775Obstruction
#print axioms selectedV775Peak
end
end KUOS.Architecture.QiC60SharedEdgeV775
