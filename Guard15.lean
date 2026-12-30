import Adapt14
import Action13
import Lean

/-! Counterexamples, transition descent and transported gate tests.
Copyright Hidetoshi Itakura. Research only. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH
open Frontier10 Kansho11 Kansho12 Kansho13
namespace Guard15
set_option autoImplicit false

section
variable {X : Type} (f : X → Bool → X) (g : X → Bool)
def separates (Q : List Query) (p : X × X) :=
  sig f g Q p.1 ≠ sig f g Q p.2
def passes (Q : List Query) (tests : List (X × X)) :=
  ∀ p ∈ tests, separates f g Q p
def lost (A C : List Query) (p : X × X) :=
  separates f g A p ∧ sig f g C p.1 = sig f g C p.2

theorem exactGuard (D : X → Prop) (A C : List Query) :
    Refines f g D C A ↔ ∀ x y, D x → D y → ¬ lost f g A C (x,y) := by
  constructor
  · exact fun h x y p r z => z.1 (h x y p r z.2)
  exact fun k x y p r t => Classical.byContradiction (fun n => k x y p r ⟨n,t⟩)

theorem newTest (A C : List Query) (s : List (X × X)) (p : X × X)
    (ok : passes f g C s) (bad : lost f g A C p) :
    p ∉ s ∧ ¬ passes f g C (p::s) :=
  ⟨fun h => ok p h bad.2,fun h => h p (by simp) bad.2⟩

/-- Number of still unprotected rows. Repeated rows are harmless. -/
noncomputable def left (s B : List (X × X)) : Nat := by
  classical
  exact (B.filter fun p => decide (p ∉ s)).length

theorem addRow (s B : List (X × X)) (p : X × X) :
    left (p::s) B ≤ left s B ∧
      (p ∈ B → p ∉ s → left (p::s) B < left s B) := by
  classical
  have count (t : List (X × X)) (x : X × X) (xs : List (X × X)) :
      left t (x::xs) = left t xs + (if x ∈ t then 0 else 1) := by
    by_cases h : x ∈ t <;> simp [left,h]
  induction B with
  | nil => simp [left]
  | cons x xs ih =>
    rw [count,count]
    have le : (if x ∈ p::s then 0 else 1 : Nat) ≤ (if x ∈ s then 0 else 1 : Nat) := by
      by_cases h : x ∈ s <;> simp [h]
      split <;> decide
    have a := ih.1
    refine ⟨by omega,?_⟩
    intro m n
    rcases List.mem_cons.mp m with rfl | k
    · simp [n] <;> omega
    have := ih.2 k n
    omega

/-- Only a solver which satisfies the accumulated tests may emit a new example.
    No monotonicity of the selected vocabulary is assumed. -/
def rounds (A : List Query) (B : List (X × X)) : Nat → List (X × X) → Prop
  | 0, _ => True
  | n+1, s => ∃ C, passes f g C s ∧ ∃ p ∈ B, lost f g A C p ∧ rounds A B n (p::s)

theorem terminate (A : List Query) (B : List (X × X)) (n : Nat) (s : List (X × X))
    (h : rounds f g A B n s) : n ≤ left s B := by
  induction n generalizing s with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    rw [rounds] at h
    obtain ⟨C,ok,p,m,l,r⟩ := h
    exact Nat.lt_of_le_of_lt (ih _ r) ((addRow s B p).2 m (newTest f g A C s p ok l).1)

theorem restore (A C : List Query) (p : X × X) (h : lost f g A C p) :
    ∃ w ∈ A, w ∉ C ∧ separates f g (w::C) p := by
  apply Classical.byContradiction
  intro no
  apply h.1
  apply (sigIff f g A _ _).mpr
  intro w m
  apply Classical.byContradiction
  intro diff
  exact no ⟨w,m,fun a => diff ((sigIff f g C _ _).mp h.2 w a),
    fun a => diff ((sigIff f g (w::C) _ _).mp a w (by simp))⟩

