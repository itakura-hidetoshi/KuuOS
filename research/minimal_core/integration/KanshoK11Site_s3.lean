import K10Site
open CategoryTheory Opposite R85CE R85CFSite KanshoK4 K6Site K7Site K9Site K8Site
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical (Polygon)
open KUOS.Architecture.DependentOriginationEtaV124 (firstAt firstKernel)
open KUOS.Architecture.DependentOriginationEtaV125 (firstFixed)
open KUOS.Architecture.DependentOriginationEtaV126 (stackification localAgreement observedKernel observe)
namespace K11Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 96000000
set_option maxRecDepth 32768
set_option backward.isDefEq.respectTransparency false

section Fields
variable {X I : Type} (D : X → X → Prop) (U : I → Region X) (P : I → Prop)
variable (W : Coord D → Type)

theorem glueIff (site : Sieve.ofArrows _ (arrow U P) ∈ topology D (Set.univ : Set X))
    (data : ∀ i q, localAt D U P i q → W q) :
    (∃! f : ∀ q, W q, ∀ i q (a : localAt D U P i q), f q = data i q a) ↔
      ∀ i j q (a : localAt D U P i q) (b : localAt D U P j q), data i q a = data j q b := by
  constructor
  · rintro ⟨f,h,_⟩ i j q a b
    exact (h i q a).symm.trans (h j q b)
  · intro agree
    have all : ∀ q : Coord D, ∃ i, localAt D U P i q := by
      intro q
      exact (siteIff D U P).mp site q.val.1 q.val.2 q.property
    let pick := fun q => Classical.choose (all q)
    have hit : ∀ q, localAt D U P (pick q) q := fun q => Classical.choose_spec (all q)
    refine ⟨fun q => data (pick q) q (hit q),?_,?_⟩
    · intro i q a
      exact agree (pick q) i q (hit q) a
    · intro f h
      funext q
      exact h (pick q) q (hit q)

theorem detectCover (sep : ∀ q, ∃ a b : W q, a ≠ b)
    (unique : ∀ f g : (∀ q, W q),
      (∀ i q, localAt D U P i q → f q = g q) → f = g) :
    Sieve.ofArrows _ (arrow U P) ∈ topology D (Set.univ : Set X) := by
  classical
  apply (fieldsIff D U P).mp
  intro f g h
  have two : ∀ q, ∃ a b : W q, a ≠ b := sep
  let a := fun q => Classical.choose (two q)
  have ex : ∀ q, ∃ b : W q, a q ≠ b := fun q => Classical.choose_spec (two q)
  let b := fun q => Classical.choose (ex q)
  have ne : ∀ q, a q ≠ b q := fun q => Classical.choose_spec (ex q)
  have eq := unique (fun q => if f q then a q else b q)
    (fun q => if g q then a q else b q) (by
      intro i q k
      by_cases yes : f q
      · simp [yes, (h i q k).mp yes]
      · have no : ¬ g q := fun z => yes ((h i q k).mpr z)
        simp [yes,no])
  funext q
  apply propext
  have e := congrFun eq q
  by_cases l : f q <;> by_cases r : g q <;> simp [l,r,ne q,Ne.symm (ne q)] at e ⊢
end Fields

variable (s : KanshoK3.Env) (r : Polygon)
theorem typedDescent (B : Set (Paths s r)) (W : Paths s r × Paths s r → Type) :
    Presieve.IsSheaf ((generatedJ s r).over B) (raw (demand s r) B W) :=
  actualDescent _ _ (rawCoordinates _ _ _)

theorem concreteStack :
    ((stackification (generatedJ s r)).obj (K10Site.system (demand s r))).val.IsStack
      (generatedJ s r) :=
  repairedStack s r _

theorem concreteBarrier (x : Paths s r) :
    ∃ (a b : (K10Site.system (demand s r)).obj ⟨op (Set.univ : Set (Paths s r))⟩)
      (f : a ⟶ b), ¬ IsIso ((observe (generatedJ s r) (K10Site.system (demand s r))
        (Set.univ : Set (Paths s r))).map f) := by
  obtain ⟨f,h⟩ := K10Site.strictExtension s r x
  exact ⟨_,_,f,K10Site.preserve s r _ f h⟩

variable (A : Pseudofunctor (LocallyDiscrete (Set (Paths s r))ᵒᵖ) Cat.{0,0})
variable {a b : A.obj ⟨op (Set.univ : Set (Paths s r))⟩}
variable {T : Type} (code : T → (a ⟶ b))

theorem observedIff :
    Function.Injective (fun i => (observe (generatedJ s r) A (Set.univ : Set (Paths s r))).map (code i)) ↔
    ∀ i j, localAgreement (generatedJ s r) A (Set.univ : Set (Paths s r)) (code i) (code j) → i = j := by
  constructor
  · intro inj i j h
    exact inj ((observedKernel (generatedJ s r) A (Set.univ : Set (Paths s r)) _ _).mpr h)
  · intro sep i j h
    exact sep i j ((observedKernel (generatedJ s r) A (Set.univ : Set (Paths s r)) _ _).mp h)

theorem retain (charts : Charted s r A) (inj : Function.Injective code) :
    Function.Injective (fun i => (observe (generatedJ s r) A (Set.univ : Set (Paths s r))).map (code i)) := by
  letI := direct s r A charts
  letI := firstFixed (generatedJ s r) A (Set.univ : Set (Paths s r))
  apply (observedIff s r A code).mpr
  intro i j eq
  exact inj ((firstAt (generatedJ s r) A (Set.univ : Set (Paths s r))).map_injective
    ((firstKernel (generatedJ s r) A a b _ _).mpr eq))
end
end K11Site

#print axioms K11Site.glueIff
#print axioms K11Site.detectCover
#print axioms K11Site.typedDescent
#print axioms K11Site.concreteStack
#print axioms K11Site.concreteBarrier
#print axioms K11Site.observedIff
#print axioms K11Site.retain
