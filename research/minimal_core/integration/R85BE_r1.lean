import R85AX
import R85BD

namespace R85BE
open R85AX WCore
variable {X A Y M : Type} (R : X → A → Y) (B : A → Prop)

def profile (x : X) (a : Subtype B) := R x a.val

def W : Setoid X where
  r x y := ∀ a, B a → R x a = R y a
  iseqv := ⟨fun _ _ _ => rfl, fun h a b => (h a b).symm,
    fun h k a b => (h a b).trans (k a b)⟩

theorem kernel (x y : X) :
    (W R B).r x y ↔ profile R B x = profile R B y :=
  ⟨fun h => funext fun a => h a.val a.property,
   fun h a b => congrFun h ⟨a,b⟩⟩

theorem empty (x y : X) : (W R (fun _ => False)).r x y :=
  fun _ h => False.elim h

theorem current (O : X → Y) (T : A → X → X) (a : A) (b : B a)
    (e : ∀ x, T a x = x) (x y : X)
    (h : (W (fun z u => O (T u z)) B).r x y) : O x = O y :=
  (congrArg O (e x)).symm.trans ((h a b).trans (congrArg O (e y)))

theorem forget {C : A → Prop} (i : ∀ a, B a → C a) (x y : X)
    (h : (W R C).r x y) : (W R B).r x y :=
  fun a b => h a (i a b)

def project {C : A → Prop} (i : ∀ a, B a → C a) :
    Quotient (W R C) → Quotient (W R B) :=
  presentationDescend (W R C) (Quotient.mk (W R B))
    (fun x y h => Quotient.sound (forget R B i x y h))

theorem projectId (z : Quotient (W R B)) :
    project R B (C := B) (fun _ h => h) z = z :=
  Quotient.inductionOn z (fun _ => rfl)

theorem projectComp {C D : A → Prop} (i : ∀ a, B a → C a)
    (j : ∀ a, C a → D a) (z : Quotient (W R D)) :
    project R B (C := D) (fun a h => j a (i a h)) z =
    project R B i (project R C j z) :=
  Quotient.inductionOn z (fun _ => rfl)

theorem localCriterion {I L V : Type} (U : I → L → Prop) (s : X → I → L → V)
    (cover : ∀ l, ∃ i, U i l) (g : X → L → V)
    (r : ∀ x, R85BC.Restricts U (s x) (g x)) :
    HasPresentationQuotientFactorization (W R B) g ↔
      ∀ x y, profile R B x = profile R B y →
        ∀ i l, U i l → s x i l = s y i l := by
  rw [R85BD.factor (W R B) U s cover g r]
  exact ⟨fun h x y e => h x y ((kernel R B x y).mpr e),
    fun h x y e => h x y ((kernel R B x y).mp e)⟩

theorem universal (f : X → M) (h : ∀ x y, profile R B x = profile R B y → f x = f y) :
    ∃ F : Quotient (W R B) → M, (∀ x, F (Quotient.mk (W R B) x) = f x) ∧
      ∀ G : Quotient (W R B) → M, (∀ x, G (Quotient.mk (W R B) x) = f x) → G = F := by
  have t : IsPresentationInvariant (W R B) f := fun x y e => h x y ((kernel R B x y).mp e)
  exact ⟨presentationDescend _ f t, fun _ => rfl, presentationDescend_unique _ f t⟩

theorem imageDecode (s : X → M) :
    (∀ x y, s x = s y → (W R B).r x y) ↔
    ∃ D : Realized s → Subtype B → Y, ∀ x, D (record s x) = profile R B x := by
  rw [← realizedFactor s (profile R B)]
  exact ⟨fun h x y e => (kernel R B x y).mp (h x y e),
    fun h x y e => (kernel R B x y).mpr (h x y e)⟩

theorem totalDecode (s : X → M) (fallback : A → Y) :
    (∀ x y, s x = s y → ∀ a, R x a = R y a) ↔
    ∃ D : M → A → Y, ∀ x a, D (s x) a = R x a := by
  constructor
  · intro h
    obtain ⟨D,e⟩ := (totalFactor s R fallback).mp (fun x y k => funext (h x y k))
    exact ⟨D, fun x a => congrFun (e x) a⟩
  · rintro ⟨D,e⟩ x y k a
    exact (e x a).symm.trans ((congrArg (fun m => D m a) k).trans (e y a))

