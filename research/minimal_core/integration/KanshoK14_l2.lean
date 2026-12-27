import K13Service
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace K13 K13Service
namespace K14
set_option autoImplicit false
set_option maxHeartbeats 24000000

section Operation
variable {X Y : Type} (read : X → Y) (edge : X → X → Prop)
-- The parameter of a new test is an observed response of a live successor.
def extension (x : X) (b : Y) := ∃ y, edge x y ∧ read y = b
def emit (x y : X) (b : Y) := read x = read y ∧ enabled edge y ∧
  extension read edge x b ∧ ¬ extension read edge y b

theorem source (x y : X) (b : Y) (h : emit read edge x y b) :
    ∃ z, edge x z ∧ read z = b ∧ rule read edge (read x) b ∧
      ¬ compress read edge 1 [read x,b] := by
  obtain ⟨e,hy,⟨z,a,hb⟩,off⟩ := h
  refine ⟨z,a,hb,⟨x,z,a,rfl,hb⟩,(triggered _ _ _ _).mpr
    ⟨x,y,⟨z,Or.inl a⟩,hy,e,⟨z,[b],a,⟨⟨x,Or.inr a⟩,by rw [hb]⟩,rfl⟩,?_⟩⟩
  rintro ⟨j,t,ej,hj,he⟩
  have tail : [b] = [read j] := (List.cons.inj he).2.trans hj.2
  exact off ⟨j,ej,(List.cons.inj tail).1.symm⟩

theorem generates (x y : X) (b : Y) (h : emit read edge x y b) :
    K12.active (fun a => a=x ∨ a=y)
      (fun a (u : Bool) => if u then extension read edge a b else True) x false true := by
  apply (K12.generated (fun a => a=x ∨ a=y) (fun a (u : Bool) => if u then extension read edge a b else True) x (Or.inl rfl) false true).mpr
  exact ⟨y,Or.inr rfl,rfl,fun eq => h.2.2.2 (Eq.mpr eq h.2.2.1)⟩

theorem noList (x y : X) (b : enabled edge y)
    (eq : read x = read y) :
    (∃ k, emit read edge x y k) ↔
      ∃ z, edge x z ∧ ∀ w, edge y w → read w ≠ read z := by
  constructor
  · rintro ⟨_,_,_,⟨z,h,rfl⟩,n⟩
    exact ⟨z,h,fun w hw e => n ⟨w,hw,e⟩⟩
  · rintro ⟨z,h,n⟩
    exact ⟨read z,eq,b,⟨z,h,rfl⟩,fun ⟨w,hw,e⟩ => n w hw e⟩
end Operation

section Replicas
variable {R : Type} (readers : Nat → List R) (log : Nat → R → List Event)
def merged (t : Nat) := (readers t).flatMap (fun r => replay [] (log t r))
def recorded (t i : Nat) (r : R) :=
  (log t r).foldl (outstanding i) (i ∈ ([] : List Nat))

theorem unionExact (t i : Nat) : i ∈ merged readers log t ↔
    ∃ r ∈ readers t, recorded log t i r := by
  simp only [merged,List.mem_flatMap,recorded,ledgerExact]

variable (writers : Nat → Nat → R → Prop) (may : Nat → Nat → Prop)
def overlap := ∀ t i, may t i → ∃ r ∈ readers t, writers t i r
def durable := ∀ t i, may t i → ∀ r, writers t i r → recorded log t i r

theorem cover (meet : overlap readers writers may) (keep : durable log writers may)
    (t i : Nat) (live : may t i) : i ∈ merged readers log t := by
  obtain ⟨r,h,w⟩ := meet t i live
  exact (unionExact readers log t i).mpr ⟨r,h,keep t i live r w⟩

theorem distributed (meet : overlap readers writers may) (keep : durable log writers may)
    (k : Nat) (t i : Nat) (ok : certify (merged readers log t) t k = true)
    (live : may t i) (want grant veto : Bool) :
    K12.accept (fun a => a%k) want grant veto t i ↔ K11Replay.safe want grant veto i t 0 :=
  rechecked _ k may (cover readers log writers may meet keep) t i ok live want grant veto

theorem replicaLoss (k : Nat) (hk : 0 < k) :
    certify [k] k k = true ∧ 0%k = k%k ∧ (0 : Nat) ≠ k := by
  refine ⟨(computed _ _ _).mpr ?_,by simp,by omega⟩
  intro i h
  have e : i = k := List.mem_singleton.mp h
  omega
theorem twoSurvivors
    (two : ∀ t, ∃ a ∈ readers t, ∃ b ∈ readers t, a ≠ b)
    (oneMissing : ∀ t i a b, ¬ writers t i a → ¬ writers t i b → a = b) :
    overlap readers writers may := by
  intro t i _
  obtain ⟨a,ha,b,hb,ne⟩ := two t
  by_cases h : writers t i a
  · exact ⟨a,ha,h⟩
  · exact ⟨b,hb,Classical.byContradiction (fun off => ne (oneMissing t i a b h off))⟩

