import KUOS.Architecture.DependentOriginationEtaV130

/-! Root-free partial phase transport, local repair and history. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.WuxingCyclicPaths
open CategoryTheory Opposite Kuu.F112.Physical
open KUOS.Architecture.C60PhaseObservationV1
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129

open KUOS.Architecture.DependentOriginationEtaV130
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 16000000
set_option maxRecDepth 8192

noncomputable section

abbrev PartialBoard := Vertex → Option FivePhase
abbrev Port := OrigEdge × Bool

def src (p : Port) := if p.2 then (endpoints p.1).1 else (endpoints p.1).2
def dst (p : Port) := if p.2 then (endpoints p.1).2 else (endpoints p.1).1
def stepSize (d : Flow) (p : Port) := if p.2 then d p.1 else -d p.1

def pulse (d : Flow) (p : Port) (s : PartialBoard) : PartialBoard :=
  fun v => if v = dst p ∧ s v = none then
    (s (src p)).map (fun a => advance a (compileShift (stepSize d p))) else s v

def fits (s : PartialBoard) (x : Board) :=
  ∀ v a, s v = some a → x v = a

theorem portLaw (x : Board) (p : Port) :
    advance (x (src p)) (compileShift (stepSize (DependentOriginationEtaV130.gradient x) p)) = x (dst p) := by
  rw [advance,compiled]
  rcases p with ⟨e,b⟩
  cases b <;> simp [src,dst,stepSize,DependentOriginationEtaV130.gradient] <;> abel

theorem persists (d : Flow) (p : Port) (s : PartialBoard) (v : Vertex) (a : FivePhase)
    (h : s v = some a) : pulse d p s v = some a := by
  simp [pulse,h]

theorem preserved (x : Board) (p : Port) (s : PartialBoard) (h : fits s x) :
    fits (pulse (DependentOriginationEtaV130.gradient x) p s) x := by
  intro v a k
  unfold pulse at k
  split at k
  · rename_i hv
    cases e : s (src p) with
    | none => simp [e] at k
    | some b =>
      rw [e,← h _ _ e,Option.map_some,portLaw] at k
      rw [hv.1]
      exact Option.some.inj k
  · exact h v a k

def fair (σ : ℕ → Port) := ∀ p N, ∃ n ≥ N, σ n = p

def reaches (S : ℕ → PartialBoard) (v : Vertex) := ∃ n a, S n v = some a

theorem connected (P : Vertex → Prop)
    (links : ∀ e : OrigEdge, P (endpoints e).1 ↔ P (endpoints e).2)
    (seed : ∃ v, P v) : ∀ v, P v := by
  classical
  let y : Board := fun v => if P v then 1 else 0
  have eq : DependentOriginationEtaV130.gradient (fun _ => 0) = DependentOriginationEtaV130.gradient y := by
    funext e
    simp only [DependentOriginationEtaV130.gradient,y,links e,sub_self]
  obtain ⟨a,h,_⟩ := (ambiguity _ _).mp eq
  obtain ⟨u,hu⟩ := seed
  intro v
  by_contra hv
  have t : y u = y v := (h u).trans (h v).symm
  rw [show y u = 1 by simp [y,hu],show y v = 0 by simp [y,hv]] at t
  exact (by decide : (1 : FivePhase) ≠ 0) t

variable {d : Flow} {σ : ℕ → Port} {S : ℕ → PartialBoard}

theorem foreverKnown (run : ∀ n, S (n+1) = pulse d (σ n) (S n))
    (v : Vertex) (a : FivePhase) {n : ℕ} (h : S n v = some a) :
    ∀ m ≥ n, S m v = some a := by
  intro m hm
  induction m, hm using Nat.le_induction with
  | base => exact h
  | succ m _ ih => rw [run m]; exact persists _ _ _ _ _ ih

