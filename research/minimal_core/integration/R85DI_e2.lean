import DHAlign
open R85DF R85DG R85DH
namespace R85DI
variable {P Q W V T : Type}
def bij (f : W → V) := (∀ i j, f i = f j → i = j) ∧ (∀ v, ∃ w, f w = v)
def drift (x : P → W → T → Nat) (y : Q → V → T → Nat) (a : P → Q) :=
  ∀ t, ∃ b : W → V, bij b ∧ ∀ i j, near (x i j t) (y (a i) (b j) t)
theorem uniquePoint (x : P → W → T → Nat) (y : Q → V → T → Nat) (a c : P → Q)
    (one : drift x y a) (two : drift x y c)
    (sep : a ≠ c → ∃ t, ∀ b d : W → V, bij b → bij d →
       ∃ i j, y (a i) (b j) t + 2 < y (c i) (d j) t ∨ y (c i) (d j) t + 2 < y (a i) (b j) t) :
    a = c := by
  apply Classical.byContradiction
  intro h
  obtain ⟨t,p⟩ := sep h
  obtain ⟨b,u,f⟩ := one t
  obtain ⟨d,v,g⟩ := two t
  obtain ⟨i,j,e⟩ := p b d u v
  have l := f i j
  have r := g i j
  unfold near at l r
  omega

theorem movingTruth (x : P → W → T → Nat) (y : Q → V → T → Nat)
    (a : P → Q) (b : T → W → V) (hb : ∀ t, bij (b t))
    (z : P → W → T → Nat)
    (l : ∀ i j t, x i j t ≤ z i j t ∧ z i j t ≤ x i j t + 1)
    (r : ∀ i j t, y (a i) (b t j) t ≤ z i j t ∧ z i j t ≤ y (a i) (b t j) t + 1) :
    drift x y a := fun t => ⟨b t,hb t,fun i j =>
      unlabelled _ _ _ (l i j t).1 (l i j t).2 (r i j t).1 (r i j t).2⟩

theorem paired (a b idleA idleB overhead replayCost err : Nat)
    (x y : Int) (p : x ≤ (a : Int) - idleA + err)
    (q : (b : Int) - idleB - err ≤ y) :
    x + overhead + replayCost - y ≤
      (a:Int) + overhead + replayCost + idleB + 2*err - b - idleA := by omega

theorem longRun (xs : List (Int × Int)) (bound : ∀ v ∈ xs, v.1 ≤ v.2)
    (total : (xs.map Prod.snd).sum < 0) : (xs.map Prod.fst).sum < 0 := by
  suffices (xs.map Prod.fst).sum ≤ (xs.map Prod.snd).sum by omega
  clear total
  induction xs with
  | nil => exact Int.le_refl _
  | cons a xs ih =>
    have x := bound a (by simp)
    have y := ih (fun v p => bound v (List.mem_cons_of_mem _ p))
    simp only [List.map_cons,List.sum_cons]
    omega

theorem meterMissing (keep : Option Int → Option Int) (a b : Int) (ne : a ≠ b) :
    ¬ (keep none = some a ∧ keep none = some b) :=
  fun h => ne (Option.some.inj (h.1.symm.trans h.2))
end R85DI

#print axioms R85DI.uniquePoint
#print axioms R85DI.movingTruth
#print axioms R85DI.paired
#print axioms R85DI.longRun
#print axioms R85DI.meterMissing
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.uniquePoint, ``R85DI.movingTruth, ``R85DI.paired, ``R85DI.longRun, ``R85DI.meterMissing]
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