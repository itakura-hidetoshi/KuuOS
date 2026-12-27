import K12
open KanshoK8 KanshoK9 KanshoK10 K11 K11Frontier K12
namespace K12Trace
set_option autoImplicit false
set_option maxHeartbeats 24000000
section Data
variable {X Q A : Type} (read : X → Q → A)
-- No access to the actual unobserved answer in the selection predicate.
def splitAt (pool : X → Prop) (u : Q) :=
  ∃ x y, pool x ∧ pool y ∧ read x u ≠ read y u

theorem selectable (pool : X → Prop) (actual : X) (live : pool actual) (q u : Q) :
    splitAt read (learn read actual pool q) u ↔ active pool read actual q u := by
  rw [generated pool read actual live]
  constructor
  · rintro ⟨x,y,hx,hy,d⟩
    by_cases h : read x u = read actual u
    · exact ⟨y,hy.1,hy.2,fun e => d (h.trans e.symm)⟩
    · exact ⟨x,hx.1,hx.2,h⟩
  · rintro ⟨x,h,e,d⟩
    exact ⟨x,actual,⟨h,e⟩,⟨live,rfl⟩,d⟩

-- An observation log itself supplies the tests and the accepted values.
def consistent (pool : X → Prop) (log : List (Q × A)) (x : X) :=
  pool x ∧ ∀ z ∈ log, read x z.1 = z.2

theorem retired (pool : X → Prop) (log : List (Q × A)) (u : Q) (a : A)
    (seen : (u,a) ∈ log) : ¬ splitAt read (consistent read pool log) u := by
  rintro ⟨x,y,hx,hy,ne⟩
  exact ne ((hx.2 _ seen).trans (hy.2 _ seen).symm)

theorem noTarget (pool : X → Prop) :
    (∀ u, ¬ splitAt read pool u) ↔
      ∀ target : X → Prop, (∀ x y, read x = read y → (target x ↔ target y)) →
        ∀ x y, pool x → pool y → (target x ↔ target y) := by
  constructor
  · intro quiet target h x y a b
    apply h
    funext u
    by_contra d
    exact quiet u ⟨x,y,a,b,d⟩
  · intro all u
    rintro ⟨x,y,a,b,d⟩
    have h := all (fun z => read z u = read y u)
      (fun i j e => by change (read i u = read y u ↔ read j u = read y u); rw [e]) x y a b
    exact d (h.mpr rfl)
end Data

-- Lift the scalar certificate to independent per-event cost vectors.
def plus (x y : Bill) : Bill :=
  ⟨x.inspect+y.inspect,x.retain+y.retain,x.drop+y.drop,x.acquire+y.acquire,
   x.send+y.send,x.act+y.act⟩
def zero : Bill := ⟨0,0,0,0,0,0⟩
variable (z a b p : Bill)
def charge (s r y _t : Bool) :=
  plus (plus z (if s == y then zero else if s then b else a))
    (if y == r then zero else p)

theorem additive (x y : Bill) : price (plus x y) = price x + price y := by
  simp only [price,plus]
  omega

theorem cost (s r y t : Bool) : price (charge z a b p s r y t) =
    price (fee z (price a) (price b) (price p) s r y t) := by
  unfold charge
  rw [additive,additive]
  cases s <;> cases r <;> cases y <;> simp [price,fee,zero] <;> omega

theorem vectorRate (s : Bool) :
    let g := 2*price z + gain (price a) (price b) (price p)
    rate 1 volume requests can update (charge z a b p) 2 s g ∧
      ∀ n, rate 1 volume requests can update (charge z a b p) 2 s n → g ≤ n := by
  let u := price a
  let v := price b
  let w := price p
  refine optimalRate 1 volume requests can update (charge z a b p) 2
    (2*price z + gain u v w) (potential u v w) (strategy u v w) (by decide)
    ?_ ?_ (gain u v w) ?_ s ?_
  · unfold upper
    simp only [cost]
    exact ceiling z u v w
  · unfold lower
    simp only [cost]
    exact floorCost z u v w
  · intro x _
    unfold potential
    split <;> omega
  · cases s <;> decide

open Kuu.F112.Physical KanshoK3
-- A path alone cannot reveal its generating direction. A retained witness
-- permits a second test. false reads the shared path flag, true its direction.
theorem directionDemand (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) :
    let pool := fun b : Bool => l ∈ k8Branches env p [b]
    let test := fun (b q : Bool) => if q then b else false
    active pool test true false true ∧
    ∀ post : List Step → Bool, ¬ ∀ b, pool b → post l = b := by
  intro pool test
  refine ⟨(selectable test pool true h false true).mp ?_,routeNoGo env p l h⟩
  obtain ⟨i,j,d,a0,b0⟩ := c60Direction env p l h
  exact ⟨i,j,⟨a0,rfl⟩,⟨b0,rfl⟩,d⟩
end K12Trace

#print axioms K12Trace.selectable
#print axioms K12Trace.retired
#print axioms K12Trace.noTarget
#print axioms K12Trace.additive
#print axioms K12Trace.cost
#print axioms K12Trace.vectorRate
#print axioms K12Trace.directionDemand
