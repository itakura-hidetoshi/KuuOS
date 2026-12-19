import KUOS.Architecture.QiC60GenuineFaceConesV7_38

/-! Face terminality, flagwise filling and entrance adjunction. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV739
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
variable (A B : SelectedV688Vertex a b)



variable (D : SelectedV721Object A B)

local notation "R₉" => selectedV722Comparison A B

theorem selectedV739Coordinate {I : Type} {T : I → Type}
    (p : ∀ i, T i → Prop)
    (h : ∃! f : ∀ i, T i, ∀ i, p i (f i)) (i : I) : ∃! x, p i x := by
  classical
  obtain ⟨f,hf,u⟩ := h
  refine ⟨f i,hf i,?_⟩
  intro x hx
  have e : Function.update f i x = f := by
    apply u
    intro j
    by_cases hj : j = i
    · subst j
      rw [Function.update_self]
      exact hx
    · rw [Function.update_of_ne hj]
      exact hf j
  exact (Function.update_self i x f).symm.trans (congrFun e i)

theorem selectedV739All {G : SelectedV688Space selectedV688GlobalH A B}
    (r : (R₉).obj G ⟶ D)
    (hr : ∀ U, ∀ f : (R₉).obj U ⟶ D, ∃! g : U ⟶ G, (R₉).map g ≫ r = f)
    (U : SelectedV688Space selectedV688GlobalH A B)
    (l : ∀ P, selectedV738Cone A B D P (((R₉).obj U).family (Site.face P))) :
    ∃! m : ∀ P, ((R₉).obj U).family (Site.face P) ⟶ ((R₉).obj G).family (Site.face P),
      ∀ P s i, m P ≫ (selectedV738Extract A B D r P (selectedV727Zero A B G)).val s i =
        (l P).val s i := by
  have hu := selectedV727Zero A B U
  have hg := selectedV727Zero A B G
  obtain ⟨f,hf,_⟩ := selectedV738Realize A B D (X := (R₉).obj U) l hu
  obtain ⟨g,he,ug⟩ := hr U f
  refine ⟨fun P => ((R₉).map g).val (Site.face P),?_,?_⟩
  · intro P s i
    rw [← selectedV738Comp A B D hu hg, he]
    exact congrArg (fun c => c.val s i) (congrFun hf P)
  · intro m hm
    obtain ⟨u,eu,_⟩ := selectedV727Lift A B (X := (R₉).obj U) (Y := (R₉).obj G) hg m
    have e : u ≫ r = f := by
      apply (selectedV738Equiv A B D _ hu).injective
      change (fun P => selectedV738Extract A B D (u ≫ r) P hu) =
        (fun P => selectedV738Extract A B D f P hu)
      rw [hf]
      funext P
      apply Subtype.ext
      funext s i
      rw [selectedV738Comp A B D hu hg, eu P]
      exact hm P s i
    let F := selectedV723Full A B
    have eq := ug (F.preimage u) ((congrArg (fun w => w ≫ r) (F.map_preimage u)).trans e)
    rw [← eq, F.map_preimage]
    exact funext fun P => (eu P).symm

