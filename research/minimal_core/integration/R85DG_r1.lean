import DFResponse
open R85DA R85DB R85DC R85DD R85DE R85DF
namespace R85DG
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (start : X)

def realizes (w : Query) := ∃ u v : Query,
  Safe step out (u.foldl step start) (v.foldl step start) w

def live (w : Query) := ∀ n : Nat, ∃ r : Query, n ≤ r.length ∧
  realizes step out start (r.reverse ++ w)

theorem dropPrefix (p w : Query) (h : realizes step out start (p ++ w)) :
    realizes step out start w := by
  obtain ⟨u,v,e⟩ := h
  refine ⟨u ++ p,v ++ p,?_⟩
  simp only [List.foldl_append]
  exact (safeIff step out _ _ w).mpr
    (strip step out p w _ _ ((safeIff step out _ _ _).mp e))

theorem witness (w : Query) (h : live step out start w) :
    realizes step out start w := by
  obtain ⟨r,_,e⟩ := h 0
  exact dropPrefix step out start r.reverse w e

theorem limitBranch (w : Query) (h : live step out start w) :
    ∃ b : Bool, live step out start (b::w) := by
  classical
  by_cases c : live step out start (false::w)
  · exact ⟨false,c⟩
  have bad : ∃ k : Nat, ¬ ∃ r : Query, k ≤ r.length ∧
      realizes step out start (r.reverse ++ (false::w)) :=
    Classical.not_forall.mp c
  obtain ⟨k,no⟩ := bad
  refine ⟨true,?_⟩
  intro n
  obtain ⟨r,l,e⟩ := h (k+n+1)
  cases r with
  | nil => simp at l
  | cons b r =>
    simp only [List.length_cons] at l
    simp only [List.reverse_cons,List.append_assoc,List.singleton_append] at e
    cases b with
    | false => exact (no ⟨r,by omega,e⟩).elim
    | true => exact ⟨r,by omega,e⟩

theorem liveRoot :
    live step out start [] ↔ ∀ n, Seed step out start n := by
  constructor
  · intro h
    have ex : ∀ n : Nat, ∃ w : Query, w.length = n ∧ live step out start w := by
      intro n
      induction n with
      | zero => exact ⟨[],rfl,h⟩
      | succ n ih =>
        obtain ⟨w,l,p⟩ := ih
        obtain ⟨b,q⟩ := limitBranch step out start w p
        exact ⟨b::w,by simp [l],q⟩
    intro n
    obtain ⟨w,l,p⟩ := ex n
    obtain ⟨u,v,e⟩ := witness step out start w p
    exact ⟨u,v,w,l,e⟩
  · intro all n
    obtain ⟨u,v,w,l,e⟩ := all n
    refine ⟨w.reverse,by simp [l],?_⟩
    rw [List.reverse_reverse,List.append_nil]
    exact ⟨u,v,e⟩

theorem nonfinite :
    live step out start [] ↔ ¬ finiteResponses step out (Here step start) := by
  rw [liveRoot,allDepths]
  constructor
  · intro trees fin
    obtain ⟨n,h⟩ := (boundedTrees step out _).mp fin
    obtain ⟨t,p,e⟩ := trees n
    have := h t p
    omega
  · intro h n
    exact buildTree step out _ h n

theorem exactDepth (x y : X) (u v : Query)
    (h : Safe step out x y u) (g : Safe step out x y v) : u.length = v.length := by
  obtain ⟨a,b⟩ := (safeIff step out _ _ _).mp h
  obtain ⟨c,d⟩ := (safeIff step out _ _ _).mp g
  have l : ¬ u.length < v.length := fun t => b (c u t)
  have r : ¬ v.length < u.length := fun t => d (a v t)
  omega

theorem bits25 {A : Type} (read : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X) (ok : Certified read P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = read x q)
    (count : 16777216 < leaves t) (bits : Nat) (cap : xs.length ≤ 2^bits) :
    25 ≤ bits := by
  have b := treeBound read decode P xs t ok covers
  apply Classical.byContradiction
  intro n
  have h : (2:Nat)^bits ≤ 2^24 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

#print axioms dropPrefix
#print axioms witness
#print axioms limitBranch
#print axioms liveRoot
#print axioms nonfinite
#print axioms exactDepth
#print axioms bits25
end R85DG
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DG.dropPrefix, ``R85DG.witness, ``R85DG.limitBranch, ``R85DG.liveRoot, ``R85DG.nonfinite, ``R85DG.exactDepth, ``R85DG.bits25]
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