import KUOS.Architecture.QiC60MixedLawV7_87

/-! Eilenberg–Moore lifts and the category of mixed bialgebras.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV788
open KUOS.Architecture.QiC60SharedEdgeV787
open KUOS.Architecture.QiC60SharedEdgeV786
open KUOS.Architecture.QiC60SharedEdgeV785
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV784
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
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
variable (A B : SelectedV688Vertex a b)

theorem selectedV788Return (D : SelectedV721Object A B) :
    Nonempty (D ⟶ (selectedV786Comonad A B).obj D) ↔ selectedV720Zero A B D.family D.glue :=
  (selectedV723Return A B ((selectedV786Comonad A B).ε.app D)).trans (selectedV785Zero A B D)

def selectedV788Coalgebra (D : SelectedV721Object A B) (b₀ : D ⟶ (selectedV786Comonad A B).obj D) : (selectedV786Comonad A B).Coalgebra where
  A := D
  a := b₀
  counit := selectedV723End A B _
  coassoc := by
    let C := (selectedV786Comonad A B)
    haveI : IsIso (C.ε.app (C.obj D)) :=
      (selectedV785Zero A B _).mpr (selectedV727Zero A B ((selectedV784Right A B).obj D))
    change b₀ ≫ C.δ.app D = b₀ ≫ C.map b₀
    apply (cancel_mono (C.ε.app (C.obj D))).mp
    erw [Category.assoc,C.left_counit,Category.comp_id,Category.assoc,
      C.counit_naturality,← Category.assoc,selectedV723End A B (b₀ ≫ C.ε.app D),Category.id_comp]

theorem selectedV788CoCarrier (D : SelectedV721Object A B) :
    (∃ X : (selectedV786Comonad A B).Coalgebra, X.A = D) ↔ selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨X,rfl⟩
    exact (selectedV788Return A B X.A).mp ⟨X.a⟩
  · intro z
    obtain ⟨b₀⟩ := (selectedV788Return A B D).mpr z
    exact ⟨selectedV788Coalgebra A B D b₀,rfl⟩

/-- On supported carriers every underlying map respects the action. -/
def selectedV788AlgMap (X Y : (selectedV729Monad A B).Algebra) (f : X.A ⟶ Y.A) : X ⟶ Y where
  f := f
  h := by
    let T := (selectedV729Monad A B)
    haveI : IsIso (T.η.app X.A) := (selectedV728Zero A B X.A).mpr
      ((selectedV729Return A B X.A).mp ⟨X.a⟩)
    change T.map f ≫ Y.a = X.a ≫ f
    apply (cancel_epi (T.η.app X.A)).mp
    erw [← Category.assoc,← T.unit_naturality,Category.assoc,Y.unit,Category.comp_id,
      ← Category.assoc,X.unit,Category.id_comp]

def selectedV788CoMap (X Y : (selectedV786Comonad A B).Coalgebra) (f : X.A ⟶ Y.A) : X ⟶ Y where
  f := f
  h := by
    let C := (selectedV786Comonad A B)
    haveI : IsIso (C.ε.app Y.A) := (selectedV785Zero A B Y.A).mpr
      ((selectedV788Return A B Y.A).mp ⟨Y.a⟩)
    change X.a ≫ C.map f = f ≫ Y.a
    apply (cancel_mono (C.ε.app Y.A)).mp
    erw [Category.assoc,C.counit_naturality,← Category.assoc,X.counit,
      Category.id_comp,Category.assoc,Y.counit,Category.comp_id]

def selectedV788OnAlg (X : (selectedV729Monad A B).Algebra) : (selectedV729Monad A B).Algebra :=
  selectedV729Algebra A B ((selectedV786Comonad A B).obj X.A) ((selectedV786Order A B).app X.A ≫ (selectedV786Comonad A B).map X.a)

def selectedV788OnCo (X : (selectedV786Comonad A B).Coalgebra) : (selectedV786Comonad A B).Coalgebra :=
  selectedV788Coalgebra A B ((selectedV729Monad A B).obj X.A) ((selectedV729Monad A B).map X.a ≫ (selectedV786Order A B).app X.A)

