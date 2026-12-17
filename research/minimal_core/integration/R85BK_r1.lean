import R85BJ
namespace R85BK
variable {V A Q M H : Type}

def choose (hot scan : V → A → Q → M → Q) (v : V × Bool) (a : A)
    (z : Q) (m : M) := if v.2 then hot v.1 a z m else scan v.1 a z m

theorem switchExact (step : V → A → Q → Q) (enc : V → A → Q → M)
    (hot scan : V → A → Q → M → Q)
    (h : ∀ v a q, hot v a (step v a q) (enc v a q) = q)
    (s : ∀ v a q, scan v a (step v a q) (enc v a q) = q)
    (v : V × Bool) (a : A) (q : Q) :
    choose hot scan v a (step v.1 a q) (enc v.1 a q) = q := by
  unfold choose
  split
  · exact h _ _ _
  · exact s _ _ _

theorem replay (step : V → A → Q → Q) (enc : V → A → Q → M)
    (hot scan : V → A → Q → M → Q)
    (h : ∀ v a q, hot v a (step v a q) (enc v a q) = q)
    (s : ∀ v a q, scan v a (step v a q) (enc v a q) = q)
    (q : Q) (w : List ((V × Bool) × A)) :
    R85BI.rewind (fun p : (V × Bool) × A => choose hot scan p.1 p.2)
      (R85BI.advance (fun p : (V × Bool) × A => step p.1.1 p.2) q w)
      (R85BI.logOf (fun p : (V × Bool) × A => step p.1.1 p.2)
        (fun p => enc p.1.1 p.2) q w) = q :=
  R85BJ.mixed (fun v : V × Bool => step v.1) (fun v => enc v.1)
    (choose hot scan) (switchExact step enc hot scan h s) q w

theorem unseen (policy : H → Bool) (x y : H) (same : x = y)
    (idle burst : Bool → Nat)
    (i : idle false < idle true) (b : burst true < burst false) :
    ¬ (idle (policy x) ≤ idle false ∧ burst (policy y) ≤ burst true) := by
  subst y
  intro p
  cases e : policy x with
  | false =>
    have k := p.2
    rw [e] at k
    exact Nat.not_le_of_gt b k
  | true =>
    have k := p.1
    rw [e] at k
    exact Nat.not_le_of_gt i k

theorem balance (builds build lookups lookup monitor scans scan saved : Nat)
    (gain : lookups * lookup + saved = scans * scan) :
    builds * build + lookups * lookup + monitor ≤ scans * scan ↔
      builds * build + monitor ≤ saved := by
  omega

theorem price (cpuA cpuB memA memB price extra released : Nat)
    (a : cpuA = cpuB + extra) (b : memB = memA + released) :
    cpuA + price * memA ≤ cpuB + price * memB ↔ extra ≤ price * released := by
  rw [a, b, Nat.mul_add]
  omega

end R85BK
#print axioms R85BK.switchExact
#print axioms R85BK.replay
#print axioms R85BK.unseen
#print axioms R85BK.balance
#print axioms R85BK.price
