import K12Trace
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace
namespace K13
set_option autoImplicit false
set_option maxHeartbeats 24000000
section Test
variable {X Y : Type} (v : X → Y) (e : X → X → Prop)
theorem shorten (n : Nat) (x : X) (w : List Y) (live : future v e (n+1) x w) :
    future v e n x (w.take (n+1)) := by
  induction n generalizing x w with
  | zero =>
    obtain ⟨y,t,h,_,rfl⟩ := live
    exact ⟨⟨y,Or.inl h⟩,rfl⟩
  | succ n ih =>
    obtain ⟨y,t,h,tail,rfl⟩ := live
    exact ⟨y,t.take (n+1),h,ih y t tail,rfl⟩

def grow (n : Nat) (x y : X) (w : List Y) :=
  enabled e x ∧ enabled e y ∧ similar v e n x y ∧
    future v e (n+1) x w ∧ ¬ future v e (n+1) y w

theorem expand (n : Nat) (x y : X) (w : List Y) (h : grow v e n x y w) :
    future v e n x (w.take (n+1)) ∧ future v e n y (w.take (n+1)) ∧
    ¬ compress v e (n+1) w ∧
    splitAt (fun a u => future v e (n+1) a u) (fun a => a=x ∨ a=y) w ∧
    ∀ m, n < m → ¬ awake v e m x y := by
  obtain ⟨i,j,s,f,g⟩ := h
  have k := shorten v e n x w f
  exact ⟨k,(s.2 n (Nat.le_refl n) _).mp k,
    (triggered v e (n+1) w).mpr ⟨x,y,i,j,s.1,f,g⟩,
    ⟨x,y,Or.inl rfl,Or.inr rfl,fun eq => g (Eq.mp eq f)⟩,
    fun m lt => retire v e n m x y ⟨i,j,s,w,f,g⟩ lt⟩

theorem fresh (n : Nat) : ∃ w, grow blank down n (n+1) n w := by
  obtain ⟨i,j,s,w,f,g⟩ := newEveryDepth n
  exact ⟨w,i,j,s,f,g⟩
end Test

-- Slot-level transport. Durable outstanding identifiers are removed only
-- on final delivery or certified purge. A disconnect preserves the ledger.
inductive Event where
  | send (i : Nat)
  | purge (i : Nat)
  | outage
  | restart

def pendingIds (s : List Nat) : Event → List Nat
  | .send i => i :: s
  | .purge i => s.filter (fun x => x != i)
  | .outage => s
  | .restart => s

def replay (s : List Nat) (l : List Event) := l.foldl pendingIds s

theorem failures (s : List Nat) (l : List Event) :
    replay s (.outage :: .restart :: l) = replay s l := rfl

theorem cleared (s : List Nat) (i : Nat) :
    i ∉ pendingIds s (.purge i) := by simp [pendingIds]

def certify (s : List Nat) (t k : Nat) := s.all (fun i => decide (i ≤ t ∧ t < i+k))

theorem computed (s : List Nat) (t k : Nat) : certify s t k = true ↔
    ∀ i ∈ s, i ≤ t ∧ t < i+k := by simp [certify]

theorem sound (ledger : Nat → List Nat) (k : Nat) (may : Nat → Nat → Prop)
    (covers : ∀ t i, may t i → i ∈ ledger t) :
    K12.correct (fun a => a%k) (fun t i => certify (ledger t) t k = true ∧ may t i) := by
  apply K12.drain
  intro t i h
  exact (computed _ _ _).mp h.1 i (covers t i h.2)

theorem rechecked (ledger : Nat → List Nat) (k : Nat) (may : Nat → Nat → Prop)
    (covers : ∀ t i, may t i → i ∈ ledger t) (t i : Nat)
    (ok : certify (ledger t) t k = true) (live : may t i) (want grant veto : Bool) :
    K12.accept (fun a => a%k) want grant veto t i ↔ K11Replay.safe want grant veto i t 0 :=
  K12.guarded _ _ (sound ledger k may covers) t i ⟨ok,live⟩ want grant veto

