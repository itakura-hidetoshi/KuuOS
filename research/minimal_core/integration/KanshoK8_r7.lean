import KanshoK7
open KanshoK5 KanshoK6 Kuu.F112.Physical
namespace KanshoK8
set_option autoImplicit false
set_option maxHeartbeats 12000000
noncomputable section

section Emerging
variable {X Y : Type} (view : X → Y) (edge : X → X → Prop)
def enabled (x : X) := ∃ y, edge x y ∨ edge y x
abbrev Token := {v : Y // ∃ x, enabled edge x ∧ view x = v}
def rule (v w : Y) := ∃ x y, edge x y ∧ view x = v ∧ view y = w

theorem grounded (v w : Y) (e : rule view edge v w) :
    (∃ x, enabled edge x ∧ view x = v) ∧ ∃ y, enabled edge y ∧ view y = w := by
  obtain ⟨x,y,h,i,j⟩ := e
  exact ⟨⟨x,⟨y,Or.inl h⟩,i⟩,y,⟨x,Or.inr h⟩,j⟩

def future : Nat → X → List Y → Prop
  | 0, x, l => enabled edge x ∧ l = [view x]
  | n+1, x, l => ∃ y t, edge x y ∧ future n y t ∧ l = view x :: t

def motive (n : Nat) (l : List Y) :=
  ∃ x y, enabled edge x ∧ enabled edge y ∧ view x = view y ∧
    future view edge n x l ∧ ¬ future view edge n y l

abbrev Goal (n : Nat) := {l // motive view edge n l}
def answer (n : Nat) (x : X) (g : Goal view edge n) := future view edge n x g.val

theorem beyondImmediate (l : List Y) : ¬ motive view edge 0 l := by
  rintro ⟨x,y,_,hy,h,hx,off⟩
  exact off ⟨hy,hx.2.trans (congrArg (fun z => [z]) h)⟩

theorem noExternalGoal (n : Nat) (g : Goal view edge n) :
    ∃ x y, view x = view y ∧ answer view edge n x g ∧ ¬ answer view edge n y g := by
  obtain ⟨x,y,_,_,e,h,k⟩ := g.property
  exact ⟨x,y,e,h,k⟩

theorem enough (n : Nat) (x y : X) (hx : enabled edge x) (hy : enabled edge y)
    (same : view x = view y) :
    (∀ g, answer view edge n x g ↔ answer view edge n y g) ↔
      ∀ l, future view edge n x l ↔ future view edge n y l := by
  constructor
  · intro h l
    constructor
    · intro a
      by_contra b
      exact b ((h ⟨l,x,y,hx,hy,same,a,b⟩).mp a)
    · intro b
      by_contra a
      exact a ((h ⟨l,y,x,hy,hx,same.symm,b,a⟩).mpr b)
  · exact fun h g => h g.val

theorem noPost (n : Nat) (g : Goal view edge n) {Z : Type} (post : Y → Z) :
    ¬ ∃ dec : Z → Prop, ∀ x, dec (post (view x)) = answer view edge n x g := by
  obtain ⟨x,y,e,h,k⟩ := noExternalGoal view edge n g
  exact R85CT.noGo view (fun x => answer view edge n x g) x y e (fun eq => k (Eq.mp eq h)) post

theorem expand (n : Nat) (x : X) (l : List Y) (h : future view edge (n+1) x l) :
    ∃ y t, rule view edge (view x) (view y) ∧ future view edge n y t ∧ l = view x :: t := by
  obtain ⟨y,t,e,u,d⟩ := h
  exact ⟨y,t,⟨x,y,e,rfl,rfl⟩,u,d⟩
end Emerging

section Actual
variable (s : KanshoK3.Env) (r : Polygon)
def grows (x y : KanshoK4.Paths s r) :=
  ∃ t : KanshoK3.Paths s r, y.val = x.val ++ KanshoK4.three t.val

theorem hasExtension (x : KanshoK4.Paths s r) (t : KanshoK3.Paths s r) :
    ∃ y, grows s r x y := by
  have h := KanshoK4.triangleValid s r t
  have on := x.property.2
  have live := h.2
  have ok : KanshoK4.up s (x.val ++ KanshoK4.three t.val) = true := by
    unfold KanshoK4.up at on live ⊢
    simp only [List.all_append,on,live,Bool.true_and]
  have j := KanshoK4.joinAppend r r r _ _ x.property.1.2 h.1.2
  exact ⟨⟨_,⟨by simp [KanshoK4.three],j⟩,ok⟩,t,rfl⟩

theorem longer (x y : KanshoK4.Paths s r) (h : grows s r x y) :
    y.val.length = x.val.length + 3 := by
  obtain ⟨t,h⟩ := h
  rw [h,List.length_append]
  rfl
end Actual

section Population
variable {I S : Type} (f : S → S) (x : S) (pop : S → I → Prop)
def bornAt (n : Nat) (i : I) := ¬ pop (run f x n) i ∧ pop (run f x (n+1)) i
def goneAt (n : Nat) (i : I) := pop (run f x n) i ∧ ¬ pop (run f x (n+1)) i

theorem census (n : Nat) :
    pop (run f x (n+1)) = pop (run f x n) ↔
      ∀ i, ¬ bornAt f x pop n i ∧ ¬ goneAt f x pop n i := by
  constructor
  · intro h i
    unfold bornAt goneAt
    rw [h]
    exact ⟨fun a => a.1 a.2,fun a => a.2 a.1⟩
  · intro h
    funext i
    exact propext ⟨fun a => by by_contra e; exact (h i).1 ⟨e,a⟩,
      fun a => by by_contra e; exact (h i).2 ⟨a,e⟩⟩

theorem stablePopulation (R : S → Nat)
    (drop : ∀ n, f (run f x n) ≠ run f x n → R (run f x (n+1)) < R (run f x n)) :
    ∃ n, ∀ k i, ¬ bornAt f x pop (n+k) i ∧ ¬ goneAt f x pop (n+k) i := by
  obtain ⟨n,h⟩ := (KanshoK7.rankIff f x).mpr ⟨R,drop⟩
  refine ⟨n,fun k => (census f x pop (n+k)).mp ?_⟩
  rw [Nat.add_assoc,after f x n (k+1),after f x n k,settled f _ h,settled f _ h]

def rotating (n i : Nat) := n = i
theorem growth (n : Nat) : run Nat.succ 0 n = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih]

theorem continual (n : Nat) :
    bornAt Nat.succ 0 rotating n (n+1) ∧ goneAt Nat.succ 0 rotating n n := by
  unfold bornAt goneAt rotating
  rw [growth,growth]
  exact ⟨⟨Ne.symm (Nat.succ_ne_self n),rfl⟩,rfl,Nat.succ_ne_self n⟩

theorem locallyGone (i : Nat) : ∀ n, i < n → ¬ rotating (run Nat.succ 0 n) i := by
  intro n lt
  rw [growth]
  exact Nat.ne_of_gt lt

theorem finiteWindow (ids : List Nat) :
    ∃ n, ∀ k i, i ∈ ids → ¬ rotating (run Nat.succ 0 (n+k)) i := by
  induction ids with
  | nil => exact ⟨0,by simp⟩
  | cons i ids ih =>
    obtain ⟨n,h⟩ := ih
    refine ⟨n+i+1,?_⟩
    intro k j hj
    rcases List.mem_cons.mp hj with rfl|mem
    · exact locallyGone _ _ (by omega)
    · rw [show n+i+1+k = n+(i+1+k) by omega]
      exact h _ _ mem
end Population

section Hidden
variable {W X Q A : Type} (present : W → X → Prop) (reply : W → Q → A)
  (actual : W) (pool : W → Prop) (known : X → Prop)
def possible (x : X) := ∃ w, pool w ∧ present w x
def forced (x : X) := ∀ w, pool w → present w x
def stop := ∀ x, possible present pool x → known x
def learn (q : Q) (w : W) := pool w ∧ reply w q = reply actual q

theorem bracket (ha : pool actual) (x : X) :
    (forced present pool x → present actual x) ∧
    (present actual x → possible present pool x) :=
  ⟨fun h => h actual ha,fun h => ⟨actual,ha,h⟩⟩

theorem stopIff : stop present pool known ↔
    ¬ ∃ w x, pool w ∧ present w x ∧ ¬ known x := by
  constructor
  · rintro h ⟨w,x,v,p,k⟩
    exact k (h x ⟨w,v,p⟩)
  · intro h x p
    obtain ⟨w,v,d⟩ := p
    by_contra k
    exact h ⟨w,x,v,d,k⟩

theorem refinePool (q : Q) (ha : pool actual) :
    learn reply actual pool q actual ∧
    (∀ x, possible present (learn reply actual pool q) x → possible present pool x) ∧
    (∀ x, forced present pool x → forced present (learn reply actual pool q) x) := by
  refine ⟨⟨ha,rfl⟩,?_,fun _ f w h => f w h.1⟩
  rintro x ⟨w,h,e⟩
  exact ⟨w,h.1,e⟩

theorem unavoidable (w v : W) (x : X) (same : ∀ q, reply w q = reply v q)
    (yes : present w x) (no : ¬ present v x) :
    ¬ ∃ d : (Q → A) → Prop, ∀ i, d (reply i) = present i x := by
  exact (KanshoK4.splitIff reply (fun i => present i x) False).mp
    ⟨w,v,funext same,fun e => no (Eq.mp e yes)⟩

theorem shrink (cand : List W) (q : Q) (w : W) (hw : w ∈ cand)
    (diff : reply w q ≠ reply actual q) [DecidableEq A] :
    (cand.filter fun v => decide (reply v q = reply actual q)).length < cand.length := by
  induction cand with
  | nil => simp at hw
  | cons v vs ih =>
    rw [List.filter_cons]
    split
    · rename_i h
      have neq : w ≠ v := by intro e; subst v; exact diff (of_decide_eq_true h)
      have lt := ih ((List.mem_cons.mp hw).resolve_left neq)
      simpa only [List.length_cons,Nat.succ_lt_succ_iff] using lt
    · exact Nat.lt_succ_of_le (List.length_filter_le _ _)
end Hidden

section Frontier
variable {X : Type} (link : X → X → Prop) (root : X)
inductive Reached : X → Prop
  | here : Reached root
  | more {a b} : Reached a → link a b → Reached b

theorem closedIff (found : X → Prop) (real : ∀ x, found x → Reached link root x) :
    (∀ x, Reached link root x → found x) ↔
      found root ∧ ∀ a b, found a → link a b → found b := by
  constructor
  · intro h
    exact ⟨h _ .here,fun _ _ p e => h _ (.more (real _ p) e)⟩
  · rintro ⟨h,c⟩ x v
    induction v with
    | here => exact h
    | more _ l ih => exact c _ _ ih l
end Frontier

section Symmetry
variable {X Y : Type} (view : X → Y) (edge : X → X → Prop)
theorem mimic
    (step : ∀ x y z, view x = view y → edge x z → ∃ u, edge y u ∧ view u = view z)
    (n : Nat) (l : List Y) : ¬ motive view edge n l := by
  have aux : ∀ k x y w, view x = view y → enabled edge y →
      future view edge k x w → future view edge k y w := by
    intro k
    induction k with
    | zero =>
      intro x y w e live hx
      exact ⟨live,hx.2.trans (congrArg (fun z => [z]) e)⟩
    | succ k ih =>
      rintro x y w e _ ⟨z,t,hz,tail,rfl⟩
      obtain ⟨u,h,d⟩ := step x y z e hz
      exact ⟨u,t,h,ih z u t d.symm ⟨y,Or.inr h⟩ tail,congrArg (fun a => a::t) e⟩
  rintro ⟨x,y,_,hy,e,h,no⟩
  exact no (aux n x y l e hy h)
end Symmetry

section Online
-- S includes the remaining hypotheses and the current stock. R is public.
-- The response must be uniform over all allowed successors.
structure Bill where
  inspect : Nat
  retain : Nat
  drop : Nat
  acquire : Nat
  send : Nat
  act : Nat

def price (b : Bill) := b.inspect+b.retain+b.drop+b.acquire+b.send+b.act
variable {S R P : Type} (cap : Nat) (size : S → Nat) (offer : S → R → Prop)
  (legal : S → R → P → Prop) (move : S → R → P → S → Prop)
  (cost : S → R → P → S → Bill)

def wins : Nat → S → Nat → Prop
  | 0, s, _ => size s ≤ cap
  | n+1, s, b => size s ≤ cap ∧ ∀ r, offer s r → ∃ p,
      legal s r p ∧ (∃ t, move s r p t) ∧
      ∀ t, move s r p t → ∃ d, price (cost s r p t) + d ≤ b ∧ wins n t d

local notation "W" => wins cap size offer legal move cost
def optimal (n : Nat) (s : S) (b : Nat) := W n s b ∧ ∀ d, W n s d → b ≤ d
local notation "Opt" => optimal cap size offer legal move cost

theorem least (n : Nat) (s : S) (ok : ∃ b, W n s b) : ∃ b, Opt n s b :=
  R85CU.leastCost _ id ok

theorem robustBellman (n : Nat) (s : S) (b : Nat) :
    W (n+1) s b ↔ size s ≤ cap ∧ ∀ r, offer s r → ∃ p,
      legal s r p ∧ (∃ t, move s r p t) ∧
      ∀ t, move s r p t → ∃ d, price (cost s r p t) + d ≤ b ∧ Opt n t d := by
  rw [wins]
  constructor
  · rintro ⟨h,k⟩
    refine ⟨h,?_⟩
    intro r e
    obtain ⟨p,a,c,f⟩ := k r e
    refine ⟨p,a,c,?_⟩
    intro t z
    obtain ⟨d,h0,w⟩ := f t z
    obtain ⟨v,u⟩ := least cap size offer legal move cost n t ⟨d,w⟩
    exact ⟨v,le_trans (Nat.add_le_add_left (u.2 d w) _) h0,u⟩
  · rintro ⟨h,k⟩
    refine ⟨h,?_⟩
    intro r e
    obtain ⟨p,a,c,f⟩ := k r e
    refine ⟨p,a,c,?_⟩
    intro t z
    obtain ⟨d,h0,w⟩ := f t z
    exact ⟨d,h0,w.1⟩

theorem controller (n : Nat) (s : S) (b : Nat) (ok : W (n+1) s b) :
    ∃ choose : Subtype (offer s) → P, ∀ r,
      legal s r.val (choose r) ∧ (∃ t, move s r.val (choose r) t) ∧
      ∀ t, move s r.val (choose r) t →
        ∃ d, price (cost s r.val (choose r) t) + d ≤ b ∧ Opt n t d := by
  have h := ((robustBellman cap size offer legal move cost n s b).mp ok).2
  exact ⟨fun r => Classical.choose (h r.val r.property),
    fun r => Classical.choose_spec (h r.val r.property)⟩

theorem reject (n : Nat) (s : S) (b : Nat) (r : R) (off : offer s r)
    (bad : ∀ p, legal s r p → (∃ t, move s r p t) →
      ∃ t, move s r p t ∧ ∀ d, Opt n t d → b < price (cost s r p t) + d) :
    ¬ W (n+1) s b := by
  intro ok
  obtain ⟨p,a,c,f⟩ := ((robustBellman cap size offer legal move cost n s b).mp ok).2 r off
  obtain ⟨t,z,h⟩ := bad p a c
  obtain ⟨d,l,v⟩ := f t z
  exact Nat.not_lt_of_ge l (h d v)

-- A single controller on (remaining horizon, state, current request).
-- No budget, successor or hidden environment is supplied to its action.
def obeys (pi : Nat → S → R → Option P) : Nat → S → Nat → Prop
  | 0,s,_ => size s ≤ cap
  | n+1,s,b => size s ≤ cap ∧ ∀ r, offer s r → ∃ p, pi n s r = some p ∧
      legal s r p ∧ (∃ t, move s r p t) ∧
      ∀ t, move s r p t → ∃ d, price (cost s r p t) + d ≤ b ∧ obeys pi n t d
local notation "Follows" => obeys cap size offer legal move cost

theorem soundPolicy (pi : Nat → S → R → Option P) (n : Nat) (s : S) (b : Nat)
    (h : Follows pi n s b) : W n s b := by
  induction n generalizing s b with
  | zero => exact h
  | succ n ih =>
    refine ⟨h.1,?_⟩
    intro r e
    obtain ⟨p,_,a,c,k⟩ := h.2 r e
    refine ⟨p,a,c,?_⟩
    intro t z
    obtain ⟨d,h0,g⟩ := k t z
    exact ⟨d,h0,ih t d g⟩

def goodMove (n : Nat) (s : S) (r : R) (p : P) :=
  legal s r p ∧ (∃ t, move s r p t) ∧
  ∀ b, W (n+1) s b → ∀ t, move s r p t →
    ∃ d, price (cost s r p t) + d ≤ b ∧ W n t d

open Classical in
def strategy (n : Nat) (s : S) (r : R) : Option P :=
  if h : ∃ p, goodMove cap size offer legal move cost n s r p then some (Classical.choose h)
  else none

theorem realizes (n : Nat) (s : S) (b : Nat) :
    Follows (strategy cap size offer legal move cost) n s b ↔ W n s b := by
  classical
  refine ⟨soundPolicy _ _ _ _ _ _ _ _ _ _,?_⟩
  intro h
  induction n generalizing s b with
  | zero => exact h
  | succ n ih =>
    refine ⟨h.1,?_⟩
    intro r e
    obtain ⟨v,vw,lo⟩ := least cap size offer legal move cost (n+1) s ⟨b,h⟩
    obtain ⟨p,a,c,f⟩ := vw.2 r e
    have ex : ∃ u, goodMove cap size offer legal move cost n s r u := by
      refine ⟨p,a,c,?_⟩
      intro m mh t mt
      obtain ⟨d,h0,w⟩ := f t mt
      exact ⟨d,le_trans h0 (lo m mh),w⟩
    have chosen := Classical.choose_spec ex
    refine ⟨Classical.choose ex,?_,chosen.1,chosen.2.1,?_⟩
    · unfold strategy
      rw [dif_pos ex]
    · intro t mt
      obtain ⟨d,h0,w⟩ := chosen.2.2 b h t mt
      exact ⟨d,h0,ih t d w⟩

theorem minimax (n : Nat) (s : S) (ok : ∃ b, W n s b) :
    ∃ b, Follows (strategy cap size offer legal move cost) n s b ∧
      ∀ pi d, Follows pi n s d → b ≤ d := by
  obtain ⟨b,w,h⟩ := least cap size offer legal move cost n s ok
  exact ⟨b,(realizes _ _ _ _ _ _ _ _ _).mpr w,
    fun pi d v => h d (soundPolicy _ _ _ _ _ _ pi n s d v)⟩
end Online

section BracketGraph
variable {X : Type} (r : X) (low high : X → X → Prop)
def completion (e : X → X → Prop) :=
  (∀ a b, low a b → e a b) ∧ (∀ a b, e a b → high a b)

theorem reachableMono (h : ∀ a b, low a b → high a b) (x : X) (v : Reached low r x) :
    Reached high r x := by
  induction v with
  | here => exact .here
  | more _ e ih => exact .more ih (h _ _ e)

theorem extremes (h : ∀ a b, low a b → high a b) (x : X) :
    (possible (fun e => Reached e r) (completion low high) x ↔ Reached high r x) ∧
    (forced (fun e => Reached e r) (completion low high) x ↔ Reached low r x) := by
  constructor
  · constructor
    · rintro ⟨e,v,k⟩
      exact reachableMono r _ _ v.2 x k
    · exact fun v => ⟨high,⟨h,fun _ _ i => i⟩,v⟩
  · constructor
    · exact fun a => a low ⟨fun _ _ i => i,h⟩
    · exact fun a e v => reachableMono r _ _ v.1 x a

theorem stopGraph (h : ∀ a b, low a b → high a b) :
    stop (fun e => Reached e r) (completion low high) (Reached low r) ↔
      Reached low r = Reached high r := by
  constructor
  · intro k
    funext x
    exact propext ⟨reachableMono r _ _ h x,fun v => k x ((extremes r _ _ h x).1.mpr v)⟩
  · intro k x hx
    rw [k]
    exact (extremes r _ _ h x).1.mp hx
end BracketGraph

section Recursive
-- A residual question is retired on a pair as soon as a shorter
-- continuation has already separated that pair.
variable {X Y : Type} (view : X → Y) (edge : X → X → Prop)
def similar (n : Nat) (x y : X) :=
  view x = view y ∧ ∀ k, k ≤ n → ∀ w, future view edge k x w ↔ future view edge k y w
def awake (n : Nat) (x y : X) :=
  enabled edge x ∧ enabled edge y ∧ similar view edge n x y ∧
    ∃ w, future view edge (n+1) x w ∧ ¬ future view edge (n+1) y w
theorem emits (n : Nat) (x y : X) (h : awake view edge n x y) :
    Nonempty (Goal view edge (n+1)) := by
  obtain ⟨a,b,k,w,u,v⟩ := h
  exact ⟨⟨w,x,y,a,b,k.1,u,v⟩⟩
theorem retire (n m : Nat) (x y : X) (h : awake view edge n x y) (lt : n < m) :
    ¬ awake view edge m x y := by
  obtain ⟨_,_,_,w,u,v⟩ := h
  intro g
  exact v ((g.2.2.1.2 (n+1) lt w).mp u)
theorem descend (n : Nat) (x y : X) :
    similar view edge (n+1) x y ↔ similar view edge n x y ∧
    ∀ w, future view edge (n+1) x w ↔ future view edge (n+1) y w := by
  constructor
  · intro h
    exact ⟨⟨h.1,fun k hk => h.2 k (by omega)⟩,h.2 _ (le_refl _)⟩
  · rintro ⟨h,u⟩
    refine ⟨h.1,?_⟩
    intro k hk
    rcases Nat.eq_or_lt_of_le hk with rfl|lt
    · exact u
    · exact h.2 k (by omega)

def down (x y : Nat) := x = y+1
def blank (_ : Nat) := false
def pulseWord : Nat → List Bool
  | 0 => [false]
  | n+1 => false :: pulseWord n
theorem liveDown (x : Nat) : enabled down x := ⟨x+1,Or.inr rfl⟩

theorem downIff (n x : Nat) (w : List Bool) :
    future blank down n x w ↔ n ≤ x ∧ w = pulseWord n := by
  induction n generalizing x w with
  | zero => exact ⟨fun h => ⟨Nat.zero_le _,h.2⟩,fun h => ⟨liveDown _,h.2⟩⟩
  | succ n ih =>
    constructor
    · rintro ⟨y,t,d,h,rfl⟩
      obtain ⟨k,rfl⟩ := (ih y t).mp h
      unfold down at d
      exact ⟨by omega,rfl⟩
    · rintro ⟨k,rfl⟩
      exact ⟨x-1,pulseWord n,show x = x-1+1 by omega,
        (ih _ _).mpr ⟨by omega,rfl⟩,rfl⟩

theorem newEveryDepth (n : Nat) : awake blank down n (n+1) n := by
  refine ⟨liveDown _,liveDown _,⟨rfl,?_⟩,pulseWord (n+1),
    (downIff _ _ _).mpr ⟨le_refl _,rfl⟩,fun h => Nat.not_succ_le_self _ ((downIff _ _ _).mp h).1⟩
  intro k hk w
  rw [downIff,downIff]
  exact ⟨fun h => ⟨hk,h.2⟩,fun h => ⟨by omega,h.2⟩⟩

theorem resolves (x y n : Nat) (bound : x ≤ n) (other : y ≤ n)
    (h : similar blank down n x y) : x = y := by
  have xy := (downIff x y _).mp ((h.2 x bound (pulseWord x)).mp
    ((downIff _ _ _).mpr ⟨le_refl _,rfl⟩))
  have yx := (downIff y x _).mp ((h.2 y other (pulseWord y)).mpr
    ((downIff _ _ _).mpr ⟨le_refl _,rfl⟩))
  exact Nat.le_antisymm xy.1 yx.1
end Recursive

section Splice
-- Identical visible midpoints are insufficient for sequential composition.
inductive Node where | a | b | c | d
def glyph : Node → Nat
  | .a => 0
  | .b => 1
  | .c => 1
  | .d => 2
def transition (x y : Node) :=
  (x = .a ∧ y = .b) ∨ (x = .c ∧ y = .d)
theorem phantom :
    rule glyph transition 0 1 ∧ rule glyph transition 1 2 ∧
    ¬ ∃ x, future glyph transition 2 x [0,1,2] := by
  refine ⟨⟨.a,.b,Or.inl ⟨rfl,rfl⟩,rfl,rfl⟩,
    ⟨.c,.d,Or.inr ⟨rfl,rfl⟩,rfl,rfl⟩,?_⟩
  rintro ⟨x,y,t,e,⟨z,w,d,_,_⟩,_⟩
  rcases e with ⟨_,rfl⟩|⟨_,rfl⟩ <;> simp [transition] at d

theorem newGoal : motive glyph transition 1 [1,2] := by
  have e : transition .c .d := Or.inr ⟨rfl,rfl⟩
  refine ⟨.c,.b,⟨.d,Or.inl e⟩,⟨.a,Or.inr (Or.inl ⟨rfl,rfl⟩)⟩,rfl,
    ⟨.d,[2],e,⟨⟨.c,Or.inr e⟩,rfl⟩,rfl⟩,?_⟩
  rintro ⟨y,t,h,_,_⟩
  simp [transition] at h
end Splice

section Direction
open KanshoK4
variable {p : Polygon}
open KanshoK3 (Step Walk src dst)
def k8Flip (i : Step) : Step := (i.1,!i.2)
def k8Read (dir : Bool) (a : Walk) :=
  if dir then three a else [k8Flip a.2.2,k8Flip a.2.1,k8Flip a.1]

theorem k8Reverse (i : Step) : src (k8Flip i) = dst i ∧ dst (k8Flip i) = src i := by
  rcases i with ⟨a,b⟩
  cases b <;> exact ⟨rfl,rfl⟩

variable (env : KanshoK3.Env)
def k8Branches (p : Polygon) : List Bool → List (List Step)
  | [] => [[]]
  | b::bs => (Replay.activeRoutes env p).flatMap fun a =>
      (k8Branches p bs).map fun l => k8Read b a ++ l


def invertWalk (a : Walk) : Walk := (k8Flip a.2.2,k8Flip a.2.1,k8Flip a.1)
theorem doubleFlip (i : Step) : k8Flip (k8Flip i) = i := by
  rcases i with ⟨e,b⟩
  cases b <;> rfl

theorem inverseActive (a : Walk) (h : a ∈ Replay.activeRoutes env p) :
    invertWalk a ∈ Replay.activeRoutes env p := by
  obtain ⟨h0,k⟩ := (Replay.complete env p a).mp h
  apply (Replay.complete env p _).mpr
  constructor
  · simp only [KanshoK3.closed,decide_eq_true_eq] at h0
    simp only [KanshoK3.closed,decide_eq_true_eq,invertWalk]
    obtain ⟨e1,e2,e3,e4,n1,n2,n3⟩ := h0
    rw [(k8Reverse a.2.2).1,(k8Reverse a.2.2).2,
      (k8Reverse a.2.1).1,(k8Reverse a.2.1).2,
      (k8Reverse a.1).1,(k8Reverse a.1).2,e2,e3]
    exact ⟨e4,rfl,rfl,e1,n2,n1,Ne.symm n3⟩
  · simpa [KanshoK3.enabled,invertWalk,k8Flip,and_assoc,and_comm,and_left_comm] using k

theorem sameSupport (u v : List Bool) (len : u.length = v.length) (l : List Step)
    (h : l ∈ k8Branches env p u) : l ∈ k8Branches env p v := by
  induction u generalizing l v with
  | nil =>
    cases v with
    | nil => exact h
    | cons _ _ => simp at len
  | cons b u ih =>
    cases v with
    | nil => simp at len
    | cons c v =>
      rw [k8Branches] at h ⊢
      obtain ⟨a,ha,k⟩ := List.mem_flatMap.mp h
      obtain ⟨m,hm,rfl⟩ := List.mem_map.mp k
      have step := ih v (Nat.succ.inj len) m hm
      apply List.mem_flatMap.mpr
      by_cases eq : b = c
      · subst c
        exact ⟨a,ha,List.mem_map.mpr ⟨m,step,rfl⟩⟩
      · refine ⟨invertWalk a,inverseActive env a ha,List.mem_map.mpr ⟨m,step,?_⟩⟩
        cases b <;> cases c <;> simp [k8Read,three,invertWalk,doubleFlip] at eq ⊢

theorem directionLost (p : Polygon) :
    ¬ ∃ decode : (List Step → Prop) → Bool,
      ∀ b, decode (fun l => l ∈ k8Branches env p [b]) = b := by
  rintro ⟨dec,h⟩
  have e : (fun l => l ∈ k8Branches env p [true]) = (fun l => l ∈ k8Branches env p [false]) :=
    funext fun l => propext ⟨sameSupport env [true] [false] rfl l,sameSupport env [false] [true] rfl l⟩
  exact (show true ≠ false by decide) ((h true).symm.trans ((congrArg dec e).trans (h false)))
end Direction
end
end KanshoK8

#print axioms KanshoK8.grounded
#print axioms KanshoK8.beyondImmediate
#print axioms KanshoK8.noExternalGoal
#print axioms KanshoK8.enough
#print axioms KanshoK8.noPost
#print axioms KanshoK8.expand
#print axioms KanshoK8.hasExtension
#print axioms KanshoK8.longer
#print axioms KanshoK8.census
#print axioms KanshoK8.stablePopulation
#print axioms KanshoK8.growth
#print axioms KanshoK8.continual
#print axioms KanshoK8.locallyGone
#print axioms KanshoK8.finiteWindow
#print axioms KanshoK8.bracket
#print axioms KanshoK8.stopIff
#print axioms KanshoK8.refinePool
#print axioms KanshoK8.unavoidable
#print axioms KanshoK8.shrink
#print axioms KanshoK8.closedIff
#print axioms KanshoK8.mimic
#print axioms KanshoK8.least
#print axioms KanshoK8.robustBellman
#print axioms KanshoK8.controller
#print axioms KanshoK8.reject
#print axioms KanshoK8.soundPolicy
#print axioms KanshoK8.realizes
#print axioms KanshoK8.minimax
#print axioms KanshoK8.reachableMono
#print axioms KanshoK8.extremes
#print axioms KanshoK8.stopGraph
#print axioms KanshoK8.emits
#print axioms KanshoK8.retire
#print axioms KanshoK8.descend
#print axioms KanshoK8.liveDown
#print axioms KanshoK8.downIff
#print axioms KanshoK8.newEveryDepth
#print axioms KanshoK8.resolves
#print axioms KanshoK8.phantom
#print axioms KanshoK8.newGoal
#print axioms KanshoK8.k8Reverse
#print axioms KanshoK8.doubleFlip
#print axioms KanshoK8.inverseActive
#print axioms KanshoK8.sameSupport
#print axioms KanshoK8.directionLost
