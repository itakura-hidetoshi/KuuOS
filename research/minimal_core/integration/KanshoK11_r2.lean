import K10Pressure
open KanshoK8 KanshoK9 KanshoK10
namespace K11
set_option autoImplicit false
set_option maxHeartbeats 16000000

section Purpose
variable {X : Type} (r : X) (lo hi : X → X → Prop)
def ask (x : X) := investigate (completion lo hi) (fun _ => ())
  (fun e a => a ↔ Reached e r x) ()

theorem emergent (h : ∀ a b, lo a b → hi a b) (x : X) :
    ask r lo hi x ↔ Reached hi r x ∧ ¬ Reached lo r x := by
  have k := extremes r lo hi h x
  have low : completion lo hi lo := ⟨fun _ _ v => v,h⟩
  have high : completion lo hi hi := ⟨h,fun _ _ v => v⟩
  constructor
  · intro a
    constructor
    · by_contra no
      apply a.1.2
      exact ⟨False,fun e he _ => ⟨False.elim,fun p => no (k.1.mp ⟨e,he,p⟩)⟩⟩
    · intro yes
      exact a.1.2 ⟨True,fun e he _ => ⟨fun _ => k.2.mpr yes e he,fun _ => trivial⟩⟩
  · rintro ⟨yes,no⟩
    refine ⟨⟨⟨lo,low,rfl⟩,?_⟩,fun _ _ _ => ⟨_,Iff.rfl⟩⟩
    rintro ⟨a,h0⟩
    exact no ((h0 lo low rfl).mp ((h0 hi high rfl).mpr yes))

theorem observer {Z : Type} (x : X) (need : ask r lo hi x)
    (read : (X → X → Prop) → Z) (act : Z → Prop)
    (ok : ∀ e, completion lo hi e → (act (read e) ↔ Reached e r x)) :
    ∃ e f, completion lo hi e ∧ completion lo hi f ∧ read e ≠ read f := by
  obtain ⟨e,f,a,b,_,_,d⟩ := mustRefine (completion lo hi) (fun _ => ())
    (fun e a => a ↔ Reached e r x) () need read act ok
  exact ⟨e,f,a,b,d⟩

theorem hidden {Q A : Type} (h : ∀ a b, lo a b → hi a b)
    (x : X) (need : ask r lo hi x) (reply : (X → X → Prop) → Q → A)
    (same : ∀ q, reply hi q = reply lo q) :
    ¬ ∃ d : (Q → A) → Prop, ∀ e, d (reply e) = Reached e r x := by
  obtain ⟨a,b⟩ := (emergent r lo hi h x).mp need
  exact unavoidable (fun e y => Reached e r y) reply hi lo x same a b

theorem settled (h : ∀ a b, lo a b → hi a b) :
    stop (fun e => Reached e r) (completion lo hi) (Reached lo r) ↔
      ∀ x, ¬ ask r lo hi x := by
  rw [stopGraph r lo hi h]
  constructor
  · intro eq x need
    obtain ⟨a,b⟩ := (emergent r lo hi h x).mp need
    exact b (Eq.mpr (congrFun eq x) a)
  · intro no
    funext x
    apply propext
    refine ⟨reachableMono r lo hi h x,?_⟩
    intro yes
    by_contra off
    exact no x ((emergent r lo hi h x).mpr ⟨yes,off⟩)

variable (L H : Nat → X → X → Prop)
theorem localRetire (region : List X)
    (valid : ∀ t a b, L t a b → H t a b)
    (narrow : ∀ t u, t ≤ u → ∀ x, x ∈ region →
      (Reached (L t) r x → Reached (L u) r x) ∧ (Reached (H u) r x → Reached (H t) r x))
    (resolves : ∀ x ∈ region, ∃ t, Reached (L t) r x ∨ ¬ Reached (H t) r x) :
    ∃ N, ∀ t, N ≤ t → ∀ x ∈ region, ¬ ask r (L t) (H t) x := by
  let doneAt := fun t x => x ∈ region ∧ (Reached (L t) r x ∨ ¬ Reached (H t) r x)
  have inc : ∀ t u, t ≤ u → ∀ x, doneAt t x → doneAt u x := by
    rintro t u le x ⟨mem,d⟩
    have p := narrow t u le x mem
    exact ⟨mem,d.imp p.1 (fun no yes => no (p.2 yes))⟩
  have each : ∀ x ∈ region, ∃ t, doneAt t x := by
    intro x m
    obtain ⟨t,h⟩ := resolves x m
    exact ⟨t,m,h⟩
  obtain ⟨N,atN⟩ := uniform doneAt region inc each
  refine ⟨N,?_⟩
  intro t le x m need
  obtain ⟨a,b⟩ := (emergent r _ _ (valid t) x).mp need
  exact (inc N t le x (atN x m)).2.elim b (fun no => no a)

