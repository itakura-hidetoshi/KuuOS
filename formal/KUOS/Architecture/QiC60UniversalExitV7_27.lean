import KUOS.Architecture.QiC60ZeroDescentV7_26

/-! Face reconstruction of arrows and universal exits from directed descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV727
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
variable {A B : SelectedV688Vertex a b}

def selectedV727Fibre (s : Site) {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    (x y : selectedV688Fibre (selectedV700Site s) p) →
    (∀ (P : Polygon) (h : s ≤ Site.face P),
      (selectedV700Restrict h p).obj x ⟶ (selectedV700Restrict h p).obj y) → (x ⟶ y)
  | _, .nil, x, y, _ => eqToHom (Subsingleton.elim (α := Discrete PUnit) x y)
  | _, .cons p _, x, y, l =>
    (selectedV727Fibre s p x.1 y.1 (fun P h => (l P h).1),
      fun q => (l (selectedV623Face q.val) q.property).2 ⟨q.val, le_rfl⟩)

theorem selectedV727Recover (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p)
    (l : ∀ (P : Polygon) (h : s ≤ Site.face P),
      (selectedV700Restrict h p).obj x ⟶ (selectedV700Restrict h p).obj y)
    (P : Polygon) (h : s ≤ Site.face P) :
    (selectedV700Restrict h p).map (selectedV727Fibre s p x y l) = l P h := by
  induction p with
  | nil =>
    let X : Discrete PUnit := x
    let Y : Discrete PUnit := y
    exact Subsingleton.elim (α := X ⟶ Y) _ _
  | cons p d ih =>
    refine _root_.Prod.ext (ih x.1 y.1 (fun Q k => (l Q k).1)) ?_
    funext q
    rcases q with ⟨q,hq⟩
    change P = selectedV623Face q at hq
    subst P
    rfl

theorem selectedV727Left (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f : x ⟶ y) :
    selectedV727Fibre s p x y (fun _ h => (selectedV700Restrict h p).map f) = f := by
  induction p with
  | nil =>
    let X : Discrete PUnit := x
    let Y : Discrete PUnit := y
    exact Subsingleton.elim (α := X ⟶ Y) _ _
  | cons p d ih => exact _root_.Prod.ext (ih x.1 y.1 f.1) rfl

variable (A B : SelectedV688Vertex a b)

theorem selectedV727Faces (s : Site) (x y : SelectedV688Space (selectedV700Site s) A B)
    (e : x.1 = y.1)
    (l : ∀ (P : Polygon) (h : s ≤ Site.face P),
      (selectedV706Restrict A B h).obj x ⟶ (selectedV706Restrict A B h).obj y) :
    ∃! f : x ⟶ y, ∀ (P : Polygon) (h : s ≤ Site.face P),
      (selectedV706Restrict A B h).map f = l P h := by
  rcases x with ⟨p,x⟩
  rcases y with ⟨q,y⟩
  change p = q at e
  subst q
  let J := fun t : Site => CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site t) r : Type)) p
  let ff := fun t => Functor.FullyFaithful.ofFullyFaithful (J t)
  let m := fun (P : Polygon) (h : s ≤ Site.face P) => (ff (Site.face P)).preimage
    (X := (selectedV700Restrict h p).obj x) (Y := (selectedV700Restrict h p).obj y) (l P h)
  have hm (P : Polygon) (h : s ≤ Site.face P) :
      (J (Site.face P)).map (m P h) = l P h := (ff _).map_preimage _
  refine ⟨(J s).map (selectedV727Fibre s p x y m), fun P h =>
    (congrArg (fun u => (J (Site.face P)).map u)
      (selectedV727Recover s p x y m P h)).trans (hm P h), ?_⟩
  intro f hf
  let g := (ff s).preimage (X := x) (Y := y) f
  have hg : (J s).map g = f := (ff s).map_preimage _
  have he : (fun (P : Polygon) (h : s ≤ Site.face P) =>
      (selectedV700Restrict h p).map g) = m := by
    funext P h
    apply (J (Site.face P)).map_injective
    exact (congrArg (fun u => (selectedV706Restrict A B h).map u) hg).trans
      ((hf P h).trans (hm P h).symm)
  exact hg.symm.trans (congrArg (fun u => (J s).map u)
    ((selectedV727Left s p x y g).symm.trans (congrArg (selectedV727Fibre s p x y) he)))

