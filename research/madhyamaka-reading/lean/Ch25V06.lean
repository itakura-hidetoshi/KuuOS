import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch25V06

def Included (a b : A → Prop) := ∀ x, a x → b x
def FamilyIncluded (F G : (A → Prop) → Prop) := ∀ r, F r → G r
def Holds (F : (A → Prop) → Prop) (w : A → Prop) := ∃ r, F r ∧ Included r w
def EmptySupport (r : A → Prop) := ∀ x, ¬ r x
def HasEmpty (F : (A → Prop) → Prop) := ∃ r, F r ∧ EmptySupport r
def Universal (F : (A → Prop) → Prop) := ∀ w, Holds F w
def Common (F : (A → Prop) → Prop) (x : A) := ∀ r, F r → r x
def Necessary (F : (A → Prop) → Prop) (x : A) := ∀ w, Holds F w → w x
def Drop (w d : A → Prop) := fun x => w x ∧ ¬ d x
def Hit (d r : A → Prop) := ∃ x, d x ∧ r x
def Cuts (F : (A → Prop) → Prop) (w d : A → Prop) :=
  ∀ r, F r → Included r w → Hit d r

theorem included_refl (a : A → Prop) : Included a a := fun _ h => h
theorem included_trans {a b c : A → Prop} (h : Included a b) (k : Included b c) :
    Included a c := fun x hx => k x (h x hx)

theorem holds_mono {F : (A → Prop) → Prop} {w v : A → Prop}
    (h : Holds F w) (i : Included w v) : Holds F v := by
  obtain ⟨r,hr,inc⟩ := h
  exact ⟨r,hr,included_trans inc i⟩

theorem family_mono {F G : (A → Prop) → Prop} (i : FamilyIncluded F G)
    {w : A → Prop} (h : Holds F w) : Holds G w := by
  obtain ⟨r,hr,inc⟩ := h
  exact ⟨r,i r hr,inc⟩

theorem member_holds {F : (A → Prop) → Prop} {r : A → Prop} (h : F r) : Holds F r :=
  ⟨r,h,included_refl r⟩

theorem empty_implies_universal {F : (A → Prop) → Prop} (h : HasEmpty F) : Universal F := by
  obtain ⟨r,hr,empty⟩ := h
  exact fun w => ⟨r,hr,fun x hx => (empty x hx).elim⟩

theorem universal_implies_empty {F : (A → Prop) → Prop} (h : Universal F) : HasEmpty F := by
  obtain ⟨r,hr,inc⟩ := h (fun _ => False)
  exact ⟨r,hr,inc⟩

theorem universal_iff_empty (F : (A → Prop) → Prop) : Universal F ↔ HasEmpty F :=
  ⟨universal_implies_empty,empty_implies_universal⟩

theorem common_necessary {F : (A → Prop) → Prop} {x : A} (h : Common F x) : Necessary F x := by
  intro w hw
  obtain ⟨r,hr,inc⟩ := hw
  exact inc x (h r hr)

theorem necessary_common {F : (A → Prop) → Prop} {x : A} (h : Necessary F x) : Common F x :=
  fun r hr => h r (member_holds hr)

theorem necessary_iff_common (F : (A → Prop) → Prop) (x : A) : Necessary F x ↔ Common F x :=
  ⟨necessary_common,common_necessary⟩

theorem no_necessity_from_empty {F : (A → Prop) → Prop} (h : HasEmpty F) (x : A) :
    ¬ Necessary F x := by
  intro n
  exact n (fun _ => False) (empty_implies_universal h _)

theorem hit_excludes_drop {r w d : A → Prop} (h : Hit d r) : ¬ Included r (Drop w d) := by
  intro inc
  obtain ⟨x,hd,hr⟩ := h
  exact (inc x hr).2 hd

