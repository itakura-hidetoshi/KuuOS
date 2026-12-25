import KUOS.Architecture.DependentOriginationEtaV131
import KUOS.Architecture.C60PoleExchange

/-! Sparse recovery, delayed transport and cyclic feedback. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV132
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
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384

noncomputable section
abbrev grad := DependentOriginationEtaV130.gradient

theorem ambiguityTest (d f : Flow) :
    (∀ t, residual d t = residual f t) ↔ ∃ x : Board, d - f = grad x := by
  have law (t : Triangle) : residual (d-f) t = residual d t - residual f t := by
    cases t <;> simp only [DependentOriginationEtaV131.residual,Pi.sub_apply] <;> abel
  constructor
  · intro h
    have k : closedFlow (d-f) := fun t => (localTest _ _).mp (by rw [law,h,sub_self])
    exact ⟨integrate (d-f) 0,(integrateExact _ _ k).symm⟩
  · rintro ⟨x,h⟩ t
    apply sub_eq_zero.mp
    rw [← law,h]
    exact (localTest _ _).mpr (gradientClosed x t)

abbrev Index := Kuu.F112.Physical.Ring

def routesUp (i : Index) : Fin 5 → List OrigEdge
  | 0 => [.northSpoke i]
  | 1 => [.northSpoke (i+1),.upperRing i]
  | 2 => [.northSpoke (i-1),.upperRing (i-1)]
  | 3 => [.northSpoke (i+2),.crossShifted (i+1),.lowerRing i,.crossAligned i]
  | _ => [.northSpoke (i-2),.crossAligned (i-2),.lowerRing (i-2),.crossShifted (i-1)]

def routes : Vertex → Fin 5 → List OrigEdge
  | .north, _ => []
  | .upper i, j => routesUp i j
  | .lower i, j => (routesUp (-i) j).map flipEdge
  | .south, j => [.northSpoke j.val,.crossAligned j.val,.southSpoke j.val]

def origin : Vertex → Vertex
  | .lower _ => .south
  | _ => .north

def follow (v : Vertex) : List OrigEdge → Option Vertex
  | [] => some v
  | e::es =>
    if (endpoints e).1 = v then follow (endpoints e).2 es
    else if (endpoints e).2 = v then follow (endpoints e).1 es else none

theorem validRoutes : ∀ v j, follow (origin v) (routes v j) = some v := by decide

theorem disjointRoutes : ∀ v i j, i ≠ j →
    (routes v i).all (fun e => !(routes v j).contains e) = true := by decide

theorem cleanRoute (B : Finset OrigEdge) (hb : B.card < 5) (v : Vertex) :
    ∃ j, ∀ e ∈ routes v j, e ∉ B := by
  by_contra! h
  choose e he hB using h
  let k : Fin 5 → ↥B := fun i => ⟨e i,hB i⟩
  have inj : Function.Injective k := by
    intro i j hij
    have eq : e i = e j := congrArg Subtype.val hij
    by_contra ne
    have t := List.all_eq_true.mp (disjointRoutes v i j ne) (e i) (he i)
    rw [eq] at t
    simp [he j] at t
  have hcard := Fintype.card_le_of_injective k inj
  rw [Fintype.card_fin,Fintype.card_coe] at hcard
  omega

theorem alongRoute (x : Board) (es : List OrigEdge) (u v : Vertex)
    (h : follow u es = some v) (k : ∀ e ∈ es, grad x e = 0) : x u = x v := by
  induction es generalizing u with
  | nil =>
    have e : u = v := Option.some.inj h
    rw [e]
  | cons e es ih =>
    have a : x (endpoints e).2 = x (endpoints e).1 := sub_eq_zero.mp (k e (by simp))
    have b : ∀ j ∈ es, grad x j = 0 := fun j hj => k j (List.mem_cons_of_mem _ hj)
    rw [follow] at h
    split at h
    · rename_i t
      rw [← t]
      exact a.symm.trans (ih _ h b)
    · split at h
      · rename_i t
        rw [← t]
        exact a.trans (ih _ h b)
      · cases h

theorem distanceFive (x : Board) (B : Finset OrigEdge) (hb : B.card < 5)
    (h : ∀ e ∉ B, grad x e = 0) : grad x = 0 := by
  have links (v : Vertex) : x (origin v) = x v := by
    obtain ⟨i,hi⟩ := cleanRoute B hb v
    exact alongRoute x _ _ _ (validRoutes v i) (fun e he => h e (hi e he))
  have c (v : Vertex) : x v = x .north := by
    rw [← links v]
    cases v with
    | lower i => exact (links .south).symm
    | _ => rfl
  funext e
  change x (endpoints e).2 - x (endpoints e).1 = 0
  rw [c (endpoints e).2,c (endpoints e).1,sub_self]

