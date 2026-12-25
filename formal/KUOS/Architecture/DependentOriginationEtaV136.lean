import KUOS.Architecture.DependentOriginationEtaV135

/-! Distributed arbitration and action contexts. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV136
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
set_option maxHeartbeats 110000000
set_option maxRecDepth 16384



def touches (c : Link) (f : Polygon) : Bool := decide (f = tailFace c ∨ f = headFace c)
def ports (f : Polygon) := deck.filter (fun c => touches c f)

/-- Each endpoint stores its own static incidence list. No state read outside the star. -/
def grant (rank : Link → ℕ) (X : Network) (c : Link) (star : List Link) :=
  star.all (fun d => !(wants X d) || decide (rank c ≤ rank d))

def accept (rank : Link → ℕ) (X : Network) (c : Link) (a b : List Link) :=
  wants X c && grant rank X c a && grant rank X c b

def winner (rank : Link → ℕ) (X : Network) (c : Link) :=
  accept rank X c (ports (tailFace c)) (ports (headFace c))

theorem grantLaw (r : Link → ℕ) (X : Network) (c : Link) (f : Polygon) :
    grant r X c (ports f) = true ↔
    ∀ d, touches d f = true → wants X d = true → r c ≤ r d := by
  simp only [grant,List.all_eq_true,ports,List.mem_filter]
  constructor
  · intro h d hd w
    simpa [w] using h d ⟨completeDeck d,hd⟩
  · intro h d hd
    cases w : wants X d with
    | false => simp
    | true => simp [h d hd.2 w]

theorem priority (r : Link → ℕ) (X : Network) (c : Link) (h : winner r X c = true) :
    wants X c = true ∧ ∀ f, touches c f = true → ∀ d, touches d f = true →
      wants X d = true → r c ≤ r d := by
  simp only [winner,accept,Bool.and_eq_true,grantLaw] at h
  refine ⟨h.1.1,?_⟩
  intro f hf
  unfold touches at hf
  rcases of_decide_eq_true hf with e|e
  · subst f
    exact h.1.2
  · subst f
    exact h.2

theorem exclusive (r : Link → ℕ) (inj : Function.Injective r) (X : Network)
    (c d : Link) (a : winner r X c = true) (b : winner r X d = true)
    (f : Polygon) (u : touches c f = true) (v : touches d f = true) : c = d := by
  have i := priority r X c a
  have j := priority r X d b
  exact inj (le_antisymm (i.2 f u d v j.1) (j.2 f v c u i.1))

theorem live (r : Link → ℕ) (X : Network) :
    (∃ c, winner r X c = true) ↔ ∃ c, wants X c = true := by
  constructor
  · rintro ⟨c,h⟩
    exact ⟨c,(priority r X c h).1⟩
  · rintro ⟨c,h⟩
    let s := Finset.univ.filter (fun d => wants X d = true)
    obtain ⟨d,hd,m⟩ := Finset.exists_min_image s r
      (show s.Nonempty from ⟨c,Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩⟩)
    have k (f : Polygon) : grant r X d (ports f) = true :=
      (grantLaw _ _ _ _).mpr (fun e _ w => m e (Finset.mem_filter.mpr ⟨Finset.mem_univ _,w⟩))
    refine ⟨d,?_⟩
    rw [winner,accept,(Finset.mem_filter.mp hd).2,k,k]
    rfl

def smoke := accept (fun _ => 0) (fun f => if f = tailFace (liftPort (⟨.north,.s0⟩,false))
  then (0,2) else (0,0)) (liftPort (⟨.north,.s0⟩,false)) [liftPort (⟨.north,.s0⟩,false)] [liftPort (⟨.north,.s0⟩,false)]

noncomputable section

theorem stopLaw (r : Link → ℕ) (X : Network) :
    (¬ ∃ c, winner r X c = true) ↔ ∀ c, total energy X ≤ total energy (transport c X) := by
  rw [live]
  rw [not_exists]
  exact forall_congr' (fun c => by rw [← (improves X c).1,not_lt])

theorem untouched (X : Network) (c : Link) (f : Polygon) (h : touches c f ≠ true) :
    transport c X f = X f := by
  simp [touches] at h
  simp [transport,h.1,h.2]