/-- Descend BOTH outgoing observations through a common action per class. -/
theorem descent (D : X → Prop) (Q : List Query) :
    Coherent f g D Q ↔ ∃ T : Table, ∀ x, D x → ∀ b,
      T (sig f g Q x) b = sig f g Q (f x b) := by
  let ok := fun x (a : Bool → List Bool) => D x → ∀ b, a b = sig f g Q (f x b)
  change Coherent f g D Q ↔ ∃ T : Table, ∀ x, ok x (T (sig f g Q x))
  rw [Action13.factor]
  constructor
  · intro h u
    by_cases e : ∃ x, D x ∧ sig f g Q x = u
    · obtain ⟨x,p,s⟩ := e
      exact ⟨fun b => sig f g Q (f x b),fun y t r b => h x y p r (s.trans t.symm) b⟩
    exact ⟨fun _ => [],fun x t p => False.elim (e ⟨x,p,t⟩)⟩
  intro h x y p r e b
  obtain ⟨a,k⟩ := h (sig f g Q y)
  exact (k x e p b).symm.trans (k y rfl r b)

theorem transportTable (o : X) (D : X → Prop) (Q C : List Query)
    (inv : Invariant f o D) (table : Coherent f g D Q)
    (safe : ∀ x y, D x → D y → ¬ lost f g Q C (x,y))
    (back : Refines f g D Q C) : ∃ T, Valid f g o C T := by
  have co : Coherent f g D C := fun x y p r e b =>
    back _ _ (inv.2 x p b) (inv.2 y r b)
      (table x y p r ((exactGuard f g D Q C).mpr safe x y p r e) b)
  obtain ⟨T,k⟩ := (descent f g D C).mp co
  exact ⟨T,fun x p => k x (inside f o D inv x p)⟩
end

/-- Universal protection by positive tests. If no retained support is
contained in the new support, its complement is an explicit countermodel. -/
theorem implication {I W : Type} (supports : I → W → Prop) (goal : W → Prop) :
    (∀ take : W → Prop, (∀ i, ∃ w, supports i w ∧ take w) → ∃ w, goal w ∧ take w) ↔
      ∃ i, ∀ w, supports i w → goal w := by
  constructor
  · intro h
    apply Classical.byContradiction
    intro bad
    have alt : ∀ i, ∃ w, supports i w ∧ ¬ goal w := by
      intro i
      apply Classical.byContradiction
      intro n
      exact bad ⟨i,fun w k => Classical.byContradiction (fun m => n ⟨w,k,m⟩)⟩
    obtain ⟨_,p,n⟩ := h (fun w => ¬ goal w) alt
    exact n p
  rintro ⟨i,t⟩ take h
  obtain ⟨w,k,a⟩ := h i
  exact ⟨w,t w k,a⟩

theorem protectsAll {I W : Type} (supports : I → W → Prop) (kept : I → Prop) :
    (∀ take : W → Prop, (∀ i, kept i → ∃ w, supports i w ∧ take w) →
      ∀ j, ∃ w, supports j w ∧ take w) ↔
      ∀ j, ∃ i, kept i ∧ ∀ w, supports i w → supports j w := by
  constructor
  · intro h j
    obtain ⟨i,k⟩ := (implication (fun i : Subtype kept => supports i.val) (supports j)).mp
      (fun take a => h take (fun i p => a ⟨i,p⟩) j)
    exact ⟨i.val,i.property,k⟩
  intro h take a j
  obtain ⟨i,k,m⟩ := h j
  obtain ⟨w,p,r⟩ := a i k
  exact ⟨w,m w p,r⟩

open DHScale
variable (out : State → Bool)

/-- Replay the decisions from the left trajectory on both sides.
    These are algebraic paths, even when the right trajectory would switch. -/
def replay : Query → State → State → State
  | [], _, y => y
  | b::w, x, y => replay w (step out x b) (step (fun _ => out x) y b)

