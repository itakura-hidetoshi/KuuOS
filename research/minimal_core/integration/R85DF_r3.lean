import DEGenerator
import DEAlign
open R85DA R85DB R85DC R85DD R85DE
namespace R85DF
variable {X : Type} (step : X → Bool → X) (out : X → Bool)
abbrev obs := R85CL.trace step out
def part (P : X → Prop) (q : Query) (b : Bool) : X → Prop :=
  fun x => P x ∧ obs step out x q = b

theorem combine (P : X → Prop) (q : Query)
    (l : finiteResponses step out (part step out P q false))
    (r : finiteResponses step out (part step out P q true)) : finiteResponses step out P := by
  obtain ⟨xs,f⟩ := l
  obtain ⟨ys,g⟩ := r
  refine ⟨xs ++ ys,?_⟩
  intro x h
  cases e : obs step out x q with
  | false =>
    obtain ⟨y,k,p,a⟩ := f x ⟨h,e⟩
    exact ⟨y,List.mem_append.mpr (.inl k),p.1,a⟩
  | true =>
    obtain ⟨y,k,p,a⟩ := g x ⟨h,e⟩
    exact ⟨y,List.mem_append.mpr (.inr k),p.1,a⟩

theorem hasPoint (P : X → Prop) (h : ¬ finiteResponses step out P) : ∃ x, P x := by
  apply Classical.byContradiction
  intro no
  exact h ⟨[],fun x p => (no ⟨x,p⟩).elim⟩

theorem splitInfinite (P : X → Prop) (h : ¬ finiteResponses step out P) :
    ∃ q : Query, (∃ x, part step out P q false x) ∧ (∃ x, part step out P q true x) := by
  obtain ⟨a,p⟩ := hasPoint step out P h
  apply Classical.byContradiction
  intro no
  apply h
  refine ⟨[a],fun x k => ⟨a,by simp,p,?_⟩⟩
  intro w
  change obs step out x w = obs step out a w
  cases l : obs step out x w <;> cases r : obs step out a w
  · rfl
  · exact (no ⟨w,⟨x,k,l⟩,⟨a,p,r⟩⟩).elim
  · exact (no ⟨w,⟨a,p,r⟩,⟨x,k,l⟩⟩).elim
  · rfl

theorem buildTree (P : X → Prop) (h : ¬ finiteResponses step out P) (n : Nat) :
    ∃ t : Tree X, Certified (obs step out) P t ∧ leaves t = n+1 := by
  induction n generalizing P with
  | zero =>
    obtain ⟨x,p⟩ := hasPoint step out P h
    exact ⟨.leaf x,p,rfl⟩
  | succ n ih =>
    obtain ⟨q,⟨x,l⟩,⟨y,r⟩⟩ := splitInfinite step out P h
    by_cases a : finiteResponses step out (part step out P q false)
    · obtain ⟨t,k,e⟩ := ih (part step out P q true) (fun b => h (combine step out P q a b))
      exact ⟨.fork q (.leaf x) t,⟨l,k⟩,by simp only [leaves,e]; omega⟩
    · obtain ⟨t,k,e⟩ := ih _ a
      exact ⟨.fork q t (.leaf y),⟨k,r⟩,by simp only [leaves,e]⟩

theorem boundedTrees (P : X → Prop) :
    finiteResponses step out P ↔
      ∃ n : Nat, ∀ t : Tree X, Certified (obs step out) P t → leaves t ≤ n := by
  constructor
  · rintro ⟨xs,f⟩
    refine ⟨xs.length,?_⟩
    intro t k
    apply treeBound (obs step out) (obs step out) P xs t k
    intro x p
    obtain ⟨y,e,_,a⟩ := f x p
    exact ⟨y,e,fun q => (a q).symm⟩
  · rintro ⟨n,f⟩
    apply Classical.byContradiction
    intro no
    obtain ⟨t,k,e⟩ := buildTree step out P no n
    have := f t k
    omega

theorem allDepths (start : X) :
    (∀ d : Nat, Seed step out start d) ↔
      ∀ n : Nat, ∃ t : Tree X, Certified (obs step out) (Here step start) t ∧ leaves t = n+1 := by
  constructor
  · intro all n
    apply buildTree
    apply variableSeeds step out start
    intro m
    obtain ⟨u,v,w,l,k⟩ := all m
    exact ⟨u,v,w,by omega,k⟩
  · intro trees d
    have nf : ¬ finiteResponses step out (Here step start) := by
      intro h
      obtain ⟨n,b⟩ := (boundedTrees step out _).mp h
      obtain ⟨t,k,e⟩ := trees n
      have := b t k
      omega
    have closed : ∀ x b, Here step start x → Here step start (step x b) := by
      rintro x b ⟨u,rfl⟩
      exact ⟨u ++ [b],by simp [List.foldl_append]⟩
    have s : Seed step out start (d+1) := by
      apply Classical.byContradiction
      intro no
      exact nf ((machineIff step out _ closed).mp ((machineGap step out start).mpr ⟨d,no⟩))
    obtain ⟨u,v,w,l,k⟩ := s
    exact downward step out start u v w d (by omega) ((safeIff step out _ _ _).mp k)

theorem bits24 {A : Type} (read : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X) (ok : Certified read P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = read x q)
    (count : 8388608 < leaves t) (bits : Nat) (cap : xs.length ≤ 2^bits) :
    24 ≤ bits := by
  have b := treeBound read decode P xs t ok covers
  apply Classical.byContradiction
  intro n
  have h : (2:Nat)^bits ≤ 2^23 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

theorem activeLift (x y : X) (b : Bool) (w : Query) (eq : out x = out y)
    (h : Safe step out (step x b) (step y b) w)
    (other : ∀ v : Query, v.length < w.length →
      obs step out (step x (!b)) v = obs step out (step y (!b)) v) :
    Safe step out x y (b::w) := .more x y b w eq other h

#print axioms combine
#print axioms hasPoint
#print axioms splitInfinite
#print axioms buildTree
#print axioms boundedTrees
#print axioms allDepths
#print axioms bits24
#print axioms activeLift
end R85DF
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DF.combine, ``R85DF.hasPoint, ``R85DF.splitInfinite, ``R85DF.buildTree, ``R85DF.boundedTrees, ``R85DF.allDepths, ``R85DF.bits24, ``R85DF.activeLift]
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