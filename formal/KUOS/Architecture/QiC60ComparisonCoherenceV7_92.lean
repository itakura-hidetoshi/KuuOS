import KUOS.Architecture.QiC60MixedHorizontalV7_91

/-! Horizontal comparisons for directed C60 descent. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV792
open KUOS.Architecture.QiC60SharedEdgeV791
open KUOS.Architecture.QiC60SharedEdgeV790
open KUOS.Architecture.QiC60SharedEdgeV789
open KUOS.Architecture.QiC60SharedEdgeV788
open KUOS.Architecture.QiC60SharedEdgeV735
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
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
open scoped CategoryTheory.Bicategory

variable {a b : Fin 9}



open scoped CategoryTheory.Prod
variable (A B C D : SelectedV688Vertex a b)

theorem selectedV792TZero (X : SelectedV721Object A B) :
    (selectedV720Zero A B) ((selectedV729Monad A B).obj X).family ((selectedV729Monad A B).obj X).glue := selectedV729Reflected A B X

theorem selectedV792CZero (X : SelectedV721Object A B) :
    (selectedV720Zero A B) ((selectedV786Comonad A B).obj X).family ((selectedV786Comonad A B).obj X).glue :=
  selectedV727Zero A B ((selectedV784Right A B).obj X)

theorem selectedV792Out {X Y : SelectedV721Object A B}
    (z : (selectedV720Zero A B) Y.family Y.glue) {f g : (selectedV729Monad A B).obj X ⟶ Y}
    (h : (selectedV729Monad A B).η.app X ≫ f = (selectedV729Monad A B).η.app X ≫ g) : f = g := by
  haveI : IsIso ((selectedV729Monad A B).η.app Y) := (selectedV728Zero A B Y).mpr z
  have k := ((selectedV729Monad A B).toFunctor.map_comp ((selectedV729Monad A B).η.app X) (f)).symm.trans
    ((congrArg (fun u : X ⟶ Y => (selectedV729Monad A B).map u) h).trans
      ((selectedV729Monad A B).toFunctor.map_comp ((selectedV729Monad A B).η.app X) (g)))
  have eq₀ := selectedV729Coincide A B X
  erw [eq₀] at k
  apply (cancel_mono ((selectedV729Monad A B).η.app Y)).mp
  erw [(selectedV729Monad A B).unit_naturality,(selectedV729Monad A B).unit_naturality]
  exact k

theorem selectedV792In {X Y : SelectedV721Object A B}
    (z : (selectedV720Zero A B) X.family X.glue) {f g : X ⟶ (selectedV786Comonad A B).obj Y}
    (h : f ≫ (selectedV786Comonad A B).ε.app Y = g ≫ (selectedV786Comonad A B).ε.app Y) : f = g := by
  haveI : IsIso ((selectedV786Comonad A B).ε.app X) := (selectedV785Zero A B X).mpr z
  letI := selectedV786Delta A B
  have k := ((selectedV786Comonad A B).toFunctor.map_comp (f) ((selectedV786Comonad A B).ε.app Y)).symm.trans
    ((congrArg (fun u : X ⟶ Y => (selectedV786Comonad A B).map u) h).trans
      ((selectedV786Comonad A B).toFunctor.map_comp (g) ((selectedV786Comonad A B).ε.app Y)))
  have eq₀ := (selectedV786Comonad A B).map_counit_app Y
  erw [eq₀] at k
  apply (cancel_epi ((selectedV786Comonad A B).ε.app X)).mp
  erw [← (selectedV786Comonad A B).counit_naturality,← (selectedV786Comonad A B).counit_naturality]
  exact k

def selectedV792Weight {X Y : SelectedV721Object A B} (f : X ⟶ Y)
    (s : Site) (q : SelectedV623Over s) (e : Edge) : ℕ :=
  selectedV718Weight A B s (f.val s) q e

theorem selectedV792Iso {X Y : SelectedV721Object A B} (f : X ⟶ Y) :
    IsIso f ↔ ∀ s q e, (selectedV792Weight A B) f s q e = 0 := by
  rw [selectedV721Iso]
  exact forall_congr' fun s => selectedV718Classification A B s (f.val s)

variable (X : SelectedV721Object A B) (Y : SelectedV721Object B C)

