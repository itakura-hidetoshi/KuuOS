/-! A standalone model motivated by T1564, chapter 1, second verse.
It does not define or prove the Buddhist concepts of self-nature or other-nature. -/
namespace KuuOS.MadhyamakaReading.Ch01V02

def relativeOther (c x : Bool) : Bool := decide (c ≠ x)

def IntrinsicOther {X : Type} (support : X → X → Prop) (intrinsic : X → Prop)
    (x : X) : Prop :=
  ∃ y, support x y ∧ x ≠ y ∧ intrinsic y

theorem relative_other_not_object_only :
    (¬ ∃ g : Bool → Bool, ∀ c x, g x = relativeOther c x) ∧
      (∃ c x, relativeOther c x = true) := by
  constructor
  · intro h
    obtain ⟨g, hg⟩ := h
    have eq : relativeOther false false = relativeOther true false :=
      (hg false false).symm.trans (hg true false)
    have ne : relativeOther false false ≠ relativeOther true false := by decide
    exact ne eq
  · exact ⟨true, false, rfl⟩

theorem no_intrinsic_other_iff {X : Type} (support : X → X → Prop)
    (intrinsic : X → Prop) (x : X) :
    (¬ IntrinsicOther support intrinsic x) ↔
      (∀ y, support x y → x ≠ y → ¬ intrinsic y) := by
  constructor
  · intro hn y hs hne hi
    exact hn ⟨y, hs, hne, hi⟩
  · intro h hh
    obtain ⟨y, hs, hne, hi⟩ := hh
    exact h y hs hne hi

def witnessSupport (x y : Bool) : Prop := x = false ∧ y = true

def onlyTrueIntrinsic (x : Bool) : Prop := x = true

theorem lack_at_target_not_enough :
    (¬ onlyTrueIntrinsic false) ∧ IntrinsicOther witnessSupport onlyTrueIntrinsic false := by
  refine ⟨?_, ⟨true, ⟨rfl, rfl⟩, ?_, rfl⟩⟩
  · intro h
    change false = true at h
    cases h
  · decide

theorem relation_outlives_intrinsic_witness :
    witnessSupport false true ∧ relativeOther false true = true ∧
      ¬ IntrinsicOther witnessSupport (fun _ => False) false := by
  refine ⟨⟨rfl, rfl⟩, rfl, ?_⟩
  exact (no_intrinsic_other_iff witnessSupport (fun _ => False) false).mpr
    (fun _ _ _ h => h)

#print axioms relative_other_not_object_only
#print axioms no_intrinsic_other_iff
#print axioms lack_at_target_not_enough
#print axioms relation_outlives_intrinsic_witness
end KuuOS.MadhyamakaReading.Ch01V02
