import Lean
import CZRaw
namespace R85DA
open R85CL R85CZ
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (R : X → Prop)

def freshWord (w : List Bool) :=
  ∃ x y, R x ∧ R y ∧ (∀ v : List Bool, v.length < w.length →
    trace step out x v = trace step out y v) ∧ trace step out x w ≠ trace step out y w

def unbounded (L : List Bool → Prop) (p : List Bool) :=
  ∀ n : Nat, ∃ w : List Bool, n ≤ w.length ∧ L (p ++ w)

theorem branch (L : List Bool → Prop) (p : List Bool) (h : unbounded L p) :
    ∃ b, unbounded L (p ++ [b]) := by
  classical
  by_cases a : unbounded L (p ++ [false])
  · exact ⟨false,a⟩
  have cut : ∃ n : Nat, ¬ ∃ w : List Bool, n ≤ w.length ∧ L ((p ++ [false]) ++ w) := by
    apply Classical.byContradiction
    intro k
    apply a
    intro n
    exact Classical.byContradiction (fun e => k ⟨n,e⟩)
  obtain ⟨m,k⟩ := cut
  refine ⟨true,?_⟩
  intro n
  obtain ⟨w,hw,l⟩ := h (m+n+1)
  cases w with
  | nil => simp at hw
  | cons b w =>
    rw [List.length_cons] at hw
    cases b
    · exact (k ⟨w,by omega,by simpa using l⟩).elim
    · exact ⟨w,by omega,by simpa using l⟩

def spine (L : List Bool → Prop) :=
  ∃ p : Nat → List Bool, p 0 = [] ∧
    (∀ n, ∃ b, p (n+1) = p n ++ [b]) ∧ ∀ n, ∃ w, L (p n ++ w)

theorem spineIff (L : List Bool → Prop) : spine L ↔ unbounded L [] := by
  constructor
  · rintro ⟨p,e,h,k⟩ n
    have len : ∀ j, (p j).length = j := by
      intro j
      induction j with
      | zero => simp [e]
      | succ j ih =>
        obtain ⟨b,g⟩ := h j
        simp [g,ih]
    obtain ⟨w,l⟩ := k n
    exact ⟨p n ++ w,by simp [len],by simpa using l⟩
  · intro root
    let U := {p : List Bool // unbounded L p}
    let advance : U → U := fun p =>
      ⟨p.val ++ [Classical.choose (branch L p.val p.property)],
       Classical.choose_spec (branch L p.val p.property)⟩
    let P : Nat → U := Nat.rec (motive := fun _ => U) ⟨[],root⟩ (fun _ p => advance p)
    refine ⟨fun n => (P n).val,rfl,?_,?_⟩
    · intro n
      exact ⟨Classical.choose (branch L (P n).val (P n).property),rfl⟩
    · intro n
      obtain ⟨w,_,k⟩ := (P n).property 0
      exact ⟨w,k⟩

def stable (d : Nat) :=
  ∀ x y, R x → R y → matchUp step out d x y → matchUp step out (d+1) x y

theorem responseCriterion (fw : ∀ x b, R x → R (step x b)) :
    spine (freshWord step out R) ↔ ¬ ∃ d, stable step out R d := by
  rw [spineIff]
  constructor
  · rintro h ⟨d,m⟩
    obtain ⟨w,l,k⟩ := h (d+1)
    rw [List.nil_append] at k
    obtain ⟨x,y,hx,hy,a,b⟩ := k
    exact b (closedTest step out R fw d m x y hx hy (fun v hv => a v (by omega)) w)
  · intro h n
    apply Classical.byContradiction
    intro miss
    apply h
    refine ⟨n,?_⟩
    intro x y hx hy k w len
    by_cases b : w.length ≤ n
    · exact k w b
    apply Classical.byContradiction
    intro ne
    apply miss
    refine ⟨w,by omega,?_⟩
    rw [List.nil_append]
    exact ⟨x,y,hx,hy,fun v hv => k v (by omega),ne⟩

theorem onReachable (start : X) :
    let P := fun x => ∃ w : List Bool, w.foldl step start = x
    spine (freshWord step out P) ↔ ¬ ∃ d, stable step out P d := by
  intro P
  apply responseCriterion
  rintro x b ⟨w,rfl⟩
  exact ⟨w ++ [b], by simp [List.foldl_append]⟩

#print axioms branch
#print axioms spineIff
#print axioms responseCriterion
#print axioms onReachable
end R85DA
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DA.branch, ``R85DA.spineIff, ``R85DA.responseCriterion, ``R85DA.onReachable]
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
    IO.FS.writeFile "da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"