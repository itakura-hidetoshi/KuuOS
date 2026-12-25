import KUOS.Architecture.DependentOriginationEtaV133

/-! Conservative incidence transport, balance and oscillation. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 64000000
set_option maxRecDepth 16384

noncomputable section


abbrev Channel := AroundEdge × Bool
def donor (c : Channel) := faceAt (.around c.1) c.2
def recipient (c : Channel) := faceAt (.around c.1) (!c.2)
def back (c : Channel) : Channel := (c.1,!c.2)

theorem physicalContacts (c : Channel) :
    edgeOnFace (.around c.1) (donor c) ∧ edgeOnFace (.around c.1) (recipient c) :=
  ⟨each_edge_on_faces _ _,each_edge_on_faces _ _⟩

theorem distinct (c : Channel) : donor c ≠ recipient c := by
  rcases c with ⟨a,b⟩
  cases b <;> simp [donor,recipient,faceAt]

theorem reverseEnds (c : Channel) :
    donor (back c) = recipient c ∧ recipient (back c) = donor c := by
  simp [donor,recipient,back]

theorem contactCount : Fintype.card AroundEdge = 60 ∧ Fintype.card Channel = 120 := by
  decide

def stock (a : Cell) := a.2.val
abbrev active (a b : Cell) := 0 < stock a ∧ stock b < 2


def push (a b : Cell) : Cell × Cell :=
  if active a b then
    ((a.1,⟨stock a - 1,by have := a.2.isLt; unfold stock; omega⟩),
     (advance b.1 (drive a),⟨min 2 (stock b + 1),by omega⟩))
  else (a,b)

theorem localAccount : ∀ a b : Cell,
    stock (push a b).1 + stock (push a b).2 = stock a + stock b := by decide

theorem signal : ∀ a b : Cell, active a b →
    (push a b).1.1 = a.1 ∧ (push a b).2.1 = advance b.1 (drive a) ∧
    (push a b).2.1 ≠ b.1 ∧ stock (push a b).1 + 1 = stock a ∧
    stock (push a b).2 = stock b + 1 := by decide

def exchange (c : Channel) (X : Network) : Network :=
  let z := push (X (donor c)) (X (recipient c))
  fun f => if f = donor c then z.1 else if f = recipient c then z.2 else X f

theorem sent (c : Channel) (X : Network) :
    exchange c X (donor c) = (push (X (donor c)) (X (recipient c))).1 := by
  simp [exchange]

theorem received (c : Channel) (X : Network) :
    exchange c X (recipient c) = (push (X (donor c)) (X (recipient c))).2 := by
  simp [exchange,(distinct c).symm]

theorem untouched (c : Channel) (X : Network) (f : Polygon)
    (h : f ≠ donor c) (k : f ≠ recipient c) : exchange c X f = X f := by
  simp [exchange,h,k]

def total (w : Cell → ℕ) (X : Network) := ∑ f, w (X f)

theorem accounting (w : Cell → ℕ) (X : Network) (c : Channel) :
    total w (exchange c X) + (w (X (donor c)) + w (X (recipient c))) =
    total w X + (w (exchange c X (donor c)) + w (exchange c X (recipient c))) := by
  have point (f : Polygon) :
      w (exchange c X f) + ((if donor c = f then w (X (donor c)) else 0) +
        (if recipient c = f then w (X (recipient c)) else 0)) =
      w (X f) + ((if donor c = f then w (exchange c X (donor c)) else 0) +
        (if recipient c = f then w (exchange c X (recipient c)) else 0)) := by
    by_cases h : f = donor c
    · subst f
      simp [(distinct c).symm,add_comm]
    by_cases k : f = recipient c
    · subst f
      simp [distinct c,add_comm]
    simp [untouched c X f h k,Ne.symm h,Ne.symm k]
  have all := Finset.sum_congr (rfl : (Finset.univ : Finset Polygon) = Finset.univ) (fun f _ => point f)
  simpa [total,Finset.sum_add_distrib] using all

theorem conservation (X : Network) (c : Channel) :
    total stock (exchange c X) = total stock X := by
  have h := accounting stock X c
  rw [sent,received,localAccount] at h
  exact Nat.add_right_cancel h

