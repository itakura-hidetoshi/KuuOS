import KUOS.Architecture.QiC60DisjointConfluenceV7_47

/-! Same-flag peaks with separated edge activity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV748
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
section Native
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space


theorem selectedV748Realize {r s : Rte} (f g : Tri r s) {X Y : S f g} (u : X ⟶ Y) :
    ∃ w : NativeV621Five X.as.val Y.as.val, selectedV675Step w = u := by
  refine selectedV676Induction f g (fun {U V} t =>
    ∃ w : NativeV621Five U.as.val V.as.val, selectedV675Step w = t) ?_ ?_ ?_ u
  · intro U
    exact ⟨.refl U.as.val,selectedV675Refl U.as.val⟩
  · rintro U V W i j ⟨x,hx⟩ ⟨y,hy⟩
    exact ⟨.trans x y,(selectedV675Comp x y).trans (congrArg₂ (fun l m => l ≫ m) hx hy)⟩
  · intro x y w
    exact ⟨w,rfl⟩
end Native

section Absolute
variable {C : Type} [Category.{0} C] {X Y Z W : C}

theorem selectedV748Absolute (f : X ⟶ Y) (g : X ⟶ Z) (h : IsIso f ∨ IsIso g) :
    ∃ W : C, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W, f ≫ i = g ≫ j ∧ selectedV747Desc f g i j ∧
      ∀ (E : Type) [Category.{0} E] (J : C ⥤ E),
        selectedV747Desc (J.map f) (J.map g) (J.map i) (J.map j) := by
  obtain ⟨T,i,j,e,d⟩ := selectedV747One f g h
  refine ⟨T,i,j,e,d,?_⟩
  intro E inst J
  have sq : J.map f ≫ J.map i = J.map g ≫ J.map j := by
    rw [← J.map_comp,← J.map_comp,e]
  intro U a b eq
  rcases h with hf | hg
  · have k : f ≫ (inv f ≫ g) = g ≫ 𝟙 Z := by simp
    obtain ⟨r,⟨_,hr⟩,_⟩ := d Z _ _ k
    have h' : r ≫ j = 𝟙 T := by
      apply selectedV747Joint e d
      · apply (cancel_epi f).mp
        simp only [← Category.assoc,e,Category.comp_id]
        rw [Category.assoc g j r,hr,Category.comp_id]
      · rw [← Category.assoc,hr,Category.id_comp,Category.comp_id]
    letI : IsIso j := ⟨⟨r,hr,h'⟩⟩
    refine ⟨inv (J.map j) ≫ b,⟨?_,by simp⟩,?_⟩
    · apply (cancel_epi (J.map f)).mp
      rw [← Category.assoc,sq,Category.assoc,IsIso.hom_inv_id_assoc,eq]
    · intro t ht
      apply (cancel_epi (J.map j)).mp
      rw [ht.2,IsIso.hom_inv_id_assoc]
  · have k : f ≫ 𝟙 Y = g ≫ (inv g ≫ f) := by simp
    obtain ⟨r,⟨hr,_⟩,_⟩ := d Y _ _ k
    have h' : r ≫ i = 𝟙 T := by
      apply selectedV747Joint e d
      · rw [← Category.assoc,hr,Category.id_comp,Category.comp_id]
      · apply (cancel_epi g).mp
        simp only [← Category.assoc,← e,Category.comp_id]
        rw [Category.assoc f i r,hr,Category.comp_id]
    letI : IsIso i := ⟨⟨r,hr,h'⟩⟩
    refine ⟨inv (J.map i) ≫ a,⟨by simp,?_⟩,?_⟩
    · apply (cancel_epi (J.map g)).mp
      rw [← Category.assoc,← sq,Category.assoc,IsIso.hom_inv_id_assoc,eq]
    · intro t ht
      apply (cancel_epi (J.map i)).mp
      rw [ht.1,IsIso.hom_inv_id_assoc]
