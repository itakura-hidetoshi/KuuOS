import K13Service
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace K13 K13Service
namespace K14
set_option autoImplicit false
set_option maxHeartbeats 24000000

inductive Test (Y : Type) where
  | token (v : Y)
  | both (a b : Test Y)
  | negate (a : Test Y)
  | step (a : Test Y)

section Modal
variable {X Y : Type} (read : X → Y) (edge : X → X → Prop)
def evalT : Test Y → X → Prop
  | .token v, x => read x = v
  | .both a b, x => evalT a x ∧ evalT b x
  | .negate a, x => ¬ evalT a x
  | .step a, x => ∃ z, edge x z ∧ evalT a z

def agree (x y : X) := ∀ t, evalT read edge t x ↔ evalT read edge t y
def bisim (R : X → X → Prop) := ∀ x y, R x y →
  read x = read y ∧
  (∀ z, edge x z → ∃ w, edge y w ∧ R z w) ∧
  (∀ w, edge y w → ∃ z, edge x z ∧ R z w)
def finiteNext := ∀ x, ∃ xs : List X, ∀ z, edge x z ↔ z ∈ xs

theorem invariant (R : X → X → Prop) (h : bisim read edge R) (x y : X) (r : R x y) :
    agree read edge x y := by
  intro t
  induction t generalizing x y with
  | token v =>
    change read x = v ↔ read y = v
    rw [(h x y r).1]
  | both a b i j => exact and_congr (i x y r) (j x y r)
  | negate a i => exact not_congr (i x y r)
  | step a i =>
    constructor
    · rintro ⟨z,e,q⟩
      obtain ⟨w,f,s⟩ := (h x y r).2.1 z e
      exact ⟨w,f,(i z w s).mp q⟩
    · rintro ⟨w,e,q⟩
      obtain ⟨z,f,s⟩ := (h x y r).2.2 w e
      exact ⟨z,f,(i z w s).mpr q⟩

theorem orient (x y : X) (ne : ¬ agree read edge x y) :
    ∃ t, evalT read edge t x ∧ ¬ evalT read edge t y := by
  by_contra none
  apply ne
  intro t
  constructor
  · intro a
    by_contra b
    exact none ⟨t,a,b⟩
  · intro b
    by_contra a
    exact none ⟨.negate t,a,fun off => off b⟩

theorem collect (x : X) (ys : List X) (ne : ∀ y ∈ ys, ¬ agree read edge x y) :
    ∃ t, evalT read edge t x ∧ ∀ y ∈ ys, ¬ evalT read edge t y := by
  induction ys with
  | nil => exact ⟨.token (read x),rfl,by simp⟩
  | cons a l ih =>
    obtain ⟨p,px,pa⟩ := orient read edge x a (ne a (by simp))
    obtain ⟨q,qx,ql⟩ := ih (fun y hy => ne y (List.mem_cons_of_mem _ hy))
    refine ⟨.both p q,⟨px,qx⟩,?_⟩
    intro y h k
    rcases List.mem_cons.mp h with e|m
    · subst y
      exact pa k.1
    · exact ql y m k.2

theorem nextMatch (fin : finiteNext edge) (x y : X) (same : agree read edge x y)
    (z : X) (e : edge x z) : ∃ w, edge y w ∧ agree read edge z w := by
  by_contra no
  obtain ⟨ys,list⟩ := fin y
  obtain ⟨t,h,off⟩ := collect read edge z ys (fun w hw r => no ⟨w,(list w).mpr hw,r⟩)
  obtain ⟨w,a,b⟩ := (same (.step t)).mp ⟨z,e,h⟩
  exact off w ((list w).mp a) b

theorem complete (fin : finiteNext edge) : bisim read edge (agree read edge) := by
  intro x y h
  refine ⟨(h (.token (read y))).mpr rfl,nextMatch read edge fin x y h,?_⟩
  intro w f
  obtain ⟨z,e,k⟩ := nextMatch read edge fin y x (fun t => (h t).symm) w f
  exact ⟨z,e,fun t => (k t).symm⟩

theorem characterization (fin : finiteNext edge) (x y : X) :
    agree read edge x y ↔ ∃ R, bisim read edge R ∧ R x y :=
  ⟨fun h => ⟨_,complete read edge fin,h⟩,fun ⟨R,h,r⟩ => invariant read edge R h x y r⟩

theorem born (fin : finiteNext edge) (x y : X)
    (ne : ¬ ∃ R, bisim read edge R ∧ R x y) :
    ∃ t, splitAt (fun w u => evalT read edge u w) (fun w => w=x ∨ w=y) t := by
  obtain ⟨t,h,k⟩ := orient read edge x y (fun r => ne ((characterization read edge fin x y).mp r))
  exact ⟨t,x,y,Or.inl rfl,Or.inr rfl,fun eq => k (Eq.mp eq h)⟩
end Modal

open Kuu.F112.Physical KanshoK3
theorem route (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (read : List Step → Nat)
    (edge : List Step → List Step → Prop) (test : Test Nat)
    (post : Prop → Bool) :
    ¬ ∀ b, l ∈ k8Branches env p [b] → post (evalT read edge test l) = b :=
  (directionDemand env p l h).2 (fun w => post (evalT read edge test w))
end K14

#print axioms K14.invariant
#print axioms K14.orient
#print axioms K14.collect
#print axioms K14.nextMatch
#print axioms K14.complete
#print axioms K14.characterization
#print axioms K14.born
#print axioms K14.route