theorem selectedV792Eta :
    (selectedV729Monad A C).η.app ((selectedV724Compose A B C).obj (X,Y)) ≫ (selectedV791T A B C) X Y = (selectedV724Compose A B C).map ((selectedV729Monad A B).η.app X ×ₘ (selectedV729Monad B C).η.app Y) :=
  selectedV791OutEq A C (selectedV791TZ A B C X Y) _

theorem selectedV792Eps :
    (selectedV791C A B C) X Y ≫ (selectedV786Comonad A C).ε.app ((selectedV724Compose A B C).obj (X,Y)) = (selectedV724Compose A B C).map ((selectedV786Comonad A B).ε.app X ×ₘ (selectedV786Comonad B C).ε.app Y) :=
  selectedV791InEq A C (selectedV791CZ A B C X Y) _

theorem selectedV792TWeight (s : Site) (q : SelectedV623Over s) (e : Edge) :
    (selectedV792Weight A C) ((selectedV791T A B C) X Y) s q e = 0 := by
  have k := congrArg (fun f => (selectedV792Weight A C) f s q e) (selectedV792Eta A B C X Y)
  change (selectedV792Weight A C) ((selectedV729Monad A C).η.app ((selectedV724Compose A B C).obj (X,Y)) ≫ (selectedV791T A B C) X Y) s q e =
    (selectedV792Weight A C) ((selectedV724Compose A B C).map ((selectedV729Monad A B).η.app X ×ₘ (selectedV729Monad B C).η.app Y)) s q e at k
  unfold selectedV792Weight at k
  erw [selectedV724MapWeight] at k
  change selectedV718Weight A C s ((((selectedV729Monad A C).η.app ((selectedV724Compose A B C).obj (X,Y))).val s) ≫ (((selectedV791T A B C) X Y).val s)) q e =
    (selectedV792Weight A B) ((selectedV729Monad A B).η.app X) s q e + (selectedV792Weight B C) ((selectedV729Monad B C).η.app Y) s q e at k
  rw [selectedV718Vertical] at k
  have w : (selectedV792Weight A C) ((selectedV729Monad A C).η.app ((selectedV724Compose A B C).obj (X,Y))) s q e = (selectedV792Weight A B) ((selectedV729Monad A B).η.app X) s q e + (selectedV792Weight B C) ((selectedV729Monad B C).η.app Y) s q e := by
    exact (selectedV728Weight A C ((selectedV724Compose A B C).obj (X,Y)) s q e).trans
      ((selectedV724Weight A B C X Y q.property ⟨q.val,le_rfl⟩ e).trans
        (congrArg₂ Nat.add (selectedV728Weight A B X s q e).symm (selectedV728Weight B C Y s q e).symm))
  exact Nat.add_left_cancel (k.trans (w.symm.trans (Nat.add_zero _).symm))

theorem selectedV792Strong : IsIso ((selectedV791T A B C) X Y) :=
  (selectedV792Iso A C _).mpr (selectedV792TWeight A B C X Y)

theorem selectedV792Budget (s : Site) (q : SelectedV623Over s) (e : Edge) :
    (selectedV792Weight A C) ((selectedV791C A B C) X Y) s q e + (selectedV792Weight A C) ((selectedV786Comonad A C).ε.app ((selectedV724Compose A B C).obj (X,Y))) s q e =
      (selectedV792Weight A B) ((selectedV786Comonad A B).ε.app X) s q e + (selectedV792Weight B C) ((selectedV786Comonad B C).ε.app Y) s q e :=
  (selectedV718Vertical A C s (((selectedV791C A B C) X Y).val s) (((selectedV786Comonad A C).ε.app ((selectedV724Compose A B C).obj (X,Y))).val s) q e).symm.trans
    ((congrArg (fun f => (selectedV792Weight A C) f s q e) (selectedV792Eps A B C X Y)).trans
      (selectedV724MapWeight A B C ((selectedV786Comonad A B).ε.app X ×ₘ (selectedV786Comonad B C).ε.app Y) s q e))

