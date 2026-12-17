import KUOS.Architecture.QiC60TotalHorizontalDescentV7_09

/-! Effective isomorphism descent for the face-supported total path diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV710
open CategoryTheory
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
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV679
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

theorem selectedV710Local {F G : SelectedV665Receiver a b}
    {M : SelectedV671Steps F} {N : SelectedV671Steps G} {q : SelectedV623Flag}
    {W V : SelectedV685Local M N q} (f g : W ⟶ V) (hf : IsIso f) (hg : IsIso g) :
    f = g := by
  apply selectedV685Hom_ext
  intro e
  obtain ⟨h,r⟩ := selectedV678ZeroWeightEqToHom _ _ (f.app e)
    ((selectedV699Local f).mp hf e)
  obtain ⟨k,s⟩ := selectedV678ZeroWeightEqToHom _ _ (g.app e)
    ((selectedV699Local g).mp hg e)
  exact r.trans s.symm

theorem selectedV710Eval {I : Type} {E : I → Type} [∀ i, Category.{0} (E i)]
    {x y : ∀ i, E i} (f : x ⟶ y) (h : IsIso f) (i : I) : IsIso (f i) :=
  ⟨⟨(inv f) i, congrFun (IsIso.hom_inv_id f) i, congrFun (IsIso.inv_hom_id f) i⟩⟩

theorem selectedV710Product {E F : Type} [Category.{0} E] [Category.{0} F]
    {x y : E × F} (f : x ⟶ y) (h : IsIso f) : IsIso f.1 ∧ IsIso f.2 :=
  ⟨(CategoryTheory.Prod.fst E F).map_isIso f, (CategoryTheory.Prod.snd E F).map_isIso f⟩

section Fibres
variable {A B : SelectedV688Vertex a b}

theorem selectedV710Fibre (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f g : x ⟶ y)
    (hf : IsIso f) (hg : IsIso g) : f = g := by
  induction p with
  | nil =>
    let X : Discrete PUnit := x
    let Y : Discrete PUnit := y
    exact Subsingleton.elim (α := X ⟶ Y) _ _
  | @cons U V p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    have r := selectedV710Product (E := selectedV688Fibre (selectedV700Site s) p)
      (F := selectedV700Site s U V) (x := (x,u)) (y := (y,v)) f hf
    have k := selectedV710Product (E := selectedV688Fibre (selectedV700Site s) p)
      (F := selectedV700Site s U V) (x := (x,u)) (y := (y,v)) g hg
    refine _root_.Prod.ext (ih x y f.1 g.1 r.1 k.1) ?_
    funext q
    exact selectedV710Local (f.2 q) (g.2 q)
      (selectedV710Eval (E := fun i : SelectedV623Over s =>
        SelectedV685Local U.steps V.steps i.val) (x := u) (y := v) f.2 r.2 q)
      (selectedV710Eval (E := fun i : SelectedV623Over s =>
        SelectedV685Local U.steps V.steps i.val) (x := u) (y := v) g.2 k.2 q)

theorem selectedV710Thin (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f g : X ⟶ Y) (hf : IsIso f) (hg : IsIso g) : f = g := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      exact congrArg (fun u => CategoryTheory.Sigma.SigmaHom.mk u)
        (selectedV710Fibre s p _ _ f g
          ((selectedV699Fibre (selectedV700Site s) p f).mp hf)
          ((selectedV699Fibre (selectedV700Site s) p g).mp hg))

theorem selectedV710IsoExt (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f g : X ≅ Y) : f = g := by
  apply CategoryTheory.Iso.ext
  exact selectedV710Thin s f.hom g.hom (by infer_instance) (by infer_instance)

