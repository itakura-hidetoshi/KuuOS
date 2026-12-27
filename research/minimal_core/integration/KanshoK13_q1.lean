import K13
open KanshoK8 KanshoK9 KanshoK10 K11 K12Trace K13
namespace K13Service
set_option autoImplicit false
set_option maxHeartbeats 24000000

-- Service opportunities can be separated by arbitrarily long gaps.
variable (clock : Nat → Nat)
theorem crosses (start : clock 0 = 0) (unit : ∀ t, clock (t+1) ≤ clock t + 1)
    (n t : Nat) (enough : n ≤ clock t) : ∃ i, i ≤ t ∧ clock i = n := by
  induction t with
  | zero => exact ⟨0,le_refl _,by omega⟩
  | succ t ih =>
    by_cases h : n ≤ clock t
    · obtain ⟨i,a,b⟩ := ih h
      exact ⟨i,by omega,b⟩
    · have u := unit t
      exact ⟨t+1,le_refl _,by omega⟩

section Tasks
variable {X Q A : Type} (read : X → Q → A) (pool : X → Prop) (actual : X)
theorem opportunity (start : clock 0 = 0) (unit : ∀ t, clock (t+1) ≤ clock t + 1)
    (progress : ∀ n, ∃ t, n ≤ clock t) (arrive : Nat → List Q)
    (s pre post : List Q) (u : Q) (born : arrive 0 = pre ++ u :: post) :
    ∃ i rest, serve arrive (clock i) s = u :: rest := by
  obtain ⟨t,h⟩ := progress ((s.tail ++ pre).length+1)
  obtain ⟨i,_,eq⟩ := crosses clock start unit _ t h
  obtain ⟨rest,k⟩ := admitted arrive s pre post u born
  exact ⟨i,rest,by rw [eq];exact k⟩

theorem discharge (live : pool actual) (q u : Q)
    (x y : Kansho.Subject) (valid spent : Bool)
    (request : K11Replay.propose (K12.criterion read actual u) pool read actual q x y valid spent)
    (events : Nat → List Event) (k i t : Nat)
    (ledger : certify (replay [] (events t)) t k = true)
    (transit : (events t).foldl (outstanding i) (i ∈ ([] : List Nat)))
    (grant veto : Bool)
    (accepted : K12.accept (fun a => a%k) true grant veto t i) :
    i = t ∧ grant = true ∧ veto = false ∧
    Kansho.pending (Kansho.classify x y) = true ∧ valid = true ∧ spent = false ∧
    splitAt read (learn read actual pool q) u ∧
    (∃ w, learn read actual pool q w ∧ ¬ learn read actual (learn read actual pool q) u w) ∧
    ∀ log : List (Q × A), (u,read actual u) ∈ log →
      ¬ splitAt read (consistent read pool log) u := by
  have auth := (K12.guarded _ _ (historySafe events k) t i ⟨ledger,transit⟩ true grant veto).mp accepted
  obtain ⟨_,g,v,eq⟩ := (K11Replay.safeIff _ _ _ _ _ _).mp auth
  have ok := (K12.review pool read actual live q u x y valid spent request).2
  exact ⟨eq,g,v,ok.1,ok.2.1,ok.2.2,(selectable read pool actual live q u).mpr request.1,
    (K12.strictStep pool read actual live q u request.1).2.2.1,
    fun log h => retired read pool log u _ h⟩
end Tasks

open Kuu.F112.Physical KanshoK3
theorem realQueue (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (start : clock 0 = 0)
    (unit : ∀ t, clock (t+1) ≤ clock t + 1) (progress : ∀ n, ∃ t, n ≤ clock t)
    (arrive : Nat → List Bool) (s pre post : List Bool)
    (born : arrive 0 = pre ++ true :: post) :
    (∃ i rest, serve arrive (clock i) s = true :: rest) ∧
    K12.active (fun b : Bool => l ∈ k8Branches env p [b])
      (fun b q : Bool => if q then b else false) true false true :=
  ⟨opportunity clock start unit progress arrive s pre post true born,(directionDemand env p l h).1⟩
end K13Service

#print axioms K13Service.crosses
#print axioms K13Service.opportunity
#print axioms K13Service.discharge
#print axioms K13Service.realQueue