theorem selectedV727Local (s : Site) {x y : SelectedV688Space (selectedV700Site s) A B}
    (f g : x ⟶ y) (h : ∀ (P : Polygon) (k : s ≤ Site.face P),
      (selectedV706Restrict A B k).map f = (selectedV706Restrict A B k).map g) : f = g :=
  (selectedV727Faces A B s x y (selectedV688ShapeHom (selectedV700Site s) f)
    (fun _ k => (selectedV706Restrict A B k).map g)).unique h (fun _ _ => rfl)

theorem selectedV727Natural {S T : Type} [Category.{0} S] [Category.{0} T]
    {F G : S ⥤ T} (e : F = G) {x y : S} (f : x ⟶ y) :
    F.map f ≫ (eqToIso (congrArg (fun K : S ⥤ T => K.obj y) e)).hom =
      (eqToIso (congrArg (fun K : S ⥤ T => K.obj x) e)).hom ≫ G.map f := by
  cases e
  exact (Category.comp_id _).trans (Category.id_comp _).symm

variable {X Y : SelectedV721Object A B}

theorem selectedV727Ext (z : selectedV720Zero A B Y.family Y.glue) (f g : X ⟶ Y)
    (h : ∀ P, f.val (Site.face P) = g.val (Site.face P)) : f = g := by
  apply Subtype.ext
  funext s
  apply selectedV727Local A B s
  intro P k
  letI := (selectedV720Iso A B Y.family Y.glue).mp z s _ k
  apply (cancel_mono (Y.glue s _ k)).mp
  rw [f.property s _ k, g.property s _ k, h P]

theorem selectedV727Lift (z : selectedV720Zero A B Y.family Y.glue)
    (l : ∀ P, X.family (Site.face P) ⟶ Y.family (Site.face P)) :
    ∃! f : X ⟶ Y, ∀ P, f.val (Site.face P) = l P := by
  obtain ⟨p,hp,_⟩ := selectedV707Comparison A B X.family (fun i j h => Or.inl ⟨X.glue i j h⟩)
  obtain ⟨q,hq,_⟩ := selectedV707Comparison A B Y.family (fun i j h => Or.inl ⟨Y.glue i j h⟩)
  have ep : p = q := (hp (Site.face (.pentagon .north))).symm.trans
    ((selectedV688ShapeHom (selectedV700Site (Site.face (.pentagon .north)))
      (l (.pentagon .north))).trans (hq _))
  have hi := (selectedV720Iso A B Y.family Y.glue).mp z
  have aux (s : Site) : ∃ f : X.family s ⟶ Y.family s, ∀ (P : Polygon) (h : s ≤ Site.face P),
      (selectedV706Restrict A B h).map f ≫ Y.glue s _ h = X.glue s _ h ≫ l P := by
    let i (P : Polygon) (h : s ≤ Site.face P) := @asIso _ _ _ _ (Y.glue s _ h) (hi s _ h)
    obtain ⟨f,hf,_⟩ := selectedV727Faces A B s (X.family s) (Y.family s)
      ((hp s).trans (ep.trans (hq s).symm)) (fun P h => (X.glue s _ h ≫ l P) ≫ (i P h).inv)
    refine ⟨f, fun P h => ?_⟩
    rw [hf P h]
    exact
      (Category.assoc _ (i P h).inv (i P h).hom).trans
        ((congrArg (fun w => (X.glue s _ h ≫ l P) ≫ w) (i P h).inv_hom_id).trans
          (Category.comp_id _))
  choose r hr using aux
  have hc : selectedV719Compatible A B X.glue Y.glue r := by
    intro s t h
    apply selectedV727Local A B t
    intro P k
    letI := hi t _ k
    apply (cancel_mono (Y.glue t _ k)).mp
    have hn : (selectedV706Restrict A B k).map ((selectedV706Restrict A B h).map (r s)) ≫
        (selectedV720Transport A B Y.family h k).hom =
        (selectedV720Transport A B X.family h k).hom ≫
          (selectedV706Restrict A B (le_trans h k)).map (r s) :=
      selectedV727Natural (selectedV706Compose A B h k) (r s)
    rw [Functor.map_comp, Functor.map_comp, Category.assoc, Y.coherent s t _ h k,
      ← Category.assoc, hn, Category.assoc, hr s P (le_trans h k),
      ← Category.assoc, ← X.coherent s t _ h k, Category.assoc,
      Category.assoc _ ((selectedV706Restrict A B k).map (r t)) (Y.glue t _ k),
      hr t P k]
  have hd (P : Polygon) : r (Site.face P) = l P := by
    let s := Site.face P
    have w := hr s P le_rfl
    rw [selectedV720Normalize A B Y.family Y.glue s,
      selectedV720Normalize A B X.family X.glue s,
      selectedV727Natural (selectedV706Identity A B s) (r s)] at w
    exact (cancel_epi _).mp w
  exact ⟨⟨r,hc⟩, hd, fun f hf => selectedV727Ext A B z f ⟨r,hc⟩
    (fun P => (hf P).trans (hd P).symm)⟩

