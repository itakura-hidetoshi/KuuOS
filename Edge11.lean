import Frontier10
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG Frontier10
namespace Kansho11
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
abbrev Table := List Bool → Bool → List Bool
def sig (Q : List Query) (x : X) := Q.map (obs f g x)

theorem sigIff (Q : List Query) (x y : X) : sig f g Q x = sig f g Q y ↔
    ∀ q ∈ Q, obs f g x q = obs f g y q := by
  induction Q with
  | nil => simp [sig]
  | cons q qs ih =>
    simp only [sig,List.map_cons,List.cons.injEq,List.forall_mem_cons]
    exact and_congr Iff.rfl ih

def Valid (Q : List Query) (T : Table) :=
  ∀ x, Here f o x → ∀ b, T (sig f g Q x) b = sig f g Q (f x b)

theorem validStops (Q : List Query) (T : Table) (h : Valid f g o Q T) :
    ¬ Split f g o Q := by
  rintro ⟨x,y,p,r,a,b,q,m,e⟩
  have eq := (sigIff f g Q x y).mpr a
  have t : sig f g Q (f x b) = sig f g Q (f y b) := by
    rw [← h x p b,← h y r b,eq]
  exact e ((sigIff f g Q _ _).mp t q m)

theorem tableOfStop (Q : List Query) (h : ¬ Split f g o Q) :
    ∃ T, Valid f g o Q T := by
  classical
  let P := fun s x => Here f o x ∧ sig f g Q x = s
  let pick := fun s => if a : ∃ x, P s x then Classical.choose a else o
  refine ⟨fun s b => sig f g Q (f (pick s) b),?_⟩
  intro x p b
  have a : ∃ y, P (sig f g Q x) y := ⟨x,p,rfl⟩
  have k : P (sig f g Q x) (pick (sig f g Q x)) := by
    unfold pick
    rw [dif_pos a]
    exact Classical.choose_spec a
  apply (sigIff f g Q _ _).mpr
  intro q m
  apply Classical.byContradiction
  exact fun e => h ⟨_,x,k.1,p,(sigIff f g Q _ _).mp k.2,b,q,m,e⟩

theorem oneHistory : live f g o [] ↔ ∀ Q : List Query, [] ∈ Q → ∀ T : Table,
    ∃ u : Query, ∃ b, T (sig f g Q (u.foldl f o)) b ≠ sig f g Q (f (u.foldl f o) b) := by
  rw [frontierIff]
  constructor
  · intro l Q m T
    apply Classical.byContradiction
    intro n
    apply validStops f g o Q T _ (l Q m)
    rintro x ⟨u,rfl⟩ b
    apply Classical.byContradiction
    exact fun k => n ⟨u,b,k⟩
  intro a Q m
  apply Classical.byContradiction
  intro n
  obtain ⟨T,k⟩ := tableOfStop f g o Q n
  obtain ⟨u,b,e⟩ := a Q m T
  exact e (k _ ⟨u,rfl⟩ b)

def Backed (Q : List Query) (T : Table) (s : List Bool) (b : Bool) :=
  ∃ x, Here f o x ∧ sig f g Q x = s ∧ T s b = sig f g Q (f x b)

theorem repair (Q : List Query) (T : Table) (y : X) (r : Here f o y) (b : Bool)
    (a : Backed f g o Q T (sig f g Q y) b)
    (e : T (sig f g Q y) b ≠ sig f g Q (f y b)) :
    ∃ x, Here f o x ∧ (∀ q ∈ Q, obs f g x q = obs f g y q) ∧
      ∃ q ∈ Q, obs f g x (b::q) ≠ obs f g y (b::q) ∧ (b::q) ∉ Q ∧ Here f o y := by
  obtain ⟨x,p,t,k⟩ := a
  have l := (sigIff f g Q x y).mp t
  refine ⟨x,p,l,?_⟩
  apply Classical.byContradiction
  intro n
  apply e
  rw [k]
  apply (sigIff f g Q _ _).mpr
  intro q m
  apply Classical.byContradiction
  intro z
  exact n ⟨q,m,z,fun h => z (l _ h),r⟩

theorem missing (Q : List Query) (T : Table) (y : X) (r : Here f o y) (b : Bool)
    (h : ¬ Backed f g o Q T (sig f g Q y) b) :
    T (sig f g Q y) b ≠ sig f g Q (f y b) :=
  fun e => h ⟨y,r,rfl,e⟩

theorem halt (Q : List Query) (m : [] ∈ Q) (T : Table) (h : Valid f g o Q T) :
    finiteResponses f g (Here f o) :=
  stopped f g o Q m (validStops f g o Q T h)
end Kansho11
#print axioms Kansho11.sigIff
#print axioms Kansho11.validStops
#print axioms Kansho11.tableOfStop
#print axioms Kansho11.oneHistory
#print axioms Kansho11.repair
#print axioms Kansho11.missing
#print axioms Kansho11.halt
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Kansho11.sigIff, ``Kansho11.validStops, ``Kansho11.tableOfStop, ``Kansho11.oneHistory, ``Kansho11.repair, ``Kansho11.missing, ``Kansho11.halt]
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