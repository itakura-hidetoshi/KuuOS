import R85CN
open R85CJ R85CK R85CL R85CM R85CN
namespace R85CO
variable {V : Type}

def Eligible (closed : Nat → Prop) (votes : Nat → Option Bool) (k : Nat) (b : Bool) :=
  ¬ closed k ∧ (votes k = none ∨ votes k = some b)

def prune (n : Nat) (votes : Nat → Option Bool) (k : Nat) :=
  if k < n then none else votes k

theorem pruneExact (C : Nat → Prop) (n : Nat) (v : Nat → Option Bool)
    (cert : ∀ k, k < n → C k) (k : Nat) (b : Bool) :
    Eligible (packed C n) (prune n v) k b ↔ Eligible C v k b := by
  unfold Eligible
  rw [(prefixIff C n).mpr cert k]
  by_cases h : k < n
  · simp [cert k h]
  · rw [prune,if_neg h]

theorem voteLoss (C : Nat → Prop) (n k : Nat) (v : Nat → Option Bool)
    (gap : ¬ C k) (h : k < n) (b : Bool) (conflict : v k = some (!b)) :
    Eligible (packed C n) (prune n v) k b = False ∧
    Eligible C (prune n v) k b ∧ ¬ Eligible C v k b := by
  refine ⟨propext ⟨fun e => e.1 (Or.inl h),False.elim⟩,⟨gap,Or.inl (if_pos h)⟩,?_⟩
  cases b <;> simp [Eligible,conflict]

def Extends (oldC newC : Nat → Prop) (oldV newV : Nat → Option Bool) :=
  (∀ k, oldC k → newC k) ∧
  (∀ k b, oldV k = some b → newC k ∨ newV k = some b)

theorem transferIff (C D : Nat → Prop) (v w : Nat → Option Bool) :
    Extends C D v w ↔ ∀ k b, Eligible D w k b → Eligible C v k b := by
  constructor
  · rintro ⟨c,d⟩ k b ⟨live,h⟩
    refine ⟨fun x => live (c k x),?_⟩
    cases e : v k with
    | none => exact Or.inl rfl
    | some a =>
      have s := (d k a e).resolve_left live
      rw [s] at h
      exact Or.inr (h.resolve_left (by intro z; cases z))
  · intro keep
    constructor
    · intro k e
      apply Classical.byContradiction
      intro live
      cases h : w k with
      | none => exact (keep k true ⟨live,Or.inl h⟩).1 e
      | some b => exact (keep k b ⟨live,Or.inr h⟩).1 e
    · intro k b h
      by_cases d : D k
      · exact Or.inl d
      right
      cases e : w k with
      | none =>
        have f := (keep k (!b) ⟨d,Or.inl e⟩).2
        cases b <;> simp [h] at f
      | some a =>
        have f := (keep k a ⟨d,Or.inr e⟩).2
        rw [h] at f
        exact (f.resolve_left (by intro z; cases z)).symm

theorem transferComp (C D E : Nat → Prop) (u v w : Nat → Option Bool)
    (a : Extends C D u v) (b : Extends D E v w) : Extends C E u w :=
  (transferIff _ _ _ _).mpr (fun k x h =>
    (transferIff _ _ _ _).mp a k x ((transferIff _ _ _ _).mp b k x h))

theorem migrated (F G : (V → Prop) → Prop) (K : V → Prop) (h : Bridge F G K)
    (v w : V → Nat → Option Bool) (C D : V → Nat → Prop)
    (m : ∀ i, K i → Extends (C i) (D i) (v i) (w i))
    (s t : V → Prop) (a : F s) (b : G t) (k : Nat) (x y : Bool)
    (before : ∀ i, s i → v i k = some x)
    (after : ∀ i, t i → Eligible (D i) (w i) k y) : x = y := by
  obtain ⟨i,p,q,r⟩ := h s t a b
  have e := ((transferIff _ _ _ _).mp (m i r) k y (after i q)).2
  rw [before i p] at e
  exact Option.some.inj (e.resolve_left (by intro z; cases z))