theorem selectedV739Terminal {G : SelectedV688Space selectedV688GlobalH A B}
    (r : (R₉).obj G ⟶ D)
    (hr : ∀ U, ∀ f : (R₉).obj U ⟶ D, ∃! g : U ⟶ G, (R₉).map g ≫ r = f)
    (P : Polygon) :
    selectedV738Terminal A B D P (selectedV738Extract A B D r P (selectedV727Zero A B G)) := by
  classical
  let Z := fun Q : Polygon => Σ V, selectedV738Cone A B D Q V
  let c : ∀ Q, Z Q := fun Q => ⟨_,selectedV738Extract A B D r Q (selectedV727Zero A B G)⟩
  have aux (z : ∀ Q, Z Q) :
      ∃! g : (z P).1 ⟶ (c P).1, ∀ s i, g ≫ (c P).2.val s i = (z P).2.val s i := by
    obtain ⟨U,hU⟩ := selectedV738Assemble A B D (fun Q => (z Q).1) (fun Q => (z Q).2)
    have e : (fun Q => ((R₉).obj U).family (Site.face Q)) = (fun Q => (z Q).1) := funext hU
    have h : ∀ l : ∀ Q, selectedV738Cone A B D Q (((R₉).obj U).family (Site.face Q)),
        ∃! g : ((R₉).obj U).family (Site.face P) ⟶ (c P).1,
          ∀ s i, g ≫ (c P).2.val s i = (l P).val s i := by
      intro l
      exact selectedV739Coordinate (T := fun Q => ((R₉).obj U).family (Site.face Q) ⟶ (c Q).1)
        (fun Q m => ∀ s i, m ≫ (c Q).2.val s i = (l Q).val s i)
        (selectedV739All A B D r hr U l) P
    let H := fun V : ∀ Q : Polygon, SelectedV688Space (selectedV700Site (Site.face Q)) A B =>
      ∀ l : ∀ Q, selectedV738Cone A B D Q (V Q),
        ∃! g : V P ⟶ (c P).1, ∀ s i, g ≫ (c P).2.val s i = (l P).val s i
    exact (Eq.mp (congrArg H e) h) (fun Q => (z Q).2)
  intro W l
  have h := aux (Function.update c P ⟨W,l⟩)
  rw [Function.update_self] at h
  exact h

theorem selectedV739Universal :
    (∃ G, ∃ r : (R₉).obj G ⟶ D, ∀ U, ∀ f : (R₉).obj U ⟶ D,
      ∃! g : U ⟶ G, (R₉).map g ≫ r = f) ↔
    ∀ P : Polygon, ∃ V, ∃ c : selectedV738Cone A B D P V,
      selectedV738Terminal A B D P c := by
  refine ⟨?_,selectedV738Universal A B D⟩
  rintro ⟨G,r,hr⟩ P
  exact ⟨_,_,selectedV739Terminal A B D r hr P⟩

theorem selectedV739Adjunction :
    (∃ G, Nonempty ((R₉) ⊣ G)) ↔
    ∀ Y : SelectedV721Object A B, ∀ P : Polygon, ∃ V, ∃ c : selectedV738Cone A B Y P V,
      selectedV738Terminal A B Y P c := by
  constructor
  · rintro ⟨G,⟨adj⟩⟩ Y
    apply (selectedV739Universal A B Y).mp
    refine ⟨G.obj Y,adj.counit.app Y,?_⟩
    intro U f
    refine ⟨adj.homEquiv U Y f,?_,?_⟩
    · exact (adj.homEquiv U Y).symm_apply_apply f
    · intro g hg
      exact (adj.homEquiv U Y).symm.injective
        (hg.trans ((adj.homEquiv U Y).symm_apply_apply f).symm)
  · intro h
    choose G r hr using fun Y => (selectedV739Universal A B Y).mpr (h Y)
    let b := fun (U : SelectedV688Space selectedV688GlobalH A B) (Y : SelectedV721Object A B) =>
      Equiv.ofBijective (fun g : U ⟶ G Y => (R₉).map g ≫ r Y)
        ⟨fun _ y e => (hr Y U ((R₉).map y ≫ r Y)).unique e rfl,
          fun f => (hr Y U f).exists⟩
    have he : ∀ U V Y (f : U ⟶ V) (g : (R₉).obj V ⟶ Y),
        (b U Y).symm ((R₉).map f ≫ g) = f ≫ (b V Y).symm g := by
      intro U V Y f g
      apply (b U Y).injective
      rw [Equiv.apply_symm_apply]
      change _ = (R₉).map (f ≫ (b V Y).symm g) ≫ r Y
      rw [Functor.map_comp,Category.assoc]
      exact congrArg (fun w => (R₉).map f ≫ w) ((b V Y).apply_symm_apply g).symm
    exact ⟨_,⟨Adjunction.adjunctionOfEquivRight (F := (R₉)) (G_obj := G)
      (fun U Y => (b U Y).symm) he⟩⟩

