import R85CX
import R85CWSite
open R85CO R85CM
namespace R85CX

theorem noClosedRaw (gate : Raw → Bool) (P : Nat → Raw → Raw → Prop)
    (positive : ∀ n x y, P n x y → 0 < mass x)
    (seed : ∃ x y, P 0 x y ∧ R85CV.Split (move gate) gate 0 x y) :
    ¬ ∀ n x y, P n x y → R85CV.Split (move gate) gate n x y →
      ∃ u v b, P (n+1) u v ∧ move gate u b = x ∧ move gate v b = y ∧ gate u = gate v ∧
        ∀ a, Agree (move gate) gate n (move gate u a) (move gate v a) := by
  classical
  intro liftP
  let good := fun m => ∃ n x y, P n x y ∧ R85CV.Split (move gate) gate n x y ∧ mass x = m
  obtain ⟨x,y,p,s⟩ := seed
  have h : ∃ m, good m := ⟨_,0,x,y,p,s,rfl⟩
  obtain ⟨k,a,b,t,e,r⟩ := Nat.find_spec h
  obtain ⟨u,v,i,g,l,j,o,q⟩ := liftP _ _ _ t e
  have next : R85CV.Split (move gate) gate (k+1) u v := by
    apply (R85CU.siblingIff (move gate) gate u v k).mpr
    refine ⟨o,q,i,?_⟩
    rw [l,j]
    exact e.2
  have least : Nat.find h ≤ mass u := Nat.find_min' h ⟨k+1,u,v,g,next,rfl⟩
  have up := growth gate u i
  rw [l] at up
  have pos := positive _ _ _ g
  omega

theorem varyingSeeds {X A : Type} [Finite A] (step : X → A → X) (out : X → Bool) :
    (¬ Finite (States step out)) ↔ ∀ n, ∃ x y, R85CV.Split step out n x y := by
  constructor
  · intro h n
    by_contra bad
    apply h
    apply (depthIff step out).mpr
    refine ⟨n,?_⟩
    intro x y e
    by_contra k
    exact bad ⟨x,y,e,k⟩
  · exact infiniteBySplits step out

theorem exactFallback (v e limit actual : Nat) (lo : v ≤ actual+e) (hi : actual ≤ v+e) :
    (estimate v e limit).getD (decide (limit < actual)) = decide (limit < actual) := by
  cases h : estimate v e limit with
  | none => rfl
  | some b => exact safe v e limit actual lo hi b h
theorem branchIff (gate : Raw → Bool) (z : Raw) (k : Nat) (on bit : Bool) :
    valid gate z k on bit ↔
    ∃! x, x.skip = k ∧ gate x = on ∧ move gate x bit = z ∧ 0 < mass x := by
  have back : ∀ x : Raw, x.skip = k → gate x = on → move gate x bit = z →
      x = undo z k on bit := by
    intro x s g m
    rw [← m,← g,← s,undoMove]
  constructor
  · intro h
    have s : (undo z k on bit).skip = k := by cases on <;> cases bit <;> rfl
    exact ⟨_,⟨s,h⟩,fun x t => back x t.1 t.2.1 t.2.2.1⟩
  · rintro ⟨x,t,_⟩
    dsimp only [valid]
    rw [← back x t.1 t.2.1 t.2.2.1]
    exact t.2


theorem unboundedIff {X A : Type} [Finite A] (step : X → A → X) (out : X → Bool) :
    (¬ Finite (States step out)) ↔
    ∀ n, ∃ k, n ≤ k ∧ ∃ x y, R85CV.Split step out k x y := by
  constructor
  · intro h n
    exact ⟨n, Nat.le_refl _,(varyingSeeds step out).mp h n⟩
  · intro h fin
    obtain ⟨n,stable⟩ := (depthIff step out).mp fin
    obtain ⟨k,le,x,y,a,b⟩ := h n
    have t : Agree step out n x y := fun w hw => a w (Nat.le_trans hw le)
    have full := (R85CM.stateIff step out x y).mp (stabilizes step out n stable x y t)
    exact b (fun w _ => full w)
#print axioms noClosedRaw
#print axioms varyingSeeds
#print axioms exactFallback
#print axioms branchIff
#print axioms unboundedIff
end R85CX