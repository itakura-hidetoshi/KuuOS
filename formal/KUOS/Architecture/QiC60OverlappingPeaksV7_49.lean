import KUOS.Architecture.QiC60EdgeConfluenceV7_48

/-! Genuine lifts of overlapping peaks via oriented edge factorizations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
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

section Descent
variable {C : Type} [Category.{0} C] {X Y Z W : C}

theorem selectedV749Cancel {f : X ⟶ Y} {g : X ⟶ Z} {i : Y ⟶ W} {j : Z ⟶ W}
    (sq : f ≫ i = g ≫ j) (hf : Epi f) (hj : IsIso j) : selectedV747Desc f g i j := by
  intro U a b eq
  refine ⟨inv j ≫ b,⟨?_,by simp⟩,?_⟩
  · apply (cancel_epi f).mp
    rw [← Category.assoc,sq,Category.assoc,IsIso.hom_inv_id_assoc,eq]
  · intro t ht
    apply (cancel_epi j).mp
    rw [ht.2,IsIso.hom_inv_id_assoc]

theorem selectedV749Flip {f : X ⟶ Y} {g : X ⟶ Z} {i : Y ⟶ W} {j : Z ⟶ W}
    (d : selectedV747Desc g f j i) : selectedV747Desc f g i j := by
  intro U a b eq
  obtain ⟨r,⟨hr,hs⟩,hu⟩ := d U b a eq.symm
  exact ⟨r,⟨hs,hr⟩,fun t h => hu t ⟨h.2,h.1⟩⟩
end Descent

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
local notation "H₂" => selectedV688GlobalH
local notation "P₂" => SelectedV688Space selectedV688GlobalH A B
local notation "R₂" => selectedV722Comparison A B
local notation "K₂" => Nat × SelectedV623Flag


section Flags
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}

section Local
variable {q : SelectedV623Flag} {X Y Z W : SelectedV685Local L M q}


def selectedV749Stable (f : X ⟶ Y) (e : Edge) : Prop :=
  Epi (f.app e) ∧ ∀ k : SelectedV658Generator, k.2.1 = e →
    Epi ((selectedV685Incoming L G k q).map (f.app k.2.1))

def selectedV749Order (f : X ⟶ Y) (g : X ⟶ Z) (e : Edge) : Prop :=
  selectedV749Stable f e ∧ ∃ u, f.app e ≫ u = g.app e

def selectedV749Check (f : X ⟶ Y) (g : X ⟶ Z) (e : Edge) : Prop :=
  0 < selectedV685ComponentWeight f e → 0 < selectedV685ComponentWeight g e →
    selectedV749Order f g e ∨ selectedV749Order g f e

theorem selectedV749Zero (f : X ⟶ Y) (g : X ⟶ Z) (e : Edge)
    (h : selectedV685ComponentWeight f e = 0) : selectedV749Order f g e := by
  letI : IsIso (f.app e) := (selectedV679IsIso_iff_weight_zero _ _ (f.app e)).mpr h
  refine ⟨⟨inferInstance,?_⟩,inv (f.app e) ≫ g.app e,by simp⟩
  intro k hk
  subst e
  infer_instance

theorem selectedV749Edge (f : X ⟶ Y) (g : X ⟶ Z) (e : Edge)
    (h : selectedV749Check f g e) :
    ∃ W : SelectedV685At F G q e, ∃ i : selectedV685Object Y e ⟶ W,
    ∃ j : selectedV685Object Z e ⟶ W,
      f.app e ≫ i = g.app e ≫ j ∧ selectedV747Desc (f.app e) (g.app e) i j ∧
      ∀ (E : Type) [Category.{0} E] (J : SelectedV685At F G q e ⥤ E),
        (selectedV749Stable f e → Epi (J.map (f.app e))) →
        (selectedV749Stable g e → Epi (J.map (g.app e))) →
        selectedV747Desc (J.map (f.app e)) (J.map (g.app e)) (J.map i) (J.map j) := by
  have alt : selectedV749Order f g e ∨ selectedV749Order g f e := by
    by_cases a : selectedV685ComponentWeight f e = 0
    · exact Or.inl (selectedV749Zero f g e a)
    by_cases b : selectedV685ComponentWeight g e = 0
    · exact Or.inr (selectedV749Zero g f e b)
    exact h (Nat.pos_of_ne_zero a) (Nat.pos_of_ne_zero b)
  rcases alt with ⟨hf,u,hu⟩ | ⟨hg,v,hv⟩
  · have eq : f.app e ≫ u = g.app e ≫ 𝟙 _ := hu.trans (Category.comp_id _).symm
    refine ⟨_,u,𝟙 _,eq,selectedV749Cancel eq hf.1 inferInstance,?_⟩
    intro E inst J a _
    refine selectedV749Cancel ?_ (a hf) (by rw [J.map_id]; infer_instance)
    rw [← J.map_comp,← J.map_comp,eq]
  · have eq : g.app e ≫ v = f.app e ≫ 𝟙 _ := hv.trans (Category.comp_id _).symm
    refine ⟨_,𝟙 _,v,eq.symm,selectedV749Flip (selectedV749Cancel eq hg.1 inferInstance),?_⟩
    intro E inst J _ b
    apply selectedV749Flip
    refine selectedV749Cancel ?_ (b hg) (by rw [J.map_id]; infer_instance)
    rw [← J.map_comp,← J.map_comp,eq]

