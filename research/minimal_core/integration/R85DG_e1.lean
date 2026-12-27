import DFAlign
open R85DF
namespace R85DG
def near (x y : Nat) := x ≤ y+1 ∧ y ≤ x+1
theorem unlabelled (a b count : Nat)
    (p : a ≤ count) (q : count ≤ a+1)
    (r : b ≤ count) (s : count ≤ b+1) : near a b := by
  unfold near
  omega

theorem disjoint (a b x y : Nat)
    (e : near a x) (f : near a y) (p : x ≤ b) (q : b ≤ x+1) :
    b ≤ y+3 := by
  unfold near at *
  omega

variable {I J T : Type}
def fits (x : I → T → Nat) (y : J → T → Nat) (f : I → J) :=
  ∀ i t, near (x i t) (y (f i) t)

theorem sync (x : I → T → Nat) (y : J → T → Nat)
    (avail : ∀ i, ∃ j, ∀ t, near (x i t) (y j t))
    (sep : ∀ j k, j ≠ k → ∃ t, y j t + 2 < y k t ∨ y k t + 2 < y j t) :
    ∃ f : I → J, fits x y f ∧ ∀ g, fits x y g → g = f := by
  let f := fun i => Classical.choose (avail i)
  have h : fits x y f := fun i => Classical.choose_spec (avail i)
  refine ⟨f,h,?_⟩
  intro g k
  funext i
  apply Classical.byContradiction
  intro ne
  obtain ⟨t,e⟩ := sep _ _ ne
  have a := k i t
  have b := h i t
  unfold near at a b
  omega

theorem noEvent (x : I → T → Nat) (y : J → T → Nat)
    (a b : J) (e : a ≠ b) (i : I)
    (hx : ∀ j t, x j t = 0) (hy : ∀ j t, y j t = 0) :
    ∃ f g : I → J, fits x y f ∧ fits x y g ∧ f ≠ g := by
  refine ⟨fun _ => a,fun _ => b,?_,?_,fun eq => e (congrFun eq i)⟩
  · intro j t; simp [near,hx,hy]
  · intro j t; simp [near,hx,hy]

variable {A S : Type} (next : S → A → S) (charge : S → A → Nat)
theorem recover (init : S) (log tail : List A) (cap : Nat)
    (legal : replay next charge init (log ++ tail) ≤ cap) :
    ∃ state : S, state = log.foldl next init ∧
      (log ++ tail).foldl next init = tail.foldl next state ∧
      cap - replay next charge init (log ++ tail) =
        cap - replay next charge init log - replay next charge state tail := by
  exact ⟨_,rfl,by rw [List.foldl_append], (counterFree next charge init log tail cap legal).1⟩

theorem exactRepair (read : I → J) (cost : I → Nat) :
    (∃ repair : J → Nat, ∀ i, repair (read i) = cost i) ↔
      ∀ i j, read i = read j → cost i = cost j := by
  classical
  constructor
  · rintro ⟨r,h⟩ i j e
    rw [← h i,← h j,e]
  · intro h
    refine ⟨fun j => if e : ∃ i, read i = j then cost (Classical.choose e) else 0,?_⟩
    intro i
    have p : ∃ k, read k = read i := ⟨i,rfl⟩
    simp only [dif_pos p]
    exact h _ _ (Classical.choose_spec p)

theorem robustNet (a b idleA idleB overhead err : Nat)
    (h : a + overhead + idleB + 2*err < b + idleA)
    (x y : Int) (p : x ≤ (a : Int) - idleA + err)
    (q : (b : Int) - idleB - err ≤ y) : x + overhead < y := by omega

#print axioms unlabelled
#print axioms disjoint
#print axioms sync
#print axioms noEvent
#print axioms recover
#print axioms exactRepair
#print axioms robustNet
end R85DG
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DG.unlabelled, ``R85DG.disjoint, ``R85DG.sync, ``R85DG.noEvent, ``R85DG.recover, ``R85DG.exactRepair, ``R85DG.robustNet]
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