theorem reopenAt (t u : Nat) (x : X) (valid : ∀ a b, L u a b → H u a b)
    (old : ¬ Reached (H t) r x) (new : Reached (H u) r x) (missing : ¬ Reached (L u) r x) :
    H t ≠ H u ∧ ask r (L u) (H u) x :=
  ⟨fun eq => old (by rw [eq]; exact new),(emergent r _ _ valid x).mpr ⟨new,missing⟩⟩
end Purpose

section Delay
-- A variable modulus is synchronized on both sides for each delivery.
-- Without a certified age bound, falling back to the full birth time is essential here.
def matched (t i bound : Nat) := t % (bound+1) = i % (bound+1)
theorem eventualSync (b age : Nat → Nat) (D N : Nat)
    (enough : ∀ t, N ≤ t → age t ≤ D)
    (raised : ∀ t, N ≤ t → D ≤ b t) :
    ∀ t, N ≤ t → (matched (t+age t) t (b t) ↔ age t = 0) :=
  fun t h => K10Delay.window t (age t) (b t+1)
    (Nat.lt_succ_of_le (Nat.le_trans (enough t h) (raised t h)))

theorem growing (age : Nat → Nat) (D : Nat) (bound : ∀ t, age t ≤ D) :
    ∃ N, ∀ t, N ≤ t → (matched (t+age t) t t ↔ age t = 0) :=
  ⟨D,eventualSync id age D D (fun t _ => bound t) (fun _ h => h)⟩

theorem noForecast (b : Nat → Nat) (t : Nat) :
    ∃ d, 0 < d ∧ matched (t+d) t (b t) := by
  refine ⟨b t+1,by omega,?_⟩
  unfold matched
  exact Nat.add_mod_right t (b t+1)

theorem noFiniteUniversal (k : Nat) : ¬ ∀ D, K10Delay.Reliable D k :=
  fun all => K10Delay.finiteLimit k (all k)
end Delay

section Cost
open KanshoK10
-- Each component may add a nonnegative running overhead, plus an asymmetric switch charge.
def bill (z : Bill) (enter leave : Nat) (x r p y : Bool) : Bill :=
  let b := bill10 x r p y
  ⟨b.inspect+z.inspect,b.retain+z.retain,b.drop+z.drop,
   b.acquire+z.acquire,b.send+z.send,b.act+z.act+
     (if x then (if p then 0 else leave) else (if p then enter else 0))⟩

def delta (leave : Nat) (x : Bool) := if x then leave else 3
def abandon (_ _ : Bool) := false

theorem upperCost (z : Bill) (enter leave : Nat) :
    upper 1 volume requests can update (bill z enter leave) 1 (6+price z) (delta leave) abandon := by
  intro x _ r _
  refine ⟨trivial,⟨_,rfl⟩,?_⟩
  intro t ht
  have same : t = false := ht
  subst t
  cases x <;> cases r <;> simp [volume,price,bill,delta,abandon,bill10] <;> omega

theorem lowerCost (z : Bill) (enter leave : Nat) :
    lower 1 volume requests can update (bill z enter leave) 1 (6+price z) bias10 := by
  intro x _
  refine ⟨!x,trivial,?_⟩
  intro p _ _
  refine ⟨p,rfl,?_⟩
  cases x <;> cases p <;> simp [price,bill,bias10,bill10] <;> omega

theorem exactCost (z : Bill) (enter leave : Nat) (s : Bool) :
    rate 1 volume requests can update (bill z enter leave) 1 s (6+price z) ∧
    ∀ g, rate 1 volume requests can update (bill z enter leave) 1 s g → 6+price z ≤ g := by
  constructor
  · refine ⟨delta leave s,?_⟩
    intro n
    obtain ⟨b,h,k⟩ := allPrefixes 1 volume requests can update (bill z enter leave) 1
      (6+price z) (delta leave) abandon (by decide) (upperCost z enter leave) n s (by cases s <;> decide)
    exact ⟨b,soundPolicy _ _ _ _ _ _ _ _ _ _ h,k⟩
  · rintro g ⟨C,all⟩
    obtain ⟨b,w,bound⟩ := all (C+4)
    have h := forceBound 1 volume requests can update (bill z enter leave) 1
      (6+price z) bias10 (lowerCost z enter leave) 3 (by intro x _; cases x <;> decide) (C+4) s b w
    by_contra bad
    have lt : g+1 ≤ 6+price z := by omega
    have m := Nat.mul_le_mul_left (C+4) lt
    rw [Nat.mul_add,Nat.mul_one] at m
    omega