theorem sound (w : Query) (x y : State)
    (h : out (w.foldl (step out) x) ≠ out (replay out w x y)) :
    ∃ v : Query, v.length ≤ w.length ∧ obs (step out) out x v ≠ obs (step out) out y v := by
  induction w generalizing x y with
  | nil => exact ⟨[],Nat.le_refl _,h⟩
  | cons b w ih =>
    by_cases e : out x = out y
    · have k : step (fun _ => out x) y b = step out y b := by unfold step; rw [e]
      rw [replay,k] at h
      obtain ⟨v,n,d⟩ := ih _ _ h
      exact ⟨b::v,Nat.succ_le_succ n,d⟩
    exact ⟨[],Nat.zero_le _,e⟩

/-- One moving centre per index. Each fixed word needs only a tail modulus.
    No common rational limit state, witness depth, or response cardinality is input. -/
def tube (x : Nat → State) :=
  ∀ w : Query, ∃ n : Nat, ∀ i ≥ n, ∀ y, close i (w.foldl (step out) (x i)) y →
    out (w.foldl (step out) (x i)) = out y

def crosses (x : Nat → State) :=
  ∀ n : Nat, ∃ i ≥ n, ∃ y, Here (step out) root (x i) ∧ Here (step out) root y ∧
    close i (x i) y ∧ ∃ w : Query, out (w.foldl (step out) (x i)) ≠ out (replay out w (x i) y)

theorem along (x : Nat → State) (h : tube out x) (w : Query) :
    ∃ n : Nat, ∀ i ≥ n, ∀ y, close i (x i) y →
      obs (step out) out (x i) w = obs (step out) out y w := by
  induction w generalizing x with
  | nil => exact h []
  | cons b w ih =>
    obtain ⟨n,p⟩ := h []
    obtain ⟨m,q⟩ := ih (fun i => step out (x i) b) (fun u => h (b::u))
    refine ⟨n+m,?_⟩
    intro i l y a
    exact q i (by omega) _ (stable out i _ _ a (p i (by omega) y a) b)

theorem window (x : Nat → State) (h : tube out x) (Q : List Query) :
    ∃ n : Nat, ∀ i ≥ n, ∀ y, close i (x i) y →
      sig (step out) out Q (x i) = sig (step out) out Q y := by
  let P := fun w (n : Nat) => ∀ i ≥ n, ∀ y, close i (x i) y →
    obs (step out) out (x i) w = obs (step out) out y w
  obtain ⟨n,p⟩ := uniformList P (fun _ _ _ l a i k => a i (Nat.le_trans l k))
    (along out x h) Q
  exact ⟨n,fun i l y a => (sigIff _ _ _ _ _).mpr (fun w m => p w m i l y a)⟩

theorem grow (x : Nat → State) (t : tube out x) (c : crosses out x) (Q : List Query) :
    ∃ w, Growth (step out) out root Q w := by
  obtain ⟨n,p⟩ := window out x t Q
  obtain ⟨i,k,y,a,b,r,w,s⟩ := c n
  obtain ⟨v,_,d⟩ := sound out w (x i) y s
  exact ⟨v,x i,y,a,b,p i k y r,d⟩

theorem growthLive (h : ∀ Q, ∃ w, Growth (step out) out root Q w) :
    live (step out) out root [] := by
  apply (R85DI.escape _ _ _).mpr
  intro d
  obtain ⟨w,x,y,p,r,e,n⟩ := h (probes d)
  exact ⟨x,y,p,r,fun q l => (sigIff _ _ _ _ _).mp e q (includes d q l),w,n⟩

