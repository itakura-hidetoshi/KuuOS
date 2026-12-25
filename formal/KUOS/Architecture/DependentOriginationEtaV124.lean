import KUOS.Architecture.DependentOriginationEtaV123

/-! Identity legs, maximal charts and directed interchange.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV124
open CategoryTheory CategoryTheory.Bicategory Opposite
open KUOS.Architecture.DependentOriginationEtaV22
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV115 (compareCover splitReflection)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (Arrows stackGen stackCriterionD stackToRaw stackToRawCriterion)
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l


open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV4 (isStackBot)


open KUOS.Architecture.DependentOriginationEtaV120
open Pseudofunctor.DescentData Pseudofunctor.LocallyDiscreteOpToCat


open KUOS.Architecture.DependentOriginationEtaV121


open KUOS.Architecture.DependentOriginationEtaV122

open KUOS.Architecture.DependentOriginationEtaV123

section First
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {X Y : C}

def tip (X : C) : (Over X)ᵒᵖ := op (Over.mk (𝟙 X))

def firstAt (X : C) : F.obj ⟨op X⟩ ⥤ Label J F (tip X) where
  obj A := ⟨A⟩
  map {A B} m := (insertHom J F A B).app (tip X) ((F.map (𝟙 X).op.toLoc).toFunctor.map m)
  map_id A := by
    rw [CategoryTheory.Functor.map_id]
    rfl
  map_comp {A B D} m n := by
    rw [Functor.map_comp]
    exact (seqInsert J F A B D (tip X) _ _).symm

theorem firstOnto (A : Label J F (tip X)) : ∃ B, (firstAt J F X).obj B = A :=
  ⟨A.val,rfl⟩

theorem firstBijective [F.IsPrestack J] (A B : F.obj ⟨op X⟩) :
    Function.Bijective ((firstAt J F X).map : (A ⟶ B) → _) := by
  let L : (F.map (𝟙 X).op.toLoc).toFunctor ≅ 𝟭 (F.obj ⟨op X⟩) :=
    Cat.Hom.toNatIso (F.mapId ⟨op X⟩)
  let e := (Functor.FullyFaithful.id _).ofIso L.symm
  letI := already J F A B
  exact (ConcreteCategory.bijective_of_isIso ((insertHom J F A B).app (tip X))).comp
    (e.map_bijective (X := A) (Y := B))

def tipArrow (f : Y ⟶ X) : tip X ⟶ (Over.map f).op.obj (tip Y) :=
  (Over.homMk (𝟙 Y ≫ f) (Category.comp_id _)).op

def reindex (f : Y ⟶ X) : Label J F (tip X) ⥤ Label J F (tip Y) :=
  restrictLabel J F (tipArrow f) ⋙ baseFunctor J f F (tip Y)

theorem reindexRaw (f : Y ⟶ X) (A B : F.obj ⟨op X⟩)
    (m : (F.presheafHom A B).obj (tip X)) :
    (reindex J F f).map (X := ⟨A⟩) (Y := ⟨B⟩) ((insertHom J F A B).app (tip X) m) =
      (insertHom J F ((F.map f.op.toLoc).toFunctor.obj A)
        ((F.map f.op.toLoc).toFunctor.obj B)).app (tip Y)
        ((F.overMapCompPresheafHomIso A B f).hom.app (tip Y)
          ((F.presheafHom A B).map (tipArrow f) m)) := by
  change (homBase J f F A B).hom.app (tip Y)
    ((sections J F A B).map (tipArrow f) ((insertHom J F A B).app _ m)) = _
  rw [← NatTrans.naturality_apply,changeRaw]

def legIso (f : Y ⟶ X) : op (Over.mk f) ≅ (Over.map f).op.obj (tip Y) :=
  eqToIso (by change op (Over.mk f) = op (Over.mk (𝟙 Y ≫ f)); rw [Category.id_comp])

def legEval (f : Y ⟶ X) (A B : F.obj ⟨op X⟩) :=
  ((sections J F A B).mapIso (legIso f)) ≪≫ (homBase J f F A B).app (tip Y)

theorem legRoundTrip (f : Y ⟶ X) (A B : F.obj ⟨op X⟩)
    (m : (sections J F A B).obj (op (Over.mk f))) :
    (legEval J F f A B).inv ((legEval J F f A B).hom m) = m :=
  Iso.hom_inv_id_apply _ _

