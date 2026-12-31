import KUOS.Architecture.QiC60KanV7_222

/-! Signed prism transport on the orientation cover.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7222
open KUOS.Architecture.QiC60SharedEdgeV7122
open KUOS.Architecture.QiC60KanV7221
open KUOS.Architecture.QiC60KanV7220
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7219
open KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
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
set_option maxHeartbeats 5000000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆


local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "J₈" => stdSimplexHomeomorphUnitInterval


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "δ₆" => SimplexCategory.δ
local notation "par₆" => selectedV7120Parity
local notation "vec₆" => selectedV7120Vector
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "d₈" => selectedV7138Winding
local notation "w₀" => selectedV7130Sphere


local notation "D₀" => selectedV7128Face

local notation "T₈" => (I × I)
local notation "b₉" => selectedV7139Boundary

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "K₅" => selectedV7136Face
local notation "T₅" => selectedV7136Phase
local notation "c₇" => selectedV7136Color
local notation "P₆" => selectedV7120Pull

variable {n m k : ℕ}
def bit223 (x : Y₇ _⦋1⦌) := (at209 parity212 x).val 0 1
def unit223 (q : D₆ n) : Y₇ _⦋n⦌ := (unit211 N₆).app (op ⦋n⦌) q
def area223 (q : D₆ 2) := oriented215 (unit223 q)

theorem selectedV7223Parity (q : D₆ n) :
    at209 parity212 (unit223 q) = base207 q := by
  have w : unit211 N₆ ≫ parity212 = project207 := by
    rw [parity212,← selectedV7212Square,selectedV7212Back,Category.comp_id]
  exact congrArg (fun g : N₆ ⟶ bar207 => at209 g (n := n) q) w

theorem selectedV7223Area (q : D₆ 2) :
    area223 q = area213 (frame215 q false) 0 1 2 (by decide) (by decide) := by
  rw [← selectedV7215Area,area223,← Classical.choose_spec selectedV7215Decoder,
    shifted210,shifted210,selectedV7223Parity,selectedV7215Unit]
  rfl

def cost223 (q : D₆ 2) (i j : Fin 3) (a : i ≤ j) :=
  raw213 (side215 q false (seg208 i j a)) - raw213 (side215 q false (seg208 i i le_rfl))

theorem selectedV7223Edge (q : D₆ 2) (i j : Fin 3) (a : i ≤ j) :
    edge213 (frame215 q false) i j a = cost223 q i j a - (K₅ q false 0 i j : ℝ) := by
  rw [edge213,selectedV7215Raw,selectedV7215Raw]
  change raw213 (side215 q false (seg208 i j a)) -
      (T₅ q false 0 i (V₆ j) - T₅ q false 0 i (V₆ i)) -
      (raw213 (side215 q false (seg208 i i le_rfl)) -
        (T₅ q false 0 i (V₆ i) - T₅ q false 0 i (V₆ i))) = _
  rw [selectedV7215Vertex q false i j a,selectedV7215Vertex q false i i le_rfl,
    selectedV7136Thin q false 0 i i (.inr le_rfl)]
  unfold cost223
  simp only [Int.cast_zero]
  abel

theorem selectedV7223Read (q : D₆ 2) :
    area223 q = cost223 q 0 2 (by decide) - cost223 q 0 1 (by decide) -
      cost223 q 1 2 (by decide) + (coord219 q : ℝ) := by
  rw [selectedV7223Area,area213,selectedV7223Edge,selectedV7223Edge,selectedV7223Edge,
    selectedV7136Thin q false 0 0 2 (.inl le_rfl),selectedV7136Thin q false 0 0 1 (.inl le_rfl)]
  have e : c₇ q false 0 = false := by
    change xor false (par₆ (q.val.1 0 0)) = false
    rw [q.property.1 _ _ le_rfl]
    rfl
  have h : K₅ q false 0 1 2 = coord219 q := by
    rw [selectedV7136Face,e]
    rfl
  rw [h,Int.cast_zero]
  abel

theorem selectedV7223Delta (q r : D₆ 2) (h : q.val.1 = r.val.1) :
    area223 r - area223 q = ((coord219 r - coord219 q : ℤ) : ℝ) := by
  have same (f : Fin 2 →o Fin 3) : side215 q false f = side215 r false f := by
    have e : P₆ f q = P₆ f r := selectedV7124EdgeExt _ _ (congrFun (congrFun h (f 0)) (f 1))
    unfold side215
    rw [e,selectedV7136Color,selectedV7136Color,selectedV7129Color,selectedV7129Color,h]
  rw [selectedV7223Read,selectedV7223Read,Int.cast_sub]
  simp only [cost223,same]
  abel

