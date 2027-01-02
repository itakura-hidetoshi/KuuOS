import Lean
namespace Madhyamaka.Pass2Dedication03
universe u v
section Dependent
variable {S : Type u} {T : Type v}
def Active (missing : S → T → Prop) (s : S) := ∃ t, missing s t
def SharedTarget (missing : S → T → Prop) (s t : S) := ∃ a, missing s a ∧ missing t a
def Retained (missing : S → T → Prop) (s t : S) := ∀ a, missing s a → missing t a
def Disjoint (missing : S → T → Prop) (s t : S) := ∀ a, missing s a → ¬ missing t a
theorem sameTargetActive (m : S → T → Prop) (s t : S) (h : SharedTarget m s t) :
    Active m s ∧ Active m t := by
  obtain ⟨a,ha,hb⟩ := h
  exact ⟨⟨a,ha⟩,⟨a,hb⟩⟩
theorem retainedActive (m : S → T → Prop) (s t : S) (ha : Active m s) (hr : Retained m s t) :
    SharedTarget m s t := by
  obtain ⟨a,h⟩ := ha
  exact ⟨a,h,hr a h⟩
theorem retainedTrans (m : S → T → Prop) (s t r : S) (h : Retained m s t) (j : Retained m t r) :
    Retained m s r := fun a ha => j a (h a ha)
theorem disjointReject (m : S → T → Prop) (s t : S) (h : Disjoint m s t) :
    ¬ SharedTarget m s t := by
  rintro ⟨a,ha,hb⟩
  exact h a ha hb
theorem rejectOld (m : S → T → Prop) (s t : S) (h : Disjoint m s t) (a : T) (ha : m s a) :
    ¬ m t a := h a ha
theorem disjointIff (m : S → T → Prop) (s t : S) :
    Disjoint m s t ↔ ¬ SharedTarget m s t := by
  refine ⟨disjointReject m s t,?_⟩
  intro h a ha hb
  exact h ⟨a,ha,hb⟩
theorem sharedSymm (m : S → T → Prop) (s t : S) (h : SharedTarget m s t) :
    SharedTarget m t s := by
  obtain ⟨a,ha,hb⟩ := h
  exact ⟨a,hb,ha⟩
def missingBool (s t : Bool) := s = t
theorem persistentReasonDifferentTarget :
    Active missingBool false ∧ Active missingBool true ∧ Disjoint missingBool false true := by
  refine ⟨⟨false,rfl⟩,⟨true,rfl⟩,?_⟩
  intro a ha hb
  exact Bool.noConfusion (ha.trans hb.symm)
theorem reasonOnlyNoGo (f : Bool → Bool) :
    ¬ (missingBool false (f true) ∧ missingBool true (f true)) := by
  rintro ⟨a,b⟩
  exact Bool.noConfusion (a.trans b.symm)
def partialMissing (s : Fin 3) (t : Bool) : Prop := (s.val = 0 ∧ t = false) ∨ s.val = 1 ∨ (s.val = 2 ∧ t = true)
theorem adjacentSharedNotTrans :
    SharedTarget partialMissing 0 1 ∧ SharedTarget partialMissing 1 2 ∧ ¬ SharedTarget partialMissing 0 2 := by
  refine ⟨⟨false,Or.inl ⟨rfl,rfl⟩,Or.inr (Or.inl rfl)⟩,
    ⟨true,Or.inr (Or.inl rfl),Or.inr (Or.inr ⟨rfl,rfl⟩)⟩,?_⟩
  rintro ⟨a,ha,hb⟩
  unfold partialMissing at ha hb
  cases a <;> simp_all
end Dependent

section History
variable {S : Type u}
inductive Path (R : S → S → Prop) : S → S → Prop
  | edge {x y} : R x y → Path R x y
  | append {x y z} : Path R x y → R y z → Path R x z
theorem pathTrans (R : S → S → Prop) {a b c : S} (p : Path R a b) (q : Path R b c) : Path R a c := by
  induction q with
  | edge h => exact .append p h
  | append _ h ih => exact .append ih h
