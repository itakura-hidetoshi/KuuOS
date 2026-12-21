import KUOS.Architecture.C60PolarEquivariance

/-! The moving-pole sign gives a non-split central double cover.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
A chosen two-bit chart links the four signed pole positions to actual
flags on each fixed edge. It does not assert a global graph rotation. -/
namespace KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.C60PolarEquivariance
open KUOS.Architecture.WuxingCyclicPaths
open Kuu.F112.Physical
set_option autoImplicit false
set_option maxHeartbeats 8000000
set_option maxRecDepth 16000
noncomputable section

structure Cover where
  base : D5
  neg : Bool
  deriving DecidableEq, Fintype

def times (g h : Cover) : Cover :=
  ⟨g.base*h.base, xor (xor g.neg h.neg) (g.base.b && h.base.b)⟩

instance : Group Cover where
  mul := times
  one := ⟨1,false⟩
  inv g := ⟨g.base⁻¹, xor g.neg g.base.b⟩
  mul_assoc := by
    change ∀ g h k, times (times g h) k = times g (times h k)
    intro g h k
    unfold times
    rw [mul_assoc]
    have hb : ∀ x y : D5, (x*y).b = xor x.b y.b := fun _ _ => rfl
    simp only [hb]
    cases g.neg <;> cases h.neg <;> cases k.neg <;>
      cases g.base.b <;> cases h.base.b <;> cases k.base.b <;> rfl
  one_mul := by decide
  mul_one := by decide
  inv_mul_cancel := by decide

def down : Cover →* D5 where
  toFun := Cover.base
  map_one' := rfl
  map_mul' _ _ := rfl

def central : Cover := ⟨1,true⟩
def turn : Cover := ⟨Y,false⟩
def step : Cover := ⟨S,false⟩

theorem size : Fintype.card Cover = 20 := by decide

theorem onto : Function.Surjective down := fun g => ⟨⟨g,false⟩,rfl⟩

theorem twoSheets : ∀ g h : Cover,
    g.base = h.base ↔ g = h ∨ g = central*h := by decide

theorem kernelPair (g : Cover) : down g = 1 ↔ g = 1 ∨ g = central := by
  simpa only [mul_one] using twoSheets g 1

theorem centralSign : central ≠ 1 ∧ central^2 = 1 ∧
    ∀ g : Cover, central*g = g*central ∧ central*g ≠ g := by decide

theorem relations : turn^2 = central ∧ turn^4 = 1 ∧ step^5 = 1 ∧
    turn*step*turn⁻¹ = step⁻¹ := by decide

theorem normal : ∀ g : Cover, ∃ i : Fin 5, ∃ j : Fin 4,
    g = step^i.val * turn^j.val := by decide

theorem reflectionSquare : ∀ g : Cover, g.base.b = true → g^2 = central := by decide

theorem nonsplit : ¬ ∃ s : D5 →* Cover, ∀ g, down (s g) = g := by
  rintro ⟨s,hs⟩
  have h : (s Y).base = Y := hs Y
  have hb : (s Y).base.b = true := by rw [h]; rfl
  apply centralSign.1
  rw [← reflectionSquare (s Y) hb, ← map_pow, dihedral.2.2.1, map_one]

def southBit : C60PolarEnd → Bool
  | .north => false
  | .south => true

def parity (g : Cover) (p : C60PolarEnd) : Bool :=
  xor g.neg (g.base.b && southBit p)

def signed (b : Bool) (z : ℂ) := if b then -z else z

theorem parityMul : ∀ (g h : Cover) (p : C60PolarEnd),
    parity (g*h) p = xor (parity g (move h.base p)) (parity h p) := by decide

theorem signs (a b : Bool) (z : ℂ) :
    signed (xor a b) z = signed a (signed b z) := by
  cases a <;> cases b <;> simp [signed]

theorem transportSign (c : Bool) (g : D5) (b : Bool) (z : ℂ) :
    transport c g (signed b z) = signed b (transport c g z) := by
  cases c <;> cases b <;> cases hb : g.b <;>
    simp [signed, transport, hb, c60PolarComplexConjugation]

