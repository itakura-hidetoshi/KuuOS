import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch25V16

-- A local, independently specified applicability semantics, not an ontology.
inductive Value where
  | na | no | yes
  deriving DecidableEq, Repr

def neg : Value → Value
  | .na => .na
  | .no => .yes
  | .yes => .no

def neither : Value → Value → Value
  | .na, _ => .na
  | _, .na => .na
  | .no, .no => .yes
  | _, _ => .no

def Applicable (v : Value) : Prop := v ≠ .na
def Positive (v : Value) : Prop := v = .yes
def Negative (v : Value) : Prop := v = .no

theorem neg_na : neg .na = .na := rfl
theorem neg_yes : neg .yes = .no := rfl
theorem neg_no : neg .no = .yes := rfl
theorem neg_involutive (v : Value) : neg (neg v) = v := by cases v <;> rfl
theorem neg_applicable (v : Value) : Applicable (neg v) ↔ Applicable v := by
  cases v <;> simp [Applicable,neg]
theorem neg_positive (v : Value) : Positive (neg v) ↔ Negative v := by
  cases v <;> simp [Positive,Negative,neg]
theorem neg_negative (v : Value) : Negative (neg v) ↔ Positive v := by
  cases v <;> simp [Positive,Negative,neg]
theorem negative_not_positive (v : Value) : Negative v → ¬ Positive v := by
  cases v <;> simp [Positive,Negative]
theorem complement_on_domain (v : Value) : Applicable v → (¬ Positive v ↔ Negative v) := by
  cases v <;> simp [Applicable,Positive,Negative]
theorem na_not_positive : ¬ Positive .na := by simp [Positive]
theorem na_not_negative : ¬ Negative .na := by simp [Negative]
theorem not_positive_not_negative : ∃ v, ¬ Positive v ∧ ¬ Negative v :=
  ⟨.na,na_not_positive,na_not_negative⟩
theorem neither_applicable (x y : Value) :
    Applicable (neither x y) ↔ Applicable x ∧ Applicable y := by
  cases x <;> cases y <;> simp [Applicable,neither]
theorem neither_yes_iff (x y : Value) :
    Positive (neither x y) ↔ Negative x ∧ Negative y := by
  cases x <;> cases y <;> simp [Positive,Negative,neither]
theorem neither_no_iff (x y : Value) :
    Negative (neither x y) ↔ Applicable x ∧ Applicable y ∧ (Positive x ∨ Positive y) := by
  cases x <;> cases y <;> simp [Positive,Negative,Applicable,neither]
theorem neither_na_iff (x y : Value) :
    neither x y = .na ↔ x = .na ∨ y = .na := by
  cases x <;> cases y <;> simp [neither]
theorem neither_comm (x y : Value) : neither x y = neither y x := by
  cases x <;> cases y <;> rfl
theorem neither_requires_both (x y : Value) (h : Positive (neither x y)) :
    Applicable x ∧ Applicable y := by
  have h' := (neither_yes_iff x y).mp h
  exact ⟨by rw [h'.1]; simp [Applicable],by rw [h'.2]; simp [Applicable]⟩
-- Ordinary negation of a defined, always-false predicate does not need a positive witness.
theorem negation_without_positive_witness : (¬ ∃ _ : Unit, False) ∧ (∀ _ : Unit, ¬ False) :=
  ⟨fun ⟨_,h⟩ => h,fun _ h => h⟩
theorem defined_predicate_no_witness : (∀ _ : Unit, Applicable .no) ∧
    (¬ ∃ _ : Unit, Positive .no) ∧ (∀ _ : Unit, Positive (neg .no)) := by
  simp [Applicable,Positive,neg]

-- Evidence is a subset of the three possible semantic values.
-- Its flags retain missing domain and missing Boolean observation separately.
structure Mask where
  na : Bool
  no : Bool
  yes : Bool
  deriving DecidableEq, Repr

def May (m : Mask) : Value → Prop
  | .na => m.na = true
  | .no => m.no = true
  | .yes => m.yes = true

