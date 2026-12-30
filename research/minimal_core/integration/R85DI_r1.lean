import DILocal
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale
namespace R85DI
variable (out : State → Bool)
abbrev R := Here (step out) root
def matched (n : Nat) (qs : List Query) (x y : State) :=
  close n x y ∧ ∀ q ∈ qs, obs (step out) out x q = obs (step out) out y q

theorem refinedNet (force : ∀ x : State, x.k = 3 → out x = true) (n : Nat) (qs : List Query) :
    Net (step out) root (matched out n qs) := by
  let P := R out
  have aux (cs : List (Nat × Nat × Nat × Nat)) :
      ∃ xs : List State, ∀ x, P x → DHScale.code n x ∈ cs →
        ∃ y ∈ xs, P y ∧ DHScale.code n x = DHScale.code n y ∧
          ∀ q ∈ qs, obs (step out) out x q = obs (step out) out y q := by
    induction cs with
    | nil => exact ⟨[],fun _ _ h => by simp at h⟩
    | cons c cs ih =>
      obtain ⟨xs,h⟩ := ih
      obtain ⟨ys,k⟩ := representatives (step out) out qs (fun x => P x ∧ DHScale.code n x = c)
      refine ⟨xs++ys,?_⟩
      intro x p m
      rcases List.mem_cons.mp m with t|t
      · obtain ⟨y,a,⟨b,e⟩,u⟩ := k x ⟨p,t⟩
        exact ⟨y,List.mem_append.mpr (.inr a),b,t.trans e.symm,u⟩
      · obtain ⟨y,a,b⟩ := h x p t
        exact ⟨y,List.mem_append.mpr (.inl a),b⟩
  let l := List.range (24*n+1)
  obtain ⟨xs,h⟩ := aux ((List.range 4).flatMap fun k => l.flatMap fun a =>
    l.flatMap fun b => l.map fun c => (k,a,b,c))
  refine ⟨xs,?_⟩
  intro x p
  have g := goodReach out force x p
  have m : x.k < 4 := Nat.lt_succ_of_le g.2.2.2.2
  obtain ⟨y,r,q,e,t⟩ := h x p (List.mem_flatMap.mpr ⟨x.k,List.mem_range.mpr m,
    List.mem_flatMap.mpr ⟨_,List.mem_range.mpr (upper n x.a _ g.1 (by unfold mass;omega)),
    List.mem_flatMap.mpr ⟨_,List.mem_range.mpr (upper n x.b _ g.1 (by unfold mass;omega)),
    List.mem_map.mpr ⟨_,List.mem_range.mpr (upper n x.c _ g.1 (by unfold mass;omega)),rfl⟩⟩⟩⟩)
  have f := goodReach out force y q
  exact ⟨y,r,q,⟨congrArg Prod.fst e,mass y,mass x,f.1,g.1,same n x y g f e,same n y x f g e.symm⟩,t⟩


theorem shortest (x y : State) (w : Query)
    (h : obs (step out) out x w ≠ obs (step out) out y w) :
    ∃ v, Safe (step out) out x y v := by
  suffices aux : ∀ n : Nat, w.length ≤ n → ∃ v, Safe (step out) out x y v from aux _ (Nat.le_refl _)
  intro n
  induction n generalizing w with
  | zero =>
    intro l
    exact ⟨w,(safeIff _ _ _ _ _).mpr ⟨fun v k => by omega,h⟩⟩
  | succ n ih =>
    intro l
    by_cases e : ∀ v : Query, v.length < w.length →
        obs (step out) out x v = obs (step out) out y v
    · exact ⟨w,(safeIff _ _ _ _ _).mpr ⟨e,h⟩⟩
    obtain ⟨v,t⟩ := Classical.not_forall.mp e
    obtain ⟨p,q⟩ := Classical.not_imp.mp t
    exact ih v q (by omega)

theorem terminal (x y : State) (n : Nat) (w : Query)
    (h : Safe (step out) out x y w) (c : close n x y) :
    close n (w.foldl (step out) x) (w.foldl (step out) y) ∧
    out (w.foldl (step out) x) ≠ out (w.foldl (step out) y) := by
  induction w generalizing x y with
  | nil => exact ⟨c,((safeIff _ _ _ _ _).mp h).2⟩
  | cons b w ih =>
    have z := (safeIff _ _ _ _ _).mp h
    have k : out x = out y := z.1 [] (by simp)
    apply ih (step out x b) (step out y b) _ (DHScale.stable out n x y c k b)
    apply (safeIff _ _ _ _ _).mpr
    exact ⟨fun t p => z.1 (b::t) (by simpa using p),z.2⟩

theorem crossingIff (force : ∀ x : State, x.k = 3 → out x = true) :
    live (step out) out root [] ↔ ∀ n : Nat, ∀ qs : List Query,
      ∃ x y, R out x ∧ R out y ∧ matched out n qs x y ∧
        ∃ w : Query, close n (w.foldl (step out) x) (w.foldl (step out) y) ∧
          out (w.foldl (step out) x) ≠ out (w.foldl (step out) y) := by
  constructor
  · intro l n qs
    obtain ⟨x,y,p,q,e,w,d⟩ := nearWitness _ _ _ l _ (refinedNet out force n qs)
    obtain ⟨v,t⟩ := shortest out x y w d
    exact ⟨x,y,p,q,e,v,terminal out x y n v t e.1⟩
  · intro h
    apply (escape _ _ _).mpr
    intro d
    obtain ⟨x,y,p,q,e,w,_,t⟩ := h (d+1) (probes d)
    exact ⟨x,y,p,q,fun v k => e.2 v (includes d v k),w,t⟩
end R85DI

#print axioms R85DI.refinedNet
#print axioms R85DI.shortest
#print axioms R85DI.terminal
#print axioms R85DI.crossingIff
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.refinedNet, ``R85DI.shortest, ``R85DI.terminal, ``R85DI.crossingIff]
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