theorem selectedV7223Detect (q r : D₆ 2) (h : q.val.1 = r.val.1)
    (a : area223 q = area223 r) : q = r := by
  have b := selectedV7223Delta q r h
  rw [a,sub_self] at b
  have z : (0 : ℤ) = coord219 r - coord219 q := by exact_mod_cast b
  have u := q.property.2.2.1 0 1 2 (by decide) (by decide)
  have v := r.property.2.2.1 0 1 2 (by decide) (by decide)
  unfold SelectedV7120Triangle at u v
  rw [h] at u
  have k : selectedV7120D (val219 r - val219 q) = 0 := by
    rw [map_sub,val219,val219]
    omega
  have e := (selectedV7120Kernel _).mp k
  change val219 r - val219 q = vec₆ (coord219 r - coord219 q) at e
  rw [← z,show vec₆ 0 = 0 by simp [selectedV7120Vector]] at e
  exact selectedV7222Ext (congrFun (congrFun h 0) 1) (congrFun (congrFun h 1) 2)
    (congrFun (congrFun h 0) 2) (sub_eq_zero.mp e).symm

def graph223 (d : Data217 n) (f : J m →o J n) (g : J m →o J 1) : Y₇ _⦋m⦌ :=
  (TopCat.toSSetObjEquiv X₀ (op ⦋m⦌)).symm
    ⟨fun z => d.2 (M₆ f z,M₆ g z),d.2.continuous.comp
      ((_root_.stdSimplex.continuous_map f).prodMk (_root_.stdSimplex.continuous_map g))⟩

theorem selectedV7223Sub (d : Data217 n) (f : J m →o J n) (g : J m →o J 1)
    (u : J k →o J m) :
    sub209 (graph223 d f g) u = graph223 d (f.comp u) (g.comp u) := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋k⦌)).injective
  apply ContinuousMap.ext
  intro z
  change d.2 (M₆ f (M₆ u z),M₆ g (M₆ u z)) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

theorem selectedV7223Restrict (d : Data217 n) (u : ⦋m⦌ ⟶ ⦋n⦌)
    (f : J k →o J m) (g : J k →o J 1) :
    graph223 (res217 u d) f g = graph223 d (u.toOrderHom.comp f) g := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋k⦌)).injective
  apply ContinuousMap.ext
  intro z
  change d.2 (M₆ u.toOrderHom (M₆ f z),M₆ g z) = _
  rw [_root_.stdSimplex.map_comp_apply]
  rfl

theorem selectedV7223Const (i : Fin 2) (p : S₆ n) :
    M₆ (OrderHom.const (J n) i) p = V₆ i := by
  let f : Fin 1 → Fin 2 := fun _ => i
  let g : J n → Fin 1 := fun _ => 0
  change M₆ (f ∘ g) p = _
  rw [← _root_.stdSimplex.map_comp_apply,show M₆ g p = V₆ 0 from Subsingleton.elim _ _,
    _root_.stdSimplex.map_vertex]
  rfl

theorem selectedV7223Ends (y : Y₇ _⦋n⦌) (d : Data217 n) (h : valid217 y d) :
    graph223 d (OrderHom.id _) (OrderHom.const _ 0) = unit223 d.1 ∧
    graph223 d (OrderHom.id _) (OrderHom.const _ 1) = y := by
  constructor
  · apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
    apply ContinuousMap.ext
    intro z
    change d.2 (M₆ id z,M₆ (OrderHom.const (J n) (0 : Fin 2)) z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const]
    exact h.1 z
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro z
  change d.2 (M₆ id z,M₆ (OrderHom.const (J n) (1 : Fin 2)) z) = _
  rw [_root_.stdSimplex.map_id_apply,selectedV7223Const]
  exact h.2 z

def line223 (i j : J n) (h : i ≤ j) : Fin 2 →o J n := seg208 i j h

theorem selectedV7223Bit (x : Y₇ _⦋n⦌) (i j : J n) (h : i ≤ j) :
    bit223 (sub209 x (line223 i j h)) = (at209 parity212 x).val i j := by
  rw [bit223,selectedV7209Sub]
  rfl

