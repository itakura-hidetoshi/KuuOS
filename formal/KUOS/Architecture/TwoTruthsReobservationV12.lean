import KUOS.Architecture.TwoTruthsReobservationV11

/-! Two truths v12. Least support on a full Boolean cube for the seven
action gates. The input family specifies the semantics of each world.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV12
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 12000000
open KUOS.Architecture.TwoTruthsReobservationV4
open KUOS.Architecture.TwoTruthsReobservationV5
open KUOS.Architecture.TwoTruthsReobservationV7
open KUOS.Architecture.TwoTruthsReobservationV8
open KUOS.Architecture.TwoTruthsReobservationV9
open KUOS.Architecture.TwoTruthsReobservationV10

open KUOS.Architecture.TwoTruthsReobservationV11

variable {m n k l t p q : Nat}

def traceBits (a : Gates) : List Bool :=
  [a.admitted, a.validated, a.retry, a.contextOK, a.descended, a.compatible, a.qualified]

theorem traceInjective : Function.Injective traceBits := by
  intro a b h
  cases a
  cases b
  simpa [traceBits] using h

variable (F : (Fin k → Bool) → List Bool)

def required : Finset (Fin k) :=
  Finset.univ.filter fun x => ∃ w : Fin k → Bool, ∃ b : Bool,
    F w ≠ F (Function.update w x b)

def Determines (D : Finset (Fin k)) : Prop :=
  ∀ a b : Fin k → Bool, (∀ x ∈ D, a x = b x) → F a = F b

theorem memRequired (x : Fin k) :
    x ∈ required F ↔ ∃ w : Fin k → Bool, ∃ b : Bool,
      F w ≠ F (Function.update w x b) := by
  simp only [required, Finset.mem_filter, Finset.mem_univ, true_and]

theorem changeOutside (S : Finset (Fin k)) (a b : Fin k → Bool)
    (inside : ∀ x ∈ required F, a x = b x)
    (outside : ∀ x ∉ S, a x = b x) : F a = F b := by
  induction S using Finset.induction_on generalizing a with
  | empty =>
    exact congrArg F (funext fun x => outside x (Finset.notMem_empty x))
  | @insert x S _ ih =>
    have step : F a = F (Function.update a x (b x)) := by
      by_contra bad
      have e := inside x ((memRequired F x).2 ⟨a, b x, bad⟩)
      apply bad
      apply congrArg F
      funext y
      by_cases ey : y = x
      · subst y
        rw [Function.update_self, e]
      · rw [Function.update_of_ne ey]
    refine step.trans (ih _ ?_ ?_)
    · intro y hy
      by_cases e : y = x
      · subst y
        simp only [Function.update_self]
      · rw [Function.update_of_ne e]
        exact inside y hy
    · intro y hy
      by_cases e : y = x
      · subst y
        simp only [Function.update_self]
      · rw [Function.update_of_ne e]
        exact outside y (by simp [e, hy])

theorem determinesIff (D : Finset (Fin k)) :
    Determines F D ↔ required F ⊆ D := by
  constructor
  · intro ok x hx
    obtain ⟨w, b, ne⟩ := (memRequired F x).1 hx
    by_contra miss
    apply ne
    apply ok
    intro y hy
    have h : y ≠ x := fun e => miss (e ▸ hy)
    rw [Function.update_of_ne h]
  · intro sub a b agree
    exact changeOutside F Finset.univ a b (fun x hx => agree x (sub hx))
      (fun x hx => False.elim (hx (Finset.mem_univ x)))

structure Packet (l : Nat) where
  old : Fin (l+2) → Row
  fresh : Fin (l+2) → Row
  claim : String
  rebuild : String → String

def checked (z : Packet l) (s : Subject) : Bool :=
  packetGate z.old z.fresh z.claim z.rebuild s.carrier

variable (i : Fin n) (B : (Fin k → Bool) → Batch m n)
  (L : (Fin k → Bool) → Packet l) (R : (Fin k → Bool) → Packet t)

def evaluated (w : Fin k → Bool) : Batch m n :=
  let b := B w
  { b with descent := fun j => if j = i then
      checked (L w) (snapshot b (b.source i)) && checked (R w) (snapshot b (b.target i))
    else b.descent j }

def readings (w : Fin k → Bool) : List Bool :=
  traceBits (lane (evaluated i B L R w) i)