theorem coverage (run : ∀ n, S (n+1) = pulse d (σ n) (S n))
    (f : fair σ) (seed : ∃ v a, S 0 v = some a) : ∀ v, reaches S v := by
  have spread : ∀ p : Port, reaches S (src p) → reaches S (dst p) := by
    rintro p ⟨n,a,h⟩
    obtain ⟨m,hm,e⟩ := f p n
    cases k : S m (dst p) with
    | some b => exact ⟨m,b,k⟩
    | none =>
      refine ⟨m+1,advance a (compileShift (stepSize d p)),?_⟩
      rw [run m,e]
      simp [pulse,k,foreverKnown run _ _ h m hm]
  apply connected
  · intro e
    exact ⟨spread (e,true),spread (e,false)⟩
  · obtain ⟨v,a,h⟩ := seed
    exact ⟨v,0,a,h⟩

theorem finiteWait (P : Vertex → ℕ → Prop) (h : ∀ v, ∃ n, ∀ m ≥ n, P v m) :
    ∃ n, ∀ m ≥ n, ∀ v, P v m := by
  have aux (l : List Vertex) : ∃ n, ∀ m ≥ n, ∀ v ∈ l, P v m := by
    induction l with
    | nil => exact ⟨0,by simp⟩
    | cons v l ih =>
      obtain ⟨n,hn⟩ := ih
      obtain ⟨k,hk⟩ := h v
      refine ⟨max n k,?_⟩
      intro m hm u hu
      rcases List.mem_cons.mp hu with rfl|hu
      · exact hk m (le_trans (le_max_right _ _) hm)
      · exact hn m (le_trans (le_max_left _ _) hm) u hu
  let vs : List Vertex := [.north,.south,.upper 0,.upper 1,.upper 2,.upper 3,.upper 4,
    .lower 0,.lower 1,.lower 2,.lower 3,.lower 4]
  have allV : ∀ v, v ∈ vs := by unfold vs; decide
  obtain ⟨n,hn⟩ := aux vs
  exact ⟨n,fun m hm v => hn m hm v (allV v)⟩

theorem convergence (run : ∀ n, S (n+1) = pulse d (σ n) (S n))
    (f : fair σ) (seed : ∃ v a, S 0 v = some a) (x : Board) (hx : DependentOriginationEtaV130.gradient x = d) :
    fits (S 0) x ↔ ∃ n, ∀ m ≥ n, ∀ v, S m v = some (x v) := by
  subst d
  constructor
  · intro h
    have inv : ∀ n, fits (S n) x := by
      intro n
      induction n with
      | zero => exact h
      | succ n ih => rw [run n]; exact preserved _ _ _ ih
    apply finiteWait
    intro v
    obtain ⟨n,a,e⟩ := coverage run f seed v
    rw [inv n v a e]
    exact ⟨n,foreverKnown run v a e⟩
  · rintro ⟨n,hn⟩ v a e
    exact Option.some.inj ((hn n le_rfl v).symm.trans (foreverKnown run v a e n (Nat.zero_le n)))

theorem anySeed (d : Flow) (v : Vertex) (a : FivePhase) :
    closedFlow d ↔ ∃! x, DependentOriginationEtaV130.gradient x = d ∧ x v = a := by
  constructor
  · intro h
    obtain ⟨x,⟨hx,_⟩,_⟩ := (descent d 0).mp h
    let y : Board := fun u => x u + (a - x v)
    have hy : DependentOriginationEtaV130.gradient y = d := by
      funext e
      rw [← hx]
      simp only [DependentOriginationEtaV130.gradient,y,add_sub_add_right_eq_sub]
    have hv : y v = a := by unfold y; abel
    refine ⟨y,⟨hy,hv⟩,?_⟩
    rintro z ⟨hz,k⟩
    obtain ⟨b,hb,_⟩ := (ambiguity y z).mp (hy.trans hz.symm)
    have t := hb v
    rw [hv,k] at t
    have hb0 : b = 0 := add_left_cancel (t.symm.trans (add_zero a).symm)
    funext u
    rw [hb,hb0,add_zero]
  · rintro ⟨x,⟨rfl,_⟩,_⟩
    exact DependentOriginationEtaV130.gradientClosed x

theorem gaugeInvariant (g h : NativeC60FivePhaseGauge) (P : Board) (p : Port)
    (s : PartialBoard) :
    pulse (DependentOriginationEtaV130.gradient (physical h (rebase g h P))) p s =
      pulse (DependentOriginationEtaV130.gradient (physical g P)) p s := by rw [physicalFrame]


