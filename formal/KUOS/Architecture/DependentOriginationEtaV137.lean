import KUOS.Architecture.DependentOriginationEtaV136

/-! Fair clocks, zero barriers and action histories. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV137
open KUOS.Architecture.DependentOriginationEtaV136
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 3000000
set_option maxRecDepth 16384




def settle (expected current : ℕ) (fresh old : FivePhase) :=
  if expected = current then fresh else old

def probeCAS : Bool := decide (settle 2 3 1 0 = 0 ∧ settle 3 3 1 0 = 1)

noncomputable section

def recurrent (x : ℕ → Network) (Y : Network) := ∀ n, ∃ m ≥ n, x m = Y

def fair (x : ℕ → Network) (u : ℕ → Link) :=
  ∀ Y, recurrent x Y → ∀ c, ∀ n, ∃ m ≥ n, x m = Y ∧ u m = c

theorem returns (x : ℕ → Network) : ∃ Y, recurrent x Y := by
  classical
  by_contra h
  unfold recurrent at h
  push Not at h
  choose b hb using h
  let N := Finset.univ.sup b
  exact hb (x N) N (Finset.le_sup (f := b) (Finset.mem_univ (x N))) rfl

theorem fairClosure (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = imitate (u n) (x n)) (hf : fair x u)
    (Y : Network) (hy : recurrent x Y) (l : List Link) :
    recurrent x (imitateRun Y l) := by
  induction l generalizing Y with
  | nil => exact hy
  | cons c l ih =>
    rw [imitateRun]
    apply ih
    intro n
    obtain ⟨m,k,a,b⟩ := hf Y hy c n
    exact ⟨m+1,by omega,by rw [step,a,b]⟩

theorem copyRule (c : Link) (X : Network) (f : Polygon) :
    imitate c X f = if f = headFace c then ((X (tailFace c)).1,(X f).2) else X f := by
  by_cases h : f = headFace c
  · subst f
    rw [imitate,aligned,if_pos rfl]
  · simp [imitate,align,h]

theorem frozen (X : Network) (s : sync X) (c : Link) : imitate c X = X := by
  funext f
  rw [copyRule]
  split
  · rw [s (tailFace c) f]
  · rfl

theorem fairLock (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = imitate (u n) (x n)) (hf : fair x u) :
    ∃ n, sync (x n) ∧ ∀ m ≥ n, x m = x n := by
  obtain ⟨Y,h⟩ := returns x
  obtain ⟨l,_,s⟩ := attainable Y (.pentagon .north)
  obtain ⟨n,_,e⟩ := fairClosure x u step hf Y h l 0
  have a : sync (x n) := by rw [e]; exact s
  refine ⟨n,a,?_⟩
  intro m hm
  induction m, hm using Nat.le_induction with
  | base => rfl
  | succ m _ ih => rw [step,ih,frozen _ a]

theorem weakCriterion (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = imitate (u n) (x n))
    (weak : ∀ c n, ∃ m ≥ n, u m = c) :
    (∃ n, sync (x n)) ↔ ∃ n, ∀ m ≥ n, x m = x n := by
  constructor
  · rintro ⟨n,a⟩
    refine ⟨n,?_⟩
    intro m hm
    induction m, hm using Nat.le_induction with
    | base => rfl
    | succ m _ ih => rw [step,ih,frozen _ a]
  · rintro ⟨n,h⟩
    refine ⟨n,(fullSync _).mpr ?_⟩
    intro c
    obtain ⟨m,k,e⟩ := weak c n
    have z := step m
    rw [h (m+1) (by omega),h m k,e] at z
    have t := congrFun z (headFace c)
    rw [copyRule,if_pos rfl] at t
    exact (congrArg Prod.fst t).symm

def rotateAll (p : FivePhase) (X : Network) : Network := fun f => ((X f).1 + p,(X f).2)

theorem rotatingStep (X : Network) (c : Link) (p : FivePhase) :
    rotateAll 1 (imitate c (rotateAll p X)) = rotateAll (p + 1) (imitate c X) := by
  funext f
  simp only [rotateAll,copyRule]
  split <;> simp [add_assoc]