def Any (m : Mask) : Bool := m.na || m.no || m.yes
def Domain (m : Mask) : Bool := m.no || m.yes
def unknown : Mask := ⟨true,true,true⟩
def off : Mask := ⟨true,false,false⟩
def unseen : Mask := ⟨false,true,true⟩
def knownNo : Mask := ⟨false,true,false⟩
def knownYes : Mask := ⟨false,false,true⟩
def emptyMask : Mask := ⟨false,false,false⟩
def negMask (m : Mask) : Mask := ⟨m.na,m.yes,m.no⟩
def imageNeither (a b : Mask) : Mask :=
  ⟨(a.na && Any b) || (b.na && Any a),
    (a.yes && Domain b) || (a.no && b.yes),
    a.no && b.no⟩
def Refines (a b : Mask) : Prop := ∀ v, May a v → May b v

theorem any_iff (m : Mask) : Any m = true ↔ ∃ v, May m v := by
  constructor
  · intro h
    simp [Any,Bool.or_eq_true] at h
    rcases h with (h|h)|h
    · exact ⟨.na,h⟩
    · exact ⟨.no,h⟩
    · exact ⟨.yes,h⟩
  · rintro ⟨v,h⟩
    cases v <;> simp [May,Any] at h ⊢ <;> simp [h]
theorem domain_iff (m : Mask) : Domain m = true ↔ ∃ v, May m v ∧ Applicable v := by
  constructor
  · intro h
    simp [Domain,Bool.or_eq_true] at h
    rcases h with h|h
    · exact ⟨.no,h,by simp [Applicable]⟩
    · exact ⟨.yes,h,by simp [Applicable]⟩
  · rintro ⟨v,h,d⟩
    cases v <;> simp [Applicable,May,Domain] at d h ⊢ <;> simp [h]
theorem neg_mask_exact (m : Mask) (v : Value) :
    May (negMask m) v ↔ May m (neg v) := by cases v <;> rfl
theorem neg_mask_sound (m : Mask) (v : Value) (h : May m v) :
    May (negMask m) (neg v) := by rw [neg_mask_exact,neg_involutive]; exact h
theorem neg_mask_involutive (m : Mask) : negMask (negMask m) = m := by cases m; rfl
theorem image_sound (a b : Mask) (x y : Value)
    (hx : May a x) (hy : May b y) : May (imageNeither a b) (neither x y) := by
  cases x <;> cases y <;> simp [May,neither,imageNeither,Any,Domain] at hx hy ⊢ <;> simp [hx,hy]
theorem image_complete (a b : Mask) (v : Value) :
    May (imageNeither a b) v → ∃ x y, May a x ∧ May b y ∧ neither x y = v := by
  intro h
  cases v with
  | na =>
    simp [May,imageNeither,Bool.or_eq_true,Bool.and_eq_true] at h
    rcases h with h|h
    · obtain ⟨y,hy⟩ := (any_iff b).mp h.2
      exact ⟨.na,y,h.1,hy,rfl⟩
    · obtain ⟨x,hx⟩ := (any_iff a).mp h.2
      exact ⟨x,.na,hx,h.1,by cases x <;> rfl⟩
  | no =>
    simp [May,imageNeither,Bool.or_eq_true,Bool.and_eq_true] at h
    rcases h with h|h
    · obtain ⟨y,hy,dy⟩ := (domain_iff b).mp h.2
      exact ⟨.yes,y,h.1,hy,by cases y <;> simp [Applicable,neither] at dy ⊢⟩
    · exact ⟨.no,.yes,h.1,h.2,rfl⟩
  | yes =>
    simp [May,imageNeither,Bool.and_eq_true] at h
    exact ⟨.no,.no,h.1,h.2,rfl⟩
theorem image_exact (a b : Mask) (v : Value) :
    May (imageNeither a b) v ↔ ∃ x y, May a x ∧ May b y ∧ neither x y = v := by
  constructor
  · exact image_complete a b v
  · rintro ⟨x,y,hx,hy,e⟩
    rw [← e]; exact image_sound a b x y hx hy
