import Lean
namespace Madhyamaka.Ch24V29
#eval Lean.versionString
universe u v w
variable {A : Type u} {F : Type v}
structure Roles (A : Type u) (F : Type v) where
 possible : F → Prop
 actual : F → Prop
 attained : A → F → Prop
 toward : A → F → Prop
 community : Prop
 reported : A → F → Bool → Prop
def AnyAttained (M : Roles A F) := ∃ a f, M.attained a f
def AnyToward (M : Roles A F) := ∃ a f, M.toward a f
def Role (M : Roles A F) (a : A) (r : F × Bool) := if r.2 then M.attained a r.1 else M.toward a r.1
def AnyRole (M : Roles A F) := ∃ a r, Role M a r
def Coverage (M : Roles A F) := ∀ r, ∃ a, Role M a r
def Assignment (M : Roles A F) (g : F × Bool → A) := ∀ r, Role M (g r) r
def DistinctAssignment (M : Roles A F) := ∃ g, Assignment M g ∧ Function.Injective g
def ActualSound (M : Roles A F) := ∀ a f, M.attained a f → M.actual f
def ActualPossible (M : Roles A F) := ∀ f, M.actual f → M.possible f
def TowardSound (M : Roles A F) := ∀ a f, M.toward a f → M.possible f
def CommunitySound (M : Roles A F) := M.community → AnyRole M
theorem actual_absent_no_attained {M : Roles A F} (h : ActualSound M) (n : ∀ f, ¬ M.actual f) : ¬ AnyAttained M := by
 rintro ⟨a,f,k⟩
 exact n f (h a f k)
theorem possible_absent_no_actual {M : Roles A F} (h : ActualPossible M) (n : ∀ f, ¬ M.possible f) :
 ∀ f, ¬ M.actual f := fun f a => n f (h f a)
theorem possible_absent_no_toward {M : Roles A F} (h : TowardSound M) (n : ∀ f, ¬ M.possible f) :
 ¬ AnyToward M := by
 rintro ⟨a,f,k⟩
 exact n f (h a f k)
theorem role_cases {M : Roles A F} {a : A} {r : F × Bool} (h : Role M a r) : M.attained a r.1 ∨ M.toward a r.1 := by
 rcases r with ⟨f,b⟩
 cases b
 · exact .inr h
 · exact .inl h
theorem any_role_iff {M : Roles A F} : AnyRole M ↔ AnyAttained M ∨ AnyToward M := by
 constructor
 · rintro ⟨a,r,h⟩
   cases role_cases h with
   | inl k => exact .inl ⟨a,r.1,k⟩
   | inr k => exact .inr ⟨a,r.1,k⟩
 · intro h
   cases h with
   | inl k =>
     obtain ⟨a,f,p⟩ := k
     exact ⟨a,(f,true),p⟩
   | inr k =>
     obtain ⟨a,f,p⟩ := k
     exact ⟨a,(f,false),p⟩
theorem no_roles_no_community {M : Roles A F} (h : CommunitySound M) (n : ¬ AnyRole M) :
 ¬ M.community := fun c => n (h c)
theorem no_fruit_no_roles {M : Roles A F} (h : ActualSound M) (k : ActualPossible M) (t : TowardSound M)
 (n : ∀ f, ¬ M.possible f) : ¬ AnyRole M := by
 intro r
 cases any_role_iff.mp r with
 | inl a => exact actual_absent_no_attained h (possible_absent_no_actual k n) a
 | inr b => exact possible_absent_no_toward t n b
theorem no_fruit_no_community {M : Roles A F} (h : ActualSound M) (k : ActualPossible M) (t : TowardSound M)
 (c : CommunitySound M) (n : ∀ f, ¬ M.possible f) : ¬ M.community :=
 no_roles_no_community c (no_fruit_no_roles h k t n)
theorem coverage_has_any {M : Roles A F} (c : Coverage M) (f : F) : AnyRole M := by
 obtain ⟨a,r⟩ := c (f,true)
 exact ⟨a,(f,true),r⟩
theorem assign_coverage {M : Roles A F} {g : F × Bool → A} (h : Assignment M g) : Coverage M :=
 fun r => ⟨g r,h r⟩
theorem coverage_assignment {M : Roles A F} (h : Coverage M) :
 ∃ g : F × Bool → A, Assignment M g := by
 classical
 exact ⟨fun r => Classical.choose (h r),fun r => Classical.choose_spec (h r)⟩
theorem distinct_coverage {M : Roles A F} (h : DistinctAssignment M) : Coverage M :=
 by
 obtain ⟨_,a,_⟩ := h
 exact assign_coverage a
