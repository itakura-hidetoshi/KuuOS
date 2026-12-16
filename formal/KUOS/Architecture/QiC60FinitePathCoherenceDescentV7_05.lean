import KUOS.Architecture.QiC60FinitePathHorizontalDescentV7_04
import KUOS.Architecture.QiC60GenuineHigherPathAssociativityV6_90

/-! Coherence of descended fixed paths after inclusion in the path category.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV705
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
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B C D : SelectedV688Vertex a b}

def selectedV705Lift (p : Quiver.Path A B) (T : Cone (selectedV703Diagram p)) :
    T.pt ⥤ SelectedV688Space selectedV688GlobalH A B :=
  selectedV703Lift p T ⋙ CategoryTheory.Sigma.incl
    (C := fun r : Quiver.Path A B => (selectedV688Fibre selectedV688GlobalH r : Type)) p

def selectedV705Unit (A : SelectedV688Vertex a b) :=
  selectedV703Cone (Quiver.Path.nil : Quiver.Path A A)

theorem selectedV705Empty (A : SelectedV688Vertex a b) :
    selectedV703Lift .nil (selectedV705Unit A) = 𝟭 (Discrete PUnit) :=
  selectedV703Empty _ _

variable (p : Quiver.Path A B) (q : Quiver.Path B C) (r : Quiver.Path C D)
variable (T : Cone (selectedV703Diagram p)) (U : Cone (selectedV703Diagram q))
variable (V : Cone (selectedV703Diagram r))

theorem selectedV705Join :
    selectedV705Lift (p.comp q) (selectedV704Cone p q T U) =
      selectedV700Pair (selectedV705Lift p T) (selectedV705Lift q U) ⋙
        selectedV688Compose selectedV688GlobalH A B C := by
  unfold selectedV705Lift
  rw [selectedV704Descent]
  rfl

theorem selectedV705Left :
    CategoryTheory.Prod.sectR (⟨PUnit.unit⟩ : Discrete PUnit) T.pt ⋙
      selectedV705Lift (Quiver.Path.nil.comp p)
        (selectedV704Cone .nil p (selectedV705Unit A) T) = selectedV705Lift p T := by
  rw [selectedV705Join]
  unfold selectedV705Lift
  rw [selectedV705Empty]
  exact congrArg (fun F => selectedV705Lift p T ⋙ F)
    (selectedV689LeftUnitFunctor selectedV688GlobalH (A := A) (B := B))

theorem selectedV705Right :
    CategoryTheory.Prod.sectL T.pt (⟨PUnit.unit⟩ : Discrete PUnit) ⋙
      selectedV705Lift (p.comp .nil)
        (selectedV704Cone p .nil T (selectedV705Unit B)) = selectedV705Lift p T := by
  rw [selectedV705Join]
  unfold selectedV705Lift
  rw [selectedV705Empty]
  exact congrArg (fun F => selectedV705Lift p T ⋙ F)
    (selectedV689RightUnitFunctor selectedV688GlobalH (A := A) (B := B))

theorem selectedV705Assoc :
    selectedV704Split T.pt U.pt V.pt ⋙
      selectedV705Lift ((p.comp q).comp r)
        (selectedV704Cone (p.comp q) r (selectedV704Cone p q T U) V) =
      selectedV705Lift (p.comp (q.comp r))
        (selectedV704Cone p (q.comp r) T (selectedV704Cone q r U V)) := by
  rw [selectedV705Join, selectedV705Join, selectedV705Join, selectedV705Join]
  exact congrArg (fun F => selectedV704Split T.pt U.pt V.pt ⋙
    selectedV700Pair (selectedV700Pair (selectedV705Lift p T) (selectedV705Lift q U))
      (selectedV705Lift r V) ⋙ F)
    (selectedV690AssocFunctor selectedV688GlobalH (A := A) (B := B) (C := C) (D := D))

