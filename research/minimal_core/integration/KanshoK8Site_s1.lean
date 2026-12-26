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
local notation "J" => generatedJ s r
local notation "X" => (Set.univ : Set (Paths s r))
variable (A : Pseudofunctor (LocallyDiscrete (Set (Paths s r))ᵒᵖ) Cat.{0,0})

theorem compatibleIff :
    A.IsPrestack J ↔ ∀ (U : Set (Paths s r)) (a b : A.obj ⟨op U⟩),
      Presieve.IsSheaf (J.over U) (A.presheafHom a b) := by
  constructor
  · intro h U a b
    exact (isSheaf_iff_isSheaf_of_type _ _).mp (h.isSheaf a b)
  · intro h
    exact { isSheaf := fun {U} a b => (isSheaf_iff_isSheaf_of_type _ _).mpr (h U a b) }

theorem repairedPrestack : (globalSystem J A).IsPrestack J :=
  globalPrestack J A

theorem repairedStack : ((stackification J).obj A).val.IsStack J :=
  ((stackification J).obj A).property

theorem irreversible (U : Set (Paths s r)) {a b : (globalSystem J A).obj ⟨op U⟩}
    (f : a ⟶ b) (no : ¬ IsIso f) :
    ¬ IsIso ((observe J (globalSystem J A) U).map f) := by
  letI := repairedPrestack s r A
  exact fun h => no ((prestackDetects J _ _ _).mp h)

variable {a b : A.obj ⟨op X⟩} (code : KanshoK3.Reading → (a ⟶ b))

def apart := ∀ i j, localAgreement J A X (code i) (code j) → i = j

theorem necessary :
    Function.Injective (fun i => (firstAt J A X).map (code i)) ↔ apart s r A code := by
  constructor
  · intro h i j e
    exact h ((firstKernel J A a b _ _).mpr e)
  · intro h i j e
    exact h i j ((firstKernel J A a b _ _).mp e)

theorem stackTest :
    Function.Injective (fun i => (observe J A X).map (code i)) ↔ apart s r A code := by
  constructor
  · intro h i j e
    exact h ((observedKernel J A X _ _).mpr e)
  · intro h i j e
    exact h i j ((observedKernel J A X _ _).mp e)

theorem obstruction {Y : Type} (i j : KanshoK3.Reading) (ne : i ≠ j)
    (h : localAgreement J A X (code i) (code j))
    (post : ((observe J A X).obj a ⟶ (observe J A X).obj b) → Y) :
    ¬ ∃ dec : Y → KanshoK3.Reading,
      ∀ u, dec (post ((observe J A X).map (code u))) = u := by
  rintro ⟨dec,hdec⟩
  exact ne ((hdec i).symm.trans ((congrArg (fun x => dec (post x))
    ((observedKernel J A X _ _).mpr h)).trans (hdec j)))

-- Only the actually read arrows and the comparison target need separation.
def reflectsAt (o : Bool × Bool) :=
  ∀ t : Paths s r, localAgreement J A X (code (mark s t.val)) (code (0,o)) →
    mark s t.val = (0,o)

theorem fromOld [A.IsPrestack J] (inj : Function.Injective code) :
    apart s r A code := by
  letI := firstFixed J A X
  exact (necessary s r A code).mp (fun _ _ h => inj ((firstAt J A X).map_injective h))

theorem restricted (o : Bool × Bool) (h : apart s r A code) :
    reflectsAt s r A code o := fun _ => h _ _

theorem intrinsic (H : R85CI.Sections (stage s r) → Type) (o : Bool × Bool)
    (sep : reflectsAt s r A code o) :
    attested s r H o ↔ (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧
      K5Binding.recheck J A (arrow (rootChart s r) (born s r))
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
    have ha := (KanshoK5Stack.kernel J A _ _ _ _).mp (k ⟨l,hl⟩)
    have eq := sep ⟨l,hl⟩ ha
    exact ⟨congrArg Prod.snd eq,congrArg Prod.fst eq⟩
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
