import KUOS.Architecture.QiC60AtomicPeaksV7_60

/-! Sitewise interpolation of peak arms and native Five competition.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV761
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
set_option maxHeartbeats 64000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621



section General
variable {C : Type} [Category.{0} C] {X Y Z T : C}

def selectedV761Div (f : X ⟶ Y) (g : X ⟶ Z) : Prop := ∃ i, f ≫ i = g

def selectedV761Compare (f : X ⟶ Y) (g : X ⟶ Z) : Prop :=
  selectedV761Div f g ∨ selectedV761Div g f

def selectedV761Bounds (f : X ⟶ Y) (g : X ⟶ Z) : Prop :=
  (∃ (W : C) (m : X ⟶ W), selectedV761Div m f ∧ selectedV761Div m g ∧
    ∀ (R : C) (t : X ⟶ R), selectedV761Div t f → selectedV761Div t g → selectedV761Div t m) ∧
  (∃ (W : C) (j : X ⟶ W), selectedV761Div f j ∧ selectedV761Div g j ∧
    ∀ (R : C) (t : X ⟶ R), selectedV761Div f t → selectedV761Div g t → selectedV761Div j t)

theorem selectedV761Iso (f : X ⟶ Y) (g : X ⟶ Z) (h : IsIso f) :
    selectedV761Div f g := ⟨inv f ≫ g,by simp⟩

theorem selectedV761Pre (p : T ⟶ X) (f : X ⟶ Y) (g : X ⟶ Z)
    (h : selectedV761Compare f g) : selectedV761Compare (p ≫ f) (p ≫ g) := by
  rcases h with ⟨i,e⟩|⟨j,e⟩
  · exact .inl ⟨i,by rw [Category.assoc,e]⟩
  · exact .inr ⟨j,by rw [Category.assoc,e]⟩

theorem selectedV761Post (f : X ⟶ Y) (g : X ⟶ Z) (i : Y ⟶ T) (j : Z ⟶ T)
    (e : f ≫ i = g ≫ j) (h : IsIso i ∨ IsIso j) : selectedV761Compare f g := by
  rcases h with u|v
  · exact .inr ⟨j ≫ inv i,by rw [← Category.assoc,← e,Category.assoc,IsIso.hom_inv_id,Category.comp_id]⟩
  · exact .inl ⟨i ≫ inv j,by rw [← Category.assoc,e,Category.assoc,IsIso.hom_inv_id,Category.comp_id]⟩

theorem selectedV761Linear (f : X ⟶ Y) (g : X ⟶ Z) (h : selectedV761Compare f g) :
    selectedV761Bounds f g := by
  have a : selectedV761Div f f := ⟨𝟙 _,Category.comp_id _⟩
  have b : selectedV761Div g g := ⟨𝟙 _,Category.comp_id _⟩
  rcases h with i|i
  · exact ⟨⟨_,f,a,i,fun _ _ l _ => l⟩,⟨_,g,i,b,fun _ _ _ r => r⟩⟩
  · exact ⟨⟨_,g,i,b,fun _ _ _ r => r⟩,⟨_,f,a,i,fun _ _ l _ => l⟩⟩
end General

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y Z : SelectedV685Local L M q}

