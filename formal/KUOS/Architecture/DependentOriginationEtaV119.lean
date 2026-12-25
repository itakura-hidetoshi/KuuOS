import KUOS.Architecture.DependentOriginationEtaV118
import Mathlib.CategoryTheory.Sites.LocallyBijective

/-! Slice Hom completion, effective descent off the empty locus and policy histories.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV119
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

section Local
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (P Q : Cᵒᵖ ⥤ Type u)

def pairs : Cᵒᵖ ⥤ Type u where
  obj X := P.obj X × Q.obj X
  map f := TypeCat.ofHom (fun x => (P.map f x.1,Q.map f x.2))
  map_id _ := by ext x <;> simp
  map_comp _ _ := by ext x <;> simp

def pairUnit : pairs P Q ⟶ pairs (J.sheafify P) (J.sheafify Q) where
  app X := TypeCat.ofHom (fun x => ((J.toSheafify P).app X x.1,(J.toSheafify Q).app X x.2))
  naturality X Y f := by
    ext x
    apply Prod.ext
    · exact NatTrans.naturality_apply (J.toSheafify P) f x.1
    · exact NatTrans.naturality_apply (J.toSheafify Q) f x.2

theorem common {X : Cᵒᵖ} (a : (J.sheafify P).obj X) (b : (J.sheafify Q).obj X) :
    Presheaf.imageSieve (J.toSheafify P) a ⊓ Presheaf.imageSieve (J.toSheafify Q) b ∈ J X.unop :=
  J.intersection_covering (Presheaf.imageSieve_mem J (J.toSheafify P) a) (Presheaf.imageSieve_mem J (J.toSheafify Q) b)

theorem pairLocal : J.W (pairUnit J P Q) := by
  rw [J.W_iff_isLocallyBijective]
  constructor
  · constructor
    intro X x y h
    change P.obj X × Q.obj X at x y
    have h₁ : (J.toSheafify P).app X x.1 = (J.toSheafify P).app X y.1 := congrArg Prod.fst h
    have h₂ : (J.toSheafify Q).app X x.2 = (J.toSheafify Q).app X y.2 := congrArg Prod.snd h
    refine J.superset_covering ?_ (J.intersection_covering
      (Presheaf.equalizerSieve_mem J _ _ _ h₁) (Presheaf.equalizerSieve_mem J _ _ _ h₂))
    intro Y f k
    exact Prod.ext k.1 k.2
  · constructor
    intro X x
    change (J.sheafify P).obj (op X) × (J.sheafify Q).obj (op X) at x
    refine J.superset_covering ?_ (common J P Q x.1 x.2)
    rintro Y f ⟨⟨a,ha⟩,⟨b,hb⟩⟩
    exact ⟨(a,b),Prod.ext ha hb⟩

theorem localEquality {X : Cᵒᵖ} (a b : P.obj X) :
    (J.toSheafify P).app X a = (J.toSheafify P).app X b ↔
    Presheaf.equalizerSieve (F := P) a b ∈ J X.unop := by
  refine ⟨Presheaf.equalizerSieve_mem J (J.toSheafify P) a b, fun h => ?_⟩
  apply (((isSheaf_iff_isSheaf_of_type _ _).mp (J.sheafify_isSheaf P)).isSeparated _ h).ext
  intro Y f k
  change P.map f.op a = P.map f.op b at k
  rw [← NatTrans.naturality_apply, ← NatTrans.naturality_apply, k]

theorem localExt {X : Cᵒᵖ} {a b : (J.sheafify P).obj X} {S : Sieve X.unop} (h : S ∈ J X.unop)
    (e : ∀ (Y : C) (f : Y ⟶ X.unop), S f → (J.sheafify P).map f.op a = (J.sheafify P).map f.op b) :
    a = b :=
  (((isSheaf_iff_isSheaf_of_type _ _).mp (J.sheafify_isSheaf P)).isSeparated _ h).ext e

def extendPair {R : Cᵒᵖ ⥤ Type u} (g : pairs P Q ⟶ R) :
    pairs (J.sheafify P) (J.sheafify Q) ⟶ J.sheafify R :=
  ((pairLocal J P Q _ (J.sheafify_isSheaf R)).2 (g ≫ J.toSheafify R)).choose

theorem pairEquation {R : Cᵒᵖ ⥤ Type u} (g : pairs P Q ⟶ R) :
    pairUnit J P Q ≫ extendPair J P Q g = g ≫ J.toSheafify R :=
  ((pairLocal J P Q _ (J.sheafify_isSheaf R)).2 (g ≫ J.toSheafify R)).choose_spec

