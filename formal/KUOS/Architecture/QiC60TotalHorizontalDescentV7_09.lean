import KUOS.Architecture.QiC60TotalPathLimitV7_08

/-! Horizontal composition, coherence and obstruction weights on total path limits.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV709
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

theorem selectedV709Ext {I J : Type} {X : I → Type} {Y : J → Type}
    [∀ i, Category.{0} (X i)] [∀ j, Category.{0} (Y j)] {Z : Type} [Category.{0} Z]
    (F G : ((Σ i, X i) × (Σ j, Y j)) ⥤ Z)
    (h : ∀ i j, selectedV700Pair (CategoryTheory.Sigma.incl (C := X) i)
      (CategoryTheory.Sigma.incl (C := Y) j) ⋙ F =
      selectedV700Pair (CategoryTheory.Sigma.incl (C := X) i)
        (CategoryTheory.Sigma.incl (C := Y) j) ⋙ G) : F = G := by
  apply CategoryTheory.Functor.hext
  · rintro ⟨⟨i,x⟩,⟨j,y⟩⟩
    exact congrArg (fun L : (X i × Y j) ⥤ Z => L.obj (x,y)) (h i j)
  · rintro ⟨⟨i,x⟩,⟨j,y⟩⟩ ⟨⟨k,u⟩,⟨l,v⟩⟩ ⟨f,g⟩
    change CategoryTheory.Sigma.SigmaHom (C := X) ⟨i,x⟩ ⟨k,u⟩ at f
    change CategoryTheory.Sigma.SigmaHom (C := Y) ⟨j,y⟩ ⟨l,v⟩ at g
    cases f with
    | mk f =>
      cases g with
      | mk g =>
        have aux {E : Type} [Category.{0} E] {L M : E ⥤ Z} (e : L = M)
            {a b : E} (w : a ⟶ b) : HEq (L.map w) (M.map w) := by
          cases e
          rfl
        exact aux (h i j) ((f,g) : (x,y) ⟶ (_, _))

variable (A B C D : SelectedV688Vertex a b)

theorem selectedV709Project (s : Site) :
    selectedV688Compose selectedV688GlobalH A B C ⋙ selectedV706Project A C s =
      selectedV700Pair (selectedV706Project A B s) (selectedV706Project B C s) ⋙
        selectedV688Compose (selectedV700Site s) A B C := by
  apply selectedV709Ext
  intro p q
  exact congrArg (fun F => F ⋙ CategoryTheory.Sigma.incl
    (C := fun r : Quiver.Path A C => (selectedV688Fibre (selectedV700Site s) r : Type))
    (p.comp q)) (selectedV704Project s p q)

theorem selectedV709Restrict {s t : Site} (h : s ≤ t) :
    selectedV688Compose (selectedV700Site s) A B C ⋙ selectedV706Restrict A C h =
      selectedV700Pair (selectedV706Restrict A B h) (selectedV706Restrict B C h) ⋙
        selectedV688Compose (selectedV700Site t) A B C := by
  apply selectedV709Ext
  intro p q
  exact congrArg (fun F => F ⋙ CategoryTheory.Sigma.incl
    (C := fun r : Quiver.Path A C => (selectedV688Fibre (selectedV700Site t) r : Type))
    (p.comp q)) (selectedV704Restrict h p q)

theorem selectedV709Leg (T : Cone (selectedV706Diagram A B)) {s t : Site} (h : s ≤ t) :
    (T.π.app s).toFunctor ⋙ selectedV706Restrict A B h = (T.π.app t).toFunctor :=
  congrArg (fun m : T.pt ⟶ (selectedV706Diagram A B).obj t => m.toFunctor)
    (T.w (homOfLE h))

variable (T : Cone (selectedV706Diagram A B)) (U : Cone (selectedV706Diagram B C))
variable (V : Cone (selectedV706Diagram C D))

def selectedV709Local (s : Site) :
    (T.pt × U.pt) ⥤ SelectedV688Space (selectedV700Site s) A C :=
  selectedV700Pair (T.π.app s).toFunctor (U.π.app s).toFunctor ⋙
    selectedV688Compose (selectedV700Site s) A B C

theorem selectedV709Compatible {s t : Site} (h : s ≤ t) :
    selectedV709Local A B C T U s ⋙ selectedV706Restrict A C h =
      selectedV709Local A B C T U t := by
  have e := congrArg (fun F => selectedV700Pair (T.π.app s).toFunctor
    (U.π.app s).toFunctor ⋙ F) (selectedV709Restrict A B C h)
  have k := congrArg₂ selectedV700Pair (selectedV709Leg A B T h) (selectedV709Leg B C U h)
  exact e.trans (congrArg (fun F => F ⋙ selectedV688Compose (selectedV700Site t) A B C) k)

