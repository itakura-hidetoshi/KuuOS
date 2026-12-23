import KUOS.Architecture.QiC60FiveIncidenceBarrierV7_65

/-! Simultaneous incidence interpolation in flag, path and face categories.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV766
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



section General
variable {C : Type} [Category.{0} C] {X Y Z T : C}

theorem selectedV766Trans {a : X ⟶ Y} {b : X ⟶ Z} {c : X ⟶ T}
    (h : selectedV761Div a b) (k : selectedV761Div b c) : selectedV761Div a c := by
  obtain ⟨i,hi⟩ := h
  obtain ⟨j,hj⟩ := k
  exact ⟨i ≫ j,by rw [← Category.assoc,hi,hj]⟩

def selectedV766Between {I : Type} (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → C) (l : ∀ i, X ⟶ R i) : Prop :=
  ∃ (W : C) (w : X ⟶ W), selectedV761Div f w ∧ selectedV761Div g w ∧
    ∀ i, selectedV761Div w (l i)

end General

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
open scoped Classical

theorem selectedV766Recover {r s : Rte} {f g h k : Tri r s}
    {a : Four f g} {b : Four g h} {c : Four f k} {d : Four k h}
    (w : Five (.trans a b) (.trans c d)) :
    selectedV761Div ((selectedV675Right a h).map (selectedV765Cap w).2) (step w) := by
  let T := (π₅ f h).obj ⟨.trans c d⟩
  let z := (selectedV755At (.trans c d) T).put (𝟙 _)
  let x := selectedV755Act w T z
  have eq : (selectedV755At (.trans a b) T).read x = step w := by
    unfold x z
    rw [selectedV755Recover,(selectedV755At (.trans c d) T).recover,Category.comp_id]
  have split : ∀ y : (selectedV755At (.trans a b) T).carrier,
      selectedV761Div ((selectedV675Right a h).map (selectedV765Read a b T y).2)
        ((selectedV755At (.trans a b) T).read y) := by
    rintro ⟨⟨U,V⟩,⟨i,j⟩,l⟩
    refine ⟨(selectedV675Left f g V.as.val).map i ≫ l,?_⟩
    exact (Category.assoc _ _ _).symm.trans
      (congrArg (fun t => t ≫ l) (selectedV676Square f g h i j).symm)
  have out := split x
  rw [eq] at out
  exact out

end Native

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
variable {I : Type}

section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y Z : SelectedV685Local L M q}

theorem selectedV766Build (X : SelectedV685Local L M q)
    (W : ∀ e, SelectedV685At F G q e) (w : ∀ e, selectedV685Object X e ⟶ W e)
    (bound : ∀ k : SelectedV658Generator,
      selectedV761Div (w k.2.1) (selectedV765Cap (X.squares k)).2) :
    ∃ t : SelectedV685Squares L M q (fun e => (W e).as.val),
      ∃ u : X ⟶ (⟨fun e => (W e).as.val,t⟩ : SelectedV685Local L M q), ∀ e, u.app e = w e := by
  have build (k : SelectedV658Generator) :
      ∃ v : NativeV621Five (.trans (L.step k q) (W k.2.1).as.val)
          (.trans (W k.1).as.val (M.step k q)),
        selectedV685Square X k ≫ (selectedV685Outgoing F M k q).map (w k.1) =
        (selectedV685Incoming L G k q).map (w k.2.1) ≫ selectedV675Step v := by
    obtain ⟨i,hi⟩ := bound k
    have hs : selectedV761Div
        ((selectedV685Incoming L G k q).map (selectedV765Cap (X.squares k)).2)
        (selectedV685Square X k) := selectedV766Recover (X.squares k)
    obtain ⟨j,hj⟩ := hs
    obtain ⟨v,hv⟩ := selectedV748Realize _ _
      ((selectedV685Incoming L G k q).map i ≫ j ≫ (selectedV685Outgoing F M k q).map (w k.1))
    refine ⟨v,?_⟩
    rw [hv,← Category.assoc,← Functor.map_comp,hi,← Category.assoc,hj]
  choose t ht using build
  exact ⟨t,⟨w,ht⟩,fun _ => rfl⟩

