import KUOS.Architecture.QiC60TwistedDescentV7_122
import KUOS.Architecture.C60PolarSemidirect

/-! Face-relative readings of genuine conflicts. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section



local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

def selectedV7123Hex (t : Triangle) (i : H₆) : Dart :=
  match triangleEdges t, i.val with
  | a :: b :: c :: _, k => match k with
    | 0 => .first a
    | 1 => .second a
    | 2 => .first b
    | 3 => .second b
    | 4 => .second c
    | _ => .first c
  | _, _ => .first (.northSpoke 0)

def selectedV7123Side (t : Triangle) (i : H₆) : Edge :=
  match t, i.val with
  | .top j, 1 => .around ⟨.upper j, .s0⟩
  | .top j, 3 => .around ⟨.upper (j+1), .s4⟩
  | .top j, 5 => .around ⟨.north, ringSlot j⟩
  | .bottom j, 1 => .around ⟨.lower j, .s0⟩
  | .bottom j, 3 => .around ⟨.lower (j+1), .s4⟩
  | .bottom j, 5 => .around ⟨.south, ringSlot j⟩
  | .beltUpper j, 1 => .around ⟨.upper (j+1), .s3⟩
  | .beltUpper j, 3 => .around ⟨.lower j, .s2⟩
  | .beltUpper j, 5 => .around ⟨.upper j, .s1⟩
  | .beltLower j, 1 => .around ⟨.lower j, .s1⟩
  | .beltLower j, 3 => .around ⟨.lower (j+1), .s3⟩
  | .beltLower j, 5 => .around ⟨.upper (j+1), .s2⟩
  | _, k => .cross (((triangleEdges t)[k/2]?).getD (.northSpoke 0))

def selectedV7123Pent (v : Vertex) (i : P₅) := incidentDart v (ringSlot i)

theorem selectedV7123HexEdges : ∀ (t : Triangle) (i : H₆),
    (faceAt (selectedV7123Side t i) false = .hexagon t ∨
     faceAt (selectedV7123Side t i) true = .hexagon t) ∧
    (edgeEndpoints (selectedV7123Side t i) =
      (selectedV7123Hex t i, selectedV7123Hex t (i+1)) ∨
     edgeEndpoints (selectedV7123Side t i) =
      (selectedV7123Hex t (i+1), selectedV7123Hex t i)) := by decide

theorem selectedV7123PentEdges : ∀ (v : Vertex) (i : P₅),
    faceAt (.around ⟨v,ringSlot i⟩) false = .pentagon v ∧
    edgeEndpoints (.around ⟨v,ringSlot i⟩) =
      (selectedV7123Pent v i, selectedV7123Pent v (i+1)) := by decide

theorem selectedV7123Distinct :
    (∀ (v : Vertex) (i j : P₅), selectedV7123Pent v i = selectedV7123Pent v j → i = j) ∧
    (∀ (t : Triangle) (i j : H₆), selectedV7123Hex t i = selectedV7123Hex t j → i = j) := by
  decide

theorem selectedV7123Periods (v : Vertex) (t : Triangle) (i : P₅) (j : H₆) (n : ℕ) :
    (selectedV7123Pent v (i+n) = selectedV7123Pent v i ↔ 5 ∣ n) ∧
    (selectedV7123Hex t (j+n) = selectedV7123Hex t j ↔ 6 ∣ n) ∧
    (selectedV7123Pent v (i+↑(2*n : ℕ)) = selectedV7123Pent v i ↔ 5 ∣ n) ∧
    (selectedV7123Hex t (j+↑(2*n : ℕ)) = selectedV7123Hex t j ↔ 3 ∣ n) := by
  have a : Function.Injective (selectedV7123Pent v) := fun _ _ => selectedV7123Distinct.1 v _ _
  have b : Function.Injective (selectedV7123Hex t) := fun _ _ => selectedV7123Distinct.2 t _ _
  have A (m : ℕ) : selectedV7123Pent v (i+m) = selectedV7123Pent v i ↔ 5 ∣ m := by
    rw [a.eq_iff, ← ZMod.natCast_eq_zero_iff]
    exact ⟨fun e => add_left_cancel (e.trans (add_zero i).symm),fun e => by rw [e,add_zero]⟩
  have B (m : ℕ) : selectedV7123Hex t (j+m) = selectedV7123Hex t j ↔ 6 ∣ m := by
    rw [b.eq_iff, ← ZMod.natCast_eq_zero_iff]
    exact ⟨fun e => add_left_cancel (e.trans (add_zero j).symm),fun e => by rw [e,add_zero]⟩
  refine ⟨A n,B n,(A (2*n)).trans ?_,(B (2*n)).trans ?_⟩
  · simp only [Nat.dvd_iff_mod_eq_zero]
    omega
  · simp only [Nat.dvd_iff_mod_eq_zero]
    omega

