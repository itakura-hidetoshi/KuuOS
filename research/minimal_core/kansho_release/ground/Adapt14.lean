import Bridge13
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG Kansho11 Kansho12 Kansho13 Bridge13
namespace Adapt14
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
abbrev Keeps := Refines f g (Here f o)
def Better (Q R : List Query) := Keeps f g o R Q ∧ ¬ Keeps f g o Q R
def Stages : Nat → List Query → Prop
  | 0, _ => True
  | n+1, Q => ∃ R, Better f g o Q R ∧ Stages n R

theorem compose {A B C : List Query} (a : Keeps f g o C B) (b : Keeps f g o B A) :
    Keeps f g o C A := fun x y p r e => b x y p r (a x y p r e)

theorem witness {Q R : List Query} (h : Better f g o Q R) :
    ∃ w ∈ R, Growth f g o Q w := by
  apply Classical.byContradiction
  intro n
  apply h.2
  intro x y p r e
  apply (sigIff f g R x y).mpr
  intro q m
  apply Classical.byContradiction
  exact fun k => n ⟨q,m,x,y,p,r,e,k⟩

theorem strictAdd (Q : List Query) (w : Query) (t : Growth f g o Q w) :
    Better f g o Q (w::Q) := by
  constructor
  · intro x y _ _ e
    exact (sigIff f g Q x y).mpr (fun q m =>
      (sigIff f g (w::Q) x y).mp e _ (List.mem_cons_of_mem _ m))
  obtain ⟨x,y,p,r,e,z⟩ := t
  exact fun h => z ((sigIff f g (w::Q) x y).mp (h x y p r e) w (by simp))

theorem recompile {Q R C : List Query} (h : Better f g o Q R)
    (keep : Keeps f g o C R) : Better f g o Q C :=
  ⟨compose f g o keep h.1,fun e => h.2 (compose f g o e keep)⟩

theorem realize {Q R : List Query} (a : [] ∈ Q) (h : Better f g o Q R) :
    ∃ w ∈ R, ∃ C n, Chain f g o Q C n ∧ 0 < n ∧ n ≤ w.length ∧ Better f g o Q C := by
  obtain ⟨w,m,x,y,p,r,e,z⟩ := witness f g o h
  obtain ⟨C,n,c,l,k⟩ := Bridge13.convert f g o Q a w x y p r z
  refine ⟨w,m,C,n,c,Bridge13.strict f g o c x y e k,l,?_,fun b => k (b x y p r e)⟩
  intro u v _ _ t
  exact (sigIff f g Q u v).mpr (fun q j =>
    (sigIff f g C u v).mp t q (preserve f g o c q j))

/-- The shadow list keeps just one new witness per stage, independent of
    which old words the implementation discarded. -/
theorem shadow (xs : List X) (k : Bank f g o xs) (n : Nat) (Q A : List Query)
    (st : Stages f g o n Q) (keep : Keeps f g o Q A) :
    n ≤ fuel f g A (pairs xs) := by
  induction n generalizing Q A with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    rw [Stages] at st
    obtain ⟨R,h,t⟩ := st
    obtain ⟨w,m,x,y,p,r,e,z⟩ := witness f g o h
    have d := decrease f g o xs k A w ⟨x,y,p,r,keep x y p r e,z⟩
    apply Nat.lt_of_le_of_lt _ d
    apply ih R (w::A) t
    intro u v i j b
    apply (sigIff f g (w::A) u v).mpr
    intro q l
    rcases List.mem_cons.mp l with s|s
    · subst q
      exact (sigIff f g R u v).mp b w m
    exact (sigIff f g A u v).mp (keep u v i j (h.1 u v i j b)) q s

theorem unbounded (Q : List Query) (a : [] ∈ Q) :
    live f g o [] ↔ ∀ n, Stages f g o n Q := by
  constructor
  · intro l n
    induction n generalizing Q with
    | zero => exact True.intro
    | succ n ih =>
      obtain ⟨w,b⟩ := nextRound f g o Q a l
      exact ⟨w::Q,strictAdd f g o Q w b.1,ih _ (List.mem_cons_of_mem _ a)⟩
  intro h
  apply (nonfinite f g o).mpr
  rintro ⟨xs,k⟩
  have b : Bank f g o xs := by
    intro x p
    obtain ⟨u,m,_,t⟩ := k x p
    exact ⟨u,m,t⟩
  exact Nat.not_succ_le_self _ (shadow f g o xs b _ Q Q
    (h (fuel f g Q (pairs xs)+1)) (fun _ _ _ _ e => e))
end Adapt14
#print axioms Adapt14.compose
#print axioms Adapt14.witness
#print axioms Adapt14.strictAdd
#print axioms Adapt14.recompile
#print axioms Adapt14.realize
#print axioms Adapt14.shadow
#print axioms Adapt14.unbounded
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Adapt14.compose, ``Adapt14.witness, ``Adapt14.strictAdd, ``Adapt14.recompile, ``Adapt14.realize, ``Adapt14.shadow, ``Adapt14.unbounded]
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