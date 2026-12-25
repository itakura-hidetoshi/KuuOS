import KUOS.Architecture.DependentOriginationEtaV128

/-! C60 five-relation observations and actions. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.WuxingCyclicPaths
open CategoryTheory Opposite Kuu.F112.Physical
open KUOS.Architecture.C60PhaseObservationV1
open KUOS.Architecture.DependentOriginationEtaV125
open KUOS.Architecture.DependentOriginationEtaV126
open KUOS.Architecture.DependentOriginationEtaV127
open KUOS.Architecture.DependentOriginationEtaV128
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 4000000
set_option maxRecDepth 8192

noncomputable section
universe u
abbrev Board := Vertex → FivePhase
abbrev Program := Vertex → WuxingRelationWord

def advance (p : FivePhase) (w : WuxingRelationWord) := p + (relationWordShift w).1

theorem advanceAppend (p : FivePhase) (a b : WuxingRelationWord) :
    advance p (a ++ b) = advance (advance p a) b := by
  simp [advance,add_assoc]

theorem advanceState (s : WuxingFibonacciState) (w : WuxingRelationWord) :
    (applyRelationWord w s).phase = advance s.phase w := applyRelationWord_phase w s

def runBoard (P : Board) (W : Program) : Board := fun v => advance (P v) (W v)

theorem idle (P : Board) : runBoard P (fun _ => []) = P := by
  funext v
  simp [runBoard,advance]

theorem successive (P : Board) (U W : Program) :
    runBoard P (fun v => U v ++ W v) = runBoard (runBoard P U) W :=
  funext fun v => advanceAppend (P v) (U v) (W v)

variable (g h : NativeC60FivePhaseGauge)
def rebase (P : Board) : Board := fun v => P v + g v - h v

theorem frameCocycle (k : NativeC60FivePhaseGauge) (P : Board) :
    rebase h k (rebase g h P) = rebase g k P := by
  funext v
  unfold rebase
  abel

theorem frameAction (P : Board) (W : Program) :
    runBoard (rebase g h P) W = rebase g h (runBoard P W) := by
  funext v
  change P v + g v - h v + (relationWordShift (W v)).1 =
    P v + (relationWordShift (W v)).1 + g v - h v
  simp only [sub_eq_add_neg]
  rw [add_right_comm (P v + g v) (-(h v)),add_right_comm (P v) (g v)]

abbrev Panel (v : Vertex) := ↥(support (.face (.pentagon v)))
abbrev Field60 := ringSheaf.obj.obj (op ⊤)

def glue (f : ∀ v, Panel v → FivePhase) : Field60 :=
  fun x => f x.val.endpoint ⟨x.val,rfl⟩

def restrictPanel (v : Vertex) (a : Field60) : Panel v → FivePhase :=
  observations.map (homOfLE (le_top : support (.face (.pentagon v)) ≤ ⊤)).op a

theorem glueOn (f : ∀ v, Panel v → FivePhase) (v : Vertex) :
    restrictPanel v (glue f) = f v := by
  funext x
  rcases x with ⟨d,hd⟩
  change d.endpoint = v at hd
  subst v
  rfl

theorem glueUnique (f : ∀ v, Panel v → FivePhase) (a : Field60) :
    a = glue f ↔ ∀ v, restrictPanel v a = f v := by
  constructor
  · rintro rfl v
    exact glueOn f v
  · intro e
    funext x
    exact congrFun (e x.val.endpoint) ⟨x.val,rfl⟩

def displayBoard (P : Board) : Field60 := glue fun v => mark v (chart g v (P v))

theorem displayFrame (P : Board) :
    displayBoard g P = displayBoard h (rebase g h P) := by
  unfold displayBoard
  apply congrArg glue
  funext v
  rw [changeFrame g h v]
  rfl

theorem displayFaithful : Function.Injective (displayBoard g) := by
  intro P Q e
  funext v
  have t := congrArg (restrictPanel v) e
  unfold displayBoard at t
  rw [glueOn,glueOn] at t
  exact (chart g v).injective (markInjective v t)

def globalSame (Z : Site) (a b : Field60) : Prop :=
  let E := sectionEvaluation Z ⊤
  Nonempty (E.inverse.obj ⟨a⟩ ≅ E.inverse.obj ⟨b⟩)

