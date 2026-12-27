import DGLive
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG
namespace R85DH
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (start : X)
def Net (R : X → X → Prop) :=
  ∃ xs : List X, ∀ x, Here step start x → ∃ y ∈ xs, Here step start y ∧ R x y

theorem nearWitness (h : live step out start []) (R : X → X → Prop)
    (net : Net step start R) :
    ∃ x y, Here step start x ∧ Here step start y ∧ R x y ∧
      ∃ w : Query, obs step out x w ≠ obs step out y w := by
  obtain ⟨xs,cover⟩ := net
  apply Classical.byContradiction
  intro no
  apply (nonfinite step out start).mp h
  refine ⟨xs,?_⟩
  intro x p
  obtain ⟨y,e,q,r⟩ := cover x p
  refine ⟨y,e,q,?_⟩
  intro w
  apply Classical.byContradiction
  intro ne
  exact no ⟨x,y,p,q,r,w,fun eq => ne eq.symm⟩

theorem reachStep (x : X) (p : Here step start x) (b : Bool) :
    Here step start (step x b) := by
  obtain ⟨u,rfl⟩ := p
  exact ⟨u++[b],by simp [List.foldl_append]⟩

theorem firstCross (R : X → X → Prop)
    (stable : ∀ x y, R x y → out x = out y → ∀ b, R (step x b) (step y b))
    (w : Query) (x y : X) (p : Here step start x) (q : Here step start y)
    (r : R x y) (d : obs step out x w ≠ obs step out y w) :
    ∃ a b, Here step start a ∧ Here step start b ∧ R a b ∧ out a ≠ out b := by
  induction w generalizing x y with
  | nil => exact ⟨x,y,p,q,r,d⟩
  | cons b w ih =>
    by_cases k : out x = out y
    · exact ih _ _ (reachStep step start x p b) (reachStep step start y q b) (stable x y r k b) d
    · exact ⟨x,y,p,q,r,k⟩

theorem crossing (h : live step out start []) (R : X → X → Prop)
    (net : Net step start R)
    (stable : ∀ x y, R x y → out x = out y → ∀ b, R (step x b) (step y b)) :
    ∃ a b, Here step start a ∧ Here step start b ∧ R a b ∧ out a ≠ out b := by
  obtain ⟨x,y,p,q,r,w,d⟩ := nearWitness step out start h R net
  exact firstCross step out start R stable w x y p q r d

theorem finiteBarrier :
    finiteResponses step out (Here step start) ↔
    ∃ R : X → X → Prop, Net step start R ∧
      (∀ x y, R x y → out x = out y → ∀ b, R (step x b) (step y b)) ∧
      (∀ x y, Here step start x → Here step start y → R x y → out x = out y) := by
  constructor
  · rintro ⟨xs,k⟩
    refine ⟨fun x y => ∀ w, obs step out y w = obs step out x w,⟨xs,k⟩,?_,?_⟩
    · intro x y h _ b w
      exact h (b::w)
    · intro x y _ _ h
      exact (h []).symm
  · rintro ⟨R,n,s,k⟩
    apply Classical.byContradiction
    intro no
    obtain ⟨x,y,p,q,r,d⟩ := crossing step out start ((nonfinite step out start).mpr no) R n s
    exact d (k x y p q r)

#print axioms nearWitness
#print axioms reachStep
#print axioms firstCross
#print axioms crossing
#print axioms finiteBarrier
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.nearWitness, ``R85DH.reachStep, ``R85DH.firstCross, ``R85DH.crossing, ``R85DH.finiteBarrier]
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