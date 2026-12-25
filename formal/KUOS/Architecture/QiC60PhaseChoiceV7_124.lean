import KUOS.Architecture.QiC60FivePhaseV7_123

/-! Two-branch readings and orientation obstructions. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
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


-- Local coverage uses neither iteration nor a distinguished generator.
abbrev SelectedV7124Cover {n : ℕ} (a b : ZMod n) :=
  ∀ d : ZMod n, d = 0 ∨ d = a ∨ d = -a ∨ d = b ∨ d = -b

abbrev SelectedV7124Trans {n : ℕ} (a : ZMod n) :=
  ∀ d : ZMod n, ∃ k : ZMod n, k*a = d

theorem selectedV7124Pent : ∀ a b : P₅, SelectedV7124Cover a b ↔
    a ≠ 0 ∧ b ≠ 0 ∧ a ≠ b ∧ a ≠ -b := by decide

theorem selectedV7124Hex : ∀ a b : H₆, ¬ SelectedV7124Cover a b := by decide

theorem selectedV7124Force : ∀ a b : P₅, SelectedV7124Cover a b ↔
    SelectedV7124Trans a ∧ SelectedV7124Trans b ∧ a ≠ b ∧ a ≠ -b := by decide

theorem selectedV7124HexReverse : ∀ a b : H₆,
    SelectedV7124Trans a → SelectedV7124Trans b → a = b ∨ a = -b := by decide

theorem selectedV7124Sign : ∀ a b : P₅, SelectedV7124Cover a b ↔
    a ≠ 0 ∧ (b = a+a ∨ b = -(a+a)) := by decide

theorem selectedV7124Align : ∀ a b : P₅, SelectedV7124Cover a b →
    ∃! c : P₅, (c = b ∨ c = -b) ∧ c-a = a := by
  intro a b h
  obtain ⟨_,e⟩ := (selectedV7124Sign a b).mp h
  refine ⟨a+a,⟨?_,by abel⟩,?_⟩
  · rcases e with e | e
    · exact Or.inl e.symm
    · exact Or.inr (by rw [e,neg_neg])
  · intro c hc
    exact sub_eq_iff_eq_add.mp hc.2

theorem selectedV7124Adjacent : ∀ a b : P₅,
    (SelectedV7124Cover a b ∧ (a = 1 ∨ a = -1) ∧ b-a = a) ↔
      ((a = 1 ∧ b = 2) ∨ (a = -1 ∧ b = -2)) := by decide

theorem selectedV7124NoChoice (a b : P₅) (h : SelectedV7124Cover a b) :
    SelectedV7124Cover (-a) (-b) ∧ (-a,-b) ≠ (a,b) := by
  refine ⟨(show ∀ x y : P₅, SelectedV7124Cover x y →
    SelectedV7124Cover (-x) (-y) by decide) a b h,?_⟩
  intro e
  exact selectedV7123Orientation ⟨a,((selectedV7124Pent a b).mp h).1,congrArg _root_.Prod.fst e⟩

theorem selectedV7124Normalize : ∀ a : P₅, a ≠ 0 → ∀ o i : P₅,
    (o+a*generationPhase i = o+a*i+a) ∧
    (o+a*controlPhase i = o+a*i+(a+a)) ∧
    (∀ j : P₅, o+a*i = o+a*j → i = j) := by decide

theorem selectedV7124Dart (w : Vertex) (x y a : P₅) (ha : a ≠ 0) :
    ∃! k : P₅, selectedV7123Pent w (x+k*a) = selectedV7123Pent w y := by
  obtain ⟨d,e,uniq⟩ := selectedV7123Torsor w x y
  obtain ⟨k,hk⟩ := (show ∀ z : P₅, z ≠ 0 → SelectedV7124Trans z by decide) a ha d
  refine ⟨k,?_,?_⟩
  · change selectedV7123Pent w (x+k*a) = _
    rw [hk]
    exact e
  · intro l hl
    exact (show ∀ z i j : P₅, z ≠ 0 → i*z = j*z → i = j by decide) a l k ha ((uniq (l*a) hl).trans hk.symm)

def SelectedV7124Local : Polygon → Prop
  | .pentagon _ => ∃ a b : P₅, SelectedV7124Cover a b
  | .hexagon _ => ∃ a b : H₆, SelectedV7124Cover a b

theorem selectedV7124Geometry (p : Polygon) :
    SelectedV7124Local p ↔ SelectedV7123Both p := by
  rw [selectedV7123Selection]
  cases p with
  | pentagon w => exact ⟨fun _ => ⟨w,rfl⟩,fun _ => ⟨1,2,by decide⟩⟩
  | hexagon t =>
    constructor
    · rintro ⟨a,b,h⟩
      exact False.elim (selectedV7124Hex a b h)
    · rintro ⟨_,h⟩
      cases h