theorem selectedV766Joint (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV765Join f g ↔
      ∃ (W : ∀ e, SelectedV685At F G q e) (w : ∀ e, selectedV685Object X e ⟶ W e),
        (∀ e, selectedV761Div (f.app e) (w e) ∧ selectedV761Div (g.app e) (w e)) ∧
        ∀ k : SelectedV658Generator, selectedV761Div (w k.2.1) (selectedV765Cap (X.squares k)).2 := by
  constructor
  · rintro ⟨T,i,j,h⟩
    exact ⟨selectedV685Object T,(f ≫ i).app,fun e =>
      ⟨⟨i.app e,rfl⟩,⟨j.app e,(congrArg (fun t : X ⟶ T => t.app e) h).symm⟩⟩,selectedV765Incidence (f ≫ i)⟩
  · rintro ⟨W,w,h,bound⟩
    obtain ⟨t,u,hu⟩ := selectedV766Build X W w bound
    obtain ⟨i,hi⟩ := (selectedV761FlagDiv f u).mpr (fun e => by rw [hu]; exact (h e).1)
    obtain ⟨j,hj⟩ := (selectedV761FlagDiv g u).mpr (fun e => by rw [hu]; exact (h e).2)
    exact ⟨_,i,j,hi.trans hj.symm⟩

theorem selectedV766Flag [Nonempty I] (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → SelectedV685Local L M q) (l : ∀ i, X ⟶ R i) :
    selectedV766Between f g R l ↔ ∀ e,
      selectedV766Between (f.app e) (g.app e) (fun i => selectedV685Object (R i) e)
        (fun i => (l i).app e) := by
  constructor
  · rintro ⟨W,w,hf,hg,h⟩ e
    exact ⟨_,w.app e,(selectedV761FlagDiv f w).mp hf e,(selectedV761FlagDiv g w).mp hg e,
      fun i => (selectedV761FlagDiv w (l i)).mp (h i) e⟩
  · intro h
    unfold selectedV766Between at h
    choose W w hw using h
    obtain ⟨i⟩ := ‹Nonempty I›
    have bound := fun k : SelectedV658Generator =>
      selectedV766Trans ((hw k.2.1).2.2 i) (selectedV765Incidence (l i) k)
    obtain ⟨t,u,hu⟩ := selectedV766Build X W w bound
    refine ⟨_,u,(selectedV761FlagDiv f u).mpr ?_,(selectedV761FlagDiv g u).mpr ?_,?_⟩
    · intro e
      rw [hu]
      exact (hw e).1
    · intro e
      rw [hu]
      exact (hw e).2.1
    · intro j
      apply (selectedV761FlagDiv u (l j)).mpr
      intro e
      rw [hu]
      exact (hw e).2.2 j

end Flag

section Site
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

def selectedV766At {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {X Y Z : selectedV688Fibre Hₛ p} → (X ⟶ Y) → (X ⟶ Z) →
    (R : I → selectedV688Fibre Hₛ p) → (∀ i, X ⟶ R i) →
    Nat → SelectedV623Over s → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _, _, _ => True
  | _, .cons _ _, _, _, _, f, g, R, l, 0, q, e =>
    selectedV766Between ((f.2 q).app e) ((g.2 q).app e)
      (fun i => selectedV685Object ((R i).2 q) e) (fun i => ((l i).2 q).app e)
  | _, .cons p _, _, _, _, f, g, R, l, n+1, q, e =>
    selectedV766At p f.1 g.1 (fun i => (R i).1) (fun i => (l i).1) n q e

theorem selectedV766Path [Nonempty I] (p : Quiver.Path A B)
    (X Y Z : selectedV688Fibre Hₛ p) (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → selectedV688Fibre Hₛ p) (l : ∀ i, X ⟶ R i) :
    selectedV766Between f g R l ↔ ∀ n q e, selectedV766At s p f g R l n q e := by
  induction p with
  | nil =>
    have iso := (selectedV699Factors Hₛ Quiver.Path.nil X Y f).mpr trivial
    have iso' := (selectedV699Factors Hₛ Quiver.Path.nil X Z g).mpr trivial
    exact ⟨fun _ _ _ _ => trivial,fun _ => ⟨Y,f,selectedV761Iso f f iso,
      selectedV761Iso g f iso',fun i => selectedV761Iso f (l i) iso⟩⟩
  | @cons U V p d ih =>
    constructor
    · rintro ⟨W,w,⟨i,hi⟩,⟨j,hj⟩,h⟩ n q e
      cases n with
      | zero =>
        refine (selectedV766Flag (L := U.steps) (M := V.steps) (f.2 q) (g.2 q)
          (fun a => (R a).2 q) (fun a => (l a).2 q )).mp ?_ e
        refine ⟨_,w.2 q,⟨i.2 q,?_⟩,⟨j.2 q,?_⟩,?_⟩
        · exact congrArg (fun t : X ⟶ W => t.2 q) hi
        · exact congrArg (fun t : X ⟶ W => t.2 q) hj
        · intro a
          obtain ⟨k,hk⟩ := h a
          exact ⟨k.2 q,congrArg (fun t : X ⟶ R a => t.2 q) hk⟩
      | succ n =>
        refine (ih X.1 Y.1 Z.1 f.1 g.1 (fun a => (R a).1) (fun a => (l a).1)).mp ?_ n q e
        refine ⟨_,w.1,⟨i.1,?_⟩,⟨j.1,?_⟩,?_⟩
        · exact congrArg (fun t : X ⟶ W => t.1) hi
        · exact congrArg (fun t : X ⟶ W => t.1) hj
        · intro a
          obtain ⟨k,hk⟩ := h a
          exact ⟨k.1,congrArg (fun t : X ⟶ R a => t.1) hk⟩
    · intro h
      obtain ⟨W,w,⟨i,hi⟩,⟨j,hj⟩,l₁⟩ :=
        (ih X.1 Y.1 Z.1 f.1 g.1 (fun a => (R a).1) (fun a => (l a).1)).mpr
          (fun n => h (n+1))
      have last := fun q : SelectedV623Over s =>
        (selectedV766Flag (L := U.steps) (M := V.steps) (f.2 q) (g.2 q)
          (fun a => (R a).2 q) (fun a => (l a).2 q)).mpr (h 0 q)
      unfold selectedV766Between at last
      choose D m hm using last
      choose u hu using fun q => (hm q).1
      choose v hv using fun q => (hm q).2.1
      refine ⟨(W,D),(w,m),⟨(i,u),_root_.Prod.ext hi (funext hu)⟩,
        ⟨(j,v),_root_.Prod.ext hj (funext hv)⟩,?_⟩
      intro a
      obtain ⟨k,hk⟩ := l₁ a
      choose t ht using fun q => (hm q).2.2 a
      exact ⟨(k,t),_root_.Prod.ext hk (funext ht)⟩

def selectedV766Decode (p : Quiver.Path A B) (X : selectedV688Fibre Hₛ p)
    {W : Pₛ} (l : (⟨p,X⟩ : Pₛ) ⟶ W) : Σ T : selectedV688Fibre Hₛ p, X ⟶ T := by
  rcases W with ⟨v,y⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,X⟩ ⟨v,y⟩ at l
  cases l with
  | mk l => exact ⟨_,l⟩

theorem selectedV766Bridge (p : Quiver.Path A B) (X Y : selectedV688Fibre Hₛ p)
    (w : X ⟶ Y) {W : Pₛ} (l : (⟨p,X⟩ : Pₛ) ⟶ W) :
    selectedV761Div ((CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
      (selectedV688Fibre Hₛ t : Type)) p).map w) l ↔
    selectedV761Div w (selectedV766Decode s p X l).2 := by
  rcases W with ⟨v,y⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,X⟩ ⟨v,y⟩ at l
  cases l with
  | mk l =>
    let J := CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
      (selectedV688Fibre Hₛ t : Type)) p
    exact selectedV761Map J (Functor.FullyFaithful.ofFullyFaithful J) w l