def sparse (n : ℕ) (d : Flow) := ∃ B : Finset OrigEdge, B.card ≤ n ∧ ∀ e ∉ B, d e = 0

theorem twoUnique (d f : Flow) (hd : sparse 2 d) (hf : sparse 2 f)
    (same : ∀ t, residual d t = residual f t) : d = f := by
  obtain ⟨B,hB,b⟩ := hd
  obtain ⟨C,hC,c⟩ := hf
  obtain ⟨x,hx⟩ := (ambiguityTest d f).mp same
  apply sub_eq_zero.mp
  rw [hx]
  apply distanceFive x (B ∪ C)
  · have t := Finset.card_union_le B C
    omega
  · intro e he
    simp only [Finset.mem_union,not_or] at he
    rw [← hx,Pi.sub_apply,b e he.1,c e he.2,sub_self]

theorem recoverTwo (q d : Flow) (hq : closedFlow q) (hd : sparse 2 d) :
    ∃! f : Flow, sparse 2 f ∧ closedFlow (q+d-f) := by
  refine ⟨d,⟨hd,by rw [add_sub_cancel_right]; exact hq⟩,?_⟩
  rintro f ⟨hf,h⟩
  have a : ∀ t, residual (q+d) t = residual f t :=
    (ambiguityTest _ _).mpr ⟨_,(integrateExact _ 0 h).symm⟩
  have k : closedFlow (q+d-d) := by rw [add_sub_cancel_right]; exact hq
  have b : ∀ t, residual (q+d) t = residual d t :=
    (ambiguityTest _ _).mpr ⟨_,(integrateExact _ 0 k).symm⟩
  exact twoUnique f d hf hd (fun t => (a t).symm.trans (b t))

def firstTwo : Flow := fun e => if e = .northSpoke 0 ∨ e = .northSpoke 1 then 1 else 0
def lastThree : Flow := fun e =>
  if e = .northSpoke 2 ∨ e = .northSpoke 3 ∨ e = .northSpoke 4 then -1 else 0

theorem sharp : sparse 2 firstTwo ∧ sparse 3 lastThree ∧ firstTwo ≠ lastThree ∧
    ∀ t, residual firstTwo t = residual lastThree t := by
  refine ⟨⟨{.northSpoke 0,.northSpoke 1},by decide,by decide⟩,
    ⟨{.northSpoke 2,.northSpoke 3,.northSpoke 4},by decide,by decide⟩,?_,by decide⟩
  intro h
  exact (by decide : firstTwo (.northSpoke 0) ≠ lastThree (.northSpoke 0)) (congrFun h _)

/-- Any number of sites may write in one round. Each new value must have
a causal incoming message. Occupied sites are never overwritten. -/
def causal (d : Flow) (T : ℕ → PartialBoard) := ∀ n v,
  T (n+1) v = T n v ∨
  (T n v = none ∧ ∃ p : Port, dst p = v ∧ ∃ k ≤ n, ∃ a,
    T k (src p) = some a ∧ T (n+1) v = some (advance a (compileShift (stepSize d p))))

/-- Each port has deliveries with arbitrarily recent read times, or the
destination has already been filled by the time of delivery. -/
def fresh (T : ℕ → PartialBoard) := ∀ p : Port, ∀ N : ℕ, ∃ n k : ℕ, N ≤ k ∧ k ≤ n ∧
  ((∃ a, T k (src p) = some a) → ∃ b, T (n+1) (dst p) = some b)