def approaching : Roles Unit Unit := ⟨fun _ => True,fun _ => False,fun _ _ => False,fun _ _ => True,False,fun _ _ _ => False⟩
theorem approach_sound : ActualSound approaching ∧ ActualPossible approaching ∧ TowardSound approaching :=
 ⟨fun _ _ h => h,fun _ _ => True.intro,fun _ _ _ => True.intro⟩
theorem absent_actual_with_toward : (∀ f, ¬ approaching.actual f) ∧ AnyToward approaching :=
 ⟨fun _ => id,⟨(),(),True.intro⟩⟩
theorem toward_not_attainment : approaching.toward () () ∧ ¬ approaching.attained () () :=
 ⟨True.intro,id⟩
def imaginary : Roles Unit Unit := ⟨fun _ => False,fun _ => False,fun _ _ => False,fun _ _ => True,True,fun _ _ _ => True⟩
theorem no_possible_without_bridge : (∀ f, ¬ imaginary.possible f) ∧ AnyToward imaginary :=
 ⟨fun _ => id,⟨(),(),True.intro⟩⟩
theorem toward_bridge_fails : ¬ TowardSound imaginary :=
 fun h => h () () True.intro
theorem label_not_qualification : imaginary.reported () () true ∧ ¬ Role imaginary () ((),true) :=
 ⟨True.intro,id⟩
def unsupportedCommunity : Roles Unit Unit := ⟨fun _ => False,fun _ => False,fun _ _ => False,fun _ _ => False,True,fun _ _ _ => False⟩
theorem unsupported_no_role : ¬ AnyRole unsupportedCommunity := by
 intro h
 cases any_role_iff.mp h with
 | inl a => obtain ⟨_,_,p⟩ := a; exact p
 | inr b => obtain ⟨_,_,p⟩ := b; exact p
theorem community_bridge_required : unsupportedCommunity.community ∧ ¬ AnyRole unsupportedCommunity :=
 ⟨True.intro,unsupported_no_role⟩
def eightRoles : Roles Unit (Fin 4) := ⟨fun _ => True,fun _ => True,fun _ _ => True,fun _ _ => True,False,fun _ _ _ => True⟩
theorem one_actor_covers_eight : Coverage eightRoles := by
 intro ⟨f,b⟩
 cases b <;> exact ⟨(),True.intro⟩
theorem eight_coverage_not_community : Coverage eightRoles ∧ ¬ eightRoles.community :=
 ⟨one_actor_covers_eight,id⟩
theorem eight_roles_not_eight_distinct : ¬ DistinctAssignment eightRoles := by
 rintro ⟨g,_,inj⟩
 have h : g (0,false) = g (0,true) := Subsingleton.elim _ _
 have e := congrArg Prod.snd (inj h)
 exact Bool.noConfusion e
def twoPersons : Roles Bool Unit := ⟨fun _ => True,fun _ => True,fun a _ => a = false,fun a _ => a = false,False,fun _ _ _ => False⟩
theorem two_persons_cover : Coverage twoPersons := by
 intro ⟨f,b⟩
 cases b <;> exact ⟨false,rfl⟩
theorem two_persons_no_distinct : ¬ DistinctAssignment twoPersons := by
 rintro ⟨g,h,inj⟩
 have l : g ((),false) = false := h ((),false)
 have r : g ((),true) = false := h ((),true)
 exact Bool.noConfusion (congrArg Prod.snd (inj (l.trans r.symm)))
def Joint (M : Roles A F) (compat : (F × Bool → A) → Prop) := ∃ g, Assignment M g ∧ compat g
theorem joint_coverage {M : Roles A F} {compat : (F × Bool → A) → Prop} (h : Joint M compat) : Coverage M := by
 obtain ⟨g,a,_⟩ := h
 exact assign_coverage a
theorem individual_not_joint : Coverage twoPersons ∧ ¬ Joint twoPersons Function.Injective :=
 ⟨two_persons_cover,two_persons_no_distinct⟩
variable {S : Type w}
def NoGain (R : S → S → Prop) (P : S → Prop) := ∀ s t, R s t → ¬ P s → ¬ P t
def constantHeld (_ : Bool) := True
theorem no_gain_existing_role : NoGain (fun _ _ : Bool => True) constantHeld ∧ constantHeld true :=
 ⟨fun _ _ _ n _ => n True.intro,True.intro⟩
def localRole (s a : Bool) (r : Unit × Bool) := s = r.2 ∧ a = false
theorem each_role_some_world : ∀ r, ∃ s a, localRole s a r := by
 intro r
 exact ⟨r.2,false,rfl,rfl⟩