def selectedV766Component {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → Pₛ) (l : ∀ i, X ⟶ R i)
    (n : Nat) (t : SelectedV623Over s) (e : Edge) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV766At s p f g (fun i => (selectedV766Decode s p x (l i)).1)
        (fun i => (selectedV766Decode s p x (l i)).2) n t e

theorem selectedV766Site [Nonempty I] {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → Pₛ) (l : ∀ i, X ⟶ R i) :
    selectedV766Between f g R l ↔ ∀ n t e, selectedV766Component s f g R l n t e := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      let J := CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
        (selectedV688Fibre Hₛ t : Type)) p
      have ff := Functor.FullyFaithful.ofFullyFaithful J
      let D := fun i => selectedV766Decode s p x (l i)
      refine Iff.trans ?_ (selectedV766Path s p x _ _ f g (fun i => (D i).1) (fun i => (D i).2))
      change selectedV766Between (J.map f) (J.map g) R l ↔ _
      constructor
      · rintro ⟨⟨v,W⟩,w,hf,hg,h⟩
        have e : p = v := selectedV688ShapeHom Hₛ w
        subst v
        change J.obj x ⟶ J.obj W at w
        obtain ⟨u,hu⟩ : ∃ u : x ⟶ W, J.map u = w := ⟨ff.preimage w,ff.map_preimage w⟩
        subst w
        exact ⟨W,u,(selectedV761Map J ff f u).mp hf,(selectedV761Map J ff g u).mp hg,
          fun i => (selectedV766Bridge s p x W u (l i)).mp (h i)⟩
      · rintro ⟨W,w,hf,hg,h⟩
        exact ⟨J.obj W,J.map w,(selectedV761Map J ff f w).mpr hf,(selectedV761Map J ff g w).mpr hg,
          fun i => (selectedV766Bridge s p x W w (l i)).mpr (h i)⟩