theorem parallelMoves (r : Link → ℕ) (inj : Function.Injective r) (X : Network)
    (c d : Link) (a : winner r X c = true) (b : winner r X d = true) (ne : c ≠ d) :
    transport d (transport c X) = transport c (transport d X) ∧
    total energy (transport d (transport c X)) < total energy X := by
  have sep (f : Polygon) (h : touches d f = true) : touches c f ≠ true :=
    fun k => ne (exclusive r inj X c d a b f k h)
  have off (f : Polygon) (h : touches c f = true) : touches d f ≠ true :=
    fun k => sep f k h
  have dt := untouched X c (tailFace d) (sep _ (by simp [touches]))
  have dh := untouched X c (headFace d) (sep _ (by simp [touches]))
  have ct := untouched X d (tailFace c) (off _ (by simp [touches]))
  have ch := untouched X d (headFace c) (off _ (by simp [touches]))
  constructor
  · funext f
    by_cases h : touches d f = true
    · rw [untouched (transport d X) c f (sep f h)]
      have z := untouched X c f (sep f h)
      simp only [transport] at dt dh z ⊢
      simp only [dt,dh,z]
    · rw [untouched (transport c X) d f h]
      simp only [transport] at ct ch ⊢
      have z := untouched X d f h
      simp only [transport] at z
      simp only [ct,ch,z]
  · apply lt_trans _ ((improves X c).1.mpr (priority r X c a).1)
    apply (improves _ d).1.mpr
    rw [wants,dt,dh]
    exact (priority r X d b).1

theorem batchStock (X : Network) (l : List Link) :
    total stock (finishRun X l) = total stock X := by
  induction l generalizing X with
  | nil => rfl
  | cons c l ih => rw [finishRun,ih,conserved]


/-- Unforced local copying. The order of activations is not fixed. -/
def imitate (c : Link) (X : Network) := align (X (tailFace c)).1 c X
def imitateRun (X : Network) : List Link → Network
  | [] => X
  | c::l => imitateRun (imitate c X) l

theorem realizable (p : FivePhase) (X : Network) (n : ℕ) :
    ∃ l, l.length ≤ n ∧ imitateRun X l = restore p X n := by
  induction n generalizing X with
  | zero => exact ⟨[],le_rfl,rfl⟩
  | succ n ih =>
    rw [restore]
    cases e : scan (boundary p X) deck with
    | none => exact ⟨[],Nat.zero_le _,rfl⟩
    | some c =>
      have h := scanSound _ _ _ e
      unfold boundary at h
      have t := (of_decide_eq_true h).1
      obtain ⟨l,k,u⟩ := ih (align p c X)
      exact ⟨c::l,Nat.succ_le_succ k,by rw [imitateRun,imitate,t,u]⟩

theorem attainable (X : Network) (f : Polygon) :
    ∃ l, l.length ≤ 32 ∧ sync (imitateRun X l) := by
  obtain ⟨l,k,h⟩ := realizable (X f).1 X 32
  exact ⟨l,k,by rw [h]; exact afterInteraction X f⟩

theorem breakSync : sync central ∧ ¬ sync (bounce rightPort (bounce leftPort central)) := by
  refine ⟨?_,coupled.2⟩
  intro f g
  unfold central
  split <;> split <;> rfl

def minimumAtMass (X : Network) :=
  ∀ Y, total stock Y = total stock X → total energy X ≤ total energy Y

theorem complementLaw (X : Network) :
    total energy X + total bits X = 2 * total stock X := by
  have h : ∀ a : Cell, energy a + bits a = 2 * stock a := by decide
  simp only [total,← Finset.sum_add_distrib,Finset.mul_sum,h]

def flatState : Network := fun _ => (0,1)
def polar : Network := fun f =>
  if f = .pentagon .north then (0,2) else if f = .pentagon .south then (0,0) else (0,1)

theorem flatOptimal : minimumAtMass flatState := by
  intro Y h
  have k : ∀ a : Cell, stock a ≤ energy a := by decide
  have u : total energy flatState = total stock flatState := by
    apply Finset.sum_congr rfl
    intro f _
    rfl
  rw [u,← h]
  exact Finset.sum_le_sum (fun f _ => k (Y f))

theorem trapped : selectPort polar = none ∧ total stock polar = total stock flatState ∧
    total energy polar = total energy flatState + 2 ∧ ¬ minimumAtMass polar := by
  have q : ∀ c, wants polar c = false := by decide
  have pt (f : Polygon) :
      stock (polar f) + (if Polygon.pentagon .south = f then 1 else 0) =
      stock (flatState f) + (if Polygon.pentagon .north = f then 1 else 0) := by
    exact (by decide : ∀ g : Polygon,
      stock (polar g) + (if Polygon.pentagon .south = g then 1 else 0) =
      stock (flatState g) + (if Polygon.pentagon .north = g then 1 else 0)) f
  have pe : ∀ f : Polygon,
      energy (polar f) + (if Polygon.pentagon .south = f then 1 else 0) =
      energy (flatState f) + (if Polygon.pentagon .north = f then 3 else 0) := by decide
  have s := Finset.sum_congr (rfl : (Finset.univ : Finset Polygon) = Finset.univ) (fun f _ => pt f)
  have e := Finset.sum_congr (rfl : (Finset.univ : Finset Polygon) = Finset.univ) (fun f _ => pe f)
  simp [Finset.sum_add_distrib] at s e
  have m : total stock polar = total stock flatState := s
  have v : total energy polar = total energy flatState + 2 := by unfold total; omega
  refine ⟨(scanNone _ _).mpr (fun c _ => q c),m,v,?_⟩
  intro h
  have z := h flatState m.symm
  omega

