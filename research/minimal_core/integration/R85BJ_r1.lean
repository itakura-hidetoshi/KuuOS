import R85BI
namespace R85BJ
open R85BI
variable {Q V A M I B : Type}

theorem mixed (step : V → A → Q → Q) (enc : V → A → Q → M)
    (back : V → A → Q → M → Q)
    (one : ∀ v a q, back v a (step v a q) (enc v a q) = q)
    (q : Q) (w : List (V × A)) :
    rewind (fun p : V × A => back p.1 p.2)
      (advance (fun p : V × A => step p.1 p.2) q w)
      (logOf (fun p : V × A => step p.1 p.2) (fun p => enc p.1 p.2) q w) = q :=
  rollback (fun p : V × A => step p.1 p.2) (fun p => enc p.1 p.2)
    (fun p => back p.1 p.2) (fun p x => one p.1 p.2 x) q w

theorem replacement (key : I → B) (required : I → Q) :
    (∃ f : R85AX.Realized key → Q, ∀ i, f (R85AX.record key i) = required i) ↔
    ∀ i j, key i = key j → required i = required j :=
  (R85AX.realizedFactor key required).symm

theorem erasedVersion (key : I → B) (required : I → Q) (x y : I)
    (same : key x = key y) (diff : required x ≠ required y) :
    ¬ ∃ f : R85AX.Realized key → Q, ∀ i, f (R85AX.record key i) = required i :=
  fun h => diff ((replacement key required).mp h x y same)

variable (step : A → Q → Q) (enc : A → Q → M)
    (old fresh : A → Q → M → Q)

theorem retireIff (one : ∀ a q, old a (step a q) (enc a q) = q) :
    (∀ q w, rewind fresh (advance step q w) (logOf step enc q w) = q) ↔
    ∀ a q, fresh a (step a q) (enc a q) = old a (step a q) (enc a q) := by
  rw [← exactIff step enc fresh]
  exact ⟨fun h a q => (h a q).trans (one a q).symm,
    fun h a q => (h a q).trans (one a q)⟩

theorem appendStep (z : Q) (r : List (A × M)) (a : A) (m : M) :
    rewind fresh z (r ++ [(a,m)]) = rewind fresh (fresh a z m) r := by
  induction r with
  | nil => rfl
  | cons p r ih =>
    obtain ⟨b,n⟩ := p
    change fresh b (rewind fresh z (r ++ [(a,m)])) n =
      fresh b (rewind fresh (fresh a z m) r) n
    rw [ih]

theorem incremental (start current next : Q) (r : List (A × M)) (a : A) (m : M)
    (prior : rewind fresh current r = start) (link : fresh a next m = current) :
    rewind fresh next (r ++ [(a,m)]) = start := by
  rw [appendStep, link, prior]

end R85BJ
#print axioms R85BJ.mixed
#print axioms R85BJ.replacement
#print axioms R85BJ.erasedVersion
#print axioms R85BJ.retireIff
#print axioms R85BJ.appendStep
#print axioms R85BJ.incremental