include g in
theorem globalPanels (Z : Site) (a b : Field60) :
    globalSame Z a b ↔ ∀ v, restrictPanel v a = restrictPanel v b := by
  dsimp only [globalSame]
  rw [globalTest Z g]
  exact forall_congr' fun v => (readChart g v).injective.eq_iff

theorem boardTest (Z : Site) (P Q : Board) :
    globalSame Z (displayBoard g P) (displayBoard h Q) ↔ rebase g h P = Q := by
  rw [displayFrame g h]
  dsimp only [globalSame]
  rw [detect]
  exact (displayFaithful h).eq_iff

theorem programTest (Z : Site) (P : Board) (U W : Program) :
    globalSame Z (displayBoard g (runBoard P U))
      (displayBoard h (runBoard (rebase g h P) W)) ↔
      ∀ v, (relationWordShift (U v)).1 = (relationWordShift (W v)).1 := by
  rw [boardTest,← frameAction]
  rw [funext_iff]
  exact forall_congr' fun v => ⟨fun e => add_left_cancel e,fun e => congrArg ((rebase g h P v) + ·) e⟩

def delta (r : WuxingRelation) := (relationShift r).1

theorem collision (a b : WuxingRelation) :
    delta a = delta b ↔ a = b ∨ (a = .generation ∧ b = .child) ∨
      (a = .child ∧ b = .generation) := by
  cases a <;> cases b <;> decide

def tag (r : WuxingRelation) : FivePhase := if r = .child then 1 else 0

theorem codeExact (a b : WuxingRelation) :
    delta a = delta b ∧ tag a = tag b ↔ a = b := by
  cases a <;> cases b <;> decide

theorem minimalTag {B : Type u} (t : WuxingRelation → B) :
    Function.Injective (fun r => (delta r,t r)) ↔ t .generation ≠ t .child := by
  constructor
  · intro inj e
    have k : WuxingRelation.generation = .child := inj (Prod.ext rfl e)
    cases k
  · intro e a b k
    have j := congrArg Prod.snd k
    have m₀ := congrArg Prod.fst k
    rcases (collision a b).mp m₀ with m | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
    · exact m
    · exact (e j).elim
    · exact (e j.symm).elim

variable (Z : Site) (v : Vertex)
def channel (p d e : FivePhase) : Prop :=
  sameProbe Z v (phaseMark g v p d) (phaseMark h v (p + g v - h v) e)

def agreeTrace (extra : Bool) : FivePhase → WuxingRelationWord → WuxingRelationWord → Prop
  | _, [], [] => True
  | p, a :: u, b :: w =>
      channel g h Z v p (delta a) (delta b) ∧
      (extra = true → channel g h Z v p (tag a) (tag b)) ∧
      agreeTrace extra (p + delta a) u w
  | _, _, _ => False

theorem rawTrace (p : FivePhase) (u w : WuxingRelationWord) :
    agreeTrace g h Z v false p u w ↔ u.map delta = w.map delta := by
  induction u generalizing w p with
  | nil => cases w <;> simp [agreeTrace]
  | cons a u ih =>
    cases w with
    | nil => simp [agreeTrace]
    | cons b w => simp [agreeTrace,channel,probeShift,ih]

theorem exactTrace (p : FivePhase) (u w : WuxingRelationWord) :
    agreeTrace g h Z v true p u w ↔ u = w := by
  induction u generalizing w p with
  | nil => cases w <;> simp [agreeTrace]
  | cons a u ih =>
    cases w with
    | nil => simp [agreeTrace]
    | cons b w =>
      simp only [agreeTrace,channel,probeShift,ih,true_implies,List.cons.injEq]
      rw [← and_assoc,codeExact]

theorem traceAppend (p : FivePhase) (a b c : WuxingRelationWord) :
    agreeTrace g h Z v true p (a ++ b) (a ++ c) ↔
      agreeTrace g h Z v true (advance p a) b c := by
  simp [exactTrace]

theorem recoverProgram (P : Board) (U W : Program) :
    (∀ i, agreeTrace g h Z i true (P i) (U i) (W i)) ↔ U = W := by
  simp only [exactTrace,funext_iff]

