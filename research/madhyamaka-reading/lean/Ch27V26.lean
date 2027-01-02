import Lean
namespace Madhyamaka.Ch27V26
#eval Lean.versionString

def Lost {C : Type} (old new : C → Prop) (c : C) : Prop := old c ∧ ¬ new c
def Retained {C : Type} (old new : C → Prop) (c : C) : Prop := old c ∧ new c
def Gained {C : Type} (old new : C → Prop) (c : C) : Prop := ¬ old c ∧ new c
def Mixed {C : Type} (old new : C → Prop) : Prop :=
  (∃ c, Lost old new c) ∧ (∃ c, Retained old new c)
def Share {C : Type} (A B : C → Prop) : Prop := ∃ c, A c ∧ B c
def Three {C : Type} (A B D : C → Prop) : Prop := ∃ c, A c ∧ B c ∧ D c

theorem lost_old {C : Type} {p q : C → Prop} {c : C} (h : Lost p q c) : p c := h.1
theorem retained_old {C : Type} {p q : C → Prop} {c : C} (h : Retained p q c) : p c := h.1
theorem retained_new {C : Type} {p q : C → Prop} {c : C} (h : Retained p q c) : q c := h.2
theorem gained_new {C : Type} {p q : C → Prop} {c : C} (h : Gained p q c) : q c := h.2
theorem lost_retained_disjoint {C : Type} (p q : C → Prop) (c : C) :
    ¬ (Lost p q c ∧ Retained p q c) := by
  rintro ⟨l,r⟩; exact l.2 r.2
theorem lost_gained_disjoint {C : Type} (p q : C → Prop) (c : C) :
    ¬ (Lost p q c ∧ Gained p q c) := by
  rintro ⟨l,g⟩; exact g.1 l.1
theorem old_partition {C : Type} (p q : C → Prop) (c : C) :
    p c ↔ Lost p q c ∨ Retained p q c := by
  constructor
  · intro h
    classical
    by_cases k : q c
    · exact Or.inr ⟨h,k⟩
    · exact Or.inl ⟨h,k⟩
  · rintro (l | r)
    · exact l.1
    · exact r.1
theorem new_partition {C : Type} (p q : C → Prop) (c : C) :
    q c ↔ Gained p q c ∨ Retained p q c := by
  constructor
  · intro h
    classical
    by_cases k : p c
    · exact Or.inr ⟨k,h⟩
    · exact Or.inl ⟨k,h⟩
  · rintro (g | r)
    · exact g.2
    · exact r.2
theorem mixed_witness_distinct {C : Type} {p q : C → Prop} (h : Mixed p q) :
    ∃ a b, Lost p q a ∧ Retained p q b ∧ a ≠ b := by
  obtain ⟨⟨a,l⟩,⟨b,r⟩⟩ := h
  refine ⟨a,b,l,r,?_⟩
  intro e
  subst b
  exact l.2 r.2
theorem subsingleton_no_mixed {C : Type} [Subsingleton C] (p q : C → Prop) :
    ¬ Mixed p q := by
  intro h
  obtain ⟨a,b,_,_,ne⟩ := mixed_witness_distinct h
  exact ne (Subsingleton.elim a b)
theorem empty_old_no_mixed {C : Type} (q : C → Prop) :
    ¬ Mixed (fun _ => False) q := by
  rintro ⟨⟨_,l⟩,_⟩
  exact l.1
theorem empty_new_no_mixed {C : Type} (p : C → Prop) :
    ¬ Mixed p (fun _ => False) := by
  rintro ⟨_,⟨_,r⟩⟩
  exact r.2
theorem unchanged_no_loss {C : Type} (p : C → Prop) :
    ¬ ∃ c, Lost p p c := by
  rintro ⟨_,l⟩; exact l.2 l.1
theorem unchanged_no_mixed {C : Type} (p : C → Prop) :
    ¬ Mixed p p := fun h => unchanged_no_loss p h.1