end Absolute

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
local notation "H₂" => selectedV688GlobalH
local notation "P₂" => SelectedV688Space selectedV688GlobalH A B
local notation "R₂" => selectedV722Comparison A B
local notation "K₂" => Nat × SelectedV623Flag


section Flags
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}

section Local
variable {q : SelectedV623Flag} {X Y Z W : SelectedV685Local L M q}

theorem selectedV748Leg (i : Y ⟶ W) {T : SelectedV685Local L M q} (u : Y ⟶ T)
    (r : ∀ e, selectedV685Object W e ⟶ selectedV685Object T e)
    (hr : ∀ e, i.app e ≫ r e = u.app e) (k : SelectedV658Generator) :
    (selectedV685Incoming L G k q).map (i.app k.2.1) ≫ selectedV685Square W k ≫
      (selectedV685Outgoing F M k q).map (r k.1) =
    (selectedV685Incoming L G k q).map (i.app k.2.1) ≫
      (selectedV685Incoming L G k q).map (r k.2.1) ≫ selectedV685Square T k := by
  rw [← Category.assoc,← i.comm k,Category.assoc,← Functor.map_comp,hr,u.comm k,
    ← Category.assoc,← Functor.map_comp,hr]

theorem selectedV748Flag (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ e, selectedV685ComponentWeight f e = 0 ∨ selectedV685ComponentWeight g e = 0) :
    ∃ W : SelectedV685Local L M q, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ selectedV747Desc f g i j := by
  classical
  have hh (e : Edge) : IsIso (f.app e) ∨ IsIso (g.app e) :=
    (h e).imp (selectedV679IsIso_iff_weight_zero _ _ (f.app e)).mpr
      (selectedV679IsIso_iff_weight_zero _ _ (g.app e)).mpr
  choose w i j hw using fun e => selectedV748Absolute (f.app e) (g.app e) (hh e)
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
    obtain ⟨s,⟨hi,hj⟩,_⟩ := (hw k.2.1).2.2 _ (selectedV685Incoming L G k q) _ _ _ eq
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
    refine selectedV747Joint ?_ ((hw k.2.1).2.2 _ (selectedV685Incoming L G k q)) _ _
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

theorem selectedV748Flags (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ q e, selectedV685ComponentWeight (f q) e = 0 ∨ selectedV685ComponentWeight (g q) e = 0) :
    ∃ W : SelectedV685Global L M, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV685Project L M s).map f)
          ((selectedV685Project L M s).map g) ((selectedV685Project L M s).map i)
          ((selectedV685Project L M s).map j) := by
  classical
  choose W i j spec using fun q => selectedV748Flag (f q) (g q) (h q)
  refine ⟨W,i,j,funext (fun q => (spec q).1),?_⟩
  intro s T u v e
  have aux (q : SelectedV623Over s) := (spec q.val).2 (T q) (u q) (v q) (congrFun e q)
  choose r hr using fun q => (aux q).exists
  refine ⟨r,⟨funext (fun q => (hr q).1),funext (fun q => (hr q).2)⟩,?_⟩
  rintro k ⟨hk,hl⟩
  funext q
  exact (aux q).unique ⟨congrFun hk q,congrFun hl q⟩ (hr q)
end Flags