theorem delayed (x : Board) (T : ℕ → PartialBoard) (run : causal (grad x) T)
    (live : fresh T) (seed : ∃ v a, T 0 v = some a) (init : fits (T 0) x) :
    ∃ n, ∀ m ≥ n, ∀ v, T m v = some (x v) := by
  have inv : ∀ n, fits (T n) x := by
    intro n
    induction n using Nat.strong_induction_on with
    | h n ih =>
      cases n with
      | zero => exact init
      | succ n =>
        intro v a ha
        rcases run n v with h|⟨_,p,rfl,k,hk,b,hb,e⟩
        · exact ih n (by omega) v a (h.symm.trans ha)
        · rw [← ih k (by omega) _ _ hb,portLaw] at e
          exact Option.some.inj (e.symm.trans ha)
  have stay (v : Vertex) (a : FivePhase) {n : ℕ} (h : T n v = some a) :
      ∀ m ≥ n, T m v = some a := by
    intro m hm
    induction m, hm using Nat.le_induction with
    | base => exact h
    | succ m _ ih =>
      rcases run m v with e|⟨e,_⟩
      · exact e.trans ih
      · rw [ih] at e
        cases e
  have spread (p : Port) : reaches T (src p) → reaches T (dst p) := by
    rintro ⟨N,a,h⟩
    obtain ⟨n,k,hk,_,send⟩ := live p N
    exact ⟨n+1,send ⟨a,stay _ _ h k hk⟩⟩
  obtain ⟨u,b,hb⟩ := seed
  have cov := DependentOriginationEtaV131.connected (reaches T)
    (fun e => ⟨spread (e,true),spread (e,false)⟩) ⟨u,0,b,hb⟩
  apply finiteWait
  intro v
  obtain ⟨n,a,h⟩ := cov v
  rw [inv n v a h]
  exact ⟨n,stay v a h⟩

def vote (x P : Board) (u : Vertex) : Board := fun v => x v + (P u - x u)
def mean (p : Board) : FivePhase := 3 * ∑ u, p u
def collective (x P : Board) : Board := fun v => mean (fun u => vote x P u v)

theorem voteLaw (x P : Board) (u : Vertex) :
    grad (vote x P u) = grad x ∧ vote x P u u = P u := by
  constructor
  · funext e
    simp only [grad,DependentOriginationEtaV130.gradient,vote,add_sub_add_right_eq_sub]
  · unfold vote
    abel

theorem meanShift (p : Board) (a : FivePhase) :
    mean (fun u => a + p u) = a + mean p := by
  have card : Fintype.card Vertex = 12 := by decide
  unfold mean
  rw [Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ,card,nsmul_eq_mul,
    mul_add,← mul_assoc,show (3 : FivePhase) * (↑(12 : ℕ) : FivePhase) = 1 by decide,one_mul]

theorem formula (x P : Board) : collective x P = fun v => x v + mean (P-x) := by
  funext v
  exact meanShift (P-x) (x v)

theorem independent (x y P : Board) (h : grad x = grad y) :
    collective x P = collective y P := by
  obtain ⟨a,t,_⟩ := (ambiguity _ _).mp h
  have k : vote x P = vote y P := by
    funext u v
    simp only [vote,t]
    abel
  unfold collective
  rw [k]

theorem totalChoice (x P : Board) :
    ∃! z : Board, grad z = grad x ∧ mean z = mean P := by
  have shift (z : Board) (a : FivePhase) : mean (fun v => z v + a) = a + mean z := by
    rw [show (fun v => z v + a) = (fun v => a + z v) from funext (fun v => add_comm _ _)]
    exact meanShift z a
  refine ⟨collective x P,?_,?_⟩
  · rw [formula]
    constructor
    · funext e
      simp only [grad,DependentOriginationEtaV130.gradient,add_sub_add_right_eq_sub]
    · rw [shift]
      unfold mean
      simp only [Pi.sub_apply,Finset.sum_sub_distrib,mul_sub,sub_add_cancel]
  · rintro z ⟨hz,h⟩
    obtain ⟨a,t,_⟩ := (ambiguity x z).mp hz.symm
    rw [funext t,shift] at h
    have k : a = mean (P-x) := by
      rw [eq_sub_of_add_eq h]
      unfold mean
      simp only [Pi.sub_apply,Finset.sum_sub_distrib,mul_sub]
    rw [funext t,formula,k]

theorem distributedMean (x P : Board) (T : Vertex → ℕ → PartialBoard)
    (run : ∀ u, causal (grad x) (T u)) (live : ∀ u, fresh (T u))
    (init : ∀ u v, T u 0 v = if v = u then some (P u) else none) :
    ∃ n, ∀ m ≥ n, ∀ v, (∀ u, ∃ a, T u m v = some a) ∧
      mean (fun u => (T u m v).getD 0) = collective x P v := by
  have per (u : Vertex) : ∃ n, ∀ m ≥ n, ∀ v, T u m v = some (vote x P u v) := by
    obtain ⟨g,k⟩ := voteLaw x P u
    apply delayed
    · rw [g]
      exact run u
    · exact live u
    · exact ⟨u,P u,by simp [init]⟩
    · intro v a h
      rw [init] at h
      split at h
      · rename_i e
        rw [e,k,Option.some.inj h]
      · cases h
  obtain ⟨n,h⟩ := finiteWait (fun u m => ∀ v, T u m v = some (vote x P u v)) per
  refine ⟨n,?_⟩
  intro m hm v
  exact ⟨fun u => ⟨_,h m hm u v⟩,by simp only [h m hm,Option.getD_some,collective]⟩