theorem selectedV792Exact :
    IsIso ((selectedV791C A B C) X Y) ↔ ∀ s q e, (selectedV792Weight A C) ((selectedV786Comonad A C).ε.app ((selectedV724Compose A B C).obj (X,Y))) s q e =
      (selectedV792Weight A B) ((selectedV786Comonad A B).ε.app X) s q e + (selectedV792Weight B C) ((selectedV786Comonad B C).ε.app Y) s q e := by
  rw [selectedV792Iso]
  constructor
  · intro h s q e
    have b₀ := selectedV792Budget A B C X Y s q e
    rw [h s q e,zero_add] at b₀
    exact b₀
  · intro h s q e
    have b₀ := selectedV792Budget A B C X Y s q e
    exact Nat.add_right_cancel (b₀.trans ((h s q e).symm.trans (Nat.zero_add _).symm))

theorem selectedV792Failure :
    IsEmpty ((selectedV786Comonad A C).obj ((selectedV724Compose A B C).obj (X,Y)) ⟶ (selectedV724Compose A B C).obj ((selectedV786Comonad A B).obj X,(selectedV786Comonad B C).obj Y)) ↔
    ∃ s q e, (selectedV792Weight A C) ((selectedV786Comonad A C).ε.app ((selectedV724Compose A B C).obj (X,Y))) s q e <
      (selectedV792Weight A B) ((selectedV786Comonad A B).ε.app X) s q e + (selectedV792Weight B C) ((selectedV786Comonad B C).ε.app Y) s q e := by
  rw [← not_nonempty_iff,selectedV791Reverse A C ((selectedV791C A B C) X Y),selectedV792Exact]
  push Not
  constructor
  · rintro ⟨s,q,e,h⟩
    refine ⟨s,q,e,?_⟩
    exact lt_of_le_of_ne ((Nat.le_add_left _ _).trans_eq (selectedV792Budget A B C X Y s q e)) h
  · rintro ⟨s,q,e,h⟩
    exact ⟨s,q,e,ne_of_lt h⟩

