import R85CRLocal
open R85CR.Local
namespace R85CS

-- A quiet tick consumes one stale-proposal tick, then one retry tick,
-- or records the largest newly held lock. Slots are numbered 0 to 3.
def next : Phase → Option (Fin 4) → Option Phase
  | .flush i, _ => if i.val = 0 then some (.waitFor 6)
      else some (.flush ⟨i.val-1,by omega⟩)
  | .waitFor _, some j => some (.held j)
  | .waitFor i, none => if i.val = 0 then none
      else some (.waitFor ⟨i.val-1,by omega⟩)
  | .held i, some j => if i.val < j.val then some (.held j) else none
  | .held _, none => none

theorem refineTick (p q : Phase) (m : Option (Fin 4)) (h : next p m = some q) :
    Quiet p q := by
  cases p with
  | flush i =>
    simp only [next] at h
    split at h
    · have e : i = 0 := Fin.ext (by assumption)
      subst i
      cases h
      exact Quiet.ready _
    · cases h
      exact Quiet.flushing _ _ (by change i.val - 1 + 1 = i.val; omega)
  | waitFor i =>
    cases m with
    | none =>
      simp only [next] at h
      split at h
      · contradiction
      · cases h
        exact Quiet.waiting _ _ (by change i.val - 1 + 1 = i.val; omega)
    | some j =>
      cases h
      exact Quiet.reserve _ _
  | held i =>
    cases m with
    | none => contradiction
    | some j =>
      simp only [next] at h
      split at h
      · cases h
        exact Quiet.locked _ _ (by assumption)
      · contradiction

def replay (p : Phase) : List (Option (Fin 4)) → Bool
  | [] => true
  | x::xs => match next p x with
    | none => false
    | some q => replay q xs

theorem bounded (xs : List (Option (Fin 4))) (p : Phase)
    (ok : replay p xs = true) : xs.length ≤ fuel p := by
  induction xs generalizing p with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    rw [replay] at ok
    cases e : next p x with
    | none => simp [e] at ok
    | some q =>
      rw [e] at ok
      exact Nat.lt_of_le_of_lt (ih q ok) (decrease (refineTick p q x e))

theorem traceLimit (xs : List (Option (Fin 4))) (ok : replay (.flush 5) xs = true) :
    xs.length ≤ 16 := bounded xs _ ok

-- A cached result is consulted only under a current guard and an exact key.
def recover {K V : Type} [DecidableEq K] (f : K → V)
    (saved live : K) (v : V) (onDuty : Bool) :=
  if onDuty && decide (saved = live) then v else f live

theorem guarded {K V : Type} [DecidableEq K] (f : K → V)
    (a b : K) (v : V) (mode : Bool) (valid : v = f a) :
    recover f a b v mode = f b := by
  by_cases e : a = b
  · subst b
    simp [recover,valid]
  · simp [recover,e]

theorem net (n base reduced setup restore : Nat) (h : reduced ≤ base) :
    setup + restore + n*reduced < n*base ↔ setup+restore < n*(base-reduced) := by
  rw [Nat.mul_sub]
  have := Nat.mul_le_mul_left n h
  omega

theorem payback (base reduced setup restore : Nat) (h : reduced < base) :
    ∃ n, setup + restore + n*reduced < n*base := by
  refine ⟨setup+restore+1,(net _ _ _ _ _ (Nat.le_of_lt h)).mpr ?_⟩
  have := Nat.mul_le_mul_left (setup+restore+1) (show 1 ≤ base-reduced by omega)
  omega
-- The precision tag selects 256 or 512 offsets along each axis.
def cellCode (i : Fin 3168) (j : Fin 327680) : Fin (2^30) :=
  ⟨327680*i.val+j.val,by omega⟩

theorem cellRecover (i k : Fin 3168) (j l : Fin 327680)
    (e : cellCode i j = cellCode k l) : i = k ∧ j = l := by
  have h := congrArg Fin.val e
  simp only [cellCode] at h
  exact ⟨Fin.ext (by omega), Fin.ext (by omega)⟩

theorem cellOffsets (a c : Nat) (u : Nat) (small : u = 256 ∨ u = 512)
    (x : a < u) (y : c < u) : (if u = 256 then 0 else 65536) + a*u+c < 327680 := by
  rcases small with h|h <;> subst u <;> simp <;> omega
def samples : List (List (Option (Fin 4))) := [[none],
  [none,none],
  [none,none,none],
  [none,none,none,none],
  [none,none,none,none,some 0],
  [none,some 1],
  [none,some 2],
  [none,some 3],
  [some 0],
  [some 1],
  [some 3]]

theorem sampled : samples.all (replay (.flush 5)) = true := by decide

theorem sampledBound (xs : List (Option (Fin 4))) (e : xs ∈ samples) : xs.length ≤ 16 :=
  traceLimit xs ((List.all_eq_true.mp sampled) xs e)
#print axioms refineTick
#print axioms bounded
#print axioms traceLimit
#print axioms guarded
#print axioms net
#print axioms payback
#print axioms cellRecover
#print axioms cellOffsets
#print axioms sampled
#print axioms sampledBound
end R85CS