theorem composite_mixed :
    Mixed (fun _ : Bool => True) (fun c => c = true) := by
  exact ⟨⟨false,True.intro,by decide⟩,⟨true,True.intro,rfl⟩⟩
theorem share_iff_retained {C : Type} (p q : C → Prop) :
    Share p q ↔ ∃ c, Retained p q c := Iff.rfl
theorem share_symm {C : Type} {p q : C → Prop} (h : Share p q) : Share q p := by
  obtain ⟨a,p,q⟩ := h; exact ⟨a,q,p⟩
theorem fixed_witness_transfer {C : Type} {p q r : C → Prop} {c : C}
    (h : Retained p q c) (k : Retained q r c) : Retained p r c := ⟨h.1,k.2⟩
theorem local_share_not_transitive :
    ∃ p q r : Bool → Prop, Share p q ∧ Share q r ∧ ¬ Share p r := by
  refine ⟨fun b => b = false,fun _ => True,fun b => b = true,?_,?_,?_⟩
  · exact ⟨false,rfl,True.intro⟩
  · exact ⟨true,True.intro,rfl⟩
  · rintro ⟨b,h,k⟩
    exact Bool.noConfusion (h.symm.trans k)
theorem joint_implies_pairwise {C : Type} {p q r : C → Prop} (h : Three p q r) :
    Share p q ∧ Share p r ∧ Share q r := by
  obtain ⟨a,hp,hq,hr⟩ := h
  exact ⟨⟨a,hp,hq⟩,⟨a,hp,hr⟩,⟨a,hq,hr⟩⟩
theorem pairwise_not_joint :
    ∃ p q r : Fin 3 → Prop, Share p q ∧ Share p r ∧ Share q r ∧ ¬ Three p q r := by
  refine ⟨fun x => x ≠ 2,fun x => x ≠ 0,fun x => x ≠ 1,?_,?_,?_,?_⟩
  · exact ⟨1,by decide,by decide⟩
  · exact ⟨0,by decide,by decide⟩
  · exact ⟨2,by decide,by decide⟩
  · rintro ⟨x,a,b,c⟩
    have k : x.val < 3 := x.isLt
    have h : x.val = 0 ∨ x.val = 1 ∨ x.val = 2 := by omega
    rcases h with h | h | h
    · exact b (Fin.ext h)
    · exact c (Fin.ext h)
    · exact a (Fin.ext h)

def Via {A B : Type} (R : A → B → Prop) (p : A → Prop) (q : B → Prop) (a : A) : Prop :=
  p a ∧ ∃ b, q b ∧ R a b
def LostVia {A B : Type} (R : A → B → Prop) (p : A → Prop) (q : B → Prop) (a : A) : Prop :=
  p a ∧ ¬ ∃ b, q b ∧ R a b
theorem via_lost_disjoint {A B : Type} (R : A → B → Prop) (p : A → Prop) (q : B → Prop) (a : A) :
    ¬ (Via R p q a ∧ LostVia R p q a) := by
  rintro ⟨v,l⟩
  exact l.2 v.2
theorem via_old_partition {A B : Type} (R : A → B → Prop) (p : A → Prop) (q : B → Prop) (a : A) :
    p a ↔ Via R p q a ∨ LostVia R p q a := by
  constructor
  · intro h
    classical
    by_cases e : ∃ b, q b ∧ R a b
    · exact Or.inl ⟨h,e⟩
    · exact Or.inr ⟨h,e⟩
  · rintro (v | l)
    · exact v.1
    · exact l.1
theorem via_eq_retained {C : Type} (p q : C → Prop) (a : C) :
    Via Eq p q a ↔ Retained p q a := by
  constructor
  · rintro ⟨h,⟨b,k,e⟩⟩
    subst b; exact ⟨h,k⟩
  · rintro ⟨h,k⟩
    exact ⟨h,a,k,rfl⟩
theorem via_empty_no_retention {A B : Type} (p : A → Prop) (q : B → Prop) (a : A) :
    ¬ Via (fun _ _ => False) p q a := by
  rintro ⟨_,_,_,f⟩; exact f