theorem rotatingLock (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = imitate (u n) (x n)) (hf : fair x u)
    (p : ℕ → FivePhase) (hp : ∀ n, p (n+1) = p n + 1) :
    (∀ n, rotateAll (p (n+1)) (x (n+1)) = rotateAll 1 (imitate (u n) (rotateAll (p n) (x n)))) ∧
    ∃ n, ∀ m ≥ n, sync (rotateAll (p m) (x m)) := by
  constructor
  · intro n
    rw [step,hp,rotatingStep]
  · obtain ⟨n,a,h⟩ := fairLock x u step hf
    refine ⟨n,?_⟩
    intro m k f g
    rw [h m k]
    exact congrArg (fun z => z + p m) (a f g)


/-- Every prefix is energy-neutral, apart from a possible final improvement. -/
inductive Plateau (X : Network) : Network → Prop
  | start : Plateau X X
  | step {Y : Network} (c : Link) : Plateau X Y →
      total energy (transport c Y) = total energy Y → Plateau X (transport c Y)

theorem plateauLaw {X Y : Network} (h : Plateau X Y) :
    total stock Y = total stock X ∧ total energy Y = total energy X := by
  induction h with
  | start => exact ⟨rfl,rfl⟩
  | step c _ e ih => exact ⟨(conserved _ _).trans ih.1,e.trans ih.2⟩

def escapes (X : Network) :=
  ∃ Y, Plateau X Y ∧ ∃ c, total energy (transport c Y) < total energy Y

theorem spread (P : Polygon → Prop) (a : Polygon) (ha : P a)
    (move : ∀ c, P (tailFace c) → P (headFace c)) : ∀ f, P f := by
  classical
  let X : Network := fun f => (if P f then 1 else 0,0)
  have s : sync X := by
    apply (fullSync _).mpr
    intro c
    have rev : P (headFace c) → P (tailFace c) := by
      simpa [oppositeLink,tailFace,headFace] using move (oppositeLink c)
    have t : P (tailFace c) ↔ P (headFace c) := ⟨move c,rev⟩
    simp only [X,t]
  intro f
  by_contra h
  have e := s a f
  simp only [X,if_pos ha,if_neg h] at e
  exact (by decide : (1 : FivePhase) ≠ 0) e

theorem escapePair (X : Network) (a b : Polygon) (ha : stock (X a) = 2)
    (hb : stock (X b) = 0) : escapes X := by
  by_contra h
  let P := fun f => ∃ Y, Plateau X Y ∧ stock (Y b) = 0 ∧ stock (Y f) = 2
  have adv (c : Link) (k : P (tailFace c)) : P (headFace c) := by
    obtain ⟨Y,u,z,t⟩ := k
    have r : stock (Y (headFace c)) ≠ 0 := by
      intro e
      exact h ⟨Y,u,c,(improves Y c).1.mpr (decide_eq_true (And.intro t e))⟩
    have lim : stock (Y (headFace c)) < 3 := (Y (headFace c)).2.isLt
    by_cases two : stock (Y (headFace c)) = 2
    · exact ⟨Y,u,z,two⟩
    have one : stock (Y (headFace c)) = 1 := by omega
    have calcPair : ∀ x y : Cell, stock x = 2 → stock y = 1 →
        energy (push x y).1 + energy (push x y).2 = energy x + energy y ∧
        stock (push x y).2 = 2 := by decide
    obtain ⟨w,v⟩ := calcPair _ _ t one
    have eq := book energy Y c
    rw [(ends c Y).1,(ends c Y).2,w] at eq
    have bt : b ≠ tailFace c := fun e => by rw [e,t] at z; contradiction
    have bh : b ≠ headFace c := fun e => by rw [e,one] at z; contradiction
    exact ⟨transport c Y,.step c u (Nat.add_right_cancel eq),
      by simpa only [transport,if_neg bt,if_neg bh] using z,by rw [(ends c Y).2,v]⟩
  obtain ⟨_,_,j,k⟩ := spread P a ⟨X,.start,hb,ha⟩ adv b
  omega

theorem energyCount (X : Network) : total energy X = total stock X + 2 * total full X := by
  have k : ∀ a : Cell, energy a = stock a + 2 * full a := by decide
  simp only [total,k,Finset.sum_add_distrib,Finset.mul_sum]

def emptyCell (a : Cell) : ℕ := if stock a = 0 then 1 else 0

theorem countLaw (X : Network) : total stock X + total emptyCell X = 32 + total full X := by
  have k : ∀ a : Cell, stock a + emptyCell a = 1 + full a := by decide
  unfold total
  rw [← Finset.sum_add_distrib]
  simp only [k]
  rw [Finset.sum_add_distrib]
  simp [faces.1]

