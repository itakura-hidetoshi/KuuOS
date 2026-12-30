import DHScale
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale
namespace Residue15
set_option autoImplicit false
set_option maxHeartbeats 1200000

def unit7 (x : State) :=
  x.a % 7 = x.b % 7 ∧ x.b % 7 = x.c % 7 ∧ x.a % 7 ≠ 0

def width (a c : Nat) := (a-c)+(c-a)

def level (x : State) :=
  ∃ t : Nat, width x.a x.c = 7^(x.k+1)*t ∧ t%7 ≠ 0

theorem residueStep (out : State → Bool) (x : State) (b : Bool) (u : unit7 x) :
    unit7 (step out x b) := by
  unfold unit7 at *
  unfold step
  cases out x <;> cases b <;> simp only [update, ↓reduceIte, Bool.false_eq_true] <;> omega

theorem scaled (a b c k : Nat) :
    width (update a b c k).a (update a b c k).c = 21 * width a c := by
  simp only [update,width]
  omega

theorem active (x : State) (b : Bool) (u : unit7 x) :
    level (step (fun _ => true) x b) := by
  unfold unit7 at u
  cases b with
  | false =>
    refine ⟨3*width (3*x.a) x.c,?_,?_⟩
    · exact (scaled (3*x.a) (2*x.b) x.c 0).trans (by change 21*_ = 7^1*(3*_); omega)
    · unfold width; omega
  | true =>
    refine ⟨3*width x.a (3*x.c),?_,?_⟩
    · exact (scaled x.a (2*x.b) (3*x.c) 0).trans (by change 21*_ = 7^1*(3*_); omega)
    · unfold width; omega

theorem silent (x : State) (l : level x) :
    level (update x.a x.b x.c (x.k+1)) := by
  obtain ⟨t,e,n⟩ := l
  refine ⟨3*t,?_,by omega⟩
  change width (update x.a x.b x.c (x.k+1)).a (update x.a x.b x.c (x.k+1)).c =
    7^(x.k+1+1)*(3*t)
  rw [scaled,e,Nat.pow_succ 7 (x.k+1)]
  rw [Nat.mul_left_comm 21, Nat.mul_assoc (7^(x.k+1)) 7, ← Nat.mul_assoc 7 3] <;> rfl


def invariant (x : State) := unit7 x ∧ ((x.a = x.b ∧ x.b = x.c) ∨ level x)

theorem preserve (out : State → Bool) (x : State) (b : Bool) (h : invariant x) :
    invariant (step out x b) := by
  refine ⟨residueStep out x b h.1,?_⟩
  cases e : out x with
  | false =>
    rw [step,e]
    simp only [Bool.false_eq_true, ↓reduceIte]
    rcases h.2 with q|q
    · left
      simp [update,q.1,q.2]
    exact Or.inr (silent x q)
  | true =>
    right
    rw [step,e]
    exact active x b h.1

theorem reachable (out : State → Bool) (x : State) (h : Here (step out) root x) :
    invariant x := by
  obtain ⟨w,rfl⟩ := h
  suffices k : ∀ y, invariant y → invariant (w.foldl (step out) y) from
    k root ⟨⟨rfl,rfl,by decide⟩,Or.inl ⟨rfl,rfl⟩⟩
  induction w with
  | nil => exact fun _ v => v
  | cons b w ih => exact fun y p => ih _ (preserve out y b p)

theorem different (x : State) (h : level x) : x.a ≠ x.c := by
  obtain ⟨t,e,n⟩ := h
  intro same
  have p : 0 < 7^(x.k+1)*t :=
    Nat.mul_pos (Nat.pow_pos (by decide)) (by omega)
  rw [show width x.a x.c = 0 by simp [width,same]] at e
  omega

theorem diagonal (out : State → Bool) (x : State) (h : Here (step out) root x)
    (sym : x.a = x.c) : x.a = x.b ∧ x.b = x.c :=
  (reachable out x h).2.resolve_right (fun l => different x l sym)

theorem noSymmetricPair (out : State → Bool) (n m : Nat) :
    ¬ (Here (step out) root ⟨n,2*(m-n),n,0⟩ ∧
       Here (step out) root ⟨n+1,2*(m-(n+1)),n+1,0⟩) := by
  rintro ⟨p,q⟩
  have a : n = 2*(m-n) := (diagonal out _ p rfl).1
  have b : n+1 = 2*(m-(n+1)) := (diagonal out _ q rfl).1
  omega
end Residue15
#print axioms Residue15.residueStep
#print axioms Residue15.scaled
#print axioms Residue15.active
#print axioms Residue15.silent
#print axioms Residue15.preserve
#print axioms Residue15.reachable
#print axioms Residue15.different
#print axioms Residue15.diagonal
#print axioms Residue15.noSymmetricPair
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Residue15.residueStep, ``Residue15.scaled, ``Residue15.active, ``Residue15.silent, ``Residue15.preserve, ``Residue15.reachable, ``Residue15.different, ``Residue15.diagonal, ``Residue15.noSymmetricPair]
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
