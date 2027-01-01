import Round13
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH Frontier10 Kansho11 Kansho12 Kansho13
namespace Bridge13
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
inductive Chain (Q : List Query) : List Query → Nat → Prop where
  | nil : Chain Q Q 0
  | snoc {R n w} : Chain Q R n → Round f g o R w → Chain Q (w::R) (n+1)

theorem preserve {Q R : List Query} {n : Nat} (c : Chain f g o Q R n) :
    ∀ w ∈ Q, w ∈ R := by
  induction c with
  | nil => exact fun _ m => m
  | snoc _ _ ih => exact fun w m => List.mem_cons_of_mem _ (ih w m)

theorem convert (Q : List Query) (e : [] ∈ Q) (w : Query)
    (x y : X) (p : Here f o x) (r : Here f o y) (d : obs f g x w ≠ obs f g y w) :
    ∃ R n, Chain f g o Q R n ∧ n ≤ w.length ∧ sig f g R x ≠ sig f g R y := by
  induction w generalizing x y with
  | nil =>
    exact ⟨Q,0,.nil,Nat.zero_le _,fun m => d ((sigIff f g Q x y).mp m [] e)⟩
  | cons b w ih =>
    obtain ⟨R,n,c,l,k⟩ := ih (f x b) (f y b) (reachStep f o x p b) (reachStep f o y r b) d
    by_cases h : sig f g R x = sig f g R y
    · have t : ∃ q ∈ R, obs f g (f x b) q ≠ obs f g (f y b) q := by
        apply Classical.byContradiction
        intro no
        apply k
        apply (sigIff f g R _ _).mpr
        intro q m
        apply Classical.byContradiction
        exact fun z => no ⟨q,m,z⟩
      obtain ⟨q,m,z⟩ := t
      have a : Round f g o R (b::q) := ⟨⟨x,y,p,r,h,z⟩,b,q,m,rfl⟩
      exact ⟨_,n+1,.snoc c a,Nat.succ_le_succ l,
        fun v => z ((sigIff f g ((b::q)::R) x y).mp v (b::q) (by simp))⟩
    exact ⟨R,n,c,Nat.le_trans l (Nat.le_succ _),h⟩

theorem strict {Q R : List Query} {n : Nat} (c : Chain f g o Q R n)
    (x y : X) (t : sig f g Q x = sig f g Q y) (k : sig f g R x ≠ sig f g R y) :
    0 < n := by
  cases c with
  | nil => exact False.elim (k t)
  | snoc => exact Nat.zero_lt_succ _
end Bridge13
#print axioms Bridge13.preserve
#print axioms Bridge13.convert
#print axioms Bridge13.strict
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Bridge13.preserve, ``Bridge13.convert, ``Bridge13.strict]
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