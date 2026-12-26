import R85CM
open R85CJ R85CK R85CL R85CM
namespace R85CN
variable {V : Type}
theorem distributedExpiry (F G : (V → Prop) → Prop) (K : V → Prop)
    (bridge : Bridge F G K) (vote : Nat → Nat → V → Bool)
    (keep : ∀ t u i, t ≤ u → ∀ v, K v → vote t i v = vote u i v)
    (done : Nat → Nat → Prop) (t b : Nat)
    (full : ∀ i, i < b → done t i ∨ Grant F (vote t i) false)
    (u i : Nat) (le : t ≤ u) (issued : Grant G (vote u i) true) :
    packed (fun j => done t j ∨ Grant F (vote t j) false) b i → done t i := by
  refine safeExpiry done (fun s j => Grant F (vote s j) false)
    (fun s j => Grant G (vote s j) true) ?_ t b full u i le issued
  intro s j closed v h yes
  have bad := (bridgeIff F G K).mp bridge _ _ (keep s v j h) false true closed yes
  cases bad

theorem reacquire (members : List V) (ready reply cached : V → Nat → Prop)
    (fair : Fair ready reply) (restart : Nat)
    (online : ∀ v, v ∈ members → ∀ t, restart ≤ t → ready v t)
    (persist : ∀ v t, restart ≤ t → reply v t → ∀ u, t < u → cached v u) :
    ∃ t, restart ≤ t ∧ ∀ u, t ≤ u → ∀ v, v ∈ members → cached v u := by
  induction members with
  | nil => exact ⟨restart,Nat.le_refl _,fun _ _ v h => by cases h⟩
  | cons v vs ih =>
    obtain ⟨a,l,h⟩ := ih (fun w e => online w (List.mem_cons.mpr (Or.inr e)))
    obtain ⟨b,lb,f⟩ := fair v restart (online v (by simp))
    refine ⟨max a (b+1),Nat.le_trans l (Nat.le_max_left _ _),?_⟩
    intro u m w e
    rcases List.mem_cons.mp e with eq|mem
    · subst w
      exact persist v b lb f u (Nat.le_trans (Nat.le_max_right _ _) m)
    · exact h u (Nat.le_trans (Nat.le_max_left _ _) m) w mem

theorem executeAfter (F : (V → Prop) → Prop) (members : List V)
    (quorum : F (fun v => v ∈ members)) (ready reply : V → Nat → Prop)
    (cached : V → Nat → Bool) (fair : Fair ready reply) (restart : Nat)
    (online : ∀ v, v ∈ members → ∀ t, restart ≤ t → ready v t)
    (persist : ∀ v t, restart ≤ t → reply v t → ∀ u, t < u → cached v u = true)
    (run : Unit → Nat → Prop)
    (scheduler : Fair (fun _ t => Grant F (fun v => cached v t) true) run) :
    ∃ u, restart ≤ u ∧ run () u := by
  obtain ⟨t,l,k⟩ := reacquire members ready reply (fun v u => cached v u = true)
    fair restart online persist
  obtain ⟨u,m,e⟩ := scheduler () t (fun v h => ⟨_,quorum,k v h⟩)
  exact ⟨u,Nat.le_trans l m,e⟩

variable {A : Type}
def headReady (g : Nat → Nat) (todo : Nat → List A) (a : A) (t : Nat) :=
  g t ≠ 0 ∧ ∃ rest, todo t = a :: rest

inductive Step : Nat → List A → Nat → List A → Prop where
  | wait (n xs) : Step n xs n xs
  | pop (n a xs) : Step n (a::xs) n xs
  | commit (n a ys) : Step (n+1) [a] n ys

private theorem leEq {i j : Nat} (e : i = j) : i ≤ j := by
  subst j
  exact Nat.le_refl _

theorem segment (g : Nat → Nat) (todo : Nat → List A)
    (step : ∀ t, Step (g t) (todo t) (g (t+1)) (todo (t+1))) (i j : Nat) (le : i ≤ j) :
    g j < g i ∨ (g j = g i ∧ (todo j = todo i ∨ (todo j).length < (todo i).length)) := by
  induction le with
  | refl => exact Or.inr ⟨rfl,Or.inl rfl⟩
  | @step j _ ih =>
    have aux {m n : Nat} {xs ys : List A} (e : Step m xs n ys) :
        n < m ∨ (n = m ∧ (ys = xs ∨ ys.length < xs.length)) := by
      cases e with
      | wait => exact Or.inr ⟨rfl,Or.inl rfl⟩
      | pop => exact Or.inr ⟨rfl,Or.inr (Nat.lt_succ_self _)⟩
      | commit => exact Or.inl (Nat.lt_succ_self _)
    rcases aux (step j) with d|⟨e,c⟩
    · exact Or.inl (Nat.lt_of_lt_of_le d (ih.elim Nat.le_of_lt (fun z => leEq z.1)))
    rcases ih with d|⟨f,h⟩
    · exact Or.inl (by rw [e]; exact d)
    refine Or.inr ⟨e.trans f,?_⟩
    rcases c with eq|l
    · rw [eq]
      exact h
    rcases h with eq|m
    · rw [eq] at l
      exact Or.inr l
    · exact Or.inr (Nat.lt_trans l m)

theorem orderedLimit (g : Nat → Nat) (todo : Nat → List A)
    (step : ∀ t, Step (g t) (todo t) (g (t+1)) (todo (t+1)))
    (present : ∀ t, g t ≠ 0 → todo t ≠ [])
    (fair : Fair (headReady g todo) (fun _ t => (g (t+1),todo (t+1)) ≠ (g t,todo t))) :
    ∃ t, ∀ u, t ≤ u → g u = 0 := by
  refine augmentLimit g (fun t => (todo t).length) (headReady g todo) _ ?_ ?_ ?_ ?_ fair
  · intro i j h
    exact (segment g todo step i j h).elim Nat.le_of_lt (fun e => leEq e.1)
  · intro i j h eq
    rcases segment g todo step i j h with l|⟨_,e⟩
    · exact False.elim ((Nat.ne_of_lt l) eq.symm)
    exact e.elim (fun k => leEq (congrArg List.length k)) Nat.le_of_lt
  · intro t nz
    cases e : todo t with
    | nil => exact False.elim (present t nz e)
    | cons a xs =>
      refine ⟨a,?_⟩
      intro u le eq len
      refine ⟨fun z => nz (eq.symm.trans z),xs,?_⟩
      rcases segment g todo step t u le with l|⟨_,k⟩
      · exact False.elim ((Nat.ne_of_lt l) eq)
      exact k.elim (fun h => h.trans e) (fun l => False.elim ((Nat.ne_of_lt l) len))
  · intro a t _ moved
    rcases segment g todo step t (t+1) (Nat.le_succ _) with l|⟨e,k⟩
    · exact Or.inl l
    rcases k with h|h
    · exact False.elim (moved (by rw [e,h]))
    · exact Or.inr h

#print axioms distributedExpiry
#print axioms reacquire
#print axioms executeAfter
#print axioms segment
#print axioms orderedLimit
end R85CN
