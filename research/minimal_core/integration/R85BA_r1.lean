import Init
namespace R85BA

variable {H W S I V : Type}

def idle (step : H → H) : Nat → H → H
  | 0, h => h
  | n+1, h => step (idle step n h)

theorem commonIdle (step : H → H) (n : Nat) {a b : H} (same : a = b) :
    idle step n a = idle step n b := congrArg (idle step n) same

theorem statusNoGo (view : W → H) (state : W → S) {x y : W}
    (same : view x = view y) (diff : state x ≠ state y)
    (step : H → H) (n : Nat) (expiry : H → S) :
    ¬ (∀ w, expiry (idle step n (view w)) = state w) := by
  intro h
  exact diff ((h x).symm.trans ((congrArg expiry (commonIdle step n same)).trans (h y)))

theorem hiddenReturn (step : H → H) (n : Nat) (h : H) (f : H → Bool) :
    ¬ (∀ w : Bool, f (idle step n h) = w) := by
  intro k
  have bad : false = true := (k false).symm.trans (k true)
  cases bad

def denied (working busy : Bool) : Bool := (!working) || busy

theorem rejectionAmbiguous :
    denied true true = denied false false ∧
    ¬ (∃ f : Bool → Bool, ∀ w b, f (denied w b) = w) := by
  constructor
  · rfl
  · rintro ⟨f, hf⟩
    have bad : true = false := (hf true true).symm.trans (hf false false)
    cases bad

theorem mustSeparate (view : W → H) (extra : W → I) (state : W → S)
    (f : H → I → S) (hf : ∀ w, f (view w) (extra w) = state w)
    {x y : W} (e : view x = view y) (d : state x ≠ state y) : extra x ≠ extra y := by
  intro a
  apply d
  rw [← hf x, ← hf y, e, a]

def fill (a b : Option V) : Option V :=
  match a with
  | some v => some v
  | none => b

theorem preserve (a b : Option V) (v : V) (h : a = some v) :
    fill a b = some v := by
  rw [h]
  rfl

theorem rescue (b : Option V) : fill none b = b := rfl

theorem retrySound (a b : Option V) (truth : V)
    (ha : ∀ v, a = some v → v = truth)
    (hb : ∀ v, b = some v → v = truth) :
    ∀ v, fill a b = some v → v = truth := by
  cases a with
  | none => exact hb
  | some v => exact ha

theorem disjointSlots (first second : I → Option V)
    (free : ∀ i v, second i = some v → first i = none)
    {i : I} {a b : V} (x : first i = some a) (y : second i = some b) : False := by
  have bad : some a = none := x.symm.trans (free i b y)
  cases bad

theorem combinedUnique (first second : I → Option V)
    {i : I} {a b : V} (x : fill (first i) (second i) = some a)
    (y : fill (first i) (second i) = some b) : a = b :=
  Option.some.inj (x.symm.trans y)

end R85BA
#print axioms R85BA.commonIdle
#print axioms R85BA.statusNoGo
#print axioms R85BA.hiddenReturn
#print axioms R85BA.rejectionAmbiguous
#print axioms R85BA.mustSeparate
#print axioms R85BA.preserve
#print axioms R85BA.rescue
#print axioms R85BA.retrySound
#print axioms R85BA.disjointSlots
#print axioms R85BA.combinedUnique
