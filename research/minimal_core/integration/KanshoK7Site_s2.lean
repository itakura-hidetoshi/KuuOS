import K6Site
open CategoryTheory Opposite R85CE R85CFSite KanshoK4 K6Site
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical (Polygon)
namespace K7Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384

variable {X I Y Z : Type} (base : X → Y) (history : X → Z)
def need (x y : X) := x = y ∨ (base x = base y ∧ history x ≠ history y)
def seenNeed (seen : Nat → X → Prop) (n : Nat) (x y : X) :=
  seen n x ∧ seen n y ∧ need base history x y

variable (seen : Nat → X → Prop)
theorem limitSite (joint : ∀ x y, need base history x y → ∃ n, seen n x ∧ seen n y)
    (A : Set X) (S : Sieve A) :
    S ∈ topology (need base history) A ↔
    ∀ n, S ∈ topology (seenNeed base history seen n) A := by
  constructor
  · intro h n x y d a b
    exact h x y d.2.2 a b
  · intro h x y d a b
    obtain ⟨n,hx,hy⟩ := joint x y d
    exact h n x y ⟨hx,hy,d⟩ a b

theorem tighten (n m : Nat) (inc : ∀ x, seen n x → seen m x) (A : Set X) (S : Sieve A)
    (later : S ∈ topology (seenNeed base history seen m) A) :
    S ∈ topology (seenNeed base history seen n) A := by
  intro x y d a b
  exact later x y ⟨inc x d.1,inc y d.2.1,d.2.2⟩ a b

variable (U : I → Region X) (live : Nat → I → Prop)
theorem accumulated (joint : ∀ x y, need base history x y → ∃ n, seen n x ∧ seen n y)
    (repair : ∀ n x y, seenNeed base history seen n x y →
      ∃ m i, n ≤ m ∧ live m i ∧ U i x ∧ U i y) :
    Sieve.ofArrows _ (arrow U (fun i => ∃ m, live m i)) ∈
      topology (need base history) (Set.univ : Set X) := by
  apply (siteIff _ _ _).mpr
  intro x y d
  obtain ⟨n,hx,hy⟩ := joint x y d
  obtain ⟨m,i,_,a,b,c⟩ := repair n x y ⟨hx,hy,d⟩
  exact ⟨i,⟨m,a⟩,b,c⟩

theorem missing (n : Nat) (x : X) (absent : ∀ i, live n i → ¬ U i x) :
    ¬ Covers (need base history) U (live n) := by
  intro h
  obtain ⟨i,a,b,_⟩ := h x x (Or.inl rfl)
  exact absent i a b

-- A local repair adds only a link supported by the offending witnesses.
def extendFamily (P : I → Prop) (j : I) (i : I) := P i ∨ i = j
theorem patch (P : I → Prop) (j : I) (x y : X) (a : U j x) (b : U j y) :
    (∀ u v, (∃ i, P i ∧ U i u ∧ U i v) →
       ∃ i, extendFamily P j i ∧ U i u ∧ U i v) ∧
    (∃ i, extendFamily P j i ∧ U i x ∧ U i y) := by
  refine ⟨?_,j,Or.inr rfl,a,b⟩
  rintro u v ⟨i,h,c,d⟩
  exact ⟨i,Or.inl h,c,d⟩

variable (s : KanshoK3.Env) (r : Polygon)
def word (x : Paths s r) := x.val.map (fun a => s.tag a.1)
def reading (x : Paths s r) := mark s x.val
def inspected (n : Nat) (x : Paths s r) := x.val.length ≤ n
abbrev demand := need (reading s r) (word s r)
abbrev generatedJ := topology (demand s r)
theorem byDepth (A : Set (Paths s r)) (S : Sieve A) :
    S ∈ generatedJ s r A ↔ ∀ n, S ∈
      topology (seenNeed (reading s r) (word s r) (inspected s r) n) A :=
  limitSite _ _ _ (fun x y _ => ⟨max x.val.length y.val.length,le_max_left _ _,le_max_right _ _⟩) A S

