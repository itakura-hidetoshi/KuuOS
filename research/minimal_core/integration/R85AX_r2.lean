import Init
namespace R85AX

variable {W L V E : Type}

def Identifies (log : W → L) (target : W → V) : Prop :=
  ∀ x y, log x = log y → target x = target y

abbrev Realized (log : W → L) := {l : L // ∃ x, log x = l}

def record (log : W → L) (x : W) : Realized log :=
  ⟨log x, x, rfl⟩

theorem realizedFactor (log : W → L) (t : W → V) :
    Identifies log t ↔ ∃ f : Realized log → V, ∀ x, f (record log x) = t x := by
  constructor
  · intro h
    refine ⟨fun l => t (Classical.choose l.property), ?_⟩
    intro x
    exact h _ x (Classical.choose_spec (record log x).property)
  · rintro ⟨f, hf⟩ x y he
    have e : record log x = record log y := Subtype.ext he
    exact (hf x).symm.trans ((congrArg f e).trans (hf y))

theorem totalFactor (log : W → L) (t : W → V) (fallback : V) :
    Identifies log t ↔ ∃ f : L → V, ∀ x, f (log x) = t x := by
  classical
  constructor
  · intro h
    obtain ⟨g, hg⟩ := (realizedFactor log t).mp h
    refine ⟨fun l => if a : ∃ x, log x = l then g ⟨l, a⟩ else fallback, ?_⟩
    intro x
    change (if a : ∃ y, log y = log x then g ⟨log x, a⟩ else fallback) = t x
    rw [dif_pos (show ∃ y, log y = log x from ⟨x, rfl⟩)]
    exact hg x
  · rintro ⟨f, hf⟩ x y he
    exact (hf x).symm.trans ((congrArg f he).trans (hf y))

theorem emptyBoundary :
    Identifies (fun _ : Empty => ()) (fun x : Empty => x) ∧
    ¬ (∃ f : Unit → Empty, ∀ x : Empty, f () = x) := by
  constructor
  · intro x
    exact Empty.elim x
  · rintro ⟨f, _⟩
    exact Empty.elim (f ())

theorem twins {log : W → L} {t : W → V} {x y : W}
    (same : log x = log y) (different : t x ≠ t y) : ¬ Identifies log t :=
  fun h => different (h x y same)

theorem postprocess {log : W → L} {t : W → V} (g : L → E)
    (h : ¬ Identifies log t) : ¬ Identifies (fun x => g (log x)) t :=
  fun k => h (fun x y e => k x y (congrArg g e))

theorem sufficient {log : W → L} {t : W → V} (g : L → E)
    (recover : Identifies (fun x => g (log x)) log)
    (h : Identifies log t) : Identifies (fun x => g (log x)) t :=
  fun x y e => h x y (recover x y e)

theorem extraTest (log : W → L) (t : W → V) (extra : W → E) :
    Identifies (fun x => (log x, extra x)) t ↔
    ∀ x y, log x = log y → t x ≠ t y → extra x ≠ extra y := by
  constructor
  · intro h x y e n a
    exact n (h x y (Prod.ext e a))
  · intro h x y e
    exact Classical.byContradiction (fun n =>
      h x y (congrArg Prod.fst e) n (congrArg Prod.snd e))

theorem retirementNecessary {remaining : W → E} {t : W → V}
    (f : E → V) (hf : ∀ x, f (remaining x) = t x) : Identifies remaining t :=
  fun x y e => (hf x).symm.trans ((congrArg f e).trans (hf y))

theorem playback {trace : W → L} {origin : W → V} {a b : W}
    (e : trace a = trace b) (n : origin a ≠ origin b) (g : L → E) :
    ¬ Identifies (fun w => g (trace w)) origin :=
  postprocess g (twins e n)

theorem twoWorld :
    (¬ Identifies (fun _ : Bool => true) (fun x => x)) ∧
    Identifies (fun x : Bool => (true, x)) (fun x => x) := by
  constructor
  · intro h
    have bad : false = true := h false true rfl
    cases bad
  · intro x y e
    exact congrArg Prod.snd e

end R85AX
#print axioms R85AX.realizedFactor
#print axioms R85AX.totalFactor
#print axioms R85AX.emptyBoundary
#print axioms R85AX.twins
#print axioms R85AX.postprocess
#print axioms R85AX.sufficient
#print axioms R85AX.extraTest
#print axioms R85AX.retirementNecessary
#print axioms R85AX.playback
#print axioms R85AX.twoWorld
