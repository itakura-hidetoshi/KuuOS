import Lean
namespace Madhyamaka.Ch24V28
#eval Lean.versionString
universe u v w
variable {S : Type u} {A : Type v} {F : Type w}
inductive Reach (R : S → S → Prop) : S → S → Prop where
 | refl (s) : Reach R s s
 | step {s t z} : Reach R s t → R t z → Reach R s z
def NoGain (R : S → S → Prop) (P : S → Prop) := ∀ s t, R s t → ¬ P s → ¬ P t
def Fixed (R : S → S → Prop) (P : S → Prop) := ∀ s t, R s t → (P s ↔ P t)
def New (R : S → S → Prop) (P : S → Prop) (s : S) := ¬ P s ∧ ∃ t, Reach R s t ∧ P t
theorem no_gain_path {R : S → S → Prop} {P : S → Prop} {s t : S}
 (h : NoGain R P) (p : Reach R s t) (n : ¬ P s) : ¬ P t := by
 induction p with
 | refl => exact n
 | step _ e ih => exact h _ _ e ih
theorem no_gain_iff_path {R : S → S → Prop} {P : S → Prop} :
 NoGain R P ↔ ∀ s t, Reach R s t → ¬ P s → ¬ P t := by
 constructor
 · exact fun h _ _ p n => no_gain_path h p n
 · exact fun h s t e n => h s t (.step (.refl s) e) n
theorem fixed_no_gain {R : S → S → Prop} {P : S → Prop} (h : Fixed R P) : NoGain R P :=
 fun s t e n p => n ((h s t e).mpr p)
theorem no_gain_no_new {R : S → S → Prop} {P : S → Prop} (h : NoGain R P) (s : S) : ¬ New R P s := by
 rintro ⟨n,t,p,k⟩
 exact no_gain_path h p n k
theorem new_refutes_fixed {R : S → S → Prop} {P : S → Prop} {s : S} (h : New R P s) : ¬ Fixed R P :=
 fun f => no_gain_no_new (fixed_no_gain f) s h
theorem no_new_everywhere_iff {R : S → S → Prop} {P : S → Prop} :
 (∀ s, ¬ New R P s) ↔ NoGain R P := by
 constructor
 · intro h s t e n k
   exact h s ⟨n,t,.step (.refl s) e,k⟩
 · exact fun h s => no_gain_no_new h s
def lose (s t : Bool) := s = true ∧ t = false
def has (s : Bool) := s = true
theorem loss_no_gain : NoGain lose has := by
 intro s t e n _
 exact n e.1
theorem loss_not_fixed : ¬ Fixed lose has := by
 intro h
 exact Bool.noConfusion ((h true false ⟨rfl,rfl⟩).mp rfl)
theorem no_gain_not_no_existing : NoGain lose has ∧ has true := ⟨loss_no_gain,rfl⟩
def fork (s t : Nat) := s = 1 ∧ t = 2
theorem nonfixed_not_all_acquire : ¬ Fixed fork (fun s => s = 2) ∧ ¬ New fork (fun s => s = 2) 0 := by
 constructor
 · intro h
   have p := (h 1 2 ⟨rfl,rfl⟩).mpr rfl
   omega
 · rintro ⟨_,t,p,k⟩
   have hh : ∀ {s t}, Reach fork s t → s = 0 → t = 0 := by
     intro s t path
     induction path with
     | refl => exact id
     | step _ e ih =>
       intro n
       have z := ih n
       have one := e.1
       omega
   have z := hh p rfl
   omega
structure System (S : Type u) (A : Type v) (F : Type w) where
 existsFruit : F → S → Prop
 attained : A → F → S → Prop
 eligible : A → F → S → Prop
 reported : A → F → S → Prop
def SoundAttain (M : System S A F) := ∀ a f s, M.attained a f s → M.existsFruit f s
def SoundReport (M : System S A F) := ∀ a f s, M.reported a f s → M.attained a f s
def NeedEligible (M : System S A F) := ∀ a f s, M.attained a f s → M.eligible a f s
theorem absent_fruit_no_attainment {M : System S A F} (h : SoundAttain M) {f : F} {s : S} (n : ¬ M.existsFruit f s) :
 ∀ a, ¬ M.attained a f s := fun a k => n (h a f s k)