variable {A : Type}
structure Job (A : Type) where
  todo : List A
  fuel : Nat

def rank (j : Job A) := j.todo.length + j.fuel

inductive Action : Job A → Job A → Prop where
  | consume (a : A) (xs : List A) (n : Nat) : Action ⟨a::xs,n⟩ ⟨xs,n⟩
  | restart (xs ys : List A) (n : Nat) :
      Action ⟨xs,ys.length + n + 1⟩ ⟨ys,n⟩

theorem dropRank {j k : Job A} (e : Action j k) : rank k < rank j := by
  cases e with
  | consume a xs n =>
    simp only [rank,List.length_cons,Nat.succ_add]
    exact Nat.lt_succ_self _
  | restart xs ys n =>
    exact Nat.lt_of_lt_of_le (Nat.lt_succ_self (ys.length + n)) (Nat.le_add_left _ _)

def active (gap : Nat → Nat) (j : Nat → Job A) (a : A) (t : Nat) :=
  gap t ≠ 0 ∧ ∃ xs, (j t).todo = a::xs

private theorem leByEq {i j : Nat} (e : i = j) : i ≤ j := by
  subst j
  exact Nat.le_refl _

theorem retryLimit (gap : Nat → Nat) (j : Nat → Job A)
    (present : ∀ t, gap t ≠ 0 → (j t).todo ≠ [])
    (step : ∀ t, gap (t+1) < gap t ∨
      (gap (t+1) = gap t ∧ (j (t+1) = j t ∨ Action (j t) (j (t+1)))))
    (fair : Fair (active gap j) (fun _ t => (gap (t+1),j (t+1)) ≠ (gap t,j t))) :
    ∃ t, ∀ u, t ≤ u → gap u = 0 := by
  have seg (t u : Nat) (le : t ≤ u) :
      gap u < gap t ∨ (gap u = gap t ∧ (j u = j t ∨ rank (j u) < rank (j t))) := by
    induction le with
    | refl => exact Or.inr ⟨rfl,Or.inl rfl⟩
    | @step v _ ih =>
      rcases step v with d|⟨e,c⟩
      · left
        rcases ih with l|⟨eq,_⟩
        · exact Nat.lt_trans d l
        · rw [eq] at d
          exact d
      rcases ih with d|⟨f,h⟩
      · exact Or.inl (by rw [e]; exact d)
      refine Or.inr ⟨e.trans f,?_⟩
      rcases c with eq|a
      · rw [eq]
        exact h
      right
      have l := dropRank a
      rcases h with eq|m
      · rw [eq] at l
        exact l
      · exact Nat.lt_trans l m
  refine augmentLimit gap (fun t => rank (j t)) (active gap j) _ ?_ ?_ ?_ ?_ fair
  · intro t u le
    rcases seg t u le with h|h
    · exact Nat.le_of_lt h
    · exact leByEq h.1
  · intro t u le eq
    rcases seg t u le with l|⟨_,e⟩
    · exact False.elim ((Nat.ne_of_lt l) eq.symm)
    rcases e with e|e
    · exact leByEq (congrArg rank e)
    · exact Nat.le_of_lt e
  · intro t nz
    cases e : (j t).todo with
    | nil => exact False.elim (present t nz e)
    | cons a xs =>
      refine ⟨a,?_⟩
      intro u le eq len
      refine ⟨fun z => nz (eq.symm.trans z),xs,?_⟩
      rcases seg t u le with l|⟨_,k⟩
      · exact False.elim ((Nat.ne_of_lt l) eq)
      rw [k.resolve_right (fun d => (Nat.ne_of_lt d) len)]
      exact e
  · intro a t _ move
    rcases step t with d|⟨e,c⟩
    · exact Or.inl d
    rcases c with h|act
    · exact False.elim (move (by rw [e,h]))
    · exact Or.inr (dropRank act)

#print axioms pruneExact
#print axioms voteLoss
#print axioms transferIff
#print axioms transferComp
#print axioms migrated
#print axioms dropRank
#print axioms retryLimit
end R85CO
