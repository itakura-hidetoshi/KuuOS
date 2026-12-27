import K13Service
import K13Game
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace K13 K13Service
namespace K14
set_option autoImplicit false
set_option maxHeartbeats 24000000

abbrev S := Bank × Bool
abbrev Request := Nat × List Nat
abbrev Move := Option (Fin 48 × Nat)
def offers (_ : S) (_ : Request) := True
def hits (s : S) (r : Request) := ∃ i, s.1 i ∈ r.1 :: r.2
def legal (s : S) (r : Request) (p : Move) :=
  match p with
  | none => True
  | some (_,x) => ¬ hits s r ∧ x ∈ r.1 :: r.2
open Classical in
noncomputable def result (s : S) (r : Request) (p : Move) : S :=
  if hits s r then s else match p with
    | none => (s.1,false)
    | some (i,x) => (K13.next s.1 x (some i),true)
def goes (s : S) (r : Request) (p : Move) (t : S) := t = result s r p
def used (_ : S) := 48
def switching (a b : Bool) := if a == b then 0 else 2
def missBill (m : Bool) (n : Nat) (replace : Bool) : Bill :=
  ⟨1,48,if replace then 1 else 0,if replace then 3 else 0,2,
    switching m replace + if replace then 0 else min 7 n⟩
open Classical in
noncomputable def pay (s : S) (r : Request) (p : Move) (_ : S) : Bill :=
  if hits s r then ⟨1,48,0,0,0,0⟩ else missBill s.2 (r.2.length+1) p.isSome
def credit (s : S) := if s.2 then 0 else 2
open Classical in
noncomputable def online (s : S) (r : Request) : Move :=
  if hits s r then none else some (0,r.1)

theorem seven (s : S) : ∃ r : Request, ¬ hits s r ∧ r.2.length = 6 := by
  obtain ⟨b,_,absent⟩ := K13.miss (fun i => s.1 i / 7)
  refine ⟨(7*b,[7*b+1,7*b+2,7*b+3,7*b+4,7*b+5,7*b+6]),?_,rfl⟩
  rintro ⟨i,h⟩
  apply absent
  refine ⟨i,?_⟩
  simp only [List.mem_cons,List.not_mem_nil,or_false] at h
  change s.1 i / 7 = b
  omega

theorem ceiling : upper 48 used offers legal goes pay 1 55 credit online := by
  intro s _ r _
  refine ⟨?_,⟨result s r (online s r),rfl⟩,?_⟩
  · by_cases h : hits s r <;> simp [online,h,legal]
  · intro t e
    change t = result s r (online s r) at e
    subst t
    refine ⟨Nat.le_refl _,?_⟩
    by_cases h : hits s r
    · simp [pay,h,result,price]
    · rcases s with ⟨bank,m⟩
      cases m <;> simp [pay,h,result,online,credit,price,missBill,switching]

theorem floor : lower 48 used offers legal goes pay 1 55 credit := by
  intro s _
  obtain ⟨r,h,sz⟩ := seven s
  refine ⟨r,trivial,?_⟩
  intro a _ _
  refine ⟨result s r a,rfl,?_⟩
  rcases s with ⟨bank,m⟩
  cases m <;> cases a <;> simp [result,pay,h,credit,price,missBill,switching,sz]

theorem optimalOnline (s : S) :
    rate 48 used offers legal goes pay 1 s 55 ∧
      ∀ g, rate 48 used offers legal goes pay 1 s g → 55 ≤ g :=
  optimalRate 48 used offers legal goes pay 1 55 credit online
    (by decide) ceiling floor 2 (by intro x _;unfold credit;split <;> decide)
    s (Nat.le_refl _)

def myopic (m : Bool) (n : Nat) := decide (4 + switching m true ≤ min 7 n + switching m false)

theorem localBest (m : Bool) (n : Nat) (a : Bool) :
    price (missBill m n (myopic m n)) ≤ price (missBill m n a) := by
  unfold myopic
  by_cases h : 4 + switching m true ≤ min 7 n + switching m false <;>
    cases a <;> simp [h,price,missBill]
  all_goals omega

def horizon (span room novel : Nat) (blocked : Bool) :=
  if blocked then max 8 (span/2) else max 8 (min 128 (room*span / max 1 novel))
theorem within (span room novel : Nat) (blocked : Bool) (ok : span ≤ 128) :
    8 ≤ horizon span room novel blocked ∧ horizon span room novel blocked ≤ 128 := by
  unfold horizon
  split <;> omega

theorem capacityBits : 48 * (26+3+1+1) + (7+7+1+1) = 188*8 := by decide

open K10Pressure
theorem bridge {W X : Type} (tests : W → X → Prop) (bank prev curr : W → Prop)
    (last now : X → X → Prop)
    (hp : ∀ x y, last x y → ∃ v, bank v ∧ prev v ∧ ¬ (tests v x ↔ tests v y))
    (hc : ∀ x y, now x y → ∃ v, bank v ∧ curr v ∧ ¬ (tests v x ↔ tests v y))
    (w q : W) (f : ¬ prev w) (g : ¬ curr w) :
    K12.preserves tests bank (fun x y => last x y ∨ now x y) w q ∧
    ∀ x y, now x y → ∃ v, swap bank w q v ∧ curr v ∧ ¬ (tests v x ↔ tests v y) := by
  have old := K13.compressed tests bank prev last hp w q f
  have active := K13.compressed tests bank curr now hc w q g
  refine ⟨?_,active.2⟩
  intro x y member h
  exact member.elim (fun a => old.1 x y a h) (fun a => active.1 x y a h)

theorem recallBits : 48 * (24+3+1+1) + 16 + 3*(24+8) = 188*8 := by decide

theorem recall {W X : Type} (tests : W → X → Prop) (bank : W → Prop)
    (x y : X) (w q : W) (hit : ¬ (tests q x ↔ tests q y)) :
    splits tests (swap bank w q) x y :=
  ⟨q,Or.inr rfl,hit⟩

theorem carry {W X : Type} (tests : W → X → Prop) (bank : Nat → W → Prop)
    (x y : X) (q : W) (lag : Nat)
    (hit : ¬ (tests q x ↔ tests q y)) (start : bank 0 q)
    (guard : ∀ i, i < lag → bank i q → bank (i+1) q) :
    ∀ i, i ≤ lag → splits tests (bank i) x y := by
  have keep : ∀ i, i ≤ lag → bank i q := by
    intro i
    induction i with
    | zero => exact fun _ => start
    | succ i ih => exact fun h => guard i h (ih (by omega))
  exact fun i h => ⟨q,keep i h,hit⟩

open Kuu.F112.Physical KanshoK3
theorem noDirection (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (compute : List Step → S) (post : S → Bool) :
    ¬ ∀ b, l ∈ k8Branches env p [b] → post (compute l) = b :=
  (directionDemand env p l h).2 (post ∘ compute)
end K14

#print axioms K14.seven
#print axioms K14.ceiling
#print axioms K14.floor
#print axioms K14.optimalOnline
#print axioms K14.localBest
#print axioms K14.within
#print axioms K14.capacityBits
#print axioms K14.bridge
#print axioms K14.recallBits
#print axioms K14.recall
#print axioms K14.carry
#print axioms K14.noDirection
