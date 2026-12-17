namespace MMK18V05

structure Trace where
  proliferation : Prop
  discriminating : Prop
  /-- A selected downstream recurrence, not a definition of karma or rebirth. -/
  renewal : Prop
  archived : Prop

def Covered (s : Trace) : Prop :=
  (s.renewal → s.discriminating) ∧
  (s.discriminating → s.proliferation)

theorem cessation_under_coverage (s : Trace) (h : Covered s)
    (stop : ¬ s.proliferation) : ¬ s.renewal :=
  fun hr => stop (h.2 (h.1 hr))

theorem cuts_without_erasing_archive (s : Trace) (h : Covered s)
    (stop : ¬ s.proliferation) (old : s.archived) :
    (¬ s.renewal) ∧ s.archived :=
  ⟨cessation_under_coverage s h stop, old⟩

theorem forward_implications_do_not_prove_coverage :
    ∃ s : Trace, (s.proliferation → s.discriminating) ∧
      (s.discriminating → s.renewal) ∧
      (¬ s.proliferation) ∧ s.renewal ∧ ¬ Covered s := by
  refine ⟨⟨False, False, True, True⟩, ?_⟩
  exact ⟨fun x => x, False.elim, id, True.intro,
    fun h => h.1 True.intro⟩

theorem one_trace_does_not_cover_another (s t : Trace)
    (hs : Covered s) (hc : ¬ s.proliferation) (other : t.renewal) :
    (¬ s.renewal) ∧ t.renewal :=
  ⟨cessation_under_coverage s hs hc, other⟩

theorem no_archive_does_not_entail_cessation :
    ∃ s : Trace, Covered s ∧ s.renewal ∧ ¬ s.archived :=
  ⟨⟨True, True, True, False⟩, ⟨id, id⟩, True.intro, id⟩

/-- The claim is indexed by target and time; coverage and cessation are separate. -/
theorem cessation_at_each_covered_time {Target : Type} (trace : Target → Nat → Trace)
    (target : Target) (t0 : Nat)
    (cover : ∀ n, t0 ≤ n → Covered (trace target n))
    (cut : ∀ n, t0 ≤ n → ¬ (trace target n).proliferation) :
    ∀ n, t0 ≤ n → ¬ (trace target n).renewal :=
  fun n hn => cessation_under_coverage (trace target n) (cover n hn) (cut n hn)

theorem present_cut_allows_later_renewal :
    ∃ trace : Nat → Trace, (∀ n, Covered (trace n)) ∧
      (¬ (trace 0).proliferation) ∧ (trace 1).renewal := by
  refine ⟨fun n => ⟨n ≠ 0, n ≠ 0, n ≠ 0, True⟩, ?_, ?_, ?_⟩
  · intro n
    exact ⟨id, id⟩
  · exact fun h => h rfl
  · exact Nat.noConfusion

theorem new_cut_does_not_end_survival :
    ∃ s : Trace, ∃ maintained : Prop,
      Covered s ∧ (¬ s.proliferation) ∧ maintained ∧ (¬ s.renewal) :=
  ⟨⟨False, False, False, True⟩, True, ⟨id, id⟩, id, True.intro, id⟩

#print axioms new_cut_does_not_end_survival
#print axioms cessation_at_each_covered_time
#print axioms present_cut_allows_later_renewal
#print axioms cessation_under_coverage
#print axioms cuts_without_erasing_archive
#print axioms forward_implications_do_not_prove_coverage
#print axioms one_trace_does_not_cover_another
#print axioms no_archive_does_not_entail_cessation
end MMK18V05