theorem via_composition {A B D : Type} (R : A → B → Prop) (S : B → D → Prop)
    (p : A → Prop) (q : B → Prop) (r : D → Prop) (a : A)
    (h : Via R p q a) (step : ∀ b, q b → R a b → Via S q r b) :
    Via (fun a d => ∃ b, R a b ∧ S b d) p r a := by
  obtain ⟨pa,b,qb,ab⟩ := h
  obtain ⟨_,d,rd,bd⟩ := step b qb ab
  exact ⟨pa,d,rd,b,ab,bd⟩
theorem same_labels_not_correspondence :
    (fun _ : Bool => (0 : Nat)) false = (fun _ : Bool => (0 : Nat)) true ∧
    ¬ Via (fun a b : Bool => a = b) (fun b => b = false) (fun b => b = true) false := by
  refine ⟨rfl,?_⟩
  rintro ⟨_,b,h,e⟩
  exact Bool.noConfusion (e.trans h)
theorem distinct_olds_can_share_new :
    Via (fun _ _ : Bool => True) (fun _ => True) (fun b => b = false) false ∧
    Via (fun _ _ : Bool => True) (fun _ => True) (fun b => b = false) true := by
  exact ⟨⟨True.intro,false,rfl,True.intro⟩,⟨True.intro,false,rfl,True.intro⟩⟩

structure Carrier where
  label : Bool
  a : Bool
  b : Bool
  deriving DecidableEq
def live (x : Carrier) (c : Bool) : Prop := (if c then x.b else x.a) = true
def serial (x : Carrier) : Bool := x.a && x.b
def parallel (x : Carrier) : Bool := x.a || x.b
def full : Carrier := ⟨false,true,true⟩
def leftOnly : Carrier := ⟨false,true,false⟩
def rightOnly : Carrier := ⟨false,false,true⟩
def blank : Carrier := ⟨false,false,false⟩

theorem full_to_left_mixed : Mixed (live full) (live leftOnly) := by
  refine ⟨⟨true,?_⟩,⟨false,?_⟩⟩ <;> simp [Lost,Retained,live,full,leftOnly]
theorem unchanged_label_lost_serial :
    full.label = leftOnly.label ∧ serial full = true ∧ serial leftOnly = false := by decide
theorem retained_part_preserves_parallel :
    Mixed (live full) (live leftOnly) ∧ parallel full = true ∧ parallel leftOnly = true :=
  ⟨full_to_left_mixed,rfl,rfl⟩
theorem functionality_not_identity :
    parallel leftOnly = parallel rightOnly ∧ leftOnly ≠ rightOnly := by decide
theorem disjoint_support_same_parallel :
    (¬ Share (live leftOnly) (live rightOnly)) ∧ parallel leftOnly = parallel rightOnly := by
  refine ⟨?_,rfl⟩
  rintro ⟨c,p,q⟩
  cases c <;> simp [live,leftOnly,rightOnly] at p q
theorem all_old_lost_but_parallel :
    (∀ c, live leftOnly c → Lost (live leftOnly) (live rightOnly) c) ∧
      parallel leftOnly = true ∧ parallel rightOnly = true := by
  refine ⟨?_,rfl,rfl⟩
  intro c h
  refine ⟨h,?_⟩
  cases c <;> simp [live,leftOnly,rightOnly] at h ⊢
theorem new_support_not_retain :
    Gained (live leftOnly) (live rightOnly) true ∧
      Lost (live leftOnly) (live rightOnly) false := by
  simp [Gained,Lost,live,leftOnly,rightOnly]
theorem no_function_decoder :
    ¬ ∃ d : Bool → Carrier, ∀ x : Carrier, d (parallel x) = x := by
  rintro ⟨d,h⟩
  exact functionality_not_identity.2 ((h leftOnly).symm.trans (h rightOnly))