def sweepNet (X : Network) (l : List Channel) := l.foldl (fun Y c => exchange c Y) X

theorem conservationHistory (X : Network) (l : List Channel) :
    total stock (sweepNet X l) = total stock X := by
  induction l generalizing X with
  | nil => rfl
  | cons c l ih => exact (ih (exchange c X)).trans (conservation X c)

def apart (c d : Channel) := donor c ≠ donor d ∧ donor c ≠ recipient d ∧
  recipient c ≠ donor d ∧ recipient c ≠ recipient d

theorem parallel (c d : Channel) (X : Network) (h : apart c d) :
    exchange c (exchange d X) = exchange d (exchange c X) := by
  obtain ⟨a,b,k,l⟩ := h
  funext f
  by_cases u : f = donor c
  · subst f
    rw [untouched d _ _ a b,sent,sent,untouched d _ _ a b,untouched d _ _ k l]
  by_cases v : f = recipient c
  · subst f
    rw [untouched d _ _ k l,received,received,untouched d _ _ a b,untouched d _ _ k l]
  rw [untouched c _ _ u v]
  change exchange d X f = if f = donor d then
    (push (exchange c X (donor d)) (exchange c X (recipient d))).1 else
    if f = recipient d then (push (exchange c X (donor d)) (exchange c X (recipient d))).2
    else exchange c X f
  rw [untouched c _ _ a.symm k.symm,untouched c _ _ b.symm l.symm,untouched c _ _ u v]
  rfl

def sync (X : Network) := ∀ f g, (X f).1 = (X g).1

theorem sharedHex : ∀ e : OrigEdge, ∃ i j : Slot,
    cornerTriangle (endpoints e).1 i = cornerTriangle (endpoints e).2 j := by decide

theorem coversHex : ∀ t : Triangle, ∃ v i, cornerTriangle v i = t := by decide

theorem syncIff (X : Network) :
    sync X ↔ ∀ c : Channel, (X (donor c)).1 = (X (recipient c)).1 := by
  constructor
  · exact fun h _ => h _ _
  intro h
  have link (v : Vertex) (i : Slot) :
      (X (.pentagon v)).1 = (X (.hexagon (cornerTriangle v i))).1 :=
    h (⟨v,i⟩,false)
  have same (e : OrigEdge) :
      (X (.pentagon (endpoints e).1)).1 = (X (.pentagon (endpoints e).2)).1 := by
    obtain ⟨i,j,k⟩ := sharedHex e
    rw [link _ i,link (endpoints e).2 j,k]
  have p := DependentOriginationEtaV131.connected
    (fun v => (X (.pentagon v)).1 = (X (.pentagon .north)).1)
    (fun e => ⟨fun t => (same e).symm.trans t,fun t => (same e).trans t⟩) ⟨.north,rfl⟩
  have all (f : Polygon) : (X f).1 = (X (.pentagon .north)).1 := by
    cases f with
    | pentagon v => exact p v
    | hexagon t =>
      obtain ⟨v,i,rfl⟩ := coversHex t
      exact (link v i).symm.trans (p v)
  exact fun f g => (all f).trans (all g).symm

theorem breakSync (X : Network) (c : Channel) (h : sync X) :
    sync (exchange c X) ↔ ¬ active (X (donor c)) (X (recipient c)) := by
  constructor
  · intro k a
    obtain ⟨u,_,ne,_,_⟩ := signal _ _ a
    have z := k (donor c) (recipient c)
    rw [sent,received,u] at z
    exact ne (z.symm.trans (h _ _))
  · intro k
    have eq : exchange c X = X := by
      funext f
      simp only [exchange,push,if_neg k]
      split_ifs with a b
      · rw [a]
      · rw [b]
      · rfl
    rw [eq]
    exact h


def full (a : Cell) : ℕ := if stock a = 2 then 1 else 0
abbrev enabled (X : Network) (c : Channel) :=
  stock (X (donor c)) = 2 ∧ stock (X (recipient c)) = 0
def quiet (X : Network) := ∀ c, ¬ enabled X c