theorem survives_iff {r w d : A → Prop} :
    Included r (Drop w d) ↔ Included r w ∧ ¬ Hit d r := by
  constructor
  · intro h
    exact ⟨fun x hx => (h x hx).1,fun hit => hit_excludes_drop hit h⟩
  · intro ⟨h,nh⟩ x hx
    exact ⟨h x hx,fun hd => nh ⟨x,hd,hx⟩⟩

theorem holds_after_drop_iff (F : (A → Prop) → Prop) (w d : A → Prop) :
    Holds F (Drop w d) ↔ ∃ r, F r ∧ Included r w ∧ ¬ Hit d r := by
  constructor
  · rintro ⟨r,hr,inc⟩
    exact ⟨r,hr,survives_iff.mp inc⟩
  · rintro ⟨r,hr,inc,nh⟩
    exact ⟨r,hr,survives_iff.mpr ⟨inc,nh⟩⟩

theorem cuts_no_holds {F : (A → Prop) → Prop} {w d : A → Prop} (h : Cuts F w d) :
    ¬ Holds F (Drop w d) := by
  intro hh
  obtain ⟨r,hr,inc,nh⟩ := (holds_after_drop_iff F w d).mp hh
  exact nh (h r hr inc)

theorem no_holds_cuts {F : (A → Prop) → Prop} {w d : A → Prop} (h : ¬ Holds F (Drop w d)) :
    Cuts F w d := by
  intro r hr inc
  exact Classical.byContradiction (fun nh => h ⟨r,hr,survives_iff.mpr ⟨inc,nh⟩⟩)

theorem cuts_iff (F : (A → Prop) → Prop) (w d : A → Prop) :
    ¬ Holds F (Drop w d) ↔ Cuts F w d :=
  ⟨no_holds_cuts,cuts_no_holds⟩

theorem cut_mono {F : (A → Prop) → Prop} {w d e : A → Prop} (h : Cuts F w d)
    (i : Included d e) : Cuts F w e := by
  intro r hr inc
  obtain ⟨x,hd,hx⟩ := h r hr inc
  exact ⟨x,i x hd,hx⟩

theorem drop_sequential {w d e : A → Prop} (x : A) :
    Drop (Drop w d) e x ↔ Drop w (fun x => d x ∨ e x) x := by
  constructor
  · intro h
    exact ⟨h.1.1,fun p => p.elim h.1.2 h.2⟩
  · intro h
    exact ⟨⟨h.1,fun hd => h.2 (Or.inl hd)⟩,fun he => h.2 (Or.inr he)⟩

theorem drop_no_creation {F : (A → Prop) → Prop} {w d : A → Prop}
    (h : Holds F (Drop w d)) : Holds F w :=
  holds_mono h (fun _ h => h.1)

theorem no_cut_of_empty {F : (A → Prop) → Prop} (h : HasEmpty F) (w d : A → Prop) :
    ¬ Cuts F w d := fun cut => cuts_no_holds cut (empty_implies_universal h _)

def LocallyNecessary (F : (A → Prop) → Prop) (w : A → Prop) (x : A) :=
  ∀ r, F r → Included r w → r x
def Single (x : A) : A → Prop := fun y => y = x

theorem local_cut_iff (F : (A → Prop) → Prop) (w : A → Prop) (x : A) :
    Cuts F w (Single x) ↔ LocallyNecessary F w x := by
  constructor
  · intro h r hr inc
    obtain ⟨y,eq,hy⟩ := h r hr inc
    exact eq ▸ hy
  · intro h r hr inc
    exact ⟨x,rfl,h r hr inc⟩

theorem local_necessity_iff (F : (A → Prop) → Prop) (w : A → Prop) (x : A) :
    ¬ Holds F (Drop w (Single x)) ↔ LocallyNecessary F w x :=
  (cuts_iff F w (Single x)).trans (local_cut_iff F w x)

theorem global_implies_local {F : (A → Prop) → Prop} {w : A → Prop} {x : A}
    (h : Necessary F x) : LocallyNecessary F w x :=
  fun r hr _ => necessary_common h r hr