theorem pairUnique {R : Cᵒᵖ ⥤ Type u} (g : pairs P Q ⟶ R)
    (b : pairs (J.sheafify P) (J.sheafify Q) ⟶ J.sheafify R)
    (h : pairUnit J P Q ≫ b = g ≫ J.toSheafify R) :
    b = extendPair J P Q g :=
  (pairLocal J P Q _ (J.sheafify_isSheaf R)).1 (h.trans (pairEquation J P Q g).symm)
end Local

section Fibres
open Pseudofunctor.LocallyDiscreteOpToCat
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {S : C}
  (A B D E : F.obj ⟨op S⟩)

abbrev sections := (J.over S).sheafify (F.presheafHom A B)
abbrev insertHom := (J.over S).toSheafify (F.presheafHom A B)

theorem homSheaf : Presheaf.IsSheaf (J.over S) (sections J F A B) :=
  (J.over S).sheafify_isSheaf _

theorem homUniversal {G : (Over S)ᵒᵖ ⥤ Type u} (h : Presheaf.IsSheaf (J.over S) G)
    (f : F.presheafHom A B ⟶ G) :
    ∃! g : sections J F A B ⟶ G, insertHom J F A B ≫ g = f :=
  ⟨(J.over S).sheafifyLift f h, (J.over S).toSheafify_sheafifyLift f h,
    fun g e => (J.over S).sheafifyLift_unique f h g e⟩

def rawSeq : pairs (F.presheafHom A B) (F.presheafHom B D) ⟶ F.presheafHom A D where
  app _ := TypeCat.ofHom (fun x => x.1 ≫ x.2)
  naturality X Y f := by
    ext x
    change pullHom x.1 f.unop.left Y.unop.hom Y.unop.hom ≫
      pullHom x.2 f.unop.left Y.unop.hom Y.unop.hom =
      pullHom (x.1 ≫ x.2) f.unop.left Y.unop.hom Y.unop.hom
    simp [pullHom, ← reassoc_of% Cat.Hom₂.comp_app]

def seq (X : (Over S)ᵒᵖ) (a : (sections J F A B).obj X) (b : (sections J F B D).obj X) :
    (sections J F A D).obj X :=
  (extendPair (J.over S) _ _ (rawSeq F A B D)).app X (a,b)

theorem seqInsert (X : (Over S)ᵒᵖ) (a : (F.presheafHom A B).obj X) (b : (F.presheafHom B D).obj X) :
    seq J F A B D X ((insertHom J F A B).app X a) ((insertHom J F B D).app X b) =
      (insertHom J F A D).app X (a ≫ b) :=
  by
    let x : (pairs (F.presheafHom A B) (F.presheafHom B D)).obj X := (a,b)
    have h := congrArg (fun t => t.app X) (pairEquation (J.over S) _ _ (rawSeq F A B D))
    exact ConcreteCategory.congr_hom h x

theorem seqMap {X Y : (Over S)ᵒᵖ} (p : X ⟶ Y)
    (a : (sections J F A B).obj X) (b : (sections J F B D).obj X) :
    (sections J F A D).map p (seq J F A B D X a b) =
      seq J F A B D Y ((sections J F A B).map p a) ((sections J F B D).map p b) :=
  by
    let x : (pairs (sections J F A B) (sections J F B D)).obj X := (a,b)
    exact (NatTrans.naturality_apply (extendPair (J.over S) _ _ (rawSeq F A B D)) p x).symm

theorem seqAssoc (X : (Over S)ᵒᵖ) (a : (sections J F A B).obj X)
    (b : (sections J F B D).obj X) (c : (sections J F D E).obj X) :
    seq J F A D E X (seq J F A B D X a b) c =
      seq J F A B E X a (seq J F B D E X b c) := by
  apply localExt (J.over S) (F.presheafHom A E) ((J.over S).intersection_covering
    (common (J.over S) (F.presheafHom A B) (F.presheafHom B D) a b)
    (Presheaf.imageSieve_mem (J.over S) (insertHom J F D E) c))
  rintro Y p ⟨⟨⟨x,hx⟩,⟨y,hy⟩⟩,⟨z,hz⟩⟩
  rw [seqMap, seqMap, seqMap, seqMap]
  erw [← hx,← hy,← hz,seqInsert,seqInsert,seqInsert,seqInsert,Category.assoc]

def sectionId (X : (Over S)ᵒᵖ) : (sections J F A A).obj X :=
  (insertHom J F A A).app X (𝟙 ((F.map X.unop.hom.op.toLoc).toFunctor.obj A))