end Cost

section Rules
variable {A : Type} (loss : A → Nat)
def choose : A → List A → A
  | a, [] => a
  | a, b::xs => choose (if loss b < loss a then b else a) xs

theorem minimum (a : A) (xs : List A) :
    choose loss a xs ∈ a::xs ∧ ∀ b ∈ a::xs, loss (choose loss a xs) ≤ loss b := by
  induction xs generalizing a with
  | nil =>
    refine ⟨List.mem_singleton.mpr rfl,?_⟩
    intro b h
    rw [List.mem_singleton.mp h,choose]
  | cons b xs ih =>
    let k := if loss b < loss a then b else a
    have ka : loss k ≤ loss a := by unfold k; split <;> omega
    have kb : loss k ≤ loss b := by unfold k; split <;> omega
    obtain ⟨mem,low⟩ := ih k
    rw [choose]
    constructor
    · rcases List.mem_cons.mp mem with eq|tail
      · change choose loss k xs ∈ a::b::xs
        rw [eq]
        unfold k
        split <;> simp
      · exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ tail)
    · intro c hc
      have le := low k (List.mem_cons_self ..)
      rcases List.mem_cons.mp hc with e|t
      · subst c
        exact Nat.le_trans le ka
      rcases List.mem_cons.mp t with e|u
      · subst c
        exact Nat.le_trans le kb
      exact low c (List.mem_cons_of_mem _ u)

-- Every finite history threshold has the same action trace as an observed cut.
def boundary (xs : List Nat) (t : Nat) : Nat :=
  xs.foldr (fun x b => if x < t then max (x+1) b else b) 0

theorem cuts (xs : List Nat) (t : Nat) :
    (boundary xs t = 0 ∨ ∃ x ∈ xs, boundary xs t = x+1) ∧
    boundary xs t ≤ t ∧ ∀ x ∈ xs, (boundary xs t ≤ x ↔ t ≤ x) := by
  induction xs with
  | nil => exact ⟨Or.inl rfl,Nat.zero_le _,by simp⟩
  | cons a xs ih =>
    obtain ⟨old,le,sep⟩ := ih
    have e : boundary (a::xs) t = if a < t then max (a+1) (boundary xs t) else boundary xs t := rfl
    rw [e]
    have small : (if a < t then max (a+1) (boundary xs t) else boundary xs t) ≤ t := by split <;> omega
    refine ⟨?_,small,?_⟩
    · by_cases fresh : a < t ∧ boundary xs t ≤ a+1
      · exact Or.inr ⟨a,List.mem_cons_self ..,by split <;> omega⟩
      have same : (if a < t then max (a+1) (boundary xs t) else boundary xs t) = boundary xs t := by
        split <;> omega
      rw [same]
      rcases old with z|⟨x,h,k⟩
      · exact Or.inl z
      · exact Or.inr ⟨x,List.mem_cons_of_mem _ h,k⟩
    · intro x hx
      rcases List.mem_cons.mp hx with eq|tail
      · subst x
        split <;> omega
      · have k := sep x tail
        split <;> omega

open Kuu.F112.Physical KanshoK3
theorem reviewBarrier (env : Env) (p : Polygon) (l : List Step) (h : l ∈ k8Branches env p [true])
    (a : A) (xs : List A) (direction : A → Bool) :
    ∃ b : Bool, l ∈ k8Branches env p [b] ∧ direction (choose loss a xs) ≠ b := by
  obtain ⟨_,b,hb,bad⟩ := K10Delay.freshConflict env p l h 0 0 0 (by decide) rfl
    (fun _ _ => direction (choose loss a xs))
  exact ⟨b,hb,bad⟩
end Rules
section Meta
variable {X Q A : Type} (present : X → Prop) (pool : X → Prop)
    (reply : X → Q → A) (actual : X)
