import KUOS.Architecture.C60StrictPolarReal

/-! A faithful semilinear lift of the role action to the two polar fibres.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The reflection uses a fixed reference real structure for transport.
The local projector still uses the moving pole. No graph action of S is assumed. -/
namespace KUOS.Architecture.C60PolarEquivariance
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.WuxingCyclicPaths
open Kuu.F112.Physical
set_option autoImplicit false
noncomputable section

abbrev State := C60PolarEnd × FivePhase × ℂ

def move (g : D5) (p : C60PolarEnd) :=
  if g.b then c60PolarOpposite p else p

def transport (c : Bool) (g : D5) (z : ℂ) : ℂ :=
  if g.b then c60PolarComplexConjugation c .north z else z

def lift (c : Bool) (g : D5) (u : State) : State :=
  (move g u.1, act g u.2.1, transport c g u.2.2)

theorem movingSquare (c : Bool) (p : C60PolarEnd) (z : ℂ) :
    c60PolarComplexConjugation c (c60PolarOpposite p)
      (c60PolarComplexConjugation c p z) = -z := by
  rw [c60PolarFlip_changesConjugation, c60PolarComplexConjugation_involutive c p z]

theorem movingObstruction (c : Bool) (p : C60PolarEnd) :
    c60PolarComplexConjugation c (c60PolarOpposite p)
      (c60PolarComplexConjugation c p 1) ≠ 1 := by
  rw [movingSquare]
  norm_num

theorem moveMul : ∀ (g h : D5) (p : C60PolarEnd),
    move (g*h) p = move g (move h p) := by decide

theorem transportMul (c : Bool) (g h : D5) (z : ℂ) :
    transport c (g*h) z = transport c g (transport c h z) := by
  have hb : (g*h).b = xor g.b h.b := rfl
  unfold transport
  rw [hb]
  cases g.b <;> cases h.b <;> first | rfl | exact (c60PolarComplexConjugation_involutive c .north z).symm

theorem semilinear (c : Bool) (g : D5) (a z w : ℂ) :
    transport c g (a*z+w) =
      (if g.b then star a else a) * transport c g z + transport c g w := by
  unfold transport
  cases g.b
  · rfl
  · exact (conjugationAdd c .north (a*z) w).trans
      (congrArg (fun t => t + c60PolarComplexConjugation c .north w)
        (conjugateScalar c .north a z))

theorem liftOne (c : Bool) (u : State) : lift c 1 u = u := by
  unfold lift
  rw [actionOne]
  rfl

theorem liftMul (c : Bool) (g h : D5) (u : State) :
    lift c (g*h) u = lift c g (lift c h u) := by
  unfold lift
  rw [moveMul, actionLaw, transportMul]

@[reducible] def polarAction (c : Bool) : MulAction D5 State where
  smul := lift c
  one_smul := liftOne c
  mul_smul := liftMul c

theorem liftFaithful (c : Bool) (g h : D5) (e : lift c g = lift c h) : g = h := by
  apply KUOS.Architecture.C60PoleExchange.faithful g h
  funext x
  exact congrArg (fun u : State => u.2.1) (congrFun e (.north,x,0))

theorem phaseSteps (c : Bool) (p : C60PolarEnd) (x : FivePhase) (z : ℂ) :
    lift c S (p,x,z) = (p,generationPhase x,z) ∧
    lift c (S^2) (p,x,z) = (p,controlPhase x,z) := by
  unfold lift
  dsimp only
  rw [(generators x).1, (generators x).2.2]
  exact ⟨rfl,rfl⟩

theorem physicalLift (c : Bool) (p : C60PolarEnd) (s : Slot) (z : ℂ) :
    flipDart (incidentDart (center p) s) =
      incidentDart (center (c60PolarOpposite p)) (ringSlot (-slotIndex s)) ∧
    lift c Y (p, role (center p) (slotIndex s), z) =
      (c60PolarOpposite p, role (center (c60PolarOpposite p))
        (slotIndex (ringSlot (-slotIndex s))), c60PolarComplexConjugation c .north z) := by
  rw [center_exchange]
  obtain ⟨ha,hb⟩ := physicalExchange (center p) s
  refine ⟨ha, ?_⟩
  rw [hb]
  unfold lift
  dsimp only
  rw [(generators _).2.1]
  rfl

theorem conjugateStep (c : Bool) (u : State) :
    lift c Y (lift c S (lift c Y u)) = lift c S⁻¹ u := by
  rw [← liftMul, ← liftMul, dihedral.2.2.2.2]

/-- true selects the positive eigenspace. -/
def component (c : Bool) (p : C60PolarEnd) (b : Bool) (z : ℂ) :=
  if b then c60PolarYangProjection c p z else c60PolarYinProjection c p z

theorem exchange (c : Bool) (p : C60PolarEnd) (b : Bool) (z : ℂ) :
    component c (c60PolarOpposite p) (!b) z = component c p b z := by
  cases b
  · exact c60PolarFlip_exchangesProjections c p z
  · exact c60PolarFlip_exchangesOtherProjection c p z

theorem commute (c : Bool) (p : C60PolarEnd) (b : Bool) (z : ℂ) :
    component c p b (c60PolarComplexConjugation c .north z) =
      c60PolarComplexConjugation c .north (component c p b z) := by
  cases c <;> cases p <;> cases b <;>
    simp [component, c60PolarYangProjection, c60PolarYinProjection,
      c60PolarComplexConjugation, div_eq_mul_inv, star_mul] <;> ring

theorem componentTransport (c : Bool) (g : D5) (p : C60PolarEnd) (b : Bool) (z : ℂ) :
    component c (move g p) (xor g.b b) (transport c g z) =
      transport c g (component c p b z) := by
  unfold move transport
  cases g.b
  · cases b <;> rfl
  · change component c (c60PolarOpposite p) (xor true b) _ = _
    rw [show xor true b = !b by cases b <;> rfl]
    exact (exchange c p b _).trans (commute c p b z)

def project (c b : Bool) (u : State) : State :=
  (u.1,u.2.1,component c u.1 b u.2.2)

theorem equivariant (c b : Bool) (g : D5) (u : State) :
    project c (xor g.b b) (lift c g u) = lift c g (project c b u) := by
  exact congrArg (fun t : ℂ => (move g u.1, act g u.2.1, t))
    (componentTransport c g u.1 b u.2.2)

#print axioms movingSquare
#print axioms movingObstruction
#print axioms moveMul
#print axioms transportMul
#print axioms semilinear
#print axioms liftOne
#print axioms liftMul
#print axioms liftFaithful
#print axioms phaseSteps
#print axioms physicalLift
#print axioms conjugateStep
#print axioms exchange
#print axioms commute
#print axioms componentTransport
#print axioms equivariant

end
end KUOS.Architecture.C60PolarEquivariance
