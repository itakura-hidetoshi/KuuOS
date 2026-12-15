import KUOS.Architecture.QiC60GenuineStrictPathStructureV6_91

/-! Evaluation of a nonempty path in a fixed shape fibre.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV692
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV691

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
set_option backward.isDefEq.respectTransparency false
noncomputable section

section
variable {V : Type} [Quiver.{0} V] (H : V → V → Cat.{0,0})
variable (M : (A B C : V) → (H A B × H B C) ⥤ H A C)
variable {A B C : V}

/-- The prefix may be empty. The final edge factor is mandatory.
Its shape label is immaterial to the type of that factor in v6.88. -/
def selectedV692Eval {S : V} :
    {T : V} → (p : Quiver.Path S T) → (U : V) →
      (selectedV688Fibre H p × H T U) ⥤ H S U
  | _, .nil, _ => CategoryTheory.Prod.snd _ _
  | _, @Quiver.Path.cons _ _ _ _ T p _, U =>
      selectedV690Pair
        (CategoryTheory.Prod.fst _ _ ⋙ selectedV692Eval p T)
        (CategoryTheory.Prod.snd _ _) ⋙ M S T U

theorem selectedV692Singleton (X : H A B) :
    (selectedV692Eval H M (Quiver.Path.nil : Quiver.Path A A) B).obj
      (⟨PUnit.unit⟩, X) = X := rfl

theorem selectedV692PairMap (e : A ⟶ B)
    {X X' : H A B} {Y Y' : H B C} (f : X ⟶ X') (g : Y ⟶ Y') :
    let z : Discrete PUnit := ⟨PUnit.unit⟩
    (selectedV692Eval H M e.toPath C).map
      (((𝟙 z, f), g) : ((z, X), Y) ⟶ ((z, X'), Y')) =
    (M A B C).map ((f, g) : (X, Y) ⟶ (X', Y')) := rfl
end

variable {a b : Fin 9}

def SelectedV692Compatible (a b : Fin 9) : Prop :=
  ∀ (A B C : SelectedV688Vertex a b) (q : SelectedV623Flag),
    SelectedV687PasteCompatible A.steps B.steps C.steps q

/-- Pointwise lift of the existing conditional local functor. -/
def selectedV692GlobalCompose (h : SelectedV692Compatible a b) (A B C : SelectedV688Vertex a b) :
    (selectedV688GlobalH A B × selectedV688GlobalH B C) ⥤ selectedV688GlobalH A C where
  obj X := selectedV687GlobalPaste X.1 X.2
  map {X Y} f := fun q => (selectedV687Compose (h A B C q)).map
    ((f.1 q, f.2 q) : (X.1 q, X.2 q) ⟶ (Y.1 q, Y.2 q))
  map_id X := by
    funext q
    exact (selectedV687Compose (h A B C q)).map_id (X.1 q, X.2 q)
  map_comp {X Y Z} f g := by
    funext q
    exact (selectedV687Compose (h A B C q)).map_comp
      ((f.1 q, f.2 q) : (X.1 q, X.2 q) ⟶ (Y.1 q, Y.2 q))
      ((g.1 q, g.2 q) : (Y.1 q, Y.2 q) ⟶ (Z.1 q, Z.2 q))

variable (h : SelectedV692Compatible a b)
variable {A B C : SelectedV688Vertex a b}

theorem selectedV692PairObject
    (X : SelectedV685Global A.steps B.steps) (Y : SelectedV685Global B.steps C.steps) :
    (selectedV692Eval selectedV688GlobalH (selectedV692GlobalCompose h)
      (Quiver.Path.cons (Quiver.Path.nil : Quiver.Path A A) PUnit.unit : Quiver.Path A B) C).obj
        (((⟨PUnit.unit⟩ : Discrete PUnit), X), Y) =
    selectedV687GlobalPaste X Y := rfl

/-- Evaluation cannot be full across these two distinct shapes. -/
theorem selectedV692ExternalOnly
    (X : SelectedV685Global A.steps B.steps) (Y : SelectedV685Global B.steps C.steps) :
    let P := ((selectedV691Global a b).comp A B C).obj
      ((selectedV688GlobalSingle A B).obj X, (selectedV688GlobalSingle B C).obj Y)
    let Q := (selectedV688GlobalSingle A C).obj (selectedV687GlobalPaste X Y)
    let E := (selectedV692Eval selectedV688GlobalH (selectedV692GlobalCompose h)
      (Quiver.Path.cons (Quiver.Path.nil : Quiver.Path A A) PUnit.unit : Quiver.Path A B) C).obj
        (((⟨PUnit.unit⟩ : Discrete PUnit), X), Y)
    (¬ Nonempty (P ⟶ Q)) ∧ (¬ Nonempty (Q ⟶ P)) ∧
      Nonempty (E ≅ selectedV687GlobalPaste X Y) := by
  have k := selectedV691GlobalPasteBoundary (A := A) (B := B) (C := C) X Y
  exact ⟨k.1, k.2, ⟨Iso.refl _⟩⟩

#print axioms selectedV692Eval
#print axioms selectedV692Singleton
#print axioms selectedV692PairMap
#print axioms selectedV692GlobalCompose
#print axioms selectedV692PairObject
#print axioms selectedV692ExternalOnly
#print axioms SelectedV692Compatible
end
end KUOS.Architecture.QiC60SharedEdgeV692