theorem reindexEval (f : Y ⟶ X) (A B : Label J F (tip X)) (m : A ⟶ B) :
    (reindex J F f).map m = (legEval J F f A.val B.val).hom
      ((sections J F A.val B.val).map ((tipArrow f) ≫ (legIso f).inv) m) := by
  let P := sections J F A.val B.val
  have h := ConcreteCategory.congr_hom (P.map_comp (tipArrow f) (legIso f).inv) m
  change (homBase J f F A.val B.val).hom.app (tip Y) (P.map (tipArrow f) m) =
    (homBase J f F A.val B.val).hom.app (tip Y)
      (P.map (legIso f).hom (P.map (tipArrow f ≫ (legIso f).inv) m))
  rw [h]
  exact congrArg ((homBase J f F A.val B.val).hom.app (tip Y))
    (Iso.inv_hom_id_apply (P.mapIso (legIso f)) (P.map (tipArrow f) m)).symm

theorem firstKernel (A B : F.obj ⟨op X⟩) (m n : A ⟶ B) :
    (firstAt J F X).map m = (firstAt J F X).map n ↔
    Presheaf.equalizerSieve (F := F.presheafHom A B)
      (show (F.presheafHom A B).obj (tip X) from (F.map (𝟙 X).op.toLoc).toFunctor.map m) ((F.map (𝟙 X).op.toLoc).toFunctor.map n)
      ∈ (J.over X) (tip X).unop :=
  localEquality (J.over X) (F.presheafHom A B) (X := tip X) _ _

