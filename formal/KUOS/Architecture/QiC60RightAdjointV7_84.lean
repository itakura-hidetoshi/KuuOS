import KUOS.Architecture.QiC60TerminalDiamondsV7_83

/-! Terminal projections, simultaneous incoming factors and the right adjoint.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV784
open KUOS.Architecture.QiC60SharedEdgeV783
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV782
open KUOS.Architecture.QiC60SharedEdgeV781
open KUOS.Architecture.QiC60SharedEdgeV780
open KUOS.Architecture.QiC60SharedEdgeV779
open KUOS.Architecture.QiC60SharedEdgeV778
open KUOS.Architecture.QiC60SharedEdgeV773
open KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV777
open KUOS.Architecture.QiC60SharedEdgeV776
open KUOS.Architecture.QiC60SharedEdgeV775
open KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV770
open KUOS.Architecture.QiC60SharedEdgeV769
open KUOS.Architecture.QiC60SharedEdgeV768
open KUOS.Architecture.QiC60SharedEdgeV767
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV762
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 96000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621



section Native
variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project

def selectedV784Read {r s : Rte} {f g h : Tri r s} (a : Four f g) (b : Four g h)
    (T : S f h) (x : (selectedV777At (.trans a b) T).carrier) :
    Σ W : S f g, W ⟶ (π₅ f g).obj ⟨a⟩ :=
  ⟨x.1.1,x.2.1.1⟩

def selectedV784Rel {r s : Rte} {f g : Tri r s} (a : Four f g) :
    (T U : S f g) → (selectedV777At a T).carrier → (selectedV777At a U).carrier → Prop :=
  match a with
  | .trans b c => fun T U x y => selectedV784Read b c T x = selectedV784Read b c U y
  | _ => fun _ _ _ _ => True

theorem selectedV784Put {r s : Rte} {f g : Tri r s} (a : Four f g)
    (T U : S f g) (i : T ⟶ (π₅ f g).obj ⟨a⟩) (j : U ⟶ (π₅ f g).obj ⟨a⟩)
    (l : Σ W : S f g, T ⟶ W) (m : Σ W : S f g, U ⟶ W) :
    selectedV784Rel a T U ((selectedV777At a T).put i l) ((selectedV777At a U).put j m) := by
  cases a <;> trivial

