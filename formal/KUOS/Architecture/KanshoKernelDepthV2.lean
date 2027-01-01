import KUOS.Architecture.KanshoFilteredTransportV1

/-!
Inspired by openai/math a2bbc6fd79ca59f967fa6599169d1e688ca75185,
lean/OAI/NumberTheory/Langlands/WD/Filtration.lean (fil, N_mem_fil).
Keep the kernel tower only. No centered weights, image sums or arithmetic
conclusions are claimed. Depth is relative to a specified additive update.
-/
namespace KUOS.Architecture.KanshoKernelDepthV2
open KUOS.Architecture.KanshoFilteredTransportV1
set_option autoImplicit false

variable {A X N R : Type} [AddCommGroup A] (T : A →+ A)

/-- Only readings killed by n iterations are included. -/
def layer : ℕ → AddSubgroup A
  | 0 => ⊥
  | n+1 => (layer n).comap T

/-- Decode a received value using n terms of the alternating expansion. -/
def decode : ℕ → A → A
  | 0, _ => 0
  | n+1, y => y - decode n (T y)

theorem bottomZero (x : A) (h : x ∈ layer T 0) : x = 0 := by
  change x ∈ (⊥ : AddSubgroup A) at h
  exact AddSubgroup.mem_bot.mp h

theorem layerStep (n : ℕ) (x : A) :
    x ∈ layer T (n+1) ↔ T x ∈ layer T n := Iff.rfl

theorem layerMono : Monotone (layer T) := by
  apply monotone_nat_of_le_succ
  intro i
  induction i with
  | zero =>
    rw [layer]
    exact bot_le
  | succ i ih =>
    intro x hx
    exact (layerStep T (i+1) x).mpr (ih ((layerStep T i x).mp hx))

theorem layerReflect (i : ℕ) (x : A) (hx : x ∈ layer T (i+1))
    (h : (AddMonoidHom.id A + T) x ∈ layer T i) : x ∈ layer T i := by
  change x + T x ∈ layer T i at h
  have r := (layer T i).sub_mem h ((layerStep T i x).mp hx)
  rwa [add_sub_cancel_right] at r

theorem layerLift (i : ℕ) (y : A) (hy : y ∈ layer T (i+1)) :
    ∃ x ∈ layer T (i+1), y - (AddMonoidHom.id A + T) x ∈ layer T i := by
  refine ⟨y, hy, ?_⟩
  change y - (y + T y) ∈ layer T i
  rw [show y - (y + T y) = -(T y) by abel]
  exact (layer T i).neg_mem ((layerStep T i y).mp hy)

theorem uniqueOnLayer (n : ℕ) (y : A) (hy : y ∈ layer T n) :
    ∃! x, x ∈ layer T n ∧ x + T x = y :=
  uniqueLift (layer T) (layer T) (AddMonoidHom.id A + T) (layerMono T)
    (bottomZero T) (bottomZero T) (layerReflect T) (layerLift T) n y hy

/-- The bound is exact for this decoder, even if T is not globally nilpotent. -/
theorem decodeIff (n : ℕ) (x : A) :
    decode T n (x + T x) = x ↔ x ∈ layer T n := by
  induction n generalizing x with
  | zero =>
    change (0 : A) = x ↔ x ∈ (⊥ : AddSubgroup A)
    rw [AddSubgroup.mem_bot, eq_comm]
  | succ n ih =>
    rw [decode, map_add, sub_eq_iff_eq_add, layerStep, ← ih (T x)]
    exact ⟨fun h => (add_left_cancel h).symm, fun h => congrArg (x + ·) h.symm⟩

/-- One can test the received value alone to decide whether to stop. -/
theorem sameDepth (n : ℕ) (x : A) (h : ∃ k, x ∈ layer T k) :
    x + T x ∈ layer T n ↔ x ∈ layer T n := by
  constructor
  · intro hy
    obtain ⟨k, hk⟩ := h
    obtain ⟨z, ⟨hz, he⟩, _⟩ := uniqueOnLayer T n _ hy
    have e : z = x := faithfulAt (layer T) (layer T) (AddMonoidHom.id A + T)
      (bottomZero T) (layerReflect T) (max n k) z x
      (layerMono T (le_max_left n k) hz) (layerMono T (le_max_right n k) hk) he
    exact e ▸ hz
  · intro hx
    exact (layer T n).add_mem hx ((layerStep T n x).mp
      (layerMono T (Nat.le_succ n) hx))

theorem stopIff (n : ℕ) (x : A) (h : ∃ k, x ∈ layer T k) :
    x + T x ∈ layer T n ↔ decode T n (x + T x) = x :=
  (sameDepth T n x h).trans (decodeIff T n x).symm

/-- Each input can have a different finite depth. No uniform bound is needed. -/
theorem retainVariable (log : X → Set (N × R)) (read : X → A)
    (scope : ∀ x, ∃ n, read x ∈ layer T n)
    (old : ∀ x y, read x = read y → log x = log y)
    (q : N × R) (x y : X) (e : read x + T (read x) = read y + T (read y)) :
    q ∈ log x ↔ q ∈ log y := by
  obtain ⟨i, hi⟩ := scope x
  obtain ⟨j, hj⟩ := scope y
  have eq : read x = read y := faithfulAt (layer T) (layer T) (AddMonoidHom.id A + T)
    (bottomZero T) (layerReflect T) (max i j) _ _
    (layerMono T (le_max_left i j) hi) (layerMono T (le_max_right i j) hj) e
  rw [old x y eq]

/-- Without finite depth the received zero can conceal a nonzero source. -/
theorem falseStop :
    ∃ t : ℤ →+ ℤ, (1 : ℤ) + t 1 ∈ layer t 0 ∧
      decode t 0 (1 + t 1) ≠ 1 := by
  refine ⟨-AddMonoidHom.id ℤ, ?_, ?_⟩
  · change (1 : ℤ) + -1 ∈ (⊥ : AddSubgroup ℤ)
    simp
  · exact (zero_ne_one : (0 : ℤ) ≠ 1)

#print axioms bottomZero
#print axioms layerStep
#print axioms layerMono
#print axioms layerReflect
#print axioms layerLift
#print axioms uniqueOnLayer
#print axioms decodeIff
#print axioms sameDepth
#print axioms stopIff
#print axioms retainVariable
#print axioms falseStop
end KUOS.Architecture.KanshoKernelDepthV2