theorem zeroBarrier (X : Network) : escapes X ↔ ¬ minimumAtMass X := by
  constructor
  · rintro ⟨Y,h,c,d⟩ m
    obtain ⟨s,e⟩ := plateauLaw h
    exact (not_lt_of_ge (m _ ((conserved c Y).trans s))) (d.trans_eq e)
  · intro k
    by_contra h
    apply k
    intro Y hy
    have x := countLaw X
    have y := countLaw Y
    rw [energyCount,energyCount]
    by_cases a : ∃ f, stock (X f) = 2
    · obtain ⟨f,hf⟩ := a
      have e : total emptyCell X = 0 := by
        apply Finset.sum_eq_zero
        intro g _
        unfold emptyCell
        exact if_neg (fun z => h (escapePair X f g hf z))
      omega
    · push Not at a
      have e : total full X = 0 := Finset.sum_eq_zero (fun g _ => if_neg (a g))
      omega

theorem polarEscape : selectPort polar = none ∧ escapes polar :=
  ⟨trapped.1,(zeroBarrier polar).mpr trapped.2.2.2⟩


def excessCost (X : Network) : ℤ := 4 * (total full X : ℤ) + pairReward X

theorem nonnegativeExcess (X : Network) : 0 ≤ excessCost X := by
  unfold excessCost pairReward
  split
  · rename_i h
    have k : full (X (.pentagon .north)) ≤ total full X :=
      Finset.single_le_sum (f := fun i => full (X i)) (fun _ _ => Nat.zero_le _)
        (Finset.mem_univ _)
    rw [full,if_pos h.1] at k
    omega
  · omega

theorem costIdentity (X : Network) (T : ℕ) :
    freeCost pairReward T X = excessCost X + (1 - (T : ℤ)) * total bits X := by
  have h : (total energy X : ℤ) = 4 * (total full X : ℤ) + total bits X := by
    have a := energyCount X
    have b := complementLaw X
    omega
  unfold freeCost excessCost
  rw [h]
  ring

def vacuumStock : Network := fun _ => (0,0)
def globalMin (T : ℕ) (X : Network) := ∀ Y, freeCost pairReward T X ≤ freeCost pairReward T Y

theorem bitCap (X : Network) : total bits X ≤ 32 := by
  have h : total bits X ≤ ∑ _f : Polygon, (1 : ℕ) :=
    Finset.sum_le_sum (fun i _ => (by decide : ∀ a : Cell, bits a ≤ 1) (X i))
  simpa [faces.1] using h

theorem scalarMinimum (T : ℕ) (d b : ℤ) (hd : 0 ≤ d) (hb : 0 ≤ b) (cap : b ≤ 32) :
    (d + (1 - (T : ℤ)) * b ≤ 0 ∧
     d + (1 - (T : ℤ)) * b ≤ (1 - (T : ℤ)) * 32) ↔
    d = 0 ∧ (T = 0 → b = 0) ∧ (1 < T → b = 32) := by
  by_cases t : 1 < T
  · have p : 0 ≤ ((T : ℤ) - 2) * (32 - b) := mul_nonneg (by omega) (by omega)
    constructor
    · rintro ⟨_,h⟩
      have e : d + (32 - b) ≤ 0 := by linarith
      omega
    · rintro ⟨e,_,l⟩
      rw [e,l t]
      constructor <;> linarith
  · interval_cases T <;> norm_num <;> omega

theorem scalarBound (T : ℕ) (d b : ℤ) (hd : 0 ≤ d) (hb : 0 ≤ b) (cap : b ≤ 32) :
    0 ≤ d + (1 - (T : ℤ)) * b ∨
    (1 - (T : ℤ)) * 32 ≤ d + (1 - (T : ℤ)) * b := by
  by_cases t : 1 < T
  · right
    have p : 0 ≤ ((T : ℤ) - 1) * (32 - b) := mul_nonneg (by omega) (by omega)
    linarith
  · left
    exact add_nonneg hd (mul_nonneg (by omega) hb)

