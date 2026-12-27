import DCGuard
open R85DC
namespace R85DD
abbrev Query := List Bool
inductive Tree (X : Type) where
  | leaf (x : X)
  | fork (q : Query) (l r : Tree X)
variable {X A : Type}

def leaves : Tree X → Nat
  | .leaf _ => 1
  | .fork _ l r => leaves l + leaves r

def Certified (obs : X → Query → Bool) (P : X → Prop) : Tree X → Prop
  | .leaf x => P x
  | .fork q l r => Certified obs (fun x => P x ∧ obs x q = false) l ∧
                    Certified obs (fun x => P x ∧ obs x q = true) r

theorem partitionLength (xs : List A) (p : A → Bool) :
    (xs.filter (fun a => !(p a))).length + (xs.filter p).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases e : p x <;> simp [List.filter,e] <;> omega

theorem treeBound (obs : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X) (ok : Certified obs P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = obs x q) :
    leaves t ≤ xs.length := by
  induction t generalizing P xs with
  | leaf x =>
    obtain ⟨a,h,_⟩ := covers x ok
    cases xs with
    | nil => simp at h
    | cons => exact Nat.succ_le_succ (Nat.zero_le _)
  | fork q l r il ir =>
    rw [Certified] at ok
    let p := fun a => decode a q
    rw [leaves,← partitionLength xs p]
    apply Nat.add_le_add
    · apply il _ _ ok.1
      rintro x ⟨h,e⟩
      obtain ⟨a,k,d⟩ := covers x h
      exact ⟨a,List.mem_filter.mpr ⟨k,by simp [p,d q,e]⟩,d⟩
    · apply ir _ _ ok.2
      rintro x ⟨h,e⟩
      obtain ⟨a,k,d⟩ := covers x h
      exact ⟨a,List.mem_filter.mpr ⟨k,(d q).trans e⟩,d⟩

theorem tree22 (obs : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X) (ok : Certified obs P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = obs x q)
    (count : leaves t = 2256526) (bits : Nat) (cap : xs.length ≤ 2^bits) :
    22 ≤ bits := by
  have b := treeBound obs decode P xs t ok covers
  apply Classical.byContradiction
  intro n
  have h : (2:Nat)^bits ≤ 2^21 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

theorem shortSide (step : X → Bool → X) (out : X → Bool) (x y : X)
    (u v : Query) (hu : u.length = 43) (hv : v.length = 37)
    (diff : R85CL.trace step out x v ≠ R85CL.trace step out y v) :
    ¬ Safe step out x y u := by
  intro h
  exact diff (((safeIff step out x y u).mp h).1 v (by omega))

#print axioms partitionLength
#print axioms treeBound
#print axioms tree22
#print axioms shortSide
end R85DD
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DD.partitionLength, ``R85DD.treeBound, ``R85DD.tree22, ``R85DD.shortSide]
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