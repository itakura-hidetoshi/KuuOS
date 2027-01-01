import Tower21

/-! Bounded oracle search and the actual response tower. Copyright Hidetoshi Itakura. -/
open R85DD Window20 Tower21
namespace Search22
set_option autoImplicit false
set_option maxHeartbeats 3000000

def words : ℕ → List Query
  | 0 => [[]]
  | n+1 => [] :: ((words n).map (List.cons false) ++ (words n).map (List.cons true))

theorem covers (n : ℕ) (w : Query) (h : w.length ≤ n) : w ∈ words n := by
  induction n generalizing w with
  | zero =>
    cases w with
    | nil => simp [words]
    | cons => simp at h
  | succ n ih =>
    cases w with
    | nil => simp [words]
    | cons b w =>
      have m := ih w (by simpa using h)
      rw [words]
      apply List.mem_cons.mpr
      apply Or.inr
      apply List.mem_append.mpr
      cases b with
      | false => exact Or.inl (List.mem_map.mpr ⟨w,m,rfl⟩)
      | true => exact Or.inr (List.mem_map.mpr ⟨w,m,rfl⟩)

def scan (read : Hist → Query → Bool) (S : List Query) (n : ℕ) : Bool :=
  (words n).any fun u => (words n).any fun v =>
    (words n).any fun q =>
      (S.all fun w => decide (read u w = read v w)) &&
        decide (read u q ≠ read v q)

theorem spec (S : List Query) (n : ℕ) :
    scan answer S n = true ↔
    ∃ u ∈ words n, ∃ v ∈ words n, ∃ q ∈ words n,
      Agree S u v ∧ answer u q ≠ answer v q := by
  simp only [scan,List.any_eq_true,Bool.and_eq_true,List.all_eq_true,decide_eq_true_eq,Agree]

theorem eventuallyFind (S : List Query) :
    ∃ N : ℕ, ∀ n ≥ N, scan answer S n = true := by
  obtain ⟨d,h⟩ := boundWords S
  obtain ⟨u,v,_,a,q,e,b⟩ := exactWindow 1 d
  refine ⟨u.length+v.length+d,?_⟩
  intro n hn
  exact (spec S n).mpr ⟨u,covers n u (by omega),v,covers n v (by omega),
    q,covers n q (by omega),fun w m => a w (h w m),b⟩

theorem strictStep (S : List Query) (n : ℕ) (hit : scan answer S n = true) :
    ∃ q ∈ words n, q ∉ S ∧ (∀ u v, Agree (q::S) u v → Agree S u v) ∧
      ∃ u v, Agree S u v ∧ ¬ Agree (q::S) u v := by
  obtain ⟨u,_,v,_,q,m,a,b⟩ := (spec S n).mp hit
  exact ⟨q,m,fun k => b (a q k),fun _ _ p w k => p w (List.mem_cons.mpr (.inr k)),
    u,v,a,fun p => b (p q (by simp))⟩

theorem globalIffBound (f : Query → Bool) :
    (∃ u : Hist, ∀ q, answer u q = f q) ↔
    ∃ B : ℕ, ∀ n : ℕ, ∃ u : Hist, u.length ≤ B ∧
      ∀ q : Query, q.length < n → answer u q = f q := by
  constructor
  · rintro ⟨u,h⟩
    exact ⟨u.length,fun _ => ⟨u,le_rfl,fun q _ => h q⟩⟩
  · rintro ⟨B,h⟩
    have loc : ∀ S : List Query, ∃ u ∈ words B, ∀ q ∈ S, answer u q = f q := by
      intro S
      obtain ⟨d,k⟩ := boundWords S
      obtain ⟨u,m,a⟩ := h d
      exact ⟨u,covers B u m,fun w t => a w (k w t)⟩
    obtain ⟨u,_,a⟩ := finitePool (words B) (fun u q => answer u q = f q) loc
    exact ⟨u,a⟩

abbrev Short (n : ℕ) := {q : Query // q.length < n}
def Row (n : ℕ) := {r : Short n → Bool // ∃ u : Hist, ∀ q, r q = answer u q.val}

noncomputable def row (n : ℕ) (u : Hist) : Row n :=
  ⟨fun q => answer u q.val,u,fun _ => rfl⟩

def restrictRow (n : ℕ) (r : Row (n+1)) : Row n :=
  ⟨fun q => r.val ⟨q.val,Nat.lt_succ_of_lt q.property⟩,by
    obtain ⟨u,h⟩ := r.property
    exact ⟨u,fun q => h ⟨q.val,Nat.lt_succ_of_lt q.property⟩⟩⟩

theorem onto (n : ℕ) : Function.Surjective (restrictRow n) := by
  intro r
  obtain ⟨u,h⟩ := r.property
  exact ⟨row (n+1) u,Subtype.ext (funext (fun q => (h q).symm))⟩

theorem branches (n : ℕ) : ¬ Function.Injective (restrictRow n) := by
  intro inj
  obtain ⟨u,v,_,a,q,e,b⟩ := exactWindow 1 n
  have eq : restrictRow n (row (n+1) u) = restrictRow n (row (n+1) v) :=
    Subtype.ext (funext (fun w => a w.val w.property))
  exact b (congrArg (fun r : Row (n+1) => r.val ⟨q,by omega⟩) (inj eq))

theorem extensions (x : Row 0) : ∃ s, Lift restrictRow x s :=
  liftExists restrictRow onto x

theorem twoLifts :
    ∃ x : Row 0, ∃ s t, Lift restrictRow x s ∧ Lift restrictRow x t ∧ s ≠ t := by
  obtain ⟨u,v,_,a,q,e,b⟩ := exactWindow 1 0
  have eq : row 0 v = row 0 u := Subtype.ext (funext (fun w => (a w.val w.property).symm))
  refine ⟨row 0 u,fun n => row n u,fun n => row n v,⟨rfl,fun _ => rfl⟩,
    ⟨eq,fun _ => rfl⟩,?_⟩
  intro h
  exact b (congrArg (fun r : Row 1 => r.val ⟨q,by omega⟩) (congrFun h 1))

#print axioms covers
#print axioms spec
#print axioms eventuallyFind
#print axioms strictStep
#print axioms globalIffBound
#print axioms onto
#print axioms branches
#print axioms extensions
#print axioms twoLifts
end Search22
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Search22.covers, ``Search22.spec, ``Search22.eventuallyFind, ``Search22.strictStep, ``Search22.globalIffBound, ``Search22.onto, ``Search22.branches, ``Search22.extensions, ``Search22.twoLifts]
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

