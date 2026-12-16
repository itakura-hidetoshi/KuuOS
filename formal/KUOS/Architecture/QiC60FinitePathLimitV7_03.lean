import KUOS.Architecture.QiC60FinitePathObjectsV7_02

/-! Ordinary Cat limit of the face-supported diagram on fixed finite paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV703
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
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

def selectedV703Diagram (p : Quiver.Path A B) : Site ⥤ Cat.{0,0} where
  obj s := selectedV688Fibre (selectedV700Site s) p
  map f := (selectedV700Restrict (leOfHom f) p).toCatHom
  map_id s := Cat.ext (selectedV700Identity s p)
  map_comp f g := Cat.ext (selectedV700Compose (leOfHom f) (leOfHom g) p).symm

def selectedV703Cone (p : Quiver.Path A B) : Cone (selectedV703Diagram p) where
  pt := selectedV688Fibre selectedV688GlobalH p
  π :=
    { app s := (selectedV700Project s p).toCatHom
      naturality {_ _} f := Cat.ext (selectedV700Natural (leOfHom f) p).symm }

def selectedV703Pair {C D E : Type} [Category.{0} C] [Category.{0} D] [Category.{0} E]
    (F : C ⥤ D) (G : C ⥤ E) : C ⥤ (D × E) where
  obj x := (F.obj x, G.obj x)
  map f := (F.map f, G.map f)
  map_id x := _root_.Prod.ext (F.map_id x) (G.map_id x)
  map_comp f g := _root_.Prod.ext (F.map_comp f g) (G.map_comp f g)

def selectedV703First {C D E : Type} [Category.{0} C] [Category.{0} D] [Category.{0} E]
    (F : C ⥤ (D × E)) : C ⥤ D where
  obj x := (F.obj x).1
  map f := (F.map f).1
  map_id x := congrArg _root_.Prod.fst (F.map_id x)
  map_comp f g := congrArg _root_.Prod.fst (F.map_comp f g)

def selectedV703Last {C D E : Type} [Category.{0} C] [Category.{0} D] [Category.{0} E]
    (F : C ⥤ (D × E)) : C ⥤ E where
  obj x := (F.obj x).2
  map f := (F.map f).2
  map_id x := congrArg _root_.Prod.snd (F.map_id x)
  map_comp f g := congrArg _root_.Prod.snd (F.map_comp f g)

theorem selectedV703Empty {C : Type} [Category.{0} C] (F G : C ⥤ Discrete PUnit) : F = G := by
  exact CategoryTheory.Functor.ext (F := F) (G := G)
    (fun _ => Subsingleton.elim _ _) (fun _ _ _ => Subsingleton.elim _ _)

theorem selectedV703Universal (C : Cat.{0,0}) (p : Quiver.Path A B)
    (L : ∀ s : Site, C ⥤ selectedV688Fibre (selectedV700Site s) p)
    (h : ∀ (s t : Site) (k : s ≤ t), L s ⋙ selectedV700Restrict k p = L t) :
    ∃! F : C ⥤ selectedV688Fibre selectedV688GlobalH p,
      ∀ s, F ⋙ selectedV700Project s p = L s := by
  induction p with
  | nil =>
    let F : C ⥤ Discrete PUnit := (Functor.const C).obj (⟨PUnit.unit⟩ : Discrete PUnit)
    exact ⟨F, fun _ => selectedV703Empty _ _, fun _ _ => selectedV703Empty _ _⟩
  | @cons U V p d ih =>
    let P : ∀ s : Site, C ⥤ selectedV688Fibre (selectedV700Site s) p :=
      fun s => selectedV703First (L s)
    let Q : ∀ s : Site, C ⥤ SelectedV685Fibre U.steps V.steps s :=
      fun s => selectedV703Last (L s)
    have hp : ∀ (s t : Site) (k : s ≤ t), P s ⋙ selectedV700Restrict k p = P t :=
      fun s t k => congrArg selectedV703First (h s t k)
    have hq : ∀ (s t : Site) (k : s ≤ t),
        Q s ⋙ selectedV685Restrict U.steps V.steps k = Q t :=
      fun s t k => congrArg selectedV703Last (h s t k)
    obtain ⟨F,hF,uF⟩ := ih P hp
    let T : Cone (selectedV685Diagram U.steps V.steps) :=
      { pt := C
        π :=
          { app s := (Q s).toCatHom
            naturality {s t} f := Cat.ext (hq s t (leOfHom f)).symm } }
    let I := selectedV685IsLimit U.steps V.steps
    let G : C ⥤ SelectedV685Global U.steps V.steps := (I.lift T).toFunctor
    have hG (s : Site) : G ⋙ selectedV685Project U.steps V.steps s = Q s :=
      congrArg (fun m : C ⟶ (selectedV685Diagram U.steps V.steps).obj s => m.toFunctor)
        (I.fac T s)
    refine ⟨selectedV703Pair F G, ?_, ?_⟩
    · intro s
      exact congrArg₂ selectedV703Pair (hF s) (hG s)
    · intro M hm
      have e : selectedV703First M = F :=
        uF _ (fun s => congrArg selectedV703First (hm s))
      have k : (selectedV703Last M).toCatHom = I.lift T := by
        apply I.uniq T
        intro s
        exact Cat.ext (congrArg selectedV703Last (hm s))
      have j : selectedV703Last M = G :=
        congrArg (fun m : C ⟶ (selectedV685Cone U.steps V.steps).pt => m.toFunctor) k
      exact congrArg₂ selectedV703Pair e j

