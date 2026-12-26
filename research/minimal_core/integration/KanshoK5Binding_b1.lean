import KanshoK4
import StackD1
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV124 (firstKernel firstAt)
open KUOS.Architecture.DependentOriginationEtaV125 (firstFixed)
open KanshoK5Stack KanshoK4
namespace K5Binding
noncomputable section
set_option maxHeartbeats 24000000
set_option maxRecDepth 16384
universe u v
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) {x : K}
  {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x) (h : Sieve.ofArrows _ f ∈ J x)
  {a b : A.obj ⟨op x⟩} (code : KanshoK3.Reading → (a ⟶ b))
  (s : KanshoK3.Env) (r : Kuu.F112.Physical.Polygon)

def recheck (o : Bool × Bool) :=
  Nonempty (Paths s r) ∧ ∀ t : Paths s r,
    (readCover J A f h).map (code (mark s t.val)) = (readCover J A f h).map (code (0,o))

theorem forward (o : Bool × Bool) (n : Nat) (v : again s r o n) :
    recheck J A f h code s r o := by
  rw [fixedSupport,agreed,KanshoK2.noPrivilegedReader] at v
  obtain ⟨⟨l,hl⟩,k⟩ := v
  refine ⟨⟨⟨l,hl⟩⟩,?_⟩
  intro t
  have e : mark s t.val = (0,o) := Prod.ext (k _ t.property).2 (k _ t.property).1
  rw [e]

theorem reflect [A.IsPrestack J] (inj : Function.Injective code) (o : Bool × Bool) (n : Nat) :
    recheck J A f h code s r o ↔ again s r o n := by
  refine ⟨?_,forward J A f h code s r o n⟩
  rintro ⟨⟨t⟩,k⟩
  rw [fixedSupport,agreed,KanshoK2.noPrivilegedReader]
  refine ⟨⟨t.val,t.property⟩,?_⟩
  intro l hl
  have ha := (KanshoK5Stack.kernel J A f h _ _).mp (k ⟨l,hl⟩)
  have hb := (firstKernel J A a b _ _).mpr ha
  letI := firstFixed J A x
  have eq : mark s l = (0,o) := inj ((firstAt J A x).map_injective hb)
  exact ⟨congrArg Prod.snd eq,congrArg Prod.fst eq⟩

theorem allEvidence [A.IsPrestack J] (inj : Function.Injective code)
    (H : R85CI.Sections (stage s r) → Type) (o : Bool × Bool) :
    attested s r H o ↔
      (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧ recheck J A f h code s r o := by
  rw [reflect J A f h code s r inj o 0,attestedAgain s r H o 0]

#print axioms forward
#print axioms reflect
#print axioms allEvidence
end
end K5Binding