theorem selectedV792Pair {U U' U'' : SelectedV721Object A B}
    {V V' V'' : SelectedV721Object B C} (f : U ⟶ U') (g : V ⟶ V')
    (i : U' ⟶ U'') (j : V' ⟶ V'') :
    (selectedV724Compose A B C).map (f ×ₘ g) ≫ (selectedV724Compose A B C).map (i ×ₘ j) = (selectedV724Compose A B C).map ((f ≫ i) ×ₘ (g ≫ j)) :=
  (selectedV725Interchange A B C f g i j).symm

theorem selectedV792TNatural {X' : SelectedV721Object A B} {Y' : SelectedV721Object B C}
    (f : X ⟶ X') (g : Y ⟶ Y') :
    (selectedV729Monad A C).map ((selectedV724Compose A B C).map (f ×ₘ g)) ≫ (selectedV791T A B C) X' Y' =
    (selectedV791T A B C) X Y ≫ (selectedV724Compose A B C).map ((selectedV729Monad A B).map f ×ₘ (selectedV729Monad B C).map g) := by
  apply selectedV792Out A C (selectedV791TZ A B C X' Y')
  erw [← Category.assoc,← (selectedV729Monad A C).unit_naturality,Category.assoc,selectedV792Eta,
    ← Category.assoc ((selectedV729Monad A C).η.app ((selectedV724Compose A B C).obj (X,Y))),selectedV792Eta,
    selectedV792Pair,selectedV792Pair,(selectedV729Monad A B).unit_naturality,(selectedV729Monad B C).unit_naturality]

theorem selectedV792CNatural {X' : SelectedV721Object A B} {Y' : SelectedV721Object B C}
    (f : X ⟶ X') (g : Y ⟶ Y') :
    (selectedV724Compose A B C).map ((selectedV786Comonad A B).map f ×ₘ (selectedV786Comonad B C).map g) ≫ (selectedV791C A B C) X' Y' =
    (selectedV791C A B C) X Y ≫ (selectedV786Comonad A C).map ((selectedV724Compose A B C).map (f ×ₘ g)) := by
  apply selectedV792In A C (selectedV791CZ A B C X Y)
  rw [Category.assoc,Category.assoc]
  erw [selectedV792Eps,(selectedV786Comonad A C).counit_naturality,← Category.assoc ((selectedV791C A B C) X Y),
    selectedV792Eps,selectedV792Pair,selectedV792Pair,(selectedV786Comonad A B).counit_naturality,(selectedV786Comonad B C).counit_naturality]

theorem selectedV792Mul :
    (selectedV729Monad A C).μ.app ((selectedV724Compose A B C).obj (X,Y)) ≫ (selectedV791T A B C) X Y =
    (selectedV729Monad A C).map ((selectedV791T A B C) X Y) ≫ (selectedV791T A B C) ((selectedV729Monad A B).obj X) ((selectedV729Monad B C).obj Y) ≫ (selectedV724Compose A B C).map ((selectedV729Monad A B).μ.app X ×ₘ (selectedV729Monad B C).μ.app Y) := by
  apply selectedV792Out A C (selectedV791TZ A B C X Y)
  rw [← Category.assoc,(selectedV729Monad A C).left_unit,Category.id_comp]
  erw [← Category.assoc,← (selectedV729Monad A C).unit_naturality,Category.assoc ((selectedV791T A B C) X Y),
    ← Category.assoc ((selectedV729Monad A C).η.app ((selectedV724Compose A B C).obj ((selectedV729Monad A B).obj X,(selectedV729Monad B C).obj Y))),selectedV792Eta,
    selectedV792Pair,(selectedV729Monad A B).left_unit,(selectedV729Monad B C).left_unit]
  exact (Category.comp_id _).symm.trans (congrArg (fun u => (selectedV791T A B C) X Y ≫ u)
    ((selectedV724Compose A B C).map_id ((selectedV729Monad A B).obj X,(selectedV729Monad B C).obj Y)).symm)

theorem selectedV792Comul :
    (selectedV791C A B C) X Y ≫ (selectedV786Comonad A C).δ.app ((selectedV724Compose A B C).obj (X,Y)) =
    (selectedV724Compose A B C).map ((selectedV786Comonad A B).δ.app X ×ₘ (selectedV786Comonad B C).δ.app Y) ≫ (selectedV791C A B C) ((selectedV786Comonad A B).obj X) ((selectedV786Comonad B C).obj Y) ≫ (selectedV786Comonad A C).map ((selectedV791C A B C) X Y) := by
  apply selectedV792In A C (selectedV791CZ A B C X Y)
  rw [Category.assoc,(selectedV786Comonad A C).left_counit,Category.comp_id,Category.assoc,Category.assoc]
  erw [(selectedV786Comonad A C).counit_naturality,← Category.assoc ((selectedV791C A B C) ((selectedV786Comonad A B).obj X) ((selectedV786Comonad B C).obj Y)),
    selectedV792Eps,← Category.assoc,selectedV792Pair,(selectedV786Comonad A B).left_counit,(selectedV786Comonad B C).left_counit]
  exact (Category.id_comp _).symm.trans (congrArg (fun u => u ≫ (selectedV791C A B C) X Y)
    ((selectedV724Compose A B C).map_id ((selectedV786Comonad A B).obj X,(selectedV786Comonad B C).obj Y)).symm)

variable (Z : SelectedV721Object C D)

theorem selectedV792TAssoc :
    (selectedV791T A C D) ((selectedV724Compose A B C).obj (X,Y)) Z ≫ (selectedV724Compose A C D).map ((selectedV791T A B C) X Y ×ₘ 𝟙 ((selectedV729Monad C D).obj Z)) ≫
      (selectedV725Assoc A B C D).hom.app (((selectedV729Monad A B).obj X,(selectedV729Monad B C).obj Y),(selectedV729Monad C D).obj Z) =
    (selectedV729Monad A D).map ((selectedV725Assoc A B C D).hom.app ((X,Y),Z)) ≫
      (selectedV791T A B D) X ((selectedV724Compose B C D).obj (Y,Z)) ≫ (selectedV724Compose A B D).map (𝟙 ((selectedV729Monad A B).obj X) ×ₘ (selectedV791T B C D) Y Z) := by
  apply selectedV792Out A D ((selectedV724Zero A B D _ _).mpr
    ⟨selectedV729Reflected A B X,selectedV791TZ B C D Y Z⟩)
  rw [← Category.assoc,selectedV792Eta,← Category.assoc,selectedV792Pair,
    selectedV792Eta,Category.comp_id]
  erw [← Category.assoc ((selectedV729Monad A D).η.app _),← (selectedV729Monad A D).unit_naturality,Category.assoc ((selectedV725Assoc A B C D).hom.app _),
    ← Category.assoc ((selectedV729Monad A D).η.app _),selectedV792Eta,selectedV792Pair,Category.comp_id,selectedV792Eta]
  exact (selectedV725Assoc A B C D).hom.naturality (((selectedV729Monad A B).η.app X ×ₘ (selectedV729Monad B C).η.app Y) ×ₘ (selectedV729Monad C D).η.app Z)

theorem selectedV792CAssoc :
    (selectedV724Compose A C D).map ((selectedV791C A B C) X Y ×ₘ 𝟙 ((selectedV786Comonad C D).obj Z)) ≫ (selectedV791C A C D) ((selectedV724Compose A B C).obj (X,Y)) Z ≫
      (selectedV786Comonad A D).map ((selectedV725Assoc A B C D).hom.app ((X,Y),Z)) =
    (selectedV725Assoc A B C D).hom.app (((selectedV786Comonad A B).obj X,(selectedV786Comonad B C).obj Y),(selectedV786Comonad C D).obj Z) ≫
      (selectedV724Compose A B D).map (𝟙 ((selectedV786Comonad A B).obj X) ×ₘ (selectedV791C B C D) Y Z) ≫ (selectedV791C A B D) X ((selectedV724Compose B C D).obj (Y,Z)) := by
  apply selectedV792In A D ((selectedV724Zero A C D _ _).mpr
    ⟨selectedV791CZ A B C X Y,selectedV792CZero C D Z⟩)
  simp only [Category.assoc]
  erw [(selectedV786Comonad A D).counit_naturality,← Category.assoc ((selectedV791C A C D) ((selectedV724Compose A B C).obj (X,Y)) Z),
    selectedV792Eps,← Category.assoc,selectedV792Pair,selectedV792Eps,Category.id_comp,
    selectedV792Eps,selectedV792Pair,Category.id_comp,selectedV792Eps]
  exact (selectedV725Assoc A B C D).hom.naturality (((selectedV786Comonad A B).ε.app X ×ₘ (selectedV786Comonad B C).ε.app Y) ×ₘ (selectedV786Comonad C D).ε.app Z)

theorem selectedV792UnitZero : (selectedV720Zero A A) (selectedV725Unit A).family (selectedV725Unit A).glue :=
  ((selectedV726Restrict A A).obj (selectedV715Unit A)).property

def selectedV792TU : (selectedV729Monad A A).obj (selectedV725Unit A) ⟶ (selectedV725Unit A) :=
  selectedV791Out A A (selectedV792UnitZero A) (𝟙 (selectedV725Unit A))

def selectedV792CU : (selectedV725Unit A) ⟶ (selectedV786Comonad A A).obj (selectedV725Unit A) :=
  selectedV791In A A (selectedV792UnitZero A) (𝟙 (selectedV725Unit A))

theorem selectedV792TUeq : (selectedV729Monad A A).η.app (selectedV725Unit A) ≫ selectedV792TU A = 𝟙 (selectedV725Unit A) :=
  selectedV791OutEq A A (selectedV792UnitZero A) (𝟙 (selectedV725Unit A))

theorem selectedV792CUeq : selectedV792CU A ≫ (selectedV786Comonad A A).ε.app (selectedV725Unit A) = 𝟙 (selectedV725Unit A) :=
  selectedV791InEq A A (selectedV792UnitZero A) (𝟙 (selectedV725Unit A))

theorem selectedV792TLeft :
    (selectedV791T A A B) (selectedV725Unit A) X ≫ (selectedV724Compose A A B).map (selectedV792TU A ×ₘ 𝟙 ((selectedV729Monad A B).obj X)) ≫
      (selectedV725Left A B).hom.app ((selectedV729Monad A B).obj X) = (selectedV729Monad A B).map ((selectedV725Left A B).hom.app X) := by
  apply selectedV792Out A B (selectedV729Reflected A B X)
  rw [← Category.assoc,selectedV792Eta,← Category.assoc,selectedV792Pair,
    selectedV792TUeq,Category.comp_id]
  erw [← (selectedV729Monad A B).unit_naturality]
  exact (selectedV725Left A B).hom.naturality ((selectedV729Monad A B).η.app X)

theorem selectedV792CLeft :
    (selectedV724Compose A A B).map (selectedV792CU A ×ₘ 𝟙 ((selectedV786Comonad A B).obj X)) ≫ (selectedV791C A A B) (selectedV725Unit A) X ≫
      (selectedV786Comonad A B).map ((selectedV725Left A B).hom.app X) = (selectedV725Left A B).hom.app ((selectedV786Comonad A B).obj X) := by
  apply selectedV792In A B ((selectedV724Zero A A B (selectedV725Unit A) ((selectedV786Comonad A B).obj X)).mpr
    ⟨selectedV792UnitZero A,selectedV792CZero A B X⟩)
  simp only [Category.assoc]
  erw [(selectedV786Comonad A B).counit_naturality,← Category.assoc ((selectedV791C A A B) (selectedV725Unit A) X),
    selectedV792Eps,← Category.assoc,selectedV792Pair,selectedV792CUeq,Category.id_comp]
  exact (selectedV725Left A B).hom.naturality ((selectedV786Comonad A B).ε.app X)

theorem selectedV792TRight :
    (selectedV791T A B B) X (selectedV725Unit B) ≫ (selectedV724Compose A B B).map (𝟙 ((selectedV729Monad A B).obj X) ×ₘ selectedV792TU B) ≫
      (selectedV725Right A B).hom.app ((selectedV729Monad A B).obj X) = (selectedV729Monad A B).map ((selectedV725Right A B).hom.app X) := by
  apply selectedV792Out A B (selectedV729Reflected A B X)
  rw [← Category.assoc,selectedV792Eta,← Category.assoc,selectedV792Pair,
    selectedV792TUeq,Category.comp_id]
  erw [← (selectedV729Monad A B).unit_naturality]
  exact (selectedV725Right A B).hom.naturality ((selectedV729Monad A B).η.app X)

theorem selectedV792CRight :
    (selectedV724Compose A B B).map (𝟙 ((selectedV786Comonad A B).obj X) ×ₘ selectedV792CU B) ≫ (selectedV791C A B B) X (selectedV725Unit B) ≫
      (selectedV786Comonad A B).map ((selectedV725Right A B).hom.app X) = (selectedV725Right A B).hom.app ((selectedV786Comonad A B).obj X) := by
  apply selectedV792In A B ((selectedV724Zero A B B ((selectedV786Comonad A B).obj X) (selectedV725Unit B)).mpr
    ⟨selectedV792CZero A B X,selectedV792UnitZero B⟩)
  simp only [Category.assoc]
  erw [(selectedV786Comonad A B).counit_naturality,← Category.assoc ((selectedV791C A B B) X (selectedV725Unit B)),
    selectedV792Eps,← Category.assoc,selectedV792Pair,selectedV792CUeq,Category.id_comp]
  exact (selectedV725Right A B).hom.naturality ((selectedV786Comonad A B).ε.app X)

#print axioms selectedV792TZero
#print axioms selectedV792CZero
#print axioms selectedV792Out
#print axioms selectedV792In
#print axioms selectedV792Weight
#print axioms selectedV792Iso
#print axioms selectedV792Eta
#print axioms selectedV792Eps
#print axioms selectedV792TWeight
#print axioms selectedV792Strong
#print axioms selectedV792Budget
#print axioms selectedV792Exact
#print axioms selectedV792Failure
#print axioms selectedV792Pair
#print axioms selectedV792TNatural
#print axioms selectedV792CNatural
#print axioms selectedV792Mul
#print axioms selectedV792Comul
#print axioms selectedV792TAssoc
#print axioms selectedV792CAssoc
#print axioms selectedV792UnitZero
#print axioms selectedV792TU
#print axioms selectedV792CU
#print axioms selectedV792TUeq
#print axioms selectedV792CUeq
#print axioms selectedV792TLeft
#print axioms selectedV792CLeft
#print axioms selectedV792TRight
#print axioms selectedV792CRight
end
end KUOS.Architecture.QiC60SharedEdgeV792