theorem equalVotes (x P : Board) (v : Vertex) (σ : Equiv.Perm Vertex) :
    mean (fun u => vote x P (σ u) v) = collective x P v := by
  unfold collective mean
  exact congrArg (fun a : FivePhase => 3 * a) (Equiv.sum_comp σ (fun u => vote x P u v))

theorem fixedCollective (x P : Board) :
    collective x P = P ↔ grad P = grad x := by
  constructor
  · intro h
    rw [formula] at h
    have k : grad (fun v => x v + mean (P-x)) = grad x := by
      funext e
      simp only [grad,DependentOriginationEtaV130.gradient,add_sub_add_right_eq_sub]
    rw [h] at k
    exact k
  · intro h
    rw [independent x P P h.symm,formula,sub_self]
    funext v
    simp [mean]

theorem noDelivery (x : Board) :
    ∃ T : ℕ → PartialBoard, causal (grad x) T ∧ fits (T 0) x ∧
      T 0 .north = some (x .north) ∧ (∀ n, T n .south = none) ∧ ¬ fresh T := by
  let T : ℕ → PartialBoard := fun _ v => if v = .north then some (x v) else none
  have r : causal (grad x) T := fun _ _ => Or.inl rfl
  have k : fits (T 0) x := by
    intro v a e
    unfold T at e
    split at e
    · exact Option.some.inj e
    · cases e
  refine ⟨T,r,k,rfl,fun _ => rfl,?_⟩
  intro h
  obtain ⟨n,hn⟩ := delayed x T r h ⟨.north,_,rfl⟩ k
  have z := hn n le_rfl .south
  change none = some (x .south) at z
  cases z

def reflectBoard (x : Board) : Board := fun v => yin (x (pole v))
def reflectFlow (q : Flow) : Flow := fun e =>
  if keep e then -q (flipEdge e) else q (flipEdge e)

theorem reflectTwice (x : Board) : reflectBoard (reflectBoard x) = x := by
  funext v
  simp only [reflectBoard,poleTwice v,yinTwice]

theorem oriented : ∀ e, (endpoints (flipEdge e)) =
    if keep e then (pole (endpoints e).1,pole (endpoints e).2)
    else (pole (endpoints e).2,pole (endpoints e).1) := by decide

theorem reflectGrad (x : Board) : grad (reflectBoard x) = reflectFlow (grad x) := by
  funext e
  simp only [grad,DependentOriginationEtaV130.gradient,reflectBoard,reflectFlow,yin,oriented]
  cases keep e <;> simp

theorem poleDescent (q : Flow) : closedFlow (reflectFlow q) ↔ closedFlow q := by
  have k (d : Flow) (h : closedFlow d) : closedFlow (reflectFlow d) := by
    have t := gradientClosed (reflectBoard (integrate d 0))
    change closedFlow (grad _) at t
    rw [reflectGrad,grad,integrateExact d 0 h] at t
    exact t
  have twice : reflectFlow (reflectFlow q) = q := by
    have keepLaw : ∀ e, keep (flipEdge e) = keep e := by decide
    funext e
    simp only [reflectFlow,keepLaw,edgeTwice]
    cases keep e <;> simp
  constructor
  · intro h
    have z := k _ h
    rw [twice] at z
    exact z
  · exact k q

theorem poleLetter (a : Extended) (p : FivePhase) :
    yin (p + weight a) = yin p + weight (flip a) := by
  rw [(reversal a).2]
  unfold yin
  abel

/-- A relative phase controller. The reference is local. -/
def command (q p : FivePhase) : WuxingRelation :=
  if p = q then .generation else .control

def tick (q p : FivePhase) := advance p [command q p]
def roundThree (q p : FivePhase) := tick q (tick q (tick q p))

theorem feedback : ∀ q p : FivePhase,
    (roundThree q p = p ↔ p = q ∨ p = q+1 ∨ p = q+3) ∧
    tick q p ≠ p ∧ tick q (tick q p) ≠ p ∧
    roundThree q (tick q (tick q p)) = tick q (tick q p) := by decide

theorem relativeTick (q p a : FivePhase) : tick (q+a) (p+a) = tick q p + a := by
  have h : command (q+a) (p+a) = command q p := by simp [command]
  unfold tick
  rw [h]
  exact add_right_comm _ _ _

