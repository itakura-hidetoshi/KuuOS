import KUOS.Architecture.DependentOriginationEtaV129

/-! C60 incidence transport and finite relaxation. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.WuxingCyclicPaths
open CategoryTheory Opposite Kuu.F112.Physical
open KUOS.Architecture.C60PhaseObservationV1
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 8000000
set_option maxRecDepth 8192

noncomputable section
abbrev Flow := OrigEdge → FivePhase

theorem twoHex (e : OrigEdge) (b : Bool) :
    dartOnFace (.first e) (faceAt (.cross e) b) ∧
    dartOnFace (.second e) (faceAt (.cross e) b) :=
  edgeFace_endpoints _ _ (each_edge_on_faces (.cross e) b)

theorem distinctHex : ∀ e : OrigEdge, (incidentFaces e).1 ≠ (incidentFaces e).2 := by
  decide

def gradient (x : Board) : Flow :=
  fun e => x (endpoints e).2 - x (endpoints e).1

/-- The first two oriented increments add to the last one.
In the upper belt the second increment runs along the shifted edge. -/
def closedAt (d : Flow) : Triangle → Prop
  | .top i => d (.northSpoke i) + d (.upperRing i) = d (.northSpoke (i+1))
  | .bottom i => d (.southSpoke i) + d (.lowerRing i) = d (.southSpoke (i+1))
  | .beltUpper i => d (.upperRing i) + d (.crossShifted i) = d (.crossAligned i)
  | .beltLower i => d (.crossShifted i) + d (.lowerRing i) = d (.crossAligned (i+1))

def closedFlow (d : Flow) := ∀ t, closedAt d t

theorem faceEdges (d : Flow) (t : Triangle) :
    closedAt d t ↔ ∃ a b c, triangleEdges t = [a,b,c] ∧ d a + d b = d c := by
  cases t <;> simp [triangleEdges,closedAt]

theorem gradientClosed (x : Board) : closedFlow (gradient x) := by
  intro t
  cases t <;> simp only [closedAt,gradient,endpoints] <;> abel

def integrate (d : Flow) (p : FivePhase) : Board
  | .north => p
  | .upper i => p + d (.northSpoke i)
  | .lower i => p + d (.northSpoke i) + d (.crossAligned i)
  | .south => p + d (.northSpoke 0) + d (.crossAligned 0) - d (.southSpoke 0)

theorem anchored (x : Board) : integrate (gradient x) (x .north) = x := by
  funext v
  cases v <;> simp only [integrate,gradient,endpoints] <;> abel

theorem ringConstant (f : Kuu.F112.Physical.Ring → FivePhase)
    (h : ∀ i, f (i+1) = f i) (i : Kuu.F112.Physical.Ring) : f i = f 0 := by
  have cover : ∀ j : Kuu.F112.Physical.Ring,
      j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 := by decide
  have a : f 1 = f 0 := h 0
  have b : f 2 = f 0 := (show f 2 = f 1 from h 1).trans a
  have c : f 3 = f 0 := (show f 3 = f 2 from h 2).trans b
  have e : f 4 = f 0 := (show f 4 = f 3 from h 3).trans c
  rcases cover i with rfl|rfl|rfl|rfl|rfl
  · rfl
  · exact a
  · exact b
  · exact c
  · exact e

theorem integrateExact (d : Flow) (p : FivePhase) (h : closedFlow d) :
    gradient (integrate d p) = d := by
  have top := fun i => h (.top i)
  have bot := fun i => h (.bottom i)
  have up := fun i => h (.beltUpper i)
  have low := fun i => h (.beltLower i)
  simp only [closedAt] at top bot up low
  have along : ∀ i, integrate d p (.lower (i+1)) =
      integrate d p (.lower i) + d (.lowerRing i) := by
    intro i
    simp only [integrate]
    rw [← top i,← low i,← up i]
    abel
  have pole : ∀ i, integrate d p (.lower i) - d (.southSpoke i) = integrate d p .south := by
    intro i
    refine ringConstant (fun j => integrate d p (.lower j) - d (.southSpoke j)) ?_ i
    intro j
    dsimp only
    rw [along j,← bot j]
    abel
  funext e
  cases e with
  | northSpoke i => simp [gradient,endpoints,integrate]
  | southSpoke i =>
    change integrate d p (.lower i) - integrate d p .south = _
    rw [← pole i]
    abel
  | upperRing i =>
    simp only [gradient,endpoints,integrate]
    rw [← top i]
    abel
  | lowerRing i =>
    simp only [gradient,endpoints]
    rw [along i]
    abel
  | crossAligned i => simp [gradient,endpoints,integrate]
  | crossShifted i =>
    simp only [gradient,endpoints,integrate]
    rw [← top i,← up i]
    abel