theorem label_function_not_decoder :
    ¬ ∃ d : Bool × Bool → Carrier, ∀ x : Carrier, d (x.label,parallel x) = x := by
  rintro ⟨d,h⟩
  exact functionality_not_identity.2 ((h leftOnly).symm.trans (h rightOnly))
theorem serial_true_requires_both (x : Carrier) :
    serial x = true ↔ x.a = true ∧ x.b = true := by
  cases x with
  | mk k a b => cases a <;> cases b <;> simp [serial]
theorem parallel_true_requires_some (x : Carrier) :
    parallel x = true ↔ x.a = true ∨ x.b = true := by
  cases x with
  | mk k a b => cases a <;> cases b <;> simp [parallel]
theorem no_support_no_parallel (x : Carrier) (h : ∀ c, ¬ live x c) :
    parallel x = false := by
  cases x with
  | mk k a b =>
    have ha := h false
    have hb := h true
    cases a <;> cases b <;> simp [live,parallel] at ha hb ⊢
theorem preserving_both_supports_preserves_serial {x y : Carrier}
    (h : x.a = y.a) (k : x.b = y.b) : serial x = serial y := by simp [serial,h,k]
theorem preserving_both_supports_preserves_parallel {x y : Carrier}
    (h : x.a = y.a) (k : x.b = y.b) : parallel x = parallel y := by simp [parallel,h,k]

def Read (x : Carrier) : Bool × Bool := (x.a,x.b)
theorem full_support_read_recovers_support {x y : Carrier} (h : Read x = Read y) :
    x.a = y.a ∧ x.b = y.b :=
  ⟨congrArg Prod.fst h,congrArg Prod.snd h⟩
theorem key_and_support_read_recovers_carrier {x y : Carrier} (k : x.label = y.label) (h : Read x = Read y) :
    x = y := by
  obtain ⟨a,b⟩ := full_support_read_recovers_support h
  cases x
  cases y
  simp_all
theorem missing_not_observed_absent : (none : Option Bool) ≠ some false := by decide


theorem single_old_no_mixed {C : Type} (p q : C → Prop)
    (h : ∀ a b, p a → p b → a = b) : ¬ Mixed p q := by
  intro m
  obtain ⟨a,b,l,r,ne⟩ := mixed_witness_distinct m
  exact ne (h a b l.1 r.1)
theorem mixed_not_symmetric :
    Mixed (fun _ : Bool => True) (fun c => c = true) ∧
      ¬ Mixed (fun c : Bool => c = true) (fun _ => True) := by
  refine ⟨composite_mixed,?_⟩
  rintro ⟨⟨_,l⟩,_⟩
  exact l.2 True.intro
theorem gain_reverse_loss {C : Type} (p q : C → Prop) (c : C) :
    Gained p q c ↔ Lost q p c := by
  exact ⟨fun h => ⟨h.2,h.1⟩,fun h => ⟨h.2,h.1⟩⟩
def safeHandover : Nat → Carrier
  | 0 => leftOnly
  | 1 => full
  | _ => rightOnly
def brokenHandover : Nat → Carrier
  | 0 => leftOnly
  | 1 => blank
  | _ => rightOnly
theorem handovers_same_endpoints :
    safeHandover 0 = brokenHandover 0 ∧ safeHandover 2 = brokenHandover 2 := ⟨rfl,rfl⟩
theorem safe_handover_parallel : ∀ n, parallel (safeHandover n) = true := by
  intro n
  cases n with
  | zero => rfl
  | succ n => cases n <;> rfl
theorem broken_handover_gap : parallel (brokenHandover 1) = false := rfl
theorem endpoint_preservation_not_continuity :
    (parallel (safeHandover 0),parallel (safeHandover 2)) =
      (parallel (brokenHandover 0),parallel (brokenHandover 2)) ∧
      (∀ n, parallel (safeHandover n) = true) ∧
      ¬ (∀ n, parallel (brokenHandover n) = true) := by
  refine ⟨rfl,safe_handover_parallel,?_⟩
  intro h
  exact Bool.noConfusion (broken_handover_gap.symm.trans (h 1))