theorem selectedV710Recover (p : Quiver.Path A B) (l : selectedV702Family p)
    (h : ∀ (s t : Site) (k : s ≤ t),
      Nonempty ((selectedV700Restrict k p).obj (l s) ≅ l t)) (s : Site) :
    Nonempty ((selectedV700Project s p).obj
      (selectedV702Glue p (fun P => l (Site.face P))) ≅ l s) := by
  induction p with
  | nil =>
    exact ⟨eqToIso (Subsingleton.elim (α := Discrete PUnit) _ _)⟩
  | @cons U V p d ih =>
    let m : selectedV702Family p := fun i => (l i).1
    have hm (i j : Site) (k : i ≤ j) :
        Nonempty ((selectedV700Restrict k p).obj (m i) ≅ m j) := by
      obtain ⟨r⟩ := h i j k
      exact ⟨(CategoryTheory.Prod.fst (selectedV688Fibre (selectedV700Site j) p)
        (selectedV700Site j U V)).mapIso r⟩
    obtain ⟨z⟩ := ih m hm
    have last (q : SelectedV623Over s) :
        Nonempty ((l (Site.face (selectedV623Face q.val))).2 ⟨q.val, le_rfl⟩ ≅
          (l s).2 q) := by
      let j := Site.face (selectedV623Face q.val)
      obtain ⟨r⟩ := h s j q.property
      let w := (CategoryTheory.Prod.snd (selectedV688Fibre (selectedV700Site j) p)
        (selectedV700Site j U V)).mapIso r
      let i : SelectedV623Over j := ⟨q.val, le_rfl⟩
      exact ⟨⟨w.inv i, w.hom i, congrFun w.inv_hom_id i, congrFun w.hom_inv_id i⟩⟩
    let e := fun q => Classical.choice (last q)
    refine ⟨⟨(z.hom,fun q => (e q).hom), (z.inv,fun q => (e q).inv), ?_, ?_⟩⟩
    · exact _root_.Prod.ext z.hom_inv_id (funext (fun q => (e q).hom_inv_id))
    · exact _root_.Prod.ext z.inv_hom_id (funext (fun q => (e q).inv_hom_id))

end Fibres
variable (A B : SelectedV688Vertex a b)

def selectedV710Data (X : selectedV707Family A B) :=
  ∀ (s t : Site) (h : s ≤ t), (selectedV706Restrict A B h).obj (X s) ≅ X t

theorem selectedV710Shape (X : selectedV707Family A B) (d : selectedV710Data A B X) :
    ∃! p : Quiver.Path A B, ∀ s, (X s).1 = p :=
  selectedV707Comparison A B X (fun s t h => Or.inl ⟨(d s t h).hom⟩)

theorem selectedV710Normalize (X : selectedV707Family A B) (d : selectedV710Data A B X)
    (s : Site) : d s s le_rfl = eqToIso (congrArg
      (fun F : SelectedV688Space (selectedV700Site s) A B ⥤
        SelectedV688Space (selectedV700Site s) A B => F.obj (X s))
        (selectedV706Identity A B s)) :=
  selectedV710IsoExt s _ _

theorem selectedV710Cocycle (X : selectedV707Family A B) (d : selectedV710Data A B X)
    {s t u : Site} (h : s ≤ t) (k : t ≤ u) :
    (selectedV706Restrict A B k).mapIso (d s t h) ≪≫ d t u k =
      eqToIso (congrArg (fun F : SelectedV688Space (selectedV700Site s) A B ⥤
        SelectedV688Space (selectedV700Site u) A B => F.obj (X s))
        (selectedV706Compose A B h k)) ≪≫ d s u (le_trans h k) :=
  selectedV710IsoExt u _ _

def selectedV710Frame (X : selectedV707Family A B)
    (Y : SelectedV688Space selectedV688GlobalH A B) :=
  ∀ s : Site, (selectedV706Project A B s).obj Y ≅ X s

def selectedV710Realizes (X : selectedV707Family A B) (d : selectedV710Data A B X)
    (Y : SelectedV688Space selectedV688GlobalH A B) (e : selectedV710Frame A B X Y) : Prop :=
  ∀ (s t : Site) (h : s ≤ t),
    (selectedV706Restrict A B h).mapIso (e s) ≪≫ d s t h =
      eqToIso (congrArg (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
        SelectedV688Space (selectedV700Site t) A B => F.obj Y)
        (selectedV706Natural A B h)) ≪≫ e t