theorem organization (run : ∀ n, S (n+1) = pulse d (σ n) (S n))
    (f : fair σ) (v : Vertex) (a : FivePhase) (initial : S 0 v = some a)
    (onlySeed : ∀ u b, S 0 u = some b → u = v) :
    closedFlow d ↔ ∃! x : Board, DependentOriginationEtaV130.gradient x = d ∧
      ∃ n, ∀ m ≥ n, ∀ u, S m u = some (x u) := by
  have seed : ∃ u b, S 0 u = some b := ⟨v,a,initial⟩
  constructor
  · intro h
    obtain ⟨x,⟨hx,hv⟩,uniq⟩ := (anySeed d v a).mp h
    refine ⟨x,⟨hx,(convergence run f seed x hx).mp ?_⟩,?_⟩
    · intro u b k
      have eu := onlySeed u b k
      subst u
      exact hv.trans (Option.some.inj (initial.symm.trans k))
    · rintro y ⟨hy,k⟩
      exact uniq y ⟨hy,(convergence run f seed y hy).mpr k v a initial⟩
  · rintro ⟨x,⟨rfl,_⟩,_⟩
    exact DependentOriginationEtaV130.gradientClosed x

def residual (q : Flow) : Triangle → FivePhase
  | .top i => q (.northSpoke i) + q (.upperRing i) - q (.northSpoke (i+1))
  | .bottom i => q (.southSpoke i) + q (.lowerRing i) - q (.southSpoke (i+1))
  | .beltUpper i => q (.upperRing i) + q (.crossShifted i) - q (.crossAligned i)
  | .beltLower i => q (.crossShifted i) + q (.lowerRing i) - q (.crossAligned (i+1))

theorem localTest (q : Flow) (t : Triangle) :
    residual q t = 0 ↔ closedAt q t := by
  cases t <;> exact sub_eq_zero

def spike (e : OrigEdge) (a : FivePhase) : Flow := fun j => if j = e then a else 0

theorem syndrome (q : Flow) (h : closedFlow q) (e : OrigEdge) (a : FivePhase)
    (t : Triangle) : residual (q + spike e a) t = residual (spike e a) t := by
  have k := (localTest q t).mpr (h t)
  calc
    _ = residual q t + residual (spike e a) t := by
      cases t <;> simp only [residual,Pi.add_apply] <;> abel
    _ = _ := by rw [k,zero_add]

theorem incidenceCode : ∀ e : OrigEdge, ∀ t : Triangle,
    residual (spike e 1) t ≠ 0 ↔ t = (incidentFaces e).1 ∨ t = (incidentFaces e).2 := by
  decide

theorem twoChecks : ∀ e j : OrigEdge,
    (residual (spike e 1) (incidentFaces j).1 ≠ 0 ∧
     residual (spike e 1) (incidentFaces j).2 ≠ 0) ↔ j = e := by
  decide

theorem unitSign : ∀ e : OrigEdge,
    residual (spike e 1) (incidentFaces e).1 * residual (spike e 1) (incidentFaces e).1 = 1 := by
  decide

theorem scaleSpike (e : OrigEdge) (a : FivePhase) (t : Triangle) :
    residual (spike e a) t = residual (spike e 1) t * a := by
  have k (j : OrigEdge) : spike e a j = spike e 1 j * a := by
    by_cases h : j = e <;> simp [spike,h]
  cases t <;> simp only [residual,k,sub_mul,add_mul]

def correction (q : Flow) : Flow := fun j =>
  if residual q (incidentFaces j).1 ≠ 0 ∧ residual q (incidentFaces j).2 ≠ 0 then
    residual (spike j 1) (incidentFaces j).1 * residual q (incidentFaces j).1 else 0

theorem locate (q : Flow) (h : closedFlow q) (e : OrigEdge) (a : FivePhase)
    (ha : a ≠ 0) (t : Triangle) :
    residual (q + spike e a) t ≠ 0 ↔ t = (incidentFaces e).1 ∨ t = (incidentFaces e).2 := by
  rw [syndrome q h,scaleSpike,← incidenceCode]
  exact (show ∀ b c : FivePhase, c ≠ 0 → (b*c ≠ 0 ↔ b ≠ 0) by decide) _ _ ha

