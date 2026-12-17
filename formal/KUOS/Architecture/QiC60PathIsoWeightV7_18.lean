import KUOS.Architecture.QiC60GlobalPathComparisonV7_17

/-! Numeric descent of obstruction weights along arbitrary realization frames.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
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


theorem selectedV718Component {F G : SelectedV665Receiver a b}
    {J : SelectedV671Steps F} {K : SelectedV671Steps G} {q : SelectedV623Flag}
    {W X Y : SelectedV685Local J K q} (f : W ⟶ X) (g : X ⟶ Y) (e : Edge) :
    selectedV685ComponentWeight (f ≫ g) e =
      selectedV685ComponentWeight f e + selectedV685ComponentWeight g e :=
  selectedV677WeightComp _ _ (f.app e) (g.app e)

theorem selectedV718Fibre {A B : SelectedV688Vertex a b} (s : Site) (p : Quiver.Path A B)
    (x y z : selectedV688Fibre (selectedV700Site s) p) (f : x ⟶ y) (g : y ⟶ z)
    (q : SelectedV623Over s) (e : Edge) :
    selectedV700Weight s p (f ≫ g) q e =
      selectedV700Weight s p f q e + selectedV700Weight s p g q e := by
  induction p with
  | nil => rfl
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases z with ⟨z,w⟩
    rcases f with ⟨f,i⟩
    rcases g with ⟨g,j⟩
    have swap (l m n r : Nat) : (l + m) + (n + r) = (l + n) + (m + r) := by
      rw [Nat.add_assoc, Nat.add_assoc l n, Nat.add_left_comm m n r]
    exact (congrArg₂ Nat.add (ih x y z f g)
      (selectedV718Component (i q) (j q) e)).trans (swap _ _ _ _)

variable (A B C : SelectedV688Vertex a b) (s : Site)

def selectedV718Weight {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) : SelectedV623Over s → Edge → Nat := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f => exact selectedV700Weight s p f

theorem selectedV718Classification {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) : IsIso f ↔ ∀ t e, selectedV718Weight A B s f t e = 0 := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f => exact (selectedV699Fibre (selectedV700Site s) p f).trans (selectedV700Local (s := s) p _ _ f)

theorem selectedV718Add {X X' : SelectedV688Space (selectedV700Site s) A B}
    {Y Y' : SelectedV688Space (selectedV700Site s) B C} (f : X ⟶ X') (g : Y ⟶ Y')
    (t : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A C s (selectedV689Horizontal (selectedV700Site s) f g) t e =
      selectedV718Weight A B s f t e + selectedV718Weight B C s g t e := by
  rcases X with ⟨p,x⟩
  rcases X' with ⟨p',x'⟩
  rcases Y with ⟨q,y⟩
  rcases Y' with ⟨q',y'⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) r : Type)) ⟨p,x⟩ ⟨p',x'⟩ at f
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path B C =>
    (selectedV688Fibre (selectedV700Site s) r : Type)) ⟨q,y⟩ ⟨q',y'⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g => exact selectedV704Weight p q s f _ _ g t e

theorem selectedV718Vertical {X Y Z : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) (g : Y ⟶ Z) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s (f ≫ g) q e =
      selectedV718Weight A B s f q e + selectedV718Weight A B s g q e := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  rcases Z with ⟨t,z⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨r,y⟩ ⟨t,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g => exact selectedV718Fibre s p _ _ _ f g q e

theorem selectedV718Project {U V : SelectedV688Space selectedV688GlobalH A B}
    (F : U ⟶ V) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s ((selectedV706Project A B s).map F) q e =
      selectedV709Weight A B F q.val e := by
  rcases U with ⟨p,x⟩
  rcases V with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre selectedV688GlobalH l : Type)) ⟨p,x⟩ ⟨r,y⟩ at F
  cases F with
  | mk F => exact selectedV700ProjectWeight s p _ _ F q e

theorem selectedV718Conjugate {X Y : selectedV707Family A B}
    {U V : SelectedV688Space selectedV688GlobalH A B}
    (p : selectedV710Frame A B X U) (r : selectedV710Frame A B Y V)
    (f : selectedV711Family A B X Y) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s (selectedV711Conjugate A B p r f s) q e =
      selectedV718Weight A B s (f s) q e := by
  unfold selectedV711Conjugate
  rw [selectedV718Vertical, selectedV718Vertical,
    (selectedV718Classification A B s (p s).hom).mp (by infer_instance) q e,
    (selectedV718Classification A B s (r s).inv).mp (by infer_instance) q e,
    Nat.zero_add, Nat.add_zero]

theorem selectedV718Recover {X Y : selectedV707Family A B}
    {U V : SelectedV688Space selectedV688GlobalH A B}
    (p : selectedV710Frame A B X U) (r : selectedV710Frame A B Y V)
    (f : selectedV711Family A B X Y) (F : U ⟶ V)
    (h : ∀ t, (selectedV706Project A B t).map F ≫ (r t).hom = (p t).hom ≫ f t)
    (q : SelectedV623Over s) (e : Edge) :
    selectedV709Weight A B F q.val e = selectedV718Weight A B s (f s) q e := by
  rw [← selectedV718Project A B s F q e, (selectedV711Recover A B p r f F).mpr h s]
  exact selectedV718Conjugate A B s p r f q e