theorem no_joint_world : ¬ ∃ s, ∀ r, ∃ a, localRole s a r := by
 rintro ⟨s,h⟩
 obtain ⟨a,l,_⟩ := h ((),false)
 obtain ⟨b,r,_⟩ := h ((),true)
 exact Bool.noConfusion (l.symm.trans r)
theorem joint_world_each_role {P : S → A → F × Bool → Prop} (h : ∃ s, ∀ r, ∃ a, P s a r) : ∀ r, ∃ s a, P s a r := by
 obtain ⟨s,h⟩ := h
 intro r
 obtain ⟨a,p⟩ := h r
 exact ⟨s,a,p⟩
def CanReach {S : Type w} (R : S → S → Prop) (Goal : S → Prop) := ∃ s t, R s t ∧ Goal t
def candidate (R : S → S → Prop) (Goal : S → Prop) (s : S) := ∃ t, R s t ∧ Goal t
theorem candidate_goal_nonempty {R : S → S → Prop} {Goal : S → Prop} {s} (h : candidate R Goal s) : ∃ t, Goal t := by
 obtain ⟨t,_,g⟩ := h
 exact ⟨t,g⟩
theorem goal_empty_no_candidate {R : S → S → Prop} {Goal : S → Prop} (n : ∀ t, ¬ Goal t) : ∀ s, ¬ candidate R Goal s :=
 fun _ h => let ⟨t,_,p⟩ := h; n t p
theorem candidate_not_current :
 candidate (fun s t : Bool => s = false ∧ t = true) (fun t => t = true) false ∧ ¬ (false = true) :=
 ⟨⟨true,⟨rfl,rfl⟩,rfl⟩,by decide⟩
theorem nonempty_goal_not_candidate :
 (∃ t : Bool, t = true) ∧ ¬ candidate (fun s t : Bool => s = t) (fun t => t = true) false := by
 refine ⟨⟨true,rfl⟩,?_⟩
 rintro ⟨t,e,g⟩
 exact Bool.noConfusion (e.trans g)
def AuthorizedRole (M : Roles A F) (auth : A → F × Bool → Prop) (a : A) (r : F × Bool) := Role M a r ∧ auth a r
theorem role_needs_authority {M : Roles A F} {auth : A → F × Bool → Prop} {a r} (n : ¬ auth a r) :
 ¬ AuthorizedRole M auth a r := fun h => n h.2
theorem role_not_authority : Role eightRoles () (0,true) ∧ ¬ AuthorizedRole eightRoles (fun _ _ => False) () (0,true) :=
 ⟨True.intro,fun h => h.2⟩
-- A valid role is not a mere label; different roles may share a name.
def ReportSound (M : Roles A F) := ∀ a f b, M.reported a f b → Role M a (f,b)
theorem sound_report_valid_role {M : Roles A F} (h : ReportSound M) {a f b}
 (r : M.reported a f b) : Role M a (f,b) := h a f b r
theorem no_roles_no_sound_reports {M : Roles A F} (h : ReportSound M) (n : ¬ AnyRole M) :
 ∀ a f b, ¬ M.reported a f b := fun a f b r => n ⟨a,(f,b),h a f b r⟩
theorem imaginary_report_unsound : ¬ ReportSound imaginary := by
 intro h
 exact (label_not_qualification.2) (h () () true True.intro)
-- A general obstruction to a distinct assignment even with many people.
theorem shared_unique_actor_obstruction {M : Roles A F} {r s : F × Bool} {a : A}
 (ne : r ≠ s) (hr : ∀ x, Role M x r → x = a) (hs : ∀ x, Role M x s → x = a) :
 ¬ DistinctAssignment M := by
 rintro ⟨g,h,inj⟩
 exact ne (inj ((hr _ (h r)).trans (hs _ (h s)).symm))
-- Only matched scope may transfer a role certificate.
def RoleTransport {B : Type w} (M : Roles A F) (N : Roles B F) (map : A → B) :=
 ∀ a r, Role M a r → Role N (map a) r
theorem role_transport_coverage {B : Type w} {M : Roles A F} {N : Roles B F} {map : A → B}
 (h : RoleTransport M N map) (c : Coverage M) : Coverage N := by
 intro r
 obtain ⟨a,p⟩ := c r
 exact ⟨map a,h a r p⟩
theorem role_transport_distinct {B : Type w} {M : Roles A F} {N : Roles B F} {map : A → B}
 (h : RoleTransport M N map) (inj : Function.Injective map) (c : DistinctAssignment M) :
 DistinctAssignment N := by
 obtain ⟨g,p,k⟩ := c
 exact ⟨map ∘ g, fun r => h (g r) r (p r), fun _ _ e => k (inj e)⟩
def splitRoles : Roles Bool Unit :=
 ⟨fun _ => True,fun _ => True,fun a _ => a = true,fun a _ => a = false,False,fun _ _ _ => False⟩
