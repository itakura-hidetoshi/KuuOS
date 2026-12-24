import KUOS.Architecture.QiC60FaceComponentsV7_73

/-! Vertex tests and common cones along genuine C60 paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV773
open KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV740
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)


section Fibre
variable (P : Polygon)
local notation "S₃" => Site.face P
local notation "H₃" => selectedV700Site (Site.face P)


section General
variable {C : Type} [Category.{0} C]
variable {U V W : C}

def selectedV774Common {X : ∀ s : Site, s ≤ Site.face P → C}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U) (y : selectedV739Cone P X d V) : Prop :=
  ∃ T, ∃ z : selectedV739Cone P X d T, ∃ i : U ⟶ T, ∃ j : V ⟶ T,
    (∀ s h, i ≫ z.val s h = x.val s h) ∧ (∀ s h, j ≫ z.val s h = y.val s h)

theorem selectedV774Vertices (Z : ∀ s : Site, s ≤ S₃ → C) (m : SelectedV739Arrows P Z)
    (T : C) :
    Nonempty (selectedV739Cone P Z m T) ↔
      ∃ l : ∀ v : Dart, ∀ i : Site.vertex v ≤ S₃, T ⟶ Z (Site.vertex v) i,
        ∀ (s t : Site) (h : s ≤ t) (k : t ≤ S₃)
          (v : Dart) (a : Site.vertex v ≤ s) (w : Dart) (b : Site.vertex w ≤ t),
          (l v (le_trans a (le_trans h k)) ≫ m _ s a (le_trans h k)) ≫ m s t h k =
            l w (le_trans b k) ≫ m _ t b k := by
  constructor
  · rintro ⟨c⟩
    refine ⟨fun v i => c.val (Site.vertex v) i,?_⟩
    intro s t h k v a w b
    rw [c.property _ s a (le_trans h k), c.property s t h k, c.property _ t b k]
  · rintro ⟨l,hl⟩
    choose v hv using selectedV736Cover
    exact ⟨⟨fun s i => l (v s) (le_trans (hv s) i) ≫ m _ s (hv s) i,
      fun s t h k => hl s t h k (v s) (hv s) (v t) (hv t)⟩⟩

theorem selectedV774Factor {X : ∀ s : Site, s ≤ Site.face P → C}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (z : selectedV739Cone P X d W) (i : U ⟶ W) :
    (∀ s h, i ≫ z.val s h = x.val s h) ↔
      ∀ v : Dart, ∀ h : Site.vertex v ≤ S₃,
        i ≫ z.val (Site.vertex v) h = x.val (Site.vertex v) h := by
  constructor
  · exact fun f v h => f _ h
  · intro f s h
    obtain ⟨v,k⟩ := selectedV736Cover s
    rw [← z.property _ s k h, ← x.property _ s k h, ← Category.assoc, f v]

theorem selectedV774VertexPair {X : ∀ s : Site, s ≤ Site.face P → C}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    selectedV774Common P x y ↔
      ∃ T, ∃ z : selectedV739Cone P X d T, ∃ i : U ⟶ T, ∃ j : V ⟶ T,
        (∀ v : Dart, ∀ h : Site.vertex v ≤ S₃,
          i ≫ z.val (Site.vertex v) h = x.val (Site.vertex v) h) ∧
        (∀ v : Dart, ∀ h : Site.vertex v ≤ S₃,
          j ≫ z.val (Site.vertex v) h = y.val (Site.vertex v) h) :=
  exists_congr fun _ => exists_congr fun z => exists_congr fun i => exists_congr fun j =>
    and_congr (selectedV774Factor P x z i) (selectedV774Factor P y z j)