theorem selectedV784Act {r s : Rte} {f g : Tri r s} {a b : Four f g} (w : Five a b)
    (T U : S f g) (x : (selectedV777At a T).carrier) (y : (selectedV777At a U).carrier)
    (e : selectedV784Rel a T U x y) :
    selectedV784Rel b T U (selectedV777Act w T x) (selectedV777Act w U y) := by
  induction w
  case refl => exact e
  case trans u v iu iv => exact iv T U _ _ (iu T U x y e)
  case pre => trivial
  case post => trivial
  case vcomp f g h a a' b b' u v _ _ =>
    change selectedV784Read a b T x = selectedV784Read a b U y at e
    exact congrArg (fun z : Σ W : S f g, W ⟶ (π₅ f g).obj ⟨a⟩ =>
      (⟨z.1,z.2 ≫ step u⟩ : Σ W : S f g, W ⟶ (π₅ f g).obj ⟨a'⟩)) e
  all_goals exact selectedV784Put _ T U _ _ _ _

def selectedV784Cap {r s : Rte} {f g h k : Tri r s}
    {a : Four f g} {b : Four g h} {c : Four f k} {d : Four k h}
    (w : Five (.trans a b) (.trans c d)) :
    Σ W : S f k, W ⟶ (π₅ f k).obj ⟨c⟩ :=
  let T := (π₅ f h).obj ⟨.trans a b⟩
  selectedV784Read c d T (selectedV777Act w T
    ((selectedV777At (.trans a b) T).put (𝟙 T) ⟨T,𝟙 T⟩))

theorem selectedV784Factor {r s : Rte} {f g h k : Tri r s}
    {a : Four f g} {b b' : Four g h} {c c' : Four f k} {d : Four k h}
    (w : Five (.trans a b) (.trans c d)) (z : Five (.trans a b') (.trans c' d))
    (i : Five c c') (j : Five b b')
    (e : step w ≫ step (.vcomp i (.refl d)) = step (.vcomp (.refl a) j) ≫ step z) :
    selectedV778Contains (selectedV784Cap z).2 (step i) := by
  let T := (π₅ f h).obj ⟨.trans a b⟩
  let U := (π₅ f h).obj ⟨.trans a b'⟩
  let x := (selectedV777At (.trans a b) T).put (𝟙 T) ⟨T,𝟙 T⟩
  let y := (selectedV777At (.trans a b') U).put (𝟙 U) ⟨U,𝟙 U⟩
  have l : selectedV784Rel (.trans a b') U T y
      (selectedV777Act (.vcomp (.refl a) j) T x) := by
    change (⟨(π₅ f g).obj ⟨a⟩,𝟙 _⟩ : Σ W : S f g, W ⟶ (π₅ f g).obj ⟨a⟩) =
      ⟨(π₅ f g).obj ⟨a⟩,𝟙 _ ≫ step (.refl a)⟩
    rw [selectedV675Refl,Category.id_comp]
  have eq := selectedV777Read (.trans (.vcomp (.refl a) j) z) (.trans w (.vcomp i (.refl d)))
    ((selectedV675Comp _ _).trans (e.symm.trans (selectedV675Comp _ _).symm)) T
  have q := selectedV784Act z U T y _ l
  change selectedV784Cap z = selectedV784Read c' d T
    (selectedV777Act (.trans (.vcomp (.refl a) j) z) T x) at q
  rw [eq] at q
  have aux : ∀ t : Σ W : S f k, W ⟶ (π₅ f k).obj ⟨c'⟩,
      t = selectedV784Read c' d T (selectedV777Act (.trans w (.vcomp i (.refl d))) T x) →
      selectedV778Contains t.2 (step i) := by
    rintro _ rfl
    exact ⟨(selectedV784Cap w).2,rfl⟩
  exact aux _ q

theorem selectedV784Recover {r s : Rte} {f g h k : Tri r s}
    {a : Four f g} {b : Four g h} {c : Four f k} {d : Four k h}
    (w : Five (.trans a b) (.trans c d)) :
    selectedV778Contains (step w) ((selectedV675Left f k d).map (selectedV784Cap w).2) := by
  let T := (π₅ f h).obj ⟨.trans a b⟩
  let z := (selectedV777At (.trans a b) T).put (𝟙 T) ⟨T,𝟙 T⟩
  let x := selectedV777Act w T z
  have eq : (selectedV777At (.trans c d) T).read x = step w := by
    unfold x z
    rw [selectedV777Recover,(selectedV777At (.trans a b) T).recover,Category.id_comp]
  have split : ∀ y : (selectedV777At (.trans c d) T).carrier,
      selectedV778Contains ((selectedV777At (.trans c d) T).read y)
        ((selectedV675Left f k d).map (selectedV784Read c d T y).2) := by
    rintro ⟨⟨U,V⟩,⟨i,j⟩,l,m⟩
    refine ⟨l ≫ (selectedV675Right U.as.val h).map j,?_⟩
    exact (Category.assoc _ _ _).trans
      (congrArg (fun t => l ≫ t) (selectedV676Square f k h i j).symm)
  have out := split x
  rw [eq] at out
  exact out

theorem selectedV784Least {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H W : S f g} (d : ∀ i, R i ⟶ H) (w : W ⟶ H) (hw : selectedV780Fit d w) :
    ∃ V, ∃ t : V ⟶ H, selectedV780Fit d t ∧
      ∀ U, ∀ u : U ⟶ H, selectedV780Fit d u → selectedV778Contains u t := by
  obtain ⟨V,t,_,ht⟩ := selectedV780Reduce d w hw
  refine ⟨V,t,ht.1,?_⟩
  intro U u hu
  obtain ⟨B,v,⟨l,hl⟩,hv⟩ := selectedV780Reduce d u hu
  obtain ⟨e,he,_⟩ := selectedV783Unique d B V v t hv ht
  exact ⟨l ≫ e.hom,by rw [Category.assoc,he,hl]⟩
end Native

variable {a b : Fin 9}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag}
local notation "C₅" => SelectedV685Local L M q

theorem selectedV784Incidence {X Y : C₅} (u : X ⟶ Y) (k : SelectedV658Generator) :
    selectedV778Contains (selectedV784Cap (Y.squares k)).2 (u.app k.1) := by
  obtain ⟨i,hi⟩ := selectedV748Realize _ _ (u.app k.1)
  obtain ⟨j,hj⟩ := selectedV748Realize _ _ (u.app k.2.1)
  rw [← hi]
  apply selectedV784Factor (X.squares k) (Y.squares k) i j
  rw [← selectedV675LeftStep,← selectedV675RightStep,hi,hj]
  exact u.comm k

theorem selectedV784Build (Y : C₅) (W : ∀ e, SelectedV685At F G q e)
    (w : ∀ e, W e ⟶ selectedV685Object Y e)
    (bound : ∀ k : SelectedV658Generator,
      selectedV778Contains (selectedV784Cap (Y.squares k)).2 (w k.1)) :
    ∃ t : SelectedV685Squares L M q (fun e => (W e).as.val),
      ∃ u : (⟨fun e => (W e).as.val,t⟩ : C₅) ⟶ Y, ∀ e, u.app e = w e := by
  have build (k : SelectedV658Generator) :
      ∃ v : NativeV621Five (.trans (L.step k q) (W k.2.1).as.val)
          (.trans (W k.1).as.val (M.step k q)),
        selectedV675Step v ≫ (selectedV685Outgoing F M k q).map (w k.1) =
        (selectedV685Incoming L G k q).map (w k.2.1) ≫ selectedV685Square Y k := by
    obtain ⟨i,hi⟩ := bound k
    have hs : selectedV778Contains (selectedV685Square Y k)
        ((selectedV685Outgoing F M k q).map (selectedV784Cap (Y.squares k)).2) :=
      selectedV784Recover (Y.squares k)
    obtain ⟨j,hj⟩ := hs
    obtain ⟨v,hv⟩ := selectedV748Realize _ _
      ((selectedV685Incoming L G k q).map (w k.2.1) ≫ j ≫ (selectedV685Outgoing F M k q).map i)
    refine ⟨v,?_⟩
    rw [hv,Category.assoc,Category.assoc,← Functor.map_comp,hi,hj]
  choose t ht using build
  exact ⟨t,⟨w,ht⟩,fun _ => rfl⟩

theorem selectedV784Lift {T X Y : C₅} (u : T ⟶ Y) (v : X ⟶ Y)
    (h : ∀ e, selectedV778Contains (u.app e) (v.app e)) :
    ∃ l : T ⟶ X, l ≫ v = u := by
  choose l hl using h
  have hc (g : SelectedV658Generator) : selectedV776Comm T X l g := by
    unfold selectedV776Comm
    haveI : Mono ((selectedV685Outgoing F M g q).map (v.app g.1)) :=
      selectedV777AllMono _ _ _ _ _
    apply (cancel_mono ((selectedV685Outgoing F M g q).map (v.app g.1))).mp
    rw [Category.assoc,← Functor.map_comp,hl,u.comm,
      Category.assoc,v.comm,← Category.assoc,← Functor.map_comp,hl]
  exact ⟨⟨l,hc⟩,selectedV685Hom_ext hl⟩

theorem selectedV784Family {I : Type} (X : I → C₅) (Y : C₅) (r : ∀ i, X i ⟶ Y) :
    ∃ T : C₅, ∃ u : T ⟶ Y, ∀ i, ∃ l : T ⟶ X i, l ≫ r i = u := by
  have edge (e : Edge) : ∃ W : SelectedV685At F G q e, ∃ t : W ⟶ selectedV685Object Y e,
      selectedV780Fit (R := fun i => selectedV685Object (X i) e) (fun i => (r i).app e) t ∧
      ∀ U, ∀ u : U ⟶ selectedV685Object Y e,
        selectedV780Fit (R := fun i => selectedV685Object (X i) e) (fun i => (r i).app e) u →
        selectedV778Contains u t := by
    obtain ⟨k,rfl⟩ := selectedV695Coverage e
    exact selectedV784Least _ (selectedV784Cap (Y.squares k)).2
      (fun i => selectedV784Incidence (r i) k)
  choose W w hw hmin using edge
  obtain ⟨t,u,hu⟩ := selectedV784Build Y W w (fun k =>
    hmin k.1 _ _ (fun i => selectedV784Incidence (r i) k))
  refine ⟨_,u,fun i => selectedV784Lift u (r i) (fun e => ?_)⟩
  rw [hu]
  exact hw e i

variable (P : Polygon)
local notation "S₃" => Site.face P

theorem selectedV784Flag (X : ∀ s : Site, s ≤ S₃ → C₅) (d : SelectedV739Arrows P X)
    (Y : C₅) (r : ∀ s k, X s k ⟶ Y)
    (h : ∀ s t i k, d s t i k ≫ r t k = r s (le_trans i k)) :
    ∃ T, Nonempty (selectedV739Cone P X d T) := by
  obtain ⟨T,u,hu⟩ := selectedV784Family
    (fun v : {v : Dart // Site.vertex v ≤ S₃} => X (Site.vertex v.val) v.property)
    Y (fun v => r _ v.property)
  choose l hl using hu
  refine ⟨T,(selectedV774Vertices P X d T).mpr ⟨fun v k => l ⟨v,k⟩,?_⟩⟩
  intro s t i k v a₀ w b₀
  haveI := selectedV777Flag (r t k)
  apply (cancel_mono (r t k)).mp
  simp only [Category.assoc,h]
  exact (hl ⟨v,_⟩).trans (hl ⟨w,_⟩).symm
end Flag

variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B) (P : Polygon)
local notation "S₃" => Site.face P
local notation "H₃" => selectedV700Site (Site.face P)

theorem selectedV784Path (p : Quiver.Path A B)
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p)
    (d : SelectedV739Arrows P X) (Y : selectedV688Fibre H₃ p)
    (r : ∀ s k, X s k ⟶ Y)
    (h : ∀ s t i k, d s t i k ≫ r t k = r s (le_trans i k)) :
    ∃ W, Nonempty (selectedV739Cone P X d W) := by
  induction p with
  | nil => exact selectedV773Nil P X d
  | @cons U V p e ih =>
    apply (selectedV773Split A P p e X d).mpr
    exact ⟨ih (fun s k => (X s k).1) (fun s t i k => (d s t i k).1) Y.1
      (fun s k => (r s k).1) (fun s t i k => congrArg _root_.Prod.fst (h s t i k)),
      fun q => selectedV784Flag P (fun s k => (X s k).2 q)
        (fun s t i k => (d s t i k).2 q) (Y.2 q) (fun s k => (r s k).2 q)
        (fun s t i k => congrArg (fun m : X s (le_trans i k) ⟶ Y => m.2 q) (h s t i k))⟩

theorem selectedV784Transfer (p : Quiver.Path A B)
    (Z : ∀ s : Site, s ≤ S₃ → SelectedV688Space H₃ A B)
    (hz : ∀ s k, (Z s k).1 = p) (Y : SelectedV688Space H₃ A B) (hy : Y.1 = p)
    (d : SelectedV739Arrows P Z) (r : ∀ s k, Z s k ⟶ Y)
    (h : ∀ s t i k, d s t i k ≫ r t k = r s (le_trans i k)) :
    ∃ V, Nonempty (selectedV739Cone P Z d V) := by
  let J := CategoryTheory.Sigma.incl (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre H₃ l : Type)) p
  let ff := Functor.FullyFaithful.ofFullyFaithful J
  have lift (V : SelectedV688Space H₃ A B) (hv : V.1 = p) : ∃ x, J.obj x = V := by
    rcases V with ⟨l,x⟩
    change l = p at hv
    subst l
    exact ⟨x,rfl⟩
  obtain ⟨U,rfl⟩ := lift Y hy
  choose X hx using fun s k => lift (Z s k) (hz s k)
  have eq : (fun s k => J.obj (X s k)) = Z := funext fun s => funext (hx s)
  subst Z
  have c (s t : Site) (i : s ≤ t) (k : t ≤ S₃) :
      ff.preimage (d s t i k) ≫ ff.preimage (r t k) = ff.preimage (r s (le_trans i k)) := by
    letI := ff.faithful
    apply J.map_injective
    rw [Functor.map_comp,ff.map_preimage,ff.map_preimage,ff.map_preimage,h]
  obtain ⟨W,⟨l⟩⟩ := selectedV784Path A B P p X (fun s t i k => ff.preimage (d s t i k))
    U (fun s k => ff.preimage (r s k)) c
  exact ⟨J.obj W,⟨(selectedV739Pull P J ff X d W).symm l⟩⟩

theorem selectedV784Face : ∃ V, Nonempty (selectedV738Cone A B D P V) := by
  obtain ⟨p,hp,_⟩ := selectedV707Comparison A B D.family
    (fun i j k => Or.inl ⟨D.glue i j k⟩)
  let Z := fun (s : Site) (i : s ≤ S₃) => (selectedV706Restrict A B i).obj (D.family s)
  let d : SelectedV739Arrows P Z := fun s t i k =>
    (selectedV720Transport A B D.family i k).inv ≫ (selectedV706Restrict A B k).map (D.glue s t i)
  have c (s t : Site) (i : s ≤ t) (k : t ≤ S₃) :
      d s t i k ≫ D.glue t S₃ k = D.glue s S₃ (le_trans i k) := by
    unfold d
    rw [Category.assoc]
    exact (selectedV721Triangle A B D.family D.glue i k _).mp (D.coherent s t S₃ i k)
  exact selectedV784Transfer A B P p Z (fun s _ => hp s) (D.family S₃) (hp S₃)
    d (fun s k => D.glue s S₃ k) c

local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV784Entrance : Nonempty E₂ :=
  (selectedV772Entrance A B D).mpr (selectedV784Face A B D)

theorem selectedV784Connected : IsConnected E₂ :=
  (selectedV783Connected A B D).mpr (selectedV784Entrance A B D)

theorem selectedV784Terminal :
    ∃ T : E₂, selectedV743Normal A B D T ∧ Nonempty (CategoryTheory.Limits.IsTerminal T) :=
  selectedV772Terminal A B D (selectedV784Connected A B D)

theorem selectedV784Adjunction : ∃ G, Nonempty ((R₂) ⊣ G) :=
  (selectedV783Adjunction A B).mpr (selectedV784Entrance A B)

def selectedV784Right : SelectedV721Object A B ⥤ SelectedV688Space selectedV688GlobalH A B :=
  selectedV772Right A B (selectedV784Connected A B)

def selectedV784Adj : R₂ ⊣ selectedV784Right A B :=
  selectedV772Adj A B (selectedV784Connected A B)

theorem selectedV784Unit
    {X Y : SelectedV688Space selectedV688GlobalH A B} (f : X ⟶ Y) :
    f ≫ (selectedV784Adj A B).unit.app Y = (selectedV784Adj A B).unit.app X ≫ (selectedV784Right A B).map ((R₂).map f) :=
  (selectedV784Adj A B).unit.naturality f

theorem selectedV784Counit
    {X Y : SelectedV721Object A B} (f : X ⟶ Y) :
    (R₂).map ((selectedV784Right A B).map f) ≫ (selectedV784Adj A B).counit.app Y = (selectedV784Adj A B).counit.app X ≫ f :=
  (selectedV784Adj A B).counit.naturality f

theorem selectedV784Triangles
    (X : SelectedV688Space selectedV688GlobalH A B)
    (Y : SelectedV721Object A B) :
    (R₂).map ((selectedV784Adj A B).unit.app X) ≫ (selectedV784Adj A B).counit.app ((R₂).obj X) = 𝟙 ((R₂).obj X) ∧
    (selectedV784Adj A B).unit.app ((selectedV784Right A B).obj Y) ≫ (selectedV784Right A B).map ((selectedV784Adj A B).counit.app Y) = 𝟙 ((selectedV784Right A B).obj Y) :=
  ⟨(selectedV784Adj A B).left_triangle_components X,(selectedV784Adj A B).right_triangle_components Y⟩

#print axioms selectedV784Read
#print axioms selectedV784Rel
#print axioms selectedV784Put
#print axioms selectedV784Act
#print axioms selectedV784Cap
#print axioms selectedV784Factor
#print axioms selectedV784Recover
#print axioms selectedV784Least
#print axioms selectedV784Incidence
#print axioms selectedV784Build
#print axioms selectedV784Lift
#print axioms selectedV784Family
#print axioms selectedV784Flag
#print axioms selectedV784Path
#print axioms selectedV784Transfer
#print axioms selectedV784Face
#print axioms selectedV784Entrance
#print axioms selectedV784Connected
#print axioms selectedV784Terminal
#print axioms selectedV784Adjunction
#print axioms selectedV784Right
#print axioms selectedV784Adj
#print axioms selectedV784Unit
#print axioms selectedV784Counit
#print axioms selectedV784Triangles
end
end KUOS.Architecture.QiC60SharedEdgeV784