theorem selectedV749Flag (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ e, selectedV749Check f g e) :
    ∃ W : SelectedV685Local L M q, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ selectedV747Desc f g i j := by
  classical
  choose w i j hw using fun e => selectedV749Edge f g e (h e)
  let raw : SelectedV685Raw F G q := fun e => (w e).as.val
  have build (k : SelectedV658Generator) :
      ∃ t : NativeV621Five (.trans (L.step k q) (raw k.2.1)) (.trans (raw k.1) (M.step k q)),
        selectedV685Square Y k ≫ (selectedV685Outgoing F M k q).map (i k.1) =
          (selectedV685Incoming L G k q).map (i k.2.1) ≫ selectedV675Step t ∧
        selectedV685Square Z k ≫ (selectedV685Outgoing F M k q).map (j k.1) =
          (selectedV685Incoming L G k q).map (j k.2.1) ≫ selectedV675Step t := by
    have eq :
        (selectedV685Incoming L G k q).map (f.app k.2.1) ≫ selectedV685Square Y k ≫
          (selectedV685Outgoing F M k q).map (i k.1) =
        (selectedV685Incoming L G k q).map (g.app k.2.1) ≫ selectedV685Square Z k ≫
          (selectedV685Outgoing F M k q).map (j k.1) := by
      rw [← Category.assoc,← f.comm k,Category.assoc,← Functor.map_comp,(hw k.1).1,
        Functor.map_comp,← Category.assoc,g.comm k,Category.assoc]
    obtain ⟨s,⟨hi,hj⟩,_⟩ := (hw k.2.1).2.2 _ (selectedV685Incoming L G k q) (fun h => h.2 k rfl) (fun h => h.2 k rfl) _ _ _ eq
    obtain ⟨t,ht⟩ := selectedV748Realize _ _ s
    exact ⟨t,by rw [ht]; exact hi.symm,by rw [ht]; exact hj.symm⟩
  choose t ht using build
  let V : SelectedV685Local L M q := ⟨raw,t⟩
  let I : Y ⟶ V := ⟨i,fun k => (ht k).1⟩
  let J : Z ⟶ V := ⟨j,fun k => (ht k).2⟩
  refine ⟨V,I,J,selectedV685Hom_ext (fun e => (hw e).1),?_⟩
  intro T u v eq
  have aux (e : Edge) := (hw e).2.1 (selectedV685Object T e) (u.app e) (v.app e)
    (congrArg (fun l : X ⟶ T => l.app e) eq)
  choose r hr using fun e => (aux e).exists
  have comm (k : SelectedV658Generator) :
      selectedV685Square V k ≫ (selectedV685Outgoing F M k q).map (r k.1) =
      (selectedV685Incoming L G k q).map (r k.2.1) ≫ selectedV685Square T k := by
    refine selectedV747Joint ?_ ((hw k.2.1).2.2 _ (selectedV685Incoming L G k q) (fun h => h.2 k rfl) (fun h => h.2 k rfl)) _ _
      (selectedV748Leg I u r (fun e => (hr e).1) k)
      (selectedV748Leg J v r (fun e => (hr e).2) k)
    rw [← Functor.map_comp,← Functor.map_comp,(hw k.2.1).1]
  refine ⟨⟨r,comm⟩,⟨selectedV685Hom_ext (fun e => (hr e).1),
    selectedV685Hom_ext (fun e => (hr e).2)⟩,?_⟩
  rintro l ⟨hl,hm⟩
  exact selectedV685Hom_ext (fun e => (aux e).unique
    ⟨congrArg (fun m : Y ⟶ T => m.app e) hl,congrArg (fun m : Z ⟶ T => m.app e) hm⟩ (hr e))
