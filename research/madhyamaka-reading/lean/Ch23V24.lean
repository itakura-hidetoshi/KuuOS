import Lean
namespace Madhyamaka.Ch23V24
-- Relative invariance of a Boolean predicate, not a definition of svabhāva.
def Invariant {S : Type} (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∀ s t, R s t → p s = p t
def CanClear {S : Type} (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∃ s t, R s t ∧ p s = true ∧ p t = false
def NoLoss {S : Type} (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∀ s t, R s t → p s = true → p t = true
def NoOnset {S : Type} (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∀ s t, R s t → p s = false → p t = false
theorem invariant_noLoss {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : Invariant R p) : NoLoss R p := by
  intro s t hr hp
  exact (h s t hr).symm.trans hp
theorem invariant_noOnset {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : Invariant R p) : NoOnset R p := by
  intro s t hr hp
  exact (h s t hr).symm.trans hp
theorem noLoss_noClear {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : NoLoss R p) : ¬ CanClear R p := by
  rintro ⟨s,t,hr,hs,ht⟩
  exact Bool.noConfusion (ht.symm.trans (h s t hr hs))
theorem noClear_noLoss {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : ¬ CanClear R p) : NoLoss R p := by
  intro s t hr hs
  cases ht : p t with
  | false => exact False.elim (h ⟨s,t,hr,hs,ht⟩)
  | true => rfl
theorem noClear_iff_noLoss {S : Type} (R : S → S → Prop) (p : S → Bool) :
    (¬ CanClear R p) ↔ NoLoss R p := ⟨noClear_noLoss,noLoss_noClear⟩
theorem invariant_noClear {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : Invariant R p) : ¬ CanClear R p := noLoss_noClear (invariant_noLoss h)
theorem clear_refutes_invariant {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : CanClear R p) : ¬ Invariant R p := fun i => invariant_noClear i h
theorem invariant_iff {S : Type} (R : S → S → Prop) (p : S → Bool) :
    Invariant R p ↔ NoLoss R p ∧ NoOnset R p := by
  constructor
  · exact fun h => ⟨invariant_noLoss h,invariant_noOnset h⟩
  · rintro ⟨h,k⟩ s t hr
    cases hs : p s with
    | false => exact (k s t hr hs).symm
    | true => exact (h s t hr hs).symm
theorem invariant_restrict {S : Type} {R Q : S → S → Prop} {p : S → Bool}
    (incl : ∀ s t, Q s t → R s t) (h : Invariant R p) : Invariant Q p :=
  fun s t e => h s t (incl s t e)
theorem clear_extend {S : Type} {R Q : S → S → Prop} {p : S → Bool}
    (incl : ∀ s t, R s t → Q s t) (h : CanClear R p) : CanClear Q p := by
  obtain ⟨s,t,e,hs,ht⟩ := h
  exact ⟨s,t,incl s t e,hs,ht⟩
theorem invariant_union {S : Type} (R Q : S → S → Prop) (p : S → Bool) :
    Invariant (fun s t => R s t ∨ Q s t) p ↔ Invariant R p ∧ Invariant Q p := by
  constructor
  · intro h
    exact ⟨fun s t e => h s t (Or.inl e),fun s t e => h s t (Or.inr e)⟩
  · rintro ⟨h,k⟩ s t (e|e)
    · exact h s t e
    · exact k s t e
inductive Reach {S : Type} (R : S → S → Prop) : S → S → Prop
  | refl (s : S) : Reach R s s
  | step {s t u : S} : Reach R s t → R t u → Reach R s u
theorem invariant_reach {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : Invariant R p) {s t : S} (e : Reach R s t) : p s = p t := by
  induction e with
  | refl => rfl
  | step _ hr ih => exact ih.trans (h _ _ hr)
theorem noLoss_reach {S : Type} {R : S → S → Prop} {p : S → Bool}
    (h : NoLoss R p) {s t : S} (e : Reach R s t) (hs : p s = true) : p t = true := by
  induction e with
  | refl => exact hs
  | step _ hr ih => exact h _ _ hr ih
theorem path_clear_refutes_noLoss {S : Type} {R : S → S → Prop} {p : S → Bool}
    {s t : S} (e : Reach R s t) (hs : p s = true) (ht : p t = false) : ¬ NoLoss R p :=
  fun h => Bool.noConfusion (ht.symm.trans (noLoss_reach h e hs))
def birth (s t : Bool) : Prop := s = false ∧ t = true
def stay (s t : Bool) : Prop := s = t
def release (s t : Bool) : Prop := s = true ∧ t = false
theorem birth_not_invariant : ¬ Invariant birth id := by
  intro h
  exact Bool.noConfusion (h false true ⟨rfl,rfl⟩)
theorem birth_no_clear : ¬ CanClear birth id := by
  rintro ⟨s,t,⟨a,_⟩,b,_⟩
  exact Bool.noConfusion (a.symm.trans b)
theorem stay_invariant : Invariant stay id := fun _ _ h => h
theorem release_clear : CanClear release id := ⟨true,false,⟨rfl,rfl⟩,rfl,rfl⟩
theorem policy_union_not_invariant : ¬ Invariant (fun s t => stay s t ∨ release s t) id :=
  clear_refutes_invariant (clear_extend (fun _ _ h => Or.inr h) release_clear)
-- Preserve the episode and its provenance while changing only its status.
structure Episode where
  owner : Nat
  serial : Nat
  active : Bool
  deriving DecidableEq, Repr
def stop (e : Episode) : Episode := {e with active := false}
def enable (e : Episode) : Episode := {e with active := true}
theorem stop_owner (e : Episode) : (stop e).owner = e.owner := rfl
theorem stop_serial (e : Episode) : (stop e).serial = e.serial := rfl
theorem stop_inactive (e : Episode) : (stop e).active = false := rfl
theorem stop_idem (e : Episode) : stop (stop e) = stop e := rfl
theorem stop_fixed_iff (e : Episode) : stop e = e ↔ e.active = false := by
  constructor
  · intro h; exact (congrArg Episode.active h).symm
  · intro h; cases e; simp_all [stop]
theorem actual_loss_changes (e : Episode) (h : e.active = true) : stop e ≠ e := by
  intro eq
  exact Bool.noConfusion ((stop_fixed_iff e).mp eq |>.symm.trans h)
theorem stop_not_injective : stop ⟨0,1,true⟩ = stop ⟨0,1,false⟩ := rfl
theorem stop_no_decoder : ¬ ∃ d : Episode → Episode, ∀ e, d (stop e) = e := by
  rintro ⟨d,h⟩
  have eq := (h ⟨0,1,true⟩).symm.trans (h ⟨0,1,false⟩)
  exact Bool.noConfusion (congrArg Episode.active eq)
theorem different_owners_retained : stop ⟨0,1,true⟩ ≠ stop ⟨1,1,true⟩ := by decide
theorem different_serials_retained : stop ⟨0,1,true⟩ ≠ stop ⟨0,2,true⟩ := by decide
theorem restart_possible (e : Episode) : (enable (stop e)).active = true := rfl
def perform (allowed requested : Bool) (e : Episode) : Episode :=
  if allowed && requested then stop e else e
theorem allowed_not_requested (e : Episode) : perform true false e = e := rfl
theorem denied_request (e : Episode) : perform false true e = e := rfl
theorem actual_execution (e : Episode) : perform true true e = stop e := rfl
theorem performed_loss_iff (allowed requested : Bool) (e : Episode) :
    (e.active = true ∧ (perform allowed requested e).active = false) ↔
      (e.active = true ∧ allowed = true ∧ requested = true) := by
  cases allowed <;> cases requested <;> cases e with
  | mk o n a => cases a <;> simp [perform,stop]
def visible (seen : Bool) (e : Episode) : Option Bool := if seen then some e.active else none
theorem unseen_active (e : Episode) : visible false e = none := rfl
theorem unknown_not_cleared (e : Episode) : visible false e ≠ some false := by simp [visible]
theorem seen_stop (e : Episode) : visible true (stop e) = some false := rfl
theorem same_hidden (e : Episode) : visible false e = visible false (stop e) := rfl
theorem hidden_no_decoder : ¬ ∃ d : Option Bool → Bool, ∀ e, d (visible false e) = e.active := by
  rintro ⟨d,h⟩
  have eq := (h ⟨0,1,true⟩).symm.trans (h ⟨0,1,false⟩)
  exact Bool.noConfusion eq
-- Same current episode can belong to policies with distinct release possibility.
def fixedPolicy (e f : Episode) : Prop := e = f
def openPolicy (e f : Episode) : Prop := e = f ∨ f = stop e
theorem fixed_policy_invariant : Invariant fixedPolicy Episode.active :=
  fun _ _ h => congrArg Episode.active h
theorem open_policy_clear : CanClear openPolicy Episode.active :=
  ⟨⟨0,1,true⟩,⟨0,1,false⟩,Or.inr rfl,rfl,rfl⟩
theorem open_policy_not_invariant : ¬ Invariant openPolicy Episode.active :=
  clear_refutes_invariant open_policy_clear
theorem fixed_scope_included (e f : Episode) (h : fixedPolicy e f) : openPolicy e f := Or.inl h
-- Strongest alternative: an active manifestation can stop while a latent tag remains.
structure Latent where
  potential : Bool
  manifest : Bool
  deriving DecidableEq, Repr
def suppress (x : Latent) : Latent := {x with manifest := false}
def latentPolicy (x y : Latent) : Prop := y = suppress x
theorem potential_invariant : Invariant latentPolicy Latent.potential := by
  intro x y h; rw [h]; rfl
theorem manifestation_clear : CanClear latentPolicy Latent.manifest :=
  ⟨⟨true,true⟩,⟨true,false⟩,rfl,rfl,rfl⟩
theorem manifestation_not_invariant : ¬ Invariant latentPolicy Latent.manifest :=
  clear_refutes_invariant manifestation_clear
theorem no_latent_clear : ¬ CanClear latentPolicy Latent.potential :=
  invariant_noClear potential_invariant
theorem same_manifest_different_potential :
    (suppress ⟨true,true⟩).manifest = (suppress ⟨false,true⟩).manifest ∧
    (suppress ⟨true,true⟩).potential ≠ (suppress ⟨false,true⟩).potential := by decide
theorem no_latent_decoder : ¬ ∃ d : Bool → Bool, ∀ x, d (suppress x).manifest = x.potential := by
  rintro ⟨d,h⟩
  have e := (h ⟨true,true⟩).symm.trans (h ⟨false,true⟩)
  exact Bool.noConfusion e
end Madhyamaka.Ch23V24
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V24.invariant_noLoss
#print axioms Madhyamaka.Ch23V24.invariant_noOnset
#print axioms Madhyamaka.Ch23V24.noLoss_noClear
#print axioms Madhyamaka.Ch23V24.noClear_noLoss
#print axioms Madhyamaka.Ch23V24.noClear_iff_noLoss
#print axioms Madhyamaka.Ch23V24.invariant_noClear
#print axioms Madhyamaka.Ch23V24.clear_refutes_invariant
#print axioms Madhyamaka.Ch23V24.invariant_iff
#print axioms Madhyamaka.Ch23V24.invariant_restrict
#print axioms Madhyamaka.Ch23V24.clear_extend
#print axioms Madhyamaka.Ch23V24.invariant_union
#print axioms Madhyamaka.Ch23V24.invariant_reach
#print axioms Madhyamaka.Ch23V24.noLoss_reach
#print axioms Madhyamaka.Ch23V24.path_clear_refutes_noLoss
#print axioms Madhyamaka.Ch23V24.birth_not_invariant
#print axioms Madhyamaka.Ch23V24.birth_no_clear
#print axioms Madhyamaka.Ch23V24.stay_invariant
#print axioms Madhyamaka.Ch23V24.release_clear
#print axioms Madhyamaka.Ch23V24.policy_union_not_invariant
#print axioms Madhyamaka.Ch23V24.stop_owner
#print axioms Madhyamaka.Ch23V24.stop_serial
#print axioms Madhyamaka.Ch23V24.stop_inactive
#print axioms Madhyamaka.Ch23V24.stop_idem
#print axioms Madhyamaka.Ch23V24.stop_fixed_iff
#print axioms Madhyamaka.Ch23V24.actual_loss_changes
#print axioms Madhyamaka.Ch23V24.stop_not_injective
#print axioms Madhyamaka.Ch23V24.stop_no_decoder
#print axioms Madhyamaka.Ch23V24.different_owners_retained
#print axioms Madhyamaka.Ch23V24.different_serials_retained
#print axioms Madhyamaka.Ch23V24.restart_possible
#print axioms Madhyamaka.Ch23V24.allowed_not_requested
#print axioms Madhyamaka.Ch23V24.denied_request
#print axioms Madhyamaka.Ch23V24.actual_execution
#print axioms Madhyamaka.Ch23V24.performed_loss_iff
#print axioms Madhyamaka.Ch23V24.unseen_active
#print axioms Madhyamaka.Ch23V24.unknown_not_cleared
#print axioms Madhyamaka.Ch23V24.seen_stop
#print axioms Madhyamaka.Ch23V24.same_hidden
#print axioms Madhyamaka.Ch23V24.hidden_no_decoder
#print axioms Madhyamaka.Ch23V24.fixed_policy_invariant
#print axioms Madhyamaka.Ch23V24.open_policy_clear
#print axioms Madhyamaka.Ch23V24.open_policy_not_invariant
#print axioms Madhyamaka.Ch23V24.fixed_scope_included
#print axioms Madhyamaka.Ch23V24.potential_invariant
#print axioms Madhyamaka.Ch23V24.manifestation_clear
#print axioms Madhyamaka.Ch23V24.manifestation_not_invariant
#print axioms Madhyamaka.Ch23V24.no_latent_clear
#print axioms Madhyamaka.Ch23V24.same_manifest_different_potential
#print axioms Madhyamaka.Ch23V24.no_latent_decoder