theorem blocked (x : Nat → State) (c : crosses out x)
    (fin : finiteResponses (step out) out (Here (step out) root)) :
    ∃ w : Query, ∀ n : Nat, ∃ i ≥ n, ∃ y, close i (w.foldl (step out) (x i)) y ∧
      out (w.foldl (step out) (x i)) ≠ out y := by
  classical
  apply Classical.byContradiction
  intro no
  refine (nonfinite _ _ _).mp ?_ fin
  apply growthLive out
  refine grow out x ?_ c
  intro w
  apply Classical.byContradiction
  intro miss
  apply no
  refine ⟨w,?_⟩
  intro n
  apply Classical.byContradiction
  intro bad
  apply miss
  exact ⟨n,fun i k y a => Classical.byContradiction (fun d => bad ⟨i,k,y,a,d⟩)⟩
end Guard15

/- Search only the current goal and its local proof parameters. The term
   constructor is V10's kernel-checked macro. No environment-wide premise search. -/
open Lean Meta Elab Tactic in
elab "route15" : tactic => withMainContext do
  let g ← getMainGoal
  let target ← instantiateMVars (← g.getType)
  logInfo m!"OPEN15 {target}"
  let mut facts : Array (Expr × Expr) := #[]
  for d in ← getLCtx do
    if !d.isImplementationDetail && (← isProp d.type) then
      let ty ← instantiateMVars d.type
      logInfo m!"INPUT15 {d.userName} : {ty}"
      facts := facts.push (d.toExpr,ty.consumeMData)
  for (bc,s) in facts do
    if let .forallE _ b c _ := s then
      if !c.hasLooseBVars && (← isDefEq c target) && !(← isDefEq b target) then
        for (ab,t) in facts do
          if let .forallE _ a b' _ := t then
            if !b'.hasLooseBVars && (← isDefEq b b') && !(← isDefEq a b) && !(← isDefEq a target) then
              for (h,u) in facts do
                if ← isDefEq a u then
                  let term := mkApp6 (mkConst ``compose10) a b target h ab bc
                  unless ← isDefEq (← inferType term) target do throwError "bad route"
                  logInfo m!"SOLVED15 {term}"
                  g.assign term
                  replaceMainGoal []
                  return
              logInfo m!"NEEDS15 {a}"
  throwError "NO_ROUTE15"

namespace Guard15
open DHScale
variable (out : State → Bool) (x : Nat → State)

theorem movingLive (c : crosses out x) (t : tube out x) :
    live (step out) out root [] := by
  have last : (∀ Q, ∃ w, Growth (step out) out root Q w) → live (step out) out root [] := growthLive out
  have firstStep : tube out x → ∀ Q, ∃ w, Growth (step out) out root Q w :=
    fun h => grow out x h c
  route15

theorem movingInfinite (c : crosses out x) (t : tube out x) :
    ¬ finiteResponses (step out) out (Here (step out) root) := by
  have firstStep : tube out x → live (step out) out root [] := movingLive out x c
  have last : live (step out) out root [] → ¬ finiteResponses (step out) out (Here (step out) root) := (nonfinite (step out) out root).mp
  route15
end Guard15
#print axioms Guard15.implication
#print axioms Guard15.protectsAll
#print axioms Guard15.exactGuard
#print axioms Guard15.newTest
#print axioms Guard15.addRow
#print axioms Guard15.terminate
#print axioms Guard15.restore
#print axioms Guard15.descent
#print axioms Guard15.transportTable
#print axioms Guard15.sound
#print axioms Guard15.along
#print axioms Guard15.window
#print axioms Guard15.grow
#print axioms Guard15.growthLive
#print axioms Guard15.blocked
#print axioms Guard15.movingLive
#print axioms Guard15.movingInfinite
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Guard15.implication, ``Guard15.protectsAll, ``Guard15.exactGuard, ``Guard15.newTest, ``Guard15.addRow, ``Guard15.terminate, ``Guard15.restore, ``Guard15.descent, ``Guard15.transportTable, ``Guard15.sound, ``Guard15.along, ``Guard15.window, ``Guard15.grow, ``Guard15.growthLive, ``Guard15.blocked, ``Guard15.movingLive, ``Guard15.movingInfinite]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"
