import Lean
namespace Madhyamaka.Ch25V14
#eval Lean.versionString

variable {α : Type} {S T U P Q A B : α → Prop}

/-- Exclusivity at a well-typed point in a specified scope. -/
def Excl (S P Q : α → Prop) : Prop := ∀ x, S x → P x → Q x → False
def Joint (S P Q : α → Prop) : Prop := ∃ x, S x ∧ P x ∧ Q x
def Mixed (S P Q : α → Prop) : Prop := (∃ x, S x ∧ P x) ∧ (∃ y, S y ∧ Q y)
def Cover (S T U : α → Prop) : Prop := ∀ x, S x → T x ∨ U x
def Match (S P A : α → Prop) : Prop := ∀ x, S x → (P x ↔ A x)
def Exhaustive (S P Q : α → Prop) : Prop := ∀ x, S x → P x ∨ Q x

theorem excl_no_joint (h : Excl S P Q) : ¬ Joint S P Q := by
  rintro ⟨x,hx,hp,hq⟩
  exact h x hx hp hq
theorem no_joint_excl (h : ¬ Joint S P Q) : Excl S P Q := fun x hx hp hq => h ⟨x,hx,hp,hq⟩
theorem excl_iff_no_joint : Excl S P Q ↔ ¬ Joint S P Q := ⟨excl_no_joint,no_joint_excl⟩
theorem joint_mixed (h : Joint S P Q) : Mixed S P Q := by
  obtain ⟨x,hx,hp,hq⟩ := h
  exact ⟨⟨x,hx,hp⟩,⟨x,hx,hq⟩⟩
theorem excl_symm (h : Excl S P Q) : Excl S Q P := fun x hx hq hp => h x hx hp hq
theorem excl_restrict (h : Excl S P Q) (i : ∀ x, T x → S x) : Excl T P Q :=
  fun x hx hp hq => h x (i x hx) hp hq
theorem joint_widen (h : Joint T P Q) (i : ∀ x, T x → S x) : Joint S P Q := by
  obtain ⟨x,hx,hp,hq⟩ := h
  exact ⟨x,i x hx,hp,hq⟩
theorem mixed_widen (h : Mixed T P Q) (i : ∀ x, T x → S x) : Mixed S P Q := by
  obtain ⟨⟨x,hx,hp⟩,⟨y,hy,hq⟩⟩ := h
  exact ⟨⟨x,i x hx,hp⟩,⟨y,i y hy,hq⟩⟩
theorem mixed_distinct (h : Excl S P Q) (m : Mixed S P Q) :
    ∃ x y, S x ∧ S y ∧ P x ∧ Q y ∧ x ≠ y := by
  obtain ⟨⟨x,hx,hp⟩,⟨y,hy,hq⟩⟩ := m
  exact ⟨x,y,hx,hy,hp,hq,fun e => h x hx hp (e.symm ▸ hq)⟩
theorem mixed_joint_singleton (m : Mixed S P Q)
    (single : ∀ x y, S x → S y → x = y) : Joint S P Q := by
  obtain ⟨⟨x,hx,hp⟩,⟨y,hy,hq⟩⟩ := m
  exact ⟨x,hx,hp,(single x y hx hy).symm ▸ hq⟩
theorem excluded_singleton_not_mixed (h : Excl S P Q)
    (single : ∀ x y, S x → S y → x = y) : ¬ Mixed S P Q :=
  fun m => excl_no_joint h (mixed_joint_singleton m single)
theorem cover_excl (h : Cover S T U) (l : Excl T P Q) (r : Excl U P Q) : Excl S P Q := by
  intro x hx hp hq
  exact (h x hx).elim (fun ht => l x ht hp hq) (fun hu => r x hu hp hq)
theorem cover_joint_split (h : Cover S T U) (j : Joint S P Q) : Joint T P Q ∨ Joint U P Q := by
  obtain ⟨x,hx,hp,hq⟩ := j
  exact (h x hx).elim (fun ht => Or.inl ⟨x,ht,hp,hq⟩) (fun hu => Or.inr ⟨x,hu,hp,hq⟩)
theorem match_excl (h : Excl S P Q) (p : Match S P A) (q : Match S Q B) : Excl S A B :=
  fun x hx ha hb => h x hx ((p x hx).mpr ha) ((q x hx).mpr hb)
