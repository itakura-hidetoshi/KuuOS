import R85CR
namespace R85CR.Local
-- After the last epoch change, in a window with no slot write:
-- flush old proposals, wait for an exit or a new reservation, then
-- follow the maximum held slot. A successful write starts a new window.
inductive Phase where
  | flush (left : Fin 6)
  | waitFor (left : Fin 7)
  | held (slot : Fin 4)

def fuel : Phase → Nat
  | .flush n => 11+n.val
  | .waitFor n => 4+n.val
  | .held i => 3-i.val

inductive Quiet : Phase → Phase → Prop where
  | flushing (n m : Fin 6) (h : m.val+1 = n.val) : Quiet (.flush n) (.flush m)
  | ready (m : Fin 7) : Quiet (.flush 0) (.waitFor m)
  | waiting (n m : Fin 7) (h : m.val+1 = n.val) : Quiet (.waitFor n) (.waitFor m)
  | reserve (n : Fin 7) (i : Fin 4) : Quiet (.waitFor n) (.held i)
  | locked (i j : Fin 4) (h : i.val < j.val) : Quiet (.held i) (.held j)

theorem decrease {x y : Phase} (h : Quiet x y) : fuel y < fuel x := by
  cases h <;> simp only [fuel, Fin.val_zero] <;> omega

theorem rangeFuel (p : Phase) : fuel p < 32 := by
  cases p <;> simp only [fuel] <;> omega

-- Per-key insertions and exits. No upper bound on the number of retries.
def used (xs : List (List Nat)) := (xs.map List.length).sum

theorem perKey (xs : List (List Nat)) (versions : xs.length ≤ 8)
    (width : ∀ p ∈ xs, p.length ≤ 8) : used xs ≤ 64 := by
  have bound (ys : List (List Nat)) (h : ∀ p ∈ ys, p.length ≤ 8) :
      used ys ≤ 8*ys.length := by
    induction ys with
    | nil => exact Nat.le_refl 0
    | cons p ps ih =>
      have a := h p (List.mem_cons_self ..)
      have b := ih (fun q e => h q (List.mem_cons_of_mem _ e))
      simp only [used,List.map_cons,List.sum_cons,List.length_cons] at b ⊢
      omega
  have := bound xs width
  omega

theorem allKeys (xs : List (List (List Nat))) (keys : xs.length ≤ 1024)
    (small : ∀ ps ∈ xs, ps.length ≤ 8 ∧ ∀ p ∈ ps, p.length ≤ 8) :
    (xs.map used).sum ≤ 65536 := by
  suffices (xs.map used).sum ≤ 64*xs.length by omega
  clear keys
  induction xs with
  | nil => exact Nat.le_refl 0
  | cons ps rest ih =>
    obtain ⟨a,b⟩ := small ps (List.mem_cons_self ..)
    have c := perKey ps a b
    have d := ih (fun u e => small u (List.mem_cons_of_mem _ e))
    simp only [List.map_cons,List.sum_cons,List.length_cons]
    omega

theorem complete (logAt : Nat → List (List (List Nat))) (busy : Nat → Prop)
    (p : Nat → Phase) (keys : ∀ t, (logAt t).length ≤ 1024)
    (small : ∀ t, ∀ ps ∈ logAt t, ps.length ≤ 8 ∧ ∀ a ∈ ps, a.length ≤ 8)
    (step : ∀ t, busy (t+1) → busy t ∧
      (((logAt t).map used).sum < ((logAt (t+1)).map used).sum ∨
       (logAt t = logAt (t+1) ∧ Quiet (p t) (p (t+1))))) :
    ¬ busy (1032+32*65537) := by
  apply localDrain (fun t => ((logAt t).map used).sum) (fun t => fuel (p t)) busy
  · exact fun t => allKeys _ (keys t) (small t)
  · exact fun t => rangeFuel _
  · intro t ht
    obtain ⟨a,b⟩ := step t ht
    refine ⟨a,?_⟩
    rcases b with b|⟨e,h⟩
    · exact Or.inl b
    · exact Or.inr ⟨congrArg (fun xs : List (List (List Nat)) => (xs.map used).sum) e,decrease h⟩

#print axioms decrease
#print axioms rangeFuel
#print axioms perKey
#print axioms allKeys
#print axioms complete
end R85CR.Local