theorem descent (d : Flow) (p : FivePhase) :
    closedFlow d ↔ ∃! x : Board, gradient x = d ∧ x .north = p := by
  constructor
  · intro h
    refine ⟨integrate d p,⟨integrateExact d p h,rfl⟩,?_⟩
    rintro x ⟨a,b⟩
    rw [← a,← b,anchored]
  · rintro ⟨x,⟨rfl,_⟩,_⟩
    exact gradientClosed x

theorem translation (d : Flow) (p a : FivePhase) :
    integrate d (p+a) = fun v => integrate d p v + a := by
  funext v
  cases v with
  | north => rfl
  | upper i => exact add_right_comm p a (d (.northSpoke i))
  | lower i =>
    simp only [integrate]
    rw [add_right_comm p a,add_right_comm (p + d (.northSpoke i)) a]
  | south =>
    simp only [integrate,sub_eq_add_neg]
    rw [add_right_comm p a,add_right_comm (p + d (.northSpoke 0)) a,
      add_right_comm (p + d (.northSpoke 0) + d (.crossAligned 0)) a]

theorem ambiguity (x y : Board) :
    gradient x = gradient y ↔ ∃! a : FivePhase, ∀ v, y v = x v + a := by
  constructor
  · intro e
    have k := translation (gradient x) (x .north) (y .north - x .north)
    rw [anchored,show x .north + (y .north - x .north) = y .north by abel,e,anchored] at k
    refine ⟨y .north - x .north,fun v => congrFun k v,?_⟩
    intro b h
    exact add_left_cancel ((h .north).symm.trans (congrFun k .north))
  · rintro ⟨a,h,_⟩
    funext e
    simp only [gradient,h,add_sub_add_right_eq_sub]

def relax (d : Flow) (x : Board) : Board
  | .north => x .north
  | .upper i => x .north + d (.northSpoke i)
  | .lower i => x (.upper i) + d (.crossAligned i)
  | .south => x (.lower 0) - d (.southSpoke 0)

theorem threeRounds (d : Flow) (x : Board) :
    relax d (relax d (relax d x)) = integrate d (x .north) := by
  funext v
  cases v <;> rfl

theorem twoNotEnough :
    ∃ x : Board, relax (fun _ => 0) (relax (fun _ => 0) x) ≠
      integrate (fun _ => 0) (x .north) := by
  refine ⟨fun v => if v = .north then 1 else 0,?_⟩
  intro e
  have q := congrFun e .south
  exact (by decide : (0 : FivePhase) ≠ 1) q

theorem fixedTree (d : Flow) (x : Board) :
    relax d x = x ↔ integrate d (x .north) = x := by
  constructor
  · intro e
    rw [← threeRounds d x,e,e,e]
  · intro e
    have a : relax d (integrate d (x .north)) = integrate d (x .north) := by
      funext v
      cases v <;> rfl
    rw [e] at a
    exact a

theorem allEdges (d : Flow) (x : Board) :
    gradient x = d ↔ relax d x = x ∧ closedFlow d := by
  rw [fixedTree]
  constructor
  · rintro rfl
    exact ⟨anchored x,gradientClosed x⟩
  · rintro ⟨e,h⟩
    exact (congrArg gradient e.symm).trans (integrateExact d _ h)

def defect (d : Flow) : Flow := fun e => d e - gradient (integrate d 0) e

theorem defectTest (d : Flow) : (∀ e, defect d e = 0) ↔ closedFlow d := by
  simp only [defect,sub_eq_zero]
  constructor
  · intro h
    exact (funext h).symm ▸ gradientClosed (integrate d 0)
  · intro h e
    rw [integrateExact d 0 h]

def singleFault : Flow := fun e => if e = .upperRing 0 then 1 else 0

theorem falseStability :
    relax singleFault (fun _ => 0) = (fun _ => 0) ∧ ¬ ∃ x, gradient x = singleFault := by
  constructor
  · funext v
    cases v <;> simp [relax,singleFault]
  · rintro ⟨x,e⟩
    have h := gradientClosed x
    rw [e] at h
    exact (by decide : ¬ (singleFault (.northSpoke 0) + singleFault (.upperRing 0) =
      singleFault (.northSpoke (0+1)))) (h (.top 0))

def physical (g : NativeC60FivePhaseGauge) (P : Board) : Board := fun i => P i + g i

