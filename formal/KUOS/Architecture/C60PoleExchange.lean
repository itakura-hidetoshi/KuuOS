import KUOS.Architecture.QiWuxingNativeC60GaugeV3_4

/-! Pole exchange on the actual C60 incidence data and the two-pole role chart.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Yin/Yang is an interpretation of the involution. The group acts on role
coordinates. No global graph symmetry is asserted for a phase increment. -/
namespace KUOS.Architecture.C60PoleExchange
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
set_option autoImplicit false
set_option maxHeartbeats 6000000
set_option maxRecDepth 16000

def pole : Vertex → Vertex
  | .north => .south
  | .south => .north
  | .upper i => .lower (-i)
  | .lower i => .upper (-i)

theorem exchanges : pole .north = .south ∧ pole .south = .north := ⟨rfl, rfl⟩

theorem poleTwice : Function.Involutive pole := by
  intro v
  cases v <;> simp [pole]

def flipEdge : OrigEdge → OrigEdge
  | .northSpoke i => .southSpoke (-i)
  | .southSpoke i => .northSpoke (-i)
  | .upperRing i => .lowerRing (-i-1)
  | .lowerRing i => .upperRing (-i-1)
  | .crossAligned i => .crossAligned (-i)
  | .crossShifted i => .crossShifted (-i-1)

def flipFace : Triangle → Triangle
  | .top i => .bottom (-i-1)
  | .bottom i => .top (-i-1)
  | .beltUpper i => .beltLower (-i-1)
  | .beltLower i => .beltUpper (-i-1)

def keep : OrigEdge → Bool
  | .northSpoke _ | .southSpoke _ => true
  | _ => false

def flipDart : Dart → Dart
  | .first e => if keep e then .first (flipEdge e) else .second (flipEdge e)
  | .second e => if keep e then .second (flipEdge e) else .first (flipEdge e)

theorem dartTwice : ∀ d : Dart, flipDart (flipDart d) = d := by decide

theorem endpoint : ∀ d : Dart, (flipDart d).endpoint = pole d.endpoint := by decide

theorem slotReflection : ∀ (v : Vertex) (s : Slot),
    flipDart (incidentDart v s) = incidentDart (pole v) (ringSlot (-slotIndex s)) := by decide

theorem edgeTwice : ∀ e : OrigEdge, flipEdge (flipEdge e) = e := by decide

theorem faceTwice : ∀ t : Triangle, flipFace (flipFace t) = t := by decide

theorem triangleBoundary : ∀ (t : Triangle) (e : OrigEdge),
    e ∈ triangleEdges t ↔ flipEdge e ∈ triangleEdges (flipFace t) := by decide

theorem aroundReflection : ∀ (v : Vertex) (s : Slot),
    aroundEndpoints ⟨pole v, ringSlot (-slotIndex (slotNext s))⟩ =
      (flipDart (incidentDart v (slotNext s)), flipDart (incidentDart v s)) := by decide

theorem crossReflection : ∀ e : OrigEdge,
    (flipDart (.first e), flipDart (.second e)) = edgeEndpoints (.cross (flipEdge e)) ∨
    (flipDart (.second e), flipDart (.first e)) = edgeEndpoints (.cross (flipEdge e)) := by decide

def role : Vertex → FivePhase → FivePhase
  | .north, p => -p
  | .south, p => 3-p
  | .upper i, p => p+3-i
  | .lower i, p => p-i

def yin (x : FivePhase) : FivePhase := 3-x

theorem roleExchange : ∀ (v : Vertex) (p : FivePhase),
    role (pole v) (-p) = yin (role v p) := by decide

theorem physicalExchange (v : Vertex) (s : Slot) :
    flipDart (incidentDart v s) = incidentDart (pole v) (ringSlot (-slotIndex s)) ∧
    role (pole v) (slotIndex (ringSlot (-slotIndex s))) = yin (role v (slotIndex s)) := by
  exact ⟨slotReflection v s, by rw [slotIndex_ringSlot, roleExchange]⟩

theorem yinTwice : ∀ x, yin (yin x) = x := by decide

theorem shengKe : ∀ x : FivePhase,
    yin (generationPhase (yin x)) = x-1 ∧
    yin (controlPhase (yin x)) = x-2 := by decide

/-- Normal form S^a Y^b. The second factor acts by negation. -/
structure D5 where
  a : FivePhase
  b : Bool
  deriving DecidableEq, Fintype

def signAct (b : Bool) (a : FivePhase) : FivePhase := if b then -a else a

def product (x y : D5) : D5 := ⟨x.a + signAct x.b y.a, xor x.b y.b⟩
def inverse (x : D5) : D5 := ⟨signAct x.b (-x.a), x.b⟩
def unit : D5 := ⟨0,false⟩

instance : Group D5 where
  mul := product
  one := unit
  inv := inverse
  mul_assoc := by
    change ∀ x y z, product (product x y) z = product x (product y z)
    decide
  one_mul := by decide
  mul_one := by decide
  inv_mul_cancel := by decide

theorem orderTen : Fintype.card D5 = 10 := by decide

def act (g : D5) (x : FivePhase) : FivePhase := g.a + (if g.b then yin x else x)

theorem actionLaw : ∀ (g h : D5) (x : FivePhase),
    act (g*h) x = act g (act h x) := by decide

theorem actionOne : ∀ x : FivePhase, act 1 x = x := by decide

theorem faithfulPair : ∀ g h : D5,
    act g 0 = act h 0 → act g 1 = act h 1 → g = h := by decide

theorem faithful (g h : D5) (e : act g = act h) : g = h :=
  faithfulPair g h (congrFun e 0) (congrFun e 1)

def S : D5 := ⟨1,false⟩
def Y : D5 := ⟨0,true⟩

theorem generators : ∀ x : FivePhase,
    act S x = generationPhase x ∧ act Y x = yin x ∧
    act (S^2) x = controlPhase x := by decide

theorem dihedral : S^5 = 1 ∧ S ≠ 1 ∧ Y^2 = 1 ∧ Y ≠ 1 ∧ Y*S*Y = S⁻¹ := by decide

theorem normalForm : ∀ g : D5, ∃ i : Fin 5, g = S^i.val ∨ g = S^i.val * Y := by decide

#print axioms exchanges
#print axioms poleTwice
#print axioms dartTwice
#print axioms endpoint
#print axioms slotReflection
#print axioms edgeTwice
#print axioms faceTwice
#print axioms triangleBoundary
#print axioms aroundReflection
#print axioms crossReflection
#print axioms roleExchange
#print axioms physicalExchange
#print axioms yinTwice
#print axioms shengKe
#print axioms orderTen
#print axioms actionLaw
#print axioms actionOne
#print axioms faithfulPair
#print axioms faithful
#print axioms generators
#print axioms dihedral
#print axioms normalForm

end KUOS.Architecture.C60PoleExchange