def required (i : Pair) :=
  ∃ x y, demand s r x y ∧ localChart s r i.1 x ∧ localChart s r i.2 y

theorem atlasFromReview :
    Sieve.ofArrows _ (arrow (paired s r) (required s r)) ∈
      generatedJ s r (Set.univ : Set (Paths s r)) := by
  apply (siteIff _ _ _).mpr
  intro x y d
  obtain ⟨i,_,u⟩ := KanshoK5.observerCover s r x
  obtain ⟨j,_,v⟩ := KanshoK5.observerCover s r y
  exact ⟨((i,r),(j,r)),⟨x,y,d,u,v⟩,Or.inl u,Or.inr v⟩

variable (A : Pseudofunctor (LocallyDiscrete (Set (Paths s r))ᵒᵖ) Cat.{0,0})
  {a b : A.obj ⟨op (Set.univ : Set (Paths s r))⟩}
  (code : KanshoK3.Reading → (a ⟶ b))
theorem stack [A.IsPrestack (generatedJ s r)] (inj : Function.Injective code)
    (H : R85CI.Sections (stage s r) → Type) (o : Bool × Bool) :
    attested s r H o ↔ (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧
      K5Binding.recheck (generatedJ s r) A (arrow (paired s r) (required s r))
        (atlasFromReview s r) code s r o :=
  K5Binding.allEvidence _ _ _ _ code s r inj H o

def rootChart (o : Bool × Bool) := KanshoK5.region s r o r
theorem oneObserver (x y : Paths s r) (h : demand s r x y) :
    localTag s r x = localTag s r y := by
  rcases h with e|⟨e,_⟩
  · rw [e]
  · exact congrArg Prod.snd e

theorem exactRoster (B : Bool × Bool → Prop) :
    Sieve.ofArrows _ (arrow (rootChart s r) B) ∈
      generatedJ s r (Set.univ : Set (Paths s r)) ↔ ∀ o, born s r o → B o := by
  refine (siteIff (demand s r) (rootChart s r) B).trans ?_
  constructor
  · rintro h o ⟨x,hx⟩
    obtain ⟨i,b,k,_⟩ := h x x (Or.inl rfl)
    exact (k.1.symm.trans hx) ▸ b
  · intro h x y d
    exact ⟨_,h _ ⟨x,rfl⟩,⟨rfl,atRoot s r x⟩,⟨(oneObserver s r x y d).symm,atRoot s r y⟩⟩

theorem stricter (x y : Paths s r) (ne : localTag s r x ≠ localTag s r y) :
    ¬ Covers (compareAll s r) (rootChart s r) (born s r) := by
  intro h
  obtain ⟨_,_,a,b⟩ := h x y trivial
  exact ne (a.1.trans b.1.symm)

theorem recheckLocal [A.IsPrestack (generatedJ s r)] (inj : Function.Injective code)
    (o : Bool × Bool) :
    K5Binding.recheck (generatedJ s r) A (arrow (rootChart s r) (born s r))
      ((exactRoster s r _).mpr (fun _ h => h)) code s r o ↔
    K5Binding.recheck (generatedJ s r) A (arrow (paired s r) (required s r))
      (atlasFromReview s r) code s r o := by
  rw [K5Binding.reflect _ _ _ _ code s r inj o 0,K5Binding.reflect _ _ _ _ code s r inj o 0]
end
end K7Site
#print axioms K7Site.limitSite
#print axioms K7Site.tighten
#print axioms K7Site.accumulated
#print axioms K7Site.missing
#print axioms K7Site.patch
#print axioms K7Site.byDepth
#print axioms K7Site.atlasFromReview
#print axioms K7Site.stack
#print axioms K7Site.oneObserver
#print axioms K7Site.exactRoster
#print axioms K7Site.stricter
#print axioms K7Site.recheckLocal