theorem exactCorrection (q : Flow) (h : closedFlow q) (e : OrigEdge) (a : FivePhase)
    (ha : a ≠ 0) : correction (q + spike e a) = spike e a := by
  funext j
  have k (t : Triangle) : residual (q + spike e a) t ≠ 0 ↔ residual (spike e 1) t ≠ 0 :=
    (locate q h e a ha t).trans (incidenceCode e t).symm
  simp only [correction,k,twoChecks]
  by_cases hj : j = e
  · subst j
    rw [if_pos rfl,syndrome q h,scaleSpike e a,← mul_assoc,unitSign,one_mul]
    simp [spike]
  · simp [hj,spike]

theorem repair (q : Flow) (h : closedFlow q) (e : OrigEdge) (a : FivePhase)
    (ha : a ≠ 0) : q + spike e a - correction (q + spike e a) = q := by
  rw [exactCorrection q h e a ha,add_sub_cancel_right]

theorem falseStopRepaired :
    relax singleFault (fun _ => 0) = (fun _ => 0) ∧
    (¬ ∃ x, DependentOriginationEtaV130.gradient x = singleFault) ∧ singleFault - correction singleFault = 0 := by
  refine ⟨falseStability.1,falseStability.2,?_⟩
  have h : closedFlow 0 := by
    intro t
    cases t <;> simp [closedAt]
  simpa only [zero_add] using repair 0 h (.upperRing 0) 1 (by decide)

abbrev Extended := Option WuxingRelation

def flip : Extended → Extended
  | none => some .child
  | some .child => none
  | some .generation => some .mother
  | some .mother => some .generation
  | some .control => some .insult
  | some .insult => some .control

def weight : Extended → FivePhase
  | none => -delta .child
  | some a => delta a

theorem reversal (x : Extended) : flip (flip x) = x ∧ weight (flip x) = -weight x := by
  cases x with
  | none => decide
  | some r => cases r <;> decide

theorem wordRecovery (w : WuxingRelationWord) :
    (((w.map some).map flip).map flip) = w.map some := by
  induction w with
  | nil => rfl
  | cons a w ih => simp only [List.map_cons,(reversal (some a)).1,ih]

theorem extraNecessary (f : WuxingRelation → WuxingRelation)
    (h : ∀ a, delta (f a) = -delta a) : ¬ Function.Injective f ∧
    flip (some .generation) ≠ flip (some .child) :=
  ⟨noLetterFlip f h,by decide⟩

def backlog (gain cap input held : ℕ) := heldQi (gain * input + held) cap

theorem ledger (g c i b : ℕ) :
    send 1 c (g*i+b) + backlog g c i b = g*i+b := by
  simpa [backlog,send] using account 1 c (g*i+b)

theorem equilibrium (g c i b : ℕ) : backlog g c i b = b ↔
    (b = 0 ∧ g*i ≤ c) ∨ g*i = c := by
  have h := ledger g c i b
  simp only [send,one_mul,admittedQi] at h
  omega

theorem queueLaw (g c i : ℕ) (B : ℕ → ℕ)
    (r : ∀ n, B (n+1) = backlog g c i (B n)) (n : ℕ) :
    B n = B 0 + n*(g*i) - n*c := by
  induction n with
  | zero => simp
  | succ n ih =>
    have h := ledger g c i (B n)
    simp only [send,one_mul,admittedQi] at h
    rw [r,Nat.succ_mul,Nat.succ_mul]
    by_cases k : c ≤ g*i
    · have t := Nat.mul_le_mul_left n k
      omega
    · omega

theorem overloaded (g c i : ℕ) (B : ℕ → ℕ)
    (r : ∀ n, B (n+1) = backlog g c i (B n)) (k : c < g*i) (n : ℕ) :
    B 0 + n ≤ B n := by
  rw [queueLaw g c i B r n]
  have t := Nat.mul_le_mul_left n (show c+1 ≤ g*i from k)
  rw [Nat.mul_add,mul_one] at t
  omega