variable {X Y Z : SelectedV712Object A B}

def selectedV718Descent (f : X ⟶ Y) (t : SelectedV623Flag) (e : Edge) : Nat :=
  selectedV718Weight A B (Site.face (selectedV623Face t))
    (f.val (Site.face (selectedV623Face t))) ⟨t, le_rfl⟩ e

theorem selectedV718Site (f : X ⟶ Y) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Descent A B f q.val e = selectedV718Weight A B s (f.val s) q e := by
  obtain ⟨M,N,p,r,_,_,h⟩ := selectedV711Effective A B X.glue Y.glue
  obtain ⟨F,hF,_⟩ := (h f.val).mp f.property
  exact (selectedV718Recover A B (Site.face (selectedV623Face q.val)) p r f.val F hF
    ⟨q.val,le_rfl⟩ e).symm.trans (selectedV718Recover A B s p r f.val F hF q e)

theorem selectedV718Iso (f : X ⟶ Y) :
    IsIso f ↔ ∀ t e, selectedV718Descent A B f t e = 0 := by
  rw [selectedV712Iso A B f]
  constructor
  · intro h t e
    exact (selectedV718Classification A B (Site.face (selectedV623Face t)) _).mp
      (h (Site.face (selectedV623Face t))) ⟨t,le_rfl⟩ e
  · intro h u
    apply (selectedV718Classification A B u _).mpr
    intro q e
    exact (selectedV718Site A B u f q e).symm.trans (h q.val e)

theorem selectedV718Compose (f : X ⟶ Y) (g : Y ⟶ Z) (t : SelectedV623Flag) (e : Edge) :
    selectedV718Descent A B (f ≫ g) t e =
      selectedV718Descent A B f t e + selectedV718Descent A B g t e :=
  selectedV718Vertical A B (Site.face (selectedV623Face t))
    (f.val (Site.face (selectedV623Face t))) (g.val (Site.face (selectedV623Face t))) ⟨t,le_rfl⟩ e

theorem selectedV718Horizontal {U V : SelectedV712Object B C} (f : X ⟶ Y) (g : U ⟶ V)
    (t : SelectedV623Flag) (e : Edge) :
    selectedV718Descent A C ((selectedV714Compose A B C).map ((f,g) : (X,U) ⟶ (Y,V))) t e =
      selectedV718Descent A B f t e + selectedV718Descent B C g t e :=
  selectedV718Add A B C (Site.face (selectedV623Face t))
    (f.val (Site.face (selectedV623Face t))) (g.val (Site.face (selectedV623Face t))) ⟨t,le_rfl⟩ e

theorem selectedV718Comparison {U V : SelectedV688Space selectedV688GlobalH A B}
    (F : U ⟶ V) (t : SelectedV623Flag) (e : Edge) :
    selectedV718Descent A B ((selectedV713Comparison A B).map F) t e =
      selectedV709Weight A B F t e := by
  let u := Site.face (selectedV623Face t)
  let q : SelectedV623Over u := ⟨t,le_rfl⟩
  exact (congrArg (fun f => selectedV718Weight A B u f q e)
    (selectedV713Component A B F u)).trans (selectedV718Project A B u F q e)

theorem selectedV718Inverse (f : X ⟶ Y) (t : SelectedV623Flag) (e : Edge) :
    selectedV709Weight A B ((selectedV713Equivalence A B).inverse.map f) t e =
      selectedV718Descent A B f t e := by
  let L := selectedV713Equivalence A B
  have h := L.counitIso.hom.naturality f
  change L.functor.map (L.inverse.map f) ≫ (L.counitIso.app Y).hom =
    (L.counitIso.app X).hom ≫ f at h
  have k := congrArg (fun g => selectedV718Descent A B g t e) h
  dsimp only at k
  rw [selectedV718Compose, selectedV718Compose,
    (selectedV718Iso A B (L.counitIso.app X).hom).mp (by infer_instance) t e,
    (selectedV718Iso A B (L.counitIso.app Y).hom).mp (by infer_instance) t e,
    Nat.add_zero, Nat.zero_add] at k
  exact (selectedV718Comparison A B (L.inverse.map f) t e).symm.trans k

#print axioms selectedV718Component
#print axioms selectedV718Fibre
#print axioms selectedV718Weight
#print axioms selectedV718Classification
#print axioms selectedV718Add
#print axioms selectedV718Vertical
#print axioms selectedV718Project
#print axioms selectedV718Conjugate
#print axioms selectedV718Recover
#print axioms selectedV718Descent
#print axioms selectedV718Site
#print axioms selectedV718Iso
#print axioms selectedV718Compose
#print axioms selectedV718Horizontal
#print axioms selectedV718Comparison
#print axioms selectedV718Inverse
end
end KUOS.Architecture.QiC60SharedEdgeV718
