import Init
namespace R85AZ

variable {W L V A B I : Type}

def Exact (log : W → L) (target : W → V) : Prop :=
  ∀ x y, log x = log y → target x = target y

def Joint (log : W → L) (reply : W → A) (w : W) := (log w, reply w)

theorem blocked {log : W → L} {t : W → V} {x y : W}
    (e : log x = log y) (d : t x ≠ t y) (f : L → A) :
    ¬ Exact (Joint log (fun w => f (log w))) t :=
  fun h => d (h x y (Prod.ext e (congrArg f e)))

theorem separation (log : W → L) (t : W → V) (r : W → A) :
    Exact (Joint log r) t ↔ ∀ x y, log x = log y → t x ≠ t y → r x ≠ r y := by
  constructor
  · intro h x y e d a
    exact d (h x y (Prod.ext e a))
  · intro h x y e
    exact Classical.byContradiction (fun d =>
      h x y (congrArg Prod.fst e) d (congrArg Prod.snd e))

theorem faithfulTransfer {log : W → L} {t : W → V} {old : W → A} {fresh : W → B}
    (decode : L → B → A) (faithful : ∀ w, decode (log w) (fresh w) = old w)
    (h : Exact (Joint log old) t) : Exact (Joint log fresh) t := by
  intro x y he
  have e : log x = log y := congrArg Prod.fst he
  have a : fresh x = fresh y := congrArg Prod.snd he
  have b : old x = old y := by
    rw [← faithful x, ← faithful y, e, a]
  exact h x y (Prod.ext e b)

theorem replay {view : W → L} {origin : W → I} {x y : W}
    (same : view x = view y) (different : origin x ≠ origin y) :
    ¬ Exact view origin :=
  fun h => different (h x y same)

theorem exclusive {grant : I → Option I} {owner x y : I}
    (a : grant owner = some x) (b : grant owner = some y) : x = y :=
  Option.some.inj (a.symm.trans b)

theorem noGrant {log : W → L} {reply : W → Option A} {t : W → V}
    (f : L → Option A → Option V)
    (sound : ∀ w v, f (log w) (reply w) = some v → t w = v)
    {x y : W} (e : log x = log y) (d : t x ≠ t y)
    (u : reply x = none) (v : reply y = none) : f (log x) none = none := by
  cases h : f (log x) none with
  | none => rfl
  | some z =>
    have a : f (log x) (reply x) = some z := by rw [u]; exact h
    have b : f (log y) (reply y) = some z := by rw [v, ← e]; exact h
    exact False.elim (d ((sound x z a).trans (sound y z b).symm))

theorem splitWitness {log : W → L} {reply : W → A} {t : W → V}
    (h : Exact (Joint log reply) t) {x y : W}
    (same : log x = log y) (d : t x ≠ t y) : reply x ≠ reply y :=
  (separation log t reply).mp h x y same d

end R85AZ
#print axioms R85AZ.blocked
#print axioms R85AZ.separation
#print axioms R85AZ.faithfulTransfer
#print axioms R85AZ.replay
#print axioms R85AZ.exclusive
#print axioms R85AZ.noGrant
#print axioms R85AZ.splitWitness
