import KUOS.Architecture.QiC60GenuineHigherPathCoherenceV6_89

/-! Genuine path associativity on arrows and on the common triple product.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV690
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
set_option backward.isDefEq.respectTransparency false

noncomputable section
variable {V : Type} [Quiver.{0} V]
variable (H : V → V → Cat.{0,0})
variable {A B C D : V}

theorem selectedV690AssocFibre
    (p : Quiver.Path A B) (q : Quiver.Path B C)
    {x x' : selectedV688Fibre H p} {y y' : selectedV688Fibre H q}
    (f : x ⟶ x') (g : y ⟶ y')
    (r : Quiver.Path C D) (z z' : selectedV688Fibre H r) (h : z ⟶ z') :
    HEq (selectedV689Horizontal H
      (selectedV689Horizontal H (selectedV689FibreMap H p f) (selectedV689FibreMap H q g))
      (selectedV689FibreMap H r h))
      (selectedV689Horizontal H (selectedV689FibreMap H p f)
        (selectedV689Horizontal H (selectedV689FibreMap H q g) (selectedV689FibreMap H r h))) := by
  induction r with
  | nil => rfl
  | cons r e ih =>
      rcases z with ⟨z,u⟩
      rcases z' with ⟨z',u'⟩
      rcases h with ⟨h,k⟩
      let a := selectedV689FibreMap H p f
      let b := selectedV689FibreMap H q g
      let c := selectedV689FibreMap H r h
      exact selectedV689SnocCongr H e
        (selectedV688AssocObj H ⟨p,x⟩ ⟨q,y⟩ ⟨r,z⟩)
        (selectedV688AssocObj H ⟨p,x'⟩ ⟨q,y'⟩ ⟨r,z'⟩)
        (selectedV689Horizontal H (selectedV689Horizontal H a b) c)
        (selectedV689Horizontal H a (selectedV689Horizontal H b c))
        (ih z z' h) k

theorem selectedV690AssocMap
    {X X' : SelectedV688Space H A B} {Y Y' : SelectedV688Space H B C}
    {Z Z' : SelectedV688Space H C D} (f : X ⟶ X') (g : Y ⟶ Y') (h : Z ⟶ Z') :
    HEq (selectedV689Horizontal H (selectedV689Horizontal H f g) h)
      (selectedV689Horizontal H f (selectedV689Horizontal H g h)) := by
  rcases X with ⟨p,x⟩
  rcases X' with ⟨p',x'⟩
  rcases Y with ⟨q,y⟩
  rcases Y' with ⟨q',y'⟩
  rcases Z with ⟨r,z⟩
  rcases Z' with ⟨r',z'⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H t : Type)) ⟨p,x⟩ ⟨p',x'⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path B C =>
    (selectedV688Fibre H t : Type)) ⟨q,y⟩ ⟨q',y'⟩ at g
  change Sigma.SigmaHom (C := fun t : Quiver.Path C D =>
    (selectedV688Fibre H t : Type)) ⟨r,z⟩ ⟨r',z'⟩ at h
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      cases h with
      | mk h => exact selectedV690AssocFibre H p q f g r _ _ h

theorem selectedV690AssocTransport
    {X X' : SelectedV688Space H A B} {Y Y' : SelectedV688Space H B C}
    {Z Z' : SelectedV688Space H C D} (f : X ⟶ X') (g : Y ⟶ Y') (h : Z ⟶ Z') :
    selectedV689Horizontal H (selectedV689Horizontal H f g) h =
      eqToHom (selectedV688AssocObj H X Y Z) ≫
        selectedV689Horizontal H f (selectedV689Horizontal H g h) ≫
        eqToHom (selectedV688AssocObj H X' Y' Z').symm :=
  (conj_eqToHom_iff_heq _ _ (selectedV688AssocObj H X Y Z)
    (selectedV688AssocObj H X' Y' Z')).2 (selectedV690AssocMap H f g h)

def selectedV690Pair {S T U : Type} [Category.{0} S] [Category.{0} T] [Category.{0} U]
    (F : S ⥤ T) (G : S ⥤ U) : S ⥤ (T × U) where
  obj s := (F.obj s, G.obj s)
  map f := (F.map f, G.map f)
  map_id s := _root_.Prod.ext (F.map_id s) (G.map_id s)
  map_comp f g := _root_.Prod.ext (F.map_comp f g) (G.map_comp f g)

def selectedV690Left (A B C D : V) :
    ((SelectedV688Space H A B × SelectedV688Space H B C) × SelectedV688Space H C D) ⥤
      SelectedV688Space H A D :=
  selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ selectedV688Compose H A B C)
    (CategoryTheory.Prod.snd _ _) ⋙ selectedV688Compose H A C D

def selectedV690Right (A B C D : V) :
    ((SelectedV688Space H A B × SelectedV688Space H B C) × SelectedV688Space H C D) ⥤
      SelectedV688Space H A D :=
  selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
    (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
      (CategoryTheory.Prod.snd _ _) ⋙ selectedV688Compose H B C D) ⋙
    selectedV688Compose H A B D

theorem selectedV690AssocFunctor :
    selectedV690Left H A B C D = selectedV690Right H A B C D := by
  apply Functor.hext
  · rintro ⟨⟨X,Y⟩,Z⟩
    exact selectedV688AssocObj H X Y Z
  · rintro ⟨⟨X,Y⟩,Z⟩ ⟨⟨X',Y'⟩,Z'⟩ ⟨⟨f,g⟩,h⟩
    exact selectedV690AssocMap H f g h

#print axioms selectedV690AssocFibre
#print axioms selectedV690AssocMap
#print axioms selectedV690AssocTransport
#print axioms selectedV690Pair
#print axioms selectedV690Left
#print axioms selectedV690Right
#print axioms selectedV690AssocFunctor

end
end KUOS.Architecture.QiC60SharedEdgeV690
