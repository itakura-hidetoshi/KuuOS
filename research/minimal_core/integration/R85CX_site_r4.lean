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

section Bound
variable {X A : Type} (step : X → A → X) (out : X → Bool)
def Pack (d m : Nat) :=
  ∃ p : Fin m → X, ∀ i j, Agree step out d (p i) (p j) → i = j

theorem expand {d m : Nat} {x y : X} (s : R85CV.Split step out d x y)
    (p : Pack step out d m) : Pack step out (d+1) (m+1) := by
  obtain ⟨f,sep⟩ := p
  have fresh : ∃ z, ∀ i, ¬ Agree step out (d+1) z (f i) := by
    by_contra bad
    have near : ∀ z, ∃ i, Agree step out (d+1) z (f i) := by
      intro z
      by_contra h
      exact bad ⟨z,fun i e => h ⟨i,e⟩⟩
    obtain ⟨i,a⟩ := near x
    obtain ⟨j,b⟩ := near y
    have same : i = j := by
      apply sep
      intro w hw
      have l := Nat.le_succ_of_le hw
      exact (a w l).symm.trans ((s.1 w hw).trans (b w l))
    subst j
    exact s.2 (fun w l => (a w l).trans (b w l).symm)
  obtain ⟨z,h⟩ := fresh
  let g : Fin (m+1) → X := Fin.cases z f
  have g0 : g 0 = z := rfl
  have gs : ∀ i, g (Fin.succ i) = f i := by intro i; simp [g]
  refine ⟨g,?_⟩
  intro i j
  induction i using Fin.cases with
  | zero =>
    induction j using Fin.cases with
    | zero => exact fun _ => rfl
    | succ j =>
      rw [g0,gs]
      exact fun e => False.elim (h j e)
  | succ i =>
    induction j using Fin.cases with
    | zero =>
      rw [gs,g0]
      exact fun e => False.elim (h i (fun w hw => (e w hw).symm))
    | succ j =>
      rw [gs,gs]
      intro e
      exact congrArg Fin.succ (sep i j (fun w hw => e w (Nat.le_succ_of_le hw)))

theorem splitPack (d : Nat) (x y : X) (s : R85CV.Split step out d x y) :
    Pack step out (d+1) (d+3) := by
  induction d generalizing x y with
  | zero =>
    apply expand step out s
    have ex : ∃ z, out z ≠ out x := by
      by_contra n
      have all : ∀ a, out a = out x := fun a =>
        Classical.byContradiction (fun h => n ⟨a,h⟩)
      exact s.2 (fun w _ => (all (w.foldl step x)).trans (all (w.foldl step y)).symm)
    obtain ⟨z,n⟩ := ex
    refine ⟨fun i => if i.val = 0 then x else z,?_⟩
    intro i j e
    have a := e [] (Nat.zero_le _)
    simp only [R85CL.trace,List.foldl_nil] at a
    split at a <;> split at a
    · omega
    · exact False.elim (n a.symm)
    · exact False.elim (n a)
    · omega
  | succ d ih =>
    obtain ⟨_,all,b,n⟩ := (R85CU.siblingIff step out x y d).mp s
    exact expand step out s (ih (step x b) (step y b) ⟨all b,n⟩)

theorem memoryFloor {d : Nat} {x y : X} (s : R85CV.Split step out d x y)
    (m : Nat) (save : X → Fin m)
    (decode : Fin m → List A → Bool)
    (ok : ∀ z (w : List A), w.length ≤ d+1 → decode (save z) w = R85CL.trace step out z w) :
    d+3 ≤ m := by
  obtain ⟨p,h⟩ := splitPack step out d x y s
  have inj : Function.Injective (fun i => save (p i)) := by
    intro i j eq
    apply h
    intro w l
    exact (ok (p i) w l).symm.trans ((congrArg (fun a => decode a w) eq).trans (ok (p j) w l))
  simpa using Fintype.card_le_of_injective _ inj
end Bound


section Tree
variable {X A : Type}
inductive Certified (step : X → A → X) (out : X → Bool) (limit : Nat) :
    (X → Prop) → Nat → Prop where
  | leaf {P : X → Prop} : (∃ x, P x) → Certified step out limit P 1
  | node {P : X → Prop} {m n : Nat} (w : List A) (hw : w.length ≤ limit)
      (l : Certified step out limit (fun x => P x ∧ R85CL.trace step out x w = false) m)
      (r : Certified step out limit (fun x => P x ∧ R85CL.trace step out x w = true) n) :
      Certified step out limit P (m+n)

theorem leafFloor (step : X → A → X) (out : X → Bool) (limit : Nat)
    (cap : Nat) (save : X → Fin cap) (decode : Fin cap → List A → Bool)
    (ok : ∀ x (w : List A), w.length ≤ limit → decode (save x) w = R85CL.trace step out x w)
    {P : X → Prop} {size : Nat} (cert : Certified step out limit P size) :
    size ≤ cap := by
  classical
  let codes := fun U : X → Prop =>
    Finset.univ.filter (fun v : Fin cap => ∃ x, U x ∧ save x = v)
  have mem : ∀ U v, v ∈ codes U ↔ ∃ x, U x ∧ save x = v := by
    intros
    simp [codes]
  have bound : size ≤ (codes P).card := by
    induction cert with
    | @leaf U h =>
      obtain ⟨x,hx⟩ := h
      exact Finset.card_pos.mpr ⟨save x,(mem _ _).mpr ⟨x,hx,rfl⟩⟩
    | @node U m n w hw l r ih jh =>
      let L := codes (fun x => U x ∧ R85CL.trace step out x w = false)
      let R := codes (fun x => U x ∧ R85CL.trace step out x w = true)
      have dis : Disjoint L R := by
        apply Finset.disjoint_left.mpr
        intro v a b
        obtain ⟨x,⟨_,hx⟩,ex⟩ := (mem _ _).mp a
        obtain ⟨y,⟨_,hy⟩,ey⟩ := (mem _ _).mp b
        have e := congrArg (fun k => decode k w) (ex.trans ey.symm)
        change decode (save x) w = decode (save y) w at e
        rw [ok x w hw,ok y w hw,hx,hy] at e
        contradiction
      have sub : L ∪ R ⊆ codes U := by
        intro v a
        apply (mem _ _).mpr
        rcases Finset.mem_union.mp a with b|b
        · obtain ⟨x,hx,e⟩ := (mem _ _).mp b
          exact ⟨x,hx.1,e⟩
        · obtain ⟨x,hx,e⟩ := (mem _ _).mp b
          exact ⟨x,hx.1,e⟩
      have d := Finset.card_le_card sub
      rw [Finset.card_union_of_disjoint dis] at d
      exact Nat.le_trans (Nat.add_le_add ih jh) d
  exact Nat.le_trans bound (by simpa using Finset.card_le_univ (codes P))
end Tree

#print axioms noClosedRaw
#print axioms varyingSeeds
#print axioms exactFallback
#print axioms branchIff
#print axioms unboundedIff
#print axioms expand
#print axioms splitPack
#print axioms memoryFloor
#print axioms leafFloor
end R85CX