def run (c : Bool) (g : Cover) (u : State) : State :=
  (move g.base u.1, act g.base u.2.1, signed (parity g u.1) (transport c g.base u.2.2))

theorem runOne (c : Bool) (u : State) : run c 1 u = u := by
  change lift c 1 u = u
  exact liftOne c u

theorem runMul (c : Bool) (g h : Cover) (u : State) :
    run c (g*h) u = run c g (run c h u) := by
  have hb : (g*h).base = g.base*h.base := rfl
  unfold run
  dsimp only
  rw [hb, moveMul, actionLaw, transportMul, parityMul, signs, transportSign]

@[reducible] def movingAction (c : Bool) : MulAction Cover State where
  smul := run c
  one_smul := runOne c
  mul_smul := runMul c

theorem movingTurn (c : Bool) (u : State) :
    run c turn u = (c60PolarOpposite u.1, yin u.2.1,
      c60PolarComplexConjugation c u.1 u.2.2) := by
  obtain ⟨p,x,z⟩ := u
  change (move Y p,act Y x,signed (parity turn p) (transport c Y z)) =
    (c60PolarOpposite p,yin x,c60PolarComplexConjugation c p z)
  rw [(generators x).2.1]
  cases p
  · rfl
  · exact congrArg (fun t : ℂ => (C60PolarEnd.north,yin x,t))
      (c60PolarFlip_changesConjugation c .north z).symm

theorem residual (c : Bool) (u : State) :
    run c turn (run c turn u) = (u.1,u.2.1,-u.2.2) := by
  rw [movingTurn, movingTurn]
  dsimp only
  rw [movingSquare, yinTwice, c60PolarOpposite_involutive u.1]

theorem signAction (c : Bool) (u : State) :
    run c central u = (u.1,u.2.1,-u.2.2) := by
  rw [← relations.1, pow_two, runMul, residual]

theorem faithfulRun (c : Bool) (g h : Cover) (he : run c g = run c h) : g = h := by
  have hb : g.base = h.base := by
    apply KUOS.Architecture.C60PoleExchange.faithful
    funext x
    exact congrArg (fun u : State => u.2.1) (congrFun he (.north,x,1))
  rcases (twoSheets g h).mp hb with e | e
  · exact e
  · have hh := congrFun he (run c h⁻¹ (.north,0,1))
    rw [e, ← runMul, ← runMul, mul_assoc, mul_inv_cancel, mul_one,
      runOne, signAction] at hh
    have bad : -(1 : ℂ) = 1 := congrArg (fun u : State => u.2.2) hh
    norm_num at bad

theorem componentSign (c b a : Bool) (p : C60PolarEnd) (z : ℂ) :
    component c p b (signed a z) = signed a (component c p b z) := by
  cases a
  · rfl
  · cases c <;> cases b <;> cases p <;>
      simp [signed, component, c60PolarYangProjection, c60PolarYinProjection,
        c60PolarComplexConjugation] <;> ring

theorem signedEquivariance (c b : Bool) (g : Cover) (u : State) :
    project c (xor g.base.b b) (run c g u) = run c g (project c b u) := by
  unfold project run
  dsimp only
  rw [componentSign, componentTransport]

/-- Endpoint bit = residual sign, face bit = sign xor pole parity. -/
def imageOf (g : Cover) : C60FourImage :=
  c60FourImageOfFlags (g.neg, xor g.neg g.base.b)

def rep : C60FourImage → Cover
  | .taiyin => 1
  | .shaoyin => turn
  | .taiyang => central
  | .shaoyang => central*turn

def rotate (g : Cover) (i : C60FourImage) := imageOf (g*rep i)

theorem imageRep : ∀ i, imageOf (rep i) = i := by decide

theorem imageFibres : ∀ g h : Cover,
    imageOf g = imageOf h ↔ g.neg = h.neg ∧ g.base.b = h.base.b := by decide

theorem imageEquivariant : ∀ g h : Cover,
    imageOf (g*h) = rotate g (imageOf h) := by decide