def freeCost (I : Network → ℤ) (T : ℕ) (X : Network) : ℤ :=
  (total energy X : ℤ) + I X - (T : ℤ) * total bits X

theorem costGap (I : Network → ℤ) (T : ℕ) (X Y : Network)
    (h : total stock X = total stock Y) :
    freeCost I T X - freeCost I T Y =
    (1 + (T : ℤ)) * ((total energy X : ℤ) - total energy Y) + I X - I Y := by
  have k : (total bits X : ℤ) - total bits Y = (total energy Y : ℤ) - total energy X := by
    have a := complementLaw X
    have b := complementLaw Y
    omega
  unfold freeCost
  linear_combination -(T : ℤ) * k

/-- A two-site interaction rewarding a full/empty pair. -/
def pairReward (X : Network) : ℤ :=
  if stock (X (.pentagon .north)) = 2 ∧ stock (X (.pentagon .south)) = 0 then -4 else 0

theorem crossing (T : ℕ) :
    freeCost pairReward T polar - freeCost pairReward T flatState = 2 * (T : ℤ) - 2 := by
  rw [costGap _ _ _ _ trapped.2.1,trapped.2.2.1,
    show pairReward polar = -4 by decide,show pairReward flatState = 0 by decide]
  push_cast
  ring


abbrev EdgeLog := Link → FivePhase
def relative (X : Network) : EdgeLog := fun c => (X (headFace c)).1 - (X (tailFace c)).1
def increment (X : Network) (l : List Link) (f : Polygon) :=
  (finishRun X l f).1 - (X f).1
def commitEdges (X : Network) (l : List Link) (Q : Link → Fin 5 → FivePhase) : EdgeLog :=
  fun c => major (Q c) + increment X l (headFace c) - increment X l (tailFace c)

theorem writeback (X : Network) (l : List Link) (Q : Link → Fin 5 → FivePhase)
    (h : ∀ c, (Finset.univ.filter (fun i => Q c i ≠ relative X c)).card ≤ 2) :
    commitEdges X l Q = relative (finishRun X l) ∧ total stock (finishRun X l) = total stock X := by
  refine ⟨?_,batchStock X l⟩
  funext c
  have t : major (Q c) = relative X c := majorLaw _ _ (h c)
  unfold commitEdges
  rw [t]
  unfold relative increment
  abel


section Interpretation
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.C60PhaseObservationV1
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV125 (universalHom constructed)
open KUOS.Architecture.DependentOriginationEtaV126 (observe stackEta)
open KUOS.Architecture.DependentOriginationEtaV127 (localReturn)
universe u
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Z : StackObjects J)


def actionContext := (stackEta J).app F

def recoverContext :
    (stackEta J).app F ≫ extend J F ((constructed J).out F) (actionContext J F) ≅
      actionContext J F :=
  comparison J F _ (actionContext J F)

variable (g : NativeC60FivePhaseGauge) (v : Vertex) (i : K)
    {A : F.obj ⟨op i⟩} (L : Dart → WuxingRelation → (A ⟶ A))


def actionLog (X : Network) (f : Polygon) (l : List Link) :=
  (observe J F i).map (execute g v L (X f).1 (history X f l))

theorem logComp (X : Network) (f : Polygon) (l r : List Link) :
    actionLog J F g v i L X f (l ++ r) =
    actionLog J F g v i L X f l ≫ actionLog J F g v i L (finishRun X l) f r :=
  etaCompose J F g v i L X f l r

theorem logRecovery (X : Network) (f : Polygon) (l : List Link) :
    let b := ((recoverContext J F).hom.as.app ⟨op i⟩).toNatTrans.app A
    ((extend J F ((constructed J).out F) (actionContext J F)).app ⟨op i⟩).toFunctor.map
      (actionLog J F g v i L X f l) ≫ b = b ≫ actionLog J F g v i L X f l :=
  etaTransport J F ((constructed J).out F) g v i L (actionContext J F) X f l

end Interpretation
end
#print axioms touches
#print axioms ports
#print axioms grant
#print axioms accept
#print axioms winner
#print axioms grantLaw
#print axioms priority
#print axioms exclusive
#print axioms live
#print axioms smoke
#print axioms stopLaw
#print axioms untouched
#print axioms parallelMoves
#print axioms batchStock
#print axioms imitate
#print axioms imitateRun
#print axioms realizable
#print axioms attainable
#print axioms breakSync
#print axioms minimumAtMass
#print axioms complementLaw
#print axioms flatState
#print axioms polar
#print axioms flatOptimal
#print axioms trapped
#print axioms freeCost
#print axioms costGap
#print axioms pairReward
#print axioms crossing
#print axioms EdgeLog
#print axioms relative
#print axioms increment
#print axioms commitEdges
#print axioms writeback
#print axioms actionContext
#print axioms recoverContext
#print axioms actionLog
#print axioms logComp
#print axioms logRecovery
end KUOS.Architecture.DependentOriginationEtaV136
