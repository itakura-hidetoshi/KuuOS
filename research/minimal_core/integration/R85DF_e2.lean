import DEGenerator
import DEAlign
open R85DC R85DE
namespace R85DF

def Seen (deg : Fin 3 → Nat) (pulse : Fin 3 → Bool) (i : Fin 3) :=
  (deg i,pulse i)

theorem separated (deg : Fin 3 → Nat) (pulse : Fin 3 → Bool)
    (h : deg 0 ≠ deg 1) (k : deg 0 ≠ deg 2) (d : pulse 1 ≠ pulse 2) :
    Function.Injective (Seen deg pulse) := by
  intro i j e
  have a := congrArg Prod.fst e
  have b := congrArg Prod.snd e
  change deg i = deg j at a
  change pulse i = pulse j at b
  have hi : i = 0 ∨ i = 1 ∨ i = 2 := by omega
  have hj : j = 0 ∨ j = 1 ∨ j = 2 := by omega
  rcases hi with rfl|rfl|rfl <;> rcases hj with rfl|rfl|rfl <;> first
    | rfl
    | exact (h a).elim
    | exact (h a.symm).elim
    | exact (k a).elim
    | exact (k a.symm).elim
    | exact (d b).elim
    | exact (d b.symm).elim

theorem generateLinks {A B T : Type} (x : A → T) (y : B → T)
    (unique : Function.Injective y) (overlap : ∀ i, ∃ j, y j = x i) :
    ∃ f : A → B, (∀ i, y (f i) = x i) ∧ ∀ g : A → B, (∀ i, y (g i) = x i) → g = f := by
  let f := fun i => Classical.choose (overlap i)
  have ok : ∀ i, y (f i) = x i := fun i => Classical.choose_spec (overlap i)
  refine ⟨f,ok,?_⟩
  intro g h
  funext i
  exact unique ((h i).trans (ok i).symm)

theorem pulseSync (x : Fin 3 → Nat × Bool) (deg : Fin 3 → Nat) (pulse : Fin 3 → Bool)
    (h : deg 0 ≠ deg 1) (k : deg 0 ≠ deg 2) (d : pulse 1 ≠ pulse 2)
    (overlap : ∀ i, ∃ j, Seen deg pulse j = x i) :
    ∃ f : Fin 3 → Fin 3, (∀ i, Seen deg pulse (f i) = x i) ∧
      ∀ g : Fin 3 → Fin 3, (∀ i, Seen deg pulse (g i) = x i) → g = f :=
  generateLinks x _ (separated deg pulse h k d) overlap

theorem symmetricHold (y : Fin 3 → Nat × Bool) (same : y 1 = y 2) :
    ∃ f : Fin 3 → Fin 3, Inj3 f ∧ f 1 ≠ 1 ∧ ∀ i, y (f i) = y i := by
  let f : Fin 3 → Fin 3 := fun i => if i = 0 then 0 else if i = 1 then 2 else 1
  refine ⟨f,by unfold Inj3 f; decide,by unfold f; decide,?_⟩
  intro i
  have hi : i = 0 ∨ i = 1 ∨ i = 2 := by omega
  rcases hi with rfl|rfl|rfl
  · rfl
  · exact same.symm
  · exact same

variable {S A : Type} (next : S → A → S) (charge : S → A → Nat)

def replay : S → List A → Nat
  | _, [] => 0
  | s, a::t => charge s a + replay (next s a) t

theorem restore (s : S) (p q : List A) :
    replay next charge s (p ++ q) =
      replay next charge s p + replay next charge (p.foldl next s) q := by
  induction p generalizing s with
  | nil => simp [replay]
  | cons a p ih =>
    simp only [List.cons_append,replay,List.foldl_cons,ih,Nat.add_assoc]

theorem counterFree (s : S) (p q : List A) (cap : Nat)
    (legal : replay next charge s (p ++ q) ≤ cap) :
    cap - replay next charge s (p ++ q) =
      cap - replay next charge s p - replay next charge (p.foldl next s) q ∧
    replay next charge s p ≤ cap := by
  rw [restore] at legal ⊢
  omega

theorem noBlindRepair (s t : S) (u : List A) (k : Nat)
    (h : replay next charge s u ≠ replay next charge t u)
    (a : replay next charge s u ≤ k) (b : replay next charge t u ≤ k) :
    ¬ ∃ r : List A → Nat, ∀ x, r u = k - replay next charge x u := by
  rintro ⟨r,f⟩
  have i := f s
  have j := f t
  omega

theorem pairedCost (x y idleX idleY overhead : Nat) :
    (x : Int) - idleX + overhead < (y : Int) - idleY ↔
      x + overhead + idleY < y + idleX := by omega

#print axioms separated
#print axioms generateLinks
#print axioms pulseSync
#print axioms symmetricHold
#print axioms restore
#print axioms counterFree
#print axioms noBlindRepair
#print axioms pairedCost
end R85DF
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DF.separated, ``R85DF.generateLinks, ``R85DF.pulseSync, ``R85DF.symmetricHold, ``R85DF.restore, ``R85DF.counterFree, ``R85DF.noBlindRepair, ``R85DF.pairedCost]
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