theorem selectedV761FlagDiv (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV761Div f g ↔ ∀ e, selectedV761Div (f.app e) (g.app e) := by
  constructor
  · rintro ⟨u,rfl⟩ e
    exact ⟨u.app e,rfl⟩
  · intro h
    choose r hr using h
    refine ⟨⟨r,?_⟩,selectedV685Hom_ext hr⟩
    intro k
    haveI := (selectedV756Stable f k.2.1).2 k rfl
    exact (cancel_epi ((selectedV685Incoming L G k q).map (f.app k.2.1))).mp (selectedV748Leg f g r hr k)

theorem selectedV761FlagBounds (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ e, selectedV761Compare (f.app e) (g.app e)) : selectedV761Bounds f g := by
  classical
  constructor
  · have pick (e : Edge) : ∃ (W : SelectedV685At F G q e) (m : selectedV685Object X e ⟶ W),
        selectedV761Div m (f.app e) ∧ selectedV761Div m (g.app e) ∧
        (selectedV761Div (f.app e) m ∨ selectedV761Div (g.app e) m) := by
      rcases h e with l|r
      · have j : selectedV761Div (f.app e) (f.app e) := ⟨𝟙 _,Category.comp_id _⟩
        exact ⟨_,f.app e,j,l,.inl j⟩
      · have j : selectedV761Div (g.app e) (g.app e) := ⟨𝟙 _,Category.comp_id _⟩
        exact ⟨_,g.app e,r,j,.inr j⟩
    choose w m hm using pick
    let raw : SelectedV685Raw F G q := fun e => (w e).as.val
    have build (k : SelectedV658Generator) :
        ∃ t : NativeV621Five (.trans (L.step k q) (raw k.2.1)) (.trans (raw k.1) (M.step k q)),
          selectedV685Square X k ≫ (selectedV685Outgoing F M k q).map (m k.1) =
          (selectedV685Incoming L G k q).map (m k.2.1) ≫ selectedV675Step t := by
      rcases (hm k.1).2.2 with ⟨u,hu⟩|⟨u,hu⟩
      · obtain ⟨v,hv⟩ := (hm k.2.1).1
        obtain ⟨t,ht⟩ := selectedV748Realize _ _
          ((selectedV685Incoming L G k q).map v ≫ selectedV685Square Y k ≫
            (selectedV685Outgoing F M k q).map u)
        refine ⟨t,?_⟩
        rw [ht,← hu,Functor.map_comp,← Category.assoc,f.comm k,← hv,Functor.map_comp]
        simp only [Category.assoc]
      · obtain ⟨v,hv⟩ := (hm k.2.1).2.1
        obtain ⟨t,ht⟩ := selectedV748Realize _ _
          ((selectedV685Incoming L G k q).map v ≫ selectedV685Square Z k ≫
            (selectedV685Outgoing F M k q).map u)
        refine ⟨t,?_⟩
        rw [ht,← hu,Functor.map_comp,← Category.assoc,g.comm k,← hv,Functor.map_comp]
        simp only [Category.assoc]
    choose t ht using build
    let W : SelectedV685Local L M q := ⟨raw,t⟩
    let d : X ⟶ W := ⟨m,ht⟩
    refine ⟨W,d,(selectedV761FlagDiv d f).mpr (fun e => (hm e).1),
      (selectedV761FlagDiv d g).mpr (fun e => (hm e).2.1),?_⟩
    intro R r i j
    apply (selectedV761FlagDiv r d).mpr
    intro e
    change selectedV761Div (r.app e) (m e)
    rcases (hm e).2.2 with ⟨u,hu⟩|⟨u,hu⟩
    · obtain ⟨v,hv⟩ := (selectedV761FlagDiv r f).mp i e
      exact ⟨v ≫ u,by rw [← Category.assoc,hv,hu]⟩
    · obtain ⟨v,hv⟩ := (selectedV761FlagDiv r g).mp j e
      exact ⟨v ≫ u,by rw [← Category.assoc,hv,hu]⟩
  · obtain ⟨W,i,j,eq,desc⟩ := selectedV749Flag f g (fun e _ _ =>
      (h e).imp (selectedV756Order f g e).mpr (selectedV756Order g f e).mpr)
    refine ⟨W,f ≫ i,⟨i,rfl⟩,⟨j,eq.symm⟩,?_⟩
    rintro R r ⟨u,hu⟩ ⟨v,hv⟩
    obtain ⟨w,⟨k,_⟩,_⟩ := desc R u v (hu.trans hv.symm)
    exact ⟨w,by rw [Category.assoc,k,hu]⟩
end Flag

section Site
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

def selectedV761At {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {X Y Z : selectedV688Fibre Hₛ p} → (X ⟶ Y) → (X ⟶ Z) →
    Nat → SelectedV623Over s → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _ => True
  | _, .cons _ _, _, _, _, f, g, 0, q, e => selectedV761Compare ((f.2 q).app e) ((g.2 q).app e)
  | _, .cons p _, _, _, _, f, g, n+1, q, e => selectedV761At p f.1 g.1 n q e

def selectedV761Point {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {X Y Z : selectedV688Fibre Hₛ p} → (X ⟶ Y) → (X ⟶ Z) →
    Nat → SelectedV623Over s → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _ => True
  | _, .cons _ _, _, _, _, f, g, 0, q, e => selectedV761Div ((f.2 q).app e) ((g.2 q).app e)
  | _, .cons p _, _, _, _, f, g, n+1, q, e => selectedV761Point p f.1 g.1 n q e

theorem selectedV761PathDiv (p : Quiver.Path A B) (X Y Z : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV761Div f g ↔ ∀ n q e, selectedV761Point s p f g n q e := by
  induction p with
  | nil =>
    exact ⟨fun _ _ _ _ => trivial,fun _ => selectedV761Iso f g
      ((selectedV699Factors Hₛ Quiver.Path.nil X Y f).mpr trivial)⟩
  | cons p d ih =>
    constructor
    · rintro ⟨u,rfl⟩ n q e
      cases n with
      | zero => exact ⟨(u.2 q).app e,rfl⟩
      | succ n => exact (ih X.1 Y.1 Z.1 f.1 (f.1 ≫ u.1)).mp ⟨u.1,rfl⟩ n q e
    · intro h
      obtain ⟨u,hu⟩ := (ih X.1 Y.1 Z.1 f.1 g.1).mpr (fun n => h (n+1))
      choose v hv using fun q => (selectedV761FlagDiv (f.2 q) (g.2 q)).mpr (h 0 q)
      exact ⟨(u,v),_root_.Prod.ext hu (funext hv)⟩

theorem selectedV761PathBounds (p : Quiver.Path A B) (X Y Z : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (g : X ⟶ Z) (h : ∀ n q e, selectedV761At s p f g n q e) :
    selectedV761Bounds f g := by
  classical
  induction p with
  | nil =>
    exact selectedV761Linear f g (.inl (selectedV761Iso f g
      ((selectedV699Factors Hₛ Quiver.Path.nil X Y f).mpr trivial)))
  | @cons U V p d ih =>
    have l := ih X.1 Y.1 Z.1 f.1 g.1 (fun n => h (n+1))
    have r := fun q => selectedV761FlagBounds (L := U.steps) (M := V.steps)
      (f.2 q) (g.2 q) (h 0 q)
    constructor
    · obtain ⟨W,m,⟨i,hi⟩,⟨j,hj⟩,k⟩ := l.1
      choose T w hw using fun q => (r q).1
      choose a ha using fun q => (hw q).1
      choose b hb using fun q => (hw q).2.1
      refine ⟨(W,T),(m,w),⟨(i,a),_root_.Prod.ext hi (funext ha)⟩,
        ⟨(j,b),_root_.Prod.ext hj (funext hb)⟩,?_⟩
      rintro R t ⟨u,hu⟩ ⟨v,hv⟩
      obtain ⟨o,ho⟩ := k R.1 t.1 ⟨u.1,congrArg _root_.Prod.fst hu⟩ ⟨v.1,congrArg _root_.Prod.fst hv⟩
      choose c hc using fun q => (hw q).2.2 (R.2 q) (t.2 q)
        ⟨u.2 q,congrFun (congrArg _root_.Prod.snd hu) q⟩ ⟨v.2 q,congrFun (congrArg _root_.Prod.snd hv) q⟩
      exact ⟨(o,c),_root_.Prod.ext ho (funext hc)⟩
    · obtain ⟨W,m,⟨i,hi⟩,⟨j,hj⟩,k⟩ := l.2
      choose T w hw using fun q => (r q).2
      choose a ha using fun q => (hw q).1
      choose b hb using fun q => (hw q).2.1
      refine ⟨(W,T),(m,w),⟨(i,a),_root_.Prod.ext hi (funext ha)⟩,
        ⟨(j,b),_root_.Prod.ext hj (funext hb)⟩,?_⟩
      rintro R t ⟨u,hu⟩ ⟨v,hv⟩
      obtain ⟨o,ho⟩ := k R.1 t.1 ⟨u.1,congrArg _root_.Prod.fst hu⟩ ⟨v.1,congrArg _root_.Prod.fst hv⟩
      choose c hc using fun q => (hw q).2.2 (R.2 q) (t.2 q)
        ⟨u.2 q,congrFun (congrArg _root_.Prod.snd hu) q⟩ ⟨v.2 q,congrFun (congrArg _root_.Prod.snd hv) q⟩
      exact ⟨(o,c),_root_.Prod.ext ho (funext hc)⟩

theorem selectedV761Prefix (p : Quiver.Path A B) (X Y Z T : selectedV688Fibre Hₛ p)
    (l : T ⟶ X) (f : X ⟶ Y) (g : X ⟶ Z) (n : Nat) (q : SelectedV623Over s) (e : Edge)
    (h : selectedV761At s p f g n q e) : selectedV761At s p (l ≫ f) (l ≫ g) n q e := by
  induction p generalizing n with
  | nil => trivial
  | cons p d ih =>
    cases n with
    | zero => exact selectedV761Pre ((l.2 q).app e) ((f.2 q).app e) ((g.2 q).app e) h
    | succ n => exact ih X.1 Y.1 Z.1 T.1 l.1 f.1 g.1 n h

theorem selectedV761Suffix (p : Quiver.Path A B) (X Y Z T : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (g : X ⟶ Z) (i : Y ⟶ T) (j : Z ⟶ T) (eq : f ≫ i = g ≫ j)
    (n : Nat) (q : SelectedV623Over s) (e : Edge)
    (h : selectedV741Part s p i q e n = 0 ∨ selectedV741Part s p j q e n = 0) :
    selectedV761At s p f g n q e := by
  induction p generalizing n with
  | nil => trivial
  | cons p d ih =>
    cases n with
    | zero =>
      exact selectedV761Post ((f.2 q).app e) ((g.2 q).app e) ((i.2 q).app e) ((j.2 q).app e)
        (congrArg (fun t : X ⟶ T => (t.2 q).app e) eq)
        (h.imp (selectedV679IsIso_iff_weight_zero _ _ ((i.2 q).app e)).mpr
          (selectedV679IsIso_iff_weight_zero _ _ ((j.2 q).app e)).mpr)
    | succ n => exact ih X.1 Y.1 Z.1 T.1 f.1 g.1 i.1 j.1 (congrArg _root_.Prod.fst eq) n h

theorem selectedV761Positive (p : Quiver.Path A B) (X Y Z : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (g : X ⟶ Z) (n : Nat) (q : SelectedV623Over s) (e : Edge)
    (bad : ¬ selectedV761At s p f g n q e) :
    selectedV758At s p f q e n ∧ selectedV758At s p g q e n := by
  induction p generalizing n with
  | nil => exact (bad trivial).elim
  | cons p d ih =>
    cases n with
    | zero =>
      apply And.intro
      · apply (selectedV758Positive _ _ ((f.2 q).app e)).mpr
        exact Nat.pos_of_ne_zero fun z => bad (.inl (selectedV761Iso _ _
          ((selectedV679IsIso_iff_weight_zero _ _ ((f.2 q).app e)).mpr z)))
      · apply (selectedV758Positive _ _ ((g.2 q).app e)).mpr
        exact Nat.pos_of_ne_zero fun z => bad (.inr (selectedV761Iso _ _
          ((selectedV679IsIso_iff_weight_zero _ _ ((g.2 q).app e)).mpr z)))
    | succ n => exact ih X.1 Y.1 Z.1 f.1 g.1 n bad

def selectedV761Ready {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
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
      exact selectedV761At s p f g n t e

def selectedV761Component {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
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
      exact selectedV761Point s p f g n t e

theorem selectedV761Map {C E : Type} [Category.{0} C] [Category.{0} E]
    (J : C ⥤ E) (h : J.FullyFaithful) {X Y Z : C} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV761Div (J.map f) (J.map g) ↔ selectedV761Div f g := by
  constructor
  · rintro ⟨u,hu⟩
    refine ⟨h.preimage u,?_⟩
    apply (h.homEquiv (X := X) (Y := Z)).injective
    change J.map (f ≫ h.preimage u) = J.map g
    rw [J.map_comp,h.map_preimage,hu]
  · rintro ⟨u,rfl⟩
    exact ⟨J.map u,(J.map_comp f u).symm⟩

theorem selectedV761SiteDiv {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV761Div f g ↔ ∀ n t e, selectedV761Component s f g n t e := by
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
      exact (selectedV761Map J (Functor.FullyFaithful.ofFullyFaithful J) f g).trans
        (selectedV761PathDiv s p x _ _ f g)

theorem selectedV761SiteBounds {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ n t e, selectedV761Ready s f g n t e) : selectedV761Bounds f g := by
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
      obtain ⟨⟨W,m,l,r,d⟩,⟨V,j,k,b,u⟩⟩ := selectedV761PathBounds s p x _ _ f g h
      change selectedV761Bounds (J.map f) (J.map g)
      constructor
      · refine ⟨J.obj W,J.map m,(selectedV761Map J ff m f).mpr l,
          (selectedV761Map J ff m g).mpr r,?_⟩
        rintro ⟨v,R⟩ t i j
        have e : p = v := selectedV688ShapeHom Hₛ t
        subst v
        change J.obj x ⟶ J.obj R at t
        obtain ⟨w,hw⟩ : ∃ w : x ⟶ R, J.map w = t := ⟨ff.preimage t,ff.map_preimage t⟩
        subst t
        exact (selectedV761Map J ff w m).mpr (d R w
          ((selectedV761Map J ff w f).mp i) ((selectedV761Map J ff w g).mp j))
      · refine ⟨J.obj V,J.map j,(selectedV761Map J ff f j).mpr k,
          (selectedV761Map J ff g j).mpr b,?_⟩
        rintro ⟨v,R⟩ t i o
        have e : p = v := selectedV688ShapeHom Hₛ t
        subst v
        change J.obj x ⟶ J.obj R at t
        obtain ⟨w,hw⟩ : ∃ w : x ⟶ R, J.map w = t := ⟨ff.preimage t,ff.map_preimage t⟩
        subst t
        exact (selectedV761Map J ff j w).mpr (u R w
          ((selectedV761Map J ff f w).mp i) ((selectedV761Map J ff g w).mp o))

theorem selectedV761Conflict {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (n : Nat) (t : SelectedV623Over s) (e : Edge) (bad : ¬ selectedV761Ready s f g n t e) :
    0 < selectedV741Weight s f t e n ∧ 0 < selectedV741Weight s g t e n := by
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
      obtain ⟨i,j⟩ := selectedV761Positive s p x _ _ f g n t e bad
      exact ⟨(selectedV758Part s p x _ f t e n).mp i,(selectedV758Part s p x _ g t e n).mp j⟩

theorem selectedV761Before {X Y Z T : Pₛ} (l : T ⟶ X) (f : X ⟶ Y) (g : X ⟶ Z)
    (n : Nat) (t : SelectedV623Over s) (e : Edge) (h : selectedV761Ready s f g n t e) :
    selectedV761Ready s (l ≫ f) (l ≫ g) n t e := by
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
      rcases T with ⟨v,o⟩
      change Sigma.SigmaHom (C := fun z : Quiver.Path A B =>
        (selectedV688Fibre Hₛ z : Type)) ⟨v,o⟩ ⟨p,x⟩ at l
      cases l with
      | mk l => exact selectedV761Prefix s _ _ _ _ _ l f g n t e h

theorem selectedV761After {X Y Z T : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (i : Y ⟶ T) (j : Z ⟶ T) (eq : f ≫ i = g ≫ j)
    (n : Nat) (t : SelectedV623Over s) (e : Edge)
    (h : selectedV741Weight s i t e n = 0 ∨ selectedV741Weight s j t e n = 0) :
    selectedV761Ready s f g n t e := by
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
      rcases T with ⟨v,o⟩
      have shape : p = v := selectedV688ShapeHom Hₛ i
      subst v
      let J := CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
        (selectedV688Fibre Hₛ t : Type)) p
      have ff := Functor.FullyFaithful.ofFullyFaithful J
      have ej : J.map (f ≫ ff.preimage i) = J.map (g ≫ ff.preimage j) := by
        rw [J.map_comp,J.map_comp,ff.map_preimage,ff.map_preimage]
        exact eq
      have zero : selectedV741Part s p (ff.preimage i) t e n = 0 ∨
          selectedV741Part s p (ff.preimage j) t e n = 0 := by
        change selectedV741Weight s (J.map (ff.preimage i)) t e n = 0 ∨
          selectedV741Weight s (J.map (ff.preimage j)) t e n = 0
        rw [ff.map_preimage,ff.map_preimage]
        exact h
      have k : f ≫ ff.preimage i = g ≫ ff.preimage j :=
        (ff.homEquiv (X := x) (Y := o)).injective ej
      exact selectedV761Suffix s p x _ _ _ f g (ff.preimage i) (ff.preimage j) k n t e zero
end Site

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



theorem selectedV761Unit {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) :
    selectedV761Compare u v ↔ ∃ i : Y ≅ Z, u ≫ i.hom = v := by
  constructor
  · rintro (⟨t,h⟩|⟨t,h⟩)
    · haveI : IsIso t := by
        apply (selectedV679IsIso_iff_weight_zero f g t).mpr
        rw [← h,selectedV677WeightComp,hu] at hv
        omega
      exact ⟨asIso t,h⟩
    · haveI : IsIso t := by
        apply (selectedV679IsIso_iff_weight_zero f g t).mpr
        rw [← h,selectedV677WeightComp,hv] at hu
        omega
      refine ⟨(asIso t).symm,?_⟩
      change u ≫ inv t = v
      rw [← h,Category.assoc,IsIso.hom_inv_id,Category.comp_id]
  · rintro ⟨i,h⟩
    exact .inl ⟨i.hom,h⟩
end Native

section Arms
variable {s : Site} {X : SelectedV688Space (selectedV700Site s) A B}
local notation "Arr" => SelectedV757Arrow X

def selectedV761Test (u v : Arr) : Prop :=
  ∀ n t e, selectedV761Component s u.hom v.hom n t e

theorem selectedV761TestIff (u v : Arr) : selectedV761Test u v ↔ u ≤ v :=
  (selectedV761SiteDiv s u.hom v.hom).symm

def selectedV761Grid (u v : Arr) : Prop := ∀ n t e, selectedV761Ready s u.hom v.hom n t e

theorem selectedV761GridUp (p u v : Arr) (i : p.dst ⟶ u.dst) (j : p.dst ⟶ v.dst)
    (hi : p.hom ≫ i = u.hom) (hj : p.hom ≫ j = v.hom)
    (h : ∀ n t e, selectedV761Ready s i j n t e) : selectedV761Grid u v := by
  intro n t e
  rw [← hi,← hj]
  exact selectedV761Before s p.hom i j n t e (h n t e)

theorem selectedV761GridDown (p u v : Arr) (i : u.dst ⟶ p.dst) (j : v.dst ⟶ p.dst)
    (hi : u.hom ≫ i = p.hom) (hj : v.hom ≫ j = p.hom)
    (h : ∀ n t e, selectedV741Weight s i t e n = 0 ∨ selectedV741Weight s j t e n = 0) :
    selectedV761Grid u v :=
  fun n t e => selectedV761After s u.hom v.hom i j (hi.trans hj.symm) n t e (h n t e)

theorem selectedV761Overlap (u v : Arr) (bad : ¬ selectedV761Grid u v) :
    ∃ n t e, ¬ selectedV761Ready s u.hom v.hom n t e ∧
      0 < selectedV741Weight s u.hom t e n ∧ 0 < selectedV741Weight s v.hom t e n := by
  unfold selectedV761Grid at bad
  obtain ⟨n,h⟩ := not_forall.mp bad
  obtain ⟨t,h⟩ := not_forall.mp h
  obtain ⟨e,h⟩ := not_forall.mp h
  exact ⟨n,t,e,h,selectedV761Conflict s u.hom v.hom n t e h⟩
end Arms

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV761Down {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)))
    (hu : selectedV757Upper D f g P u) (hv : selectedV757Upper D f g P v)
    (h : selectedV761Grid u v) : selectedV759Join (selectedV757Upper D f g P) u v := by
  obtain ⟨W,m,i,j,k⟩ := (selectedV761SiteBounds (Site.face P) u.hom v.hom h).1
  exact ⟨⟨W,m⟩,⟨k _ (selectedV757View D f P).hom hu.1 hv.1,
    k _ (selectedV757View D g P).hom hu.2 hv.2⟩,i,j⟩

theorem selectedV761Up (X : E₂) (P : Polygon)
    (u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)))
    (hu : selectedV757Lower D X P u) (hv : selectedV757Lower D X P v)
    (h : selectedV761Grid u v) : ∃ w, selectedV757Lower D X P w ∧ u ≤ w ∧ v ≤ w := by
  obtain ⟨W,m,i,j,k⟩ := (selectedV761SiteBounds (Site.face P) u.hom v.hom h).2
  exact ⟨⟨W,m⟩,fun s hs => k _ (selectedV757Leg D X P s hs).hom (hu s hs) (hv s hs),i,j⟩

theorem selectedV761DownBad {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (p u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)))
    (hu : selectedV757Upper D f g P u) (hv : selectedV757Upper D f g P v)
    (i : u.dst ⟶ p.dst) (j : v.dst ⟶ p.dst)
    (hi : u.hom ≫ i = p.hom) (hj : v.hom ≫ j = p.hom)
    (bad : ¬ selectedV759Join (selectedV757Upper D f g P) u v) :
    ∃ n t e, ¬ selectedV761Ready (Site.face P) u.hom v.hom n t e ∧
      0 < selectedV741Weight (Site.face P) i t e n ∧ 0 < selectedV741Weight (Site.face P) j t e n := by
  obtain ⟨n,t,e,h,_⟩ := selectedV761Overlap u v (fun c => bad (selectedV761Down D f g P u v hu hv c))
  have k := fun z => h (selectedV761After (Site.face P) u.hom v.hom i j (hi.trans hj.symm) n t e z)
  exact ⟨n,t,e,h,Nat.pos_of_ne_zero (fun z => k (.inl z)),Nat.pos_of_ne_zero (fun z => k (.inr z))⟩

theorem selectedV761UpBad (X : E₂) (P : Polygon)
    (p u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)))
    (hu : selectedV757Lower D X P u) (hv : selectedV757Lower D X P v)
    (i : p.dst ⟶ u.dst) (j : p.dst ⟶ v.dst)
    (hi : p.hom ≫ i = u.hom) (hj : p.hom ≫ j = v.hom)
    (bad : ¬ ∃ w, selectedV757Lower D X P w ∧ u ≤ w ∧ v ≤ w) :
    ∃ n t e, ¬ selectedV761Ready (Site.face P) i j n t e ∧
      0 < selectedV741Weight (Site.face P) i t e n ∧ 0 < selectedV741Weight (Site.face P) j t e n := by
  obtain ⟨n,t,e,h,_⟩ := selectedV761Overlap u v (fun c => bad (selectedV761Up D X P u v hu hv c))
  rw [← hi,← hj] at h
  have k := fun z => h (selectedV761Before (Site.face P) p.hom i j n t e z)
  exact ⟨n,t,e,k,selectedV761Conflict (Site.face P) i j n t e k⟩

theorem selectedV761ExchangeDown {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (p u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)))
    (hu : selectedV757Upper D f g P u) (hv : selectedV757Upper D f g P v)
    (i : u.dst ⟶ p.dst) (j : v.dst ⟶ p.dst)
    (hi : u.hom ≫ i = p.hom) (hj : v.hom ≫ j = p.hom)
    (sep : ∀ n t e, selectedV741Weight (Site.face P) i t e n = 0 ∨
      selectedV741Weight (Site.face P) j t e n = 0) :
    selectedV759Join (selectedV757Upper D f g P) u v :=
  selectedV761Down D f g P u v hu hv (selectedV761GridDown p u v i j hi hj sep)

theorem selectedV761ExchangeUp (X : E₂) (P : Polygon)
    (p u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)))
    (hu : selectedV757Lower D X P u) (hv : selectedV757Lower D X P v)
    (i : p.dst ⟶ u.dst) (j : p.dst ⟶ v.dst)
    (hi : p.hom ≫ i = u.hom) (hj : p.hom ≫ j = v.hom)
    (sep : ∀ n t e, selectedV741Weight (Site.face P) i t e n = 0 ∨
      selectedV741Weight (Site.face P) j t e n = 0) :
    ∃ w, selectedV757Lower D X P w ∧ u ≤ w ∧ v ≤ w := by
  by_contra bad
  obtain ⟨n,t,e,_,a,b⟩ := selectedV761UpBad D X P p u v hu hv i j hi hj bad
  exact (sep n t e).elim (Nat.ne_of_gt a) (Nat.ne_of_gt b)

theorem selectedV761DownIff {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P))) :
    selectedV759Join (selectedV757Upper D f g P) u v ↔
      ∃ w, selectedV761Test (selectedV757View D f P) w ∧ selectedV761Test (selectedV757View D g P) w ∧
        selectedV761Test w u ∧ selectedV761Test w v := by
  simp only [selectedV761TestIff,selectedV759Join,selectedV757Upper,and_assoc]