def Either (r : Bool → Prop) := r = Single false ∨ r = Single true
def OnlyFalse (r : Bool → Prop) := r = Single false
def Both (r : Bool → Prop) := r = (fun _ => True)
def all : Bool → Prop := fun _ => True

theorem either_false : Holds Either (Single false) := member_holds (Or.inl rfl)
theorem either_true : Holds Either (Single true) := member_holds (Or.inr rfl)

theorem either_no_empty : ¬ HasEmpty Either := by
  rintro ⟨r,h,empty⟩
  rcases h with eq|eq
  · exact empty false (eq.symm ▸ rfl)
  · exact empty true (eq.symm ▸ rfl)

theorem either_not_universal : ¬ Universal Either :=
  fun h => either_no_empty (universal_implies_empty h)

theorem either_no_common (x : Bool) : ¬ Common Either x := by
  intro h
  cases x
  · have bad := h (Single true) (Or.inr rfl)
    change false = true at bad
    contradiction
  · have bad := h (Single false) (Or.inl rfl)
    change true = false at bad
    contradiction

theorem either_no_necessary (x : Bool) : ¬ Necessary Either x :=
  fun h => either_no_common x (necessary_common h)

theorem either_survives_remove_false : Holds Either (Drop all (Single false)) := by
  refine ⟨Single true,Or.inr rfl,?_⟩
  intro x hx
  change x = true at hx
  subst x
  exact ⟨trivial,by intro bad; contradiction⟩

theorem either_survives_remove_true : Holds Either (Drop all (Single true)) := by
  refine ⟨Single false,Or.inl rfl,?_⟩
  intro x hx
  change x = false at hx
  subst x
  exact ⟨trivial,by intro bad; contradiction⟩

theorem either_remove_all : ¬ Holds Either (Drop all all) := by
  intro h
  obtain ⟨r,hr,inc⟩ := h
  exact either_no_empty ⟨r,hr,fun x hx => (inc x hx).2 trivial⟩

theorem false_locally_necessary : LocallyNecessary Either (Single false) false := by
  intro r hr inc
  rcases hr with eq|eq
  · exact eq.symm ▸ rfl
  · have bad : true = false := inc true (eq.symm ▸ rfl)
    contradiction

theorem false_not_globally_necessary : ¬ Necessary Either false := either_no_necessary false

theorem both_necessary (x : Bool) : Necessary Both x := by
  apply common_necessary
  intro r hr
  rw [hr]
  trivial

theorem both_holds_all : Holds Both all := member_holds rfl

theorem both_not_at_false : ¬ Holds Both (Single false) := by
  intro h
  have bad := both_necessary true (Single false) h
  change true = false at bad
  contradiction

theorem same_initial : Holds Either all ∧ Holds Both all :=
  ⟨holds_mono either_false (fun _ _ => trivial),both_holds_all⟩

theorem both_dies_remove_false : ¬ Holds Both (Drop all (Single false)) := by
  intro h
  exact (both_necessary false _ h).2 rfl

theorem either_both_different_response :
    Holds Either (Drop all (Single false)) ∧ ¬ Holds Both (Drop all (Single false)) :=
  ⟨either_survives_remove_false,both_dies_remove_false⟩

-- Observed support family may be incomplete, although each reported rule is sound.
theorem only_subset_either : FamilyIncluded OnlyFalse Either := fun _ h => Or.inl h

theorem only_cut_false : Cuts OnlyFalse all (Single false) := by
  intro r hr _
  exact ⟨false,rfl,hr.symm ▸ rfl⟩

theorem only_report_misses_survivor :
    ¬ Holds OnlyFalse (Drop all (Single false)) ∧ Holds Either (Drop all (Single false)) :=
  ⟨cuts_no_holds only_cut_false,either_survives_remove_false⟩

def Bounds (lo hi w : A → Prop) := Included lo w ∧ Included w hi