theorem selectedV748Path (p : Quiver.Path A B) (X Y Z : selectedV688Fibre H₂ p)
    (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ n q e, selectedV745Part p f n q e = 0 ∨ selectedV745Part p g n q e = 0) :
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
    obtain ⟨w',i',j',e',d'⟩ := selectedV748Flags (L := U.steps) (M := V.steps) f' g' (h 0)
    exact ⟨(w,w'),(i,i'),(j,j'),_root_.Prod.ext e e',fun s => selectedV747Product (d s) (d' s)⟩

theorem selectedV748Sites {X Y Z : P₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ k e, selectedV746Part f k e = 0 ∨ selectedV746Part g k e = 0) :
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
      obtain ⟨w,i,j,e,d⟩ := selectedV748Path p x _ _ f g (fun n t => h (n,t))
      let J := CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
        (selectedV688Fibre H₂ t : Type)) p
      refine ⟨⟨p,w⟩,J.map i,J.map j,?_,fun s => selectedV747Sigma (H := selectedV700Site s) p (d s)⟩
      change J.map f ≫ J.map i = J.map g ≫ J.map j
      rw [← J.map_comp,← J.map_comp,e]

variable (D : SelectedV721Object A B)
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV748Disjoint {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ k e, selectedV746Part f.left k e = 0 ∨ selectedV746Part g.left k e = 0) :
    selectedV746Lift D f g := by
  obtain ⟨W,i,j,eq,d⟩ := selectedV748Sites f.left g.left h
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


theorem selectedV748Bound {U V : P₂} (f : U ⟶ V) (k : K₂) (e : Edge)
    (h : selectedV746Part f k e ≠ 0) : k.1 < U.1.length := by
  rcases U with ⟨p,x⟩
  rcases V with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₂ r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk u =>
    exact selectedV745SupportBound p x _ u k.1 k.2
      ((selectedV745SupportWeight p x _ u k.1 k.2).mpr ⟨e,Nat.pos_of_ne_zero h⟩)

theorem selectedV748Same {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (hf : selectedV743Atom A B D f) (k : K₂) (hk : selectedV746Support f.left k)
    (h : ∀ e, selectedV746Part f.left k e = 0 ∨ selectedV746Part g.left k e = 0) :
    selectedV746Lift D f g := by
  apply selectedV748Disjoint D f g
  intro l e
  by_cases hl : selectedV746Part f.left l e = 0
  · exact Or.inl hl
  · have sup : selectedV746Support f.left l := by
      rw [selectedV746Detect]
      refine ⟨?_,e,Nat.pos_of_ne_zero hl⟩
      exact selectedV748Bound f.left l e hl
    exact ((selectedV746Entrance D f hf).2.unique hk sup) ▸ h e

def selectedV748Overlap : Prop :=
  ∀ (X Y Z : E₂) (f : X ⟶ Y) (g : X ⟶ Z),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k e, 0 < selectedV746Part f.left k e → 0 < selectedV746Part g.left k e →
      selectedV746Lift D f g

theorem selectedV748Local : selectedV743Local A B D ↔ selectedV748Overlap D := by
  rw [selectedV747Local]
  constructor
  · intro h X Y Z f g hf hg k e he he'
    exact h X Y Z f g hf hg k k
      ((selectedV746Detect f.left k).mpr ⟨selectedV748Bound f.left k e (Nat.ne_of_gt he),e,he⟩)
      ((selectedV746Detect g.left k).mpr ⟨selectedV748Bound g.left k e (Nat.ne_of_gt he'),e,he'⟩) rfl
  · intro h X Y Z f g hf hg k l hk _ _
    by_cases m : ∃ e, 0 < selectedV746Part f.left k e ∧ 0 < selectedV746Part g.left k e
    · obtain ⟨e,x,y⟩ := m
      exact h X Y Z f g hf hg k e x y
    · apply selectedV748Same D f g hf k hk
      intro e
      by_cases x : selectedV746Part f.left k e = 0
      · exact Or.inl x
      · exact Or.inr (by by_contra y; exact m ⟨e,Nat.pos_of_ne_zero x,Nat.pos_of_ne_zero y⟩)

theorem selectedV748Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV748Overlap T :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV748Local T)))

#print axioms selectedV748Realize
#print axioms selectedV748Absolute
#print axioms selectedV748Leg
#print axioms selectedV748Flag
#print axioms selectedV748Flags
#print axioms selectedV748Path
#print axioms selectedV748Sites
#print axioms selectedV748Disjoint
#print axioms selectedV748Bound
#print axioms selectedV748Same
#print axioms selectedV748Overlap
#print axioms selectedV748Local
#print axioms selectedV748Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV748