theorem selectedV761UpIff (X : E₂) (P : Polygon)
    (u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P))) :
    (∃ w, selectedV757Lower D X P w ∧ u ≤ w ∧ v ≤ w) ↔
      ∃ w, (∀ s hs, selectedV761Test w (selectedV757Leg D X P s hs)) ∧
        selectedV761Test u w ∧ selectedV761Test v w := by
  simp only [selectedV761TestIff,selectedV757Lower]

def selectedV761Fill {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∃ w, selectedV761Test (selectedV757View D f P) w ∧ selectedV761Test (selectedV757View D g P) w ∧
    ∀ s hs, selectedV761Test w (selectedV757Leg D X P s hs)

theorem selectedV761Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P ↔ selectedV761Fill D f g P := by
  rw [selectedV757Face]
  simp only [selectedV761Fill,selectedV761TestIff,selectedV757Upper,selectedV757Lower,and_assoc]

theorem selectedV761Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P, selectedV761Fill D f g P :=
  (selectedV751Descent D f g).trans (forall_congr' fun P => selectedV761Face D f g P)

theorem selectedV761Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧
      ∀ (U V W : CostructuredArrow R₂ T) (f : U ⟶ V) (g : U ⟶ W),
        selectedV743Atom A B T f → selectedV743Atom A B T g → ∀ P, selectedV761Fill T f g P := by
  rw [selectedV760Adjunction]
  simp only [selectedV760Clear,← selectedV760Exact,not_not,selectedV761Face]

#print axioms selectedV761Div
#print axioms selectedV761Compare
#print axioms selectedV761Bounds
#print axioms selectedV761Iso
#print axioms selectedV761Pre
#print axioms selectedV761Post
#print axioms selectedV761Linear
#print axioms selectedV761FlagDiv
#print axioms selectedV761FlagBounds
#print axioms selectedV761At
#print axioms selectedV761Point
#print axioms selectedV761PathDiv
#print axioms selectedV761PathBounds
#print axioms selectedV761Prefix
#print axioms selectedV761Suffix
#print axioms selectedV761Positive
#print axioms selectedV761Ready
#print axioms selectedV761Component
#print axioms selectedV761Map
#print axioms selectedV761SiteDiv
#print axioms selectedV761SiteBounds
#print axioms selectedV761Conflict
#print axioms selectedV761Before
#print axioms selectedV761After
#print axioms selectedV761Unit
#print axioms selectedV761Test
#print axioms selectedV761TestIff
#print axioms selectedV761Grid
#print axioms selectedV761GridUp
#print axioms selectedV761GridDown
#print axioms selectedV761Overlap
#print axioms selectedV761Down
#print axioms selectedV761Up
#print axioms selectedV761DownBad
#print axioms selectedV761UpBad
#print axioms selectedV761ExchangeDown
#print axioms selectedV761ExchangeUp
#print axioms selectedV761DownIff
#print axioms selectedV761UpIff
#print axioms selectedV761Fill
#print axioms selectedV761Face
#print axioms selectedV761Global
#print axioms selectedV761Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV761