theorem lower_certifies {F : (A → Prop) → Prop} {lo hi w : A → Prop}
    (b : Bounds lo hi w) (h : Holds F lo) : Holds F w := holds_mono h b.1

theorem upper_refutes {F : (A → Prop) → Prop} {lo hi w : A → Prop}
    (b : Bounds lo hi w) (h : ¬ Holds F hi) : ¬ Holds F w :=
  fun t => h (holds_mono t b.2)

theorem lower_upper_not_complete :
    Bounds (fun _ => False) all (Single false) ∧
    Bounds (fun _ => False) all (fun _ => False) ∧
    Holds Either (Single false) ∧ ¬ Holds Either (fun _ => False) := by
  refine ⟨⟨fun _ h => h.elim,fun _ _ => trivial⟩,
    ⟨fun _ h => h.elim,fun _ _ => trivial⟩,either_false,?_⟩
  intro h
  exact either_no_empty (by obtain ⟨r,hr,inc⟩ := h; exact ⟨r,hr,inc⟩)

-- A change to the rule family is not the independent withdrawal in Cuts.
def Auto (r : Bool → Prop) := r = (fun _ => False)

theorem auto_holds (w : Bool → Prop) : Holds Auto w := ⟨_,rfl,fun _ h => h.elim⟩

theorem changed_family_defeats_cut :
    Cuts OnlyFalse all (Single false) ∧ Holds Auto (Drop all (Single false)) :=
  ⟨only_cut_false,auto_holds _⟩

-- Coverage needs at least a contained sufficient support, not literal equality.
def Covers (F G : (A → Prop) → Prop) :=
  ∀ r, F r → ∃ q, G q ∧ Included q r

theorem cover_forward {F G : (A → Prop) → Prop} (h : Covers F G) :
    ∀ w, Holds F w → Holds G w := by
  intro w hw
  obtain ⟨r,hr,inc⟩ := hw
  obtain ⟨q,hq,sub⟩ := h r hr
  exact ⟨q,hq,included_trans sub inc⟩

theorem cover_backward {F G : (A → Prop) → Prop}
    (h : ∀ w, Holds F w → Holds G w) : Covers F G := by
  intro r hr
  exact h r (member_holds hr)

theorem cover_iff (F G : (A → Prop) → Prop) :
    Covers F G ↔ ∀ w, Holds F w → Holds G w :=
  ⟨cover_forward,cover_backward⟩

theorem two_way_coverage (F G : (A → Prop) → Prop) :
    (Covers F G ∧ Covers G F) ↔ ∀ w, Holds F w ↔ Holds G w := by
  constructor
  · intro h w
    exact ⟨cover_forward h.1 w,cover_forward h.2 w⟩
  · intro h
    exact ⟨cover_backward (fun w => (h w).mp),cover_backward (fun w => (h w).mpr)⟩

def Redundant (r : Bool → Prop) := Either r ∨ Both r

theorem redundancy_same (w : Bool → Prop) : Holds Redundant w ↔ Holds Either w := by
  constructor
  · rintro ⟨r,h,inc⟩
    rcases h with he|hb
    · exact ⟨r,he,inc⟩
    · exact ⟨Single false,Or.inl rfl,fun x _ => inc x (hb.symm ▸ trivial)⟩
  · exact family_mono (fun r h => Or.inl h)

theorem redundancy_distinct : Redundant all ∧ ¬ Either all := by
  refine ⟨Or.inr rfl,?_⟩
  intro h
  rcases h with e|e
  · have bad : Single false true := e ▸ (show all true from trivial)
    change true = false at bad
    contradiction
  · have bad : Single true false := e ▸ (show all false from trivial)
    change false = true at bad
    contradiction

theorem only_not_cover : ¬ Covers Either OnlyFalse := by
  intro h
  exact only_report_misses_survivor.1 (cover_forward h _ either_survives_remove_false)

end Madhyamaka.Ch25V06