theorem aliasExample (p : FivePhase) :
    agreeTrace g h Z v false p [.generation] [.child] ∧
    ¬ agreeTrace g h Z v true p [.generation] [.child] := by
  rw [rawTrace,exactTrace]
  exact ⟨rfl,by decide⟩

theorem mixedExample (p : FivePhase) (s : WuxingFibonacciState) :
    applyRelationWord [.generation,.control] s = applyRelationWord [.control,.generation] s ∧
    ¬ agreeTrace g h Z v false p [.generation,.control] [.control,.generation] := by
  rw [rawTrace]
  exact ⟨WuxingCyclicPaths.mixed_relation_words_same_state_action s,by decide⟩

/- A concrete irreversible action, keeping every local word. -/
def recordRun (W : Program) (s : Board × Program) : Board × Program :=
  (runBoard s.1 W,fun i => s.2 i ++ W i)

theorem recordAppend (U W : Program) (s : Board × Program) :
    recordRun (fun i => U i ++ W i) s = recordRun W (recordRun U s) := by
  simp only [recordRun,successive,List.append_assoc]

theorem recordFrame (W : Program) (P : Board) (H : Program) :
    recordRun W (rebase g h P,H) =
      (rebase g h (recordRun W (P,H)).1,(recordRun W (P,H)).2) :=
  Prod.ext (frameAction g h P W) rfl

theorem recordRecovery (P : Board) (H U W : Program) :
    recordRun U (P,H) = recordRun W (P,H) ↔
    ∀ i, agreeTrace g h Z i true (P i) (U i) (W i) := by
  rw [recoverProgram]
  constructor
  · intro e
    funext i
    have t := congrArg (fun s : Board × Program => s.2 i) e
    exact List.append_cancel_left (show H i ++ U i = H i ++ W i from t)
  · rintro rfl
    rfl

theorem recordSurjective (W : Program) :
    Function.Surjective (recordRun W) ↔ ∀ i, W i = [] := by
  constructor
  · intro e i
    obtain ⟨s,hx⟩ := e (fun _ => 0, fun _ => [])
    have t : s.2 i ++ W i = [] := congrArg (fun b : Board × Program => b.2 i) hx
    simp at t
    exact t.2
  · intro e s
    have hW : W = fun _ => [] := funext e
    subst W
    exact ⟨s,by simp [recordRun,idle]⟩

theorem cycleObstruction (P : Board) (_i₀ : Vertex) :
    runBoard P (fun _ => [.control,.insult]) = P ∧
    ¬ Function.Surjective (recordRun (fun _ => [.control,.insult])) := by
  constructor
  · funext i
    change P i + (relationWordShift [.control,.insult]).1 = P i
    rw [show (relationWordShift [.control,.insult]).1 = 0 from control_insult_word_phase_closed,add_zero]
  · intro e
    have t := (recordSurjective _).mp e _i₀
    cases t

section Action
section Generic
variable {C : Type u} [Category.{u} C] {A : C} (L : Dart → WuxingRelation → (A ⟶ A))

def execute : FivePhase → WuxingRelationWord → (A ⟶ A)
  | _, [] => 𝟙 A
  | p, a :: w => L (position g v p) a ≫ execute (p + delta a) w

theorem firstStep (p : FivePhase) (a : WuxingRelation) (u : WuxingRelationWord) :
    advance p (a :: u) = advance (p + delta a) u := by
  simp [advance,delta,add_assoc]

theorem executeAppend (p : FivePhase) (u w : WuxingRelationWord) :
    execute g v L p (u ++ w) = execute g v L p u ≫ execute g v L (advance p u) w := by
  induction u generalizing p with
  | nil => simp [execute,advance]
  | cons a u ih =>
    simp only [List.cons_append,execute,firstStep,ih,Category.assoc]

theorem executeFrame (p : FivePhase) (w : WuxingRelationWord) :
    execute g v L p w = execute h v L (p + g v - h v) w := by
  induction w generalizing p with
  | nil => rfl
  | cons a w ih =>
    rw [execute,execute,positionCovariant g h v p,ih]
    rw [show p + delta a + g v - h v = p + g v - h v + delta a by abel]

