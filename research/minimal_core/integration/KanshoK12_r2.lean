import K11Replay
import K11Frontier
open KanshoK8 KanshoK9 KanshoK10 K11 K11Frontier
namespace K12
set_option autoImplicit false
set_option maxHeartbeats 24000000

section Criteria
variable {X Q A : Type} (pool : X → Prop) (read : X → Q → A) (actual : X)
-- Every criterion is generated from an actual response, not supplied as a target label.
def criterion (u : Q) (x : X) := read x u = read actual u
def active (q u : Q) := K11Replay.demand (criterion read actual u) pool read actual q

theorem generated (live : pool actual) (q u : Q) :
    active pool read actual q u ↔
    ∃ w, pool w ∧ read w q = read actual q ∧ read w u ≠ read actual u := by
  unfold active K11Replay.demand
  rw [secondOrder _ _ _ _ _ live,bornIff]
  simp [criterion]

theorem objective (live : pool actual) (q : Q) :
    (∀ u, ¬ active pool read actual q u) ↔
      ∀ w, learn read actual pool q w → read w = read actual := by
  constructor
  · intro quiet w hw
    funext u
    by_contra ne
    exact quiet u ((generated pool read actual live q u).mpr ⟨w,hw.1,hw.2,ne⟩)
  · intro exactRead u bad
    obtain ⟨w,k,h,ne⟩ := (generated pool read actual live q u).mp bad
    exact ne (congrFun (exactRead w ⟨k,h⟩) u)

theorem strictStep (live : pool actual) (q u : Q) (need : active pool read actual q u) :
    q ≠ u ∧ learn read actual (learn read actual pool q) u actual ∧
    (∃ w, learn read actual pool q w ∧ ¬ learn read actual (learn read actual pool q) u w) ∧
    ¬ active (learn read actual pool q) read actual u u := by
  obtain ⟨w,h,e,d⟩ := (generated pool read actual live q u).mp need
  refine ⟨fun eq => d (by rw [← eq];exact e),⟨⟨live,rfl⟩,rfl⟩,
    ⟨w,⟨h,e⟩,fun k => d k.2⟩,?_⟩
  intro re
  obtain ⟨_,_,same,off⟩ := (generated _ _ _ ⟨live,rfl⟩ u u).mp re
  exact off same

theorem review (live : pool actual) (q u : Q)
    (x y : Kansho.Subject) (v spent : Bool)
    (ok : K11Replay.propose (criterion read actual u) pool read actual q x y v spent) :
    q ≠ u ∧ Kansho.pending (Kansho.classify x y) = true ∧ v = true ∧ spent = false := by
  have k := ((K11Replay.eligibleIff _ _ _ _ _ live x y v spent).mp ok).2
  exact ⟨(strictStep pool read actual live q u ok.1).1,k.1,k.2.1,k.2.2.1⟩

theorem blind (w : X) (e : read w = read actual) (target : X → Prop)
    (diff : ¬ (target w ↔ target actual)) (post : (Q → A) → Bool) :
    ¬ ∃ d : Bool → Prop, ∀ x, d (post (read x)) = target x :=
  R85CT.noGo read target w actual e (fun k => diff (Iff.of_eq k)) post
end Criteria

section Epoch
variable {T : Type} (tag : Nat → T) (possibleAt : Nat → Nat → Prop)
def correct := ∀ t i, possibleAt t i → (tag i = tag t ↔ i = t)

theorem noAlias : correct tag possibleAt ↔
    ∀ t i, possibleAt t i → i ≠ t → tag i ≠ tag t := by
  exact ⟨fun h t i a d k => d ((h t i a).mp k),fun h t i a =>
    ⟨fun k => Classical.byContradiction (fun d => h t i a d k),fun e => congrArg tag e⟩⟩

theorem allAges :
    correct tag (fun t i => i ≤ t) ↔ ∀ i j, tag i = tag j → i = j := by
  constructor
  · intro h i j eq
    rcases Nat.le_total i j with le|le
    · exact (h j i le).mp eq
    · exact ((h i j le).mp eq.symm).symm
  · exact fun h t i _ => ⟨h i t,fun e => congrArg tag e⟩

theorem boundedState (k : Nat) (label : Nat → Nat) (small : ∀ t, label t < k) :
    ¬ correct label (fun t i => i ≤ t) := by
  intro h
  have inj := (allAges label).mp h
  have le := K10Delay.capacity k (k+1) label (fun i _ => small i)
    (fun i j lt _ eq => Nat.ne_of_lt lt (inj i j eq))
  omega