variable (G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [G.IsPrestack J]
  {A B D : F.obj ⟨op X⟩} {U V W : G.obj ⟨op X⟩}

def prolong (a : F.presheafHom A B ⟶ G.presheafHom U V) :
    sections J F A B ⟶ G.presheafHom U V :=
  (J.over X).sheafifyLift a (Pseudofunctor.IsPrestack.isSheaf J U V)

theorem prolongRaw (a : F.presheafHom A B ⟶ G.presheafHom U V)
    (p : (Over X)ᵒᵖ) (m : (F.presheafHom A B).obj p) :
    (prolong J F G a).app p ((insertHom J F A B).app p m) = a.app p m := by
  have e := congrArg (fun f => f.app p)
    ((J.over X).toSheafify_sheafifyLift a (Pseudofunctor.IsPrestack.isSheaf J U V))
  exact ConcreteCategory.congr_hom e m

theorem prolongSeq (a : F.presheafHom A B ⟶ G.presheafHom U V)
    (b : F.presheafHom B D ⟶ G.presheafHom V W)
    (c : F.presheafHom A D ⟶ G.presheafHom U W)
    (h : ∀ p (m : (F.presheafHom A B).obj p) (n : (F.presheafHom B D).obj p),
      c.app p (m ≫ n) = a.app p m ≫ b.app p n)
    (p : (Over X)ᵒᵖ) (m : (sections J F A B).obj p) (n : (sections J F B D).obj p) :
    (prolong J F G c).app p (KUOS.Architecture.DependentOriginationEtaV119.seq J F A B D p m n) =
      (prolong J F G a).app p m ≫ (prolong J F G b).app p n := by
  let P := F.presheafHom A B
  let Q := F.presheafHom B D
  let K : pairs (sections J F A B) (sections J F B D) ⟶
      pairs (G.presheafHom U V) (G.presheafHom V W) :=
    { app q := TypeCat.ofHom (fun x => ((prolong J F G a).app q x.1,(prolong J F G b).app q x.2))
      naturality := by
        intro q r f
        ext x
        apply Prod.ext
        · exact NatTrans.naturality_apply (prolong J F G a) f x.1
        · exact NatTrans.naturality_apply (prolong J F G b) f x.2 }
  have e : extendPair (J.over X) P Q (rawSeq F A B D) ≫ prolong J F G c =
      K ≫ rawSeq G U V W := by
    apply (pairLocal (J.over X) P Q _ (Pseudofunctor.IsPrestack.isSheaf J U W)).1
    ext q x
    change (prolong J F G c).app q (KUOS.Architecture.DependentOriginationEtaV119.seq J F A B D q
      ((insertHom J F A B).app q x.1) ((insertHom J F B D).app q x.2)) =
      (prolong J F G a).app q ((insertHom J F A B).app q x.1) ≫
      (prolong J F G b).app q ((insertHom J F B D).app q x.2)
    rw [seqInsert,prolongRaw,prolongRaw,prolongRaw,h]
  have t := congrArg (fun f => f.app p) e
  let x : (pairs (sections J F A B) (sections J F B D)).obj p := (m,n)
  exact ConcreteCategory.congr_hom t x


theorem prolongSquare {Z : G.obj ⟨op X⟩}
    (a : F.presheafHom A B ⟶ G.presheafHom U V)
    (b : F.presheafHom A B ⟶ G.presheafHom W Z)
    (l : U ⟶ W) (r : V ⟶ Z)
    (h : ∀ p (x : (F.presheafHom A B).obj p),
      a.app p x ≫ (G.map p.unop.hom.op.toLoc).toFunctor.map r =
        (G.map p.unop.hom.op.toLoc).toFunctor.map l ≫ b.app p x)
    (p : (Over X)ᵒᵖ) (m : (sections J F A B).obj p) :
    (prolong J F G a).app p m ≫ (G.map p.unop.hom.op.toLoc).toFunctor.map r =
      (G.map p.unop.hom.op.toLoc).toFunctor.map l ≫ (prolong J F G b).app p m := by
  have s := (isSheaf_iff_isSheaf_of_type _ _).mp (Pseudofunctor.IsPrestack.isSheaf J U Z)
  apply (s.isSeparated _ (Presheaf.imageSieve_mem (J.over X) (insertHom J F A B) m)).ext
  rintro Y f ⟨x,hx⟩
  change pullHom ((prolong J F G a).app p m ≫ (G.map p.unop.hom.op.toLoc).toFunctor.map r)
      f.left Y.hom Y.hom (Over.w f) (Over.w f) =
    pullHom ((G.map p.unop.hom.op.toLoc).toFunctor.map l ≫ (prolong J F G b).app p m)
      f.left Y.hom Y.hom (Over.w f) (Over.w f)
  rw [pullSeq _ _ f.left Y.hom Y.hom Y.hom (Over.w f) (Over.w f) (Over.w f),
      pullSeq _ _ f.left Y.hom Y.hom Y.hom (Over.w f) (Over.w f) (Over.w f),pullMap,pullMap]
  change (G.presheafHom U V).map f.op ((prolong J F G a).app p m) ≫ _ =
    _ ≫ (G.presheafHom W Z).map f.op ((prolong J F G b).app p m)
  rw [← NatTrans.naturality_apply,← NatTrans.naturality_apply]
  erw [← hx,prolongRaw,prolongRaw,h]

theorem reindexUnit (f : Y ⟶ X) (A B : F.obj ⟨op X⟩) (m : A ⟶ B) :
    (reindex J F f).map ((firstAt J F X).map m) =
    (firstAt J F Y).map ((F.map f.op.toLoc).toFunctor.map m) := by
  change (reindex J F f).map (X := ⟨A⟩) (Y := ⟨B⟩)
    ((insertHom J F A B).app (tip X) ((F.map (𝟙 X).op.toLoc).toFunctor.map m)) = _
  rw [reindexRaw]
  have z := pullMap (F := F) m (𝟙 X) (𝟙 Y ≫ f) (𝟙 Y ≫ f) (Category.comp_id _)
  change (F.presheafHom A B).map (tipArrow f) ((F.map (𝟙 X).op.toLoc).toFunctor.map m) = _ at z
  rw [z]
  let e := Cat.Hom.toNatIso (F.mapComp' f.op.toLoc (𝟙 Y).op.toLoc (𝟙 Y ≫ f).op.toLoc rfl)
  change _ = (insertHom J F ((F.map f.op.toLoc).toFunctor.obj A)
    ((F.map f.op.toLoc).toFunctor.obj B)).app (tip Y)
    ((F.map (𝟙 Y).op.toLoc).toFunctor.map ((F.map f.op.toLoc).toFunctor.map m))
  apply congrArg ((insertHom J F ((F.map f.op.toLoc).toFunctor.obj A)
    ((F.map f.op.toLoc).toFunctor.obj B)).app (tip Y))
  change ((e.app A).inv ≫ (F.map (𝟙 Y ≫ f).op.toLoc).toFunctor.map m) ≫ (e.app B).hom =
    (F.map (𝟙 Y).op.toLoc).toFunctor.map ((F.map f.op.toLoc).toFunctor.map m)
  rw [Category.assoc]
  exact (congrArg ((e.app A).inv ≫ ·) (e.hom.naturality m)).trans (Iso.inv_hom_id_assoc _ _)

end First

section Second
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J] {X Y : C}

def embedCover (R : Sieve X) (h : R ∈ J X) : F.DescentData (legsOf R) ⥤ Chart J F X where
  obj D := ⟨R,h,D⟩
  map m := (trim F (show R ⊓ R ≤ R from inf_le_left)).map m
  map_id _ := rfl
  map_comp {A B D} m n := by
    let a : Chart J F X := ⟨R,h,A⟩
    let b : Chart J F X := ⟨R,h,B⟩
    let d : Chart J F X := ⟨R,h,D⟩
    have e : R ≤ R := le_rfl
    apply seeFaithful a d h e e
    exact (seeSeq a b d e e e
      ((trim F (show R ⊓ R ≤ R from inf_le_left)).map m)
      ((trim F (show R ⊓ R ≤ R from inf_le_left)).map n)).symm

theorem embedBijective (R : Sieve X) (h : R ∈ J X) (A B : F.DescentData (legsOf R)) :
    Function.Bijective ((embedCover J F R h).map : (A ⟶ B) → _) :=
  trimBijective J (F := F) (show R ⊓ R ≤ R from inf_le_left) (J.intersection_covering h h) A B

def secondAt (X : C) : F.obj ⟨op X⟩ ⥤ Chart J F X :=
  compareCover F ⊤ ⋙ embedCover J F ⊤ (J.top_mem X)

theorem maximalEquiv (X : C) : (compareCover F (⊤ : Sieve X)).IsEquivalence := by
  letI := isStackBot F
  exact coverEquiv ⊥ F ⊤ (GrothendieckTopology.top_mem _ X)

theorem secondBijective (A B : F.obj ⟨op X⟩) :
    Function.Bijective ((secondAt J F X).map : (A ⟶ B) → _) := by
  letI := maximalEquiv F X
  exact (embedBijective J F ⊤ (J.top_mem X) _ _).comp
    ⟨(compareCover F (⊤ : Sieve X)).map_injective,
      (compareCover F (⊤ : Sieve X)).map_surjective⟩

def secondFullyFaithful (X : C) : (secondAt J F X).FullyFaithful :=
  ((Functor.FullyFaithful.nonempty_iff_map_bijective _).mpr (secondBijective J F)).some

theorem maximalImage (D : Chart J F X) (h : D.sieve = ⊤) :
    ∃ A, Nonempty ((secondAt J F X).obj A ≅ D) := by
  obtain ⟨R,k,d⟩ := D
  change R = ⊤ at h
  subst R
  letI := maximalEquiv F X
  let L := compareCover F (⊤ : Sieve X)
  exact ⟨L.objPreimage d,⟨(embedCover J F ⊤ k).mapIso (L.objObjPreimageIso d)⟩⟩

theorem secondLocal (D : Chart J F X) (f : Y ⟶ X) (h : D.sieve f) :
    ∃ A, Nonempty ((secondAt J F Y).obj A ≅ ((chartSystem J F).map f.op.toLoc).toFunctor.obj D) := by
  apply maximalImage
  apply top_unique
  intro Z p _
  exact D.sieve.downward_closed h p
end Second

section Higher



open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y z : Trail p q} {s t' u' : Trail q r}