def selectedV709Cone : Cone (selectedV706Diagram A C) where
  pt := Cat.of (T.pt × U.pt)
  π :=
    { app s := (selectedV709Local A B C T U s).toCatHom
      naturality {_ _} f := Cat.ext (selectedV709Compatible A B C T U (leOfHom f)).symm }

def selectedV709Global : (T.pt × U.pt) ⥤ SelectedV688Space selectedV688GlobalH A C :=
  selectedV700Pair (selectedV708Lift A B T) (selectedV708Lift B C U) ⋙
    selectedV688Compose selectedV688GlobalH A B C

theorem selectedV709Fac (s : Site) :
    selectedV709Global A B C T U ⋙ selectedV706Project A C s =
      selectedV709Local A B C T U s := by
  have e := congrArg (fun F => selectedV700Pair (selectedV708Lift A B T)
    (selectedV708Lift B C U) ⋙ F) (selectedV709Project A B C s)
  have k := congrArg₂ selectedV700Pair (selectedV708Fac A B T s) (selectedV708Fac B C U s)
  exact e.trans (congrArg (fun F => F ⋙ selectedV688Compose (selectedV700Site s) A B C) k)

theorem selectedV709Join :
    selectedV708Lift A C (selectedV709Cone A B C T U) =
      selectedV700Pair (selectedV708Lift A B T) (selectedV708Lift B C U) ⋙
        selectedV688Compose selectedV688GlobalH A B C := by
  have h := selectedV708Uniq A C (selectedV709Cone A B C T U)
    (selectedV709Global A B C T U).toCatHom (fun s => Cat.ext (selectedV709Fac A B C T U s))
  exact congrArg (fun m : (selectedV709Cone A B C T U).pt ⟶
    (selectedV706Cone A C).pt => m.toFunctor) h.symm

def selectedV709Empty : Discrete PUnit ⥤ SelectedV688Space selectedV688GlobalH A A :=
  (Functor.const (Discrete PUnit)).obj (selectedV688Unit selectedV688GlobalH A)

def selectedV709Unit : Cone (selectedV706Diagram A A) where
  pt := Cat.of (Discrete PUnit)
  π :=
    { app s := (selectedV709Empty A ⋙ selectedV706Project A A s).toCatHom
      naturality {_ _} f := Cat.ext (congrArg (fun F => selectedV709Empty A ⋙ F)
        (selectedV706Natural A A (leOfHom f))).symm }

theorem selectedV709UnitLift :
    selectedV708Lift A A (selectedV709Unit A) = selectedV709Empty A :=
  ((Classical.choose_spec (selectedV708Exists A A (selectedV709Unit A))).2
    (selectedV709Empty A) (fun _ => rfl)).symm

theorem selectedV709Left :
    CategoryTheory.Prod.sectR (⟨PUnit.unit⟩ : Discrete PUnit) T.pt ⋙
      selectedV708Lift A B (selectedV709Cone A A B (selectedV709Unit A) T) =
        selectedV708Lift A B T := by
  rw [selectedV709Join, selectedV709UnitLift]
  exact congrArg (fun F => selectedV708Lift A B T ⋙ F)
    (selectedV689LeftUnitFunctor selectedV688GlobalH (A := A) (B := B))

theorem selectedV709Right :
    CategoryTheory.Prod.sectL T.pt (⟨PUnit.unit⟩ : Discrete PUnit) ⋙
      selectedV708Lift A B (selectedV709Cone A B B T (selectedV709Unit B)) =
        selectedV708Lift A B T := by
  rw [selectedV709Join, selectedV709UnitLift]
  exact congrArg (fun F => selectedV708Lift A B T ⋙ F)
    (selectedV689RightUnitFunctor selectedV688GlobalH (A := A) (B := B))

theorem selectedV709Assoc :
    selectedV704Split T.pt U.pt V.pt ⋙
      selectedV708Lift A D (selectedV709Cone A C D (selectedV709Cone A B C T U) V) =
      selectedV708Lift A D (selectedV709Cone A B D T (selectedV709Cone B C D U V)) := by
  rw [selectedV709Join, selectedV709Join, selectedV709Join, selectedV709Join]
  exact congrArg (fun F => selectedV704Split T.pt U.pt V.pt ⋙
    selectedV700Pair (selectedV700Pair (selectedV708Lift A B T) (selectedV708Lift B C U))
      (selectedV708Lift C D V) ⋙ F)
    (selectedV690AssocFunctor selectedV688GlobalH (A := A) (B := B) (C := C) (D := D))

