import KUOS.Architecture.QiC60KanV7_214

/-! Oriented frame evaluation and split comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "R₉" => selectedV7143Simplex
local notation "Y₉" => (SSet.toTop.obj bar207)
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "p₉" => (SSet.toTop.map project207)
local notation "par₀" => selectedV7120Parity
local notation "p₀" => selectedV7128Parity
local notation "s₀" => selectedV7120Section
local notation "d₈" => selectedV7138Winding
local notation "a₀" => selectedV7128Integer
local notation "v₀" => selectedV7120Vector
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "base₀" => selectedV7124Base
open CategoryTheory.MonoidalCategory


variable {A : SSet.{0}} {f : A ⟶ bar207}
open CategoryTheory.Limits


local notation "T₅" => selectedV7136Phase
local notation "W₅" => selectedV7137Vector
local notation "K₅" => selectedV7136Face

def frame215 (q : D₆ n) (b : Bool) : Fr213 n :=
  ⟨L₇ q b,W₅ q b,selectedV7137CellMem q b⟩

theorem selectedV7215Project (q : D₆ n) (b : Bool) :
    proj213 (frame215 q b) = R₉ N₆ q := rfl

def side215 (q : D₆ n) (b : Bool) (f : J 1 →o J n) :=
  frame215 (P₆ f q) (c₇ q b (f 0))

def angle215 (q : D₆ n) (b : Bool) (f : J 1 →o J n) : C(S₆ 1,ℝ) :=
  (T₅ q b 0 (f 0)).comp ⟨M₆ f,_root_.stdSimplex.continuous_map _⟩

theorem selectedV7215Same (q : D₆ n) (b : Bool) (f : J 1 →o J n) :
    proj213 (side215 q b f) = proj213 (cut213 (frame215 q b) f) :=
  ContinuousMap.ext fun x => congrArg p₇ (selectedV7136LiftMap f q b x)

theorem selectedV7215Bit (q : D₆ n) (b : Bool) (f : J 1 →o J n) (x : S₆ 1) :
    bit213 (at213 (side215 q b f) x) (at213 (cut213 (frame215 q b) f) x) = false := by
  change xor (orient212 (over209 (L₇ (P₆ f q) (c₇ q b (f 0)) x)))
    (orient212 (over209 (L₇ q b (M₆ f x)))) = false
  rw [selectedV7136LiftMap,Bool.xor_self]

theorem selectedV7215Angle (q : D₆ n) (b : Bool) (f : J 1 →o J n) (x : S₆ 1) :
    π₃ (gap213 (side215 q b f) (cut213 (frame215 q b) f) x) = π₃ (angle215 q b f x) := by
  let s := side215 q b f
  let t := cut213 (frame215 q b) f
  have h := selectedV7215Same q b f
  have w := selectedV7213Rel (at213 s x) (at213 t x) (DFunLike.congr_fun h x)
  change rel213 (at213 (side215 q b f) x) (at213 (cut213 (frame215 q b) f) x)
    (bit213 (at213 (side215 q b f) x) (at213 (cut213 (frame215 q b) f) x)) _ at w
  rw [selectedV7215Bit] at w
  rw [selectedV7213GapMod _ _ h]
  apply selectedV7213Unique _ _ w
  change L₇ q b (M₆ f x) = L₇ (P₆ f q) (c₇ q b (f 0)) x ∧
    ∀ i, W₅ q b (M₆ f x) i = _
  exact ⟨(selectedV7136LiftMap f q b x).symm,fun i =>
    congrFun (selectedV7137Map f q b x) i⟩

theorem selectedV7215Raw (q : D₆ n) (b : Bool) (f : J 1 →o J n) :
    raw213 (cut213 (frame215 q b) f) = raw213 (side215 q b f) -
      (T₅ q b 0 (f 0) (V₆ (f 1)) - T₅ q b 0 (f 0) (V₆ (f 0))) := by
  let s := side215 q b f
  let t := cut213 (frame215 q b) f
  let d := fun x => gap213 s t x - angle215 q b f x
  have e (x) : π₃ (d x) = 0 := by
    unfold d s t
    rw [AddCircle.coe_sub,selectedV7215Angle,sub_self]
  have h := selectedV7213Const d ((gap213 s t).continuous.sub (angle215 q b f).continuous)
    0 e (V₆ 0) (V₆ 1)
  have k (i : J 1) : angle215 q b f (V₆ i) = T₅ q b 0 (f 0) (V₆ (f i)) := by
    change T₅ q b 0 (f 0) (M₆ f (V₆ i)) = _
    rw [_root_.stdSimplex.map_vertex]
  unfold d at h
  rw [k,k] at h
  have w := selectedV7213Raw _ _ (selectedV7215Same q b f)
  rw [bitAt213,selectedV7215Bit] at w
  change raw213 s = gap213 s t (V₆ 1) - gap213 s t (V₆ 0) + raw213 t at w
  change raw213 t = raw213 s - _
  linarith

