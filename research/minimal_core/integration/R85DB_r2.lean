import DAFinite
import DASensor
import DABudget
open R85DA R85CL R85CZ
namespace R85DB
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (P : X → Prop)

def apart (x y : X) := ∃ w, R85CL.trace step out x w ≠ R85CL.trace step out y w

theorem escapeList : ¬ finiteResponses step out P ↔
    ∀ xs : List X, ∃ x, P x ∧ ∀ y ∈ xs, P y → apart step out x y := by
  classical
  constructor
  · intro h xs
    apply Classical.byContradiction
    intro no
    apply h
    refine ⟨xs,?_⟩
    intro x hx
    apply Classical.byContradiction
    intro fail
    apply no
    refine ⟨x,hx,?_⟩
    intro y hy py
    apply Classical.byContradiction
    intro same
    apply fail
    exact ⟨y,hy,py,fun w => Classical.byContradiction (fun ne => same ⟨w,ne⟩)⟩
  · rintro h ⟨xs,k⟩
    obtain ⟨x,hx,m⟩ := h xs
    obtain ⟨y,hy,p,e⟩ := k x hx
    obtain ⟨w,d⟩ := m y hy p
    exact d (e w)

theorem spineEscape (start : X) :
    let Q := fun x => ∃ w : List Bool, w.foldl step start = x
    spine (freshWord step out Q) ↔
      ∀ xs : List X, ∃ x, Q x ∧ ∀ y ∈ xs, Q y → apart step out x y := by
  intro Q
  exact (infiniteIff step out start).symm.trans (escapeList step out Q)

theorem finiteCode {A : Type} (enc : X → A) (codes : List A)
    (total : ∀ x, P x → enc x ∈ codes)
    (correct : ∀ x y, P x → P y → enc x = enc y → ∀ w,
      R85CL.trace step out x w = R85CL.trace step out y w) :
    finiteResponses step out P := by
  classical
  have aux : ∀ cs : List A, ∃ xs : List X, ∀ x, P x → enc x ∈ cs →
      ∃ y ∈ xs, P y ∧ enc x = enc y := by
    intro cs
    induction cs with
    | nil => exact ⟨[],by simp⟩
    | cons b bs ind =>
      obtain ⟨xs,k⟩ := ind
      by_cases hb : ∃ y, P y ∧ enc y = b
      · obtain ⟨y,p,r⟩ := hb
        refine ⟨y::xs,?_⟩
        intro x hx m
        rcases List.mem_cons.mp m with u|v
        · exact ⟨y,by simp,p,u.trans r.symm⟩
        · obtain ⟨t,j,w,q⟩ := k x hx v
          exact ⟨t,List.mem_cons_of_mem _ j,w,q⟩
      · refine ⟨xs,?_⟩
        intro x hx m
        exact k x hx ((List.mem_cons.mp m).resolve_left (fun u => hb ⟨x,hx,u⟩))
  obtain ⟨xs,k⟩ := aux codes
  refine ⟨xs,?_⟩
  intro x hx
  obtain ⟨y,j,p,t⟩ := k x hx (total x hx)
  exact ⟨y,j,p,correct x y hx p t⟩

open R85CY
def shared {Y : Type} [DecidableEq Y] (a b c d : Y) :=
  if a = c ∨ a = d then a else b

def other {Y : Type} [DecidableEq Y] (x c d : Y) := if x = c then d else c

theorem localAnchor (u v : Fin 3) (hu : exchange u ≠ u) (hv : frame v ≠ v) :
    let p := shared u (exchange u) v (frame v)
    other p v (frame v) = L p := by
  revert u v
  decide

theorem sensed {Y : Type} [DecidableEq Y] (f : Fin 3 → Y) (hf : Function.Injective f)
    (u v x : Fin 3) (hu : exchange u ≠ u) (hv : frame v ≠ v) :
    let p := shared (f u) (f (exchange u)) (f v) (f (frame v))
    let q := other p (f v) (f (frame v))
    reader p q (f x) (f (L x)) = true ∧ reader p q (f x) (f (R x)) = false := by
  have eq : ∀ i j, f i = f j ↔ i = j := fun i j => ⟨fun h => hf h,congrArg f⟩
  let t := shared u (exchange u) v (frame v)
  have a : shared (f u) (f (exchange u)) (f v) (f (frame v)) = f t := by
    simp only [shared,t,eq]
    split <;> rfl
  have b : other (f t) (f v) (f (frame v)) = f (L t) := by
    rw [← show other t v (frame v) = L t from localAnchor u v hu hv]
    simp only [other,eq]
    split <;> rfl
  dsimp only
  rw [a,b]
  exact onePulse f hf t x

theorem swapped : (∀ i, flipFrame (R i) = L (flipFrame i)) ∧
    (∀ i, flipFrame (L i) = R (flipFrame i)) := by decide