theorem idMap {X Y : (Over S)ᵒᵖ} (p : X ⟶ Y) :
    (sections J F A A).map p (sectionId J F A X) = sectionId J F A Y := by
  unfold sectionId
  rw [← NatTrans.naturality_apply]
  congr 1
  change pullHom (𝟙 ((F.map X.unop.hom.op.toLoc).toFunctor.obj A)) p.unop.left
    Y.unop.hom Y.unop.hom = _
  simp [pullHom, ← Cat.Hom₂.comp_app]

theorem seqLeft (X : (Over S)ᵒᵖ) (a : (sections J F A B).obj X) :
    seq J F A A B X (sectionId J F A X) a = a := by
  apply localExt (J.over S) (F.presheafHom A B)
    (Presheaf.imageSieve_mem (J.over S) (insertHom J F A B) a)
  rintro Y p ⟨x,hx⟩
  rw [seqMap,idMap]
  erw [← hx]
  unfold sectionId
  rw [seqInsert,Category.id_comp]

theorem seqRight (X : (Over S)ᵒᵖ) (a : (sections J F A B).obj X) :
    seq J F A B B X a (sectionId J F B X) = a := by
  apply localExt (J.over S) (F.presheafHom A B)
    (Presheaf.imageSieve_mem (J.over S) (insertHom J F A B) a)
  rintro Y p ⟨x,hx⟩
  rw [seqMap,idMap]
  erw [← hx]
  unfold sectionId
  rw [seqInsert,Category.comp_id]

abbrev sectionCategory (X : (Over S)ᵒᵖ) : Category.{u} (F.obj ⟨op S⟩) where
  Hom A B := (sections J F A B).obj X
  id A := sectionId J F A X
  comp {A B D} := seq J F A B D X
  id_comp {A B} := seqLeft J F A B X
  comp_id {A B} := seqRight J F A B X
  assoc {A B D E} := seqAssoc J F A B D E X

theorem already [F.IsPrestack J] : IsIso (insertHom J F A B) :=
  (J.over S).isIso_toSheafify (Pseudofunctor.IsPrestack.isSheaf J A B)
end Fibres

section Descent
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})

theorem deadBelow {x y : C} (h : (⊥ : Sieve x) ∈ J x) (f : y ⟶ x) :
    (⊥ : Sieve y) ∈ J y := by
  simpa only [Sieve.pullback_bot] using J.pullback_stable f h

theorem deadObj {x : C} (h : (⊥ : Sieve x) ∈ J x) :
    Subsingleton ((reflectSystem J F).obj ⟨op x⟩) := by
  constructor
  intro a b
  funext i
  exact (i.down h).elim

theorem deadHom {x : C} (h : (⊥ : Sieve x) ∈ J x)
    (a b : (reflectSystem J F).obj ⟨op x⟩) : Subsingleton (a ⟶ b) := by
  constructor
  intro m n
  funext i
  exact (i.down h).elim

theorem deadDescent {x : C} (h : (⊥ : Sieve x) ∈ J x) (S : Sieve x) :
    Subsingleton ((reflectSystem J F).DescentData (fun i : S.arrows.category => i.obj.hom)) := by
  constructor
  rintro ⟨a,f,_,_,_⟩ ⟨b,g,_,_,_⟩
  have e : a = b := funext fun i => (deadObj J F (deadBelow J h i.obj.hom)).elim _ _
  subst b
  have k : f = g := by
    funext y q i j p r u v
    exact (deadHom J F (deadBelow J h q) _ _).elim _ _
  subst g
  rfl

theorem deadComparison {x : C} (h : (⊥ : Sieve x) ∈ J x) (S : Sieve x) :
    (compareCover (reflectSystem J F) S).IsEquivalence := by
  apply (KUOS.Architecture.DependentOriginationEtaV115.comparisonIff _).mpr
  constructor
  · constructor
    intro D
    let a : (reflectSystem J F).obj ⟨op x⟩ := fun i => (i.down h).elim
    exact ⟨a,⟨eqToIso ((deadDescent J F h S).elim _ D)⟩⟩
  · intro a b m
    refine ⟨eqToHom ((deadObj J F h).elim a b), ?_, fun _ _ => (deadHom J F h a b).elim _ _⟩
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    exact (deadHom J F (deadBelow J h i.obj.hom) _ _).elim _ _

def LiveTest : Prop :=
  ∀ (x : C), (⊥ : Sieve x) ∉ J x → ∀ S : Sieve x, S ∈ J x → S ≠ ⊤ →
    (compareCover (reflectSystem J F) S).IsEquivalence