theorem selectedV7124Failure (p : Polygon) (a b d : P₅) :
    ¬ (SelectedV7124Local p ∧ SelectedV7124Cover a b ∧ b-a = a ∧ ∃ o : P₅, o+d=o) ↔
      (∃ t, p = .hexagon t) ∨ a = 0 ∨ b ≠ 2*a ∨ d ≠ 0 := by
  rw [selectedV7124Geometry, ← selectedV7123Classify]
  have e : (SelectedV7124Cover a b ∧ b-a = a) ↔
      (SelectedV7124Trans a ∧ b = a+a) :=
    (show ∀ x y : P₅, (SelectedV7124Cover x y ∧ y-x = x) ↔
      (SelectedV7124Trans x ∧ y = x+x) by decide) a b
  unfold SelectedV7124Trans at e
  tauto

section Readings
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)

def SelectedV7124Pair (n : ℕ) (a b : ZMod n) : Prop :=
  ∃ F : C ⥤ SingleObj (Multiplicative (ZMod n)),
    F.map u = Multiplicative.ofAdd a ∧ F.map v = Multiplicative.ofAdd b

theorem selectedV7124Loss (n : ℕ) (F : C ⥤ SingleObj (Multiplicative (ZMod n))) :
    F.map (u ≫ v) = F.map (v ≫ u) := by
  rw [F.map_comp,F.map_comp]
  exact mul_comm (show Multiplicative (ZMod n) from F.map v)
    (show Multiplicative (ZMod n) from F.map u)

def SelectedV7124Full : Polygon → Prop
  | .pentagon _ => ∃ a b : P₅, SelectedV7124Pair u v 5 a b ∧ SelectedV7124Cover a b
  | .hexagon _ => ∃ a b : H₆, SelectedV7124Pair u v 6 a b ∧ SelectedV7124Cover a b

theorem selectedV7124Criterion (h : ∀ n (a b : ZMod n), SelectedV7124Pair u v n a b)
    (p : Polygon) : SelectedV7124Full u v p ↔ SelectedV7123Both p := by
  rw [← selectedV7124Geometry]
  cases p <;> exact ⟨fun ⟨a,b,_,e⟩ => ⟨a,b,e⟩,fun ⟨a,b,e⟩ => ⟨a,b,h _ a b,e⟩⟩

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



theorem selectedV7124Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      u ≫ v ≠ v ≫ u ∧ SelectedV7123Boundary u v p ∧
      (∀ n (i j : ZMod n), SelectedV7124Pair u v n i j) ∧
      (¬ ∀ i j : P₅, SelectedV7124Pair u v 5 i j → i ≠ j →
        SelectedV7124Trans i ∧ SelectedV7124Trans j) ∧
      (SelectedV7124Full u v p ↔ SelectedV7123Both p) := by
  obtain ⟨X,u,v,hu,hv,bad,h⟩ := selectedV7114Universal f
  have pair : ∀ n (i j : ZMod n), SelectedV7124Pair u v n i j := by
    intro n i j
    let G := Multiplicative (ZMod n)
    obtain ⟨hi,hj⟩ := h G (Multiplicative.ofAdd i) (Multiplicative.ofAdd j)
    exact ⟨selectedV7114System (Multiplicative.ofAdd i) (Multiplicative.ofAdd j) f f,hi,hj⟩
  have all : SelectedV7118Realizes u v := by
    intro G _ z
    obtain ⟨i,j⟩ := h G z 1
    exact ⟨selectedV7114System z (1 : G) f f,selectedV7118Read u v _ z i j⟩
  refine ⟨X,u,v,hu,hv,bad,?_,selectedV7123Transfer u v all p,pair,?_,
    selectedV7124Criterion u v pair p⟩
  · let L := selectedV7114Letter
    let H := selectedV7114System (L false) (L true) f f
    obtain ⟨i,j⟩ := h _ (L false) (L true)
    intro e
    apply selectedV7114Noncommuting u v H i j
    rw [← H.map_comp,← H.map_comp,e]
  · intro k
    exact (show ¬ SelectedV7124Trans (0 : P₅) by decide)
      (k 0 1 (pair 5 0 1) (by decide)).1
end Native

#print axioms SelectedV7124Cover
#print axioms SelectedV7124Trans
#print axioms selectedV7124Pent
#print axioms selectedV7124Hex
#print axioms selectedV7124Force
#print axioms selectedV7124HexReverse
#print axioms selectedV7124Sign
#print axioms selectedV7124Align
#print axioms selectedV7124Adjacent
#print axioms selectedV7124NoChoice
#print axioms selectedV7124Normalize
#print axioms selectedV7124Dart
#print axioms SelectedV7124Local
#print axioms selectedV7124Geometry
#print axioms selectedV7124Failure
#print axioms SelectedV7124Pair
#print axioms selectedV7124Loss
#print axioms SelectedV7124Full
#print axioms selectedV7124Criterion
#print axioms selectedV7124Native

end
end KUOS.Architecture.QiC60SharedEdgeV7124