section Observers
variable {F G : SelectedV665Receiver a b} {M : SelectedV671Steps F} {N : SelectedV671Steps G}
variable {q : SelectedV623Flag} {W V : SelectedV685Local M N q}

theorem selectedV739Charge (u : W ⟶ V) (g : SelectedV658Generator) :
    selectedV695Charge _ _ (selectedV685Square W g) + selectedV685ComponentWeight u g.1 =
      selectedV695Charge _ _ (selectedV685Square V g) := by
  have h := congrArg (fun k => selectedV695Charge _ _ k) (u.comm g)
  simp only [selectedV685Incoming,selectedV685Outgoing,selectedV695ChargeComp,
    selectedV695Left,selectedV695Right,Nat.zero_add] at h
  exact h

theorem selectedV739Bounds (u : W ⟶ V) (g : SelectedV658Generator) :
    selectedV685ComponentWeight u g.1 ≤ selectedV695Charge _ _ (selectedV685Square V g) ∧
    selectedV695Charge _ _ (selectedV685Square W g) ≤ selectedV695Charge _ _ (selectedV685Square V g) ∧
    selectedV685SquareWeight V g + selectedV695Charge _ _ (selectedV685Square W g) ≤
      selectedV685SquareWeight W g + selectedV695Charge _ _ (selectedV685Square V g) := by
  have h := selectedV739Charge u g
  have k := selectedV685Balance u g
  omega

theorem selectedV739Common {I : Type} (X : I → SelectedV685Local M N q)
    (l : ∀ i, W ⟶ X i) (g : SelectedV658Generator) (i j : I) :
    selectedV695Charge _ _ (selectedV685Square W g) ≤
      min (selectedV695Charge _ _ (selectedV685Square (X i) g))
        (selectedV695Charge _ _ (selectedV685Square (X j) g)) :=
  le_min (selectedV739Bounds (l i) g).2.1 (selectedV739Bounds (l j) g).2.1

end Observers

section Splitting
variable (P : Polygon)
local notation "S₉" => Site.face P
local notation "H₉" => selectedV700Site (Site.face P)

abbrev SelectedV739Arrows {C : Type} [Category.{0} C] (X : ∀ s : Site, s ≤ S₉ → C) :=
  ∀ (s t : Site) (h : s ≤ t) (k : t ≤ S₉), X s (le_trans h k) ⟶ X t k