theorem report_sound_fruit {M : System S A F} (h : SoundAttain M) (r : SoundReport M) {a f s}
 (p : M.reported a f s) : M.existsFruit f s := h a f s (r a f s p)
theorem path_unattained {R : S → S → Prop} {M : System S A F} {a f s t}
 (h : NoGain R (M.attained a f)) (n : ¬ M.attained a f s) (p : Reach R s t) : ¬ M.attained a f t :=
 no_gain_path h p n
theorem attainment_new_refutes_relation_fixed {R : S → S → Prop} {M : System S A F} {a f s}
 (h : New R (M.attained a f) s) : ¬ Fixed R (M.attained a f) := new_refutes_fixed h
theorem ineligible_no_attainment {M : System S A F} (h : NeedEligible M) {a f s} (n : ¬ M.eligible a f s) : ¬ M.attained a f s :=
 fun p => n (h a f s p)
def demo : System Bool Bool Bool :=
 ⟨fun _ _ => True, fun a f s => a = s ∧ f = false, fun _ _ _ => True, fun _ _ _ => True⟩
def transfer (s t : Bool) := s = false ∧ t = true
theorem fruit_exists_constant : Fixed transfer (demo.existsFruit false) := fun _ _ _ => Iff.rfl
theorem subject_new : New transfer (demo.attained true false) false := by
 refine ⟨?_,true,.step (.refl false) ⟨rfl,rfl⟩, rfl, rfl⟩
 intro k
 exact Bool.noConfusion k.1
theorem existence_fixed_relation_not_fixed :
 Fixed transfer (demo.existsFruit false) ∧ ¬ Fixed transfer (demo.attained true false) :=
 ⟨fruit_exists_constant,new_refutes_fixed subject_new⟩
theorem existence_not_attainment : demo.existsFruit false false ∧ ¬ demo.attained true false false :=
 ⟨True.intro,fun h => Bool.noConfusion h.1⟩
theorem subject_scope : demo.attained false false false ∧ ¬ demo.attained true false false :=
 ⟨⟨rfl,rfl⟩,fun h => Bool.noConfusion h.1⟩
theorem fruit_scope : demo.attained false false false ∧ ¬ demo.attained false true false :=
 ⟨⟨rfl,rfl⟩,fun h => Bool.noConfusion h.2⟩
theorem eligibility_not_sufficient : NeedEligible demo ∧ demo.eligible true false false ∧ ¬ demo.attained true false false :=
 ⟨fun _ _ _ _ => True.intro,True.intro,fun h => Bool.noConfusion h.1⟩
theorem report_not_sufficient : demo.reported true false false ∧ ¬ demo.attained true false false :=
 ⟨True.intro,fun h => Bool.noConfusion h.1⟩
theorem existence_bridge_holds : SoundAttain demo := fun _ _ _ _ => True.intro
def Silent : System Bool Bool Bool := {demo with reported := fun _ _ _ => False}
theorem sound_not_complete : SoundReport Silent ∧ Silent.attained false false false ∧ ¬ Silent.reported false false false :=
 ⟨fun _ _ _ p => False.elim p,⟨rfl,rfl⟩,id⟩
-- An aggregate can be unchanged during a change of the attained relation.
def SomeOwner (M : System S A F) (f : F) (s : S) := ∃ a, M.attained a f s
theorem aggregate_constant : Fixed transfer (SomeOwner demo false) := by
 intro s t _
 exact ⟨fun _ => ⟨t,rfl,rfl⟩,fun _ => ⟨s,rfl,rfl⟩⟩
theorem aggregate_not_relation_fixed : Fixed transfer (SomeOwner demo false) ∧ ¬ Fixed transfer (demo.attained true false) :=
 ⟨aggregate_constant,new_refutes_fixed subject_new⟩
theorem aggregate_no_decoder : ¬ ∃ d : Bool → Bool, ∀ s, demo.attained true false s ↔ d true = true := by
 rintro ⟨d,h⟩
 have p : demo.attained true false true := ⟨rfl,rfl⟩
 have q := (h false).mpr ((h true).mp p)
 exact Bool.noConfusion q.1