theorem selectedV703Exists (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p)) :
    ∃! F : T.pt ⥤ selectedV688Fibre selectedV688GlobalH p,
      ∀ s, F ⋙ selectedV700Project s p = (T.π.app s).toFunctor := by
  apply selectedV703Universal T.pt p
  intro s t k
  exact congrArg (fun m : T.pt ⟶ (selectedV703Diagram p).obj t => m.toFunctor)
    (T.w (homOfLE k))

def selectedV703Lift (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p)) :
    T.pt ⥤ selectedV688Fibre selectedV688GlobalH p :=
  Classical.choose (selectedV703Exists p T)

theorem selectedV703Fac (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p)) (s : Site) :
    selectedV703Lift p T ⋙ selectedV700Project s p = (T.π.app s).toFunctor :=
  (Classical.choose_spec (selectedV703Exists p T)).1 s

theorem selectedV703Uniq (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p))
    (m : T.pt ⟶ (selectedV703Cone p).pt)
    (h : ∀ s, m ≫ (selectedV703Cone p).π.app s = T.π.app s) :
    m = (selectedV703Lift p T).toCatHom := by
  apply Cat.ext
  apply (Classical.choose_spec (selectedV703Exists p T)).2 m.toFunctor
  intro s
  exact congrArg (fun n : T.pt ⟶ (selectedV703Diagram p).obj s => n.toFunctor) (h s)

def selectedV703IsLimit (p : Quiver.Path A B) : IsLimit (selectedV703Cone p) where
  lift T := (selectedV703Lift p T).toCatHom
  fac T s := Cat.ext (selectedV703Fac p T s)
  uniq := selectedV703Uniq p

theorem selectedV703Objects (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p))
    (x : T.pt) :
    selectedV702Glue p (fun P => (T.π.app (Site.face P)).toFunctor.obj x) =
      (selectedV703Lift p T).obj x := by
  apply (selectedV702FaceEquiv p).injective
  funext P
  exact (selectedV702Right p (fun Q => (T.π.app (Site.face Q)).toFunctor.obj x) P).trans
    (congrArg (fun F : T.pt ⥤ selectedV688Fibre (selectedV700Site (Site.face P)) p =>
      F.obj x) (selectedV703Fac p T (Site.face P))).symm

theorem selectedV703Morphisms (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p))
    {x y : T.pt} (f : x ⟶ y) :
    selectedV701Glue p ((selectedV703Lift p T).obj x) ((selectedV703Lift p T).obj y)
      (fun s => selectedV701Transport (selectedV703Fac p T s).symm x y
        ((T.π.app s).toFunctor.map f)) = (selectedV703Lift p T).map f := by
  have e : (fun s => selectedV701Transport (selectedV703Fac p T s).symm x y
      ((T.π.app s).toFunctor.map f)) =
      (fun s => (selectedV700Project s p).map ((selectedV703Lift p T).map f)) :=
    funext (fun s => selectedV701Map (selectedV703Fac p T s).symm x y f)
  rw [e]
  exact (selectedV701Equiv p _ _).symm_apply_apply ((selectedV703Lift p T).map f)

#print axioms selectedV703Diagram
#print axioms selectedV703Cone
#print axioms selectedV703Pair
#print axioms selectedV703First
#print axioms selectedV703Last
#print axioms selectedV703Empty
#print axioms selectedV703Universal
#print axioms selectedV703Exists
#print axioms selectedV703Lift
#print axioms selectedV703Fac
#print axioms selectedV703Uniq
#print axioms selectedV703IsLimit
#print axioms selectedV703Objects
#print axioms selectedV703Morphisms
end
end KUOS.Architecture.QiC60SharedEdgeV703
