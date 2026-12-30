import Window20

/-! Finite refinements, uniform witnesses and towers. Copyright Hidetoshi Itakura. -/
open R85DD Window20
namespace Tower21
set_option autoImplicit false
set_option maxHeartbeats 3000000

def Agree (S : List Query) (u v : Hist) : Prop :=
  ∀ q ∈ S, answer u q = answer v q

theorem boundWords (S : List Query) : ∃ d : ℕ, ∀ w ∈ S, w.length < d := by
  induction S with
  | nil => exact ⟨0,by simp⟩
  | cons x xs ih =>
    obtain ⟨d,h⟩ := ih
    refine ⟨x.length+d+1,?_⟩
    intro w m
    rcases List.mem_cons.mp m with rfl|k
    · omega
    · have := h w k
      omega

theorem refineAt (S : List Query) (i : ℕ) :
    ∃ q : Query, q ∉ S ∧ (∀ w ∈ S, w.length < q.length) ∧
      (∀ u v, Agree (q::S) u v → Agree S u v) ∧
      ∃ u v, DHScale.close i (runH u) (runH v) ∧ Agree S u v ∧ ¬ Agree (q::S) u v := by
  obtain ⟨d,h⟩ := boundWords S
  obtain ⟨u,v,c,a,q,e,b⟩ := exactWindow i d
  refine ⟨q,fun m => ?_,fun w m => ?_,?_,u,v,c,fun w m => a w (h w m),?_⟩
  · have := h q m
    omega
  · have := h w m
    omega
  · exact fun _ _ k w m => k w (List.mem_cons.mpr (.inr m))
  · exact fun k => b (k q (by simp))

theorem noPrediction (S : List Query) :
    ∃ q : Query, ∀ predict : List Bool → Bool, ∃ u : Hist,
      predict (S.map (answer u)) ≠ answer u q := by
  obtain ⟨q,_,_,_,u,v,_,h,k⟩ := refineAt S 1
  refine ⟨q,?_⟩
  intro predict
  have same : S.map (answer u) = S.map (answer v) := List.map_congr_left h
  by_cases e : predict (S.map (answer u)) = answer u q
  · refine ⟨v,fun f => k ?_⟩
    intro w m
    rcases List.mem_cons.mp m with rfl|t
    · exact e.symm.trans ((congrArg predict same).trans f)
    · exact h w t
  · exact ⟨u,e⟩

theorem finitePool {A : Type} (pool : List A) (ok : A → Query → Prop)
    (loc : ∀ S : List Query, ∃ a ∈ pool, ∀ q ∈ S, ok a q) :
    ∃ a ∈ pool, ∀ q, ok a q := by
  classical
  induction pool with
  | nil =>
    obtain ⟨a,m,_⟩ := loc []
    simp at m
  | cons a xs ih =>
    by_cases all : ∀ q, ok a q
    · exact ⟨a,by simp,all⟩
    push Not at all
    obtain ⟨q,n⟩ := all
    have rest : ∀ S : List Query, ∃ b ∈ xs, ∀ w ∈ S, ok b w := by
      intro S
      obtain ⟨b,m,h⟩ := loc (q::S)
      rcases List.mem_cons.mp m with rfl|t
      · exact (n (h q (by simp))).elim
      · exact ⟨b,t,fun w p => h w (List.mem_cons.mpr (.inr p))⟩
    obtain ⟨b,m,h⟩ := ih rest
    exact ⟨b,List.mem_cons.mpr (.inr m),h⟩

theorem uniform (r : List Query → Query → Bool) (h : Compatible r) :
    (∃ u, ∀ S : List Query, ∀ q ∈ S, answer u q = r S q) ↔
    ∃ pool : List Hist, ∀ S : List Query, ∃ u ∈ pool, ∀ q ∈ S, answer u q = r S q := by
  constructor
  · rintro ⟨u,t⟩
    exact ⟨[u],fun S => ⟨u,by simp,t S⟩⟩
  · rintro ⟨pool,t⟩
    apply (Window20.realize r h).mpr
    have loc : ∀ S : List Query, ∃ u ∈ pool, ∀ q ∈ S, answer u q = r [q] q := by
      intro S
      obtain ⟨u,m,a⟩ := t S
      refine ⟨u,m,?_⟩
      intro q k
      exact (a q k).trans (h [q] S (fun w hw => (List.mem_singleton.mp hw).symm ▸ k) q (by simp)).symm
    obtain ⟨u,_,a⟩ := finitePool pool (fun u q => answer u q = r [q] q) loc
    exact ⟨u,a⟩

theorem unboundedExample :
    (∀ S : List Query, ∃ d : ℕ, ∀ q ∈ S, q.length < d) ∧
    ¬ ∃ d : ℕ, ∀ q : Query, q.length < d := by
  refine ⟨boundWords,?_⟩
  rintro ⟨d,h⟩
  have t := h (List.replicate d true)
  simp at t

variable {X : ℕ → Type} (down : ∀ n, X (n+1) → X n)
def Lift (x : X 0) (s : ∀ n, X n) : Prop :=
  s 0 = x ∧ ∀ n, down n (s (n+1)) = s n

theorem liftExists (onto : ∀ n, Function.Surjective (down n)) (x : X 0) :
    ∃ s, Lift down x s := by
  let up (n : ℕ) (a : X n) := Classical.choose (onto n a)
  let s : ∀ n, X n := Nat.rec (motive := X) x up
  exact ⟨s,rfl,fun n => Classical.choose_spec (onto n (s n))⟩

theorem liftUnique (inj : ∀ n, Function.Injective (down n))
    (x : X 0) (s t : ∀ n, X n) (a : Lift down x s) (b : Lift down x t) : s = t := by
  funext n
  induction n with
  | zero => exact a.1.trans b.1.symm
  | succ n ih => exact inj n ((a.2 n).trans (ih.trans (b.2 n).symm))

theorem lostAboveThree :
    ∃ s t : ℕ → Bool, (∀ n ≤ 3, s n = t n) ∧ s 4 ≠ t 4 := by
  refine ⟨fun _ => false,fun n => decide (4 ≤ n),?_,by decide⟩
  intro n h
  simp [show ¬4 ≤ n by omega]

#print axioms boundWords
#print axioms refineAt
#print axioms noPrediction
#print axioms finitePool
#print axioms uniform
#print axioms unboundedExample
#print axioms liftExists
#print axioms liftUnique
#print axioms lostAboveThree
end Tower21
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Tower21.boundWords, ``Tower21.refineAt, ``Tower21.noPrediction, ``Tower21.finitePool, ``Tower21.uniform, ``Tower21.unboundedExample, ``Tower21.liftExists, ``Tower21.liftUnique, ``Tower21.lostAboveThree]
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

