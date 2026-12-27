import Binding
import KanshoK5
open CategoryTheory Opposite R85CE R85CFSite KanshoK4
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical (Polygon)
namespace K6Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384
variable {X I : Type} (D : X → X → Prop) (U : I → Region X) (P : I → Prop)
def arrow (i : Subtype P) : asSet (U i.val) ⟶ (Set.univ : Set X) :=
  homOfLE (show asSet (U i.val) ≤ Set.univ from Set.subset_univ _)

theorem arrowAtlas :
    Sieve.ofArrows _ (arrow U P) = atlas U P := by
  ext V f
  rw [Sieve.mem_ofArrows_iff]
  change _ ↔ generated U P V
  constructor
  · rintro ⟨i,k,_⟩
    have q : V ≤ asSet (U i.val) := leOfHom k
    exact ⟨i.val,i.property,fun _ hx => q hx⟩
  · rintro ⟨i,hi,h⟩
    refine ⟨⟨i,hi⟩,homOfLE (show V ≤ asSet (U i) from fun {z} hz => h z hz),?_⟩
    exact Subsingleton.elim _ _

theorem siteIff :
    Sieve.ofArrows _ (arrow U P) ∈ topology D (Set.univ : Set X) ↔ Covers D U P := by
  rw [arrowAtlas,atlasIff]

theorem restore [Nonempty I] (cost : (I → Prop) → Nat) :
    Covers D U P ↔ ∃ S, sub S P ∧
      Sieve.ofArrows _ (arrow U S) ∈ topology D (Set.univ : Set X) ∧
      ∀ T, sub T P → Covers D U T → cost S ≤ cost T := by
  constructor
  · intro h
    obtain ⟨g,hg⟩ := (R85CF.possible D U P).mpr ⟨P,fun _ hp => hp,h⟩
    have a := R85CF.localSite D U P g hg
    have seed : ∃ S, sub S P ∧ Covers D U S :=
      ⟨_,a.1,(familyIff D U _).mp a.2⟩
    obtain ⟨S,hs,k⟩ := R85CU.leastCost _ cost seed
    exact ⟨S,hs.1,(siteIff D U S).mpr hs.2,fun T x y => k T ⟨x,y⟩⟩
  · rintro ⟨S,s,h,_⟩ x y d
    obtain ⟨i,t,u⟩ := (siteIff D U S).mp h x y d
    exact ⟨i,s i t,u⟩

abbrev Channel := (Bool × Bool) × Polygon
abbrev Pair := Channel × Channel
variable (s : KanshoK3.Env) (r : Polygon)

def localChart (i : Channel) := KanshoK5.region s r i.1 i.2
def paired (i : Pair) (t : Paths s r) :=
  localChart s r i.1 t ∨ localChart s r i.2 t
def present (i : Pair) := (∃ x, localChart s r i.1 x) ∧ (∃ y, localChart s r i.2 y)
def compareAll (_ _ : Paths s r) := True

theorem generatedCover : Covers (compareAll s r) (paired s r) (present s r) := by
  intro x y _
  obtain ⟨i,_,u⟩ := KanshoK5.observerCover s r x
  obtain ⟨j,_,v⟩ := KanshoK5.observerCover s r y
  exact ⟨((i,r),(j,r)),⟨⟨x,u⟩,⟨y,v⟩⟩,Or.inl u,Or.inr v⟩

abbrev Jreal := topology (compareAll s r)
theorem realCover : Sieve.ofArrows _ (arrow (paired s r) (present s r)) ∈
    Jreal s r (Set.univ : Set (Paths s r)) :=
  (siteIff _ _ _).mpr (generatedCover s r)

theorem disconnected (online : Pair → Prop) (x y : Paths s r)
    (cut : ∀ i, online i → paired s r i x → ¬ paired s r i y) :
    ¬ ∃ T, sub T online ∧ Sieve.ofArrows _ (arrow (paired s r) T) ∈
      Jreal s r (Set.univ : Set (Paths s r)) := by
  rintro ⟨T,h,k⟩
  obtain ⟨i,t,a,b⟩ := (siteIff (compareAll s r) _ _).mp k x y trivial
  exact cut i (h i t) a b