theorem selectedV7215Vertex (q : D₆ n) (b : Bool) (i j : J n) (h : i ≤ j) :
    T₅ q b 0 i (V₆ j) = (K₅ q b 0 i j : ℝ) := by
  change ∑ l, (V₆ j : S₆ n).val l * (selectedV7136Insert q b 0 i l : ℝ) = _
  rw [Finset.sum_eq_single j]
  · rw [selectedV7136Insert,selectedV7136Thin q b j 0 i (.inl (Fin.zero_le _)),
      selectedV7136Thin q b 0 j i (.inr h)]
    simp
  · intro k _ hne
    simp [hne]
  simp

def charge215 (x y : Bool) := raw213 (frame215 (vertexLift207 (n := 1)
  (fun i => if i = 0 then false else y) |> normal207) x)

theorem selectedV7215One (q : D₆ 1) (h : small207 q) (b : Bool) :
    raw213 (frame215 q b) = charge215 b ((base207 q).val 0 1) := by
  unfold charge215
  let y := (base207 q).val 0 1
  let r := vertexLift207 (n := 1) (fun i => if i = 0 then false else y)
  have a : (base207 (normal207 r)).val 0 1 = y := by
    rw [normal207,selectedV7208Move]
    unfold r
    cases y <;> rfl
  have k : q = normal207 r := by
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      change q.val.1 i j = (normal207 r).val.1 i j
      by_cases w : j ≤ i
      · rw [q.property.1 _ _ w,(normal207 r).property.1 _ _ w]
      have e : i = 0 := by omega
      have d : j = 1 := by omega
      subst i j
      exact (h 0 1).trans ((congrArg s₀ a.symm).trans (selectedV7207Small r 0 1).symm)
    funext i j k
    have w : j ≤ i ∨ k ≤ j := by omega
    exact (q.property.2.1 _ _ _ w).trans ((normal207 r).property.2.1 _ _ _ w).symm
  exact congrArg (fun z => raw213 (frame215 z b)) k

theorem selectedV7215Edge (q : D₆ n) (h : small207 q) (b : Bool)
    (i j : J n) (a : i ≤ j) :
    edge213 (frame215 q b) i j a =
      charge215 (c₇ q b i) ((base207 q).val i j) - charge215 (c₇ q b i) false -
        (K₅ q b 0 i j : ℝ) := by
  have w (k : J n) (l : i ≤ k) :
      raw213 (side215 q b (seg208 i k l)) = charge215 (c₇ q b i) ((base207 q).val i k) :=
    selectedV7215One (P₆ (seg208 i k l) q) (fun u v => h _ _) _
  rw [edge213,selectedV7215Raw,selectedV7215Raw,w,w]
  change charge215 (c₇ q b i) ((base207 q).val i j) -
      (T₅ q b 0 i (V₆ j) - T₅ q b 0 i (V₆ i)) -
      (charge215 (c₇ q b i) ((base207 q).val i i) -
        (T₅ q b 0 i (V₆ i) - T₅ q b 0 i (V₆ i))) = _
  rw [selectedV7215Vertex q b i j a,selectedV7215Vertex q b i i le_rfl,
    selectedV7136Thin q b 0 i i (.inr le_rfl),(base207 q).property.1 i i le_rfl]
  simp only [Int.cast_zero]
  abel

#print axioms selectedV7215Project
#print axioms selectedV7215Same
#print axioms selectedV7215Bit
#print axioms selectedV7215Angle
#print axioms selectedV7215Raw
#print axioms selectedV7215Vertex
#print axioms selectedV7215One
#print axioms selectedV7215Edge
end
end KUOS.Architecture.QiC60KanV7215