def controlStep (Q : Board) (s : Board × Program) : Board × Program :=
  recordRun (fun v => [command (Q v) (s.1 v)]) s

def iterateStep (Q : Board) (s : Board × Program) : ℕ → Board × Program
  | 0 => s
  | n+1 => controlStep Q (iterateStep Q s n)

theorem periodicBalance (Q : Board) (s : Board × Program) (n : ℕ) :
    (iterateStep Q s (n+5)).1 = (iterateStep Q s (n+2)).1 ∧
    (∀ v, (iterateStep Q s n).1 v = (iterateStep Q s (n+3)).1 v ↔
      roundThree (Q v) ((iterateStep Q s n).1 v) = (iterateStep Q s n).1 v) := by
  constructor
  · funext v
    exact (feedback (Q v) ((iterateStep Q s n).1 v)).2.2.2
  · intro v
    exact eq_comm

theorem recordGrowth (Q : Board) (s : Board × Program) (v : Vertex) (n : ℕ) :
    ((iterateStep Q s n).2 v).length = (s.2 v).length + n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change ((iterateStep Q s n).2 v ++ [command (Q v) ((iterateStep Q s n).1 v)]).length = _
    rw [List.length_append,ih]
    rfl

theorem noFullPeriod (Q : Board) (s : Board × Program) (n m : ℕ)
    (eq : iterateStep Q s n = iterateStep Q s m) : n = m := by
  have t := recordGrowth Q s .north n
  rw [eq,recordGrowth] at t
  omega

theorem historicalOrder (P : Board) (H : Program) :
    runBoard P (fun _ => [.generation,.control,.control]) = P ∧
    runBoard P (fun _ => [.control,.generation,.control]) = P ∧
    recordRun (fun _ => [.generation,.control,.control]) (P,H) ≠
    recordRun (fun _ => [.control,.generation,.control]) (P,H) := by
  have k : ∀ p : FivePhase, advance p [.generation,.control,.control] = p ∧
      advance p [.control,.generation,.control] = p := by decide
  refine ⟨funext (fun v => (k (P v)).1),funext (fun v => (k (P v)).2),?_⟩
  intro e
  have t := congrArg (fun s : Board × Program => s.2 .north) e
  have b := List.append_cancel_left
    (show H .north ++ [.generation,.control,.control] =
      H .north ++ [.control,.generation,.control] from t)
  cases b

theorem balancedQueue (g c i : ℕ) (B : ℕ → ℕ) (h : g*i = c)
    (r : ∀ n, B (n+1) = backlog g c i (B n)) (Q : Board) (s : Board × Program) (n : ℕ) :
    B (n+5) = B (n+2) ∧ (iterateStep Q s (n+5)).1 = (iterateStep Q s (n+2)).1 ∧
    iterateStep Q s (n+5) ≠ iterateStep Q s (n+2) := by
  have k (m : ℕ) : B m = B 0 := by
    rw [queueLaw g c i B r m,h,Nat.add_sub_cancel]
  exact ⟨(k _).trans (k _).symm,(periodicBalance Q s n).1,fun e => by
    have t := noFullPeriod Q s _ _ e
    omega⟩

end
#print axioms grad
#print axioms ambiguityTest
#print axioms Index
#print axioms routesUp
#print axioms routes
#print axioms origin
#print axioms follow
#print axioms validRoutes
#print axioms disjointRoutes
#print axioms cleanRoute
#print axioms alongRoute
#print axioms distanceFive
#print axioms sparse
#print axioms twoUnique
#print axioms recoverTwo
#print axioms firstTwo
#print axioms lastThree
#print axioms sharp
#print axioms causal
#print axioms fresh
#print axioms delayed
#print axioms vote
#print axioms mean
#print axioms collective
#print axioms voteLaw
#print axioms meanShift
#print axioms formula
#print axioms independent
#print axioms totalChoice
#print axioms distributedMean
#print axioms equalVotes
#print axioms fixedCollective
#print axioms noDelivery
#print axioms reflectBoard
#print axioms reflectFlow
#print axioms reflectTwice
#print axioms oriented
#print axioms reflectGrad
#print axioms poleDescent
#print axioms poleLetter
#print axioms command
#print axioms tick
#print axioms roundThree
#print axioms feedback
#print axioms relativeTick
#print axioms controlStep
#print axioms iterateStep
#print axioms periodicBalance
#print axioms recordGrowth
#print axioms noFullPeriod
#print axioms historicalOrder
#print axioms balancedQueue
end KUOS.Architecture.DependentOriginationEtaV132