theorem match_joint (h : Joint S P Q) (p : Match S P A) (q : Match S Q B) : Joint S A B := by
  obtain ⟨x,hx,hp,hq⟩ := h
  exact ⟨x,hx,(p x hx).mp hp,(q x hx).mp hq⟩
theorem match_symm (p : Match S P A) : Match S A P := fun x hx => (p x hx).symm
theorem match_excl_iff (p : Match S P A) (q : Match S Q B) : Excl S P Q ↔ Excl S A B :=
  ⟨fun h => match_excl h p q,fun h => match_excl h (match_symm p) (match_symm q)⟩
theorem match_joint_iff (p : Match S P A) (q : Match S Q B) : Joint S P Q ↔ Joint S A B :=
  ⟨fun h => match_joint h p q,fun h => match_joint h (match_symm p) (match_symm q)⟩
theorem excl_implies_neg (h : Excl S P Q) (hx : S x) (hp : P x) : ¬ Q x := fun hq => h x hx hp hq
theorem exhaustive_neg_implies (h : Exhaustive S P Q) (hx : S x) (hp : ¬ P x) : Q x :=
  (h x hx).elim (fun p => False.elim (hp p)) id
theorem complement_iff (h : Excl S P Q) (e : Exhaustive S P Q) (hx : S x) :
    Q x ↔ ¬ P x := ⟨fun hq hp => h x hx hp hq,exhaustive_neg_implies e hx⟩

def AllB (_ : Bool) : Prop := True
def LeftB (x : Bool) : Prop := x = false
def RightB (x : Bool) : Prop := x = true
theorem bool_excl : Excl AllB LeftB RightB := by
  intro x _ l r
  cases x <;> simp [LeftB,RightB] at l r
theorem bool_mixed : Mixed AllB LeftB RightB := ⟨⟨false,True.intro,rfl⟩,⟨true,True.intro,rfl⟩⟩
theorem bool_no_joint : ¬ Joint AllB LeftB RightB := excl_no_joint bool_excl
theorem mixed_not_joint : ∃ (P Q : Bool → Prop), Mixed AllB P Q ∧ ¬ Joint AllB P Q :=
  ⟨LeftB,RightB,bool_mixed,bool_no_joint⟩
theorem bool_exhaustive : Exhaustive AllB LeftB RightB := by
  intro x _
  cases x
  · exact Or.inl rfl
  · exact Or.inr rfl
def Never (_ : Bool) : Prop := False
theorem never_excl : Excl AllB Never Never := fun _ _ h _ => h
theorem never_not_exhaustive : ¬ Exhaustive AllB Never Never := by
  intro h
  exact (h false True.intro).elim id id
theorem exclusion_not_exhaustion : ∃ (P Q : Bool → Prop), Excl AllB P Q ∧ ¬ Exhaustive AllB P Q :=
  ⟨Never,Never,never_excl,never_not_exhaustive⟩

/-- Independent binary local predicates; regional summary discards jointness. -/
structure Region where
  p0 : Bool
  p1 : Bool
  q0 : Bool
  q1 : Bool
  deriving DecidableEq
def summary (r : Region) : Bool × Bool := (r.p0 || r.p1,r.q0 || r.q1)
def jointBit (r : Region) : Bool := (r.p0 && r.q0) || (r.p1 && r.q1)
def exactExcl (r : Region) : Bool := !(jointBit r)
def Split : Region := ⟨true,false,false,true⟩
def Clash : Region := ⟨true,false,true,false⟩

theorem split_summary : summary Split = (true,true) := rfl
theorem clash_summary : summary Clash = (true,true) := rfl
theorem split_excluded : exactExcl Split = true := rfl
theorem clash_not_excluded : exactExcl Clash = false := rfl
theorem summary_alias : summary Split = summary Clash := rfl
theorem regional_no_classifier : ¬ ∃ f : Bool × Bool → Bool, ∀ r, f (summary r) = jointBit r := by
  rintro ⟨f,h⟩
  have a := h Split
  have b := h Clash
  change f (true,true) = false at a
  change f (true,true) = true at b
  cases a.symm.trans b
theorem jointBit_implies_summary (r : Region) (h : jointBit r = true) : summary r = (true,true) := by
  rcases r with ⟨a,b,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> simp [jointBit,summary] at h ⊢
theorem missing_cover_counterexample :
    ∃ r : Region, (r.p0 && r.q0) = false ∧ jointBit r = true :=
  ⟨⟨false,true,false,true⟩,rfl,rfl⟩