theorem physicalFrame (g h : NativeC60FivePhaseGauge) (P : Board) :
    physical h (rebase g h P) = physical g P := by
  funext v
  exact sub_add_cancel _ _

def compileShift (a : FivePhase) : WuxingRelationWord :=
  if a = 0 then [] else if a = 1 then [.generation] else if a = 2 then [.control]
  else if a = 3 then [.insult] else [.mother]

theorem compiled : ∀ a, (relationWordShift (compileShift a)).1 = a := by decide

def instruction (g : NativeC60FivePhaseGauge) (d : Flow) (P : Board) : Program :=
  fun v => compileShift (relax d (physical g P) v - physical g P v)

def update (g : NativeC60FivePhaseGauge) (d : Flow) (P : Board) :=
  runBoard P (instruction g d P)

theorem updateLaw (g : NativeC60FivePhaseGauge) (d : Flow) (P : Board) :
    physical g (update g d P) = relax d (physical g P) := by
  funext v
  change P v + (relationWordShift (instruction g d P v)).1 + g v = _
  rw [instruction,compiled]
  change P v + (relax d (physical g P) v - (P v + g v)) + g v = _
  abel

theorem updateFrame (g h : NativeC60FivePhaseGauge) (d : Flow) (P : Board) :
    update h d (rebase g h P) = rebase g h (update g d P) := by
  have e : instruction h d (rebase g h P) = instruction g d P := by
    unfold instruction
    rw [physicalFrame]
  unfold update
  rw [e,frameAction]

theorem stableObservation (g : NativeC60FivePhaseGauge) (Z : Site) (d : Flow) (P : Board) :
    globalSame Z (displayBoard g (update g d P)) (displayBoard g P) ∧ closedFlow d ↔
      gradient (physical g P) = d := by
  rw [allEdges,boardTest,← updateLaw]
  have r : rebase g g (update g d P) = update g d P := by
    funext v
    exact add_sub_cancel_right _ _
  rw [r]
  have inj : Function.Injective (physical g) := by
    intro x y e
    funext i
    exact add_right_cancel (congrFun e i)
  rw [inj.eq_iff]

theorem updateThree (g : NativeC60FivePhaseGauge) (d : Flow) (P : Board) :
    physical g (update g d (update g d (update g d P))) = integrate d (physical g P .north) := by
  rw [updateLaw,updateLaw,updateLaw,threeRounds]

theorem recordedStep (g : NativeC60FivePhaseGauge) (d : Flow) (P : Board) (H : Program) :
    recordRun (instruction g d P) (P,H) = (update g d P,fun i => H i ++ instruction g d P i) :=
  rfl

def transmit (e : OrigEdge) (x : Board) : Board :=
  fun v => if v = (endpoints e).2 then x (endpoints e).1 else x v

theorem orderWitness :
    ∃ x : Board, transmit (.crossAligned 0) (transmit (.northSpoke 0) x) ≠
      transmit (.northSpoke 0) (transmit (.crossAligned 0) x) := by
  refine ⟨fun v => if v = .north then 1 else 0,?_⟩
  intro h
  have t := congrFun h (.lower 0)
  exact (by decide : (1 : FivePhase) ≠ 0) t

theorem noncommutingWords (P : Board) (H : Program) :
    recordRun (fun _ => [.control]) (recordRun (fun _ => [.generation]) (P,H)) ≠
    recordRun (fun _ => [.generation]) (recordRun (fun _ => [.control]) (P,H)) := by
  rw [← recordAppend,← recordAppend]
  intro e
  have a := congrArg (fun s : Board × Program => s.2 .north) e
  exact mixed_relation_words_distinct (List.append_cancel_left
    (show H .north ++ [.generation,.control] = H .north ++ [.control,.generation] from a))

def signed : ProcessParity → FivePhase → FivePhase
  | .preserve, x => x
  | .convert, x => -x

theorem signLaw (a b : ProcessParity) (x : FivePhase) :
    signed (composeParity a b) x = signed a (signed b x) := by
  cases a <;> cases b <;> simp [signed,composeParity]

theorem signedGradient (a : ProcessParity) (x : Board) :
    gradient (fun v => signed a (x v)) = fun e => signed a (gradient x e) := by
  funext e
  cases a with
  | preserve => rfl
  | convert => simp only [gradient,signed]; abel

theorem signedDescent (d : Flow) (a : ProcessParity) (h : closedFlow d) :
    closedFlow (fun e => signed a (d e)) := by
  have k := gradientClosed (fun v => signed a (integrate d 0 v))
  rw [signedGradient,integrateExact d 0 h] at k
  exact k