end Madhyamaka.Ch27V26

#print axioms Madhyamaka.Ch27V26.lost_old
#print axioms Madhyamaka.Ch27V26.retained_old
#print axioms Madhyamaka.Ch27V26.retained_new
#print axioms Madhyamaka.Ch27V26.gained_new
#print axioms Madhyamaka.Ch27V26.lost_retained_disjoint
#print axioms Madhyamaka.Ch27V26.lost_gained_disjoint
#print axioms Madhyamaka.Ch27V26.old_partition
#print axioms Madhyamaka.Ch27V26.new_partition
#print axioms Madhyamaka.Ch27V26.mixed_witness_distinct
#print axioms Madhyamaka.Ch27V26.subsingleton_no_mixed
#print axioms Madhyamaka.Ch27V26.empty_old_no_mixed
#print axioms Madhyamaka.Ch27V26.empty_new_no_mixed
#print axioms Madhyamaka.Ch27V26.unchanged_no_loss
#print axioms Madhyamaka.Ch27V26.unchanged_no_mixed
#print axioms Madhyamaka.Ch27V26.composite_mixed
#print axioms Madhyamaka.Ch27V26.share_iff_retained
#print axioms Madhyamaka.Ch27V26.share_symm
#print axioms Madhyamaka.Ch27V26.fixed_witness_transfer
#print axioms Madhyamaka.Ch27V26.local_share_not_transitive
#print axioms Madhyamaka.Ch27V26.joint_implies_pairwise
#print axioms Madhyamaka.Ch27V26.pairwise_not_joint
#print axioms Madhyamaka.Ch27V26.via_lost_disjoint
#print axioms Madhyamaka.Ch27V26.via_old_partition
#print axioms Madhyamaka.Ch27V26.via_eq_retained
#print axioms Madhyamaka.Ch27V26.via_empty_no_retention
#print axioms Madhyamaka.Ch27V26.via_composition
#print axioms Madhyamaka.Ch27V26.same_labels_not_correspondence
#print axioms Madhyamaka.Ch27V26.distinct_olds_can_share_new
#print axioms Madhyamaka.Ch27V26.full_to_left_mixed
#print axioms Madhyamaka.Ch27V26.unchanged_label_lost_serial
#print axioms Madhyamaka.Ch27V26.retained_part_preserves_parallel
#print axioms Madhyamaka.Ch27V26.functionality_not_identity
#print axioms Madhyamaka.Ch27V26.disjoint_support_same_parallel
#print axioms Madhyamaka.Ch27V26.all_old_lost_but_parallel
#print axioms Madhyamaka.Ch27V26.new_support_not_retain
#print axioms Madhyamaka.Ch27V26.no_function_decoder
#print axioms Madhyamaka.Ch27V26.label_function_not_decoder
#print axioms Madhyamaka.Ch27V26.serial_true_requires_both
#print axioms Madhyamaka.Ch27V26.parallel_true_requires_some
#print axioms Madhyamaka.Ch27V26.no_support_no_parallel
#print axioms Madhyamaka.Ch27V26.preserving_both_supports_preserves_serial
#print axioms Madhyamaka.Ch27V26.preserving_both_supports_preserves_parallel
#print axioms Madhyamaka.Ch27V26.full_support_read_recovers_support
#print axioms Madhyamaka.Ch27V26.key_and_support_read_recovers_carrier
#print axioms Madhyamaka.Ch27V26.missing_not_observed_absent
#print axioms Madhyamaka.Ch27V26.single_old_no_mixed
#print axioms Madhyamaka.Ch27V26.mixed_not_symmetric
#print axioms Madhyamaka.Ch27V26.gain_reverse_loss
#print axioms Madhyamaka.Ch27V26.handovers_same_endpoints
#print axioms Madhyamaka.Ch27V26.safe_handover_parallel
#print axioms Madhyamaka.Ch27V26.broken_handover_gap
#print axioms Madhyamaka.Ch27V26.endpoint_preservation_not_continuity
