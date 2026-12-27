import K7Site
open CategoryTheory Opposite KanshoK4 K6Site K7Site
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical (Polygon)
open KUOS.Architecture.DependentOriginationEtaV124 (firstAt firstKernel)
open KUOS.Architecture.DependentOriginationEtaV125 (globalPrestack globalSystem firstFixed)
open KUOS.Architecture.DependentOriginationEtaV126 (stackification localAgreement observedKernel observe prestackDetects)
namespace K8Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 96000000
set_option maxRecDepth 32768
set_option backward.isDefEq.respectTransparency false
variable (s : KanshoK3.Env) (r : Polygon)
variable (A : Pseudofunctor (LocallyDiscrete (Set (Paths s r))ᵒᵖ) Cat.{0,0})

theorem compatibleIff :
    A.IsPrestack (generatedJ s r) ↔ ∀ (U : Set (Paths s r)) (a b : A.obj ⟨op U⟩),
      Presieve.IsSheaf ((generatedJ s r).over U) (A.presheafHom a b) := by
  constructor
  · intro h U a b
    exact (isSheaf_iff_isSheaf_of_type _ _).mp (Pseudofunctor.IsPrestack.isSheaf (generatedJ s r) a b)
  · intro h
    exact { isSheaf := fun {U} a b => (isSheaf_iff_isSheaf_of_type _ _).mpr (h U a b) }

theorem repairedPrestack : (globalSystem (generatedJ s r) A).IsPrestack (generatedJ s r) :=
  globalPrestack (generatedJ s r) A

theorem repairedStack : ((stackification (generatedJ s r)).obj A).val.IsStack (generatedJ s r) :=
  ((stackification (generatedJ s r)).obj A).property

theorem irreversible (U : Set (Paths s r)) {a b : (globalSystem (generatedJ s r) A).obj ⟨op U⟩}
    (f : a ⟶ b) (no : ¬ IsIso f) :
    ¬ IsIso ((observe (generatedJ s r) (globalSystem (generatedJ s r) A) U).map f) := by
  letI := repairedPrestack s r A
  exact fun h => no ((prestackDetects (generatedJ s r) _ _ _).mp h)

variable {a b : A.obj ⟨op (Set.univ : Set (Paths s r))⟩} (code : KanshoK3.Reading → (a ⟶ b))

def apart := ∀ i j, localAgreement (generatedJ s r) A (Set.univ : Set (Paths s r)) (code i) (code j) → i = j

theorem necessary :
    Function.Injective (fun i => (firstAt (generatedJ s r) A (Set.univ : Set (Paths s r))).map (code i)) ↔ apart s r A code := by
  constructor
  · intro h i j e
    exact h ((firstKernel (generatedJ s r) A a b _ _).mpr e)
  · intro h i j e
    exact h i j ((firstKernel (generatedJ s r) A a b _ _).mp e)

theorem stackTest :
    Function.Injective (fun i => (observe (generatedJ s r) A (Set.univ : Set (Paths s r))).map (code i)) ↔ apart s r A code := by
  constructor
  · intro h i j e
    exact h ((observedKernel (generatedJ s r) A (Set.univ : Set (Paths s r)) _ _).mpr e)
  · intro h i j e
    exact h i j ((observedKernel (generatedJ s r) A (Set.univ : Set (Paths s r)) _ _).mp e)

theorem obstruction {Y : Type} (i j : KanshoK3.Reading) (ne : i ≠ j)
    (h : localAgreement (generatedJ s r) A (Set.univ : Set (Paths s r)) (code i) (code j))
    (post : ((observe (generatedJ s r) A (Set.univ : Set (Paths s r))).obj a ⟶ (observe (generatedJ s r) A (Set.univ : Set (Paths s r))).obj b) → Y) :
    ¬ ∃ dec : Y → KanshoK3.Reading,
      ∀ u, dec (post ((observe (generatedJ s r) A (Set.univ : Set (Paths s r))).map (code u))) = u := by
  rintro ⟨dec,hdec⟩
  exact ne ((hdec i).symm.trans ((congrArg (fun x => dec (post x))
    ((observedKernel (generatedJ s r) A (Set.univ : Set (Paths s r)) _ _).mpr h)).trans (hdec j)))

-- Only the actually read arrows and the comparison target need separation.
def reflectsAt (o : Bool × Bool) :=
  ∀ t : Paths s r, localAgreement (generatedJ s r) A (Set.univ : Set (Paths s r)) (code (mark s t.val)) (code (0,o)) →
    mark s t.val = (0,o)