variable {a b c : Reduction x y} {d e : Reduction y z}

def weightFive {a b : Reduction x y} {h k : Four a b} : Five h k → ℕ
  | .unit _ => 0
  | .square _ _ _ _ => 1
  | .chain u v => weightFive u + weightFive v
  | .context u v => weightFive u + weightFive v

theorem zeroBoundary {h k : Four a b} (s : Five h k) :
    weightFive s = 0 → h = k := by
  induction s with
  | unit => exact fun _ => rfl
  | square => exact fun h => (Nat.one_ne_zero h).elim
  | chain u v i j =>
    simp only [weightFive,Nat.add_eq_zero_iff]
    exact fun h => (i h.1).trans (j h.2)
  | context u v i j =>
    simp only [weightFive,Nat.add_eq_zero_iff]
    exact fun h => congrArg₂ paste (i h.1) (j h.2)

theorem firstPaste (h : Four a b) (k : Four b c) :
    initialSide (paste h k) = if sizeFour h = 0 then initialSide k else initialSide h := by
  cases h with
  | nil => rfl
  | cons => simp [paste,sizeFour,initialSide]

theorem squareSides (h : Four a b) (k : Four d e) (p : sizeFour h ≠ 0) (q : sizeFour k ≠ 0) :
    initialSide (horizontalFour h k) = 2 ∧ initialSide (reverseFour h k) = 1 := by
  cases h with
  | nil => exact (p rfl).elim
  | cons =>
    cases k with
    | nil => exact (q rfl).elim
    | cons => exact ⟨rfl,rfl⟩

theorem directedSide {h k : Four a b} (s : Five h k) : initialSide k ≤ initialSide h := by
  induction s with
  | unit => exact le_rfl
  | square h k p q =>
    obtain ⟨u,v⟩ := squareSides h k p q
    rw [u,v]
    exact Nat.le_succ _
  | chain _ _ i j => exact j.trans i
  | context u _ i j =>
    rw [firstPaste,firstPaste,fiveSize u]
    split
    · exact j
    · exact i