def selectedV788CF : (selectedV729Monad A B).Algebra ⥤ (selectedV729Monad A B).Algebra where
  obj := selectedV788OnAlg A B
  map {X Y} f := selectedV788AlgMap A B (selectedV788OnAlg A B X)
    (selectedV788OnAlg A B Y) ((selectedV786Comonad A B).map f.f)
  map_id X := CategoryTheory.Monad.Algebra.Hom.ext ((selectedV786Comonad A B).map_id X.A)
  map_comp f g := CategoryTheory.Monad.Algebra.Hom.ext ((selectedV786Comonad A B).map_comp f.f g.f)

def selectedV788TF : (selectedV786Comonad A B).Coalgebra ⥤ (selectedV786Comonad A B).Coalgebra where
  obj := selectedV788OnCo A B
  map {X Y} f := selectedV788CoMap A B (selectedV788OnCo A B X)
    (selectedV788OnCo A B Y) ((selectedV729Monad A B).map f.f)
  map_id X := CategoryTheory.Comonad.Coalgebra.Hom.ext ((selectedV729Monad A B).map_id X.A)
  map_comp f g := CategoryTheory.Comonad.Coalgebra.Hom.ext ((selectedV729Monad A B).map_comp f.f g.f)

def selectedV788LiftC : CategoryTheory.Comonad (selectedV729Monad A B).Algebra where
  toFunctor := selectedV788CF A B
  ε :=
    { app := fun X => selectedV788AlgMap A B (selectedV788OnAlg A B X) X ((selectedV786Comonad A B).ε.app X.A)
      naturality := fun _ _ f => CategoryTheory.Monad.Algebra.Hom.ext
        ((selectedV786Comonad A B).counit_naturality f.f) }
  δ :=
    { app := fun X => selectedV788AlgMap A B (selectedV788OnAlg A B X)
        (selectedV788OnAlg A B (selectedV788OnAlg A B X)) ((selectedV786Comonad A B).δ.app X.A)
      naturality := fun _ _ f => CategoryTheory.Monad.Algebra.Hom.ext
        ((selectedV786Comonad A B).delta_naturality f.f) }
  coassoc X := CategoryTheory.Monad.Algebra.Hom.ext ((selectedV786Comonad A B).coassoc X.A)
  left_counit X := CategoryTheory.Monad.Algebra.Hom.ext ((selectedV786Comonad A B).left_counit X.A)
  right_counit X := CategoryTheory.Monad.Algebra.Hom.ext ((selectedV786Comonad A B).right_counit X.A)

def selectedV788LiftT : CategoryTheory.Monad (selectedV786Comonad A B).Coalgebra where
  toFunctor := selectedV788TF A B
  η :=
    { app := fun X => selectedV788CoMap A B X (selectedV788OnCo A B X) ((selectedV729Monad A B).η.app X.A)
      naturality := fun _ _ f => CategoryTheory.Comonad.Coalgebra.Hom.ext
        ((selectedV729Monad A B).unit_naturality f.f) }
  μ :=
    { app := fun X => selectedV788CoMap A B (selectedV788OnCo A B (selectedV788OnCo A B X))
        (selectedV788OnCo A B X) ((selectedV729Monad A B).μ.app X.A)
      naturality := fun _ _ f => CategoryTheory.Comonad.Coalgebra.Hom.ext
        ((selectedV729Monad A B).mu_naturality f.f) }
  assoc X := CategoryTheory.Comonad.Coalgebra.Hom.ext ((selectedV729Monad A B).assoc X.A)
  left_unit X := CategoryTheory.Comonad.Coalgebra.Hom.ext ((selectedV729Monad A B).left_unit X.A)
  right_unit X := CategoryTheory.Comonad.Coalgebra.Hom.ext ((selectedV729Monad A B).right_unit X.A)

