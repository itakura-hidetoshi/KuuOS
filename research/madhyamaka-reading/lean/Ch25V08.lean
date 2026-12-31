import Lean
namespace Madhyamaka.Ch25V08
#eval Lean.versionString

variable {O : Type}
def RefExists (R : O → Prop) : Prop := ∃ x, R x
def Has (R P : O → Prop) : Prop := ∃ x, R x ∧ P x
def AllNeg (R P : O → Prop) : Prop := ∀ x, R x → ¬P x
def AllPos (R P : O → Prop) : Prop := ∀ x, R x → P x
def NegAttr (R P : O → Prop) : Prop := RefExists R ∧ AllNeg R P
def PosAttr (R P : O → Prop) : Prop := RefExists R ∧ AllPos R P
def NoRef (R : O → Prop) : Prop := ¬RefExists R
def Mixed (R P : O → Prop) : Prop := Has R P ∧ Has R (fun x => ¬P x)

theorem has_ref {R P : O → Prop} (h : Has R P) : RefExists R := by
  obtain ⟨x,r,_⟩ := h
  exact ⟨x,r⟩
theorem no_has_iff {R P : O → Prop} : ¬Has R P ↔ AllNeg R P :=
  ⟨fun h x r p => h ⟨x,r,p⟩,fun h ⟨x,r,p⟩ => h x r p⟩
theorem negative_iff {R P : O → Prop} : NegAttr R P ↔ RefExists R ∧ ¬Has R P :=
  ⟨fun ⟨r,n⟩ => ⟨r,no_has_iff.mpr n⟩,fun ⟨r,n⟩ => ⟨r,no_has_iff.mp n⟩⟩
theorem negative_no_has {R P : O → Prop} (h : NegAttr R P) : ¬Has R P :=
  no_has_iff.mpr h.2
theorem no_ref_no_has {R P : O → Prop} (h : NoRef R) : ¬Has R P :=
  fun p => h (has_ref p)
theorem no_ref_allneg {R P : O → Prop} (h : NoRef R) : AllNeg R P :=
  no_has_iff.mp (no_ref_no_has h)
theorem no_ref_allpos {R P : O → Prop} (h : NoRef R) : AllPos R P :=
  fun x r => False.elim (h ⟨x,r⟩)
theorem no_ref_not_negative {R P : O → Prop} (h : NoRef R) : ¬NegAttr R P :=
  fun n => h n.1
theorem no_ref_not_positive {R P : O → Prop} (h : NoRef R) : ¬PosAttr R P :=
  fun n => h n.1
theorem positive_has {R P : O → Prop} (h : PosAttr R P) : Has R P := by
  obtain ⟨⟨x,r⟩,p⟩ := h
  exact ⟨x,r,p x r⟩
theorem negative_has_counterexample {R P : O → Prop} (h : NegAttr R P) :
    Has R (fun x => ¬P x) := by
  obtain ⟨⟨x,r⟩,n⟩ := h
  exact ⟨x,r,n x r⟩
theorem positive_negative_exclusive {R P : O → Prop} (p : PosAttr R P) (n : NegAttr R P) : False :=
  negative_no_has n (positive_has p)
theorem mixed_ref {R P : O → Prop} (m : Mixed R P) : RefExists R := has_ref m.1
theorem mixed_not_negative {R P : O → Prop} (m : Mixed R P) : ¬NegAttr R P :=
  fun n => negative_no_has n m.1
theorem mixed_not_positive {R P : O → Prop} (m : Mixed R P) : ¬PosAttr R P := by
  intro p
  obtain ⟨x,r,n⟩ := m.2
  exact n (p.2 x r)
theorem negative_sound {R P : O → Prop} {x : O} (r : R x) (n : NegAttr R P) : ¬P x := n.2 x r
theorem positive_sound {R P : O → Prop} {x : O} (r : R x) (n : PosAttr R P) : P x := n.2 x r
theorem nonempty_neg_from_not_has {R P : O → Prop} (r : RefExists R) (n : ¬Has R P) :
    NegAttr R P := ⟨r,no_has_iff.mp n⟩