theorem liveCriterion : (reflectSystem J F).IsStack J ↔ LiveTest J F := by
  constructor
  · intro h x _ S k _
    exact (Pseudofunctor.isStackFor_iff _ _).mp ((reflectSystem J F).isStackFor' S k)
  · intro h
    apply (KUOS.Architecture.DependentOriginationEtaV114.reflectionIff J F).mpr
    intro x S k n _
    apply (Pseudofunctor.isStackFor_iff _ _).mpr
    by_cases e : (⊥ : Sieve x) ∈ J x
    · exact deadComparison J F e S
    · exact h x e S k n

def repair (h : LiveTest J F) : StackObjects J :=
  ⟨reflectSystem J F,(liveCriterion J F).mpr h⟩

def repairHom (h : LiveTest J F) (Z : StackObjects J) :
    ((repair J F h).val ⟶ Z.val) ≌ (F ⟶ Z.val) :=
  stackHomEquivalence J F Z.val Z.property

def liveArrows (h : ∀ A, LiveTest J A) : Arrows J where
  out A := repair J A (h A)
  edge A := diagonal J A
  test A Z := universal J A Z.val Z.property

def EmptyOrMax : Prop :=
  ∀ (x : C) (S : Sieve x), S ∈ J x → (⊥ : Sieve x) ∈ J x ∨ S = ⊤

def mixedArrows (h : EmptyOrMax J) : Arrows J :=
  liveArrows J fun _ x k S s n => ((h x S s).elim k n).elim

theorem mixedUniversal (h : EmptyOrMax J) (E : Type w) [Bicategory.{u,u} E] :
    LocalAndEssential (stackGen J (mixedArrows J h) E) :=
  stackCriterionD _ _ _

def chaotic (C : Type u) [Category.{u} C] : Arrows (⊤ : GrothendieckTopology C) :=
  mixedArrows _ (fun _ _ _ => Or.inl trivial)

open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
theorem allCovers (W : MorphismProperty C) :
    LocalAndEssential (stackToRaw W ⊤ (chaotic _)) :=
  stackToRawCriterion _ _ _
end Descent

section Histories
open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV117
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V W : Port.{u,w,v,t,l} step g} {p q r s : U ⟶ V}

inductive Trail : (U ⟶ V) → (U ⟶ V) → Type (max u w v t l) where
  | nil (p : U ⟶ V) : Trail p p
  | cons {p q r : U ⟶ V} (a : Certificate p q) (z : Trail q r) : Trail p r

def singleStep (a : Certificate p q) : Trail p q := .cons a (.nil _)

def bill {p q : U ⟶ V} : Trail p q → List ℕ
  | .nil _ => []
  | .cons a z => a.extra :: bill z

def total {p q : U ⟶ V} : Trail p q → Certificate p q
  | .nil p => allowance p 0
  | .cons a z => seqCert a (total z)

theorem totalCost (h : Trail p q) : (total h).extra = (bill h).sum := by
  induction h with
  | nil => rfl
  | cons a z ih => exact congrArg (a.extra + ·) ih

def follow {p q : U ⟶ V} : Trail p q → Trail q r → Trail p r
  | .nil _, y => y
  | .cons a z, y => .cons a (follow z y)

theorem followBill (x : Trail p q) (y : Trail q r) :
    bill (follow x y) = bill x ++ bill y := by
  induction x with
  | nil => rfl
  | cons a z ih => exact congrArg (List.cons a.extra) (ih y)

theorem followAssoc (x : Trail p q) (y : Trail q r) (z : Trail r s) :
    follow (follow x y) z = follow x (follow y z) := by
  induction x with
  | nil => rfl
  | cons a w ih => exact congrArg (Trail.cons a) (ih y)

theorem followNil (x : Trail p q) : follow x (.nil q) = x := by
  induction x with
  | nil => rfl
  | cons a z ih => exact congrArg (Trail.cons a) ih

theorem followTotal (x : Trail p q) (y : Trail q r) :
    total (follow x y) = seqCert (total x) (total y) := by
  apply certExt
  change _ = (total x).extra + (total y).extra
  rw [totalCost,followBill,List.sum_append,totalCost,totalCost]

def postTrail (b : V ⟶ W) {p q : U ⟶ V} : Trail p q → Trail (p ≫ b) (q ≫ b)
  | .nil _ => .nil _
  | .cons a z => .cons (pasteCert a (allowance b 0)) (postTrail b z)

def preTrail (a : U ⟶ V) {b c : V ⟶ W} : Trail b c → Trail (a ≫ b) (a ≫ c)
  | .nil _ => .nil _
  | .cons e z => .cons (pasteCert (allowance a 0) e) (preTrail a z)