theorem noGo (s : X → M) (x y : X) (a : A) (e : s x = s y) (n : R x a ≠ R y a) :
    ¬ ∃ D : M → A → Y, ∀ z u, D (s z) u = R z u := by
  rintro ⟨D,h⟩
  exact twins (t := fun z => R z a) e n
    ((totalFactor s (fun z => R z a) (R x a)).mpr ⟨fun m => D m a, fun z => h z a⟩)

theorem codeBound (s : X → M) (h : ∀ x y, s x = s y → (W R B).r x y) :
    ∃ code : Quotient (W R B) → Realized s, ∀ x y, code x = code y → x = y := by
  have rep : ∀ z : Quotient (W R B), ∃ x, Quotient.mk (W R B) x = z :=
    fun z => Quotient.inductionOn z (fun x => ⟨x,rfl⟩)
  refine ⟨fun z => record s (Classical.choose (rep z)), ?_⟩
  intro x y e
  exact (Classical.choose_spec (rep x)).symm.trans
    ((Quotient.sound (h (Classical.choose (rep x)) (Classical.choose (rep y)) (congrArg (fun m : Realized s => m.val) e))).trans (Classical.choose_spec (rep y)))

def served (g : X → Option A) (x : X) := g x ≠ none
def live (g : X → Option A) (a : A) (x : X) := served g x ∧ g x ≠ some a

theorem recover (g : X → Option A) (a : A) (x : X) :
    g x = some a ↔ served g x ∧ ¬ live g a x := by
  constructor
  · intro e
    exact ⟨by unfold served; rw [e]; exact nofun, fun h => h.2 e⟩
  · rintro ⟨s,n⟩
    exact Classical.byContradiction (fun h => n ⟨s,h⟩)

theorem stable (T : A → X → X) (a : A)
    (closed : ∀ b, B b → ∃ c, B c ∧ ∀ x, R (T a x) b = R x c)
    (x y : X) (e : (W R B).r x y) : (W R B).r (T a x) (T a y) := by
  intro b hb
  obtain ⟨c,k,t⟩ := closed b hb
  exact (t x).trans ((e c k).trans (t y).symm)

def probe (x : Nat) (b : Bool) := decide ((if b then x+1 else x) ≥ 3)

theorem oneStep :
    (W probe (fun _ => True)).r 0 1 ∧ ¬ (W probe (fun _ => True)).r (0+1) (1+1) := by
  constructor
  · intro b _
    cases b <;> rfl
  · intro h
    have e : false = true := h true trivial
    cases e

def leftPlan : List Nat := [1,6,3,4,6,6]
def rightPlan : List Nat := [5,6,1,4,6,6]
def summary (g : List Nat) :=
  (g.map (fun p => p != 6), (g.zipIdx.map (fun t => if t.1 == 6 || t.1 == t.2 then 0 else 1)).sum)
def survive (g : List Nat) (a : Nat) := g.map (fun p => p != 6 && p != a)

theorem six :
    summary leftPlan = ([true,false,true,true,false,false],3) ∧
    survive leftPlan 1 = [false,false,true,true,false,false] ∧
    survive rightPlan 1 = [true,false,false,true,false,false] ∧
    ¬ ∃ D : (List Bool × Nat) → Nat → List Bool,
      ∀ z : Bool, ∀ a, D (summary (if z then leftPlan else rightPlan)) a =
        survive (if z then leftPlan else rightPlan) a := by
  refine ⟨rfl,rfl,rfl,?_⟩
  let plan := fun z : Bool => if z then leftPlan else rightPlan
  exact noGo (fun z => survive (plan z)) (fun z => summary (plan z)) true false 1 rfl (by change survive leftPlan 1 ≠ survive rightPlan 1; decide)

end R85BE
#print axioms R85BE.kernel
#print axioms R85BE.empty
#print axioms R85BE.current
#print axioms R85BE.forget
#print axioms R85BE.projectId
#print axioms R85BE.projectComp
#print axioms R85BE.localCriterion
#print axioms R85BE.universal
#print axioms R85BE.imageDecode
#print axioms R85BE.totalDecode
#print axioms R85BE.noGo
#print axioms R85BE.codeBound
#print axioms R85BE.recover
#print axioms R85BE.stable
#print axioms R85BE.oneStep
#print axioms R85BE.six