end Generic
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K)
  {A : F.obj ⟨op X⟩} (L : Dart → WuxingRelation → (A ⟶ A))

theorem observedAppend (p : FivePhase) (u w : WuxingRelationWord) :
    (observe J F X).map (execute g v L p (u ++ w)) =
    (observe J F X).map (execute g v L p u) ≫
    (observe J F X).map (execute g v L (advance p u) w) := by
  rw [executeAppend,Functor.map_comp]

theorem actionKernel (p : FivePhase) (u w : WuxingRelationWord) :
    (observe J F X).map (execute g v L p u) =
      (observe J F X).map (execute h v L (p + g v - h v) w) ↔
    localAgreement J F X (execute g v L p u) (execute g v L p w) := by
  rw [← executeFrame g h v L p w,observedKernel]

theorem returnCriterion (p : FivePhase) (w : WuxingRelationWord) :
    ¬ IsIso ((observe J F X).map (execute g v L p w)) ↔
      ¬ localReturn J F (execute g v L p w) :=
  retainedIff J F _

theorem aliasAction :
    (∀ i p, (observe J F X).map (execute g i L p [.generation]) =
      (observe J F X).map (execute g i L p [.child])) ↔
      ∀ d, localAgreement J F X (L d .generation) (L d .child) := by
  rw [← testEverywhere g (fun d => localAgreement J F X (L d .generation) (L d .child))]
  simp only [execute,Category.comp_id,observedKernel]

theorem factorCriterion :
    (∀ i p (u w : WuxingRelationWord), agreeTrace g h Z i false p u w →
      (observe J F X).map (execute g i L p u) =
      (observe J F X).map (execute g i L p w)) ↔
      ∀ d, localAgreement J F X (L d .generation) (L d .child) := by
  constructor
  · intro H
    exact (aliasAction g J F X L).mp (fun i p => H i p _ _ (aliasExample g h Z i p).1)
  · intro H i p u w t
    rw [rawTrace] at t
    induction u generalizing w p with
    | nil =>
      cases w with
      | nil => rfl
      | cons => cases t
    | cons a u ih =>
      cases w with
      | nil => cases t
      | cons b w =>
        simp only [List.map_cons,List.cons.injEq] at t
        obtain ⟨e,k⟩ := t
        have m : (observe J F X).map (L (position g i p) a) =
            (observe J F X).map (L (position g i p) b) := by
          have j := (observedKernel J F X _ _).mpr (H (position g i p))
          rcases (collision a b).mp e with rfl | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
          · rfl
          · exact j
          · exact j.symm
        simp only [execute,Functor.map_comp,m,e,ih (p := p + delta b) (w := w) k]

end Action
end
#print axioms Board
#print axioms Program
#print axioms advance
#print axioms advanceAppend
#print axioms advanceState
#print axioms runBoard
#print axioms idle
#print axioms successive
#print axioms rebase
#print axioms frameCocycle
#print axioms frameAction
#print axioms Panel
#print axioms Field60
#print axioms glue
#print axioms restrictPanel
#print axioms glueOn
#print axioms glueUnique
#print axioms displayBoard
#print axioms displayFrame
#print axioms displayFaithful
#print axioms globalSame
#print axioms globalPanels
#print axioms boardTest
#print axioms programTest
#print axioms delta
#print axioms collision
#print axioms tag
#print axioms codeExact
#print axioms minimalTag
#print axioms channel
#print axioms agreeTrace
#print axioms rawTrace
#print axioms exactTrace
#print axioms traceAppend
#print axioms recoverProgram
#print axioms aliasExample
#print axioms mixedExample
#print axioms recordRun
#print axioms recordAppend
#print axioms recordFrame
#print axioms recordRecovery
#print axioms recordSurjective
#print axioms cycleObstruction
#print axioms execute
#print axioms firstStep
#print axioms executeAppend
#print axioms executeFrame
#print axioms observedAppend
#print axioms actionKernel
#print axioms returnCriterion
#print axioms aliasAction
#print axioms factorCriterion
end KUOS.Architecture.DependentOriginationEtaV129