def resolves (q : Q) := ∀ w, learn reply actual pool q w → (present w ↔ present actual)
theorem bornIff (q : Q) :
    ¬ resolves present pool reply actual q ↔
      ∃ w, pool w ∧ reply w q = reply actual q ∧ ¬ (present w ↔ present actual) := by
  constructor
  · intro h
    by_contra no
    apply h
    intro w k
    by_contra bad
    exact no ⟨w,k.1,k.2,bad⟩
  · rintro ⟨w,v,e,bad⟩ ok
    exact bad (ok w ⟨v,e⟩)

-- The next objective is induced by the first observer's residual fibre.
theorem secondOrder (q : Q) (live : pool actual) :
    investigate (learn reply actual pool q) (fun _ => ()) (fun x b => b ↔ present x) () ↔
      ¬ resolves present pool reply actual q := by
  have keep : learn reply actual pool q actual := ⟨live,rfl⟩
  constructor
  · intro need solved
    exact need.1.2 ⟨present actual,fun w k _ => (solved w k).symm⟩
  · intro bad
    refine ⟨⟨⟨actual,keep,rfl⟩,?_⟩,fun _ _ _ => ⟨_,Iff.rfl⟩⟩
    rintro ⟨b,h⟩
    exact bad (fun w k => (h w k rfl).symm.trans (h actual keep rfl))

theorem nextObserver (q : Q) (live : pool actual)
    (need : ¬ resolves present pool reply actual q)
    (separates : ∀ x, pool x → ¬ (present x ↔ present actual) →
      ∃ u, reply x u ≠ reply actual u) :
    ∃ u w, u ≠ q ∧ learn reply actual pool q w ∧
      ¬ learn reply actual (learn reply actual pool q) u w ∧
      learn reply actual (learn reply actual pool q) u actual := by
  obtain ⟨w,h,e,off⟩ := (bornIff present pool reply actual q).mp need
  obtain ⟨u,ne⟩ := separates w h off
  exact ⟨u,w,fun eq => ne (by rw [eq];exact e),⟨h,e⟩,
    fun k => ne k.2,⟨live,rfl⟩,rfl⟩
end Meta

def envelope (age : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => max (envelope age n) (age n)

theorem boundedMistakes (age : Nat → Nat) (D : Nat) (bound : ∀ n, age n ≤ D) :
    ∃ N, ∀ t, N ≤ t → (matched (t+age t) t (envelope age t) ↔ age t = 0) := by
  have mono : ∀ i j, i ≤ j → envelope age i ≤ envelope age j := by
    intro i j h
    induction h with
    | refl => exact Nat.le_refl _
    | step _ ih => rw [envelope age (_+1)]; exact Nat.le_trans ih (Nat.le_max_left _ _)
  have lemma0 : ∀ k, (∀ n, age n ≤ k) → ∃ N, ∀ t, N ≤ t → age t ≤ envelope age t := by
    intro k
    induction k with
    | zero => intro h; exact ⟨0,fun t _ => Nat.le_trans (h t) (Nat.zero_le _)⟩
    | succ k ih =>
      intro h
      by_cases hit : ∃ n, age n = k+1
      · obtain ⟨n,e⟩ := hit
        refine ⟨n+1,?_⟩
        intro t le
        apply Nat.le_trans _ (mono (n+1) t le)
        rw [envelope,e]
        exact Nat.le_trans (h t) (Nat.le_max_right _ _)
      · apply ih
        intro t
        have ne : age t ≠ k+1 := fun eq => hit ⟨t,eq⟩
        have := h t
        omega
  obtain ⟨N,ok⟩ := lemma0 D bound
  exact ⟨N,fun t h => K10Delay.window t (age t) _ (Nat.lt_succ_of_le (ok t h))⟩

end K11

#print axioms K11.emergent
#print axioms K11.observer
#print axioms K11.hidden
#print axioms K11.settled
#print axioms K11.localRetire
#print axioms K11.reopenAt
#print axioms K11.eventualSync
#print axioms K11.growing
#print axioms K11.noForecast
#print axioms K11.noFiniteUniversal
#print axioms K11.upperCost
#print axioms K11.lowerCost
#print axioms K11.exactCost
#print axioms K11.minimum
#print axioms K11.cuts
#print axioms K11.reviewBarrier
#print axioms K11.bornIff
#print axioms K11.secondOrder
#print axioms K11.nextObserver
#print axioms K11.boundedMistakes
