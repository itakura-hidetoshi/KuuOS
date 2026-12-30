import KUOS.Architecture.KanshoLanguageV2
import KUOS.Architecture.TwoTruthsReobservationV12

/-! Grounded recall. The evidence store is external. Membership concerns
derivability only, never equality of witnesses or permission to act.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV1
open KUOS.Architecture.KanshoLanguageV2
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.TwoTruthsReobservationV12
set_option autoImplicit false

variable {P : Type} (r : P → Set P → Prop) (b : Set P)
def Stable (s : Set P) : Prop :=
  ∀ q t, r q t → t ⊆ s → q ∈ s
def Ground : Set P := {q | ∀ s, b ⊆ s → Stable r s → q ∈ s}
def Block (u : Set P) : Prop :=
  (∀ q ∈ u, q ∉ b) ∧ ∀ q ∈ u, ∀ t, r q t → ∃ p ∈ t, p ∈ u

theorem seed : b ⊆ Ground r b :=
  fun _ h _ inc _ => inc h

theorem closed : Stable r (Ground r b) :=
  fun q t rule ok s inc hs => hs q t rule (fun _ h => ok h s inc hs)

theorem grow {c : Set P} (h : b ⊆ c) : Ground r b ⊆ Ground r c :=
  fun _ d => d _ (Set.Subset.trans h (seed r c)) (closed r c)

theorem blockExcludes {u : Set P} (h : Block r b u) {q : P} (hq : q ∈ u) :
    q ∉ Ground r b := by
  intro d
  apply d uᶜ (fun p hp hu => h.1 p hu hp) _ hq
  intro x t rule sub hx
  obtain ⟨p, ht, hu⟩ := h.2 x hx t rule
  exact sub ht hu

theorem residual : Block r b (Ground r b)ᶜ := by
  classical
  refine ⟨fun _ h hb => h (seed r b hb), ?_⟩
  intro q h t rule
  by_contra bad
  apply h
  apply closed r b q t rule
  intro p hp
  by_contra miss
  exact bad ⟨p, hp, miss⟩

theorem unsupported (q : P) :
    q ∉ Ground r b ↔ ∃ u, Block r b u ∧ q ∈ u :=
  ⟨fun h => ⟨_, residual r b, h⟩, fun ⟨_, h, hu⟩ => blockExcludes r b h hu⟩

-- A missing target outside the input bank has a blocked premise in
-- every alternative. Conversely one fully grounded body suffices.
theorem frontier (q : P) :
    q ∉ Ground r b ↔ q ∉ b ∧ ∀ t, r q t → ∃ p ∈ t, p ∉ Ground r b := by
  constructor
  · exact fun h => ⟨(residual r b).1 q h, (residual r b).2 q h⟩
  · rintro ⟨hb, ht⟩ d
    have aux : Stable r (Ground r b ∩ {x | x ≠ q}) := by
      intro x t rule sub
      refine ⟨closed r b x t rule (fun _ h => (sub h).1), ?_⟩
      intro eq
      subst x
      obtain ⟨p, hp, hn⟩ := ht t rule
      exact hn (sub hp).1
    exact (d (Ground r b ∩ {x | x ≠ q}) (fun x hx => ⟨seed r b hx, fun e => hb (e ▸ hx)⟩) aux).2 rfl

-- A learned macro must replay from its prerequisites alone.
def Add (q : P) (t : Set P) (x : P) (s : Set P) : Prop :=
  r x s ∨ (x = q ∧ s = t)

theorem conservative (q : P) (t : Set P) (proof : q ∈ Ground r t) :
    Ground (Add r q t) b = Ground r b := by
  apply Set.Subset.antisymm
  · intro x h
    apply h _ (seed r b)
    intro y s a sub
    rcases a with rule | ⟨rfl, rfl⟩
    · exact closed r b y s rule sub
    · exact proof _ sub (closed r b)
  · intro x h
    exact h _ (seed (Add r q t) b) (fun y s rule => closed (Add r q t) b y s (Or.inl rule))

theorem necessity (q : P) (t : Set P)
    (h : ∀ c, Ground (Add r q t) c = Ground r c) : q ∈ Ground r t := by
  rw [← h t]
  exact closed (Add r q t) t q t (Or.inr ⟨rfl, rfl⟩) (seed _ t)

theorem slice {k : Nat} (F : (Fin k → Bool) → List Bool) (D : Finset (Fin k))
    (h : required F ⊆ D) (x y : Fin k → Bool) (a : ∀ i ∈ D, x i = y i) :
    F x = F y := (determinesIff F D).2 h x y a

theorem blind {O X : Type} (read : O → X → Bool) (x y : X)
    (same : ∀ i, read i x = read i y) (label : X → Bool) (diff : label x ≠ label y) :
    ¬ ∃ f : (O → Bool) → Bool, ∀ z, f (fun i => read i z) = label z := by
  rintro ⟨f, hf⟩
  exact diff ((hf x).symm.trans ((langNoGo read x y same f).trans (hf y)))

theorem refineAxis {O X : Type} (read : O → X → Bool) (x y : X) (old : Set O)
    (same : ∀ i ∈ old, read i x = read i y) (count : X → ℕ)
    (more : count x < count y) (a : O)
    (spec : ∀ z, read a z = decide (count x + 1 ≤ count z)) :
    a ∉ old ∧ read a x ≠ read a y :=
  langWitness read x y old same count more a spec

theorem terminate {D : Type} (step : Finset D → Finset D)
    (keep : ∀ s, step s ⊆ s)
    (gain : ∀ s : Finset D, s ≠ ∅ → ∃ d ∈ s, d ∉ step s)
    (s : Finset D) :
    NoTrap step {∅} ∧ ∃ k ≤ s.card, step^[k] s = ∅ :=
  langProgress step keep gain s

open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3


noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem transport {l m n : Nat} (i : Fin (m+2) → Fin (l+2))
    (j : Fin (n+2) → Fin (l+2)) (hi' : Function.Surjective i)
    (hj : Function.Surjective j) (z : Packet l) (s : Subject) :
    viaEta W A hi hn c i z s = viaEta W A hi hn c j z s :=
  (viaEtaEq W A hi hn c i hi' z s).trans (viaEtaEq W A hi hn c j hj z s).symm
end

#print axioms seed
#print axioms closed
#print axioms grow
#print axioms blockExcludes
#print axioms residual
#print axioms unsupported
#print axioms frontier
#print axioms conservative
#print axioms necessity
#print axioms slice
#print axioms blind
#print axioms refineAxis
#print axioms terminate
#print axioms transport
end KUOS.Architecture.KanshoGroundV1