#print axioms Madhyamaka.Ch25V06.included_refl
#print axioms Madhyamaka.Ch25V06.included_trans
#print axioms Madhyamaka.Ch25V06.holds_mono
#print axioms Madhyamaka.Ch25V06.family_mono
#print axioms Madhyamaka.Ch25V06.member_holds
#print axioms Madhyamaka.Ch25V06.empty_implies_universal
#print axioms Madhyamaka.Ch25V06.universal_implies_empty
#print axioms Madhyamaka.Ch25V06.universal_iff_empty
#print axioms Madhyamaka.Ch25V06.common_necessary
#print axioms Madhyamaka.Ch25V06.necessary_common
#print axioms Madhyamaka.Ch25V06.necessary_iff_common
#print axioms Madhyamaka.Ch25V06.no_necessity_from_empty
#print axioms Madhyamaka.Ch25V06.hit_excludes_drop
#print axioms Madhyamaka.Ch25V06.survives_iff
#print axioms Madhyamaka.Ch25V06.holds_after_drop_iff
#print axioms Madhyamaka.Ch25V06.cuts_no_holds
#print axioms Madhyamaka.Ch25V06.no_holds_cuts
#print axioms Madhyamaka.Ch25V06.cuts_iff
#print axioms Madhyamaka.Ch25V06.cut_mono
#print axioms Madhyamaka.Ch25V06.drop_sequential
#print axioms Madhyamaka.Ch25V06.drop_no_creation
#print axioms Madhyamaka.Ch25V06.no_cut_of_empty
#print axioms Madhyamaka.Ch25V06.local_cut_iff
#print axioms Madhyamaka.Ch25V06.local_necessity_iff
#print axioms Madhyamaka.Ch25V06.global_implies_local
#print axioms Madhyamaka.Ch25V06.either_false
#print axioms Madhyamaka.Ch25V06.either_true
#print axioms Madhyamaka.Ch25V06.either_no_empty
#print axioms Madhyamaka.Ch25V06.either_not_universal
#print axioms Madhyamaka.Ch25V06.either_no_common
#print axioms Madhyamaka.Ch25V06.either_no_necessary
#print axioms Madhyamaka.Ch25V06.either_survives_remove_false
#print axioms Madhyamaka.Ch25V06.either_survives_remove_true
#print axioms Madhyamaka.Ch25V06.either_remove_all
#print axioms Madhyamaka.Ch25V06.false_locally_necessary
#print axioms Madhyamaka.Ch25V06.false_not_globally_necessary
#print axioms Madhyamaka.Ch25V06.both_necessary
#print axioms Madhyamaka.Ch25V06.both_holds_all
#print axioms Madhyamaka.Ch25V06.both_not_at_false
#print axioms Madhyamaka.Ch25V06.same_initial
#print axioms Madhyamaka.Ch25V06.both_dies_remove_false
#print axioms Madhyamaka.Ch25V06.either_both_different_response
#print axioms Madhyamaka.Ch25V06.only_subset_either
#print axioms Madhyamaka.Ch25V06.only_cut_false
#print axioms Madhyamaka.Ch25V06.only_report_misses_survivor
#print axioms Madhyamaka.Ch25V06.lower_certifies
#print axioms Madhyamaka.Ch25V06.upper_refutes
#print axioms Madhyamaka.Ch25V06.lower_upper_not_complete
#print axioms Madhyamaka.Ch25V06.auto_holds
#print axioms Madhyamaka.Ch25V06.changed_family_defeats_cut
#print axioms Madhyamaka.Ch25V06.cover_forward
#print axioms Madhyamaka.Ch25V06.cover_backward
#print axioms Madhyamaka.Ch25V06.cover_iff
#print axioms Madhyamaka.Ch25V06.two_way_coverage
#print axioms Madhyamaka.Ch25V06.redundancy_same
#print axioms Madhyamaka.Ch25V06.redundancy_distinct
#print axioms Madhyamaka.Ch25V06.only_not_cover
