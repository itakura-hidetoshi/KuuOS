import R85CS
namespace R85CT
variable {X Y Z A : Type}

-- Distinct required answers at a common observation survive every postprocessing.
theorem noGo (f : X → Y) (a : X → A) (x y : X)
    (same : f x = f y) (different : a x ≠ a y) (g : Y → Z) :
    ¬ ∃ d : Z → A, ∀ t, d (g (f t)) = a t := by
  rintro ⟨d,h⟩
  exact different ((h x).symm.trans ((congrArg (d ∘ g) same).trans (h y)))

theorem noInverse (f : X → Y) (x y : X) (same : f x = f y)
    (ne : x ≠ y) (g : Y → Z) : ¬ ∃ r : Z → X, ∀ t, r (g (f t)) = t :=
  noGo f id x y same ne g

-- A total decoder requires an inhabitant away from the image.
theorem descends (f : X → Y) (a : X → A) (fallback : A) :
    (∃ d : Y → A, ∀ x, d (f x) = a x) ↔ ∀ x y, f x = f y → a x = a y := by
  classical
  constructor
  · rintro ⟨d,h⟩ x y e
    exact (h x).symm.trans ((congrArg d e).trans (h y))
  · intro h
    refine ⟨fun y => if t : ∃ x, f x = y then a (Classical.choose t) else fallback, ?_⟩
    intro x
    have t : ∃ z, f z = f x := ⟨x,rfl⟩
    simp only [dif_pos t]
    exact h _ _ (Classical.choose_spec t)

theorem sideInfo (f : X → Y) (a : X → A) (e : X → Z) (fallback : A) :
    (∃ d : Y × Z → A, ∀ x, d (f x,e x) = a x) ↔
      ∀ x y, f x = f y → a x ≠ a y → e x ≠ e y := by
  rw [descends (fun x => (f x,e x)) a fallback]
  constructor
  · exact fun h x y s n eq => n (h x y (Prod.ext s eq))
  · intro h x y eq
    exact Classical.byContradiction (fun n => h x y (congrArg Prod.fst eq) n (congrArg Prod.snd eq))

theorem authority (f : X → Y) (permit : X → Prop) (x y : X)
    (same : f x = f y) (yes : permit x) (revoked : ¬ permit y) (g : Y → Z)
    (allow : Z → Prop) (safe : ∀ t, allow (g (f t)) → permit t) :
    ∃ t, permit t ∧ ¬ allow (g (f t)) := by
  refine ⟨x,yes,?_⟩
  rw [same]
  exact fun h => revoked (safe y h)

theorem activeRule [DecidableEq X] (f : X → Bool) (x y : X) (a b : Nat) (v : Bool)
    (valid : v = f x) (live : Bool) :
    R85CS.recover (fun z : X × Nat => f z.1) (x,a) (y,b) v live = f y := by
  exact R85CS.guarded (fun z : X × Nat => f z.1) (x,a) (y,b) v live valid

theorem noPayback (n base active setup restore : Nat) (h : base ≤ active) :
    ¬ (setup+restore+n*active < n*base) := by
  have := Nat.mul_le_mul_left n h
  omega

theorem stressBound (xs : List (Option (Fin 4)))
    (h : R85CS.replay (.flush 5) xs = true) : xs.length < 32 := by
  have := R85CS.traceLimit xs h
  omega

theorem stuck : R85CS.replay (.held 2) [some 2] = false := by decide
theorem progress : R85CS.replay (.waitFor 2) [none,none,some 0,some 1,some 2,some 3] = true := by decide
#print axioms noGo
#print axioms noInverse
#print axioms descends
#print axioms sideInfo
#print axioms authority
#print axioms activeRule
#print axioms noPayback
#print axioms stressBound
#print axioms stuck
#print axioms progress
end R85CT