theorem refines_refl (a : Mask) : Refines a a := fun _ h => h
theorem refines_trans {a b c : Mask} (h : Refines a b) (g : Refines b c) : Refines a c :=
  fun v hv => g v (h v hv)
theorem neg_refines {a b : Mask} (h : Refines a b) : Refines (negMask a) (negMask b) := by
  intro v hv
  exact (neg_mask_exact b v).mpr (h (neg v) ((neg_mask_exact a v).mp hv))
theorem image_refines {a b c d : Mask} (h : Refines a c) (g : Refines b d) :
    Refines (imageNeither a b) (imageNeither c d) := by
  intro v hv
  obtain ⟨x,y,hx,hy,e⟩ := (image_exact a b v).mp hv
  exact (image_exact c d v).mpr ⟨x,y,h x hx,g y hy,e⟩
theorem unknown_all (v : Value) : May unknown v := by cases v <;> rfl
theorem unseen_not_na : ¬ May unseen .na := by simp [May,unseen]
theorem unseen_both : May unseen .no ∧ May unseen .yes := ⟨rfl,rfl⟩
theorem unknown_not_unseen : ¬ Refines unknown unseen :=
  fun h => unseen_not_na (h .na (unknown_all .na))
theorem unseen_refines_unknown : Refines unseen unknown := fun v _ => unknown_all v
theorem off_not_unknown_value : ¬ May off .no ∧ ¬ May off .yes := by simp [May,off]
theorem known_no_neg_yes : negMask knownNo = knownYes := rfl
theorem unseen_neg_unseen : negMask unseen = unseen := rfl
theorem unknown_neg_unknown : negMask unknown = unknown := rfl
theorem off_neg_off : negMask off = off := rfl
theorem known_no_neither_no : imageNeither knownNo knownNo = knownYes := rfl
theorem known_yes_unseen : imageNeither knownYes unseen = knownNo := rfl
theorem known_yes_unknown : imageNeither knownYes unknown = ⟨true,true,false⟩ := rfl
theorem known_no_unknown : imageNeither knownNo unknown = unknown := rfl
theorem off_unknown : imageNeither off unknown = off := rfl
theorem off_empty : imageNeither off emptyMask = emptyMask := rfl
theorem known_yes_unknown_ambiguous :
    May (imageNeither knownYes unknown) .na ∧ May (imageNeither knownYes unknown) .no ∧
      ¬ May (imageNeither knownYes unknown) .yes := by simp [known_yes_unknown,May]
theorem unknown_domain_prevents_negative :
    ¬ (∀ v, May (imageNeither knownYes unknown) v → v = .no) := by
  intro h
  exact Value.noConfusion (h .na known_yes_unknown_ambiguous.1)
-- Correlation is an independent condition: marginals don't prove joint compatibility.
def Correlated (x y : Value) : Prop := (x = .no ∧ y = .yes) ∨ (x = .yes ∧ y = .no)
theorem correlated_marginals (x y : Value) (h : Correlated x y) : May unseen x ∧ May unseen y := by
  rcases h with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;> exact ⟨rfl,rfl⟩
theorem correlated_neither (x y : Value) (h : Correlated x y) : neither x y = .no := by
  rcases h with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;> rfl
theorem marginal_alias_yes : May (imageNeither unseen unseen) .yes := rfl
theorem correlated_yes_unrealizable : ¬ ∃ x y, Correlated x y ∧ neither x y = .yes := by
  rintro ⟨x,y,h,e⟩
  have f := correlated_neither x y h
  exact Value.noConfusion (f.symm.trans e)
-- Fixed object measurement and a changing reference threshold.
def threshold (ref measurement : Nat) : Value :=
  if measurement ≥ ref then .yes else .no