end Site

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV766Check {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (n : Nat) (t : SelectedV623Over (Site.face P)) (e : Edge) : Prop :=
  selectedV766Component (Site.face P) (selectedV750View D f P) (selectedV750View D g P)
    (fun i : {s : Site // s ≤ Site.face P} => (selectedV757Leg D X P i.val i.property).dst)
    (fun i => (selectedV757Leg D X P i.val i.property).hom) n t e

theorem selectedV766Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔ ∀ n t e, selectedV766Check D f g P n t e := by
  letI : Nonempty {s : Site // s ≤ Site.face P} := ⟨⟨_,le_rfl⟩⟩
  rw [selectedV757Face]
  unfold selectedV766Check
  rw [← selectedV766Site]
  constructor
  · rintro ⟨w,⟨a,b⟩,h⟩
    exact ⟨w.dst,w.hom,a,b,fun i => h i.val i.property⟩
  · rintro ⟨W,w,a,b,h⟩
    exact ⟨⟨W,w⟩,⟨a,b⟩,fun s hs => h ⟨s,hs⟩⟩

theorem selectedV766Obstruction {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV751Face D f g P ↔ ∃ n t e, ¬ selectedV766Check D f g P n t e := by
  simp only [selectedV766Face,not_forall]

theorem selectedV766Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P n t e, selectedV766Check D f g P n t e :=
  (selectedV751Descent D f g).trans (forall_congr' fun P => selectedV766Face D f g P)

theorem selectedV766Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧
      ∀ (U V W : CostructuredArrow R₂ T) (f : U ⟶ V) (g : U ⟶ W),
        selectedV743Atom A B T f → selectedV743Atom A B T g → ∀ P n t e, selectedV766Check T f g P n t e := by
  rw [selectedV761Adjunction]
  simp only [← selectedV761Face,selectedV766Face]

#print axioms selectedV766Trans
#print axioms selectedV766Between
#print axioms selectedV766Recover
#print axioms selectedV766Build
#print axioms selectedV766Joint
#print axioms selectedV766Flag
#print axioms selectedV766At
#print axioms selectedV766Path
#print axioms selectedV766Decode
#print axioms selectedV766Bridge
#print axioms selectedV766Component
#print axioms selectedV766Site
#print axioms selectedV766Check
#print axioms selectedV766Face
#print axioms selectedV766Obstruction
#print axioms selectedV766Global
#print axioms selectedV766Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV766