theorem drained (g c i : ℕ) (B : ℕ → ℕ)
    (r : ∀ n, B (n+1) = backlog g c i (B n)) (k : g*i < c) (n : ℕ) (hn : B 0 ≤ n) :
    B n = 0 := by
  rw [queueLaw g c i B r n]
  have t := Nat.mul_le_mul_left n (show g*i+1 ≤ c from k)
  rw [Nat.mul_add,mul_one] at t
  omega

/-- One asynchronous sweep on the directed triangle A→B, C→A, B→C.
Every allowed arc fires once per sweep, with the latest value. -/
def sweep (x : FivePhase × FivePhase × FivePhase) :=
  let y := (x.1,x.1,x.2.2)
  let z := (y.2.2,y.2.1,y.2.2)
  (z.1,z.2.1,z.2.1)

def oscillation : ℕ → FivePhase × FivePhase × FivePhase
  | 0 => (1,0,0)
  | n+1 => sweep (oscillation n)

theorem fairOscillation (n : ℕ) :
    oscillation (n+2) = oscillation n ∧ oscillation (n+1) ≠ oscillation n := by
  induction n with
  | zero => decide
  | succ n ih =>
    exact ⟨congrArg sweep ih.1,by change oscillation (n+2) ≠ oscillation (n+1); rw [ih.1]; exact Ne.symm ih.2⟩

theorem recordFixed (W : Program) (P : Board) (H : Program) :
    recordRun W (P,H) = (P,H) ↔ ∀ i, W i = [] := by
  constructor
  · intro e i
    have k := congrArg (fun s : Board × Program => s.2 i) e
    exact List.append_cancel_left (show H i ++ W i = H i ++ [] from
      k.trans (List.append_nil (H i)).symm)
  · intro h
    rw [funext h]
    simp [recordRun,idle]

theorem historyCycle (P : Board) (H : Program) (v : Vertex) :
    runBoard P (fun _ => [.control,.insult]) = P ∧
    ¬ Function.Surjective (recordRun (fun _ => [.control,.insult])) ∧
    recordRun (fun _ => [.control,.insult]) (P,H) ≠ (P,H) ∧
    recordRun (fun _ => [.control]) (recordRun (fun _ => [.generation]) (P,H)) ≠
    recordRun (fun _ => [.generation]) (recordRun (fun _ => [.control]) (P,H)) := by
  obtain ⟨a,b⟩ := cycleObstruction P v
  refine ⟨a,b,?_,noncommutingWords P H⟩
  intro h
  have k := (recordFixed (fun _ => [.control,.insult]) P H).mp h v
  cases k

theorem traceCriterion (g h : NativeC60FivePhaseGauge) (Z : Site)
    (P : Board) (H U W : Program) :
    recordRun U (P,H) = recordRun W (P,H) ↔ U = W := by
  rw [recordRecovery g h Z]
  simp only [exactTrace]
  exact funext_iff.symm

end
#print axioms PartialBoard
#print axioms Port
#print axioms src
#print axioms dst
#print axioms stepSize
#print axioms pulse
#print axioms fits
#print axioms portLaw
#print axioms persists
#print axioms preserved
#print axioms fair
#print axioms reaches
#print axioms connected
#print axioms foreverKnown
#print axioms coverage
#print axioms finiteWait
#print axioms convergence
#print axioms anySeed
#print axioms gaugeInvariant
#print axioms organization
#print axioms residual
#print axioms localTest
#print axioms spike
#print axioms syndrome
#print axioms incidenceCode
#print axioms twoChecks
#print axioms unitSign
#print axioms scaleSpike
#print axioms correction
#print axioms locate
#print axioms exactCorrection
#print axioms repair
#print axioms falseStopRepaired
#print axioms Extended
#print axioms flip
#print axioms weight
#print axioms reversal
#print axioms wordRecovery
#print axioms extraNecessary
#print axioms backlog
#print axioms ledger
#print axioms equilibrium
#print axioms queueLaw
#print axioms overloaded
#print axioms drained
#print axioms sweep
#print axioms oscillation
#print axioms fairOscillation
#print axioms recordFixed
#print axioms historyCycle
#print axioms traceCriterion
end KUOS.Architecture.DependentOriginationEtaV131