theorem threshold_fixed_value_change : threshold 1 1 = .yes ∧ threshold 2 1 = .no := by decide
theorem threshold_neg_changes : neg (threshold 1 1) ≠ neg (threshold 2 1) := by decide
theorem no_measurement_only_neg_classifier :
    ¬ ∃ f : Nat → Value, ∀ r n, f n = neg (threshold r n) := by
  rintro ⟨f,h⟩
  exact threshold_neg_changes ((h 1 1).symm.trans (h 2 1))
-- Separate evidence admission from the semantic result.
def Unique (m : Mask) (v : Value) : Prop := May m v ∧ ∀ w, May m w → w = v
structure Record where
  result : Value
  evidence : Mask
  admitted : Bool
def Certified (r : Record) : Prop := r.admitted = true ∧ Unique r.evidence r.result

theorem unique_known_no : Unique knownNo .no := by
  constructor
  · rfl
  · intro w h
    cases w <;> simp [May,knownNo] at h ⊢
theorem unique_empty_impossible (v : Value) : ¬ Unique emptyMask v := by
  intro h
  have hv := h.1
  cases v <;> simp [May,emptyMask] at hv
theorem unseen_no_unique : ¬ Unique unseen .no := by
  intro h
  exact Value.noConfusion (h.2 .yes rfl)
theorem admitted_no_certified : Certified ⟨.no,knownNo,true⟩ := ⟨rfl,unique_known_no⟩
theorem rejected_no_not_certified : ¬ Certified ⟨.no,knownNo,false⟩ := by
  intro h; cases h.1
theorem unobserved_no_not_certified : ¬ Certified ⟨.no,unseen,true⟩ :=
  fun h => unseen_no_unique h.2
theorem same_declared_result_not_same_certification :
    (Record.mk .no knownNo true).result = (Record.mk .no unseen true).result ∧
      Certified ⟨.no,knownNo,true⟩ ∧ ¬ Certified ⟨.no,unseen,true⟩ :=
  ⟨rfl,admitted_no_certified,unobserved_no_not_certified⟩
theorem certified_correct (r : Record) (v : Value) (h : Certified r)
    (sound : May r.evidence v) : v = r.result := h.2.2 v sound

def JointImage (J : Value → Value → Prop) (v : Value) : Prop :=
  ∃ x y, J x y ∧ neither x y = v
theorem joint_image_subset (J : Value → Value → Prop) (a b : Mask)
    (h : ∀ x y, J x y → May a x ∧ May b y) (v : Value) :
    JointImage J v → May (imageNeither a b) v := by
  rintro ⟨x,y,j,e⟩
  exact (image_exact a b v).mpr ⟨x,y,(h x y j).1,(h x y j).2,e⟩
theorem joint_image_complete_if_product (J : Value → Value → Prop) (a b : Mask)
    (h : ∀ x y, May a x → May b y → J x y) (v : Value) :
    May (imageNeither a b) v → JointImage J v := by
  intro hv
  obtain ⟨x,y,hx,hy,e⟩ := (image_exact a b v).mp hv
  exact ⟨x,y,h x y hx hy,e⟩
theorem joint_image_not_always_product :
    May (imageNeither unseen unseen) .yes ∧ ¬ JointImage Correlated .yes :=
  ⟨marginal_alias_yes,correlated_yes_unrealizable⟩

end Madhyamaka.Ch25V16