theorem no_has_cases {R P : O → Prop} (n : ¬Has R P) : NoRef R ∨ NegAttr R P := by
  classical
  by_cases r : RefExists R
  · exact Or.inr (nonempty_neg_from_not_has r n)
  · exact Or.inl r
theorem cases_no_has {R P : O → Prop} (n : NoRef R ∨ NegAttr R P) : ¬Has R P :=
  n.elim no_ref_no_has negative_no_has
theorem no_has_disjunction {R P : O → Prop} : ¬Has R P ↔ NoRef R ∨ NegAttr R P :=
  ⟨no_has_cases,cases_no_has⟩

def Included (R S : O → Prop) : Prop := ∀ x, R x → S x
theorem has_mono {R S P : O → Prop} (i : Included R S) (h : Has R P) : Has S P := by
  obtain ⟨x,r,p⟩ := h
  exact ⟨x,i x r,p⟩
theorem ref_mono {R S : O → Prop} (i : Included R S) (h : RefExists R) : RefExists S := by
  obtain ⟨x,r⟩ := h
  exact ⟨x,i x r⟩
theorem allneg_anti {R S P : O → Prop} (i : Included R S) (n : AllNeg S P) :
    AllNeg R P := fun x r => n x (i x r)
theorem noref_anti {R S : O → Prop} (i : Included R S) (n : NoRef S) : NoRef R :=
  fun h => n (ref_mono i h)
theorem refine_negative {R S P : O → Prop} (i : Included R S) (r : RefExists R)
    (n : NegAttr S P) : NegAttr R P := ⟨r,allneg_anti i n.2⟩
theorem bounded_negative {L R U P : O → Prop} (l : Included L R) (u : Included R U)
    (e : RefExists L) (n : AllNeg U P) : NegAttr R P :=
  ⟨ref_mono l e,allneg_anti u n⟩
theorem bounded_noref {R U : O → Prop} (u : Included R U) (n : NoRef U) : NoRef R :=
  noref_anti u n
theorem bounded_not_noref {L R : O → Prop} (l : Included L R) (e : RefExists L) : ¬NoRef R :=
  fun n => n (ref_mono l e)
theorem bounded_has {L R P : O → Prop} (l : Included L R) (h : Has L P) : Has R P :=
  has_mono l h

def red (x : Bool) : Prop := x = true
def onlyBlue (x : Bool) : Prop := x = false
def noneRef (_ : Bool) : Prop := False
def allRef (_ : Bool) : Prop := True
theorem blue_ref : RefExists onlyBlue := ⟨false,rfl⟩
theorem blue_neg_red : NegAttr onlyBlue red := by
  refine ⟨blue_ref,?_⟩
  intro x b p
  have e : false = true := b.symm.trans p
  contradiction
theorem empty_noref : NoRef noneRef := fun ⟨_,h⟩ => h
theorem empty_no_red : ¬Has noneRef red := no_ref_no_has empty_noref
theorem blue_no_red : ¬Has onlyBlue red := negative_no_has blue_neg_red
theorem empty_not_neg_red : ¬NegAttr noneRef red := no_ref_not_negative empty_noref
theorem both_mixed : Mixed allRef red := by
  refine ⟨⟨true,True.intro,rfl⟩,⟨false,True.intro,?_⟩⟩
  intro p
  change false = true at p
  contradiction
theorem blue_in_all : Included onlyBlue allRef := fun _ _ => True.intro
theorem empty_in_blue : Included noneRef onlyBlue := fun _ h => False.elim h
theorem all_not_negative : ¬NegAttr allRef red := mixed_not_negative both_mixed
theorem negative_subset_not_enough : ∃ R S : Bool → Prop,
    Included R S ∧ NegAttr R red ∧ ¬NegAttr S red :=
  ⟨onlyBlue,allRef,blue_in_all,blue_neg_red,all_not_negative⟩
theorem no_ref_lower_not_enough : ∃ R S : Bool → Prop,
    Included R S ∧ NoRef R ∧ RefExists S :=
  ⟨noneRef,onlyBlue,empty_in_blue,empty_noref,blue_ref⟩
theorem same_negative_sentence_distinct_reference :
    (¬Has noneRef red ∧ ¬Has onlyBlue red) ∧
      (NoRef noneRef ∧ NegAttr onlyBlue red) :=
  ⟨⟨empty_no_red,blue_no_red⟩,⟨empty_noref,blue_neg_red⟩⟩

