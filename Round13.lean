import Join12
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG Frontier10 Kansho11 Kansho12
namespace Kansho13
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
def Growth (Q : List Query) (w : Query) :=
  ∃ x y, Here f o x ∧ Here f o y ∧ sig f g Q x = sig f g Q y ∧ obs f g x w ≠ obs f g y w
def Round (Q : List Query) (w : Query) :=
  Growth f g o Q w ∧ ∃ b, ∃ q ∈ Q, w = b::q
def Runs : Nat → List Query → Prop
  | 0, _ => True
  | n+1, Q => ∃ w, Round f g o Q w ∧ Runs n (w::Q)

theorem fresh (Q : List Query) (w : Query) (h : Growth f g o Q w) : w ∉ Q := by
  obtain ⟨x,y,_,_,e,k⟩ := h
  exact fun m => k ((sigIff f g Q x y).mp e w m)

theorem nextRound (Q : List Query) (e : [] ∈ Q) (h : live f g o []) :
    ∃ w, Round f g o Q w := by
  obtain ⟨x,y,p,r,k,b,q,m,n⟩ := (frontierIff f g o).mp h Q e
  exact ⟨b::q,⟨x,y,p,r,(sigIff f g Q x y).mpr k,n⟩,b,q,m,rfl⟩

theorem anyStart (h : live f g o []) (n : Nat) (Q : List Query) (e : [] ∈ Q) :
    Runs f g o n Q := by
  induction n generalizing Q with
  | zero => exact True.intro
  | succ n ih =>
    obtain ⟨w,a⟩ := nextRound f g o Q e h
    exact ⟨w,a,ih _ (List.mem_cons_of_mem _ e)⟩

def tied (Q : List Query) (p : X × X) := decide (sig f g Q p.1 = sig f g Q p.2)
def fuel (Q : List Query) (ps : List (X × X)) := (ps.filter (tied f g Q)).length

theorem falling (Q : List Query) (w : Query) (ps : List (X × X)) :
    fuel f g (w::Q) ps ≤ fuel f g Q ps ∧
    (∀ p ∈ ps, tied f g Q p = true → tied f g (w::Q) p = false →
      fuel f g (w::Q) ps < fuel f g Q ps) := by
  induction ps with
  | nil => simp [fuel]
  | cons p ps ih =>
    have sub : tied f g (w::Q) p = true → tied f g Q p = true := by
      intro a
      have k := of_decide_eq_true a
      exact decide_eq_true ((sigIff f g Q _ _).mpr (fun q m =>
        (sigIff f g (w::Q) _ _).mp k q (List.mem_cons_of_mem _ m)))
    have count (R : List Query) : fuel f g R (p::ps) =
        fuel f g R ps + (if tied f g R p then 1 else 0) := by
      cases l : tied f g R p <;> simp [fuel,List.filter_cons,l]
    rw [count,count]
    have a := ih.1
    have b : (if tied f g (w::Q) p then 1 else 0 : Nat) ≤
        (if tied f g Q p then 1 else 0 : Nat) := by
      by_cases a1 : tied f g (w::Q) p = true
      · simp [a1,sub a1]
      simp [a1]
    refine ⟨by omega,?_⟩
    intro z m t u
    rcases List.mem_cons.mp m with rfl | r
    · simp [t,u]; omega
    have d := ih.2 z r t u
    omega

def Bank (xs : List X) := ∀ x, Here f o x → ∃ a ∈ xs, ∀ w, obs f g x w = obs f g a w
def pairs (xs : List X) := xs.flatMap fun a => xs.map fun b => (a,b)

theorem decrease (xs : List X) (k : Bank f g o xs) (Q : List Query) (w : Query)
    (h : Growth f g o Q w) : fuel f g (w::Q) (pairs xs) < fuel f g Q (pairs xs) := by
  obtain ⟨x,y,p,r,e,z⟩ := h
  obtain ⟨a,m,s⟩ := k x p
  obtain ⟨b,l,t⟩ := k y r
  apply (falling f g Q w (pairs xs)).2 (a,b)
  · exact List.mem_flatMap.mpr ⟨a,m,List.mem_map.mpr ⟨b,l,rfl⟩⟩
  · exact decide_eq_true ((sigIff f g Q a b).mpr
      (fun q i => (s q).symm.trans (((sigIff f g Q x y).mp e q i).trans (t q))))
  · have n : sig f g (w::Q) a ≠ sig f g (w::Q) b := by
      intro u
      exact z ((s w).trans (((sigIff f g _ a b).mp u w (by simp)).trans (t w).symm))
    exact decide_eq_false n

theorem bounded (xs : List X) (k : Bank f g o xs) (n : Nat) (Q : List Query)
    (h : Runs f g o n Q) : n ≤ fuel f g Q (pairs xs) := by
  induction n generalizing Q with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    rw [Runs] at h
    obtain ⟨w,a,b⟩ := h
    exact Nat.lt_of_le_of_lt (ih _ b) (decrease f g o xs k Q w a.1)

theorem runsIff (Q : List Query) (e : [] ∈ Q) :
    live f g o [] ↔ ∀ n, Runs f g o n Q := by
  refine ⟨fun h n => anyStart f g o h n Q e,?_⟩
  intro h
  apply (nonfinite f g o).mpr
  rintro ⟨xs,k⟩
  have b : Bank f g o xs := by
    intro x p
    obtain ⟨a,m,_,s⟩ := k x p
    exact ⟨a,m,s⟩
  exact Nat.not_succ_le_self _ (bounded f g o xs b _ Q (h (fuel f g Q (pairs xs)+1)))
end Kansho13
#print axioms Kansho13.fresh
#print axioms Kansho13.nextRound
#print axioms Kansho13.anyStart
#print axioms Kansho13.falling
#print axioms Kansho13.decrease
#print axioms Kansho13.bounded
#print axioms Kansho13.runsIff
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Kansho13.fresh, ``Kansho13.nextRound, ``Kansho13.anyStart, ``Kansho13.falling, ``Kansho13.decrease, ``Kansho13.bounded, ``Kansho13.runsIff]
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