theorem laneDetermined (a b : Fin k → Bool)
    (agree : ∀ x ∈ required (readings i B L R), a x = b x) :
    lane (evaluated i B L R a) i = lane (evaluated i B L R b) i :=
  traceInjective ((determinesIff (readings i B L R) _).2 (fun _ hx => hx) a b agree)

theorem phaseDetermined (a b : Fin k → Bool)
    (agree : ∀ x ∈ required (readings i B L R), a x = b x)
    (s : Schedule n) (cut : Nat) :
    phaseAt (evaluated i B L R a) s i cut = phaseAt (evaluated i B L R b) s i cut := by
  have eq := laneDetermined i B L R a b agree
  have sh : sharedRead (evaluated i B L R a) = sharedRead (evaluated i B L R b) :=
    congrArg Gates.retry eq
  have clk : clock (evaluated i B L R a) s i cut = clock (evaluated i B L R b) s i cut := by
    induction cut with
    | zero => rfl
    | succ u ih => simp only [clock, ih, sh]
  simp only [phaseAt, state, clk, eq]

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)


def viaEta (r : Fin (p+2) → Fin (l+2)) (z : Packet l) (s : Subject) : Bool :=
  packetGate (transported W A hi hn c r z.old) (transported W A hi hn c r z.fresh)
    z.claim z.rebuild s.carrier

theorem viaEtaEq (r : Fin (p+2) → Fin (l+2)) (hr : Function.Surjective r)
    (z : Packet l) (s : Subject) : viaEta W A hi hn c r z s = checked z s := by
  have eq : viaEta W A hi hn c r z s = true ↔ checked z s = true :=
    packetEtaIff z.old z.fresh z.claim z.rebuild s.carrier W A hi hn c r hr
  cases e₁ : viaEta W A hi hn c r z s <;> cases e₂ : checked z s <;> first | rfl | simp [e₁, e₂] at eq

variable (f : Fin (p+2) → Fin (l+2)) (g : Fin (q+2) → Fin (t+2))

def etaReadings (a : Fin k → Bool) : List Bool :=
  let b := B a
  let x := snapshot b (b.source i)
  let y := snapshot b (b.target i)
  traceBits {lane b i with
    descended := viaEta W A hi hn c f (L a) x && viaEta W A hi hn c g (R a) y
    compatible := permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y))
    qualified := executionEligible (recover W A hi hn c (present W A hi hn c y))
      (b.action i) (b.current i)}

theorem etaReadingsEq (hf : Function.Surjective f) (hg : Function.Surjective g) :
    etaReadings i B L R W A hi hn c f g = readings i B L R := by
  funext a
  simp only [etaReadings, viaEtaEq W A hi hn c f hf, viaEtaEq W A hi hn c g hg,
    etaClassify, recoverPresent, readings, evaluated, lane, ↓reduceIte]
  all_goals rfl

theorem etaLeast (hf : Function.Surjective f) (hg : Function.Surjective g)
    (D : Finset (Fin k)) :
    Determines (etaReadings i B L R W A hi hn c f g) D ↔
      required (readings i B L R) ⊆ D := by
  rw [etaReadingsEq i B L R W A hi hn c f g hf hg]
  exact determinesIff _ _

variable (h : History m n) (world : Nat → Fin k → Bool)
  (updates : Nat → Fin k → Bool)

def assembled : History m n :=
  {h with batch := fun e => evaluated i B L R (world e)}

def alarm : Nat → Bool := hit (required (readings i B L R)) updates

theorem derivedConvergence
    (base : BaseStable (assembled i B L R h world))
    (tags : ∀ e, boundTo (assembled i B L R h world) i e = true)
    (fair : ∀ e, Fair (schedule (assembled i B L R h world) e) i)
    (reply : ∀ e, Responsive ((assembled i B L R h world).batch e)
      (schedule (assembled i B L R h world) e)) :
    StableAction (projected (assembled i B L R h world) (alarm i B L R updates)) i ↔
      ∀ x ∈ required (readings i B L R), EventuallyOff (fun u => updates u x) :=
  localConvergenceIff (assembled i B L R h world) i _ updates base tags fair reply

theorem derivedOutside (other : Nat → Fin k → Bool)
    (agree : ∀ u, ∀ x ∈ required (readings i B L R), updates u x = other u x) :
    projected h (alarm i B L R updates) = projected h (alarm i B L R other) :=
  outsideIrrelevant h _ updates other agree