theorem selectedV774Pull {E : Type} [Category.{0} E] (J : C ⥤ E) (ff : J.FullyFaithful)
    (Z : ∀ s : Site, s ≤ S₃ → C)
    (m : SelectedV739Arrows P (fun s i => J.obj (Z s i)))
    (cover : ∀ T, selectedV739Cone P (fun s i => J.obj (Z s i)) m T → ∃ L, J.obj L = T)
    (x : selectedV739Cone P (fun s i => J.obj (Z s i)) m (J.obj U))
    (y : selectedV739Cone P (fun s i => J.obj (Z s i)) m (J.obj V)) :
    selectedV774Common P x y ↔
      selectedV774Common P (selectedV739Pull P J ff Z m U x) (selectedV739Pull P J ff Z m V y) := by
  letI := ff.faithful
  constructor
  · rintro ⟨T,z,i,j,hi,hj⟩
    obtain ⟨L,h⟩ := cover T z
    subst T
    refine ⟨L,selectedV739Pull P J ff Z m L z,ff.preimage i,ff.preimage j,?_,?_⟩
    · intro s k
      change ff.preimage i ≫ ff.preimage (z.val s k) = ff.preimage (x.val s k)
      apply J.map_injective
      rw [Functor.map_comp,ff.map_preimage,ff.map_preimage,ff.map_preimage,hi]
    · intro s k
      change ff.preimage j ≫ ff.preimage (z.val s k) = ff.preimage (y.val s k)
      apply J.map_injective
      rw [Functor.map_comp,ff.map_preimage,ff.map_preimage,ff.map_preimage,hj]
  · rintro ⟨T,z,i,j,hi,hj⟩
    refine ⟨J.obj T,(selectedV739Pull P J ff Z m T).symm z,J.map i,J.map j,?_,?_⟩
    · intro s k
      change J.map i ≫ J.map (z.val s k) = x.val s k
      have e : i ≫ z.val s k = ff.preimage (x.val s k) := hi s k
      rw [← Functor.map_comp,e,ff.map_preimage]
    · intro s k
      change J.map j ≫ J.map (z.val s k) = y.val s k
      have e : j ≫ z.val s k = ff.preimage (y.val s k) := hj s k
      rw [← Functor.map_comp,e,ff.map_preimage]
end General

theorem selectedV774Nil (X : ∀ s : Site, s ≤ S₃ → Discrete PUnit)
    (d : SelectedV739Arrows P X) {U V : Discrete PUnit}
    (x : selectedV739Cone P X d U) (y : selectedV739Cone P X d V) :
    selectedV774Common P x y :=
  ⟨U,x,𝟙 U,eqToHom (Subsingleton.elim V U),fun _ _ => Subsingleton.elim _ _,
    fun _ _ => Subsingleton.elim _ _⟩

theorem selectedV774Split {U V : SelectedV688Vertex a b}
    (p : Quiver.Path A U) (e : U ⟶ V)
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ (p.cons e))
    (d : SelectedV739Arrows P X) {L M : selectedV688Fibre H₃ (p.cons e)}
    (x : selectedV739Cone P X d L) (y : selectedV739Cone P X d M) :
    selectedV774Common P x y ↔
      selectedV774Common P (selectedV739Split A P p e X d L x).1
        (selectedV739Split A P p e X d M y).1 ∧
      ∀ q : SelectedV623Over S₃, selectedV774Common P
        ((selectedV739Split A P p e X d L x).2 q)
        ((selectedV739Split A P p e X d M y).2 q) := by
  constructor
  · rintro ⟨T,z,i,j,hi,hj⟩
    let w := selectedV739Split A P p e X d T z
    exact ⟨⟨T.1,w.1,i.1,j.1,fun s h => congrArg _root_.Prod.fst (hi s h),
      fun s h => congrArg _root_.Prod.fst (hj s h)⟩,
      fun q => ⟨T.2 q,w.2 q,i.2 q,j.2 q,
        fun s h => congrFun (congrArg _root_.Prod.snd (hi s h)) q,
        fun s h => congrFun (congrArg _root_.Prod.snd (hj s h)) q⟩⟩
  · rintro ⟨⟨T,z,i,j,hi,hj⟩,h⟩
    unfold selectedV774Common at h
    choose W w u v hw using h
    refine ⟨(T,W),(selectedV739Split A P p e X d (T,W)).symm (z,w),
      (i,u),(j,v),?_,?_⟩
    · intro s k
      exact _root_.Prod.ext (hi s k) (funext fun q => (hw q).1 s k)
    · intro s k
      exact _root_.Prod.ext (hj s k) (funext fun q => (hw q).2 s k)