theorem gate {X Q A : Type} (pool : X → Prop) (actual : X) (read : X → Q → A)
    (q u : Q) (present : pool actual) (x y : Kansho.Subject) (valid spent : Bool)
    (request : K11Replay.propose (K12.criterion read actual u) pool read actual q x y valid spent)
    (meet : overlap readers writers may) (keep : durable log writers may)
    (k t i : Nat) (ok : certify (merged readers log t) t k = true) (live : may t i)
    (grant veto : Bool) (accepted : K12.accept (fun a => a%k) true grant veto t i) :
    i = t ∧ grant = true ∧ veto = false ∧ Kansho.pending (Kansho.classify x y) = true ∧
      valid = true ∧ spent = false ∧
      ∀ history : List (Q × A), (u,read actual u) ∈ history →
        ¬ splitAt read (consistent read pool history) u := by
  have auth := (distributed readers log writers may meet keep k t i ok live true grant veto).mp accepted
  obtain ⟨_,g,v,eq⟩ := (K11Replay.safeIff _ _ _ _ _ _).mp auth
  obtain ⟨_,pend,val,unused⟩ := K12.review pool read actual present q u x y valid spent request
  exact ⟨eq,g,v,pend,val,unused,fun history seen => retired read pool history u _ seen⟩
end Replicas

section Timed
variable {A : Type}
def enqueue (cap : Nat) (s add : List A) := (s.tail ++ add).take cap
theorem finite (cap : Nat) (s add : List A) : (enqueue cap s add).length ≤ cap := by
  simp [enqueue]

def runQ (cap : Nat) (add : Nat → List A) : Nat → List A → List A
  | 0,s => s
  | n+1,s => runQ cap (fun i => add (i+1)) n (enqueue cap s (add 0))

theorem position (cap : Nat) (add : Nat → List A) (pre post : List A)
    (ticket : A) (bound : pre.length < cap) :
    ∃ rest, runQ cap add pre.length (pre ++ ticket :: post) = ticket :: rest := by
  induction pre generalizing post add with
  | nil => exact ⟨post,rfl⟩
  | cons x xs ih =>
    have lt : xs.length < cap := by simp at bound;omega
    have h : (xs ++ ticket :: (post ++ add 0)).take cap =
        xs ++ ticket :: ((post ++ add 0).take (cap-xs.length-1)) := by
      have hh : ∀ (l0 : List A) (n : Nat), l0.length < n →
          (l0 ++ ticket :: (post ++ add 0)).take n =
            l0 ++ ticket :: ((post ++ add 0).take (n-l0.length-1)) := by
        intro l0
        induction l0 with
        | nil =>
          intro n hn
          cases n with
          | zero => simp at hn
          | succ n => rfl
        | cons z zs hz =>
          intro n hn
          cases n with
          | zero => simp at hn
          | succ n =>
            have hn0 : zs.length < n := Nat.lt_of_succ_lt_succ hn
            simp only [List.cons_append,List.take_succ_cons,List.length_cons,Nat.succ_sub_succ_eq_sub,hz n hn0]
      exact hh xs cap lt
    change ∃ rest, runQ cap (fun i => add (i+1)) xs.length
      ((xs ++ ticket :: post ++ add 0).take cap) = ticket :: rest
    rw [List.append_assoc,List.cons_append,h]
    exact ih _ _ lt

theorem deadline (cap gap : Nat) (clock : Nat → Nat) (start : clock 0 = 0)
    (unit : ∀ t, clock (t+1) ≤ clock t + 1) (speed : cap ≤ clock (cap*gap))
    (add : Nat → List A) (pre post : List A) (ticket : A) (bound : pre.length < cap) :
    ∃ i rest, i ≤ cap*gap ∧ runQ cap add (clock i) (pre ++ ticket :: post) = ticket :: rest := by
  obtain ⟨i,h,e⟩ := crosses clock start unit pre.length (cap*gap) (by omega)
  obtain ⟨rest,k⟩ := position cap add pre post ticket bound
  exact ⟨i,rest,h,by rw [e];exact k⟩

theorem timed (d : Nat → Nat) (gap : Nat) (speed : ∀ n, d (n+1) ≤ d n + gap)
    (zero : d 0 = 0) (n : Nat) : d n ≤ n*gap := by
  induction n with
  | zero => simp [zero]
  | succ n ih =>
    rw [Nat.succ_mul]
    exact (speed n).trans (Nat.add_le_add_right ih _)
theorem retryBound (d : Nat → Nat) (gap cap : Nat)
    (speed : ∀ n, d (n+1) ≤ d n + gap) (zero : d 0 = 0)
    (add : Nat → List A) (pre post : List A) (ticket : A) (bound : pre.length < cap) :
    (∃ rest, runQ cap add pre.length (pre ++ ticket :: post) = ticket :: rest) ∧
    d (pre.length+1) ≤ cap*gap :=
  ⟨position cap add pre post ticket bound,
    (timed d gap speed zero _).trans (Nat.mul_le_mul_right gap bound)⟩
end Timed

open Kuu.F112.Physical KanshoK3
theorem replayBarrier (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (post : List Step → Bool) :
    ¬ ∀ b, l ∈ k8Branches env p [b] → post l = b :=
  (directionDemand env p l h).2 post
end K14

#print axioms K14.source
#print axioms K14.generates
#print axioms K14.noList
#print axioms K14.unionExact
#print axioms K14.cover
#print axioms K14.distributed
#print axioms K14.replicaLoss
#print axioms K14.twoSurvivors
#print axioms K14.gate
#print axioms K14.finite
#print axioms K14.position
#print axioms K14.deadline
#print axioms K14.timed
#print axioms K14.retryBound
#print axioms K14.replayBarrier