theorem groundStates (T : ℕ) (X : Network) :
    globalMin T X ↔ excessCost X = 0 ∧
      (T = 0 → total bits X = 0) ∧ (1 < T → total bits X = 32) := by
  have a := nonnegativeExcess X
  have b := bitCap X
  have v : excessCost vacuumStock = 0 := by
    have k : total full vacuumStock = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
    rw [excessCost,k,show pairReward vacuumStock = 0 by decide]
    norm_num
  have z : total bits vacuumStock = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  have f : excessCost flatState = 0 := by
    have k : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
    rw [excessCost,k,show pairReward flatState = 0 by decide]
    norm_num
  have u : total bits flatState = 32 := by
    unfold total
    have eq : ∀ i, bits (flatState i) = 1 := fun _ => rfl
    simp [eq,faces.1]
  have r := scalarMinimum T (excessCost X) (total bits X) a (by omega) (by omega)
  have e : (total bits X : ℤ) = 0 ↔ total bits X = 0 := by omega
  have j : (total bits X : ℤ) = 32 ↔ total bits X = 32 := by omega
  rw [e,j] at r
  rw [← r,← costIdentity]
  constructor
  · intro h
    have c := h vacuumStock
    have d := h flatState
    rw [costIdentity vacuumStock,v,z] at c
    rw [costIdentity flatState,f,u] at d
    simpa only [Nat.cast_zero,mul_zero,add_zero,zero_add,Nat.cast_ofNat] using And.intro c d
  · rintro ⟨k,l⟩ Y
    have p := bitCap Y
    rw [costIdentity Y]
    rcases scalarBound T (excessCost Y) (total bits Y) (nonnegativeExcess Y)
        (by omega) (by omega) with m|m
    · exact le_trans k m
    · exact le_trans l m


def fixedMin (T : ℕ) (X : Network) :=
  ∀ Y, total stock Y = total stock X → freeCost pairReward T X ≤ freeCost pairReward T Y

theorem fixedFloor (T : ℕ) (X : Network) (h : total stock X = total stock flatState) :
    freeCost pairReward T flatState ≤ freeCost pairReward T X ∨
    freeCost pairReward T polar ≤ freeCost pairReward T X := by
  have k := costGap pairReward T X flatState h
  have a : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  rw [energyCount,energyCount,h,a,show pairReward flatState = 0 by decide] at k
  have e := nonnegativeExcess X
  unfold excessCost at e
  push_cast at k
  by_cases z : total full X = 0
  · left
    rw [z] at k
    rw [z] at e
    norm_num at k e
    omega
  · right
    have b := crossing T
    have p : 0 ≤ (T : ℤ) * ((total full X : ℤ) - 1) :=
      mul_nonneg (by omega) (by omega)
    have d : -4 ≤ pairReward X := by unfold pairReward; split <;> norm_num
    have u : 1 ≤ (total full X : ℤ) := by omega
    linarith only [k,b,p,d,u]

theorem fixedClassification (T : ℕ) (X : Network) (h : total stock X = total stock flatState) :
    fixedMin T X ↔ freeCost pairReward T X =
      min (freeCost pairReward T flatState) (freeCost pairReward T polar) := by
  constructor
  · intro m
    apply le_antisymm (le_min (m _ h.symm) (m _ (trapped.2.1.trans h.symm)))
    rcases fixedFloor T X h with a|a
    · exact le_trans (min_le_left _ _) a
    · exact le_trans (min_le_right _ _) a
  · intro k Y hy
    rw [k]
    rcases fixedFloor T Y (hy.trans h) with a|a
    · exact le_trans (min_le_left _ _) a
    · exact le_trans (min_le_right _ _) a

abbrev SampleTime := Link → Fin 5 → ℕ
def readVotes (q : ℕ → EdgeLog) (r : SampleTime) (c : Link) (i : Fin 5) := q (r c i) c
def writeIf (stamp : Link → ℕ) (now : Link → ℕ) (fresh old : EdgeLog) : EdgeLog :=
  fun c => settle (stamp c) (now c) (fresh c) (old c)

theorem concurrentRepair (X : Network) (l : List Link) (q : ℕ → EdgeLog) (r : SampleTime)
    (h : ∀ c, (dissent (readVotes q r c) (relative X c)).card ≤ 2)
    (stamp now : Link → ℕ) (old : EdgeLog) :
    let w := writeIf stamp now (commitEdges X l (readVotes q r)) old
    (∀ c, w c = if stamp c = now c then relative (finishRun X l) c else old c) ∧
      total stock (finishRun X l) = total stock X := by
  obtain ⟨u,v⟩ := writeback X l (readVotes q r) h
  exact ⟨fun c => by simp only [writeIf,settle,u],v⟩

theorem noStaleOverwrite (n : ℕ) (a b x : FivePhase) :
    settle n (n+1) b (settle n n a x) = a := by simp [settle]


section Intrinsic
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV126 (observe stackEta observedKernel localAgreement)

