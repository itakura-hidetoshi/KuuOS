import KUOS.Architecture.QiC60BinaryPathRecoveryV6_97

/-! Fixed cuts of arbitrary finite typed paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV698
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV697
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {S : Type} [Quiver.{0} S] (H : S → S → Cat.{0,0})
variable {A B C D : S}

/-- Joining two fixed shapes loses only the unique empty factor. -/
def selectedV698Join (p : Quiver.Path A B) (q : Quiver.Path B C) :
    (selectedV688Join H p q).FullyFaithful := by
  induction q with
  | nil =>
    refine { preimage := ?_, map_preimage := ?_, preimage_map := ?_ }
    · intro X Y f
      exact (f, eqToHom (Subsingleton.elim (α := Discrete PUnit) X.2 Y.2))
    · intro X Y f
      rfl
    · intro X Y f
      let U : Discrete PUnit := X.2
      let V : Discrete PUnit := Y.2
      exact _root_.Prod.ext rfl (Subsingleton.elim (α := U ⟶ V) _ _)
  | cons q e ih =>
    refine { preimage := ?_, map_preimage := ?_, preimage_map := ?_ }
    · intro X Y f
      let z := ih.preimage (X := (X.1, X.2.1)) (Y := (Y.1, Y.2.1)) f.1
      exact (z.1, (z.2, f.2))
    · intro X Y f
      exact _root_.Prod.ext
        (ih.map_preimage (X := (X.1, X.2.1)) (Y := (Y.1, Y.2.1)) f.1) rfl
    · intro X Y f
      have h := ih.preimage_map (X := (X.1, X.2.1)) (Y := (Y.1, Y.2.1)) (f.1,f.2.1)
      have h₁ := congrArg _root_.Prod.fst h
      have h₂ := congrArg _root_.Prod.snd h
      exact _root_.Prod.ext h₁ (_root_.Prod.ext h₂ rfl)

variable (p : Quiver.Path A B) (q : Quiver.Path B C)

def selectedV698Cut (x x' : selectedV688Fibre H p) (y y' : selectedV688Fibre H q) :
    ((x ⟶ x') × (y ⟶ y')) ≃
    ((selectedV688Compose H A B C).obj (⟨p,x⟩,⟨q,y⟩) ⟶
     (selectedV688Compose H A B C).obj (⟨p,x'⟩,⟨q,y'⟩)) := by
  let G := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A C =>
    (selectedV688Fibre H r : Type)) (p.comp q)
  let J := (selectedV698Join H p q).comp (Functor.FullyFaithful.ofFullyFaithful G)
  exact J.homEquiv (X := (x,y)) (Y := (x',y'))

variable {x x' : selectedV688Fibre H p} {y y' : selectedV688Fibre H q}

theorem selectedV698Horizontal (f : x ⟶ x') (g : y ⟶ y') :
    selectedV698Cut H p q x x' y y' (f,g) =
      selectedV689Horizontal H (selectedV689FibreMap H p f) (selectedV689FibreMap H q g) := by
  rfl

theorem selectedV698Recover (f : x ⟶ x') (g : y ⟶ y') :
    (selectedV698Cut H p q x x' y y').symm
      (selectedV689Horizontal H (selectedV689FibreMap H p f) (selectedV689FibreMap H q g)) =
      (f,g) :=
  (selectedV698Cut H p q x x' y y').symm_apply_apply (f,g)

theorem selectedV698Reverse (x x' : selectedV688Fibre H p) (y y' : selectedV688Fibre H q) :
    Nonempty ((selectedV688Compose H A B C).obj (⟨p,x'⟩,⟨q,y'⟩) ⟶
      (selectedV688Compose H A B C).obj (⟨p,x⟩,⟨q,y⟩)) ↔
      Nonempty (x' ⟶ x) ∧ Nonempty (y' ⟶ y) := by
  let E := selectedV698Cut H p q x' x y' y
  constructor
  · rintro ⟨h⟩
    exact ⟨⟨(E.symm h).1⟩, ⟨(E.symm h).2⟩⟩
  · rintro ⟨⟨f⟩,⟨g⟩⟩
    exact ⟨E (f,g)⟩

theorem selectedV698Obstruction (f : x ⟶ x') (g : y ⟶ y')
    (bad : (¬ Nonempty (x' ⟶ x)) ∨ (¬ Nonempty (y' ⟶ y))) :
    let P := (selectedV688Compose H A B C).obj (⟨p,x⟩,⟨q,y⟩)
    let Q := (selectedV688Compose H A B C).obj (⟨p,x'⟩,⟨q,y'⟩)
    Nonempty (P ⟶ Q) ∧ (¬ Nonempty (Q ⟶ P)) := by
  refine ⟨⟨selectedV698Cut H p q x x' y y' (f,g)⟩, fun h => ?_⟩
  have k := (selectedV698Reverse H p q x x' y y').mp h
  exact bad.elim (fun a => a k.1) (fun b => b k.2)

theorem selectedV698Reassociate (f : x ⟶ x') (g : y ⟶ y')
    (r : Quiver.Path C D) (z z' : selectedV688Fibre H r) (h : z ⟶ z') :
    HEq (selectedV689Horizontal H (selectedV698Cut H p q x x' y y' (f,g))
      (selectedV689FibreMap H r h))
      (selectedV689Horizontal H (selectedV689FibreMap H p f)
        (selectedV698Cut H q r y y' z z' (g,h))) :=
  selectedV690AssocFibre H p q f g r z z' h

theorem selectedV698Binary (e : A ⟶ B) (d : B ⟶ C)
    {U U' : H A B} {T T' : H B C} (f : U ⟶ U') (g : T ⟶ T') :
    let O := (⟨PUnit.unit⟩ : Discrete PUnit)
    selectedV698Cut H e.toPath d.toPath (O,U) (O,U') (O,T) (O,T')
      ((𝟙 O,f),(𝟙 O,g)) = selectedV697Recovery H e d U U' T T' (f,g) := by
  rfl

#print axioms selectedV698Join
#print axioms selectedV698Cut
#print axioms selectedV698Horizontal
#print axioms selectedV698Recover
#print axioms selectedV698Reverse
#print axioms selectedV698Obstruction
#print axioms selectedV698Reassociate
#print axioms selectedV698Binary
end
end KUOS.Architecture.QiC60SharedEdgeV698