def SelectedV7123Both : Polygon → Prop
  | .pentagon v => ∀ i j : P₅, ∃ k l : P₅,
      selectedV7123Pent v (i+k) = selectedV7123Pent v j ∧
      selectedV7123Pent v (i+2*l) = selectedV7123Pent v j
  | .hexagon t => ∀ i j : H₆, ∃ k l : H₆,
      selectedV7123Hex t (i+k) = selectedV7123Hex t j ∧
      selectedV7123Hex t (i+2*l) = selectedV7123Hex t j

theorem selectedV7123Selection (p : Polygon) :
    SelectedV7123Both p ↔ ∃ v, p = .pentagon v := by
  cases p with
  | pentagon v =>
    refine ⟨fun _ => ⟨v,rfl⟩,fun _ i j => ⟨j-i,3*(j-i),?_,?_⟩⟩
    · rw [show i+(j-i) = j by abel]
    · rw [(show ∀ x y : P₅, x+2*(3*(y-x)) = y by decide) i j]
  | hexagon t =>
    constructor
    · intro h
      obtain ⟨_,l,_,e⟩ := h 0 1
      exact False.elim ((show ∀ x : H₆, 0+2*x ≠ 1 by decide) l
        (selectedV7123Distinct.2 t _ _ e))
    · rintro ⟨_,h⟩
      cases h

theorem selectedV7123Seven : ∀ i j : ZMod 7, ∃ k l : ZMod 7, i+k=j ∧ i+2*l=j := by
  decide

theorem selectedV7123Torsor (v : Vertex) (i j : P₅) :
    ∃! d : P₅, selectedV7123Pent v (i+d) = selectedV7123Pent v j := by
  refine ⟨j-i,congrArg (selectedV7123Pent v) (show i+(j-i) = j by abel),?_⟩
  intro d e
  rw [← selectedV7123Distinct.1 v _ _ e]
  abel

theorem selectedV7123Gauge : ∀ i b c : P₅,
    (i+c)-(b+c) = i-b ∧ generationPhase (i+c) = generationPhase i+c ∧
    controlPhase (i+c) = controlPhase i+c ∧
    controlPhase i = generationPhase (generationPhase i) := by decide

theorem selectedV7123Recover (v : Vertex) (i : P₅) :
    (∃! j, selectedV7123Pent v j = selectedV7123Pent v (i+1)) ∧
    (∃! j, selectedV7123Pent v j = selectedV7123Pent v (i+2)) ∧
    generationPhase i = i+1 ∧ controlPhase i = i+2 := by
  exact ⟨⟨_,rfl,fun _ e => selectedV7123Distinct.1 v _ _ e⟩,
    ⟨_,rfl,fun _ e => selectedV7123Distinct.1 v _ _ e⟩,
    (show ∀ x : P₅, generationPhase x = x+1 ∧ controlPhase x = x+2 by decide) i⟩

theorem selectedV7123Polar (v : Vertex) (i : P₅) :
    flipDart (selectedV7123Pent v i) = selectedV7123Pent (pole v) (-i) ∧
    role (pole v) (-i) = yin (role v i) ∧
    yin (generationPhase (yin i)) = i-1 ∧ yin (controlPhase (yin i)) = i-2 := by
  refine ⟨?_,roleExchange v i,shengKe i⟩
  unfold selectedV7123Pent
  rw [slotReflection,slotIndex_ringSlot]

theorem selectedV7123Four (g : Cover) (j : ZMod 4) :
    rotate g (positions j) = positions ((fourProjection g).toAdd+j) ∧
    (∀ i : P₅, act g.base (generationPhase i) =
      act g.base i + signAct (odd (index g)) 1 ∧
      act g.base (controlPhase i) = act g.base i + signAct (odd (index g)) 2) := by
  refine ⟨imageTranslation g j,?_⟩
  rw [(indexBits g).1]
  exact (show ∀ d : D5, ∀ i : P₅, act d (generationPhase i) = act d i + signAct d.b 1 ∧
    act d (controlPhase i) = act d i + signAct d.b 2 by decide) g.base

theorem selectedV7123Obstruction : ∀ a b : P₅,
    ((∀ i : P₅, ∃ k : P₅, k*a = i) ∧ b = a+a) ↔ (a ≠ 0 ∧ b = 2*a) := by decide

theorem selectedV7123NoOrigin : ¬ ∃ i : P₅, ∀ c : P₅, i+c=i := by decide

theorem selectedV7123Holonomy (d : P₅) :
    (∃ b : P₅, b+d=b) ↔ d=0 := by simp


section Readings
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)

def SelectedV7123Reads (n : ℕ) (d : ZMod n) : Prop :=
  ∃ F : C ⥤ SingleObj (Multiplicative (ZMod n)),
    (CategoryTheory.FreeGroupoid.lift F).map (selectedV7118Cycle u v) =
      Multiplicative.ofAdd d

theorem selectedV7123Any (h : SelectedV7118Realizes u v) (n : ℕ) (d : ZMod n) :
    SelectedV7123Reads u v n d :=
  h (Multiplicative (ZMod n)) (Multiplicative.ofAdd d)

theorem selectedV7123NoGo (h : SelectedV7118Realizes u v) :
    ¬ ∀ (n : ℕ) (d : ZMod n), SelectedV7123Reads u v n d → 5 • d = 0 := by
  intro k
  exact (show (5 : ℕ) • (1 : H₆) ≠ 0 by decide)
    (k 6 1 (selectedV7123Any u v h 6 1))