theorem pathPreserves (R : S → S → Prop) (P : S → Prop) (step : ∀ a b, R a b → P a → P b)
    {a b : S} (path : Path R a b) (ha : P a) : P b := by
  induction path with
  | edge h => exact step _ _ h ha
  | append _ h ih => exact step _ _ h ih
theorem pathTime (R : S → S → Prop) (time : S → Nat) (step : ∀ a b, R a b → time a < time b)
    {a b : S} (p : Path R a b) : time a < time b := by
  induction p with
  | edge h => exact step _ _ h
  | append _ h ih => exact Nat.lt_trans ih (step _ _ h)
theorem noPathReverse (R : S → S → Prop) (time : S → Nat) (step : ∀ a b, R a b → time a < time b)
    {a b : S} (p : Path R a b) : ¬ Path R b a := by
  intro q
  exact Nat.lt_asymm (pathTime R time step p) (pathTime R time step q)
theorem noSelfPath (R : S → S → Prop) (time : S → Nat) (step : ∀ a b, R a b → time a < time b)
    (a : S) : ¬ Path R a a := fun p => Nat.lt_irrefl _ (pathTime R time step p)
def oneStep (a b : Nat) := b = a + 1
theorem exampleChain : Path oneStep 0 2 := .append (.edge rfl) rfl
theorem directedCycleHasReverse :
    Path (fun a b : Bool => a ≠ b) false true ∧ Path (fun a b : Bool => a ≠ b) true false := by
  exact ⟨.edge (by decide),.edge (by decide)⟩
def branchMerge (a b : Fin 3) := (a.val = 0 ∨ a.val = 1) ∧ b.val = 2
theorem sameLaterDifferentSource :
    Path branchMerge 0 2 ∧ Path branchMerge 1 2 ∧ (0 : Fin 3) ≠ 1 := by
  exact ⟨.edge ⟨Or.inl rfl,rfl⟩,.edge ⟨Or.inr rfl,rfl⟩,by decide⟩
theorem exampleNotIdentity : (0 : Nat) ≠ 2 := by decide
theorem sameLabelNoHistory : (fun _ : Nat => true) 0 = (fun _ : Nat => true) 2 ∧
    ¬ Path (fun _ _ : Nat => False) 0 2 := by
  refine ⟨rfl,?_⟩
  intro p
  cases p with
  | edge h => exact h
  | append _ h => exact h
end History

section Scope
structure Snapshot where
  scope : Nat
  basis : Nat
  missing : List Nat
  deriving DecidableEq
structure Hint where
  scope : Nat
  basis : Nat
  target : Nat
  deriving DecidableEq
def propose (s : Snapshot) : Option Hint :=
  s.missing.head?.map (fun t => ⟨s.scope,s.basis,t⟩)
def Valid (s : Snapshot) (h : Hint) :=
    s.scope = h.scope ∧ s.basis = h.basis ∧ h.target ∈ s.missing
def validate (s : Snapshot) (h : Hint) : Bool :=
    decide (s.scope = h.scope ∧ s.basis = h.basis ∧ h.target ∈ s.missing)
theorem validIff (s : Snapshot) (h : Hint) :
    validate s h = true ↔ Valid s h := by simp [validate,Valid]
theorem rejectMoved (s : Snapshot) (h : Hint) (hn : h.target ∉ s.missing) :
    validate s h = false := by simp [validate,hn]
theorem rejectScope (s : Snapshot) (h : Hint) (hn : s.scope ≠ h.scope) :
    validate s h = false := by simp [validate,hn]
theorem rejectBasis (s : Snapshot) (h : Hint) (hn : s.basis ≠ h.basis) :
    validate s h = false := by simp [validate,hn]
theorem proposeSound (s : Snapshot) (h : Hint) (hp : propose s = some h) : Valid s h := by
  rcases s with ⟨sc,b,ls⟩
  cases ls with
  | nil => simp [propose] at hp
  | cons t ts =>
      simp [propose] at hp
      cases hp
      simp [Valid]
