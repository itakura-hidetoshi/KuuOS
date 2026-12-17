import R85BF
namespace R85BG
open R85BF
variable {X A Y : Type} (T : A → X → X) (O : X → Y)

abbrev Policy (p : Test A Y) := R85BE.W (fun x q => trace T O x q) (fun q => q = p)

theorem projection (p : Test A Y) (x y : X) (e : (Beh T O).r x y) :
    (Policy T O p).r x y :=
  fun q _ => feedback T O x y e q

theorem intersection (x y : X) :
    (∀ p : Test A Y, (Policy T O p).r x y) ↔ (Beh T O).r x y :=
  ⟨fun h => (adaptiveIff T O x y).mpr (fun p => h p p rfl),
   fun e p => projection T O p x y e⟩

theorem erased (f : Y → A) (k : Y → Test A Y) (x y : X)
    (same : O x = O y)
    (e : (Beh T O).r (T (f (O x)) x) (T (f (O x)) y)) :
    trace T O x (.ask f k) = trace T O y (.ask f k) := by
  simp only [trace, ← same]
  exact congrArg (List.cons (O x)) (feedback T O _ _ e (k (O x)))

def Lost (x y : X) (p : Test A Y) : Prop :=
  (¬ (Beh T O).r x y) ∧ trace T O x p = trace T O y p

theorem noSingleExperiment (b : Y)
    (many : ∃ x y, O x = b ∧ O y = b ∧ ¬ (Beh T O).r x y)
    (block : ∀ a, (∀ x, O x = b → T a x = x) ∨
      ∃ x y, O x = b ∧ O y = b ∧ ¬ (Beh T O).r x y ∧
        (Beh T O).r (T a x) (T a y)) (p : Test A Y) :
    ∃ x y, O x = b ∧ O y = b ∧ Lost T O x y p := by
  induction p with
  | stop =>
    obtain ⟨x,y,h,g,n⟩ := many
    exact ⟨x,y,h,g,n,by simp only [trace,h,g]⟩
  | ask f k ih =>
    rcases block (f b) with idle | merge
    · obtain ⟨x,y,h,g,n,e⟩ := ih b
      refine ⟨x,y,h,g,n,?_⟩
      simp only [trace,h,g,idle x h,idle y g,e]
    · obtain ⟨x,y,h,g,n,e⟩ := merge
      refine ⟨x,y,h,g,n,erased T O f k x y (h.trans g.symm) ?_⟩
      rw [h]
      exact e

theorem noReplay (x y : X) (p : Test A Y) (h : Lost T O x y p) :
    ¬ ∃ D : List Y → List A → Y, ∀ z w, D (trace T O z p) w = out T O z w := by
  rintro ⟨D,e⟩
  apply h.1
  intro w _
  exact (e x w).symm.trans
    ((congrArg (fun s => D s w) h.2).trans (e y w))

theorem sufficientTrace (p : Test A Y) :
    (∀ x y, trace T O x p = trace T O y p → (Beh T O).r x y) ↔
    ∃ D : R85AX.Realized (fun x => trace T O x p) → {_w : List A // True} → Y,
      ∀ x, D (R85AX.record (fun z => trace T O z p) x) =
        R85BE.profile (out T O) (fun _ => True) x :=
  R85BE.imageDecode (out T O) (fun _ => True) (fun x => trace T O x p)

end R85BG
#print axioms R85BG.projection
#print axioms R85BG.intersection
#print axioms R85BG.erased
#print axioms R85BG.noSingleExperiment
#print axioms R85BG.noReplay
#print axioms R85BG.sufficientTrace