end Local

variable {X Y Z : SelectedV685Global L M}

theorem selectedV749Flags (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ q e, selectedV749Check (f q) (g q) e) :
    ∃ W : SelectedV685Global L M, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV685Project L M s).map f)
          ((selectedV685Project L M s).map g) ((selectedV685Project L M s).map i)
          ((selectedV685Project L M s).map j) := by
  classical
  choose W i j spec using fun q => selectedV749Flag (f q) (g q) (h q)
  refine ⟨W,i,j,funext (fun q => (spec q).1),?_⟩
  intro s T u v e
  have aux (q : SelectedV623Over s) := (spec q.val).2 (T q) (u q) (v q) (congrFun e q)
  choose r hr using fun q => (aux q).exists
  refine ⟨r,⟨funext (fun q => (hr q).1),funext (fun q => (hr q).2)⟩,?_⟩
  rintro k ⟨hk,hl⟩
  funext q
  exact (aux q).unique ⟨congrFun hk q,congrFun hl q⟩ (hr q)
end Flags

def selectedV749At {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y z : selectedV688Fibre H₂ p} → (x ⟶ y) → (x ⟶ z) → Nat → SelectedV623Flag → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _ => True
  | _, .cons _ _, _, _, _, f, g, 0, q, e => selectedV749Check (f.2 q) (g.2 q) e
  | _, .cons p _, _, _, _, f, g, n+1, q, e => selectedV749At p f.1 g.1 n q e

theorem selectedV749Positive (p : Quiver.Path A B) (X Y Z : selectedV688Fibre H₂ p)
    (f : X ⟶ Y) (g : X ⟶ Z) (n : Nat) (q : SelectedV623Flag) (e : Edge)
    (h : ¬ selectedV749At p f g n q e) :
    0 < selectedV745Part p f n q e ∧ 0 < selectedV745Part p g n q e := by
  induction p generalizing n with
  | nil => exact False.elim (h trivial)
  | cons p d ih =>
    cases n with
    | zero =>
      constructor
      · by_contra a
        exact h (fun ha _ => False.elim (a ha))
      · by_contra b
        exact h (fun _ hb => False.elim (b hb))
    | succ n => exact ih X.1 Y.1 Z.1 f.1 g.1 n h

theorem selectedV749Path (p : Quiver.Path A B) (X Y Z : selectedV688Fibre H₂ p)
    (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ n q e, selectedV749At p f g n q e) :
    ∃ W : selectedV688Fibre H₂ p, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV700Project s p).map f) ((selectedV700Project s p).map g)
          ((selectedV700Project s p).map i) ((selectedV700Project s p).map j) := by
  classical
  induction p with
  | nil =>
    obtain ⟨W,i,j,e,d⟩ := selectedV747One f g
      (Or.inl ((selectedV699Factors H₂ Quiver.Path.nil X Y f).mpr trivial))
    exact ⟨W,i,j,e,fun _ => d⟩
  | @cons U V p a ih =>
    rcases X with ⟨x,x'⟩
    rcases Y with ⟨y,y'⟩
    rcases Z with ⟨z,z'⟩
    rcases f with ⟨f,f'⟩
    rcases g with ⟨g,g'⟩
    obtain ⟨w,i,j,e,d⟩ := ih x y z f g (fun n q => h (n+1) q)
    obtain ⟨w',i',j',e',d'⟩ := selectedV749Flags (L := U.steps) (M := V.steps) f' g' (h 0)
    exact ⟨(w,w'),(i,i'),(j,j'),_root_.Prod.ext e e',fun s => selectedV747Product (d s) (d' s)⟩

def selectedV749Ready {X Y Z : P₂} (f : X ⟶ Y) (g : X ⟶ Z) (k : K₂) (e : Edge) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV749At p f g k.1 k.2 e

theorem selectedV749Collision {X Y Z : P₂} (f : X ⟶ Y) (g : X ⟶ Z) (k : K₂) (e : Edge)
    (h : ¬ selectedV749Ready f g k e) :
    0 < selectedV746Part f k e ∧ 0 < selectedV746Part g k e := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact selectedV749Positive p x _ _ f g k.1 k.2 e h

theorem selectedV749Sites {X Y Z : P₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ k e, selectedV749Ready f g k e) :
    ∃ W : P₂, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV706Project A B s).map f) ((selectedV706Project A B s).map g)
          ((selectedV706Project A B s).map i) ((selectedV706Project A B s).map j) := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      obtain ⟨w,i,j,e,d⟩ := selectedV749Path p x _ _ f g (fun n t => h (n,t))
      let J := CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
        (selectedV688Fibre H₂ t : Type)) p
      refine ⟨⟨p,w⟩,J.map i,J.map j,?_,fun s => selectedV747Sigma (H := selectedV700Site s) p (d s)⟩
      change J.map f ≫ J.map i = J.map g ≫ J.map j
      rw [← J.map_comp,← J.map_comp,e]