def mergedRoles : Roles Unit Unit :=
 ⟨fun _ => True,fun _ => True,fun _ _ => True,fun _ _ => True,False,fun _ _ _ => False⟩
theorem split_distinct : DistinctAssignment splitRoles := by
 refine ⟨Prod.snd,?_,?_⟩
 · intro ⟨f,b⟩
   cases b <;> rfl
 · intro ⟨a,b⟩ ⟨c,d⟩ h
   cases a; cases c
   exact congrArg (fun v : Bool => ((),v)) h
theorem merged_transport : RoleTransport splitRoles mergedRoles (fun _ => ()) := by
 intro a ⟨f,b⟩ h
 cases b <;> exact True.intro
theorem merged_covers : Coverage mergedRoles := role_transport_coverage merged_transport (distinct_coverage split_distinct)
theorem merged_not_distinct : ¬ DistinctAssignment mergedRoles := by
 apply shared_unique_actor_obstruction (r := ((),false)) (s := ((),true)) (a := ())
 · intro h
   exact Bool.noConfusion (congrArg Prod.snd h)
 · intro x _
   cases x; rfl
 · intro x _
   cases x; rfl
end Madhyamaka.Ch24V29
#print axioms Madhyamaka.Ch24V29.actual_absent_no_attained
#print axioms Madhyamaka.Ch24V29.possible_absent_no_actual
#print axioms Madhyamaka.Ch24V29.possible_absent_no_toward
#print axioms Madhyamaka.Ch24V29.role_cases
#print axioms Madhyamaka.Ch24V29.any_role_iff
#print axioms Madhyamaka.Ch24V29.no_roles_no_community
#print axioms Madhyamaka.Ch24V29.no_fruit_no_roles
#print axioms Madhyamaka.Ch24V29.no_fruit_no_community
#print axioms Madhyamaka.Ch24V29.coverage_has_any
#print axioms Madhyamaka.Ch24V29.assign_coverage
#print axioms Madhyamaka.Ch24V29.coverage_assignment
#print axioms Madhyamaka.Ch24V29.distinct_coverage
#print axioms Madhyamaka.Ch24V29.approach_sound
#print axioms Madhyamaka.Ch24V29.absent_actual_with_toward
#print axioms Madhyamaka.Ch24V29.toward_not_attainment
#print axioms Madhyamaka.Ch24V29.no_possible_without_bridge
#print axioms Madhyamaka.Ch24V29.toward_bridge_fails
#print axioms Madhyamaka.Ch24V29.label_not_qualification
#print axioms Madhyamaka.Ch24V29.unsupported_no_role
#print axioms Madhyamaka.Ch24V29.community_bridge_required
#print axioms Madhyamaka.Ch24V29.one_actor_covers_eight
#print axioms Madhyamaka.Ch24V29.eight_coverage_not_community
#print axioms Madhyamaka.Ch24V29.eight_roles_not_eight_distinct
#print axioms Madhyamaka.Ch24V29.two_persons_cover
#print axioms Madhyamaka.Ch24V29.two_persons_no_distinct
#print axioms Madhyamaka.Ch24V29.joint_coverage
#print axioms Madhyamaka.Ch24V29.individual_not_joint
#print axioms Madhyamaka.Ch24V29.no_gain_existing_role
#print axioms Madhyamaka.Ch24V29.each_role_some_world
#print axioms Madhyamaka.Ch24V29.no_joint_world
#print axioms Madhyamaka.Ch24V29.joint_world_each_role
#print axioms Madhyamaka.Ch24V29.candidate_goal_nonempty
#print axioms Madhyamaka.Ch24V29.goal_empty_no_candidate
#print axioms Madhyamaka.Ch24V29.candidate_not_current
#print axioms Madhyamaka.Ch24V29.nonempty_goal_not_candidate
#print axioms Madhyamaka.Ch24V29.role_needs_authority
#print axioms Madhyamaka.Ch24V29.role_not_authority
#print axioms Madhyamaka.Ch24V29.sound_report_valid_role
#print axioms Madhyamaka.Ch24V29.no_roles_no_sound_reports
#print axioms Madhyamaka.Ch24V29.imaginary_report_unsound
#print axioms Madhyamaka.Ch24V29.shared_unique_actor_obstruction
#print axioms Madhyamaka.Ch24V29.role_transport_coverage
#print axioms Madhyamaka.Ch24V29.role_transport_distinct
#print axioms Madhyamaka.Ch24V29.split_distinct
#print axioms Madhyamaka.Ch24V29.merged_transport
#print axioms Madhyamaka.Ch24V29.merged_covers
#print axioms Madhyamaka.Ch24V29.merged_not_distinct