/-- A sound positive observation identifies its exact point; scope erasure may merge points. -/
def Sound (P : α → Prop) (r : Option α) : Prop := ∀ x, r = some x → P x
theorem sound_none (P : α → Prop) : Sound P none := by intro x h; cases h
theorem sound_some_iff (P : α → Prop) (x : α) : Sound P (some x) ↔ P x := by
  constructor
  · intro h; exact h x rfl
  · intro h y e; cases e; exact h
theorem sound_joint_forbidden (h : Excl S P Q) (hx : S x)
    (p : Sound P (some x)) (q : Sound Q (some x)) : False :=
  h x hx (p x rfl) (q x rfl)
theorem sound_separate_reports : Sound LeftB (some false) ∧ Sound RightB (some true) :=
  ⟨(sound_some_iff _ _).mpr rfl,(sound_some_iff _ _).mpr rfl⟩
theorem none_does_not_refute : Sound LeftB none ∧ LeftB false := ⟨sound_none _,rfl⟩
theorem none_does_not_establish : Sound LeftB none ∧ ¬ LeftB true := ⟨sound_none _,by simp [LeftB]⟩
def erasePoint : Bool → Unit := fun _ => ()
theorem erased_point_eq : erasePoint false = erasePoint true := rfl
theorem erase_not_injective : ¬ (∀ x y, erasePoint x = erasePoint y → x = y) := by
  intro h
  cases h false true rfl

/-- Two actual threshold policies. Their boundaries are not inferred from labels. -/
def Bright (a x : Nat) : Prop := a ≤ x
def Dark (b x : Nat) : Prop := x ≤ b
theorem threshold_separated {a b x : Nat} (h : b < a) : ¬ (Bright a x ∧ Dark b x) := by
  rintro ⟨p,q⟩
  unfold Bright at p
  unfold Dark at q
  omega
theorem threshold_gap : ¬ Bright 3 2 ∧ ¬ Dark 1 2 := by unfold Bright Dark; decide
theorem threshold_overlap : Bright 1 2 ∧ Dark 3 2 := by unfold Bright Dark; decide
theorem threshold_excl_not_exhaustive :
    Excl (fun _ : Nat => True) (Bright 3) (Dark 1) ∧
    ¬ Exhaustive (fun _ : Nat => True) (Bright 3) (Dark 1) := by
  constructor
  · intro x _ p q; exact threshold_separated (by decide : 1 < 3) ⟨p,q⟩
  · intro h
    exact (h 2 True.intro).elim threshold_gap.1 threshold_gap.2
theorem overlap_threshold_not_excl : ¬ Excl (fun _ : Nat => True) (Bright 1) (Dark 3) :=
  fun h => h 2 True.intro threshold_overlap.1 threshold_overlap.2

/-- A Boolean selection of one genuinely identified left window. The overlap
    hypothesis is independent, not manufactured by choosing a representative. -/
def Glue (L : α → Bool) (P A : α → Prop) (x : α) : Prop :=
  if L x then P x else A x
theorem glue_left (L : α → Bool) : Match (fun x => L x = true) (Glue L P A) P := by
  intro x hx
  simp [Glue,hx]
theorem glue_right (L : α → Bool) (h : ∀ x, L x = true → T x → (P x ↔ A x)) :
    Match T (Glue L P A) A := by
  intro x hx
  cases e : L x
  · simp [Glue,e]
  · simpa [Glue,e] using h x e hx
theorem glue_excl (L : α → Bool) (h : Cover S (fun x => L x = true) T)
    (l : Excl (fun x => L x = true) P Q) (r : Excl T A B)
    (p : ∀ x, L x = true → T x → (P x ↔ A x))
    (q : ∀ x, L x = true → T x → (Q x ↔ B x)) :
    Excl S (Glue L P A) (Glue L Q B) :=
  cover_excl h
    (match_excl l (match_symm (glue_left L)) (match_symm (glue_left L)))
    (match_excl r (match_symm (glue_right L p)) (match_symm (glue_right L q)))
def OverlapClash : Region := ⟨true,true,false,true⟩
def OverlapSafe : Region := ⟨true,true,false,false⟩
def firstPoint (r : Region) : Bool × Bool := (r.p0,r.q0)
theorem first_point_alias : firstPoint OverlapClash = firstPoint OverlapSafe := rfl
theorem first_point_no_classifier : ¬ ∃ f : Bool × Bool → Bool, ∀ r, f (firstPoint r) = jointBit r := by
  rintro ⟨f,h⟩
  have a := h OverlapClash
  have b := h OverlapSafe
  change f (true,false) = true at a
  change f (true,false) = false at b
  cases a.symm.trans b