theorem drops : ∀ a b : Cell, stock a = 2 → stock b = 0 →
    full (push a b).1 + full (push a b).2 + 1 = full a + full b := by decide

theorem descentStep (X : Network) (c : Channel) (h : enabled X c) :
    total full (exchange c X) + 1 = total full X := by
  have t := accounting full X c
  rw [sent,received] at t
  have k := drops _ _ h.1 h.2
  omega

def balanceStep (X Y : Network) := (quiet X ∧ Y = X) ∨
  ∃ c, enabled X c ∧ Y = exchange c X

theorem possible (X : Network) : ∃ Y, balanceStep X Y := by
  by_cases t : ∃ c, enabled X c
  · obtain ⟨c,h⟩ := t
    exact ⟨_,Or.inr ⟨c,h,rfl⟩⟩
  · exact ⟨X,Or.inl ⟨fun c h => t ⟨c,h⟩,rfl⟩⟩

def autoStep (X : Network) := Classical.choose (possible X)

theorem autoLaw (X : Network) : balanceStep X (autoStep X) :=
  Classical.choose_spec (possible X)

theorem endBalance (X : ℕ → Network) (run : ∀ n, balanceStep (X n) (X (n+1))) :
    (∀ n, total stock (X n) = total stock (X 0)) ∧
    ∀ n ≥ total full (X 0), quiet (X n) ∧ X (n+1) = X n := by
  constructor
  · intro n
    induction n with
    | zero => rfl
    | succ n ih =>
      rcases run n with ⟨_,e⟩|⟨c,_,e⟩
      · rw [e,ih]
      · rw [e,conservation,ih]
  · have bound (n : ℕ) : quiet (X n) ∨ total full (X n) + n = total full (X 0) := by
      induction n with
      | zero => exact Or.inr (Nat.add_zero _)
      | succ n ih =>
        rcases run n with ⟨q,e⟩|⟨c,h,e⟩
        · exact Or.inl (e.symm ▸ q)
        · rcases ih with q|k
          · exact False.elim (q c h)
          · right
            rw [e]
            have t := descentStep _ _ h
            omega
    intro n hn
    rcases run n with h|⟨c,h,_⟩
    · exact h
    · rcases bound n with q|k
      · exact False.elim (q c h)
      · have t := descentStep _ _ h
        omega

theorem quietIff (X : Network) : quiet X ↔
    ∀ c, stock (X (donor c)) ≤ stock (X (recipient c)) + 1 := by
  have cap (f : Polygon) : stock (X f) < 3 := (X f).2.isLt
  unfold quiet enabled
  apply forall_congr'
  intro c
  have a := cap (donor c)
  omega

def forkState : Network := fun f =>
  if f = .pentagon .north then (0,2) else (0,0)

def leftPort : Channel := (⟨.north,.s0⟩,false)
def rightPort : Channel := (⟨.north,.s1⟩,false)

theorem twoTerminals :
    balanceStep forkState (exchange leftPort forkState) ∧
    balanceStep forkState (exchange rightPort forkState) ∧
    quiet (exchange leftPort forkState) ∧ quiet (exchange rightPort forkState) ∧
    exchange leftPort forkState ≠ exchange rightPort forkState := by
  refine ⟨Or.inr ⟨leftPort,by decide,rfl⟩,Or.inr ⟨rightPort,by decide,rfl⟩,
    ?_,?_,?_⟩
  · unfold quiet
    decide
  · unfold quiet
    decide
  · intro h
    exact (by decide : exchange leftPort forkState (.hexagon (.top 0)) ≠
      exchange rightPort forkState (.hexagon (.top 0))) (congrFun h _)

abbrev PairPhase := FivePhase × FivePhase
def ping (p : PairPhase) : PairPhase :=
  let y := advance p.2 (drive (p.1,1))
  (advance p.1 (drive (y,1)),y)

def shuttle (p : PairPhase) : ℕ → PairPhase
  | 0 => p
  | n+1 => ping (shuttle p n)

def duration (p : PairPhase) : ℕ := if shuttle p 3 = p then 3 else 8