-- Historical achievement and present retention are distinct.
structure History where
 current : Bool
 ever : Bool
def advance (h : History) (c : Bool) : History := ⟨c,h.ever || c⟩
def Consistent (h : History) := h.current = true → h.ever = true
theorem advance_consistent (h : History) (c : Bool) : Consistent (advance h c) := by
 cases c <;> simp [Consistent,advance]
theorem ever_monotone (h : History) (c : Bool) (p : h.ever = true) : (advance h c).ever = true := by
 simp [advance,p]
theorem history_first_gain (h : History) (n : h.ever = false) :
 (advance h true).ever = true ∧ h.ever = false := by simp [advance,n]
def init : History := ⟨false,false⟩
def gain := advance init true
def lost := advance gain false
def regained := advance lost true
theorem first_gain : init.ever = false ∧ gain.ever = true ∧ gain.current = true := ⟨rfl,rfl,rfl⟩
theorem lost_but_ever : lost.ever = true ∧ lost.current = false := ⟨rfl,rfl⟩
theorem regained_not_first : lost.current = false ∧ regained.current = true ∧ lost.ever = true :=
 ⟨rfl,rfl,rfl⟩
theorem no_current_not_never : ¬ (∀ h : History, Consistent h → h.current = false → h.ever = false) := by
 intro h
 have p := h lost (advance_consistent gain false) rfl
 exact Bool.noConfusion p
theorem same_current_different_history : init.current = lost.current ∧ init.ever ≠ lost.ever :=
 ⟨rfl,by decide⟩
-- Witness transition; authorization and execution/reuse are distinct.
def NewEvent (M : System S A F) (a : A) (f : F) (s t : S) :=
 ¬ M.attained a f s ∧ M.attained a f t
def RelTransfer (M : System S A F) (a b : A) (f : F) (s t : S) :=
 M.attained a f s ∧ ¬ M.attained b f s ∧ ¬ M.attained a f t ∧ M.attained b f t
theorem transfer_has_gain {M : System S A F} {a b f s t} (h : RelTransfer M a b f s t) : NewEvent M b f s t :=
 ⟨h.2.1,h.2.2.2⟩
theorem transfer_has_loss {M : System S A F} {a b f s t} (h : RelTransfer M a b f s t) :
 M.attained a f s ∧ ¬ M.attained a f t := ⟨h.1,h.2.2.1⟩
theorem transfer_distinct {M : System S A F} {a b f s t} (h : RelTransfer M a b f s t) : a ≠ b := by
 intro e
 subst b
 exact h.2.1 h.1
theorem demo_transfer : RelTransfer demo false true false false true :=
 ⟨⟨rfl,rfl⟩,fun h => Bool.noConfusion h.1,fun h => Bool.noConfusion h.1,⟨rfl,rfl⟩⟩
theorem transfer_certificate_not_cause : RelTransfer demo false true false false true ∧
 ¬ (fun (_ _ : Bool) => False) false true := ⟨demo_transfer,id⟩
def Reuse (M : System S A F) (auth : A → F → S → Prop) (a : A) (f : F) (s : S) :=
 M.attained a f s ∧ auth a f s
theorem reuse_needs_authority {M : System S A F} {auth : A → F → S → Prop} {a f s}
 (h : Reuse M auth a f s) : auth a f s := h.2
theorem attained_not_permission : demo.attained false false false ∧ ¬ Reuse demo (fun _ _ _ => False) false false false :=
 ⟨⟨rfl,rfl⟩,fun h => h.2⟩
def ReportOf (M : System S A F) (a : A) (f : F) (s : S) := M.reported a f s
theorem new_scope_safe {M : System S A F} {a f s t}
 (h : NewEvent M a f s t) (sound : SoundAttain M) : M.existsFruit f t := sound a f t h.2
theorem unchanged_meaning_reuse {M : System S A F} {a f s t}
 (h : M.attained a f s) (preserve : M.attained a f s → M.attained a f t) :
 M.attained a f t := preserve h