theorem derivedReply (e age : Nat)
    (ok : localPhase (projected (assembled i B L R h world) (alarm i B L R updates)) i e age = .halt .eligible)
    (need : ∃ j : Fin n, admitted (inquiry ((assembled i B L R h world).batch e) j) = true ∧
      retryPair (recover W A hi hn c (present W A hi hn c
        (((assembled i B L R h world).batch e).before (((assembled i B L R h world).batch e).source j))))
        (recover W A hi hn c (present W A hi hn c
          (((assembled i B L R h world).batch e).before (((assembled i B L R h world).batch e).target j)))) ((assembled i B L R h world).batch e).validated false = true) :
    ∃ u < age, ((assembled i B L R h world).events e).response u = true ∧ (assembled i B L R h world).replyTag e u = e ∧
      ∀ v, u ≤ v → v < age → (alarm i B L R updates) (origin (assembled i B L R h world) (alarm i B L R updates) e + v) ≠ true ∧
        ((assembled i B L R h world).events e).revoked i v ≠ true :=
  localEtaReply (assembled i B L R h world) i (alarm i B L R updates) W A hi hn c e age ok need

theorem derivedEtaIff (hf : Function.Surjective f) (hg : Function.Surjective g)
    (e cut : Nat)
    (same : (R (world e)).rebuild = (L (world e)).rebuild)
    (done : 6 ≤ clock ((assembled i B L R h world).batch e)
      (schedule (projected (assembled i B L R h world) (alarm i B L R updates)) e) i cut) :
    let h := assembled i B L R h world
    let signal := alarm i B L R updates
    let b := h.batch e
    let s := schedule (projected h signal) e
    let x := snapshot b (b.source i)
    let y := snapshot b (b.target i)
    let leftGate := packetGate (transported W A hi hn c f (L (world e)).old) (transported W A hi hn c f (L (world e)).fresh)
      (L (world e)).claim (L (world e)).rebuild x.carrier
    let rightGate := packetGate (transported W A hi hn c g (R (world e)).old) (transported W A hi hn c g (R (world e)).fresh)
      (R (world e)).claim (R (world e)).rebuild y.carrier
    let machine := {lane b i with
      descended := leftGate && rightGate
      compatible := permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y))
      qualified := executionEligible (recover W A hi hn c (present W A hi hn c y))
        (b.action i) (b.current i)}
    (boundTo h i e = true ∧ clean s i cut = true ∧ run machine (clock b s i cut) .admission = .halt .eligible) ↔
      (h.initialTag e i = e ∧ h.currentTag e i = e) ∧
      (∀ u < cut, pulse h signal e (origin h signal e) u ≠ true ∧ (h.events e).revoked i u ≠ true) ∧
      admitted (inquiry b i) = true ∧ b.validated = true ∧ scopeValid b = true ∧
      ((packetGate (L (world e)).old (L (world e)).fresh (L (world e)).claim (L (world e)).rebuild x.carrier = true ∧
        packetGate (R (world e)).old (R (world e)).fresh (R (world e)).claim (R (world e)).rebuild y.carrier = true ∧ Compatible x y) ∧
        Ready y (b.action i) (b.current i)) ∧ (b.action i).direct = true := by
  rw [same]
  exact localEtaIff (assembled i B L R h world) i W A hi hn c (alarm i B L R updates) e cut done
    (L (world e)).old (L (world e)).fresh (R (world e)).old (R (world e)).fresh
    (L (world e)).claim (R (world e)).claim (L (world e)).rebuild f hf g hg

end

#print axioms traceBits
#print axioms traceInjective
#print axioms required
#print axioms Determines
#print axioms memRequired
#print axioms changeOutside
#print axioms determinesIff
#print axioms Packet
#print axioms checked
#print axioms evaluated
#print axioms readings
#print axioms laneDetermined
#print axioms phaseDetermined
#print axioms viaEta
#print axioms viaEtaEq
#print axioms etaReadings
#print axioms etaReadingsEq
#print axioms etaLeast
#print axioms assembled
#print axioms alarm
#print axioms derivedConvergence
#print axioms derivedOutside
#print axioms derivedReply
#print axioms derivedEtaIff
end KUOS.Architecture.TwoTruthsReobservationV12