@[reducible] def imageAction : MulAction Cover C60FourImage where
  smul := rotate
  one_smul i := by change rotate 1 i = i; unfold rotate; rw [one_mul, imageRep]
  mul_smul g h i := by
    change imageOf (g*h*rep i) = rotate g (imageOf (h*rep i))
    rw [mul_assoc, imageEquivariant]

theorem imageKernel : ∀ g : Cover,
    (∀ i, rotate g i = i) ↔ ∃ k : Fin 5, g = step^k.val := by decide

theorem fourCycle :
    rotate turn .taiyin = .shaoyin ∧ rotate turn .shaoyin = .taiyang ∧
    rotate turn .taiyang = .shaoyang ∧ rotate turn .shaoyang = .taiyin := by decide

theorem quarter : ∀ a b : Bool,
    rotate turn (c60FourImageOfFlags (a,b)) = c60FourImageOfFlags (b,!a) := by decide

theorem oppositeFlags : ∀ a b : Bool,
    rotate central (c60FourImageOfFlags (a,b)) = c60FourImageOfFlags (!a,!b) := by decide

theorem physicalFlags (e : Edge) (i : C60FourImage) :
    let f := c60FourImageActualFlag e
    dartOnFace (f (rotate turn i)).1 (f (rotate turn i)).2 ∧
    f (rotate (turn^2) i) ≠ f i ∧ f (rotate (turn^4) i) = f i := by
  dsimp only
  rw [relations.1, relations.2.1]
  refine ⟨c60FourImageActualFlag_incident e _, ?_, ?_⟩
  · exact fun h => (show ∀ j, rotate central j ≠ j by decide) i
      (c60FourImageActualFlag_injective e h)
  · unfold rotate
    rw [one_mul, imageRep]

/-- Signed polar coordinates of the orbit of the north reference amplitude.
The phase is retained separately because a rotation can change it. -/
def readState (c : Bool) (i : C60FourImage)
    (x : FivePhase) (z : ℂ) : State :=
  (move (rep i).base .north, x, signed (rep i).neg (transport c (rep i).base z))

theorem orbitRead (c : Bool) (g : Cover) (x : FivePhase) (z : ℂ) :
    run c g (.north,x,z) = readState c (imageOf g) (act g.base x) z := by
  obtain ⟨hs,hb⟩ := (imageFibres (rep (imageOf g)) g).mp (imageRep _)
  have hp : parity g .north = g.neg := by simp [parity, southBit]
  unfold run readState
  dsimp only
  rw [hp, hs]
  unfold move transport
  rw [hb]

theorem bridge (c : Bool) (g : Cover) (i : C60FourImage)
    (x : FivePhase) (z : ℂ) :
    run c g (readState c i x z) =
      readState c (rotate g i) (act g.base x) z := by
  let h := rep i
  have back : act h.base (act h.base⁻¹ x) = x := by
    rw [← actionLaw, mul_inv_cancel, actionOne]
  have start := orbitRead c h (act h.base⁻¹ x) z
  rw [back, show imageOf h = i from imageRep i] at start
  rw [← start, ← runMul, orbitRead, show (g*h).base = g.base*h.base from rfl,
    actionLaw, back]
  rfl

#print axioms size
#print axioms onto
#print axioms twoSheets
#print axioms kernelPair
#print axioms centralSign
#print axioms relations
#print axioms normal
#print axioms reflectionSquare
#print axioms nonsplit
#print axioms parityMul
#print axioms signs
#print axioms transportSign
#print axioms runOne
#print axioms runMul
#print axioms movingTurn
#print axioms residual
#print axioms signAction
#print axioms faithfulRun
#print axioms componentSign
#print axioms signedEquivariance
#print axioms imageRep
#print axioms imageFibres
#print axioms imageEquivariant
#print axioms imageKernel
#print axioms fourCycle
#print axioms quarter
#print axioms oppositeFlags
#print axioms physicalFlags
#print axioms orbitRead
#print axioms bridge

end
end KUOS.Architecture.C60PolarDoubleCover
