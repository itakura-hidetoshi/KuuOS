import Descent14
namespace Star15
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV137
open KUOS.Architecture.DependentOriginationEtaV136
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange

set_option autoImplicit false
open KuuAction14
variable {I W : Type} (view : I → Link) (support : I → W → Prop) (keep : I → Prop)

def dominates :=
  ∀ i, ∃ j, keep j ∧ view j = view i ∧ ∀ w, support j w → support i w

def hit (i : I) (s : W → Prop) := ∃ w, support i w ∧ s w

/-- A collision may be covered only in its own physical observation class. -/
theorem policyIff (nonempty : ∀ i, keep i → ∃ w, support i w) :
    (∀ a : Link → W → Prop, (∀ i, keep i → hit support i (a (view i))) →
        ∀ i, hit support i (a (view i))) ↔ dominates view support keep := by
  classical
  constructor
  · intro h i
    by_contra miss
    let a := fun (c : Link) (w : W) => c = view i → ¬ support i w
    have ok : ∀ j, keep j → hit support j (a (view j)) := by
      intro j k
      by_cases e : view j = view i
      · by_contra bad
        apply miss
        refine ⟨j,k,e,?_⟩
        intro w m
        by_contra no
        exact bad ⟨w,m,fun _ => no⟩
      obtain ⟨w,m⟩ := nonempty j k
      exact ⟨w,m,fun t => False.elim (e t)⟩
    obtain ⟨_,p,r⟩ := h a ok i
    exact r rfl p
  intro k a h i
  obtain ⟨j,u,e,m⟩ := k i
  obtain ⟨w,p,r⟩ := h j u
  exact ⟨w,m w p,e ▸ r⟩

def fits (n : Nat) (i : I) (s : Finset W) :=
  s.card ≤ n ∧ ∃ w ∈ s, support i w

theorem liftBudget (n : Nat) (h : dominates view support keep)
    (a : Link → Finset W) (ok : ∀ j, keep j → fits support n j (a (view j))) :
    ∀ i, fits support n i (a (view i)) := by
  intro i
  obtain ⟨j,k,e,t⟩ := h i
  have u := ok j k
  rw [e] at u
  obtain ⟨p,w,r,m⟩ := u
  exact ⟨p,w,r,t w m⟩

theorem reducedPanels (n : Nat) (h : dominates view support keep) :
    (∃ p : Panels (fun _ => Finset W), compatiblePanels (A := fun _ => Finset W) p ∧
      admissible view (fun i s => keep i → fits support n i s) p) ↔
    ∃ a : Link → Finset W, ∀ i, fits support n i (a (view i)) := by
  constructor
  · rintro ⟨p,m,k⟩
    obtain ⟨a,⟨_,t⟩,_⟩ := glue view (fun i s => keep i → fits support n i s) p m k
    exact ⟨a,liftBudget view support keep n h a t⟩
  rintro ⟨a,k⟩
  apply (commonIff view (fun i s => keep i → fits support n i s)).mp
  intro c
  refine ⟨a c,?_⟩
  intro i e _
  rw [← e]
  exact k i

/-- Distinct forced words on one physical link give a local budget obstruction.
    No symmetry quotient or identification of the words is used. -/
theorem budgetNoGo (n : Nat) (h : dominates view support keep)
    (c : Link) (S : Finset W) (tooMany : n < S.card)
    (forced : ∀ w ∈ S, ∃ i, view i = c ∧ ∀ v, support i v → v = w) :
    ¬ ∃ p : Panels (fun _ => Finset W), compatiblePanels (A := fun _ => Finset W) p ∧
      admissible view (fun i s => keep i → fits support n i s) p := by
  intro hp
  obtain ⟨a,k⟩ := (reducedPanels view support keep n h).mp hp
  have sub : S ⊆ a c := by
    intro w m
    obtain ⟨i,e,l⟩ := forced w m
    obtain ⟨_,v,t,r⟩ := k i
    rw [e,l v r] at t
    exact t
  obtain ⟨w,m⟩ := Finset.card_pos.mp (Nat.lt_of_le_of_lt (Nat.zero_le n) tooMany)
  obtain ⟨i,e,_⟩ := forced w m
  have lim := (k i).1
  rw [e] at lim
  exact (Nat.not_le_of_lt tooMany) ((Finset.card_le_card sub).trans lim)
end Star15
#print axioms Star15.policyIff
#print axioms Star15.liftBudget
#print axioms Star15.reducedPanels
#print axioms Star15.budgetNoGo
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Star15.policyIff, ``Star15.liftBudget, ``Star15.reducedPanels, ``Star15.budgetNoGo]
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
