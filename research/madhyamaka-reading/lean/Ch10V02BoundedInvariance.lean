/- Synthetic boundary examples for MMK 10.2; not a reconstruction of the verse. -/
namespace Ch10V02

def fire (_fuel other : Bool) : Bool := other

theorem fuelIndependentNotConstant :
    (∀ f g o, fire f o = fire g o) ∧ fire false true ≠ fire false false :=
  ⟨fun _ _ _ => rfl, by decide⟩

theorem fuelIndependenceNotAlwaysLit : ¬ (∀ f o, fire f o = true) := by
  intro h
  cases h false false

inductive Path {α : Type} (edge : α → α → Prop) (start : α) : α → Prop where
  | here : Path edge start start
  | next {x y : α} : Path edge start x → edge x y → Path edge start y

theorem pathPreservesState {α : Type} {edge : α → α → Prop}
    (burning : α → Bool) (step : ∀ x y, edge x y → burning x = burning y)
    {a b : α} (p : Path edge a b) : burning a = burning b := by
  induction p with
  | here => rfl
  | next _ e ih => exact ih.trans (step _ _ e)

theorem litOnReachable {α : Type} {edge : α → α → Prop}
    (burning : α → Bool) (step : ∀ x y, edge x y → burning x = burning y)
    {a b : α} (p : Path edge a b) (lit : burning a = true) : burning b = true :=
  (pathPreservesState burning step p).symm.trans lit

theorem notGlobalWithoutReachability :
    (∀ x y : Bool, x = y → id x = id y) ∧ id true = true ∧ id false ≠ true :=
  ⟨fun _ _ e => e, rfl, by decide⟩

structure PairedModel where
  logged : Bool
  metric : Bool → Bool

def MakesDifference (m : PairedModel) : Prop := m.metric true ≠ m.metric false

theorem loggedWithoutEffect :
    ∃ m : PairedModel, m.logged = true ∧ ¬ MakesDifference m :=
  ⟨⟨true, fun _ => true⟩, rfl, fun h => h rfl⟩

theorem effectWithoutLog :
    ∃ m : PairedModel, m.logged = false ∧ MakesDifference m :=
  ⟨⟨false, id⟩, rfl, (by intro h; cases h)⟩

def TargetedBurn {α : Type} (lit : Bool) (active : α → Prop) : Prop :=
  ∃ x, active x ∧ lit = true

theorem noTargetNoTargetedBurn {α : Type} (lit : Bool) (active : α → Prop)
    (h : ∀ x, ¬ active x) : ¬ TargetedBurn lit active := by
  intro hBurn
  obtain ⟨x, hx, _⟩ := hBurn
  exact h x hx

theorem litWithoutActiveTarget : true = true ∧ ¬ TargetedBurn true (fun _ : Unit => False) :=
  ⟨rfl, noTargetNoTargetedBurn true _ (fun _ h => h)⟩

end Ch10V02

#print axioms Ch10V02.fuelIndependentNotConstant
#print axioms Ch10V02.fuelIndependenceNotAlwaysLit
#print axioms Ch10V02.pathPreservesState
#print axioms Ch10V02.litOnReachable
#print axioms Ch10V02.notGlobalWithoutReachability
#print axioms Ch10V02.loggedWithoutEffect
#print axioms Ch10V02.effectWithoutLog
#print axioms Ch10V02.litWithoutActiveTarget
#print axioms Ch10V02.noTargetNoTargetedBurn