def SelectedV7123Boundary : Polygon → Prop
  | .pentagon w => SelectedV7123Reads u v 5 1 ∧ ∀ i : P₅, ∃ e : Edge,
      edgeOnFace e (.pentagon w) ∧ edgeEndpoints e =
        (selectedV7123Pent w i,selectedV7123Pent w (i+1))
  | .hexagon t => SelectedV7123Reads u v 6 1 ∧ ∀ i : H₆, ∃ e : Edge,
      edgeOnFace e (.hexagon t) ∧
      (edgeEndpoints e = (selectedV7123Hex t i,selectedV7123Hex t (i+1)) ∨
       edgeEndpoints e = (selectedV7123Hex t (i+1),selectedV7123Hex t i))

theorem selectedV7123Transfer (h : SelectedV7118Realizes u v) (p : Polygon) :
    SelectedV7123Boundary u v p := by
  cases p with
  | pentagon w =>
    refine ⟨selectedV7123Any u v h 5 1,fun i => ⟨.around ⟨w,ringSlot i⟩,?_,
      (selectedV7123PentEdges w i).2⟩⟩
    exact each_edge_on_faces (.around ⟨w,ringSlot i⟩) false
  | hexagon t =>
    refine ⟨selectedV7123Any u v h 6 1,fun i => ⟨selectedV7123Side t i,?_,
      (selectedV7123HexEdges t i).2⟩⟩
    rcases (selectedV7123HexEdges t i).1 with e | e
    · exact e ▸ each_edge_on_faces (selectedV7123Side t i) false
    · exact e ▸ each_edge_on_faces (selectedV7123Side t i) true

theorem selectedV7123Classify (p : Polygon) (a b d : P₅) :
    ¬ (SelectedV7123Both p ∧ (∀ i : P₅, ∃ k : P₅, k*a = i) ∧
        b = a+a ∧ ∃ x : P₅, x+d=x) ↔
      (∃ t, p = .hexagon t) ∨ a = 0 ∨ b ≠ 2*a ∨ d ≠ 0 := by
  have gen : (∀ i : P₅, ∃ k : P₅, k*a = i) ↔ a ≠ 0 :=
    (show ∀ z : P₅, (∀ i : P₅, ∃ k : P₅, k*z = i) ↔ z ≠ 0 by decide) a
  rw [selectedV7123Selection,gen,selectedV7123Holonomy,← two_mul]
  cases p <;> simp <;> tauto

theorem selectedV7123Orientation :
    ¬ ∃ a : P₅, a ≠ 0 ∧ -a = a := by decide

theorem selectedV7123Orbit {n : ℕ} (F : C ⥤ SingleObj (Multiplicative (ZMod n)))
    (e : (CategoryTheory.FreeGroupoid.lift F).map (selectedV7118Cycle u v) =
      Multiplicative.ofAdd (1 : ZMod n)) (x : ZMod n) (k : ℕ) :
    x + k • (show Multiplicative (ZMod n) from
      (CategoryTheory.FreeGroupoid.lift F).map (selectedV7118Cycle u v)).toAdd =
      x + (k : ZMod n) := by
  rw [e]
  change x + k • (1 : ZMod n) = _
  rw [nsmul_eq_mul,mul_one]

end Readings

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical


theorem selectedV7123Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      u ≫ v ≠ v ≫ u ∧ SelectedV7123Boundary u v p ∧
      (¬ ∀ (n : ℕ) (d : ZMod n), SelectedV7123Reads u v n d → 5 • d = 0) := by
  obtain ⟨X,u,v,a₁,a₂,bad,h,_,ne,_⟩ := selectedV7118Conflict f
  exact ⟨X,u,v,a₁,a₂,bad,ne,selectedV7123Transfer u v h p,selectedV7123NoGo u v h⟩
end Native

#print axioms selectedV7123Hex
#print axioms selectedV7123Side
#print axioms selectedV7123Pent
#print axioms selectedV7123HexEdges
#print axioms selectedV7123PentEdges
#print axioms selectedV7123Distinct
#print axioms selectedV7123Periods
#print axioms SelectedV7123Both
#print axioms selectedV7123Selection
#print axioms selectedV7123Seven
#print axioms selectedV7123Torsor
#print axioms selectedV7123Gauge
#print axioms selectedV7123Recover
#print axioms selectedV7123Polar
#print axioms selectedV7123Four
#print axioms selectedV7123Obstruction
#print axioms selectedV7123NoOrigin
#print axioms selectedV7123Holonomy
#print axioms SelectedV7123Reads
#print axioms selectedV7123Any
#print axioms selectedV7123NoGo
#print axioms SelectedV7123Boundary
#print axioms selectedV7123Transfer
#print axioms selectedV7123Classify
#print axioms selectedV7123Orientation
#print axioms selectedV7123Orbit
#print axioms selectedV7123Native

end
end KUOS.Architecture.QiC60SharedEdgeV7123
