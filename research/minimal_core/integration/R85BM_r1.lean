import R85BL
namespace R85BM
variable {N : Type} (g h : N → Option N)

def Free (p : N) := g p = none ∧ ∀ x, g x ≠ some p
def Fresh := ∀ p x, h p = some x → Free g p ∧ Free g x
def Join (p : N) := match g p with
  | some x => some x
  | none => h p

theorem keep (p x : N) (e : g p = some x) : Join g h p = some x := by
  simp [Join, e]

theorem addGrant (f : Fresh g h) (p x : N) (e : h p = some x) :
    Join g h p = some x := by
  simp [Join, (f p x e).1.1, e]

theorem splitGrant (p x : N) (e : Join g h p = some x) :
    g p = some x ∨ h p = some x := by
  cases a : g p with
  | none => exact Or.inr (by simpa [Join, a] using e)
  | some z => exact Or.inl (by simpa [Join, a] using e)

def Safe (ok : N → N → Prop) :=
  ∀ p x, g p = some x → ok x p ∧ g x = none

theorem combine (ok : N → N → Prop) (f : Fresh g h)
    (a : Safe g ok) (b : Safe h ok) : Safe (Join g h) ok := by
  intro p x e
  rcases splitGrant g h p x e with u | v
  · have z : h x = none := by
      cases t : h x with
      | none => rfl
      | some y => exact False.elim ((f x y t).1.2 p u)
    exact ⟨(a p x u).1, by simp [Join, (a p x u).2, z]⟩
  · exact ⟨(b p x v).1, by simp [Join, (f p x v).2.1, (b p x v).2]⟩

theorem preserveSleep (f : Fresh g h) (x : N) (s : R85BL.Sleep g x) :
    R85BL.Sleep (Join g h) x := by
  obtain ⟨z,p,e⟩ := s
  refine ⟨?_,p,keep g h p x e⟩
  cases t : h x with
  | none => simp [Join, z, t]
  | some y => exact False.elim ((f x y t).1.2 p e)

theorem allocation (ok : N → N → Prop) (f : Fresh g h)
    (a : Safe g ok) (b : Safe h ok) :
    ∃ r : R85BL.Client (Join g h) → N,
      (∀ x, ok x.val (r x) ∧ ¬ R85BL.Sleep (Join g h) (r x)) ∧
      (∀ x y, r x = r y → x = y) :=
  R85BL.reserved (Join g h) ok (fun p x e => (combine g h ok f a b p x e).1)

end R85BM
#print axioms R85BM.keep
#print axioms R85BM.addGrant
#print axioms R85BM.splitGrant
#print axioms R85BM.combine
#print axioms R85BM.preserveSleep
#print axioms R85BM.allocation