def quota (signal : Nat) := 64 + min 128 signal

theorem quotaBound (signal : Nat) : 64 ≤ quota signal ∧ quota signal ≤ 192 := by
  unfold quota
  omega

theorem generatedBudget (signal a b c d : Nat) :
    let t := quota signal
    let p := offer t 3 a
    let q := offer (t-p) 2 b
    let r := offer (t-p-q) 1 c
    let s := offer (t-p-q-r) 0 d
    p+q+r+s = t := by
  intro t p q r s
  have hp := reserve t 3 a (by have h := (quotaBound signal).2; unfold t; omega)
  have hq := reserve (t-p) 2 b hp.2.2
  have hr := reserve (t-p-q) 1 c hq.2.2
  have hs := reserve (t-p-q-r) 0 d hr.2.2
  change p ≤ 64 ∧ p ≤ t ∧ t-p ≤ 192 at hp
  change q ≤ 64 ∧ q ≤ t-p ∧ t-p-q ≤ 128 at hq
  change r ≤ 64 ∧ r ≤ t-p-q ∧ t-p-q-r ≤ 64 at hr
  change s ≤ 64 ∧ s ≤ t-p-q-r ∧ t-p-q-r-s ≤ 0 at hs
  omega

theorem pairedCap (fixed learn spare : Nat) (h : learn ≤ fixed)
    (e : fixed + spare ≤ learn) : spare = 0 ∧ fixed = learn := by omega

theorem energyComparison (a b u v : Nat) (h : a ≤ b) :
    a + u ≤ b + v ↔ u ≤ (b - a) + v := by omega

theorem spineNoCode (start : X) {A : Type} (enc : X → A) (codes : List A)
    (h : spine (freshWord step out (fun x => ∃ w : List Bool, w.foldl step start = x)))
    (total : ∀ w : List Bool, enc (w.foldl step start) ∈ codes) :
    ∃ u v : List Bool, enc (u.foldl step start) = enc (v.foldl step start) ∧
      apart step out (u.foldl step start) (v.foldl step start) := by
  apply Classical.byContradiction
  intro no
  apply (infiniteIff step out start).mpr h
  refine finiteCode step out _ enc codes ?_ ?_
  · rintro x ⟨w,rfl⟩
    exact total w
  · rintro x y ⟨u,rfl⟩ ⟨v,rfl⟩ same w
    exact Classical.byContradiction (fun ne => no ⟨u,v,same,w,ne⟩)

theorem numericalFloor (bits : Nat) (capacity : 659383 ≤ 2^bits) : 20 ≤ bits := by
  apply Classical.byContradiction
  intro n
  have b : bits ≤ 19 := by omega
  have t : (2:Nat)^bits ≤ 2^19 := Nat.pow_le_pow_right (by decide) b
  omega

open R85CX
theorem unboundedMass (gate : Raw → Bool) (x : Raw) (h : 0 < mass x) (n : Nat) :
    ∃ w : List Bool, mass x + n ≤ mass (w.foldl (R85CX.move gate) x) := by
  induction n with
  | zero => exact ⟨[],Nat.le_refl _⟩
  | succ n ih =>
    obtain ⟨w,e⟩ := ih
    refine ⟨w ++ [false],?_⟩
    rw [List.foldl_append]
    have u := growth gate (w.foldl (R85CX.move gate) x) false
    change mass x + (n+1) ≤ mass (R85CX.move gate (w.foldl (R85CX.move gate) x) false)
    omega

theorem constantGate (x : Raw) :
    finiteResponses (R85CX.move (fun _ => true)) (fun _ => true)
      (fun y => ∃ w : List Bool, w.foldl (R85CX.move (fun _ => true)) x = y) := by
  refine ⟨[x],?_⟩
  intro y _
  exact ⟨x,by simp,⟨[],rfl⟩,fun _ => rfl⟩

#print axioms escapeList
#print axioms spineEscape
#print axioms finiteCode
#print axioms localAnchor
#print axioms sensed
#print axioms swapped
#print axioms quotaBound
#print axioms generatedBudget
#print axioms pairedCap
#print axioms energyComparison
#print axioms spineNoCode
#print axioms numericalFloor
#print axioms unboundedMass
#print axioms constantGate
end R85DB
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DB.escapeList, ``R85DB.spineEscape, ``R85DB.finiteCode, ``R85DB.localAnchor, ``R85DB.sensed, ``R85DB.swapped, ``R85DB.quotaBound, ``R85DB.generatedBudget, ``R85DB.pairedCap, ``R85DB.energyComparison, ``R85DB.spineNoCode, ``R85DB.numericalFloor, ``R85DB.unboundedMass, ``R85DB.constantGate]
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
    IO.FS.writeFile "db-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"