theorem selectedV788Compatible (D : SelectedV721Object A B) (x : (selectedV729Monad A B).obj D ⟶ D) (y : D ⟶ (selectedV786Comonad A B).obj D) :
    (selectedV729Monad A B).map y ≫ (selectedV786Order A B).app D ≫ (selectedV786Comonad A B).map x = x ≫ y := by
  let T := (selectedV729Monad A B)
  let C := (selectedV786Comonad A B)
  haveI : IsIso (T.η.app D) := (selectedV728Zero A B D).mpr
    ((selectedV729Return A B D).mp ⟨x⟩)
  have u : T.η.app (C.obj D) ≫ (selectedV786Order A B).app D = C.map (T.η.app D) :=
    (selectedV787Mixed A B).1 D
  apply (cancel_epi (T.η.app D)).mp
  erw [← Category.assoc,← T.unit_naturality,Category.assoc,
    ← Category.assoc (T.η.app (C.obj D)),u,← C.map_comp,
    selectedV723End A B (T.η.app D ≫ x),C.map_id,Category.comp_id,
    ← Category.assoc,selectedV723End A B (T.η.app D ≫ x),Category.id_comp]

theorem selectedV788Unique (D : SelectedV721Object A B) :
    (∃! p : ((selectedV729Monad A B).obj D ⟶ D) × (D ⟶ (selectedV786Comonad A B).obj D),
      (selectedV729Monad A B).map p.2 ≫ (selectedV786Order A B).app D ≫ (selectedV786Comonad A B).map p.1 = p.1 ≫ p.2) ↔
      selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨p,_,_⟩
    exact (selectedV729Return A B D).mp ⟨p.1⟩
  · intro z
    letI : IsIso ((selectedV729Monad A B).η.app D) := (selectedV728Zero A B D).mpr z
    letI : IsIso ((selectedV786Comonad A B).ε.app D) := (selectedV785Zero A B D).mpr z
    refine ⟨(inv ((selectedV729Monad A B).η.app D),inv ((selectedV786Comonad A B).ε.app D)),selectedV788Compatible A B D _ _,?_⟩
    intro p _
    exact _root_.Prod.ext
      (selectedV787Rigid A B (asIso ((selectedV729Monad A B).η.app D)).symm p.1)
      (selectedV787Rigid A B (asIso ((selectedV786Comonad A B).ε.app D)).symm p.2)

def selectedV788Mixed (X : (selectedV729Monad A B).Algebra) (y : X.A ⟶ (selectedV786Comonad A B).obj X.A) : (selectedV788LiftC A B).Coalgebra where
  A := X
  a := selectedV788AlgMap A B X (selectedV788OnAlg A B X) y
  counit := CategoryTheory.Monad.Algebra.Hom.ext (selectedV723End A B (y ≫ (selectedV786Comonad A B).ε.app X.A))
  coassoc := CategoryTheory.Monad.Algebra.Hom.ext (selectedV788Coalgebra A B X.A y).coassoc

def selectedV788Dual (X : (selectedV786Comonad A B).Coalgebra) (x : (selectedV729Monad A B).obj X.A ⟶ X.A) : (selectedV788LiftT A B).Algebra where
  A := X
  a := selectedV788CoMap A B (selectedV788OnCo A B X) X x
  unit := CategoryTheory.Comonad.Coalgebra.Hom.ext (selectedV723End A B ((selectedV729Monad A B).η.app X.A ≫ x))
  assoc := CategoryTheory.Comonad.Coalgebra.Hom.ext (selectedV729Algebra A B X.A x).assoc

def selectedV788Forget : (selectedV788LiftC A B).Coalgebra ⥤ SelectedV726Zero A B where
  obj X := ⟨X.A.A,(selectedV729Return A B X.A.A).mp ⟨X.A.a⟩⟩
  map f := f.f.f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV788ForgetDual : (selectedV788LiftT A B).Algebra ⥤ SelectedV726Zero A B where
  obj X := ⟨X.A.A,(selectedV788Return A B X.A.A).mp ⟨X.A.a⟩⟩
  map f := f.f.f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV788Full : (selectedV788Forget A B).FullyFaithful where
  preimage {X Y} f :=
    { f := selectedV788AlgMap A B X.A Y.A f
      h := by
        apply CategoryTheory.Monad.Algebra.Hom.ext
        exact (selectedV788CoMap A B (selectedV788Coalgebra A B X.A.A X.a.f)
          (selectedV788Coalgebra A B Y.A.A Y.a.f) f).h }
  map_preimage _ := rfl
  preimage_map _ := CategoryTheory.Comonad.Coalgebra.Hom.ext
    (CategoryTheory.Monad.Algebra.Hom.ext rfl)