-- A drain record certifies that every actually deliverable packet is from
-- the current or preceding k-1 generations. Receiver never reads packet age.
theorem drain (k : Nat) (proof : ∀ t i, possibleAt t i → i ≤ t ∧ t < i+k) :
    correct (fun i => i%k) possibleAt := by
  intro t i h
  obtain ⟨le,bd⟩ := proof t i h
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le le
  exact ⟨fun e => by have := (K10Delay.window i d k (by omega)).mp e.symm;omega,
    fun eq => congrArg (fun a => a%k) eq⟩

def accept (want grant veto : Bool) (t i : Nat) :=
  tag i = tag t ∧ want = true ∧ grant = true ∧ veto = false

theorem guarded (safe : correct tag possibleAt) (t i : Nat) (h : possibleAt t i)
    (want grant veto : Bool) :
    accept tag want grant veto t i ↔ K11Replay.safe want grant veto i t 0 := by
  unfold accept
  rw [safe t i h,K11Replay.safeIff]
  exact ⟨fun ⟨e,w,g,v⟩ => ⟨w,g,v,e⟩,fun ⟨w,g,v,e⟩ => ⟨e,w,g,v⟩⟩

theorem resync (safe : correct tag possibleAt) (t : Nat)
    (reply : ∃ i, possibleAt t i ∧ tag i = tag t) :
    possibleAt t t := by
  obtain ⟨i,k,e⟩ := reply
  exact ((safe t i k).mp e) ▸ k
end Epoch

section Moving
def low (n a b : Nat) := a = 0 ∧ b = n+1
def high (n a b : Nat) := a = 0 ∧ (b = n+1 ∨ b = n+2)
theorem incl (n a b : Nat) (h : low n a b) : high n a b := ⟨h.1,Or.inl h.2⟩
theorem rangeLow (n x : Nat) : Reached (low n) 0 x ↔ x = 0 ∨ x = n+1 := by
  constructor
  · intro h
    cases h with
    | here => exact Or.inl rfl
    | more _ e => exact Or.inr e.2
  · rintro (rfl|rfl)
    · exact .here
    · exact .more .here ⟨rfl,rfl⟩

theorem movingQuestion (n x : Nat) : ask 0 (low n) (high n) x ↔ x = n+2 := by
  rw [emergent _ _ _ (incl n),rangeLow]
  constructor
  · rintro ⟨route,miss⟩
    cases route with
    | here => exact False.elim (miss (Or.inl rfl))
    | more _ e => exact e.2.resolve_left (fun h => miss (Or.inr h))
  · rintro rfl
    exact ⟨.more .here ⟨rfl,Or.inr rfl⟩,by omega⟩

theorem infiniteChange (n : Nat) :
    ask 0 (low n) (high n) (n+2) ∧ Reached (low (n+1)) 0 (n+2) ∧
    (∀ m, n < m → ¬ ask 0 (low m) (high m) (n+2)) ∧
    ¬ Reached (low (n+1)) 0 (n+1) := by
  refine ⟨(movingQuestion n _).mpr rfl,(rangeLow _ _).mpr (Or.inr rfl),?_,?_⟩
  · intro m lt h
    have := (movingQuestion m _).mp h
    omega
  · rw [rangeLow]
    omega

theorem turnover (n : Nat) :
    ∃ u v, Reached (low n) 0 u ∧ ask 0 (low n) (high n) v ∧
      readAt (high n) (u,v) ≠ readAt (low n) (u,v) ∧
      ¬ ask 0 (low (n+1)) (high (n+1)) v := by
  have no : ¬ stop (fun e => Reached e 0) (completion (low n) (high n)) (Reached (low n) 0) :=
    fun h => (settled _ _ _ (incl n)).mp h _ (infiniteChange n).1
  obtain ⟨u,v,k,q,d,_⟩ := produce _ _ _ (incl n) no
  refine ⟨u,v,k,q,d,?_⟩
  rw [movingQuestion]
  have := (movingQuestion n v).mp q
  omega
end Moving

section Game
-- Either retain the current rule and pay for a mismatch or switch to the
-- requested rule. The adversary knows the current state.
def fee (z : Bill) (a b p : Nat) (s r y _t : Bool) : Bill :=
  ⟨z.inspect,z.retain,z.drop,z.acquire,z.send,z.act+
    (if s then (if y then 0 else b) else (if y then a else 0))+
    (if y == r then 0 else p)⟩
def gain (a b p : Nat) := min (a+b) (2*p)
def potential (a b p : Nat) (x : Bool) :=
  if x then gain a b p - min a (gain a b p) else min a (gain a b p)