theorem signRelax (a : ProcessParity) (d : Flow) (x : Board) :
    relax (fun e => signed a (d e)) (fun v => signed a (x v)) =
      fun v => signed a (relax d x v) := by
  funext v
  cases a with
  | preserve => rfl
  | convert => cases v <;> simp [relax,signed,sub_eq_add_neg,add_comm]

theorem noLetterFlip (f : WuxingRelation → WuxingRelation)
    (h : ∀ a, delta (f a) = -delta a) : ¬ Function.Injective f := by
  have m : ∀ b, delta b = -delta .generation → b = .mother := by
    intro b
    cases b <;> decide
  intro inj
  have e : WuxingRelation.generation = .child :=
    inj ((m _ (h .generation)).trans (m _ (h .child)).symm)
  cases e

def send (gain cap n : ℕ) := admittedQi (gain*n) cap

theorem account (gain cap n : ℕ) :
    send gain cap n + heldQi (gain*n) cap = gain*n :=
  admitted_plus_held_eq_total _ _

theorem amplify (gain cap n : ℕ) :
    n < send gain cap n ↔ 0 < n ∧ 1 < gain ∧ n < cap := by
  unfold send admittedQi
  rw [lt_min_iff]
  constructor
  · rintro ⟨e,t⟩
    have p : 0 < n := by
      by_contra! h
      rw [show n = 0 by omega,mul_zero] at e
      omega
    have q : 1 < gain := by
      by_contra! h
      have k := Nat.mul_le_mul_right n h
      rw [one_mul] at k
      omega
    exact ⟨p,q,t⟩
  · rintro ⟨p,q,t⟩
    exact ⟨by simpa using Nat.mul_lt_mul_of_pos_right q p,t⟩

theorem suppress (gain cap n : ℕ) :
    send gain cap n < n ↔ 0 < n ∧ (gain = 0 ∨ cap < n) := by
  unfold send admittedQi
  rw [min_lt_iff]
  constructor
  · rintro (e|e)
    · by_cases h : gain = 0
      · exact ⟨by omega,Or.inl h⟩
      · have k := Nat.mul_le_mul_right n (show 1 ≤ gain by omega)
        rw [one_mul] at k
        omega
    · exact ⟨by omega,Or.inr e⟩
  · rintro ⟨p,h|h⟩
    · exact Or.inl (by simpa [h] using p)
    · exact Or.inr h

def balance (gain cap : ℕ) (up down : OrigEdge → ℕ) : Flow :=
  fun e => (send gain cap (up e) : FivePhase) - send gain cap (down e)

theorem cancellation (gain cap : ℕ) (up down : OrigEdge → ℕ) (e : OrigEdge) :
    balance gain cap up down e = 0 ↔
      (send gain cap (up e) : FivePhase) = send gain cap (down e) := sub_eq_zero

theorem saturation (gain cap : ℕ) (up down : OrigEdge → ℕ)
    (hu : ∀ e, cap ≤ gain * up e) (hd : ∀ e, cap ≤ gain * down e) :
    closedFlow (balance gain cap up down) := by
  have h : balance gain cap up down = gradient (fun _ => 0) := by
    funext e
    simp only [balance,send,admittedQi,min_eq_right (hu e),min_eq_right (hd e),
      gradient,sub_self]
  rw [h]
  exact gradientClosed _

end
#print axioms Flow
#print axioms twoHex
#print axioms distinctHex
#print axioms gradient
#print axioms closedAt
#print axioms closedFlow
#print axioms faceEdges
#print axioms gradientClosed
#print axioms integrate
#print axioms anchored
#print axioms ringConstant
#print axioms integrateExact
#print axioms descent
#print axioms translation
#print axioms ambiguity
#print axioms relax
#print axioms threeRounds
#print axioms twoNotEnough
#print axioms fixedTree
#print axioms allEdges
#print axioms defect
#print axioms defectTest
#print axioms singleFault
#print axioms falseStability
#print axioms physical
#print axioms physicalFrame
#print axioms compileShift
#print axioms compiled
#print axioms instruction
#print axioms update
#print axioms updateLaw
#print axioms updateFrame
#print axioms stableObservation
#print axioms updateThree
#print axioms recordedStep
#print axioms transmit
#print axioms orderWitness
#print axioms noncommutingWords
#print axioms signed
#print axioms signLaw
#print axioms signedGradient
#print axioms signedDescent
#print axioms signRelax
#print axioms noLetterFlip
#print axioms send
#print axioms account
#print axioms amplify
#print axioms suppress
#print axioms balance
#print axioms cancellation
#print axioms saturation
end KUOS.Architecture.DependentOriginationEtaV130