theorem concatenate (X : Network) (l r : List Link) :
    finishRun X (l ++ r) = finishRun (finishRun X l) r := by
  induction l generalizing X with
  | nil => rfl
  | cons c l ih => exact ih (transport c X)

structure Stage where
  net : Network

abbrev Script (x y : Stage) := {l : List Link // finishRun x.net l = y.net}

def chain {x y z : Stage} (a : Script x y) (b : Script y z) : Script x z :=
  ⟨a.val ++ b.val,by rw [concatenate,a.property,b.property]⟩

instance stageCategory : Category.{0} Stage where
  Hom := Script
  id _ := ⟨[],rfl⟩
  comp a b := chain a b
  id_comp _ := Subtype.ext rfl
  comp_id a := Subtype.ext (List.append_nil a.val)
  assoc a b c := Subtype.ext (List.append_assoc a.val b.val c.val)

def traceAt {x y : Stage} (a : x ⟶ y) (f : Polygon) := history x.net f a.val

theorem traceComposition {x y z : Stage} (a : x ⟶ y) (b : y ⟶ z) (f : Polygon) :
    traceAt (a ≫ b) f = traceAt a f ++ traceAt b f := by
  change history x.net f (a.val ++ b.val) = history x.net f a.val ++ history y.net f b.val
  rw [historyComp,a.property]

theorem directedScript {x y : Stage} (a : x ⟶ y) (ne : a.val ≠ []) : ¬ IsIso a := by
  intro h
  have e := congrArg (fun t : x ⟶ x => t.val) (IsIso.hom_inv_id a)
  change a.val ++ (inv a).val = [] at e
  exact ne (List.append_eq_nil_iff.mp e).1

/-- Least coverage on actual runs. No history is identified by endpoint alone. -/
def runSite : GrothendieckTopology Stage := ⊥

def scriptSystem : Pseudofunctor (LocallyDiscrete Stageᵒᵖ) Cat.{0,0} where
  obj _ := Cat.of Stage
  map _ := 𝟙 (Cat.of Stage)
  map₂ _ := 𝟙 (𝟙 (Cat.of Stage))
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := (Category.id_comp _).symm
  map₂_whisker_left := by
    intros
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_whisker_right k h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_associator f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_left_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_right_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl

def scriptEta := actionContext runSite scriptSystem

def scriptRecovery :
    (stackEta runSite).app scriptSystem ≫
      extend runSite scriptSystem ((constructed runSite).out scriptSystem) scriptEta ≅ scriptEta :=
  recoverContext runSite scriptSystem

theorem scriptKernel (i x y : Stage) (a b : x ⟶ y) :
    (observe runSite scriptSystem i).map (X := x) (Y := y) a =
      (observe runSite scriptSystem i).map (X := x) (Y := y) b ↔
      localAgreement runSite scriptSystem i (a := x) (b := y) a b :=
  observedKernel runSite scriptSystem i (a := x) (b := y) a b

end Intrinsic
end
#print axioms settle
#print axioms probeCAS
#print axioms recurrent
#print axioms fair
#print axioms returns
#print axioms fairClosure
#print axioms copyRule
#print axioms frozen
#print axioms fairLock
#print axioms weakCriterion
#print axioms rotateAll
#print axioms rotatingStep
#print axioms rotatingLock
#print axioms Plateau
#print axioms plateauLaw
#print axioms escapes
#print axioms spread
#print axioms escapePair
#print axioms energyCount
#print axioms emptyCell
#print axioms countLaw
#print axioms zeroBarrier
#print axioms polarEscape
#print axioms excessCost
#print axioms nonnegativeExcess
#print axioms costIdentity
#print axioms vacuumStock
#print axioms globalMin
#print axioms bitCap
#print axioms scalarMinimum
#print axioms scalarBound
#print axioms groundStates
#print axioms fixedMin
#print axioms fixedFloor
#print axioms fixedClassification
#print axioms SampleTime
#print axioms readVotes
#print axioms writeIf
#print axioms concurrentRepair
#print axioms noStaleOverwrite
#print axioms concatenate
#print axioms Stage
#print axioms Script
#print axioms chain
#print axioms stageCategory
#print axioms traceAt
#print axioms traceComposition
#print axioms directedScript
#print axioms runSite
#print axioms scriptSystem
#print axioms scriptEta
#print axioms scriptRecovery
#print axioms scriptKernel
end KUOS.Architecture.DependentOriginationEtaV137