def selectedV788FullDual : (selectedV788ForgetDual A B).FullyFaithful where
  preimage {X Y} f :=
    { f := selectedV788CoMap A B X.A Y.A f
      h := by
        apply CategoryTheory.Comonad.Coalgebra.Hom.ext
        exact (selectedV788AlgMap A B (selectedV729Algebra A B X.A.A X.a.f)
          (selectedV729Algebra A B Y.A.A Y.a.f) f).h }
  map_preimage _ := rfl
  preimage_map _ := CategoryTheory.Monad.Algebra.Hom.ext
    (CategoryTheory.Comonad.Coalgebra.Hom.ext rfl)

theorem selectedV788Equivalence : (selectedV788Forget A B).IsEquivalence := by
  let h := selectedV788Full A B
  refine { full := h.full, faithful := h.faithful, essSurj := ⟨?_⟩ }
  intro Z
  obtain ⟨x⟩ := (selectedV729Return A B Z.val).mpr Z.property
  obtain ⟨y⟩ := (selectedV788Return A B Z.val).mpr Z.property
  exact ⟨selectedV788Mixed A B (selectedV729Algebra A B Z.val x) y,⟨Iso.refl Z⟩⟩

theorem selectedV788EquivalenceDual : (selectedV788ForgetDual A B).IsEquivalence := by
  let h := selectedV788FullDual A B
  refine { full := h.full, faithful := h.faithful, essSurj := ⟨?_⟩ }
  intro Z
  obtain ⟨x⟩ := (selectedV729Return A B Z.val).mpr Z.property
  obtain ⟨y⟩ := (selectedV788Return A B Z.val).mpr Z.property
  exact ⟨selectedV788Dual A B (selectedV788Coalgebra A B Z.val y) x,⟨Iso.refl Z⟩⟩

def selectedV788Orders : (selectedV788LiftC A B).Coalgebra ≌ (selectedV788LiftT A B).Algebra := by
  letI := selectedV788Equivalence A B
  letI := selectedV788EquivalenceDual A B
  exact (selectedV788Forget A B).asEquivalence.trans
    (selectedV788ForgetDual A B).asEquivalence.symm

theorem selectedV788Carrier (D : SelectedV721Object A B) :
    (∃ X : (selectedV788LiftC A B).Coalgebra, X.A.A = D) ↔ selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨X,rfl⟩
    exact ((selectedV788Forget A B).obj X).property
  · intro z
    obtain ⟨x⟩ := (selectedV729Return A B D).mpr z
    obtain ⟨y⟩ := (selectedV788Return A B D).mpr z
    exact ⟨selectedV788Mixed A B (selectedV729Algebra A B D x) y,rfl⟩

theorem selectedV788Obstruction (D : SelectedV721Object A B) :
    (¬ ∃ X : (selectedV788LiftC A B).Coalgebra, X.A.A = D) ↔
      ∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        0 < selectedV720Weight A B D.family D.glue h q e := by
  rw [selectedV788Carrier,← selectedV785Obstruction A B D,← not_nonempty_iff,
    selectedV785Reverse]

#print axioms selectedV788Return
#print axioms selectedV788Coalgebra
#print axioms selectedV788CoCarrier
#print axioms selectedV788AlgMap
#print axioms selectedV788CoMap
#print axioms selectedV788OnAlg
#print axioms selectedV788OnCo
#print axioms selectedV788CF
#print axioms selectedV788TF
#print axioms selectedV788LiftC
#print axioms selectedV788LiftT
#print axioms selectedV788Compatible
#print axioms selectedV788Unique
#print axioms selectedV788Mixed
#print axioms selectedV788Dual
#print axioms selectedV788Forget
#print axioms selectedV788ForgetDual
#print axioms selectedV788Full
#print axioms selectedV788FullDual
#print axioms selectedV788Equivalence
#print axioms selectedV788EquivalenceDual
#print axioms selectedV788Orders
#print axioms selectedV788Carrier
#print axioms selectedV788Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV788