theorem proposeNone (s : Snapshot) : propose s = none ↔ s.missing = [] := by
  cases s with
  | mk sc b ls => cases ls <;> simp [propose]
theorem proposalValid (s : Snapshot) (h : Hint) (p : propose s = some h) :
    validate s h = true := (validIff s h).mpr (proposeSound s h p)
theorem freshTargetAfterChange :
    propose ⟨0,0,[0]⟩ = some ⟨0,0,0⟩ ∧
    validate ⟨0,1,[3]⟩ ⟨0,0,0⟩ = false ∧
    propose ⟨0,1,[3]⟩ = some ⟨0,1,3⟩ := by decide
theorem sameTargetNewBasis :
    propose ⟨0,0,[0]⟩ = some ⟨0,0,0⟩ ∧
    validate ⟨0,1,[0]⟩ ⟨0,0,0⟩ = false ∧
    propose ⟨0,1,[0]⟩ = some ⟨0,1,0⟩ := by decide
theorem sameStampNotEnough :
    validate ⟨0,0,[3]⟩ ⟨0,0,0⟩ = false := by decide
theorem sameNumberDifferentScope :
    validate ⟨1,0,[0]⟩ ⟨0,0,0⟩ = false := by decide
def execution (_h : Hint) : Bool := false
theorem neverGrants (h : Hint) : execution h = false := rfl
end Scope
end Madhyamaka.Pass2Dedication03
#eval Lean.versionString
#print axioms Madhyamaka.Pass2Dedication03.sameTargetActive
#print axioms Madhyamaka.Pass2Dedication03.retainedActive
#print axioms Madhyamaka.Pass2Dedication03.retainedTrans
#print axioms Madhyamaka.Pass2Dedication03.disjointReject
#print axioms Madhyamaka.Pass2Dedication03.rejectOld
#print axioms Madhyamaka.Pass2Dedication03.disjointIff
#print axioms Madhyamaka.Pass2Dedication03.sharedSymm
#print axioms Madhyamaka.Pass2Dedication03.persistentReasonDifferentTarget
#print axioms Madhyamaka.Pass2Dedication03.reasonOnlyNoGo
#print axioms Madhyamaka.Pass2Dedication03.adjacentSharedNotTrans
#print axioms Madhyamaka.Pass2Dedication03.pathTrans
#print axioms Madhyamaka.Pass2Dedication03.pathPreserves
#print axioms Madhyamaka.Pass2Dedication03.pathTime
#print axioms Madhyamaka.Pass2Dedication03.noPathReverse
#print axioms Madhyamaka.Pass2Dedication03.noSelfPath
#print axioms Madhyamaka.Pass2Dedication03.exampleChain
#print axioms Madhyamaka.Pass2Dedication03.directedCycleHasReverse
#print axioms Madhyamaka.Pass2Dedication03.sameLaterDifferentSource
#print axioms Madhyamaka.Pass2Dedication03.exampleNotIdentity
#print axioms Madhyamaka.Pass2Dedication03.sameLabelNoHistory
#print axioms Madhyamaka.Pass2Dedication03.validIff
#print axioms Madhyamaka.Pass2Dedication03.rejectMoved
#print axioms Madhyamaka.Pass2Dedication03.rejectScope
#print axioms Madhyamaka.Pass2Dedication03.rejectBasis
#print axioms Madhyamaka.Pass2Dedication03.proposeSound
#print axioms Madhyamaka.Pass2Dedication03.proposeNone
#print axioms Madhyamaka.Pass2Dedication03.proposalValid
#print axioms Madhyamaka.Pass2Dedication03.freshTargetAfterChange
#print axioms Madhyamaka.Pass2Dedication03.sameTargetNewBasis
#print axioms Madhyamaka.Pass2Dedication03.sameStampNotEnough
#print axioms Madhyamaka.Pass2Dedication03.sameNumberDifferentScope
#print axioms Madhyamaka.Pass2Dedication03.neverGrants
