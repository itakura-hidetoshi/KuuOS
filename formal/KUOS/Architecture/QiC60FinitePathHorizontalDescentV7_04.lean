import KUOS.Architecture.QiC60FinitePathLimitV7_03

/-! Horizontal composition and face-supported descent on fixed finite paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV704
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
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B C : SelectedV688Vertex a b}

def selectedV704Split (D E F : Type) [Category.{0} D] [Category.{0} E] [Category.{0} F] :
    (D × (E × F)) ⥤ ((D × E) × F) where
  obj x := ((x.1,x.2.1),x.2.2)
  map f := ((f.1,f.2.1),f.2.2)
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV704Project (s : Site) (p : Quiver.Path A B) (q : Quiver.Path B C) :
    selectedV688Join selectedV688GlobalH p q ⋙ selectedV700Project s (p.comp q) =
      selectedV700Pair (selectedV700Project s p) (selectedV700Project s q) ⋙
        selectedV688Join (selectedV700Site s) p q := by
  induction q with
  | nil => rfl
  | @cons U V q d ih =>
    exact congrArg (fun L => selectedV704Split (selectedV688Fibre selectedV688GlobalH p)
      (selectedV688Fibre selectedV688GlobalH q) (selectedV688GlobalH U V) ⋙
        selectedV700Pair L (selectedV685Project U.steps V.steps s)) ih

theorem selectedV704Restrict {s t : Site} (h : s ≤ t)
    (p : Quiver.Path A B) (q : Quiver.Path B C) :
    selectedV688Join (selectedV700Site s) p q ⋙ selectedV700Restrict h (p.comp q) =
      selectedV700Pair (selectedV700Restrict h p) (selectedV700Restrict h q) ⋙
        selectedV688Join (selectedV700Site t) p q := by
  induction q with
  | nil => rfl
  | @cons U V q d ih =>
    exact congrArg (fun L => selectedV704Split (selectedV688Fibre (selectedV700Site s) p)
      (selectedV688Fibre (selectedV700Site s) q) (selectedV700Site s U V) ⋙
        selectedV700Pair L (selectedV685Restrict U.steps V.steps h)) ih

variable (p : Quiver.Path A B) (q : Quiver.Path B C)

theorem selectedV704Leg (T : Cone (selectedV703Diagram p)) {s t : Site} (h : s ≤ t) :
    (T.π.app s).toFunctor ⋙ selectedV700Restrict h p = (T.π.app t).toFunctor :=
  congrArg (fun m : T.pt ⟶ (selectedV703Diagram p).obj t => m.toFunctor)
    (T.w (homOfLE h))

variable (T : Cone (selectedV703Diagram p)) (U : Cone (selectedV703Diagram q))

def selectedV704Local (s : Site) :
    (T.pt × U.pt) ⥤ selectedV688Fibre (selectedV700Site s) (p.comp q) :=
  selectedV700Pair (T.π.app s).toFunctor (U.π.app s).toFunctor ⋙
    selectedV688Join (selectedV700Site s) p q

theorem selectedV704Compatible {s t : Site} (h : s ≤ t) :
    selectedV704Local p q T U s ⋙ selectedV700Restrict h (p.comp q) =
      selectedV704Local p q T U t := by
  have e := congrArg (fun F => selectedV700Pair (T.π.app s).toFunctor
    (U.π.app s).toFunctor ⋙ F) (selectedV704Restrict h p q)
  have k := congrArg₂ selectedV700Pair (selectedV704Leg p T h) (selectedV704Leg q U h)
  exact e.trans (congrArg (fun F => F ⋙ selectedV688Join (selectedV700Site t) p q) k)

def selectedV704Cone : Cone (selectedV703Diagram (p.comp q)) where
  pt := Cat.of (T.pt × U.pt)
  π :=
    { app s := (selectedV704Local p q T U s).toCatHom
      naturality {_ _} f := Cat.ext (selectedV704Compatible p q T U (leOfHom f)).symm }