#print axioms Madhyamaka.Ch25V16.neg_na
#print axioms Madhyamaka.Ch25V16.neg_yes
#print axioms Madhyamaka.Ch25V16.neg_no
#print axioms Madhyamaka.Ch25V16.neg_involutive
#print axioms Madhyamaka.Ch25V16.neg_applicable
#print axioms Madhyamaka.Ch25V16.neg_positive
#print axioms Madhyamaka.Ch25V16.neg_negative
#print axioms Madhyamaka.Ch25V16.negative_not_positive
#print axioms Madhyamaka.Ch25V16.complement_on_domain
#print axioms Madhyamaka.Ch25V16.na_not_positive
#print axioms Madhyamaka.Ch25V16.na_not_negative
#print axioms Madhyamaka.Ch25V16.not_positive_not_negative
#print axioms Madhyamaka.Ch25V16.neither_applicable
#print axioms Madhyamaka.Ch25V16.neither_yes_iff
#print axioms Madhyamaka.Ch25V16.neither_no_iff
#print axioms Madhyamaka.Ch25V16.neither_na_iff
#print axioms Madhyamaka.Ch25V16.neither_comm
#print axioms Madhyamaka.Ch25V16.neither_requires_both
#print axioms Madhyamaka.Ch25V16.negation_without_positive_witness
#print axioms Madhyamaka.Ch25V16.defined_predicate_no_witness
#print axioms Madhyamaka.Ch25V16.any_iff
#print axioms Madhyamaka.Ch25V16.domain_iff
#print axioms Madhyamaka.Ch25V16.neg_mask_exact
#print axioms Madhyamaka.Ch25V16.neg_mask_sound
#print axioms Madhyamaka.Ch25V16.neg_mask_involutive
#print axioms Madhyamaka.Ch25V16.image_sound
#print axioms Madhyamaka.Ch25V16.image_complete
#print axioms Madhyamaka.Ch25V16.image_exact
#print axioms Madhyamaka.Ch25V16.refines_refl
#print axioms Madhyamaka.Ch25V16.refines_trans
#print axioms Madhyamaka.Ch25V16.neg_refines
#print axioms Madhyamaka.Ch25V16.image_refines
#print axioms Madhyamaka.Ch25V16.unknown_all
#print axioms Madhyamaka.Ch25V16.unseen_not_na
#print axioms Madhyamaka.Ch25V16.unseen_both
#print axioms Madhyamaka.Ch25V16.unknown_not_unseen
#print axioms Madhyamaka.Ch25V16.unseen_refines_unknown
#print axioms Madhyamaka.Ch25V16.off_not_unknown_value
#print axioms Madhyamaka.Ch25V16.known_no_neg_yes
#print axioms Madhyamaka.Ch25V16.unseen_neg_unseen
#print axioms Madhyamaka.Ch25V16.unknown_neg_unknown
#print axioms Madhyamaka.Ch25V16.off_neg_off
#print axioms Madhyamaka.Ch25V16.known_no_neither_no
#print axioms Madhyamaka.Ch25V16.known_yes_unseen
#print axioms Madhyamaka.Ch25V16.known_yes_unknown
#print axioms Madhyamaka.Ch25V16.known_no_unknown
#print axioms Madhyamaka.Ch25V16.off_unknown
#print axioms Madhyamaka.Ch25V16.off_empty
#print axioms Madhyamaka.Ch25V16.known_yes_unknown_ambiguous
#print axioms Madhyamaka.Ch25V16.unknown_domain_prevents_negative
#print axioms Madhyamaka.Ch25V16.correlated_marginals
#print axioms Madhyamaka.Ch25V16.correlated_neither
#print axioms Madhyamaka.Ch25V16.marginal_alias_yes
#print axioms Madhyamaka.Ch25V16.correlated_yes_unrealizable
#print axioms Madhyamaka.Ch25V16.threshold_fixed_value_change
#print axioms Madhyamaka.Ch25V16.threshold_neg_changes
#print axioms Madhyamaka.Ch25V16.no_measurement_only_neg_classifier
#print axioms Madhyamaka.Ch25V16.unique_known_no
#print axioms Madhyamaka.Ch25V16.unique_empty_impossible
#print axioms Madhyamaka.Ch25V16.unseen_no_unique
#print axioms Madhyamaka.Ch25V16.admitted_no_certified
#print axioms Madhyamaka.Ch25V16.rejected_no_not_certified
#print axioms Madhyamaka.Ch25V16.unobserved_no_not_certified
#print axioms Madhyamaka.Ch25V16.same_declared_result_not_same_certification
#print axioms Madhyamaka.Ch25V16.certified_correct
#print axioms Madhyamaka.Ch25V16.joint_image_subset
#print axioms Madhyamaka.Ch25V16.joint_image_complete_if_product
#print axioms Madhyamaka.Ch25V16.joint_image_not_always_product