variable (A : Pseudofunctor (LocallyDiscrete (Set (Paths s r))ᵒᵖ) Cat.{0,0})
  {a b : A.obj ⟨op (Set.univ : Set (Paths s r))⟩}
  (code : KanshoK3.Reading → (a ⟶ b))

theorem actual [A.IsPrestack (Jreal s r)] (inj : Function.Injective code)
    (H : R85CI.Sections (stage s r) → Type) (o : Bool × Bool) :
    attested s r H o ↔ (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧
      K5Binding.recheck (Jreal s r) A (arrow (paired s r) (present s r))
        (realCover s r) code s r o :=
  K5Binding.allEvidence _ _ _ _ code s r inj H o

theorem repaired [A.IsPrestack (Jreal s r)] (inj : Function.Injective code)
    (o : Bool × Bool) (S : Pair → Prop) (h : Covers (compareAll s r) (paired s r) S) :
    K5Binding.recheck (Jreal s r) A (arrow (paired s r) S)
      ((siteIff _ _ _).mpr h) code s r o ↔
    K5Binding.recheck (Jreal s r) A (arrow (paired s r) (present s r))
      (realCover s r) code s r o := by
  rw [K5Binding.reflect _ _ _ _ code s r inj o 0,K5Binding.reflect _ _ _ _ code s r inj o 0]


-- A roster is valid only for its stated support and epoch.
section Roster
variable {W L : Type}
def scan (xs : List W) (ids : List L) (serves : L → W → Bool) :=
  xs.all fun x => xs.all fun y => ids.any fun i => serves i x && serves i y

theorem scanIff (xs : List W) (ids : List L) (serves : L → W → Bool) :
    scan xs ids serves = true ↔ ∀ x ∈ xs, ∀ y ∈ xs,
      ∃ i ∈ ids, serves i x = true ∧ serves i y = true := by
  simp only [scan,List.all_eq_true,List.any_eq_true,Bool.and_eq_true]

theorem roster (xs : List W) (ids : List L) (serves : L → W → Bool)
    (all : ∀ x, x ∈ xs) :
    scan xs ids serves = true ↔
      Sieve.ofArrows _ (arrow (fun i x => serves i x = true) (fun i => i ∈ ids)) ∈
        topology (fun (_ _ : W) => True) (Set.univ : Set W) := by
  refine (scanIff xs ids serves).trans (Iff.trans ?_ (siteIff (fun (_ _ : W) => True) (fun i x => serves i x = true) (fun i => i ∈ ids)).symm)
  unfold Covers
  exact ⟨fun h x y _ => h x (all x) y (all y),fun h x _ y _ => h x y trivial⟩
end Roster

theorem surviveTwo [Nonempty I] :
    (∀ i j, Sieve.ofArrows _ (arrow U (R85CF.Survives P i j)) ∈ topology D (Set.univ : Set X)) ↔
    ∀ x y, D x y → ∃ a b c, R85CF.Holds U P x y a ∧ R85CF.Holds U P x y b ∧
      R85CF.Holds U P x y c ∧ a ≠ b ∧ a ≠ c ∧ b ≠ c := by
  simp only [siteIff]
  exact R85CF.doubleIff D U P

theorem asynchronous {V : Type} (old new live : Pair → Prop) (sent current : V)
    (t now : Nat) (busy : Pair → Prop)
    (route : ∀ x y, compareAll s r x y →
      (∃ i, R85CF.Holds (paired s r) old x y i ∧ live i) ∨
      ∃ i, R85CF.Holds (paired s r) new x y i ∧ R85BR.Valid sent current t now (busy i))
    (ready : ∀ i, new i → sent = current → t = now → ¬ busy i → live i) :
    Sieve.ofArrows _ (arrow (paired s r) live) ∈ Jreal s r (Set.univ : Set (Paths s r)) :=
  (siteIff _ _ _).mpr ((familyIff _ _ _).mp
    (R85CF.handoff _ _ old new live sent current t now busy route ready))
#print axioms arrowAtlas
#print axioms siteIff
#print axioms restore
#print axioms generatedCover
#print axioms realCover
#print axioms disconnected
#print axioms actual
#print axioms repaired
#print axioms scanIff
#print axioms roster
#print axioms surviveTwo
#print axioms asynchronous
end
end K6Site