theorem reverseCriterion (h : Four a b) (k : Four d e) :
    Nonempty (Five (reverseFour h k) (horizontalFour h k)) ↔
      sizeFour h = 0 ∨ sizeFour k = 0 := by
  constructor
  · rintro ⟨s⟩
    by_contra t
    obtain ⟨p,q⟩ := squareSides h k (fun e => t (.inl e)) (fun e => t (.inr e))
    have u := directedSide s
    rw [p,q] at u
    exact Nat.not_succ_le_self _ u
  · intro t
    rw [(fourOrders h k).mpr t]
    exact ⟨.unit _⟩

theorem positiveCost (h : Four a b) (k : Four d e) (p : sizeFour h ≠ 0) (q : sizeFour k ≠ 0)
    (s : Five (horizontalFour h k) (reverseFour h k)) : 0 < weightFive s := by
  apply Nat.pos_of_ne_zero
  intro e
  exact ((fourOrders h k).mp (zeroBoundary s e)).elim p q

variable {h i j k : Four a b} {m n o : Four b c}

theorem chainCost (s : Five h i) (t : Five i j) (u : Five j k) :
    weightFive (.chain (.chain s t) u) = weightFive (.chain s (.chain t u)) :=
  Nat.add_assoc _ _ _

theorem exchangeCost (s : Five h i) (t : Five i j) (u : Five m n) (v : Five n o) :
    weightFive (.context (.chain s t) (.chain u v)) =
      weightFive (.chain (.context s u) (.context t v)) := by
  simp only [weightFive]
  omega

theorem distinctPastes (s : Five h i) (t : Five i j) (u : Five m n) (v : Five n o) :
    Five.context (.chain s t) (.chain u v) ≠ Five.chain (.context s u) (.context t v) := by
  intro e
  cases e
end Higher

section Connect

open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68

variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)

structure Units where
  first : (Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) → Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}
  prestack : ∀ A, (first A).IsPrestack J
  unit₁ : ∀ A, A ⟶ first A
  unit₂ : ∀ A, first A ⟶ @chartSystem C _ J (first A) (prestack A)
  extend₁ : ∀ A (Z : StackObjects J), (Bicategory.precomp Z.val (unit₁ A)).IsEquivalence
  extend₂ : ∀ A (Z : StackObjects J), (Bicategory.precomp Z.val (unit₂ A)).IsEquivalence

def finish (s : Units J) : Stages J where
  first := s.first
  prestack := s.prestack
  assemble A := by
    letI := s.prestack A
    exact complete J (s.first A)
  unit₁ := s.unit₁
  unit₂ := s.unit₂
  extend₁ := s.extend₁
  extend₂ := s.extend₂

def compositeHom (s : Units J) (A : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    (Z : StackObjects J) :=
  @Functor.asEquivalence _ _ _ _ (Bicategory.precomp Z.val (s.unit₁ A ≫ s.unit₂ A))
    (edgePair _ _ (s.extend₁ A Z) (s.extend₂ A Z))

theorem generators (s : Units J) (E : Type w) [Bicategory.{u,u} E] :
    LocalAndEssential (stackGen J (fromStages J (finish J s)) E) ∧
      LocalAndEssential (stackDReverse J (fromStages J (finish J s)) E) :=
  stageGenerators J (finish J s) E

theorem toRaw (W : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext W))
    (s : Units K) : LocalAndEssential (stackToRaw W K (fromStages K (finish K s))) :=
  stageRaw W K (finish K s)
end Connect
end

#print axioms tip
#print axioms firstAt
#print axioms firstOnto
#print axioms firstBijective
#print axioms tipArrow
#print axioms reindex
#print axioms reindexRaw
#print axioms legIso
#print axioms legEval
#print axioms legRoundTrip
#print axioms reindexEval
#print axioms firstKernel
#print axioms prolong
#print axioms prolongRaw
#print axioms prolongSeq
#print axioms prolongSquare
#print axioms reindexUnit
#print axioms embedCover
#print axioms embedBijective
#print axioms secondAt
#print axioms maximalEquiv
#print axioms secondBijective
#print axioms secondFullyFaithful
#print axioms maximalImage
#print axioms secondLocal
#print axioms weightFive
#print axioms zeroBoundary
#print axioms firstPaste
#print axioms squareSides
#print axioms directedSide
#print axioms reverseCriterion
#print axioms positiveCost
#print axioms chainCost
#print axioms exchangeCost
#print axioms distinctPastes
#print axioms Units
#print axioms finish
#print axioms compositeHom
#print axioms generators
#print axioms toRaw
end KUOS.Architecture.DependentOriginationEtaV124
