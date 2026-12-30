import Edge11
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH Frontier10 Kansho11
namespace Kansho12
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
def Refines (D : X → Prop) (A B : List Query) :=
  ∀ x y, D x → D y → sig f g A x = sig f g A y → sig f g B x = sig f g B y
def Coherent (D : X → Prop) (A : List Query) :=
  ∀ x y, D x → D y → sig f g A x = sig f g A y →
    ∀ b, sig f g A (f x b) = sig f g A (f y b)
def Invariant (D : X → Prop) :=
  D o ∧ ∀ x, D x → ∀ b, D (f x b)

theorem joint (A B : List Query) (x y : X) :
    sig f g (A++B) x = sig f g (A++B) y ↔
    sig f g A x = sig f g A y ∧ sig f g B x = sig f g B y := by
  rw [sigIff,sigIff,sigIff]
  simp only [List.mem_append]
  constructor
  · exact fun h => ⟨fun q m => h q (.inl m),fun q m => h q (.inr m)⟩
  exact fun h q m => m.elim (h.1 q) (h.2 q)

theorem least (D : X → Prop) (A B C : List Query) :
    Refines f g D C (A++B) ↔ Refines f g D C A ∧ Refines f g D C B := by
  constructor
  · intro h
    exact ⟨fun x y a b e => ((joint f g A B x y).mp (h x y a b e)).1,
      fun x y a b e => ((joint f g A B x y).mp (h x y a b e)).2⟩
  exact fun h x y a b e => (joint f g A B x y).mpr ⟨h.1 x y a b e,h.2 x y a b e⟩

theorem combine (D : X → Prop) (A B : List Query)
    (h : Coherent f g D A) (k : Coherent f g D B) : Coherent f g D (A++B) := by
  intro x y p r e b
  obtain ⟨a,c⟩ := (joint f g A B x y).mp e
  exact (joint f g A B _ _).mpr ⟨h x y p r a b,k x y p r c b⟩

theorem compress (D : X → Prop) (A C : List Query) (h : Coherent f g D A)
    (keep : Refines f g D C A) (sub : ∀ w ∈ C, w ∈ A) : Coherent f g D C := by
  intro x y p r e b
  apply (sigIff f g C _ _).mpr
  exact fun q m => (sigIff f g A _ _).mp (h x y p r (keep x y p r e) b) q (sub q m)

theorem inside (D : X → Prop) (h : Invariant f o D) (x : X) (p : Here f o x) : D x := by
  obtain ⟨w,rfl⟩ := p
  have k : ∀ y, D y → D (w.foldl f y) := by
    induction w with
    | nil => exact fun _ m => m
    | cons b w ih => exact fun y m => ih _ (h.2 y m b)
  exact k o h.1

theorem noSplit (D : X → Prop) (Q : List Query) (h : Invariant f o D)
    (c : Coherent f g D Q) : ¬ Split f g o Q := by
  rintro ⟨x,y,p,r,e,b,q,m,z⟩
  have k := c x y (inside f o D h x p) (inside f o D h y r) ((sigIff f g Q x y).mpr e) b
  exact z ((sigIff f g Q _ _).mp k q m)

theorem coverIff : live f g o [] ↔ ∀ D : X → Prop, Invariant f o D →
    ∀ Q : List Query, [] ∈ Q → ¬ Coherent f g D Q := by
  constructor
  · exact fun l D h Q m c => noSplit f g o D Q h c ((frontierIff f g o).mp l Q m)
  intro k
  apply (frontierIff f g o).mpr
  intro Q m
  apply Classical.byContradiction
  intro n
  obtain ⟨T,t⟩ := tableOfStop f g o Q n
  apply k (Here f o) ⟨⟨[],rfl⟩,fun x p b => reachStep f o x p b⟩ Q m
  intro x y p r e b
  rw [← t x p b,← t y r b,e]

theorem finiteJoint (D : X → Prop) (A B C : List Query)
    (inv : Invariant f o D) (h : Coherent f g D A) (k : Coherent f g D B)
    (a : Refines f g D C A) (b : Refines f g D C B)
    (sub : ∀ w ∈ C, w ∈ A++B) (m : [] ∈ C) :
    finiteResponses f g (Here f o) :=
  stopped f g o C m (noSplit f g o D C inv
    (compress f g D (A++B) C (combine f g D A B h k)
      ((least f g D A B C).mpr ⟨a,b⟩) sub))

theorem forced (D : X → Prop) (A C : List Query) (keep : Refines f g D C A)
    (w : Query) (x y : X) (p : D x) (r : D y) (sub : ∀ q ∈ C, q ∈ A)
    (diff : sig f g A x ≠ sig f g A y)
    (onlyW : ∀ q ∈ A, q ≠ w → obs f g x q = obs f g y q) : w ∈ C := by
  apply Classical.byContradiction
  intro n
  apply diff
  apply keep x y p r
  apply (sigIff f g C x y).mpr
  intro q m
  exact onlyW q (sub q m) (fun e => n (e ▸ m))
end Kansho12
#print axioms Kansho12.joint
#print axioms Kansho12.least
#print axioms Kansho12.combine
#print axioms Kansho12.compress
#print axioms Kansho12.inside
#print axioms Kansho12.noSplit
#print axioms Kansho12.coverIff
#print axioms Kansho12.finiteJoint
#print axioms Kansho12.forced
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Kansho12.joint, ``Kansho12.least, ``Kansho12.combine, ``Kansho12.compress, ``Kansho12.inside, ``Kansho12.noSplit, ``Kansho12.coverIff, ``Kansho12.finiteJoint, ``Kansho12.forced]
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