theorem postBill (b : V ⟶ W) (x : Trail p q) : bill (postTrail b x) = bill x := by
  induction x with
  | nil => rfl
  | cons a z ih => exact congrArg (List.cons a.extra) ih

theorem preBill (a : U ⟶ V) {b c : V ⟶ W} (x : Trail b c) :
    bill (preTrail a x) = bill x := by
  induction x with
  | nil => rfl
  | cons e z ih =>
    change (0 + e.extra) :: bill (preTrail a z) = e.extra :: bill z
    rw [Nat.zero_add,ih]

def firstLeft {b c : V ⟶ W} (x : Trail p q) (y : Trail b c) : Trail (p ≫ b) (q ≫ c) :=
  follow (postTrail b x) (preTrail q y)

def firstRight {b c : V ⟶ W} (x : Trail p q) (y : Trail b c) : Trail (p ≫ b) (q ≫ c) :=
  follow (preTrail p y) (postTrail c x)

theorem sameEvaluation {b c : V ⟶ W} (x : Trail p q) (y : Trail b c) :
    total (firstLeft x y) = total (firstRight x y) := by
  apply certExt
  unfold firstLeft firstRight
  rw [totalCost,totalCost,followBill,followBill,postBill,preBill,postBill,preBill,
    List.sum_append,List.sum_append,Nat.add_comm]

inductive Contraction : Trail p q → Trail p q → Type (max u w v t l) where
  | refl (x : Trail p q) : Contraction x x
  | collapse (x : Trail p q) (h : 1 ≤ (bill x).length) :
      Contraction x (singleStep (total x))
  | trans {x y z : Trail p q} : Contraction x y → Contraction y z → Contraction x z

theorem contractionSound {x y : Trail p q} (a : Contraction x y) :
    total x = total y ∧ (bill y).length ≤ (bill x).length := by
  induction a with
  | refl => exact ⟨rfl,le_rfl⟩
  | collapse x h => exact ⟨certExt rfl,h⟩
  | trans _ _ i j => exact ⟨i.1.trans j.1,le_trans j.2 i.2⟩

def readA := singleStep oneExtra
def readB := singleStep (seqCert oneExtra (allowance oneRead 1))

theorem distinctOrders :
    firstLeft readA readB ≠ firstRight readA readB ∧
    total (firstLeft readA readB) = total (firstRight readA readB) := by
  refine ⟨fun h => ?_,sameEvaluation _ _⟩
  have e : [1,2] = ([2,1] : List ℕ) := congrArg bill h
  contradiction

theorem strictContraction :
    Nonempty (Contraction (firstLeft readA readB) (singleStep (total (firstLeft readA readB)))) ∧
    ¬ Nonempty (Contraction (singleStep (total (firstLeft readA readB))) (firstLeft readA readB)) := by
  refine ⟨⟨.collapse _ (by change 1 ≤ 2; decide)⟩,?_⟩
  rintro ⟨a⟩
  exact (show ¬ (2 ≤ (1 : ℕ)) by decide) (contractionSound a).2
end Histories
end
#print axioms pairs
#print axioms pairUnit
#print axioms common
#print axioms pairLocal
#print axioms localEquality
#print axioms localExt
#print axioms extendPair
#print axioms pairEquation
#print axioms pairUnique
#print axioms sections
#print axioms insertHom
#print axioms homSheaf
#print axioms homUniversal
#print axioms rawSeq
#print axioms seq
#print axioms seqInsert
#print axioms seqMap
#print axioms seqAssoc
#print axioms sectionId
#print axioms idMap
#print axioms seqLeft
#print axioms seqRight
#print axioms sectionCategory
#print axioms already
#print axioms deadBelow
#print axioms deadObj
#print axioms deadHom
#print axioms deadDescent
#print axioms deadComparison
#print axioms LiveTest
#print axioms liveCriterion
#print axioms repair
#print axioms repairHom
#print axioms liveArrows
#print axioms EmptyOrMax
#print axioms mixedArrows
#print axioms mixedUniversal
#print axioms chaotic
#print axioms allCovers
#print axioms singleStep
#print axioms bill
#print axioms total
#print axioms totalCost
#print axioms follow
#print axioms followBill
#print axioms followAssoc
#print axioms followNil
#print axioms followTotal
#print axioms postTrail
#print axioms preTrail
#print axioms postBill
#print axioms preBill
#print axioms firstLeft
#print axioms firstRight
#print axioms sameEvaluation
#print axioms contractionSound
#print axioms readA
#print axioms readB
#print axioms distinctOrders
#print axioms strictContraction
end KUOS.Architecture.DependentOriginationEtaV119