theorem fromOld [A.IsPrestack (generatedJ s r)] (inj : Function.Injective code) :
    apart s r A code := by
  letI := firstFixed (generatedJ s r) A (Set.univ : Set (Paths s r))
  exact (necessary s r A code).mp (fun _ _ h => inj ((firstAt (generatedJ s r) A (Set.univ : Set (Paths s r))).map_injective h))

theorem restricted (o : Bool × Bool) (h : apart s r A code) :
    reflectsAt s r A code o := fun _ => h _ _

theorem intrinsic (H : R85CI.Sections (stage s r) → Type) (o : Bool × Bool)
    (sep : reflectsAt s r A code o) :
    attested s r H o ↔ (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧
      K5Binding.recheck (generatedJ s r) A (arrow (rootChart s r) (born s r))
        ((exactRoster s r _).mpr (fun _ h => h)) code s r o := by
  rw [attestedAgain s r H o 0]
  apply and_congr_right
  intro _
  constructor
  · exact K5Binding.forward _ _ _ _ code s r o 0
  · rintro ⟨⟨t⟩,k⟩
    rw [fixedSupport,agreed,KanshoK2.noPrivilegedReader]
    refine ⟨⟨t.val,t.property⟩,?_⟩
    intro l hl
    have ha := (KanshoK5Stack.kernel (generatedJ s r) A _ _ _ _).mp (k ⟨l,hl⟩)
    have eq := sep ⟨l,hl⟩ ha
    exact ⟨congrArg Prod.snd eq,congrArg Prod.fst eq⟩

section ComparisonFields
open R85CE R85CFSite
variable {X I : Type} (D : X → X → Prop) (U : I → Region X) (P : I → Prop)
abbrev Coord := {q : X × X // D q.1 q.2}
def localAt (i : I) (q : Coord D) := P i ∧ U i q.val.1 ∧ U i q.val.2
def uniqueRead := ∀ f g : Coord D → Prop,
    (∀ i q, localAt D U P i q → (f q ↔ g q)) → f = g

theorem exactly (h : uniqueRead D U P) : Covers D U P := by
  intro x y d
  let z : Coord D := ⟨(x,y),d⟩
  have e := h (fun _ => True) (fun q => ∃ i, localAt D U P i q)
    (fun i q k => ⟨fun _ => ⟨i,k⟩,fun _ => trivial⟩)
  have u : (fun q => ∃ i, localAt D U P i q) z := Eq.mp (congrFun e z) trivial
  exact u

theorem fieldsIff :
    uniqueRead D U P ↔ Sieve.ofArrows _ (arrow U P) ∈ topology D (Set.univ : Set X) := by
  refine Iff.trans ?_ (siteIff D U P).symm
  refine ⟨exactly D U P,?_⟩
  intro cov f g eq
  funext q
  obtain ⟨i,h⟩ := cov q.val.1 q.val.2 q.property
  exact propext (eq i q h)

theorem glueFields (site : Sieve.ofArrows _ (arrow U P) ∈ topology D (Set.univ : Set X))
    (data : I → Coord D → Prop)
    (matchOn : ∀ i j q, localAt D U P i q → localAt D U P j q → (data i q ↔ data j q)) :
    ∃! f : Coord D → Prop, ∀ i q, localAt D U P i q → (f q ↔ data i q) := by
  let f := fun q => ∃ i, localAt D U P i q ∧ data i q
  have hf : ∀ i q, localAt D U P i q → (f q ↔ data i q) := by
    intro i q a
    exact ⟨fun ⟨j,b,c⟩ => (matchOn j i q b a).mp c,fun z => ⟨i,a,z⟩⟩
  refine ⟨f,hf,?_⟩
  intro g hg
  exact (fieldsIff D U P).mpr site g f (fun i q a => (hg i q a).trans (hf i q a).symm)
end ComparisonFields
end
end K8Site
#print axioms K8Site.compatibleIff
#print axioms K8Site.repairedPrestack
#print axioms K8Site.repairedStack
#print axioms K8Site.irreversible
#print axioms K8Site.necessary
#print axioms K8Site.stackTest
#print axioms K8Site.obstruction
#print axioms K8Site.fromOld
#print axioms K8Site.restricted
#print axioms K8Site.intrinsic
#print axioms K8Site.exactly
#print axioms K8Site.fieldsIff
#print axioms K8Site.glueFields
