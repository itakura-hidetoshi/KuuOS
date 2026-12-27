import K12Trace
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace
namespace K13
set_option autoImplicit false
set_option maxHeartbeats 24000000

abbrev Word := Fin 49
abbrev Full := Word → Prop
def stock (k : Word) : Full := fun x => x ≠ k
def exchange (s : Full) (old fresh : Word) : Full :=
  fun x => (s x ∧ x ≠ old) ∨ x = fresh

theorem exactSwap (k j : Word) (ne : j ≠ k) :
    exchange (stock k) j k = stock j := by
  funext x
  apply propext
  constructor
  · rintro (⟨_,h⟩|rfl)
    · exact h
    · exact Ne.symm ne
  · intro h
    by_cases miss : x = k
    · exact Or.inr miss
    · exact Or.inl ⟨miss,h⟩

def passFee (m : Bool) := 51 + if m then 2 else 0
def buy (m : Bool) := 55 + if m then 0 else 2

-- Feasibility of the exact expenditure, with the set of words represented explicitly.
def plan : List Word → Full → Bool → Nat → Prop
  | [], _, _, d => d = 0
  | q::qs, s, m, d =>
      (s q ∧ ∃ c, d = 49+c ∧ plan qs s m c) ∨
      (¬ s q ∧ ((∃ c, d = passFee m+c ∧ plan qs s false c) ∨
        ∃ j, s j ∧ ∃ c, d = buy m+c ∧ plan qs (exchange s j q) true c))

def compact : List Word → Word → Bool → Nat → Prop
  | [], _, _, d => d = 0
  | q::qs, k, m, d =>
      (q ≠ k ∧ ∃ c, d = 49+c ∧ compact qs k m c) ∨
      (q = k ∧ ((∃ c, d = passFee m+c ∧ compact qs k false c) ∨
        ∃ j, j ≠ k ∧ ∃ c, d = buy m+c ∧ compact qs j true c))

theorem lossless (qs : List Word) (k : Word) (m : Bool) (d : Nat) :
    plan qs (stock k) m d ↔ compact qs k m d := by
  induction qs generalizing k m d with
  | nil => exact Iff.rfl
  | cons q qs ih =>
    rw [plan,compact]
    constructor
    · rintro (⟨ok,c,e,h⟩|⟨bad,alt⟩)
      · exact Or.inl ⟨ok,c,e,(ih k m c).mp h⟩
      have eq : q = k := Classical.byContradiction (fun ne => bad ne)
      subst q
      refine Or.inr ⟨rfl,?_⟩
      rcases alt with ⟨c,e,h⟩|⟨j,ne,c,e,h⟩
      · exact Or.inl ⟨c,e,(ih k false c).mp h⟩
      · rw [exactSwap k j ne] at h
        exact Or.inr ⟨j,ne,c,e,(ih j true c).mp h⟩
    · rintro (⟨ok,c,e,h⟩|⟨eq,alt⟩)
      · exact Or.inl ⟨ok,c,e,(ih k m c).mpr h⟩
      subst q
      refine Or.inr ⟨fun h => h rfl,?_⟩
      rcases alt with ⟨c,e,h⟩|⟨j,ne,c,e,h⟩
      · exact Or.inl ⟨c,e,(ih k false c).mpr h⟩
      · exact Or.inr ⟨j,ne,c,e,by rw [exactSwap k j ne]; exact (ih j true c).mpr h⟩

def best (qs : List Word) (k : Word) (m : Bool) (d : Nat) :=
  compact qs k m d ∧ ∀ c, compact qs k m c → d ≤ c

theorem optimalFull (qs : List Word) (k : Word) (m : Bool) (d : Nat) :
    best qs k m d ↔ plan qs (stock k) m d ∧ ∀ c, plan qs (stock k) m c → d ≤ c := by
  simp only [best,lossless]

theorem hitStep (qs : List Word) (q k : Word) (h : q ≠ k) (m : Bool) (d : Nat)
    (old : best qs k m d) : best (q::qs) k m (49+d) := by
  refine ⟨Or.inl ⟨h,d,rfl,old.1⟩,?_⟩
  intro c hc
  rw [compact] at hc
  rcases hc with ⟨_,v,rfl,hv⟩|⟨eq,_⟩
  · exact Nat.add_le_add_left (old.2 v hv) _
  · exact False.elim (h eq)

theorem missStep (qs : List Word) (k : Word) (m : Bool) (d : Nat)
    (v : Word → Bool → Nat) (old : ∀ j b, best qs j b (v j b))
    (le : d ≤ passFee m + v k false) (other : ∀ j, j ≠ k → d ≤ buy m + v j true)
    (attain : d = passFee m + v k false ∨ ∃ j, j ≠ k ∧ d = buy m + v j true) :
    best (k::qs) k m d := by
  constructor
  · rw [compact]
    refine Or.inr ⟨rfl,?_⟩
    rcases attain with eq|⟨j,h,eq⟩
    · exact Or.inl ⟨_,eq,(old k false).1⟩
    · exact Or.inr ⟨j,h,_,eq,(old j true).1⟩
  · intro c hc
    rw [compact] at hc
    rcases hc with ⟨bad,_⟩|⟨_,⟨u,rfl,h⟩|⟨j,ne,u,rfl,h⟩⟩
    · exact False.elim (bad rfl)
    · exact le.trans (Nat.add_le_add_left ((old k false).2 u h) _)
    · exact (other j ne).trans (Nat.add_le_add_left ((old j true).2 u h) _)

open Kuu.F112.Physical KanshoK3
theorem directionBarrier (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (bank : List Step → Full) (post : Full → Bool) :
    ¬ ∀ b, l ∈ k8Branches env p [b] → post (bank l) = b :=
  (directionDemand env p l h).2 (post ∘ bank)
end K13

#print axioms K13.exactSwap
#print axioms K13.lossless
#print axioms K13.optimalFull
#print axioms K13.hitStep
#print axioms K13.missStep
#print axioms K13.directionBarrier
