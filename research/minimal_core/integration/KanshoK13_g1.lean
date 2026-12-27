import K12Trace
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace
namespace K13
set_option autoImplicit false
set_option maxHeartbeats 24000000

abbrev Bank := Fin 48 → Nat
abbrev Action := Option (Fin 48)
def present (s : Bank) (r : Nat) := ∃ i, s i = r

theorem miss (s : Bank) : ∃ r, r < 49 ∧ ¬ present s r := by
  classical
  by_contra no
  have all : ∀ r, r < 49 → ∃ i, s i = r :=
    fun r h => Classical.byContradiction (fun e => no ⟨r,h,e⟩)
  let pos := fun r => if h : r < 49 then Classical.choose (all r h) else (0 : Fin 48)
  have fetch : ∀ r, r < 49 → s (pos r) = r := by
    intro r h
    simp only [pos,dif_pos h]
    exact Classical.choose_spec (all r h)
  have bad := K10Delay.capacity 48 49 (fun r => (pos r).val)
    (fun r _ => (pos r).isLt) (by
      intro i j lt small eq
      have same : pos i = pos j := Fin.ext eq
      exact Nat.ne_of_lt lt ((fetch i (by omega)).symm.trans ((congrArg s same).trans (fetch j small))))
  omega

def size48 (_ : Bank) := 48
def request (_ : Bank) (r : Nat) := r < 49
def allowed (_ : Bank) (_ : Nat) (_ : Action) := True
def next (s : Bank) (r : Nat) : Action → Bank
  | none => s
  | some i => fun j => if i = j then r else s j
def step48 (s : Bank) (r : Nat) (a : Action) (t : Bank) := t = next s r a
variable (base bypass replaceCost : Bill)
open Classical in
noncomputable def charge48 (s : Bank) (r : Nat) (a : Action) (_ : Bank) :=
  if present s r then base else plus base (if a.isSome then replaceCost else bypass)
def bound48 := price base + min (price bypass) (price replaceCost)
def pick (_ : Bank) (_ : Nat) : Action :=
  if price bypass ≤ price replaceCost then none else some 0

theorem upper48 :
    upper 48 size48 request allowed step48 (charge48 base bypass replaceCost)
      1 (bound48 base bypass replaceCost) (fun _ => 0) (pick bypass replaceCost) := by
  intro s _ r _
  refine ⟨trivial,⟨_,rfl⟩,?_⟩
  intro t _
  refine ⟨Nat.le_refl _,?_⟩
  by_cases hit : present s r <;> by_cases cheap : price bypass ≤ price replaceCost <;>
    simp [charge48,hit,pick,cheap,additive,bound48] <;> omega

theorem lower48 :
    lower 48 size48 request allowed step48 (charge48 base bypass replaceCost)
      1 (bound48 base bypass replaceCost) (fun _ => 0) := by
  intro s _
  obtain ⟨r,ok,h⟩ := miss s
  refine ⟨r,ok,?_⟩
  intro a _ _
  refine ⟨next s r a,rfl,?_⟩
  cases a <;> simp [charge48,h,additive,bound48] <;> omega

theorem value48 (s : Bank) :
    rate 48 size48 request allowed step48 (charge48 base bypass replaceCost)
      1 s (bound48 base bypass replaceCost) ∧
    ∀ g, rate 48 size48 request allowed step48 (charge48 base bypass replaceCost)
      1 s g → bound48 base bypass replaceCost ≤ g :=
  optimalRate 48 size48 request allowed step48 (charge48 base bypass replaceCost)
    1 (bound48 base bypass replaceCost) (fun _ => 0) (pick bypass replaceCost)
    (by decide) (upper48 base bypass replaceCost) (lower48 base bypass replaceCost)
    0 (fun _ _ => Nat.le_refl _) s (Nat.le_refl _)

def adjust (level : Nat) (full intercepted : Bool) :=
  if full then level-1 else if intercepted then min 3 (level+1) else level-1

theorem bounded (level : Nat) (ok : level ≤ 3) (full intercepted : Bool) :
    adjust level full intercepted ≤ 3 := by
  cases full <;> cases intercepted <;> simp [adjust] <;> omega

theorem release (level : Nat) (pos : 0 < level) (intercepted : Bool) :
    adjust level true intercepted < level := by
  simp [adjust]
  omega

open K10Pressure
theorem compressed {W X : Type} (tests : W → X → Prop) (bank guard : W → Prop)
    (past : X → X → Prop)
    (proof : ∀ x y, past x y → ∃ v, bank v ∧ guard v ∧ ¬ (tests v x ↔ tests v y))
    (w q : W) (free : ¬ guard w) :
    K12.preserves tests bank past w q ∧
      ∀ x y, past x y → ∃ v, swap bank w q v ∧ guard v ∧ ¬ (tests v x ↔ tests v y) := by
  refine ⟨K12.preserveLocked tests bank past guard (fun x y h _ => proof x y h) w q free,?_⟩
  intro x y h
  obtain ⟨v,b,g,d⟩ := proof x y h
  exact ⟨v,Or.inl ⟨b,fun eq => free (eq ▸ g)⟩,g,d⟩

open Kuu.F112.Physical KanshoK3
theorem pathLimit (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (compute : List Step → Bank) (decode : Bank → Bool) :
    ¬ ∀ b, l ∈ k8Branches env p [b] → decode (compute l) = b :=
  (directionDemand env p l h).2 (decode ∘ compute)
end K13

#print axioms K13.miss
#print axioms K13.upper48
#print axioms K13.lower48
#print axioms K13.value48
#print axioms K13.bounded
#print axioms K13.release
#print axioms K13.compressed
#print axioms K13.pathLimit
