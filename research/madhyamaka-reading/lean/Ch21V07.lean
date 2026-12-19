namespace Ch21V07

abbrev Live := Nat → Nat → Prop
abbrev Edge := Nat → Nat → Nat → Prop

def starts (live : Live) (v t : Nat) : Prop := ¬ live v t ∧ live v (t + 1)
def ends (live : Live) (v t : Nat) : Prop := live v t ∧ ¬ live v (t + 1)
def exhausted (live : Live) (v t : Nat) : Prop := ∀ u, t ≤ u → ¬ live v u

def supported (live : Live) (link : Edge) (a b t : Nat) : Prop :=
  live a t ∧ live b (t + 1) ∧ link a b t

theorem exhaustedRulesOutSameTokenEvents {live : Live} {v t : Nat}
    (h : exhausted live v t) : ¬ starts live v t ∧ ¬ ends live v t := by
  exact ⟨fun w => h (t + 1) (Nat.le_succ t) w.2,
    fun w => h t (Nat.le_refl t) w.1⟩

def fixture (v t : Nat) : Prop := v = t

theorem pastEndAndNewLink : ends fixture 0 0 ∧ exhausted fixture 0 1 ∧
    starts fixture 1 0 ∧ supported fixture (fun a b t => b = a + 1 ∧ t = a) 0 1 0 := by
  refine ⟨⟨rfl, (by decide : (0 : Nat) ≠ 1)⟩, ?_, ⟨(by decide : (1 : Nat) ≠ 0), rfl⟩, ⟨rfl, rfl, rfl, rfl⟩⟩
  intro u hu he
  exact (by decide : ¬ (1 : Nat) ≤ 0) (he ▸ hu)

theorem matchingDisplayNotContinuity :
    ∃ (display : Nat → Nat) (link : Edge), display 0 = display 1 ∧
      fixture 0 0 ∧ fixture 1 1 ∧ ¬ supported fixture link 0 1 0 :=
  ⟨fun _ => 7, fun _ _ _ => False, rfl, rfl, rfl, fun w => w.2.2⟩

theorem continuousSuccessionNeedNotKeepAToken :
    (∀ t, supported fixture (fun a b time => a = time ∧ b = a + 1) t (t + 1) t) ∧
      (∀ t, ends fixture t t) := by
  refine ⟨fun _ => ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro t
  exact ⟨rfl, fun e => Nat.ne_of_lt (Nat.lt_succ_self t) e⟩

theorem changedDisplayWithContinuity :
    ∃ (display : Nat → Nat) (link : Edge), display 0 ≠ display 1 ∧
      supported fixture link 0 1 0 :=
  ⟨id, fun a b t => b = a + 1 ∧ t = a, (by decide : (0 : Nat) ≠ 1),
    pastEndAndNewLink.2.2.2⟩

theorem twoLinksNeedNotCertifyDirectLink :
    ∃ link : Edge, supported fixture link 0 1 0 ∧
      supported fixture link 1 2 1 ∧ ¬ link 0 2 0 :=
  ⟨fun a b t => b = a + 1 ∧ t = a, ⟨rfl, rfl, rfl, rfl⟩,
    ⟨rfl, rfl, rfl, rfl⟩, fun h => (by decide : (2 : Nat) ≠ 1) h.1⟩

#print axioms changedDisplayWithContinuity
#print axioms twoLinksNeedNotCertifyDirectLink
#print axioms exhaustedRulesOutSameTokenEvents
#print axioms pastEndAndNewLink
#print axioms matchingDisplayNotContinuity
#print axioms continuousSuccessionNeedNotKeepAToken

end Ch21V07