theorem selectedV774Reduce (p : Quiver.Path A B)
    (hp : ∀ s, (D.family s).1 = p) :
    ∃ X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p, ∃ d : SelectedV739Arrows P X,
    ∃ F : ∀ W : selectedV688Fibre H₃ p,
      selectedV738Cone A B D P ⟨p,W⟩ ≃ selectedV739Cone P X d W,
    ∀ L M, ∀ x : selectedV738Cone A B D P ⟨p,L⟩, ∀ y : selectedV738Cone A B D P ⟨p,M⟩,
      selectedV773Common A B D P x y ↔ selectedV774Common P (F L x) (F M y) := by
  let J := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₃ r : Type)) p
  let ff := Functor.FullyFaithful.ofFullyFaithful J
  let Y := fun (s : Site) (i : s ≤ S₃) => (selectedV706Restrict A B i).obj (D.family s)
  have aux (s : Site) (i : s ≤ S₃) : ∃ x, J.obj x = Y s i := by
    have e : (Y s i).1 = p := hp s
    generalize Y s i = y at e ⊢
    rcases y with ⟨r,w⟩
    change r = p at e
    subst r
    exact ⟨w,rfl⟩
  choose X hx using aux
  have eq : (fun s i => J.obj (X s i)) = Y := funext fun s => funext (hx s)
  have red (Z : ∀ s : Site, s ≤ S₃ → SelectedV688Space H₃ A B)
      (ez : (fun s i => J.obj (X s i)) = Z) (m : SelectedV739Arrows P Z) :
      ∃ d : SelectedV739Arrows P X,
      ∃ F : ∀ W, selectedV739Cone P Z m (J.obj W) ≃ selectedV739Cone P X d W,
      ∀ L M, ∀ x : selectedV739Cone P Z m (J.obj L), ∀ y : selectedV739Cone P Z m (J.obj M),
        selectedV774Common P x y ↔ selectedV774Common P (F L x) (F M y) := by
    subst Z
    have cover : ∀ T, selectedV739Cone P (fun s i => J.obj (X s i)) m T → ∃ L, J.obj L = T := by
      rintro ⟨r,w⟩ z
      have e : r = p := selectedV688ShapeHom H₃ (z.val S₃ le_rfl)
      subst r
      exact ⟨w,rfl⟩
    exact ⟨_,selectedV739Pull P J ff X m,fun _ _ x y => selectedV774Pull P J ff X m cover x y⟩
  exact ⟨X,red Y eq (fun s t h k => (selectedV720Transport A B D.family h k).inv ≫
    (selectedV706Restrict A B k).map (D.glue s t h))⟩

theorem selectedV774Directed (p : Quiver.Path A B) (hp : ∀ s, (D.family s).1 = p) :
    ∃ X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p, ∃ d : SelectedV739Arrows P X,
      ((∃ V, Nonempty (selectedV738Cone A B D P V)) ↔
        ∃ W, Nonempty (selectedV739Cone P X d W)) ∧
      (selectedV773Directed A B D P ↔
        ∀ L M, ∀ x : selectedV739Cone P X d L, ∀ y : selectedV739Cone P X d M,
          selectedV774Common P x y) := by
  obtain ⟨X,d,F,hF⟩ := selectedV774Reduce A B D P p hp
  have shape {V} (c : selectedV738Cone A B D P V) : V.1 = p :=
    (selectedV688ShapeHom H₃ (c.val S₃ le_rfl)).trans (hp S₃)
  refine ⟨X,d,⟨?_,?_⟩,⟨?_,?_⟩⟩
  · rintro ⟨⟨r,w⟩,⟨c⟩⟩
    have e : r = p := shape c
    subst r
    exact ⟨w,⟨F w c⟩⟩
  · rintro ⟨w,⟨c⟩⟩
    exact ⟨⟨p,w⟩,⟨(F w).symm c⟩⟩
  · intro h L M x y
    have t := (hF L M ((F L).symm x) ((F M).symm y)).mp (h _ _ _ _)
    rw [Equiv.apply_symm_apply,Equiv.apply_symm_apply] at t
    exact t
  · rintro h ⟨r,u⟩ ⟨s,v⟩ x y
    have e : r = p := shape x
    have f : s = p := shape y
    subst r
    subst s
    exact (hF u v x y).mpr (h _ _ _ _)
end Fibre

#print axioms selectedV774Common
#print axioms selectedV774Vertices
#print axioms selectedV774Factor
#print axioms selectedV774VertexPair
#print axioms selectedV774Pull
#print axioms selectedV774Nil
#print axioms selectedV774Split
#print axioms selectedV774Reduce
#print axioms selectedV774Directed
end
end KUOS.Architecture.QiC60SharedEdgeV774