theorem selectedV7223Cycle (x : Y₇ _⦋3⦌) :
    oriented215 (sub209 x (δ₆ (3 : Fin 4)).toOrderHom) +
    oriented215 (sub209 x (δ₆ (1 : Fin 4)).toOrderHom) =
    sign213 (bit223 (sub209 x (line223 0 1 (by decide))))
      (oriented215 (sub209 x (δ₆ (0 : Fin 4)).toOrderHom)) +
    oriented215 (sub209 x (δ₆ (2 : Fin 4)).toOrderHom) := by
  rw [selectedV7223Bit]
  have a := selectedV7215Test.2.2 x
  have e (i j k : Fin 4) (u : i ≤ j) (v : j ≤ k) (r : Fin 4)
      (h : tri209 i j k u v = (δ₆ r).toOrderHom) :
      value210 oriented215 x i j k = oriented215 (sub209 x (δ₆ r).toOrderHom) := by
    rw [value210,dif_pos (And.intro u v),h]
  dsimp only at a
  rw [e 0 1 2 (by decide) (by decide) 3 (by ext l; fin_cases l <;> rfl),
    e 0 2 3 (by decide) (by decide) 1 (by ext l; fin_cases l <;> rfl),
    e 1 2 3 (by decide) (by decide) 0 (by ext l; fin_cases l <;> rfl),
    e 0 1 3 (by decide) (by decide) 2 (by ext l; fin_cases l <;> rfl)] at a
  exact a

theorem selectedV7223Triangle (x : Y₇ _⦋2⦌) :
    bit223 (sub209 x (line223 0 2 (by decide))) =
      xor (bit223 (sub209 x (line223 0 1 (by decide))))
        (bit223 (sub209 x (line223 1 2 (by decide)))) := by
  simp only [selectedV7223Bit]
  exact (at209 parity212 x).property.2 0 1 2 (by decide) (by decide)

def p2_0122 : Fin 4 →o Fin 3 := selectedV7123Tuple 0 1 2 2 (by decide) (by decide) (by decide)
def p2_012 : Fin 3 →o Fin 3 := OrderHom.id _
def p1_0001 : Fin 4 →o Fin 2 := selectedV7123Tuple 0 0 0 1 (by decide) (by decide) (by decide)
def p1_000 : Fin 3 →o Fin 2 := OrderHom.const _ 0
def p2_022 : Fin 3 →o Fin 3 := tri209 0 2 2 (by decide) (by decide)
def p1_001 : Fin 3 →o Fin 2 := tri209 0 0 1 (by decide) (by decide)
def p2_122 : Fin 3 →o Fin 3 := tri209 1 2 2 (by decide) (by decide)
def p2_01 : Fin 2 →o Fin 3 := line223 0 1 (by decide)
def p1_00 : Fin 2 →o Fin 2 := OrderHom.const _ 0
def p2_0112 : Fin 4 →o Fin 3 := selectedV7123Tuple 0 1 1 2 (by decide) (by decide) (by decide)
def p2_011 : Fin 3 →o Fin 3 := tri209 0 1 1 (by decide) (by decide)
def p1_0011 : Fin 4 →o Fin 2 := selectedV7123Tuple 0 0 1 1 (by decide) (by decide) (by decide)
def p1_011 : Fin 3 →o Fin 2 := tri209 0 1 1 (by decide) (by decide)
def p2_112 : Fin 3 →o Fin 3 := tri209 1 1 2 (by decide) (by decide)
def p2_0012 : Fin 4 →o Fin 3 := selectedV7123Tuple 0 0 1 2 (by decide) (by decide) (by decide)
def p2_001 : Fin 3 →o Fin 3 := tri209 0 0 1 (by decide) (by decide)
def p1_0111 : Fin 4 →o Fin 2 := selectedV7123Tuple 0 1 1 1 (by decide) (by decide) (by decide)
def p1_111 : Fin 3 →o Fin 2 := OrderHom.const _ 1
def p2_002 : Fin 3 →o Fin 3 := tri209 0 0 2 (by decide) (by decide)
def p2_00 : Fin 2 →o Fin 3 := OrderHom.const _ 0
def p1_01 : Fin 2 →o Fin 2 := OrderHom.id _
def p1_11 : Fin 2 →o Fin 2 := OrderHom.const _ 1