-- Fixed name token, reference relation changes by context.
def NameWorld (w : Bool) (x : Bool) : Prop := w = true ∧ x = false
theorem name_false_noref : NoRef (NameWorld false) := by
  rintro ⟨x,h,_⟩
  contradiction
theorem name_true_negative : NegAttr (NameWorld true) red := by
  refine ⟨⟨false,rfl,rfl⟩,?_⟩
  intro x h p
  exact blue_neg_red.2 x h.2 p
theorem name_only_no_classifier :
    ¬∃ p : Prop, ∀ w : Bool, p ↔ NegAttr (NameWorld w) red := by
  rintro ⟨p,h⟩
  exact no_ref_not_negative name_false_noref ((h false).mp ((h true).mpr name_true_negative))

-- Two mutually supporting labels with separately evidenced roots.
inductive Label where
  | a | b
  deriving DecidableEq
inductive Ground (root : Label → Prop) (ab ba : Prop) : Label → Prop where
  | base (x : Label) : root x → Ground root ab ba x
  | forward : ab → Ground root ab ba .a → Ground root ab ba .b
  | backward : ba → Ground root ab ba .b → Ground root ab ba .a

theorem ground_root_exists {r : Label → Prop} {ab ba : Prop} {x : Label}
    (g : Ground r ab ba x) : ∃ y, r y := by
  induction g with
  | base x h => exact ⟨x,h⟩
  | forward _ _ ih => exact ih
  | backward _ _ ih => exact ih
theorem no_roots_no_ground {ab ba : Prop} (x : Label) :
    ¬Ground (fun _ => False) ab ba x := by
  intro g
  obtain ⟨_,h⟩ := ground_root_exists g
  exact h
theorem mutual_no_roots : ¬Ground (fun _ => False) True True .a ∧
    ¬Ground (fun _ => False) True True .b :=
  ⟨no_roots_no_ground _,no_roots_no_ground _⟩
theorem root_a_both {r : Label → Prop} {ab ba : Prop} (h : r .a) (p : ab) :
    Ground r ab ba .a ∧ Ground r ab ba .b :=
  ⟨.base _ h,.forward p (.base _ h)⟩
theorem root_b_both {r : Label → Prop} {ab ba : Prop} (h : r .b) (p : ba) :
    Ground r ab ba .a ∧ Ground r ab ba .b :=
  ⟨.backward p (.base _ h),.base _ h⟩
theorem mutual_ground_iff_root {r : Label → Prop} (x : Label) :
    Ground r True True x ↔ ∃ y, r y := by
  refine ⟨ground_root_exists,?_⟩
  rintro ⟨y,h⟩
  cases y <;> cases x
  · exact (root_a_both (ba := True) h True.intro).1
  · exact (root_a_both (ba := True) h True.intro).2
  · exact (root_b_both (ab := True) h True.intro).1
  · exact (root_b_both (ab := True) h True.intro).2
theorem mutual_equivalence {r : Label → Prop} :
    Ground r True True .a ↔ Ground r True True .b :=
  ⟨fun h => .forward True.intro h,fun h => .backward True.intro h⟩

def Closed (r v : Label → Prop) (ab ba : Prop) : Prop :=
  (∀ x, r x → v x) ∧ (ab → v .a → v .b) ∧ (ba → v .b → v .a)
theorem ground_sound {r v : Label → Prop} {ab ba : Prop} {x : Label}
    (c : Closed r v ab ba) (g : Ground r ab ba x) : v x := by
  induction g with
  | base x h => exact c.1 x h
  | forward h _ ih => exact c.2.1 h ih
  | backward h _ ih => exact c.2.2 h ih
theorem ground_closed {r : Label → Prop} {ab ba : Prop} :
    Closed r (Ground r ab ba) ab ba :=
  ⟨fun x h => .base x h,fun h g => .forward h g,fun h g => .backward h g⟩
theorem all_closed_iff_ground {r : Label → Prop} {ab ba : Prop} {x : Label} :
    (∀ v, Closed r v ab ba → v x) ↔ Ground r ab ba x :=
  ⟨fun h => h _ ground_closed,fun g _ c => ground_sound c g⟩
