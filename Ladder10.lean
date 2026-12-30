import DILocal
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG
namespace Kansho10
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)

def Ladder (x y : Nat → X) (w : Nat → Query) : Prop :=
  ∀ i, Here f o (x i) ∧ Here f o (y i) ∧
    obs f g (x i) (w i) ≠ obs f g (y i) (w i) ∧
    ∀ j, j < i → obs f g (x i) (w j) = obs f g (y i) (w j)

theorem stabilize (xs : List X) (w : Nat → Query) :
    ∃ d, ∀ a ∈ xs, ∀ b ∈ xs, (∃ i, obs f g a (w i) ≠ obs f g b (w i)) →
      ∃ i < d, obs f g a (w i) ≠ obs f g b (w i) := by
  let P := fun a b d => (∃ i, obs f g a (w i) ≠ obs f g b (w i)) →
      ∃ i < d, obs f g a (w i) ≠ obs f g b (w i)
  have up : ∀ a b i j, i ≤ j → P a b i → P a b j := by
    intro a b i j e h k
    obtain ⟨n,l,r⟩ := h k
    exact ⟨n,Nat.lt_of_lt_of_le l e,r⟩
  have each : ∀ a b, ∃ d, P a b d := by
    intro a b
    by_cases h : ∃ i, obs f g a (w i) ≠ obs f g b (w i)
    · obtain ⟨i,p⟩ := h
      exact ⟨i+1,fun _ => ⟨i,Nat.lt_succ_self _,p⟩⟩
    exact ⟨0,fun e => False.elim (h e)⟩
  exact uniformList (fun a d => ∀ b ∈ xs, P a b d)
    (fun a i j k h b m => up a b i j k (h b m))
    (fun a => uniformList (P a) (up a) (each a) xs) xs

theorem infiniteOfLadder (x y : Nat → X) (w : Nat → Query) (h : Ladder f g o x y w) :
    ¬ finiteResponses f g (Here f o) := by
  rintro ⟨xs,k⟩
  obtain ⟨d,p⟩ := stabilize f g xs w
  obtain ⟨u,v,n,e⟩ := h d
  obtain ⟨a,r,_,s⟩ := k _ u
  obtain ⟨b,t,_,l⟩ := k _ v
  have A : ∀ z, obs f g (x d) z = obs f g a z := s
  have B : ∀ z, obs f g (y d) z = obs f g b z := l
  rw [A,B] at n
  obtain ⟨i,j,m⟩ := p a r b t ⟨d,n⟩
  exact m ((A _).symm.trans ((e i j).trans (B _)))

theorem ladderIff : live f g o [] ↔ ∃ x y w, Ladder f g o x y w := by
  constructor
  · intro h
    have k : ∀ i : Nat, ∃ x y : X, ∃ w : Query, Here f o x ∧ Here f o y ∧
        w.length = i ∧ Safe f g x y w := by
      intro i
      obtain ⟨u,v,w,l,p⟩ := (liveRoot f g o).mp h i
      exact ⟨_,_,w,⟨u,rfl⟩,⟨v,rfl⟩,l,p⟩
    let x := fun i => Classical.choose (k i)
    have a := fun i => Classical.choose_spec (k i)
    let y := fun i => Classical.choose (a i)
    have b := fun i => Classical.choose_spec (a i)
    let w := fun i => Classical.choose (b i)
    have z : ∀ i, Here f o (x i) ∧ Here f o (y i) ∧
        (w i).length = i ∧ Safe f g (x i) (y i) (w i) := fun i => Classical.choose_spec (b i)
    refine ⟨x,y,w,?_⟩
    intro i
    obtain ⟨p,q,l,r⟩ := z i
    obtain ⟨u,v⟩ := (safeIff _ _ _ _ _).mp r
    exact ⟨p,q,v,fun j m => u (w j) (by rw [l,(z j).2.2.1]; exact m)⟩
  rintro ⟨x,y,w,h⟩
  exact (nonfinite f g o).mpr (infiniteOfLadder f g o x y w h)
end Kansho10
#print axioms Kansho10.stabilize
#print axioms Kansho10.infiniteOfLadder
#print axioms Kansho10.ladderIff
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Kansho10.stabilize, ``Kansho10.infiniteOfLadder, ``Kansho10.ladderIff]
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