theorem shuttleTable : ∀ p : PairPhase, shuttle p (duration p) = p ∧
    ∀ j : Fin 8, 0 < j.val → j.val < duration p → shuttle p j.val ≠ p := by decide

theorem counts : (Finset.univ.filter (fun p : PairPhase => duration p = 3)).card = 9 ∧
    (Finset.univ.filter (fun p : PairPhase => duration p = 8)).card = 16 := by decide

def place (X : Network) (c : Channel) (p : PairPhase) : Network :=
  fun f => if f = donor c then (p.1,1) else if f = recipient c then (p.2,0) else X f

def bounce (c : Channel) (X : Network) := exchange (back c) (exchange c X)

theorem pairLaw (X : Network) (c : Channel) (p : PairPhase) :
    bounce c (place X c p) = place X c (ping p) := by
  have a : place X c p (donor c) = (p.1,1) := by simp [place]
  have b : place X c p (recipient c) = (p.2,0) := by simp [place,(distinct c).symm]
  obtain ⟨u,v⟩ := reverseEnds c
  funext f
  unfold bounce
  by_cases h : f = donor c
  · subst f
    have k := received (back c) (exchange c (place X c p))
    rw [u,v,received,sent,a,b] at k
    rw [k,place,if_pos rfl]
    rfl
  by_cases t : f = recipient c
  · subst f
    have k := sent (back c) (exchange c (place X c p))
    rw [u,v,received,sent,a,b] at k
    rw [k,place,if_neg (distinct c).symm,if_pos rfl]
    rfl
  rw [untouched (back c) _ _ (by rw [u]; exact t) (by rw [v]; exact h),
    untouched c _ _ h t]
  simp [place,h,t]

def trips (c : Channel) (X : Network) : ℕ → Network
  | 0 => X
  | n+1 => bounce c (trips c X n)

theorem tripLaw (X : Network) (c : Channel) (p : PairPhase) (n : ℕ) :
    trips c (place X c p) n = place X c (shuttle p n) := by
  induction n with
  | zero => rfl
  | succ n ih => rw [trips,ih,pairLaw,shuttle]

theorem tripPeriod (X : Network) (c : Channel) (p : PairPhase) :
    trips c (place X c p) (duration p) = place X c p ∧
    ∀ n : ℕ, 0 < n → n < duration p → trips c (place X c p) n ≠ place X c p := by
  constructor
  · rw [tripLaw,(shuttleTable p).1]
  · intro n hn h e
    have k : duration p ≤ 8 := by unfold duration; split <;> decide
    rw [tripLaw] at e
    apply (shuttleTable p).2 ⟨n,by omega⟩ hn h
    have a := congrFun e (donor c)
    have b := congrFun e (recipient c)
    simp [place] at a
    simp [place,(distinct c).symm] at b
    exact Prod.ext a b


def phases (X : Network) : Board := fun v => (X (.pentagon v)).1

def recover (P : Board) (q : Flow) : Board := collective (integrate (decode q) 0) P

theorem recoverLaw (P : Board) (d : Flow) (h : sparse 2 d) :
    recover P (grad P + d) = P := by
  unfold recover
  rw [localRepair _ d (gradientClosed P) h]
  have k : grad (integrate (grad P) 0) = grad P := integrateExact _ _ (gradientClosed P)
  rw [independent _ P P k]
  exact (fixedCollective P P).mpr rfl

theorem liveRecovery (X : ℕ → Network) (d : ℕ → Flow) (h : ∀ n, sparse 2 (d n)) :
    (fun n => recover (phases (X n)) (grad (phases (X n)) + d n)) =
    (fun n => phases (X n)) := by
  funext n
  exact recoverLaw _ _ (h n)

theorem movingRecovery (P : ℕ → Board) (d : ℕ → Flow) (h : ∀ n, sparse 2 (d n)) :
    settles (fun n => recover (P n) (grad (P n) + d n)) ↔
      settles (fun n => grad (P n)) ∧ settles (fun n => mean (P n)) := by
  have t : (fun n => recover (P n) (grad (P n) + d n)) =
      (fun n => collective (P n) (P n)) := by
    funext n
    rw [recoverLaw _ _ (h n),(fixedCollective _ _).mpr rfl]
  rw [t,reconverge]