theorem selectedV710Exists (X : selectedV707Family A B) (d : selectedV710Data A B X) :
    ∃ Y : SelectedV688Space selectedV688GlobalH A B,
      ∃! e : selectedV710Frame A B X Y, selectedV710Realizes A B X d Y e := by
  obtain ⟨p,hp,_⟩ := selectedV710Shape A B X d
  obtain ⟨l,hl⟩ := selectedV707Split A B X p hp
  let J := fun t : Site => CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site t) r : Type)) p
  have h (s t : Site) (k : s ≤ t) :
      Nonempty ((selectedV700Restrict k p).obj (l s) ≅ l t) := by
    let r : (J t).obj ((selectedV700Restrict k p).obj (l s)) ≅ (J t).obj (l t) :=
      (selectedV706Restrict A B k).mapIso (eqToIso (hl s).symm) ≪≫ d s t k ≪≫ eqToIso (hl t)
    let ff := Functor.FullyFaithful.ofFullyFaithful (J t)
    let f := ff.preimage r.hom
    have hf : (J t).map f = r.hom := ff.map_preimage _
    have hi : IsIso f := (selectedV699Reflect (J t) ff f).mp (by rw [hf]; infer_instance)
    exact ⟨asIso f⟩
  let y := selectedV702Glue p (fun P => l (Site.face P))
  let e : selectedV710Frame A B X ⟨p,y⟩ := fun s =>
    (J s).mapIso (Classical.choice (selectedV710Recover p l h s)) ≪≫ eqToIso (hl s).symm
  exact ⟨⟨p,y⟩, e, fun _ t _ => selectedV710IsoExt t _ _,
    fun e' _ => funext (fun s => selectedV710IsoExt s (e' s) (e s))⟩

theorem selectedV710Transport {C D : Type} [Category.{0} C] [Category.{0} D]
    {F G : C ⥤ D} (h : F = G) (x y : C) (f : F.obj x ⟶ F.obj y) (hi : IsIso f) :
    IsIso (selectedV701Transport h x y f) := by
  cases h
  exact hi

theorem selectedV710Unique (X : selectedV707Family A B)
    (Y Z : SelectedV688Space selectedV688GlobalH A B)
    (e : selectedV710Frame A B X Y) (r : selectedV710Frame A B X Z) :
    ∃! u : Y ≅ Z, ∀ s : Site, (selectedV706Project A B s).mapIso u ≪≫ r s = e s := by
  let l := fun s : Site => e s ≪≫ (r s).symm
  have h : selectedV708Compatible A B Y Z (fun s => (l s).hom) := by
    intro s t k
    exact selectedV710Thin t _ _
      (selectedV710Transport (selectedV706Natural A B k) Y Z _
        ((selectedV706Restrict A B k).map_isIso (l s).hom)) (by infer_instance)
  obtain ⟨f,hf,_⟩ := (selectedV708Unique A B Y Z _).mp h
  have hi : IsIso f := (selectedV706Faces A B f).mpr (by
    intro P
    rw [hf]
    infer_instance)
  refine ⟨asIso f,fun s => selectedV710IsoExt s _ _,?_⟩
  intro v _
  apply CategoryTheory.Iso.ext
  apply selectedV706Faithful A B
  intro P
  exact congrArg CategoryTheory.Iso.hom (selectedV710IsoExt (Site.face P)
    ((selectedV706Project A B (Site.face P)).mapIso v)
    ((selectedV706Project A B (Site.face P)).mapIso (asIso f)))

theorem selectedV710Descent (X : selectedV707Family A B) :
    Nonempty (selectedV710Data A B X) ↔
      ∃ Y : SelectedV688Space selectedV688GlobalH A B, Nonempty (selectedV710Frame A B X Y) := by
  constructor
  · rintro ⟨d⟩
    obtain ⟨Y,e,_⟩ := selectedV710Exists A B X d
    exact ⟨Y,⟨e⟩⟩
  · rintro ⟨Y,⟨e⟩⟩
    refine ⟨fun s t h => ?_⟩
    exact (selectedV706Restrict A B h).mapIso (e s).symm ≪≫
      eqToIso (congrArg (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
        SelectedV688Space (selectedV700Site t) A B => F.obj Y)
        (selectedV706Natural A B h)) ≪≫ e t

#print axioms selectedV710Local
#print axioms selectedV710Eval
#print axioms selectedV710Product
#print axioms selectedV710Fibre
#print axioms selectedV710Thin
#print axioms selectedV710IsoExt
#print axioms selectedV710Recover
#print axioms selectedV710Data
#print axioms selectedV710Shape
#print axioms selectedV710Normalize
#print axioms selectedV710Cocycle
#print axioms selectedV710Frame
#print axioms selectedV710Realizes
#print axioms selectedV710Exists
#print axioms selectedV710Transport
#print axioms selectedV710Unique
#print axioms selectedV710Descent
end
end KUOS.Architecture.QiC60SharedEdgeV710