theorem selectedV705Interchange {x y z : T.pt} {u v w : U.pt}
    (f : x ⟶ y) (f' : y ⟶ z) (g : u ⟶ v) (g' : v ⟶ w) :
    selectedV701Transport (selectedV705Join p q T U) (x,u) (z,w)
      ((selectedV705Lift (p.comp q) (selectedV704Cone p q T U)).map
        (((f ≫ f'), (g ≫ g')) : (x,u) ⟶ (z,w))) =
    selectedV689Horizontal selectedV688GlobalH ((selectedV705Lift p T).map f)
      ((selectedV705Lift q U).map g) ≫
    selectedV689Horizontal selectedV688GlobalH ((selectedV705Lift p T).map f')
      ((selectedV705Lift q U).map g') := by
  rw [selectedV701Map]
  exact (congrArg₂ (fun i j => selectedV689Horizontal selectedV688GlobalH i j)
    ((selectedV705Lift p T).map_comp f f') ((selectedV705Lift q U).map_comp g g')).trans
    (selectedV689Interchange selectedV688GlobalH ((selectedV705Lift p T).map f)
      ((selectedV705Lift p T).map f') ((selectedV705Lift q U).map g) ((selectedV705Lift q U).map g'))

theorem selectedV705Weight {x y : T.pt} {u v : U.pt}
    (f : x ⟶ y) (g : u ⟶ v) (t : SelectedV623Flag) (e : Edge) :
    selectedV699Weight (p.comp q)
      ((selectedV703Lift (p.comp q) (selectedV704Cone p q T U)).map
        ((f,g) : (x,u) ⟶ (y,v))) t e =
      selectedV699Weight p ((selectedV703Lift p T).map f) t e +
        selectedV699Weight q ((selectedV703Lift q U).map g) t e := by
  rw [selectedV704Descent]
  exact selectedV699Add p q ((selectedV703Lift p T).map f)
    _ _ ((selectedV703Lift q U).map g) t e

theorem selectedV705Iso {x y : T.pt} {u v : U.pt} (f : x ⟶ y) (g : u ⟶ v) :
    IsIso ((selectedV705Lift (p.comp q) (selectedV704Cone p q T U)).map
      ((f,g) : (x,u) ⟶ (y,v))) ↔
    IsIso ((selectedV705Lift p T).map f) ∧ IsIso ((selectedV705Lift q U).map g) := by
  rw [selectedV705Join]
  exact (selectedV699Cut selectedV688GlobalH p q
    ((selectedV703Lift p T).map f) ((selectedV703Lift q U).map g)).trans
      (and_congr (selectedV699Fibre selectedV688GlobalH p ((selectedV703Lift p T).map f)).symm
        (selectedV699Fibre selectedV688GlobalH q ((selectedV703Lift q U).map g)).symm)

theorem selectedV705Triple {x y : T.pt} {u v : U.pt} {i j : V.pt}
    (f : x ⟶ y) (g : u ⟶ v) (h : i ⟶ j) (t : SelectedV623Flag) (e : Edge) :
    selectedV699Weight ((p.comp q).comp r)
      ((selectedV703Lift _ (selectedV704Cone (p.comp q) r (selectedV704Cone p q T U) V)).map
        (((f,g),h) : ((x,u),i) ⟶ ((y,v),j))) t e =
    selectedV699Weight (p.comp (q.comp r))
      ((selectedV703Lift _ (selectedV704Cone p (q.comp r) T (selectedV704Cone q r U V))).map
        ((f,(g,h)) : (x,(u,i)) ⟶ (y,(v,j)))) t e := by
  rw [selectedV705Weight (p.comp q) r (selectedV704Cone p q T U) V
        ((f,g) : (x,u) ⟶ (y,v)) h,
      selectedV705Weight p (q.comp r) T (selectedV704Cone q r U V)
        f ((g,h) : (u,i) ⟶ (v,j)),
      selectedV705Weight p q T U f g, selectedV705Weight q r U V g h, Nat.add_assoc]

#print axioms selectedV705Lift
#print axioms selectedV705Unit
#print axioms selectedV705Empty
#print axioms selectedV705Join
#print axioms selectedV705Left
#print axioms selectedV705Right
#print axioms selectedV705Assoc
#print axioms selectedV705Interchange
#print axioms selectedV705Weight
#print axioms selectedV705Iso
#print axioms selectedV705Triple
end
end KUOS.Architecture.QiC60SharedEdgeV705