def strategy (a b p : Nat) (x r : Bool) := if a+b ≤ 2*p then r else x

theorem ceiling (z : Bill) (a b p : Nat) :
    upper 1 volume requests can update (fee z a b p) 2 (2*price z+gain a b p)
      (potential a b p) (strategy a b p) := by
  intro s _ r _
  refine ⟨trivial,⟨_,rfl⟩,?_⟩
  intro t e
  have eq : t = strategy a b p s r := e
  subst t
  by_cases h : a+b ≤ 2*p <;> cases s <;> cases r <;>
    simp [strategy,h,volume,potential,price,fee,gain] <;> omega

theorem floorCost (z : Bill) (a b p : Nat) :
    lower 1 volume requests can update (fee z a b p) 2 (2*price z+gain a b p)
      (potential a b p) := by
  intro s _
  refine ⟨!s,trivial,?_⟩
  intro y _ _
  refine ⟨y,rfl,?_⟩
  cases s <;> cases y <;> simp [price,fee,potential,gain] <;> omega

theorem optimum (z : Bill) (a b p : Nat) (s : Bool) :
    rate 1 volume requests can update (fee z a b p) 2 s (2*price z+gain a b p) ∧
    ∀ g, rate 1 volume requests can update (fee z a b p) 2 s g → 2*price z+gain a b p ≤ g := by
  apply optimalRate 1 volume requests can update (fee z a b p) 2 (2*price z+gain a b p)
    (potential a b p) (strategy a b p) (by decide) (ceiling z a b p) (floorCost z a b p)
    (gain a b p)
  · intro x _
    unfold potential
    split <;> omega
  · cases s <;> decide
end Game

section Protect
open K10Pressure
variable {W X : Type} (tests : W → X → Prop) (bank : W → Prop)
  (past : X → X → Prop)

def preserves (w q : W) := ∀ x y, past x y → splits tests bank x y →
  splits tests (swap bank w q) x y

theorem criterionSwap (w q : W) :
    preserves tests bank past w q ↔
      ∀ x y, past x y → essential tests bank x y w → ¬ (tests q x ↔ tests q y) := by
  constructor
  · intro h x y old only same
    obtain ⟨yes,no⟩ := (lost tests bank x y w q).mpr ⟨only,same⟩
    exact no (h x y old yes)
  · intro h x y old yes
    by_contra no
    have k := (lost tests bank x y w q).mp ⟨yes,no⟩
    exact h x y old k.1 k.2

theorem preserveLocked (guarded : W → Prop)
    (witness : ∀ x y, past x y → splits tests bank x y →
      ∃ v, bank v ∧ guarded v ∧ ¬ (tests v x ↔ tests v y))
    (w q : W) (free : ¬ guarded w) : preserves tests bank past w q := by
  intro x y old yes
  obtain ⟨v,k,g,h⟩ := witness x y old yes
  exact ⟨v,Or.inl ⟨k,fun eq => free (eq ▸ g)⟩,h⟩

theorem veto (q : W)
    (sole : ∀ w, bank w → ∃ x y, past x y ∧ essential tests bank x y w ∧ (tests q x ↔ tests q y)) :
    ¬ ∃ w, bank w ∧ preserves tests bank past w q := by
  rintro ⟨w,k,ok⟩
  obtain ⟨x,y,old,h,same⟩ := sole w k
  exact (criterionSwap tests bank past w q).mp ok x y old h same

open Kuu.F112.Physical KanshoK3
theorem routeNoGo (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (post : List Step → Bool) :
    ¬ ∀ b, l ∈ k8Branches env p [b] → post l = b := by
  obtain ⟨a,b,ne,ha,hb⟩ := c60Direction env p l h
  exact fun ok => ne ((ok a ha).symm.trans (ok b hb))
end Protect
end K12

#print axioms K12.generated
#print axioms K12.objective
#print axioms K12.strictStep
#print axioms K12.review
#print axioms K12.blind
#print axioms K12.noAlias
#print axioms K12.allAges
#print axioms K12.boundedState
#print axioms K12.drain
#print axioms K12.guarded
#print axioms K12.resync
#print axioms K12.incl
#print axioms K12.rangeLow
#print axioms K12.movingQuestion
#print axioms K12.infiniteChange
#print axioms K12.turnover
#print axioms K12.ceiling
#print axioms K12.floorCost
#print axioms K12.optimum
#print axioms K12.criterionSwap
#print axioms K12.preserveLocked
#print axioms K12.veto
#print axioms K12.routeNoGo