def journal (X : Network) : List Channel → List (Channel × WuxingRelationWord)
  | [] => []
  | c::cs => (c,drive (X (donor c))) :: journal (exchange c X) cs

theorem journalRecovery (X : Network) (l : List Channel) :
    (journal X l).map Prod.fst = l := by
  induction l generalizing X with
  | nil => rfl
  | cons c cs ih => rw [journal,List.map_cons,ih]

theorem preserveOrder (X : Network) (c d : Channel) (h : apart c d) :
    sweepNet X [c,d] = sweepNet X [d,c] ∧ journal X [c,d] ≠ journal X [d,c] := by
  refine ⟨(parallel c d X h).symm,?_⟩
  intro eq
  have a := journalRecovery X [c,d]
  rw [eq,journalRecovery] at a
  exact h.1 (congrArg donor (List.cons.inj a).1.symm)

/-- Local direction selected solely by the two current stocks. -/
def relay (c : Channel) (X : Network) : Network :=
  if stock (X (donor c)) = 1 ∧ stock (X (recipient c)) = 0 then exchange c X
  else if stock (X (donor c)) = 0 ∧ stock (X (recipient c)) = 1 then exchange (back c) X
  else X

theorem relayAccount (c : Channel) (X : Network) :
    total stock (relay c X) = total stock X := by
  unfold relay
  split
  · exact conservation _ _
  · split
    · exact conservation _ _
    · rfl

theorem relayTwice (X : Network) (c : Channel) (p : PairPhase) :
    relay c (relay c (place X c p)) = place X c (ping p) := by
  let Y := place X c p
  have a : Y (donor c) = (p.1,1) := by simp [Y,place]
  have b : Y (recipient c) = (p.2,0) := by simp [Y,place,(distinct c).symm]
  have start : relay c Y = exchange c Y := by
    unfold relay
    rw [a,b,if_pos (show stock (p.1,1) = 1 ∧ stock (p.2,0) = 0 from ⟨rfl,rfl⟩)]
  have left : stock (exchange c Y (donor c)) = 0 := by rw [sent,a,b]; rfl
  have right : stock (exchange c Y (recipient c)) = 1 := by rw [received,a,b]; rfl
  change relay c (relay c Y) = _
  rw [start,relay,left,right,if_neg (by decide),if_pos (by decide)]
  exact pairLaw X c p

end
#print axioms Channel
#print axioms donor
#print axioms recipient
#print axioms back
#print axioms physicalContacts
#print axioms distinct
#print axioms reverseEnds
#print axioms contactCount
#print axioms stock
#print axioms active
#print axioms push
#print axioms localAccount
#print axioms signal
#print axioms exchange
#print axioms sent
#print axioms received
#print axioms untouched
#print axioms total
#print axioms accounting
#print axioms conservation
#print axioms sweepNet
#print axioms conservationHistory
#print axioms apart
#print axioms parallel
#print axioms sync
#print axioms sharedHex
#print axioms coversHex
#print axioms syncIff
#print axioms breakSync
#print axioms full
#print axioms enabled
#print axioms quiet
#print axioms drops
#print axioms descentStep
#print axioms balanceStep
#print axioms possible
#print axioms autoStep
#print axioms autoLaw
#print axioms endBalance
#print axioms quietIff
#print axioms forkState
#print axioms leftPort
#print axioms rightPort
#print axioms twoTerminals
#print axioms PairPhase
#print axioms ping
#print axioms shuttle
#print axioms duration
#print axioms shuttleTable
#print axioms counts
#print axioms place
#print axioms bounce
#print axioms pairLaw
#print axioms trips
#print axioms tripLaw
#print axioms tripPeriod
#print axioms phases
#print axioms recover
#print axioms recoverLaw
#print axioms liveRecovery
#print axioms movingRecovery
#print axioms journal
#print axioms journalRecovery
#print axioms preserveOrder
#print axioms relay
#print axioms relayAccount
#print axioms relayTwice
end KUOS.Architecture.DependentOriginationEtaV134