theorem selectedV727Zero (U : SelectedV688Space selectedV688GlobalH A B) :
    selectedV720Zero A B ((selectedV722Comparison A B).obj U).family
      ((selectedV722Comparison A B).obj U).glue :=
  (selectedV721Image A B _).mp ⟨(selectedV713Comparison A B).obj U, ⟨Iso.refl _⟩⟩

theorem selectedV727Exit (D : SelectedV721Object A B) :
    ∃ (U : SelectedV688Space selectedV688GlobalH A B)
      (r : D ⟶ (selectedV722Comparison A B).obj U),
      (∀ P, IsIso (r.val (Site.face P))) ∧
      ∀ Z : SelectedV721Object A B, selectedV720Zero A B Z.family Z.glue →
        ∀ l : D ⟶ Z, ∃! f : (selectedV722Comparison A B).obj U ⟶ Z, r ≫ f = l := by
  obtain ⟨p,hp,_⟩ := selectedV707Comparison A B D.family (fun i j h => Or.inl ⟨D.glue i j h⟩)
  obtain ⟨x,hx⟩ := selectedV707Split A B D.family p hp
  let L : selectedV702Faces p := fun P => x (Site.face P)
  let U : SelectedV688Space selectedV688GlobalH A B := ⟨p,selectedV702Glue p L⟩
  let T := (selectedV722Comparison A B).obj U
  have e (P : Polygon) : D.family (Site.face P) = T.family (Site.face P) :=
    (hx _).trans (congrArg (fun w : selectedV688Fibre (selectedV700Site (Site.face P)) p =>
      (⟨p,w⟩ : SelectedV688Space (selectedV700Site (Site.face P)) A B))
      (selectedV702Right p L P).symm)
  obtain ⟨r,hr,_⟩ := selectedV727Lift A B (X := D) (selectedV727Zero A B U)
    (fun P => eqToHom (e P))
  have hi (P : Polygon) : IsIso (r.val (Site.face P)) := by rw [hr P]; infer_instance
  refine ⟨U,r,hi,?_⟩
  intro Z z l
  let i (P : Polygon) := @asIso _ _ _ _ (r.val (Site.face P)) (hi P)
  obtain ⟨f,hf,_⟩ := selectedV727Lift A B (X := T) (Y := Z) z
    (fun P => (i P).inv ≫ l.val (Site.face P))
  have h : r ≫ f = l := by
    apply selectedV727Ext A B z
    intro P
    change r.val (Site.face P) ≫ f.val (Site.face P) = _
    rw [hf P]
    exact (i P).hom_inv_id_assoc _
  refine ⟨f,h,?_⟩
  intro g hg
  apply selectedV727Ext A B z
  intro P
  letI := hi P
  apply (cancel_epi (r.val (Site.face P))).mp
  exact congrArg (fun w : D ⟶ Z => w.val (Site.face P)) (hg.trans h.symm)

theorem selectedV727Universal (D : SelectedV721Object A B) :
    ∃ (U : SelectedV688Space selectedV688GlobalH A B)
      (r : D ⟶ (selectedV722Comparison A B).obj U),
      ∀ (V : SelectedV688Space selectedV688GlobalH A B)
        (l : D ⟶ (selectedV722Comparison A B).obj V),
        ∃! f : U ⟶ V, r ≫ (selectedV722Comparison A B).map f = l := by
  obtain ⟨U,r,_,h⟩ := selectedV727Exit A B D
  refine ⟨U,r,?_⟩
  intro V l
  obtain ⟨g,hg,hu⟩ := h _ (selectedV727Zero A B V) l
  let F := selectedV723Full A B
  refine ⟨F.preimage g, ?_, ?_⟩
  · exact (congrArg (fun w => r ≫ w) (F.map_preimage g)).trans hg
  · intro f hf
    exact (F.preimage_map f).symm.trans (congrArg F.preimage (hu _ hf))

#print axioms selectedV727Fibre
#print axioms selectedV727Recover
#print axioms selectedV727Left
#print axioms selectedV727Faces
#print axioms selectedV727Local
#print axioms selectedV727Natural
#print axioms selectedV727Ext
#print axioms selectedV727Lift
#print axioms selectedV727Zero
#print axioms selectedV727Exit
#print axioms selectedV727Universal
end
end KUOS.Architecture.QiC60SharedEdgeV727
