import DGPhysical
open R85DG
namespace R85DH
universe u v
section
variable {I X : Type u} (p : I → X) (F : I → Type v)
  (tr : ∀ i j, p i = p j → F i → F j)
  (unit : ∀ i a, tr i i rfl a = a)
  (comp : ∀ i j k (h : p i = p j) (g : p j = p k) a,
    tr j k g (tr i j h a) = tr i k (h.trans g) a)
  (σ : I → I) (along : ∀ i, p (σ i) = p i) (move : ∀ i, F (σ i) → F i)

def liftAction
    (coh : ∀ i j (h : p i = p j) a,
      tr i j h (move i a) = move j (tr (σ i) (σ j) ((along i).trans (h.trans (along j).symm)) a))
    (x : X) (s : family p F tr x) : family p F tr x := by
  refine ⟨fun i h => move i (s.val (σ i) ((along i).trans h)),?_⟩
  intro i j h k
  exact (coh i j (h.trans k.symm) _).trans
    (congrArg (move j) (s.property (σ i) (σ j) ((along i).trans h) ((along j).trans k)))

variable (coh : ∀ i j (h : p i = p j) a,
      tr i j h (move i a) = move j (tr (σ i) (σ j) ((along i).trans (h.trans (along j).symm)) a))

theorem descendedSquare
    (sq : ∀ i a, move i (move (σ i) a) =
      tr (σ (σ i)) i ((along (σ i)).trans (along i)) a)
    (x : X) (s : family p F tr x) :
    liftAction p F tr σ along move coh x (liftAction p F tr σ along move coh x s) = s := by
  apply Subtype.ext
  funext i h
  exact (sq i _).trans (s.property (σ (σ i)) i
    ((along (σ i)).trans ((along i).trans h)) h)

theorem uniqueLift (x : X) (g : family p F tr x → family p F tr x)
    (law : ∀ s i h, (g s).val i h = move i (s.val (σ i) ((along i).trans h))) :
    g = liftAction p F tr σ along move coh x := by
  funext s
  apply Subtype.ext
  funext i h
  exact law s i h

include comp unit in
theorem localRecovery (i : I) :
    ∃ e : F i ≃ family p F tr (p i), ∀ a,
      (liftAction p F tr σ along move coh (p i) (e a)).val i rfl =
        move i (tr i (σ i) (along i).symm a) := by
  obtain ⟨e,k⟩ := effective p F tr unit comp i
  refine ⟨e,?_⟩
  intro a
  have b := (e a).property i (σ i) rfl (along i)
  rw [k] at b
  exact congrArg (move i) b.symm
end

def cover (_ : Bool) : Unit := ()
theorem onto : Function.Surjective cover := by
  intro x
  cases x
  exact ⟨false,rfl⟩

theorem noEquivariantSection :
    ¬ ∃ s : Unit → Bool, (∀ x, cover (s x) = x) ∧ ∀ x, (!(s x)) = s x := by
  rintro ⟨s,_,h⟩
  have k := h ()
  cases e : s () <;> rw [e] at k <;> contradiction

def pairFamily := family cover (fun _ => Bool) (fun _ _ _ a => a)
def turn : pairFamily () → pairFamily () :=
  liftAction cover (fun _ => Bool) (fun _ _ _ a => a)
    Bool.not (fun _ => rfl) (fun _ a => !a) (fun _ _ _ _ => rfl) ()

theorem nontrivial (s : pairFamily ()) : turn s ≠ s := by
  intro e
  have k := congrArg (fun a : pairFamily () => a.val false rfl) e
  change (!(s.val true rfl)) = s.val false rfl at k
  have v : s.val true rfl = s.val false rfl := s.property true false rfl rfl
  rw [v] at k
  cases h : s.val false rfl <;> rw [h] at k <;> contradiction

theorem noTrivialModel (A : Type) (f : A → pairFamily ()) (h : Function.Surjective f) :
    ¬ ∀ a, turn (f a) = f a := by
  have s : pairFamily () := ⟨fun _ _ => true,fun _ _ _ _ => rfl⟩
  obtain ⟨a,_⟩ := h s
  exact fun k => nontrivial (f a) (k a)

#print axioms descendedSquare
#print axioms uniqueLift
#print axioms localRecovery
#print axioms onto
#print axioms noEquivariantSection
#print axioms nontrivial
#print axioms noTrivialModel
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.descendedSquare, ``R85DH.uniqueLift, ``R85DH.localRecovery, ``R85DH.onto, ``R85DH.noEquivariantSection, ``R85DH.nontrivial, ``R85DH.noTrivialModel]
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
    IO.FS.writeFile "../da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"