theorem no_overlap_match : ¬ ∃ R : Bool → Prop, Match AllB R LeftB ∧ Match AllB R RightB := by
  rintro ⟨R,p,q⟩
  have r : R false := (p false True.intro).mpr rfl
  have e := (q false True.intro).mp r
  cases e
end Madhyamaka.Ch25V14

#print axioms Madhyamaka.Ch25V14.excl_no_joint
#print axioms Madhyamaka.Ch25V14.no_joint_excl
#print axioms Madhyamaka.Ch25V14.excl_iff_no_joint
#print axioms Madhyamaka.Ch25V14.joint_mixed
#print axioms Madhyamaka.Ch25V14.excl_symm
#print axioms Madhyamaka.Ch25V14.excl_restrict
#print axioms Madhyamaka.Ch25V14.joint_widen
#print axioms Madhyamaka.Ch25V14.mixed_widen
#print axioms Madhyamaka.Ch25V14.mixed_distinct
#print axioms Madhyamaka.Ch25V14.mixed_joint_singleton
#print axioms Madhyamaka.Ch25V14.excluded_singleton_not_mixed
#print axioms Madhyamaka.Ch25V14.cover_excl
#print axioms Madhyamaka.Ch25V14.cover_joint_split
#print axioms Madhyamaka.Ch25V14.match_excl
#print axioms Madhyamaka.Ch25V14.match_joint
#print axioms Madhyamaka.Ch25V14.match_symm
#print axioms Madhyamaka.Ch25V14.match_excl_iff
#print axioms Madhyamaka.Ch25V14.match_joint_iff
#print axioms Madhyamaka.Ch25V14.excl_implies_neg
#print axioms Madhyamaka.Ch25V14.exhaustive_neg_implies
#print axioms Madhyamaka.Ch25V14.complement_iff
#print axioms Madhyamaka.Ch25V14.bool_excl
#print axioms Madhyamaka.Ch25V14.bool_mixed
#print axioms Madhyamaka.Ch25V14.bool_no_joint
#print axioms Madhyamaka.Ch25V14.mixed_not_joint
#print axioms Madhyamaka.Ch25V14.bool_exhaustive
#print axioms Madhyamaka.Ch25V14.never_excl
#print axioms Madhyamaka.Ch25V14.never_not_exhaustive
#print axioms Madhyamaka.Ch25V14.exclusion_not_exhaustion
#print axioms Madhyamaka.Ch25V14.split_summary
#print axioms Madhyamaka.Ch25V14.clash_summary
#print axioms Madhyamaka.Ch25V14.split_excluded
#print axioms Madhyamaka.Ch25V14.clash_not_excluded
#print axioms Madhyamaka.Ch25V14.summary_alias
#print axioms Madhyamaka.Ch25V14.regional_no_classifier
#print axioms Madhyamaka.Ch25V14.jointBit_implies_summary
#print axioms Madhyamaka.Ch25V14.missing_cover_counterexample
#print axioms Madhyamaka.Ch25V14.sound_none
#print axioms Madhyamaka.Ch25V14.sound_some_iff
#print axioms Madhyamaka.Ch25V14.sound_joint_forbidden
#print axioms Madhyamaka.Ch25V14.sound_separate_reports
#print axioms Madhyamaka.Ch25V14.none_does_not_refute
#print axioms Madhyamaka.Ch25V14.none_does_not_establish
#print axioms Madhyamaka.Ch25V14.erased_point_eq
#print axioms Madhyamaka.Ch25V14.erase_not_injective
#print axioms Madhyamaka.Ch25V14.threshold_separated
#print axioms Madhyamaka.Ch25V14.threshold_gap
#print axioms Madhyamaka.Ch25V14.threshold_overlap
#print axioms Madhyamaka.Ch25V14.threshold_excl_not_exhaustive
#print axioms Madhyamaka.Ch25V14.overlap_threshold_not_excl
#print axioms Madhyamaka.Ch25V14.glue_left
#print axioms Madhyamaka.Ch25V14.glue_right
#print axioms Madhyamaka.Ch25V14.glue_excl
#print axioms Madhyamaka.Ch25V14.first_point_alias
#print axioms Madhyamaka.Ch25V14.first_point_no_classifier
#print axioms Madhyamaka.Ch25V14.no_overlap_match