theorem noSilence (s : List Nat) (k i : Nat) (h : i ∈ s) :
    certify (replay s [.outage,.restart]) (i+k) k = false := by
  cases eq : certify (replay s [.outage,.restart]) (i+k) k with
  | false => rfl
  | true => exact False.elim (Nat.lt_irrefl _ (((computed _ _ _).mp eq i h).2))

-- Another, pointwise history semantics, without the stored list.
def outstanding (i : Nat) (alive : Prop) : Event → Prop
  | .send j => i = j ∨ alive
  | .purge j => alive ∧ i ≠ j
  | .outage => alive
  | .restart => alive

theorem ledgerExact (i : Nat) (s : List Nat) (l : List Event) :
    i ∈ replay s l ↔ l.foldl (outstanding i) (i ∈ s) := by
  induction l generalizing s with
  | nil => exact Iff.rfl
  | cons a rest ih =>
    change i ∈ replay (pendingIds s a) rest ↔ rest.foldl (outstanding i) (outstanding i (i ∈ s) a)
    rw [ih]
    have hh : (i ∈ pendingIds s a) = outstanding i (i ∈ s) a := by
      cases a <;> simp [pendingIds,outstanding]
    rw [hh]

theorem historySafe (events : Nat → List Event) (k : Nat) :
    K12.correct (fun a => a%k) (fun t i =>
      certify (replay [] (events t)) t k = true ∧
      (events t).foldl (outstanding i) (i ∈ ([] : List Nat))) := by
  exact sound (fun t => replay [] (events t)) k
    (fun t i => (events t).foldl (outstanding i) (i ∈ ([] : List Nat)))
    (fun t i h => (ledgerExact i [] (events t)).mpr h)

section Queue
variable {A : Type}
def serve (add : Nat → List A) : Nat → List A → List A
  | 0, s => s
  | n+1, s => serve (fun j => add (j+1)) n (s.tail ++ add 0)

theorem fair (add : Nat → List A) (before after : List A) (ticket : A) :
    ∃ rest, serve add before.length (before ++ ticket :: after) = ticket :: rest := by
  induction before generalizing add after with
  | nil => exact ⟨after,rfl⟩
  | cons a xs ih =>
    simp only [List.cons_append,serve,List.tail_cons,List.append_assoc]
    exact ih (fun j => add (j+1)) (after ++ add 0)

theorem admitted (add : Nat → List A) (s pre post : List A) (ticket : A)
    (inflow : add 0 = pre ++ ticket :: post) :
    ∃ rest, serve add ((s.tail ++ pre).length+1) s = ticket :: rest := by
  rw [serve,inflow,← List.append_assoc]
  exact fair _ _ _ _
theorem completed (add : Nat → List A) (before after : List A) (ticket : A) :
    ∃ rest, serve add before.length (before ++ ticket :: after) = ticket :: rest ∧
      (serve add before.length (before ++ ticket :: after)).tail = rest := by
  obtain ⟨rest,h⟩ := fair add before after ticket
  exact ⟨rest,h,by rw [h]; rfl⟩
end Queue
open Kuu.F112.Physical KanshoK3
theorem actual (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (add : Nat → List Bool) (pre post : List Bool) :
    (∃ rest, serve add pre.length (pre ++ true :: post) = true :: rest) ∧
    ∀ postprocess : List Step → Bool, ¬ ∀ b, l ∈ k8Branches env p [b] → postprocess l = b :=
  ⟨fair add pre post true,(directionDemand env p l h).2⟩
end K13

#print axioms K13.shorten
#print axioms K13.expand
#print axioms K13.fresh
#print axioms K13.failures
#print axioms K13.cleared
#print axioms K13.computed
#print axioms K13.sound
#print axioms K13.rechecked
#print axioms K13.noSilence
#print axioms K13.ledgerExact
#print axioms K13.historySafe
#print axioms K13.fair
#print axioms K13.admitted
#print axioms K13.completed
#print axioms K13.actual
