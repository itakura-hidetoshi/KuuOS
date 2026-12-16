/- Copyright Hidetoshi Itakura / 板倉英俊.
   A bit denotes positive read evidence for ONE direct open in a declared scope.
   Missing observations have both possible completions. No FD lineage assumed. -/
import Init
namespace R49
set_option autoImplicit false
variable {I S : Type}

def Fits (o : I → Option Bool) (x : I → Bool) : Prop :=
  ∀ i b, o i = some b → x i = b

def Forced (o : I → Option Bool) (p : (I → Bool) → Prop) : Prop :=
  ∀ x, Fits o x → p x

def lower (o : I → Option Bool) (i : I) := (o i).getD false
def upper (o : I → Option Bool) (i : I) := (o i).getD true

theorem lower_fits (o : I → Option Bool) : Fits o (lower o) := by
  intro i b h
  simp [lower,h]

theorem upper_fits (o : I → Option Bool) : Fits o (upper o) := by
  intro i b h
  simp [upper,h]

theorem every_iff (o : I → Option Bool) :
    Forced o (fun x => ∀ i, x i = true) ↔ ∀ i, o i = some true := by
  constructor
  · intro h i
    have e := h (lower o) (lower_fits o) i
    cases hi : o i with
    | none => simp [lower,hi] at e
    | some b =>
      have eb : b = true := by simpa [lower,hi] using e
      rw [eb]
  · exact fun h _ hx i => hx i true (h i)

theorem per_slot_iff (o : I → Option Bool) (slot : I → S) :
    Forced o (fun x => ∀ s, ∃ i, slot i = s ∧ x i = true) ↔
    ∀ s, ∃ i, slot i = s ∧ o i = some true := by
  constructor
  · intro h s
    obtain ⟨i,hi,he⟩ := h (lower o) (lower_fits o) s
    refine ⟨i,hi,?_⟩
    cases e : o i with
    | none => simp [lower,e] at he
    | some b =>
      have eb : b = true := by simpa [lower,e] using he
      rw [eb]
  · intro h x hx s
    obtain ⟨i,hi,he⟩ := h s
    exact ⟨i,hi,hx i true he⟩

theorem obstruction (o : I → Option Bool) (i : I) (h : o i = none) :
    ∃ x y, Fits o x ∧ Fits o y ∧ x i ≠ y i := by
  exact ⟨lower o,upper o,lower_fits o,upper_fits o,by simp [lower,upper,h]⟩

theorem early_refusal (o : I → Option Bool) (i : I) (h : o i = some false) :
    Forced o (fun x => ¬ ∀ j, x j = true) := by
  intro x hx hall
  have e := hx i false h
  rw [hall i] at e
  cases e

theorem no_unseen_refusal (o : I → Option Bool) (h : ∀ i, o i ≠ some false) :
    ¬ Forced o (fun x => ¬ ∀ j, x j = true) := by
  intro bad
  apply bad (fun _ => true)
  · intro i b e
    cases b with
    | false => exact False.elim (h i e)
    | true => rfl
  · intro i
    rfl

#print axioms lower_fits
#print axioms upper_fits
#print axioms every_iff
#print axioms per_slot_iff
#print axioms obstruction
#print axioms early_refusal
#print axioms no_unseen_refusal
end R49