-- Local no-gain can fail on a context transition.
def UnionR (R T : S → S → Prop) (s t : S) := R s t ∨ T s t
theorem no_gain_union_iff {R T : S → S → Prop} {P : S → Prop} :
 NoGain (UnionR R T) P ↔ NoGain R P ∧ NoGain T P := by
 constructor
 · exact fun h => ⟨fun s t e n => h s t (.inl e) n, fun s t e n => h s t (.inr e) n⟩
 · intro h s t e n
   cases e with
   | inl r => exact h.1 s t r n
   | inr t' => exact h.2 s t t' n
theorem local_no_gain_not_global :
 NoGain (fun a b : Bool => a = b) has ∧
 ¬ NoGain (UnionR (fun a b : Bool => a = b) transfer) has := by
 constructor
 · intro s t e n k
   exact n (e.trans k)
 · intro h
   exact h false true (.inr ⟨rfl,rfl⟩) (by intro h; exact Bool.noConfusion h) rfl
-- A tracked subject can change its local name: the tracking witness is separate.
def TrackNoGain (R : S → S → Prop) (track : S → A → S → A → Prop)
 (P : A → S → Prop) :=
 ∀ s t a b, R s t → track s a t b → ¬ P a s → ¬ P b t
def TrackedStep (R : S → S → Prop) (track : S → A → S → A → Prop)
 (x y : S × A) := R x.1 y.1 ∧ track x.1 x.2 y.1 y.2
theorem track_no_gain_iff {R : S → S → Prop} {track : S → A → S → A → Prop}
 {P : A → S → Prop} :
 TrackNoGain R track P ↔ NoGain (TrackedStep R track) (fun x => P x.2 x.1) := by
 constructor
 · exact fun h x y e n => h x.1 y.1 x.2 y.2 e.1 e.2 n
 · exact fun h s t a b r k n => h (s,a) (t,b) ⟨r,k⟩ n
theorem tracked_path_no_gain {R : S → S → Prop} {track : S → A → S → A → Prop}
 {P : A → S → Prop} {x y : S × A} (h : TrackNoGain R track P)
 (p : Reach (TrackedStep R track) x y) (n : ¬ P x.2 x.1) : ¬ P y.2 y.1 :=
 no_gain_path (R := TrackedStep R track) (P := fun z : S × A => P z.2 z.1) (track_no_gain_iff.mp h) p n
def rename (_s : Bool) (a : Bool) (_t : Bool) (b : Bool) := b = !a
def localHold (a s : Bool) := a = s
theorem rename_preserves_unattained : TrackNoGain transfer rename localHold := by
 intro s t a b e k n p
 cases s <;> cases t <;> cases a <;> cases b <;> simp_all [transfer,rename,localHold]
theorem untracked_name_can_change : ¬ localHold true false ∧ localHold true true :=
 ⟨by intro h; exact Bool.noConfusion h,rfl⟩
-- An added ideal limit is not a finite transition.
def finiteStep (s t : Option Nat) := ∃ n, s = some n ∧ t = some (n+1)
def limitGoal (s : Option Nat) := s = none
theorem finite_no_gain : NoGain finiteStep limitGoal := by
 intro s t e _ g
 obtain ⟨n,_,q⟩ := e
 have e' : some (n+1) = (none : Option Nat) := q.symm.trans g
 cases e'
theorem finite_seq_reach (n : Nat) : Reach finiteStep (some 0) (some n) := by
 induction n with
 | zero => exact .refl _
 | succ n ih => exact .step ih ⟨n,rfl,rfl⟩
theorem ideal_not_finite_reached : ¬ Reach finiteStep (some 0) none := by
 intro p
 exact no_gain_path finite_no_gain p (by intro h; change some 0 = (none : Option Nat) at h; cases h) rfl
theorem each_stage_unattained (n : Nat) : ¬ limitGoal (some n) := by
 intro h
 change some n = (none : Option Nat) at h
 cases h
theorem extending_by_limit_changes_gain :
 NoGain finiteStep limitGoal ∧
 ¬ NoGain (UnionR finiteStep (fun s t => s = some 0 ∧ t = none)) limitGoal := by
 constructor
 · exact finite_no_gain
 · intro h
   exact h (some 0) none (.inr ⟨rfl,rfl⟩) (each_stage_unattained 0) rfl
