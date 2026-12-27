import AxisDescent
namespace K14GrammarDescent
open K14AxisDescent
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
variable {C : Type u} [Category.{u} C] {X : C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} {R S : Sieve X}
  {D E : F.DescentData (legsOf R)}


variable {I : Type w} {A : Type v} {O : Type t}

-- Observers can have different domains. No absence-as-zero convention.
def Reads (r : O → I → Option A) (v : I → A) :=
  ∀ o i x, r o i = some x → v i = x

theorem readings (r : O → I → Option A) (cover : ∀ i, ∃ o x, r o i = some x) :
    (∀ o p i x y, r o i = some x → r p i = some y → x = y) ↔
      ∃! v : I → A, Reads r v := by
  constructor
  · intro agree
    choose o x hx using cover
    refine ⟨x,?_,?_⟩
    · intro p i y hy
      exact agree _ _ _ _ _ (hx i) hy
    · intro v hv
      funext i
      exact hv (o i) i (x i) (hx i)
  · rintro ⟨v,h,_⟩ o p i x y hx hy
    exact (h o i x hx).symm.trans (h p i y hy)

variable (J : GrothendieckTopology C) [F.IsPrestack J] (hr : R ∈ J X) (hs : S ∈ J X)
    (encode : I → A → ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f)

def Realizes (r : O → I → Option A) (z : (I → A) × (I → (D ⟶ E))) :=
  Reads r z.1 ∧ ∀ i, Extends (S := S) (D := D) (E := E) (encode i (z.1 i)) (z.2 i)

include hr hs in
theorem liftReadings (r : O → I → Option A) (cover : ∀ i, ∃ o x, r o i = some x)
    (agree : ∀ o p i x y, r o i = some x → r p i = some y → x = y) :
    (∀ v, Reads r v → ∀ i, Compatible (S := S) (D := D) (E := E) (encode i (v i))) ↔
    ∃! z, Realizes (S := S) (D := D) (E := E) encode r z := by
  obtain ⟨v,hv,uniq⟩ := (readings r cover).mp agree
  constructor
  · intro ok
    obtain ⟨g,hg,one⟩ := (family (D := D) (E := E) J hr hs
      (fun i => encode i (v i))).mp (ok v hv)
    refine ⟨(v,g),⟨hv,hg⟩,?_⟩
    rintro ⟨v',g'⟩ ⟨h',k'⟩
    have e : v' = v := uniq v' h'
    subst v'
    exact Prod.ext rfl (one g' k')
  · rintro ⟨⟨v',g⟩,⟨h',k⟩,_⟩ u hu i
    have e : u = v' := (uniq u hu).trans (uniq v' h').symm
    subst u
    intro Y Z f hf p q e hq h
    exact necessary (S := S) (D := D) (E := E) (encode i (v' i)) (g i) (k i)
      f hf p q e hq h

-- Costs keep the observer and criterion indices. No sum or quotient.
def Stable {B : Type*} (cost : B → A → Nat) (feasible : B → Prop) (b : B) :=
  ∀ c, feasible c → (∀ a, cost c a ≤ cost b a) → ∀ a, cost b a ≤ cost c a

theorem localFront {B : Type*} (cost : O → B → A → Nat) (allow : O → B → Prop) (b : B)
    (h : ∀ o, Stable (cost o) (allow o) b) :
    Stable (fun c (p : O × A) => cost p.1 c p.2) (fun c => ∀ o, allow o c) b := by
  intro c hc le p
  exact h p.1 c (hc p.1) (fun a => le (p.1,a)) p.2

theorem frontierLift {B : Type*} (cost : O → B → A → Nat) (allow : O → B → Prop) (b : B)
    (ok : ∀ o, allow o b)
    (liftable : ∀ o c, allow o c → (∀ a, cost o c a ≤ cost o b a) →
      ∃ d, (∀ p, allow p d) ∧ (∀ p a, cost p d a ≤ cost p b a) ∧
        ∀ a, cost o d a = cost o c a)
    (h : Stable (fun c (p : O × A) => cost p.1 c p.2) (fun c => ∀ o, allow o c) b) :
    ∀ o, allow o b ∧ Stable (cost o) (allow o) b := by
  intro o
  refine ⟨ok o,?_⟩
  intro c hc le a
  obtain ⟨d,hd,all,eq⟩ := liftable o c hc le
  exact (h d hd (fun p => all p.1 p.2) (o,a)).trans (eq a).le

#print axioms readings
#print axioms liftReadings
#print axioms localFront
#print axioms frontierLift
end
end K14GrammarDescent
