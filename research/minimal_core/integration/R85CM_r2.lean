import R85CL
open R85CL R85BE
namespace R85CM

def closedKey (done expired : Nat → Nat → Prop) (t i : Nat) :=
  done t i ∨ expired t i

theorem safeExpiry (done expired issued : Nat → Nat → Prop)
    (cert : ∀ t i, expired t i → ∀ u, t ≤ u → ¬ issued u i)
    (t b : Nat) (full : ∀ i, i < b → closedKey done expired t i)
    (u i : Nat) (later : t ≤ u) (valid : issued u i) :
    packed (closedKey done expired t) b i → done t i :=
  fun h => (((prefixIff _ _).mpr full i).mp h).elim id
    (fun e => False.elim (cert t i e u later valid))

noncomputable def tick (s : Nat → Prop) (b : Nat) : Nat := by
  classical
  exact if s b then b+1 else b

theorem tickSafe (s : Nat → Prop) (b : Nat) (ok : ∀ i, packed s b i ↔ s i) :
    ∀ i, packed s (tick s b) i ↔ s i := by
  classical
  unfold tick
  split
  · exact advance s b ok (by assumption)
  · exact ok

theorem frontier (s : Nat → Nat → Prop) (b : Nat → Nat)
    (step : ∀ t, b (t+1) = tick (s t) (b t))
    (settle : ∀ i, ∃ t, ∀ u, t ≤ u → s u i) :
    ∀ n, ∃ t, ∀ u, t ≤ u → n ≤ b u := by
  classical
  have mono (t : Nat) : b t ≤ b (t+1) := by
    rw [step]
    unfold tick
    split
    · exact Nat.le_succ _
    · exact Nat.le_refl _
  intro n
  induction n with
  | zero => exact ⟨0,fun _ _ => Nat.zero_le _⟩
  | succ n ih =>
    obtain ⟨t,h⟩ := ih
    obtain ⟨v,k⟩ := settle n
    refine ⟨max t v + 1,?_⟩
    intro u le
    cases u with
    | zero => exact False.elim (Nat.not_succ_le_zero _ le)
    | succ u =>
      have a := Nat.le_of_succ_le_succ le
      have m := h u (Nat.le_trans (Nat.le_max_left _ _) a)
      rcases Nat.lt_or_eq_of_le m with l|e
      · exact Nat.le_trans l (mono u)
      · have z := k u (Nat.le_trans (Nat.le_max_right _ _) a)
        rw [step,← e]
        unfold tick
        rw [if_pos z]
        exact Nat.le_refl _

variable {A : Type}
def Fair (ready fire : A → Nat → Prop) :=
  ∀ a t, (∀ u, t ≤ u → ready a u) → ∃ u, t ≤ u ∧ fire a u

theorem fairDrain (rank : Nat → Nat) (ready fire : A → Nat → Prop)
    (mono : ∀ i j, i ≤ j → rank j ≤ rank i)
    (expose : ∀ t, rank t ≠ 0 → ∃ a, ∀ u, t ≤ u → rank u = rank t → ready a u)
    (work : ∀ a t, ready a t → fire a t → rank (t+1) < rank t)
    (fair : Fair ready fire) : ∃ t, ∀ u, t ≤ u → rank u = 0 := by
  apply (progressIff rank mono).mp
  intro t pos
  apply Classical.byContradiction
  intro no
  have flat (u : Nat) (h : t ≤ u) : rank u = rank t := by
    apply Nat.le_antisymm (mono t u h)
    apply Nat.le_of_not_lt
    intro d
    exact no ⟨u,Nat.lt_of_not_ge (fun k => Nat.not_lt_of_ge (mono u t k) d),d⟩
  obtain ⟨a,h⟩ := expose t pos
  obtain ⟨u,l,f⟩ := fair a t (fun v k => h v k (flat v k))
  exact no ⟨u+1,Nat.lt_succ_of_le l,Nat.lt_of_lt_of_le
    (work a u (h u l (flat u l)) f) (mono t u l)⟩

