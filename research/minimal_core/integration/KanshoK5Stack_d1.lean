import KUOS.Architecture.DependentOriginationEtaV126
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV117 (glueInto glueRecovery)
open KUOS.Architecture.DependentOriginationEtaV126
namespace KanshoK5Stack
noncomputable section
set_option maxHeartbeats 12000000
set_option maxRecDepth 16384
universe u v w
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) {x : K}
  {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x) (h : Sieve.ofArrows _ f ∈ J x)

def readCover := A.toDescentData f ⋙
  glueInto J ((stackEta J).app A) f h ((stackification J).obj A).property

def recover : readCover J A f h ≅ observe J A x :=
  glueRecovery J ((stackEta J).app A) f h ((stackification J).obj A).property

variable {a b : A.obj ⟨op x⟩}

theorem kernel (m n : a ⟶ b) :
    (readCover J A f h).map m = (readCover J A f h).map n ↔ localAgreement J A x m n := by
  rw [← observedKernel]
  let e := recover J A f h
  constructor
  · intro t
    apply (cancel_epi (e.hom.app a)).mp
    rw [← e.hom.naturality m, ← e.hom.naturality n, t]
  · intro t
    apply (cancel_mono (e.hom.app b)).mp
    rw [e.hom.naturality m,e.hom.naturality n,t]

def supported {T : Type w} (live : T → Prop) (r : T → (a ⟶ b)) :=
  (∃ t, live t) ∧ ∀ i j, live i → live j →
    (readCover J A f h).map (r i) = (readCover J A f h).map (r j)

theorem criterion {T : Type w} (live : T → Prop) (r : T → (a ⟶ b)) :
    supported J A f h live r ↔ (∃ t, live t) ∧
      ∀ i j, live i → live j → localAgreement J A x (r i) (r j) := by
  simp only [supported,kernel]

theorem changeCover {T : Type w} (live : T → Prop) (r : T → (a ⟶ b))
    {κ : Type v} {V : κ → K} (g : ∀ i, V i ⟶ x) (k : Sieve.ofArrows _ g ∈ J x) :
    supported J A f h live r ↔ supported J A g k live r := by
  rw [criterion,criterion]

theorem irreversibleRead [A.IsPrestack J] (m : a ⟶ b) :
    ¬ IsIso m → ¬ IsIso ((readCover J A f h).map m) := by
  intro n y
  let e := recover J A f h
  have z : (observe J A x).map m =
      e.inv.app a ≫ (readCover J A f h).map m ≫ e.hom.app b := by
    rw [e.hom.naturality, Iso.inv_hom_id_app_assoc]
  apply n
  apply (prestackDetects J A x m).mp
  rw [z]
  infer_instance

#print axioms readCover
#print axioms recover
#print axioms kernel
#print axioms criterion
#print axioms changeCover
#print axioms irreversibleRead
end
end KanshoK5Stack
