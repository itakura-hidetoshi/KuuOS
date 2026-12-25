import KUOS.Architecture.DependentOriginationEtaV121

/-! Descent of chart morphisms and witnessed interchange.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV122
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

section Glue
variable {C : Type u} [Category.{u} C] {X Y Z W : C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} {R S : Sieve X}
  (D E : F.DescentData (legsOf R))

def ix (q : Y ⟶ X) (h : R q) : R.arrows.category := ⟨Over.mk q,h⟩

def Point (q : Y ⟶ X) (h : R q) := D.obj (ix q h) ⟶ E.obj (ix q h)

def Part (f : Y ⟶ X) := shifted (along f) D ⟶ shifted (along f) E

def readAt {f : Y ⟶ X} (m : Part D E f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (h : R q) (e : p ≫ f = q) : Point D E q h := by
  subst q
  exact m.hom (ix (R := shiftSieve (along f) R) p h)

theorem readHeq {f : Y ⟶ X} (m : Part D E f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (h : R q) (e : p ≫ f = q) :
    HEq (readAt D E m p q h e) (m.hom (ix (R := shiftSieve (along f) R) p (e.symm ▸ h : R (p ≫ f)))) := by
  subst q
  rfl

theorem readGlobal (m : D ⟶ E) (f : Y ⟶ X) (p : Z ⟶ Y) (q : Z ⟶ X)
    (h : R q) (e : p ≫ f = q) :
    readAt D E (shiftedMap (along f) (D := D) (E := E) m) p q h e = m.hom (ix q h) := by
  subst q
  rfl

def Link (f : Y ⟶ X) (hf : R f) (q : Z ⟶ X) (hq : R q)
    (p : Z ⟶ Y) (hp : p ≫ f = q) (a : Point D E f hf) (b : Point D E q hq) : Prop :=
  (F.map p.op.toLoc).toFunctor.map a ≫
    E.hom q (i₁ := ix f hf) (i₂ := ix q hq) p (𝟙 _) hp (Category.id_comp _) =
  D.hom q (i₁ := ix f hf) (i₂ := ix q hq) p (𝟙 _) hp (Category.id_comp _) ≫
    (F.map (𝟙 Z).op.toLoc).toFunctor.map b

theorem localLink (f : Y ⟶ X) (m : Part D E f) (p : Z ⟶ Y)
    (r : Y ⟶ X) (hr : R r) (er : 𝟙 Y ≫ f = r) (q : Z ⟶ X) (hq : R q)
    (eq : p ≫ f = q) (k : p ≫ r = q) :
    Link D E r hr q hq p k (readAt D E m (𝟙 _) r hr er) (readAt D E m p q hq eq) := by
  subst r q
  exact m.comm p (i₁ := ix (R := shiftSieve (along f) R) (𝟙 _) hr)
    (i₂ := ix (R := shiftSieve (along f) R) p hq) p (𝟙 _) (Category.comp_id _) (Category.id_comp _)

structure Matching (S : Sieve X) where
  part : ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f
  agree : ∀ {Y Z : C} (f : Y ⟶ X) (hf : S f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (k : p ≫ f = q) (hq : S q) (h : R q),
    readAt D E (part f hf) p q h k = readAt D E (part q hq) (𝟙 _) q h (Category.id_comp _)

variable {D E} (m : Matching D E S)
def diagonal (f : Y ⟶ X) (hf : (R ⊓ S) f) : Point D E f hf.1 :=
  readAt D E (m.part f hf.2) (𝟙 _) f hf.1 (Category.id_comp _)

theorem overlap (f : Y ⟶ X) (hf : S f) (g : Z ⟶ X) (hg : S g)
    (p : W ⟶ Y) (r : W ⟶ Z) (q : W ⟶ X) (a : p ≫ f = q) (b : r ≫ g = q) (h : R q) :
    readAt D E (m.part f hf) p q h a = readAt D E (m.part g hg) r q h b := by
  have hs : S q := a ▸ S.downward_closed hf p
  exact (m.agree f hf p q a hs h).trans (m.agree g hg r q b hs h).symm

theorem diagonalLink (f : Y ⟶ X) (hf : (R ⊓ S) f) (p : Z ⟶ Y)
    (q : Z ⟶ X) (hq : (R ⊓ S) q) (k : p ≫ f = q) :
    Link D E f hf.1 q hq.1 p k (diagonal m f hf) (diagonal m q hq) := by
  have z := localLink D E f (m.part f hf.2) p f hf.1 (Category.id_comp _) q hq.1 k k
  rw [m.agree f hf.2 p q k hq.2 hq.1] at z
  exact z

def collect (m : Matching D E S) :
    cut F (show R ⊓ S ≤ R from inf_le_left) D ⟶ cut F (show R ⊓ S ≤ R from inf_le_left) E where
  hom i := diagonal m i.obj.hom i.property
  comm Y q i j p r h k := by
    have hq : (R ⊓ S) q := h ▸ (R ⊓ S).downward_closed i.property p
    let a := ix i.obj.hom (R := R) i.property.1
    let b := ix j.obj.hom (R := R) j.property.1
    let c := ix q (R := R) hq.1
    have u := diagonalLink m i.obj.hom i.property p q hq h
    have v := diagonalLink m j.obj.hom j.property r q hq k
    unfold Link at u v
    change (F.map p.op.toLoc).toFunctor.map (diagonal m i.obj.hom i.property) ≫
      E.hom q (i₁ := a) (i₂ := b) p r h k =
      D.hom q (i₁ := a) (i₂ := b) p r h k ≫ (F.map r.op.toLoc).toFunctor.map (diagonal m j.obj.hom j.property)
    apply (cancel_mono (E.iso q (i₁ := b) (i₂ := c) r (𝟙 _) k (Category.id_comp _)).hom).mp
    change (_ ≫ _) ≫ E.hom q (i₁ := b) (i₂ := c) r (𝟙 _) k (Category.id_comp _) = (_ ≫ _) ≫ _
    rw [Category.assoc,E.hom_comp,Category.assoc,v,← Category.assoc,D.hom_comp]
    exact u

variable (J : GrothendieckTopology C) [F.IsPrestack J] (hr : R ∈ J X) (hs : S ∈ J X)
include hr hs in
theorem glueParts : ∃! t : D ⟶ E, ∀ {Y : C} (f : Y ⟶ X) (hf : S f),
    shiftedMap (along f) (D := D) (E := E) t = m.part f hf := by
  have ht := J.intersection_covering hr hs
  let b : R ⊓ S ≤ R := inf_le_left
  obtain ⟨t,e⟩ := (trimBijective J (F := F) b ht D E).2 (collect m)
  refine ⟨t,?_,?_⟩
  · intro Y f hf
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    let q := i.obj.hom ≫ f
    have hq : (R ⊓ S) q := ⟨i.property,S.downward_closed hf _⟩
    have v := congrArg (fun z => z.hom (ix q hq)) e
    exact v.trans (m.agree f hf i.obj.hom q rfl hq.2 hq.1).symm
  · intro z hz
    apply (trimBijective J (F := F) b ht D E).1
    rw [e]
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    change z.hom (ix i.obj.hom (R := R) i.property.1) = diagonal m i.obj.hom i.property
    rw [← readGlobal D E z i.obj.hom (𝟙 _) i.obj.hom i.property.1 (Category.id_comp _),hz i.obj.hom i.property.2]
    rfl
end Glue

section Fourth

open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y z : Trail p q} {s t' u' : Trail q r}


theorem stepsJoin (a : Reduction x y) (b : Reduction y z) :
    countSteps (joinRed a b) = countSteps a + countSteps b := by
  induction a with
  | stop => simp [countSteps,joinRed]
  | next a c ih => simp only [joinRed,countSteps,ih]; omega

theorem stepsBefore (a : Reduction s t') (x : Trail p q) :
    countSteps (beforeRed x a) = countSteps a := by
  induction a with
  | stop => rfl
  | next a c ih => exact congrArg Nat.succ ih

theorem stepsAfter (a : Reduction x y) (s : Trail q r) :
    countSteps (afterRed s a) = countSteps a := by
  induction a with
  | stop => rfl
  | next a c ih => exact congrArg Nat.succ ih

inductive Switch : {p q : U ⟶ V} → {x y : Trail p q} → Reduction x y → Reduction x y → Type (max u w v t l) where
  | cross {p q r : U ⟶ V} {x y : Trail p q} {s t' : Trail q r}
      (a : Reduction x y) (b : Reduction s t') (ha : countSteps a ≠ 0) (hb : countSteps b ≠ 0) :
      Switch (horizontal a b) (oppositeOrder a b)
  | left {p q : U ⟶ V} {x y z : Trail p q} (a : Reduction x y) {b c : Reduction y z}
      (e : Switch b c) : Switch (joinRed a b) (joinRed a c)
  | right {p q : U ⟶ V} {x y z : Trail p q} {a b : Reduction x y} (e : Switch a b)
      (c : Reduction y z) : Switch (joinRed a c) (joinRed b c)

theorem switchSteps {a b : Reduction x y} (e : Switch a b) : countSteps a = countSteps b := by
  induction e with
  | cross a b _ _ => simp only [horizontal,oppositeOrder,stepsJoin,stepsBefore,stepsAfter,Nat.add_comm]
  | left a e ih => rw [stepsJoin,stepsJoin,ih]
  | right e c ih => rw [stepsJoin,stepsJoin,ih]

inductive Four : Reduction x y → Reduction x y → Type (max u w v t l) where
  | nil (a : Reduction x y) : Four a a
  | cons {a b c : Reduction x y} (e : Switch a b) (d : Four b c) : Four a c

variable {a b c d : Reduction x y}
def paste {a b : Reduction x y} : Four a b → Four b c → Four a c
  | .nil _, e => e
  | .cons s f, e => .cons s (paste f e)

theorem pasteUnit (e : Four a b) : paste e (.nil b) = e := by
  induction e with
  | nil => rfl
  | cons s f ih => exact congrArg (Four.cons s) ih

theorem pasteAssoc (e : Four a b) (f : Four b c) (h : Four c d) :
    paste (paste e f) h = paste e (paste f h) := by
  induction e with
  | nil => rfl
  | cons s g ih => exact congrArg (Four.cons s) (ih f)

scoped instance fourthCategory (x y : Trail p q) : Category (Reduction x y) where
  Hom := Four
  id := Four.nil
  comp := paste
  id_comp _ := rfl
  comp_id := pasteUnit
  assoc := pasteAssoc

theorem fourSteps (e : Four a b) : countSteps a = countSteps b := by
  induction e with
  | nil => rfl
  | cons s f ih => exact (switchSteps s).trans ih

def crossing (a : Reduction x y) (b : Reduction s t') :
    Four (horizontal a b) (oppositeOrder a b) := by
  by_cases h : countSteps a = 0 ∨ countSteps b = 0
  · rw [(ordersEqual a b).mpr h]
    exact .nil _
  · exact .cons (.cross a b (fun k => h (.inl k)) (fun k => h (.inr k))) (.nil _)

def interchange (a : Reduction x y) (b : Reduction y z) (c : Reduction s t') (d : Reduction t' u') :
    Four (horizontal (joinRed a b) (joinRed c d)) (joinRed (horizontal a c) (horizontal b d)) := by
  by_cases h : countSteps b = 0 ∨ countSteps c = 0
  · rw [exchangeWhen a b c d h]
    exact .nil _
  · unfold horizontal
    rw [afterJoin,beforeJoin,joinAssoc,← joinAssoc (afterRed s b),
      joinAssoc (afterRed s a),← joinAssoc (beforeRed y c)]
    exact .cons (.left _ (.right (.cross b c (fun k => h (.inl k)) (fun k => h (.inr k))) _)) (.nil _)

end Fourth
end

#print axioms ix
#print axioms Point
#print axioms Part
#print axioms readAt
#print axioms readHeq
#print axioms readGlobal
#print axioms Link
#print axioms localLink
#print axioms Matching
#print axioms diagonal
#print axioms overlap
#print axioms diagonalLink
#print axioms collect
#print axioms glueParts
#print axioms stepsJoin
#print axioms stepsBefore
#print axioms stepsAfter
#print axioms Switch
#print axioms switchSteps
#print axioms Four
#print axioms paste
#print axioms pasteUnit
#print axioms pasteAssoc
#print axioms fourthCategory
#print axioms fourSteps
#print axioms crossing
#print axioms interchange
end KUOS.Architecture.DependentOriginationEtaV122
