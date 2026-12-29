import KUOS.Architecture.DependentOriginationEtaV209Comparison

/-!
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Exact coding of independent binary choices at a single group element.
The product experiment is mathematical. No physical realization, decoding
algorithm or finite memory bound for a native runtime is postulated.
-/
namespace KUOS.Architecture.DependentOriginationEtaV209Binary
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV209Comparison
set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 2400000
universe u w

section Binary
variable {G : Type*} [Group G]

def letter (x : G) (b : Bool) : G := if b then x else 1
#print axioms letter

def Codes (x : G) (s k : ℕ) : Prop :=
  ∃ enc : (Fin s → Bool) → Fin k, ∃ read : Fin k → Fin s → G,
    ∀ b i, read (enc b) i = letter x (b i)
#print axioms Codes

def powerTest (x : G) : Test where
  active s := x ^ s ≠ 1
  allowed s e := e ≤ s
  gain _ e := e
#print axioms powerTest

def BoundedCodes (x : G) : Prop :=
  ∃ B N : ℕ, ∀ s ≥ N, Codes (x ^ s) s (2 ^ B)
#print axioms BoundedCodes

theorem stateLower {x : G} (ne : x ≠ 1) {s k : ℕ} (h : Codes x s k) : 2 ^ s ≤ k := by
  obtain ⟨enc,read,ok⟩ := h
  have sep : Function.Injective (letter x) := by
    intro a b h
    cases a <;> cases b
    · rfl
    · exact (ne h.symm).elim
    · exact (ne h).elim
    · rfl
  have inj : Function.Injective enc := by
    intro a b e
    funext i
    apply sep
    rw [← ok a i, ← ok b i, e]
  simpa using
    Fintype.card_le_of_injective enc inj
#print axioms stateLower

theorem oneState (H : Type*) [Group H] (s k : ℕ) (pos : 0 < k) :
    Codes (1 : H) s k := by
  refine ⟨fun _ => ⟨0,pos⟩, fun _ _ => 1, ?_⟩
  intro b i
  simp [letter]
#print axioms oneState

theorem powerCodes {x : G} {s k : ℕ} (h : Codes x s k) (m : ℕ) :
    Codes (x ^ m) s k := by
  obtain ⟨enc,read,ok⟩ := h
  refine ⟨enc, fun a i => read a i ^ m, ?_⟩
  intro b i
  change read (enc b) i ^ m = _
  rw [ok]
  cases b i <;> simp [letter]
#print axioms powerCodes

theorem twoWindows (x : G) (n s t k l : ℕ) (a : k < 2 ^ s) (b : l < 2 ^ t)
    (c : Codes (x ^ n) s k) (d : Codes (x ^ (n+1)) t l) : x = 1 := by
  have p : x ^ n = 1 := by
    by_contra ne
    exact a.not_ge (stateLower ne c)
  have q : x ^ (n+1) = 1 := by
    by_contra ne
    exact b.not_ge (stateLower ne d)
  exact adjacent209 (⊥ : Subgroup G) x n p q
#print axioms twoWindows

theorem powerOften (x : G) (ne : x ≠ 1) : Recurs (powerTest x) := by
  intro n
  by_cases h : x ^ n = 1
  · refine ⟨n+1,Nat.le_succ n,?_⟩
    intro e
    exact ne (adjacent209 (⊥ : Subgroup G) x n h e)
  exact ⟨n,le_rfl,h⟩
#print axioms powerOften

theorem powerBuilds (x : G) : Builds (powerTest x) :=
  fun R => ⟨R,fun _ hs => ⟨R,hs,le_rfl⟩⟩
#print axioms powerBuilds

theorem powerCap {x : G} (h : BoundedCodes x) : Capped (powerTest x) := by
  obtain ⟨B,N,code⟩ := h
  refine ⟨B,N,?_⟩
  intro s hs active e allowed
  change e ≤ s at allowed
  change x ^ s ≠ 1 at active
  have le : 2 ^ s ≤ (2 : ℕ) ^ B := stateLower active (code s hs)
  change e ≤ B
  apply le_trans allowed
  by_contra bad
  exact (Nat.pow_lt_pow_right (by decide : 1 < 2) (lt_of_not_ge bad)).not_ge le
#print axioms powerCap

theorem liftBound {x : G} (h : BoundedCodes x) (m : ℕ) : BoundedCodes (x ^ m) := by
  obtain ⟨B,N,code⟩ := h
  refine ⟨B,N,?_⟩
  intro s hs
  rw [← pow_mul,Nat.mul_comm,pow_mul]
  exact powerCodes (code s hs) m
#print axioms liftBound

theorem boundedIff (x : G) : BoundedCodes x ↔ x = 1 := by
  constructor
  · intro h
    by_contra ne
    exact incompatible _ (powerOften x ne) (powerCap h) (powerBuilds x)
  rintro rfl
  refine ⟨0,0,?_⟩
  intro s _
  rw [one_pow]
  exact oneState G s _ (by decide)
#print axioms boundedIff
end Binary

open CategoryTheory
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV188
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
set_option backward.isDefEq.respectTransparency true


theorem pentBinary (side : Sample209 hc f i j → Prop)
    (move : ∀ x, ¬ side x → ∃ y, side y ∧ ∃ p : fiber209 hc f x →* fiber209 hc f y,
      Function.Injective p ∧ p (value209 hc f x) = value209 hc f y) :
    pent188 hc f i j ↔ ∀ x, side x → BoundedCodes (value209 hc f x) := by
  constructor
  · intro h x _
    exact (boundedIff _).mpr ((observe209 hc f).mp h x)
  intro h
  apply pentCompare hc f side move
  intro x hx n _ _
  exact ⟨powerTest _,powerOften _,powerCap (liftBound (h x hx) n),powerBuilds _⟩
#print axioms pentBinary

end KUOS.Architecture.DependentOriginationEtaV209Binary
