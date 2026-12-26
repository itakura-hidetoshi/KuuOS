import KanshoK7
open KanshoK5 KanshoK6 Kuu.F112.Physical
namespace KanshoK8
set_option autoImplicit false
set_option maxHeartbeats 12000000
noncomputable section

section Emerging
variable {X Y : Type} (view : X → Y) (edge : X → X → Prop)
def enabled (x : X) := ∃ y, edge x y ∨ edge y x
abbrev Token := {v : Y // ∃ x, enabled edge x ∧ view x = v}
def rule (v w : Y) := ∃ x y, edge x y ∧ view x = v ∧ view y = w

theorem grounded (v w : Y) (e : rule view edge v w) :
    (∃ x, enabled edge x ∧ view x = v) ∧ ∃ y, enabled edge y ∧ view y = w := by
  obtain ⟨x,y,h,i,j⟩ := e
  exact ⟨⟨x,⟨y,Or.inl h⟩,i⟩,y,⟨x,Or.inr h⟩,j⟩

def future : Nat → X → List Y → Prop
  | 0, x, l => enabled edge x ∧ l = [view x]
  | n+1, x, l => ∃ y t, edge x y ∧ future n y t ∧ l = view x :: t

def motive (n : Nat) (l : List Y) :=
  ∃ x y, enabled edge x ∧ enabled edge y ∧ view x = view y ∧
    future view edge n x l ∧ ¬ future view edge n y l

abbrev Goal (n : Nat) := {l // motive view edge n l}
def answer (n : Nat) (x : X) (g : Goal view edge n) := future view edge n x g.val

theorem beyondImmediate (l : List Y) : ¬ motive view edge 0 l := by
  rintro ⟨x,y,_,hy,h,hx,off⟩
  exact off ⟨hy,hx.2.trans (congrArg (fun z => [z]) h)⟩

theorem noExternalGoal (n : Nat) (g : Goal view edge n) :
    ∃ x y, view x = view y ∧ answer view edge n x g ∧ ¬ answer view edge n y g := by
  obtain ⟨x,y,_,_,e,h,k⟩ := g.property
  exact ⟨x,y,e,h,k⟩

theorem enough (n : Nat) (x y : X) (hx : enabled edge x) (hy : enabled edge y)
    (same : view x = view y) :
    (∀ g, answer view edge n x g ↔ answer view edge n y g) ↔
      ∀ l, future view edge n x l ↔ future view edge n y l := by
  constructor
  · intro h l
    constructor
    · intro a
      by_contra b
      exact b ((h ⟨l,x,y,hx,hy,same,a,b⟩).mp a)
    · intro b
      by_contra a
      exact a ((h ⟨l,y,x,hy,hx,same.symm,b,a⟩).mpr b)
  · exact fun h g => h g.val

theorem noPost (n : Nat) (g : Goal view edge n) {Z : Type} (post : Y → Z) :
    ¬ ∃ dec : Z → Prop, ∀ x, dec (post (view x)) = answer view edge n x g := by
  obtain ⟨x,y,e,h,k⟩ := noExternalGoal view edge n g
  exact R85CT.noGo view (fun x => answer view edge n x g) x y e (fun eq => k (eq ▸ h)) post

theorem expand (n : Nat) (x : X) (l : List Y) (h : future view edge (n+1) x l) :
    ∃ y t, rule view edge (view x) (view y) ∧ future view edge n y t ∧ l = view x :: t := by
  obtain ⟨y,t,e,u,d⟩ := h
  exact ⟨y,t,⟨x,y,e,rfl,rfl⟩,u,d⟩
end Emerging

section Actual
variable (s : KanshoK3.Env) (r : Polygon)
def grows (x y : KanshoK4.Paths s r) :=
  ∃ t : KanshoK3.Paths s r, y.val = x.val ++ KanshoK4.three t.val

theorem hasExtension (x : KanshoK4.Paths s r) (t : KanshoK3.Paths s r) :
    ∃ y, grows s r x y := by
  have h := KanshoK4.triangleValid s r t
  have on := x.property.2
  have live := h.2
  have ok : KanshoK4.up s (x.val ++ KanshoK4.three t.val) = true := by
    unfold KanshoK4.up at on live ⊢
    simp only [List.all_append,on,live,Bool.true_and]
  have j := KanshoK4.joinAppend r r r _ _ x.property.1.2 h.1.2
  exact ⟨⟨_,⟨by simp [KanshoK4.three],j⟩,ok⟩,t,rfl⟩

theorem longer (x y : KanshoK4.Paths s r) (h : grows s r x y) :
    y.val.length = x.val.length + 3 := by
  obtain ⟨t,h⟩ := h
  rw [h,List.length_append]
  rfl
end Actual

section Population
variable {I S : Type} (f : S → S) (x : S) (pop : S → I → Prop)
def bornAt (n : Nat) (i : I) := ¬ pop (run f x n) i ∧ pop (run f x (n+1)) i
def goneAt (n : Nat) (i : I) := pop (run f x n) i ∧ ¬ pop (run f x (n+1)) i

theorem census (n : Nat) :
    pop (run f x (n+1)) = pop (run f x n) ↔
      ∀ i, ¬ bornAt f x pop n i ∧ ¬ goneAt f x pop n i := by
  constructor
  · intro h i
    unfold bornAt goneAt
    rw [h]
    exact ⟨fun a => a.1 a.2,fun a => a.2 a.1⟩
  · intro h
    funext i
    exact propext ⟨fun a => by by_contra e; exact (h i).1 ⟨e,a⟩,
      fun a => by by_contra e; exact (h i).2 ⟨a,e⟩⟩

theorem stablePopulation (R : S → Nat)
    (drop : ∀ n, f (run f x n) ≠ run f x n → R (run f x (n+1)) < R (run f x n)) :
    ∃ n, ∀ k i, ¬ bornAt f x pop (n+k) i ∧ ¬ goneAt f x pop (n+k) i := by
  obtain ⟨n,h⟩ := (KanshoK7.rankIff f x).mpr ⟨R,drop⟩
  refine ⟨n,fun k => (census f x pop (n+k)).mp ?_⟩
  rw [Nat.add_assoc,after f x n (k+1),after f x n k,settled f _ h,settled f _ h]

def rotating (n i : Nat) := n = i
theorem growth (n : Nat) : run Nat.succ 0 n = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih]

theorem continual (n : Nat) :
    bornAt Nat.succ 0 rotating n (n+1) ∧ goneAt Nat.succ 0 rotating n n := by
  simp only [bornAt,goneAt,rotating,growth]
  omega

theorem locallyGone (i : Nat) : ∀ n, i < n → ¬ rotating (run Nat.succ 0 n) i := by
  intro n lt
  rw [growth]
  exact Nat.ne_of_gt lt

theorem finiteWindow (ids : List Nat) :
    ∃ n, ∀ k i, i ∈ ids → ¬ rotating (run Nat.succ 0 (n+k)) i := by
  induction ids with
  | nil => exact ⟨0,by simp⟩
  | cons i ids ih =>
    obtain ⟨n,h⟩ := ih
    refine ⟨n+i+1,?_⟩
    intro k j hj
    rcases List.mem_cons.mp hj with rfl|mem
    · exact locallyGone _ _ (by omega)
    · rw [show n+i+1+k = n+(i+1+k) by omega]
      exact h _ _ mem
end Population
end
end KanshoK8

#print axioms KanshoK8.grounded
#print axioms KanshoK8.beyondImmediate
#print axioms KanshoK8.noExternalGoal
#print axioms KanshoK8.enough
#print axioms KanshoK8.noPost
#print axioms KanshoK8.expand
#print axioms KanshoK8.hasExtension
#print axioms KanshoK8.longer
#print axioms KanshoK8.census
#print axioms KanshoK8.stablePopulation
#print axioms KanshoK8.growth
#print axioms KanshoK8.continual
#print axioms KanshoK8.locallyGone
#print axioms KanshoK8.finiteWindow