variable (D : SelectedV721Object A B)
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV749Lift {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ k e, selectedV749Ready f.left g.left k e) :
    selectedV746Lift D f g := by
  obtain ⟨W,i,j,eq,d⟩ := selectedV749Sites f.left g.left h
  refine ⟨W,i,j,eq,?_⟩
  have he : (R₂).map f.left ≫ Y.hom = (R₂).map g.left ≫ Z.hom :=
    (CostructuredArrow.w f).trans (CostructuredArrow.w g).symm
  have sq : (R₂).map f.left ≫ (R₂).map i = (R₂).map g.left ≫ (R₂).map j := by
    rw [← Functor.map_comp,← Functor.map_comp,eq]
  refine selectedV747Glue _ _ _ _ sq ?_ (selectedV727Zero A B Y.left)
    (selectedV727Zero A B Z.left) (selectedV727Zero A B W) Y.hom Z.hom he
  intro s
  have component {U V : P₂} (u : U ⟶ V) :
      ((R₂).map u).val s = (selectedV706Project A B s).map u :=
    selectedV713Component A B u s
  rw [component,component,component,component]
  exact d s



theorem selectedV749Same {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (hf : selectedV743Atom A B D f) (k : K₂) (hk : selectedV746Support f.left k)
    (h : ∀ e, selectedV749Ready f.left g.left k e) : selectedV746Lift D f g := by
  apply selectedV749Lift D f g
  intro l e
  by_contra hn
  have he := (selectedV749Collision f.left g.left l e hn).1
  have hs := (selectedV746Detect f.left l).mpr
    ⟨selectedV748Bound f.left l e (Nat.ne_of_gt he),e,he⟩
  have eq := (selectedV746Entrance D f hf).2.unique hk hs
  subst l
  exact hn (h e)

def selectedV749Residual : Prop :=
  ∀ (X Y Z : E₂) (f : X ⟶ Y) (g : X ⟶ Z),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k e, ¬ selectedV749Ready f.left g.left k e → selectedV746Lift D f g

theorem selectedV749Local : selectedV743Local A B D ↔ selectedV749Residual D := by
  rw [selectedV748Local]
  constructor
  · intro h X Y Z f g hf hg k e ne
    obtain ⟨x,y⟩ := selectedV749Collision f.left g.left k e ne
    exact h X Y Z f g hf hg k e x y
  · intro h X Y Z f g hf hg k e x _
    have hk := (selectedV746Detect f.left k).mpr
      ⟨selectedV748Bound f.left k e (Nat.ne_of_gt x),e,x⟩
    by_cases a : ∀ i, selectedV749Ready f.left g.left k i
    · exact selectedV749Same D f g hf k hk a
    · obtain ⟨i,hi⟩ := not_forall.mp a
      exact h X Y Z f g hf hg k i hi

theorem selectedV749Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV749Residual T :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV749Local T)))

#print axioms selectedV749Cancel
#print axioms selectedV749Flip
#print axioms selectedV749Stable
#print axioms selectedV749Order
#print axioms selectedV749Check
#print axioms selectedV749Zero
#print axioms selectedV749Edge
#print axioms selectedV749Flag
#print axioms selectedV749Flags
#print axioms selectedV749At
#print axioms selectedV749Positive
#print axioms selectedV749Path
#print axioms selectedV749Ready
#print axioms selectedV749Collision
#print axioms selectedV749Sites
#print axioms selectedV749Lift
#print axioms selectedV749Same
#print axioms selectedV749Residual
#print axioms selectedV749Local
#print axioms selectedV749Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV749