def selectedV739Cone {C : Type} [Category.{0} C] (X : ∀ s : Site, s ≤ S₉ → C)
    (d : SelectedV739Arrows P X) (V : C) :=
  {l : ∀ s i, V ⟶ X s i // ∀ s t h k, l s (le_trans h k) ≫ d s t h k = l t k}

def selectedV739Split {U V : SelectedV688Vertex a b}
    (p : Quiver.Path A U) (e : U ⟶ V)
    (X : ∀ s : Site, s ≤ S₉ → selectedV688Fibre H₉ (p.cons e))
    (d : SelectedV739Arrows P X) (W : selectedV688Fibre H₉ (p.cons e)) :
    selectedV739Cone P X d W ≃
      selectedV739Cone P (C := selectedV688Fibre H₉ p)
        (fun s i => (X s i).1) (fun s t h k => (d s t h k).1) W.1 ×
      (∀ q : SelectedV623Over S₉, selectedV739Cone P (C := SelectedV685Local U.steps V.steps q.val)
        (fun s i => (X s i).2 q) (fun s t h k => (d s t h k).2 q) (W.2 q)) where
  toFun l :=
    (⟨fun s i => (l.val s i).1, fun s t h k => congrArg _root_.Prod.fst (l.property s t h k)⟩,
      fun q => ⟨fun s i => (l.val s i).2 q,
        fun s t h k => congrFun (congrArg _root_.Prod.snd (l.property s t h k)) q⟩)
  invFun m :=
    ⟨fun s i => (m.1.val s i,fun q => (m.2 q).val s i),
      fun s t h k => _root_.Prod.ext (m.1.property s t h k)
        (funext fun q => (m.2 q).property s t h k)⟩
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV739Nil
    (X : ∀ s : Site, s ≤ S₉ → Discrete PUnit) (d : SelectedV739Arrows P X)
    (W : Discrete PUnit) : ∃! _l : selectedV739Cone P X d W, True := by
  refine ⟨⟨fun s i => eqToHom (Subsingleton.elim W (X s i)),
    fun _ _ _ _ => Subsingleton.elim _ _⟩,trivial,?_⟩
  intro l _
  exact Subtype.ext (funext fun _ => funext fun _ => Subsingleton.elim _ _)

def selectedV739Pull {C E : Type} [Category.{0} C] [Category.{0} E]
    (J : C ⥤ E) (ff : J.FullyFaithful) (X : ∀ s : Site, s ≤ S₉ → C)
    (d : SelectedV739Arrows P (fun s i => J.obj (X s i))) (W : C) :
    selectedV739Cone P (fun s i => J.obj (X s i)) d (J.obj W) ≃
      selectedV739Cone P X (fun s t h k => ff.preimage (d s t h k)) W where
  toFun l := ⟨fun s i => ff.preimage (l.val s i), by
    intro s t h k
    letI := ff.faithful
    apply J.map_injective
    rw [Functor.map_comp,ff.map_preimage,ff.map_preimage,ff.map_preimage]
    exact l.property s t h k⟩
  invFun m := ⟨fun s i => J.map (m.val s i), by
    intro s t h k
    have e := congrArg J.map (m.property s t h k)
    rw [Functor.map_comp,ff.map_preimage] at e
    exact e⟩
  left_inv l := Subtype.ext (funext fun s => funext fun i => ff.map_preimage (l.val s i))
  right_inv m := Subtype.ext (funext fun s => funext fun i => ff.preimage_map (m.val s i))

theorem selectedV739Reduce (p : Quiver.Path A B)
    (hp : ∀ s, (D.family s).1 = p) :
    ∃ X : ∀ s : Site, s ≤ S₉ → selectedV688Fibre H₉ p, ∃ d : SelectedV739Arrows P X,
      ∀ W : selectedV688Fibre H₉ p, Nonempty
        (selectedV738Cone A B D P ⟨p,W⟩ ≃ selectedV739Cone P X d W) := by
  let J := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₉ r : Type)) p
  let ff := Functor.FullyFaithful.ofFullyFaithful J
  let Y := fun (s : Site) (i : s ≤ S₉) => (selectedV706Restrict A B i).obj (D.family s)
  have aux (s : Site) (i : s ≤ S₉) : ∃ x, J.obj x = Y s i := by
    have e : (Y s i).1 = p := hp s
    generalize Y s i = y at e ⊢
    rcases y with ⟨r,w⟩
    change r = p at e
    subst r
    exact ⟨w,rfl⟩
  choose X hx using aux
  have eq : (fun s i => J.obj (X s i)) = Y := funext fun s => funext (hx s)
  have red (Z : ∀ s : Site, s ≤ S₉ → SelectedV688Space H₉ A B)
      (ez : (fun s i => J.obj (X s i)) = Z) (m : SelectedV739Arrows P Z) :
      ∃ d : SelectedV739Arrows P X, ∀ W, Nonempty
        (selectedV739Cone P Z m (J.obj W) ≃ selectedV739Cone P X d W) := by
    subst Z
    exact ⟨_,fun W => ⟨selectedV739Pull P J ff X m W⟩⟩
  exact ⟨X,red Y eq (fun s t h k => (selectedV720Transport A B D.family h k).inv ≫
    (selectedV706Restrict A B k).map (D.glue s t h))⟩
end Splitting

#print axioms selectedV739Coordinate
#print axioms selectedV739All
#print axioms selectedV739Terminal
#print axioms selectedV739Universal
#print axioms selectedV739Adjunction
#print axioms selectedV739Charge
#print axioms selectedV739Bounds
#print axioms selectedV739Common
#print axioms SelectedV739Arrows
#print axioms selectedV739Cone
#print axioms selectedV739Split
#print axioms selectedV739Nil
#print axioms selectedV739Pull
#print axioms selectedV739Reduce
end
end KUOS.Architecture.QiC60SharedEdgeV739