theorem all_true_closed : Closed (fun _ => False) (fun _ => True) True True :=
  ⟨fun _ _ => True.intro,fun _ _ => True.intro,fun _ _ => True.intro⟩
theorem all_false_closed : Closed (fun _ => False) (fun _ => False) True True :=
  ⟨fun _ h => h,fun _ h => h,fun _ h => h⟩
theorem closed_not_ground : ∃ v : Label → Prop,
    Closed (fun _ => False) v True True ∧ v .a ∧ ¬Ground (fun _ => False) True True .a :=
  ⟨fun _ => True,all_true_closed,True.intro,no_roots_no_ground _⟩

-- Possible worlds contain the actual optional referent, not necessarily a referent in every world.
def WorldNeg (w : Option Bool) : Prop := ∃ x : Bool, w = some x ∧ ¬red x
def UniformNeg (C : Option Bool → Prop) : Prop :=
  (∃ w, C w) ∧ ∀ w, C w → WorldNeg w
def UniformNoRef (C : Option Bool → Prop) : Prop :=
  (∃ w, C w) ∧ ∀ w, C w → w = none
theorem world_neg_ref {w : Option Bool} (h : WorldNeg w) : ∃ x, w = some x := by
  obtain ⟨x,e,_⟩ := h
  exact ⟨x,e⟩
theorem no_world_neg_none : ¬WorldNeg none := by
  rintro ⟨x,e,_⟩
  contradiction
theorem world_blue_neg : WorldNeg (some false) := ⟨false,rfl,by intro p; change false = true at p; contradiction⟩
theorem world_red_not_neg : ¬WorldNeg (some true) := by
  rintro ⟨x,e,n⟩
  exact n (Option.some.inj e).symm
theorem uniform_neg_sound {C : Option Bool → Prop} {w : Option Bool} (mem : C w)
    (h : UniformNeg C) : WorldNeg w := h.2 w mem
theorem uniform_noref_sound {C : Option Bool → Prop} {w : Option Bool} (mem : C w)
    (h : UniformNoRef C) : w = none := h.2 w mem
theorem uniform_exclusive {C : Option Bool → Prop} (p : UniformNeg C) (q : UniformNoRef C) : False := by
  obtain ⟨w,m⟩ := p.1
  have e := q.2 w m
  exact no_world_neg_none (e ▸ p.2 w m)
theorem actual_neg_not_uniform : ∃ C : Option Bool → Prop, C (some false) ∧
    WorldNeg (some false) ∧ ¬UniformNeg C := by
  refine ⟨fun _ => True,True.intro,world_blue_neg,?_⟩
  intro h
  exact world_red_not_neg (h.2 _ True.intro)
theorem possible_nonreference_blocks_uniform : ∃ C : Option Bool → Prop,
    C none ∧ C (some false) ∧ ¬UniformNeg C ∧ ¬UniformNoRef C := by
  refine ⟨fun _ => True,True.intro,True.intro,?_,?_⟩
  · intro h
    exact no_world_neg_none (h.2 none True.intro)
  · intro h
    have e := h.2 (some false) True.intro
    contradiction
theorem empty_not_uniform : ¬UniformNeg (fun _ => False) ∧ ¬UniformNoRef (fun _ => False) :=
  ⟨fun h => let ⟨_,e⟩ := h.1; e,fun h => let ⟨_,e⟩ := h.1; e⟩

end Madhyamaka.Ch25V08