def selectedV704Global : (T.pt × U.pt) ⥤ selectedV688Fibre selectedV688GlobalH (p.comp q) :=
  selectedV700Pair (selectedV703Lift p T) (selectedV703Lift q U) ⋙
    selectedV688Join selectedV688GlobalH p q

theorem selectedV704Fac (s : Site) :
    selectedV704Global p q T U ⋙ selectedV700Project s (p.comp q) =
      selectedV704Local p q T U s := by
  have e := congrArg (fun F => selectedV700Pair (selectedV703Lift p T)
    (selectedV703Lift q U) ⋙ F) (selectedV704Project s p q)
  have k := congrArg₂ selectedV700Pair (selectedV703Fac p T s) (selectedV703Fac q U s)
  exact e.trans (congrArg (fun F => F ⋙ selectedV688Join (selectedV700Site s) p q) k)

theorem selectedV704Descent :
    selectedV703Lift (p.comp q) (selectedV704Cone p q T U) =
      selectedV704Global p q T U := by
  have h := selectedV703Uniq (p.comp q) (selectedV704Cone p q T U)
    (selectedV704Global p q T U).toCatHom (fun s => Cat.ext (selectedV704Fac p q T U s))
  exact congrArg (fun m : (selectedV704Cone p q T U).pt ⟶
    (selectedV703Cone (p.comp q)).pt => m.toFunctor) h.symm

theorem selectedV704Weight (s : Site)
    {x x' : selectedV688Fibre (selectedV700Site s) p} (f : x ⟶ x')
    (y y' : selectedV688Fibre (selectedV700Site s) q) (g : y ⟶ y')
    (r : SelectedV623Over s) (e : Edge) :
    selectedV700Weight s (p.comp q)
      ((selectedV688Join (selectedV700Site s) p q).map ((f,g) : (x,y) ⟶ (x',y'))) r e =
      selectedV700Weight s p f r e + selectedV700Weight s q g r e := by
  induction q with
  | nil => rfl
  | cons q d ih =>
    rcases y with ⟨y,u⟩
    rcases y' with ⟨y',v⟩
    rcases g with ⟨g,k⟩
    exact (congrArg (fun n => n + selectedV685ComponentWeight (k r) e)
      (ih y y' g)).trans (Nat.add_assoc _ _ _)

theorem selectedV704Iso (s : Site)
    {x x' : selectedV688Fibre (selectedV700Site s) p} (f : x ⟶ x')
    (y y' : selectedV688Fibre (selectedV700Site s) q) (g : y ⟶ y') :
    IsIso ((selectedV688Join (selectedV700Site s) p q).map ((f,g) : (x,y) ⟶ (x',y'))) ↔
      IsIso f ∧ IsIso g := by
  rw [selectedV700Local (s := s) (p.comp q), selectedV700Local (s := s) p,
    selectedV700Local (s := s) q]
  constructor
  · intro h
    have k (r : SelectedV623Over s) (e : Edge) :=
      Nat.eq_zero_of_add_eq_zero ((selectedV704Weight p q s f y y' g r e).symm.trans (h r e))
    exact ⟨fun r e => (k r e).1, fun r e => (k r e).2⟩
  · rintro ⟨hf,hg⟩ r e
    exact (selectedV704Weight p q s f y y' g r e).trans (congrArg₂ Nat.add (hf r e) (hg r e))

#print axioms selectedV704Split
#print axioms selectedV704Project
#print axioms selectedV704Restrict
#print axioms selectedV704Leg
#print axioms selectedV704Local
#print axioms selectedV704Compatible
#print axioms selectedV704Cone
#print axioms selectedV704Global
#print axioms selectedV704Fac
#print axioms selectedV704Descent
#print axioms selectedV704Weight
#print axioms selectedV704Iso
end
end KUOS.Architecture.QiC60SharedEdgeV704