theorem selectedV7223Low (d : Data217 2) :
    oriented215 (graph223 d p2_012 p1_000) + oriented215 (graph223 d p2_022 p1_001) =
      sign213 (bit223 (graph223 d p2_01 p1_00)) (oriented215 (graph223 d p2_122 p1_001)) + oriented215 (graph223 d p2_012 p1_001) := by
  have h := selectedV7223Cycle (graph223 d p2_0122 p1_0001)
  simp only [selectedV7223Sub,
    show p2_0122.comp (δ₆ (3 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₆ (3 : Fin 4)).toOrderHom = p1_000 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (δ₆ (1 : Fin 4)).toOrderHom = p2_022 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₆ (1 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (δ₆ (0 : Fin 4)).toOrderHom = p2_122 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₆ (0 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (δ₆ (2 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₆ (2 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (line223 (0 : Fin 4) 1 (by decide)) = p2_01 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (line223 (0 : Fin 4) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl] at h
  exact h

theorem selectedV7223Mid (d : Data217 2) :
    oriented215 (graph223 d p2_011 p1_001) + oriented215 (graph223 d p2_012 p1_011) =
      sign213 (bit223 (graph223 d p2_01 p1_00)) (oriented215 (graph223 d p2_112 p1_011)) + oriented215 (graph223 d p2_012 p1_001) := by
  have h := selectedV7223Cycle (graph223 d p2_0112 p1_0011)
  simp only [selectedV7223Sub,
    show p2_0112.comp (δ₆ (3 : Fin 4)).toOrderHom = p2_011 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₆ (3 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₆ (1 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₆ (1 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₆ (0 : Fin 4)).toOrderHom = p2_112 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₆ (0 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₆ (2 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₆ (2 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (line223 (0 : Fin 4) 1 (by decide)) = p2_01 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (line223 (0 : Fin 4) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl] at h
  exact h

theorem selectedV7223High (d : Data217 2) :
    oriented215 (graph223 d p2_001 p1_011) + oriented215 (graph223 d p2_012 p1_011) =
      sign213 (bit223 (graph223 d p2_00 p1_01)) (oriented215 (graph223 d p2_012 p1_111)) + oriented215 (graph223 d p2_002 p1_011) := by
  have h := selectedV7223Cycle (graph223 d p2_0012 p1_0111)
  simp only [selectedV7223Sub,
    show p2_0012.comp (δ₆ (3 : Fin 4)).toOrderHom = p2_001 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₆ (3 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₆ (1 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₆ (1 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₆ (0 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₆ (0 : Fin 4)).toOrderHom = p1_111 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₆ (2 : Fin 4)).toOrderHom = p2_002 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₆ (2 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (line223 (0 : Fin 4) 1 (by decide)) = p2_00 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (line223 (0 : Fin 4) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl] at h
  exact h

theorem selectedV7223West (d : Data217 1) :
    bit223 (graph223 d p1_01 p1_01) =
      xor (bit223 (graph223 d p1_00 p1_01)) (bit223 (graph223 d p1_01 p1_11)) := by
  have h := selectedV7223Triangle (graph223 d p1_001 p1_011)
  simp only [selectedV7223Sub,
    show p1_001.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_11 by ext j; fin_cases j <;> rfl] at h
  exact h

theorem selectedV7223East (d : Data217 1) :
    bit223 (graph223 d p1_01 p1_01) =
      xor (bit223 (graph223 d p1_01 p1_00)) (bit223 (graph223 d p1_11 p1_01)) := by
  have h := selectedV7223Triangle (graph223 d p1_011 p1_001)
  simp only [selectedV7223Sub,
    show p1_011.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_11 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl] at h
  exact h

def side223 (d : Data217 1) := oriented215 (graph223 d p1_011 p1_001) -
  oriented215 (graph223 d p1_001 p1_011)

theorem selectedV7223Side0 (d : Data217 2) :
    side223 (res217 (δ₆ (0 : Fin 3)) d) =
      oriented215 (graph223 d p2_122 p1_001) - oriented215 (graph223 d p2_112 p1_011) := by
  rw [side223,selectedV7223Restrict,selectedV7223Restrict,
    show (δ₆ (0 : Fin 3)).toOrderHom.comp p1_011 = p2_122 by ext j; fin_cases j <;> rfl,
    show (δ₆ (0 : Fin 3)).toOrderHom.comp p1_001 = p2_112 by ext j; fin_cases j <;> rfl]

theorem selectedV7223Side1 (d : Data217 2) :
    side223 (res217 (δ₆ (1 : Fin 3)) d) =
      oriented215 (graph223 d p2_022 p1_001) - oriented215 (graph223 d p2_002 p1_011) := by
  rw [side223,selectedV7223Restrict,selectedV7223Restrict,
    show (δ₆ (1 : Fin 3)).toOrderHom.comp p1_011 = p2_022 by ext j; fin_cases j <;> rfl,
    show (δ₆ (1 : Fin 3)).toOrderHom.comp p1_001 = p2_002 by ext j; fin_cases j <;> rfl]

theorem selectedV7223Side2 (d : Data217 2) :
    side223 (res217 (δ₆ (2 : Fin 3)) d) =
      oriented215 (graph223 d p2_011 p1_001) - oriented215 (graph223 d p2_001 p1_011) := by
  rw [side223,selectedV7223Restrict,selectedV7223Restrict,
    show (δ₆ (2 : Fin 3)).toOrderHom.comp p1_011 = p2_011 by ext j; fin_cases j <;> rfl,
    show (δ₆ (2 : Fin 3)).toOrderHom.comp p1_001 = p2_001 by ext j; fin_cases j <;> rfl]

def base223 (d : Data217 1) := bit223 (unit223 d.1)
def turn223 (d : Data217 0) :=
  bit223 (graph223 d (OrderHom.const _ 0) (OrderHom.id _))

theorem selectedV7223Square (y : Y₇ _⦋1⦌) (d : Data217 1) (h : valid217 y d) :
    xor (base223 d) (turn223 (res217 (δ₆ (0 : Fin 2)) d)) =
    xor (turn223 (res217 (δ₆ (1 : Fin 2)) d)) (bit223 y) := by
  obtain ⟨a,b⟩ := selectedV7223Ends y d h
  change graph223 d p1_01 p1_00 = _ at a
  change graph223 d p1_01 p1_11 = _ at b
  have u := (selectedV7223East d).symm.trans (selectedV7223West d)
  rw [a,b] at u
  rw [turn223,turn223,selectedV7223Restrict,selectedV7223Restrict]
  exact u

theorem selectedV7223Prism (y : Y₇ _⦋2⦌) (d : Data217 2) (h : valid217 y d) :
    area223 d.1 =
      sign213 (turn223 (res217 (SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin 3)) :
        ⦋0⦌ ⟶ ⦋2⦌) d)) (oriented215 y) +
      side223 (res217 (δ₆ (2 : Fin 3)) d) +
      sign213 (base223 (res217 (δ₆ (2 : Fin 3)) d)) (side223 (res217 (δ₆ (0 : Fin 3)) d)) -
      side223 (res217 (δ₆ (1 : Fin 3)) d) := by
  obtain ⟨a,b⟩ := selectedV7223Ends y d h
  change graph223 d p2_012 p1_000 = _ at a
  change graph223 d p2_012 p1_111 = _ at b
  have e : graph223 d p2_01 p1_00 = unit223 (res217 (δ₆ (2 : Fin 3)) d).1 := by
    have w := congrArg (fun z : Y₇ _⦋2⦌ => sub209 z p2_01) a
    dsimp only at w
    rw [selectedV7223Sub,show p1_000.comp p2_01 = p1_00 by ext i; fin_cases i <;> rfl] at w
    have u := ConcreteCategory.congr_hom ((unit211 N₆).naturality (δ₆ (2 : Fin 3)).op) d.1
    rw [show p2_012.comp p2_01 = p2_01 by rfl] at w
    have v : p2_01 = (δ₆ (2 : Fin 3)).toOrderHom := by ext i; fin_cases i <;> rfl
    exact w.trans (by rw [v]; exact u.symm)
  have i := selectedV7223Low d
  have j := selectedV7223Mid d
  have k := selectedV7223High d
  rw [a,e] at i
  rw [e] at j
  rw [b] at k
  rw [selectedV7223Side0,selectedV7223Side1,selectedV7223Side2,turn223,selectedV7223Restrict]
  change area223 d.1 = sign213 (bit223 (graph223 d p2_00 p1_01)) (oriented215 y) + _ + _ - _
  unfold base223 area223
  cases t : bit223 (unit223 (res217 (δ₆ (2 : Fin 3)) d).1) <;>
    rw [t] at i j <;> simp only [sign213, Bool.false_eq_true, if_false, if_true] at i j k ⊢ <;> linarith

#print axioms selectedV7223Parity
#print axioms selectedV7223Area
#print axioms selectedV7223Edge
#print axioms selectedV7223Read
#print axioms selectedV7223Delta
#print axioms selectedV7223Detect
#print axioms selectedV7223Sub
#print axioms selectedV7223Restrict
#print axioms selectedV7223Const
#print axioms selectedV7223Ends
#print axioms selectedV7223Bit
#print axioms selectedV7223Cycle
#print axioms selectedV7223Triangle
#print axioms selectedV7223Low
#print axioms selectedV7223Mid
#print axioms selectedV7223High
#print axioms selectedV7223West
#print axioms selectedV7223East
#print axioms selectedV7223Side0
#print axioms selectedV7223Side1
#print axioms selectedV7223Side2
#print axioms selectedV7223Square
#print axioms selectedV7223Prism
end
end KUOS.Architecture.QiC60KanV7223