#print axioms Madhyamaka.Ch25V08.has_ref
#print axioms Madhyamaka.Ch25V08.no_has_iff
#print axioms Madhyamaka.Ch25V08.negative_iff
#print axioms Madhyamaka.Ch25V08.negative_no_has
#print axioms Madhyamaka.Ch25V08.no_ref_no_has
#print axioms Madhyamaka.Ch25V08.no_ref_allneg
#print axioms Madhyamaka.Ch25V08.no_ref_allpos
#print axioms Madhyamaka.Ch25V08.no_ref_not_negative
#print axioms Madhyamaka.Ch25V08.no_ref_not_positive
#print axioms Madhyamaka.Ch25V08.positive_has
#print axioms Madhyamaka.Ch25V08.negative_has_counterexample
#print axioms Madhyamaka.Ch25V08.positive_negative_exclusive
#print axioms Madhyamaka.Ch25V08.mixed_ref
#print axioms Madhyamaka.Ch25V08.mixed_not_negative
#print axioms Madhyamaka.Ch25V08.mixed_not_positive
#print axioms Madhyamaka.Ch25V08.negative_sound
#print axioms Madhyamaka.Ch25V08.positive_sound
#print axioms Madhyamaka.Ch25V08.nonempty_neg_from_not_has
#print axioms Madhyamaka.Ch25V08.no_has_cases
#print axioms Madhyamaka.Ch25V08.cases_no_has
#print axioms Madhyamaka.Ch25V08.no_has_disjunction
#print axioms Madhyamaka.Ch25V08.has_mono
#print axioms Madhyamaka.Ch25V08.ref_mono
#print axioms Madhyamaka.Ch25V08.allneg_anti
#print axioms Madhyamaka.Ch25V08.noref_anti
#print axioms Madhyamaka.Ch25V08.refine_negative
#print axioms Madhyamaka.Ch25V08.bounded_negative
#print axioms Madhyamaka.Ch25V08.bounded_noref
#print axioms Madhyamaka.Ch25V08.bounded_not_noref
#print axioms Madhyamaka.Ch25V08.bounded_has
#print axioms Madhyamaka.Ch25V08.blue_ref
#print axioms Madhyamaka.Ch25V08.blue_neg_red
#print axioms Madhyamaka.Ch25V08.empty_noref
#print axioms Madhyamaka.Ch25V08.empty_no_red
#print axioms Madhyamaka.Ch25V08.blue_no_red
#print axioms Madhyamaka.Ch25V08.empty_not_neg_red
#print axioms Madhyamaka.Ch25V08.both_mixed
#print axioms Madhyamaka.Ch25V08.blue_in_all
#print axioms Madhyamaka.Ch25V08.empty_in_blue
#print axioms Madhyamaka.Ch25V08.all_not_negative
#print axioms Madhyamaka.Ch25V08.negative_subset_not_enough
#print axioms Madhyamaka.Ch25V08.no_ref_lower_not_enough
#print axioms Madhyamaka.Ch25V08.same_negative_sentence_distinct_reference
#print axioms Madhyamaka.Ch25V08.name_false_noref
#print axioms Madhyamaka.Ch25V08.name_true_negative
#print axioms Madhyamaka.Ch25V08.name_only_no_classifier
#print axioms Madhyamaka.Ch25V08.ground_root_exists
#print axioms Madhyamaka.Ch25V08.no_roots_no_ground
#print axioms Madhyamaka.Ch25V08.mutual_no_roots
#print axioms Madhyamaka.Ch25V08.root_a_both
#print axioms Madhyamaka.Ch25V08.root_b_both
#print axioms Madhyamaka.Ch25V08.mutual_ground_iff_root
#print axioms Madhyamaka.Ch25V08.mutual_equivalence
#print axioms Madhyamaka.Ch25V08.ground_sound
#print axioms Madhyamaka.Ch25V08.ground_closed
#print axioms Madhyamaka.Ch25V08.all_closed_iff_ground
#print axioms Madhyamaka.Ch25V08.all_true_closed
#print axioms Madhyamaka.Ch25V08.all_false_closed
#print axioms Madhyamaka.Ch25V08.closed_not_ground
#print axioms Madhyamaka.Ch25V08.world_neg_ref
#print axioms Madhyamaka.Ch25V08.no_world_neg_none
#print axioms Madhyamaka.Ch25V08.world_blue_neg
#print axioms Madhyamaka.Ch25V08.world_red_not_neg
#print axioms Madhyamaka.Ch25V08.uniform_neg_sound
#print axioms Madhyamaka.Ch25V08.uniform_noref_sound
#print axioms Madhyamaka.Ch25V08.uniform_exclusive
#print axioms Madhyamaka.Ch25V08.actual_neg_not_uniform
#print axioms Madhyamaka.Ch25V08.possible_nonreference_blocks_uniform
#print axioms Madhyamaka.Ch25V08.empty_not_uniform