end Madhyamaka.Ch24V28
#print axioms Madhyamaka.Ch24V28.no_gain_path
#print axioms Madhyamaka.Ch24V28.no_gain_iff_path
#print axioms Madhyamaka.Ch24V28.fixed_no_gain
#print axioms Madhyamaka.Ch24V28.no_gain_no_new
#print axioms Madhyamaka.Ch24V28.new_refutes_fixed
#print axioms Madhyamaka.Ch24V28.no_new_everywhere_iff
#print axioms Madhyamaka.Ch24V28.loss_no_gain
#print axioms Madhyamaka.Ch24V28.loss_not_fixed
#print axioms Madhyamaka.Ch24V28.no_gain_not_no_existing
#print axioms Madhyamaka.Ch24V28.nonfixed_not_all_acquire
#print axioms Madhyamaka.Ch24V28.absent_fruit_no_attainment
#print axioms Madhyamaka.Ch24V28.report_sound_fruit
#print axioms Madhyamaka.Ch24V28.path_unattained
#print axioms Madhyamaka.Ch24V28.attainment_new_refutes_relation_fixed
#print axioms Madhyamaka.Ch24V28.ineligible_no_attainment
#print axioms Madhyamaka.Ch24V28.fruit_exists_constant
#print axioms Madhyamaka.Ch24V28.subject_new
#print axioms Madhyamaka.Ch24V28.existence_fixed_relation_not_fixed
#print axioms Madhyamaka.Ch24V28.existence_not_attainment
#print axioms Madhyamaka.Ch24V28.subject_scope
#print axioms Madhyamaka.Ch24V28.fruit_scope
#print axioms Madhyamaka.Ch24V28.eligibility_not_sufficient
#print axioms Madhyamaka.Ch24V28.report_not_sufficient
#print axioms Madhyamaka.Ch24V28.existence_bridge_holds
#print axioms Madhyamaka.Ch24V28.sound_not_complete
#print axioms Madhyamaka.Ch24V28.aggregate_constant
#print axioms Madhyamaka.Ch24V28.aggregate_not_relation_fixed
#print axioms Madhyamaka.Ch24V28.aggregate_no_decoder
#print axioms Madhyamaka.Ch24V28.advance_consistent
#print axioms Madhyamaka.Ch24V28.ever_monotone
#print axioms Madhyamaka.Ch24V28.history_first_gain
#print axioms Madhyamaka.Ch24V28.first_gain
#print axioms Madhyamaka.Ch24V28.lost_but_ever
#print axioms Madhyamaka.Ch24V28.regained_not_first
#print axioms Madhyamaka.Ch24V28.no_current_not_never
#print axioms Madhyamaka.Ch24V28.same_current_different_history
#print axioms Madhyamaka.Ch24V28.transfer_has_gain
#print axioms Madhyamaka.Ch24V28.transfer_has_loss
#print axioms Madhyamaka.Ch24V28.transfer_distinct
#print axioms Madhyamaka.Ch24V28.demo_transfer
#print axioms Madhyamaka.Ch24V28.transfer_certificate_not_cause
#print axioms Madhyamaka.Ch24V28.reuse_needs_authority
#print axioms Madhyamaka.Ch24V28.attained_not_permission
#print axioms Madhyamaka.Ch24V28.new_scope_safe
#print axioms Madhyamaka.Ch24V28.unchanged_meaning_reuse
#print axioms Madhyamaka.Ch24V28.no_gain_union_iff
#print axioms Madhyamaka.Ch24V28.local_no_gain_not_global
#print axioms Madhyamaka.Ch24V28.track_no_gain_iff
#print axioms Madhyamaka.Ch24V28.tracked_path_no_gain
#print axioms Madhyamaka.Ch24V28.rename_preserves_unattained
#print axioms Madhyamaka.Ch24V28.untracked_name_can_change
#print axioms Madhyamaka.Ch24V28.finite_no_gain
#print axioms Madhyamaka.Ch24V28.finite_seq_reach
#print axioms Madhyamaka.Ch24V28.ideal_not_finite_reached
#print axioms Madhyamaka.Ch24V28.each_stage_unattained
#print axioms Madhyamaka.Ch24V28.extending_by_limit_changes_gain