theorem eventualRun (rank : Nat → Nat) (ready fire : A → Nat → Prop) (runReady runFire : A → Nat → Prop) (runFair : Fair runReady runFire)
    (mono : ∀ i j, i ≤ j → rank j ≤ rank i)
    (expose : ∀ t, rank t ≠ 0 → ∃ a, ∀ u, t ≤ u → rank u = rank t → ready a u)
    (work : ∀ a t, ready a t → fire a t → rank (t+1) < rank t)
    (fair : Fair ready fire) (floor token : Nat → Nat) (done : Nat → Prop)
    (send : A) (available : ∀ t, rank t = 0 → ¬ done t → runReady send t)
    (auth : ∀ t, rank t = 0 → ¬ done t → floor t ≤ token t)
    (commit : ∀ t, runReady send t → runFire send t → floor t ≤ token t → done (t+1)) :
    ∃ t, done t := by
  obtain ⟨t,e⟩ := fairDrain rank ready fire mono expose work fair
  apply Classical.byContradiction
  intro no
  have r (v : Nat) (l : t ≤ v) := available v (e v l) (fun h => no ⟨v,h⟩)
  obtain ⟨v,l,f⟩ := runFair send t r
  exact no ⟨v+1,commit v (r v l) f (auth v (e v l) (fun h => no ⟨v,h⟩))⟩

theorem augmentLimit (gap phase : Nat → Nat) (ready fire : A → Nat → Prop)
    (mono : ∀ i j, i ≤ j → gap j ≤ gap i)
    (localMono : ∀ i j, i ≤ j → gap i = gap j → phase j ≤ phase i)
    (offer : ∀ t, gap t ≠ 0 → ∃ a, ∀ u, t ≤ u → gap u = gap t →
      phase u = phase t → ready a u)
    (work : ∀ a t, ready a t → fire a t →
      gap (t+1) < gap t ∨ phase (t+1) < phase t)
    (fair : Fair ready fire) : ∃ t, ∀ u, t ≤ u → gap u = 0 := by
  apply (progressIff gap mono).mp
  intro t pos
  apply Classical.byContradiction
  intro no
  have flat (u : Nat) (h : t ≤ u) : gap u = gap t := by
    apply Nat.le_antisymm (mono t u h)
    apply Nat.le_of_not_lt
    intro d
    exact no ⟨u,Nat.lt_of_not_ge (fun k => Nat.not_lt_of_ge (mono u t k) d),d⟩
  have aux : ∀ n u, t ≤ u → phase u ≤ n → False := by
    intro n
    induction n with
    | zero =>
      intro u l h
      obtain ⟨a,k⟩ := offer u (fun e => pos ((flat u l).symm.trans e))
      have r (v : Nat) (m : u ≤ v) : ready a v := by
        have e := (flat v (Nat.le_trans l m)).trans (flat u l).symm
        exact k v m e (Nat.le_antisymm (localMono u v m e.symm) (Nat.le_trans h (Nat.zero_le _)))
      obtain ⟨v,m,f⟩ := fair a u r
      have vl := Nat.le_trans l m
      have d := localMono u v m ((flat u l).trans (flat v vl).symm)
      rcases work a v (r v m) f with b|b
      · exact no ⟨v+1,Nat.lt_succ_of_le vl,Nat.lt_of_lt_of_le b (mono t v vl)⟩
      · exact Nat.not_lt_zero _ (Nat.lt_of_lt_of_le b (Nat.le_trans d h))
    | succ n ih =>
      intro u l h
      obtain ⟨a,k⟩ := offer u (fun e => pos ((flat u l).symm.trans e))
      have r (v : Nat) (m : u ≤ v) : ready a v := by
        have e := (flat v (Nat.le_trans l m)).trans (flat u l).symm
        apply k v m e
        apply Nat.le_antisymm (localMono u v m e.symm)
        exact Nat.le_of_not_lt (fun d => ih v (Nat.le_trans l m)
          (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le d h)))
      obtain ⟨v,m,f⟩ := fair a u r
      have vl := Nat.le_trans l m
      have d := localMono u v m ((flat u l).trans (flat v vl).symm)
      rcases work a v (r v m) f with b|b
      · exact no ⟨v+1,Nat.lt_succ_of_le vl,Nat.lt_of_lt_of_le b (mono t v vl)⟩
      · exact ih (v+1) (Nat.le_trans vl (Nat.le_succ _))
          (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le b (Nat.le_trans d h)))
  exact aux (phase t) t (Nat.le_refl _) (Nat.le_refl _)

#print axioms safeExpiry
#print axioms tickSafe
#print axioms frontier
#print axioms fairDrain
#print axioms eventualRun
#print axioms augmentLimit
end R85CM