theorem selectedV709Interchange {x y z : T.pt} {u v w : U.pt}
    (f : x ⟶ y) (f' : y ⟶ z) (g : u ⟶ v) (g' : v ⟶ w) :
    selectedV701Transport (selectedV709Join A B C T U) (x,u) (z,w)
      ((selectedV708Lift A C (selectedV709Cone A B C T U)).map
        (((f ≫ f'), (g ≫ g')) : (x,u) ⟶ (z,w))) =
    selectedV689Horizontal selectedV688GlobalH ((selectedV708Lift A B T).map f)
      ((selectedV708Lift B C U).map g) ≫
    selectedV689Horizontal selectedV688GlobalH ((selectedV708Lift A B T).map f')
      ((selectedV708Lift B C U).map g') := by
  rw [selectedV701Map]
  exact (congrArg₂ (fun i j => selectedV689Horizontal selectedV688GlobalH i j)
    ((selectedV708Lift A B T).map_comp f f') ((selectedV708Lift B C U).map_comp g g')).trans
    (selectedV689Interchange selectedV688GlobalH ((selectedV708Lift A B T).map f)
      ((selectedV708Lift A B T).map f') ((selectedV708Lift B C U).map g) ((selectedV708Lift B C U).map g'))

def selectedV709Weight {X Y : SelectedV688Space selectedV688GlobalH A B}
    (f : X ⟶ Y) : SelectedV623Flag → Edge → Nat := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre selectedV688GlobalH r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f => exact selectedV699Weight p f

theorem selectedV709Classification {X Y : SelectedV688Space selectedV688GlobalH A B}
    (f : X ⟶ Y) : IsIso f ↔ ∀ t e, selectedV709Weight A B f t e = 0 := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre selectedV688GlobalH r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f => exact selectedV699Classification p f

theorem selectedV709Add {X X' : SelectedV688Space selectedV688GlobalH A B}
    {Y Y' : SelectedV688Space selectedV688GlobalH B C} (f : X ⟶ X') (g : Y ⟶ Y')
    (t : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A C (selectedV689Horizontal selectedV688GlobalH f g) t e =
      selectedV709Weight A B f t e + selectedV709Weight B C g t e := by
  rcases X with ⟨p,x⟩
  rcases X' with ⟨p',x'⟩
  rcases Y with ⟨q,y⟩
  rcases Y' with ⟨q',y'⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre selectedV688GlobalH r : Type)) ⟨p,x⟩ ⟨p',x'⟩ at f
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path B C =>
    (selectedV688Fibre selectedV688GlobalH r : Type)) ⟨q,y⟩ ⟨q',y'⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g => exact selectedV699Add p q f _ _ g t e

theorem selectedV709Sum {x y : T.pt} {u v : U.pt}
    (f : x ⟶ y) (g : u ⟶ v) (t : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A C ((selectedV708Lift A C (selectedV709Cone A B C T U)).map
      ((f,g) : (x,u) ⟶ (y,v))) t e =
      selectedV709Weight A B ((selectedV708Lift A B T).map f) t e +
      selectedV709Weight B C ((selectedV708Lift B C U).map g) t e := by
  rw [selectedV709Join]
  exact selectedV709Add A B C ((selectedV708Lift A B T).map f)
    ((selectedV708Lift B C U).map g) t e

theorem selectedV709Iso {x y : T.pt} {u v : U.pt} (f : x ⟶ y) (g : u ⟶ v) :
    IsIso ((selectedV708Lift A C (selectedV709Cone A B C T U)).map
      ((f,g) : (x,u) ⟶ (y,v))) ↔
    IsIso ((selectedV708Lift A B T).map f) ∧ IsIso ((selectedV708Lift B C U).map g) := by
  rw [selectedV709Classification A C, selectedV709Classification A B,
    selectedV709Classification B C]
  constructor
  · intro h
    have z (t : SelectedV623Flag) (e : Edge) := Nat.eq_zero_of_add_eq_zero
      ((selectedV709Sum A B C T U f g t e).symm.trans (h t e))
    exact ⟨fun t e => (z t e).1, fun t e => (z t e).2⟩
  · rintro ⟨hf,hg⟩ t e
    rw [selectedV709Sum A B C T U f g, hf, hg, Nat.zero_add]

#print axioms selectedV709Ext
#print axioms selectedV709Project
#print axioms selectedV709Restrict
#print axioms selectedV709Leg
#print axioms selectedV709Local
#print axioms selectedV709Compatible
#print axioms selectedV709Cone
#print axioms selectedV709Global
#print axioms selectedV709Fac
#print axioms selectedV709Join
#print axioms selectedV709Empty
#print axioms selectedV709Unit
#print axioms selectedV709UnitLift
#print axioms selectedV709Left
#print axioms selectedV709Right
#print axioms selectedV709Assoc
#print axioms selectedV709Interchange
#print axioms selectedV709Weight
#print axioms selectedV709Classification
#print axioms selectedV709Add
#print axioms selectedV709Sum
#print axioms selectedV709Iso
end
end KUOS.Architecture.QiC60SharedEdgeV709
