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
set_option maxHeartbeats 900000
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

theorem selectedV7223Ends (y : Y₇ _⦋n⦌) (d : Data217 n) (h : valid217 y d) :
    graph223 d (OrderHom.id) (OrderHom.const _ 0) = unit223 d.1 ∧
    graph223 d (OrderHom.id) (OrderHom.const _ 1) = y := by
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
def p2_012 : Fin 3 →o Fin 3 := OrderHom.id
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
def p1_01 : Fin 2 →o Fin 2 := OrderHom.id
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
  bit223 (graph223 d (OrderHom.const _ 0) (OrderHom.id))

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
    have w : sub209 (graph223 d p2_012 p1_000) p2_01 = sub209 (unit223 d.1) p2_01 := congrArg (fun z : Y₇ _⦋2⦌ => sub209 z p2_01) a
    rw [selectedV7223Sub,show p1_000.comp p2_01 = p1_00 by ext i; fin_cases i <;> rfl] at w
    have u := ConcreteCategory.congr_hom ((unit211 N₆).naturality (δ₆ (2 : Fin 3)).op) d.1
    rw [show p2_012.comp p2_01 = p2_01 by rfl] at w
    have v : p2_01 = (δ₆ (2 : Fin 3)).toOrderHom := by ext i; fin_cases i <;> rfl
    have j : sub209 (unit223 d.1) p2_01 = unit223 (res217 (δ₆ (2 : Fin 3)) d).1 := by
      rw [v]
      exact u.symm
    exact w.trans j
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
    rw [t] at i j <;> simp [sign213] at i j k ⊢ <;> linarith

def balance223 (f : Fin 4 → D₆ 2) :=
  area223 (f 3) + area223 (f 1) =
    sign213 (par₆ ((f 3).val.1 0 1)) (area223 (f 0)) + area223 (f 2)

theorem selectedV7223Natural (f : ⦋m⦌ ⟶ ⦋n⦌) (q : D₆ n) :
    unit223 ((N₆).map f.op q) = (Y₇).map f.op (unit223 q) := by
  let w := unit211 N₆
  have e : w.app (op ⦋m⦌) ((N₆).map f.op q) = (Y₇).map f.op (w.app (op ⦋n⦌) q) :=
    ConcreteCategory.congr_hom (w.naturality f.op) q
  exact e

theorem selectedV7223Closed (q : D₆ 3) : balance223 (face222 q) := by
  have h := selectedV7223Cycle (unit223 q)
  have e (r : Fin 4) :
      sub209 (unit223 q) (δ₆ r).toOrderHom = unit223 (face222 q r) := by
    rw [face222,selectedV7223Natural]
    rfl
  rw [selectedV7223Bit,selectedV7223Parity,e,e,e,e] at h
  exact h

theorem selectedV7223Horn (f : Fin 4 → D₆ 2) (h : atlas222 f) :
    ∃ q : D₆ 3, (face222 q 3).val.1 = (f 3).val.1 ∧
      face222 q 0 = f 0 ∧ face222 q 1 = f 1 ∧ face222 q 2 = f 2 := by
  obtain ⟨g,a,b,c⟩ := h
  have tr (i j k : Fin 4) (u : i < j) (v : j < k) :
      SelectedV7120Triangle (g i j) (g j k) (g i k) (a i j k) := by
    obtain ⟨r,p,s,l⟩ := selectedV7124Omit (n := 2) (by decide) i j k
    obtain ⟨x,rfl⟩ := Fin.exists_succAbove_eq p
    obtain ⟨y,rfl⟩ := Fin.exists_succAbove_eq s
    obtain ⟨w,rfl⟩ := Fin.exists_succAbove_eq l
    rw [b,b,b,c]
    exact (f r).property.2.2.1 x y w ((Fin.strictMono_succAbove r).le_iff_le.mp u.le)
      ((Fin.strictMono_succAbove r).le_iff_le.mp v.le)
  obtain ⟨u,v,ug,va,hu,hv⟩ := selectedV7123Three 3 g a (fun i j k p t _ => tr i j k p t)
  obtain ⟨q,e,d⟩ := selectedV7123Normalize (n := 3) u v hu hv
  have vis : ∀ i j : Fin 4, i < j → SelectedV7123Visible (n := 3) 3 i j j j := by
    unfold SelectedV7123Visible
    decide
  have edges (r : Fin 4) : (face222 q r).val.1 = (f r).val.1 := by
    funext i j
    by_cases p : j ≤ i
    · exact ((face222 q r).property.1 i j p).trans ((f r).property.1 i j p).symm
    have t := Fin.strictMono_succAbove r (lt_of_not_ge p)
    exact (e _ _ t).trans ((ug _ _ t (vis _ _ t)).trans (b r i j))
  have faces (r : Fin 4) (p : r ≠ 3) : face222 q r = f r := by
    have w := edges r
    refine selectedV7222Ext (congrFun (congrFun w 0) 1) (congrFun (congrFun w 1) 2)
      (congrFun (congrFun w 0) 2) ?_
    have l := Fin.strictMono_succAbove r (show (0 : Fin 3) < 1 by decide)
    have m := Fin.strictMono_succAbove r (show (1 : Fin 3) < 2 by decide)
    have t : SelectedV7123Visible (n := 3) 3 (r.succAbove 0) (r.succAbove 1)
        (r.succAbove 2) (r.succAbove 2) := by
      refine ⟨r,p,?_,?_,?_,?_⟩ <;> exact (Fin.succAbove_ne _ _).symm
    exact (d _ _ _ l m).trans ((va _ _ _ l m t).trans (c r 0 1 2))
  exact ⟨q,edges 3,faces 0 (by decide),faces 1 (by decide),faces 2 (by decide)⟩

theorem selectedV7223Fill (f : Fin 4 → D₆ 2) (h : atlas222 f) (s : balance223 f) :
    ∃! q : D₆ 3, ∀ r, face222 q r = f r := by
  obtain ⟨q,e,a,b,c⟩ := selectedV7223Horn f h
  have u := selectedV7223Closed q
  unfold balance223 at u s
  rw [a,b,c,e,← s] at u
  have d := selectedV7223Detect _ _ e (add_right_cancel u)
  have k (r : Fin 4) : face222 q r = f r := by
    fin_cases r
    · exact a
    · exact b
    · exact c
    exact d
  exact ⟨q,k,fun y hy => selectedV7222Unique (n := 2) (by decide) y q
    (fun i => (hy i).trans (k i).symm)⟩

section Boundary
variable (P : Layer217 scheme217 3) (y : Y₇ _⦋3⦌)
def part223 (u : ⦋n⦌ ⟶ ⦋3⦌) (h : n ≤ 2) : Data217 n :=
  P.val ((Y₇).map u.op y) (Nat.lt_succ_of_le (le_trans (selectedV7217Rank _) h))

theorem selectedV7223Nat (u : ⦋n⦌ ⟶ ⦋3⦌) (h : n ≤ 2) (v : ⦋m⦌ ⟶ ⦋n⦌) (k : m ≤ 2) :
    res217 v (part223 P y u h) = part223 P y (v ≫ u) k := by
  have a := P.nat v ((Y₇).map u.op y) (Nat.lt_succ_of_le (le_trans (selectedV7217Rank _) h))
  have e : (Y₇).map v.op ((Y₇).map u.op y) = (Y₇).map (v ≫ u).op y := by
    rw [← comp_apply,← Functor.map_comp,← op_comp]
  refine a.symm.trans ?_
  unfold part223
  simp only [e]

def edge223 (i j : Fin 4) (h : i ≤ j) :=
  part223 P y (SimplexCategory.Hom.mk (line223 i j h)) (by decide)

def node223 (i : Fin 4) :=
  part223 P y (SimplexCategory.Hom.mk (OrderHom.const _ i) : ⦋0⦌ ⟶ ⦋3⦌) (by decide)

theorem selectedV7223Face (r : Fin 4) :
    let u := r.succAbove
    area223 (side222 P y r) =
      sign213 (turn223 (node223 P y (u 0))) (oriented215 (sub209 y (δ₆ r).toOrderHom)) +
      side223 (edge223 P y (u 0) (u 1) ((Fin.strictMono_succAbove r).monotone (by decide))) +
      sign213 (base223 (edge223 P y (u 0) (u 1) ((Fin.strictMono_succAbove r).monotone (by decide))))
        (side223 (edge223 P y (u 1) (u 2) ((Fin.strictMono_succAbove r).monotone (by decide)))) -
      side223 (edge223 P y (u 0) (u 2) ((Fin.strictMono_succAbove r).monotone (by decide))) := by
  let d := part223 P y (δ₆ r) le_rfl
  have ok : valid217 (sub209 y (δ₆ r).toOrderHom) d :=
    P.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  have a := selectedV7223Prism _ _ ok
  have e (i : Fin 3) (j k : Fin 3) (h : j ≤ k)
      (p : (δ₆ i).toOrderHom 0 = j) (q : (δ₆ i).toOrderHom 1 = k) :
      res217 (δ₆ i) d = edge223 P y (r.succAbove j) (r.succAbove k)
        ((Fin.strictMono_succAbove r).monotone h) := by
    unfold d edge223
    rw [selectedV7223Nat P y _ _ _ (by decide)]
    have eq : δ₆ i ≫ δ₆ r = SimplexCategory.Hom.mk (line223 (r.succAbove j)
        (r.succAbove k) ((Fin.strictMono_succAbove r).monotone h)) := by
      ext m
      fin_cases m
      · exact congrArg Fin.val (congrArg r.succAbove p)
      exact congrArg Fin.val (congrArg r.succAbove q)
    rw [eq]
  have w : res217 (SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin 3)) : ⦋0⦌ ⟶ ⦋2⦌) d =
      node223 P y (r.succAbove 0) := by
    exact selectedV7223Nat P y (δ₆ r) le_rfl _ (by decide)
  rw [w,e 2 0 1 (by decide) rfl rfl,e 0 1 2 (by decide) rfl rfl,e 1 0 2 (by decide) rfl rfl] at a
  exact a

theorem selectedV7223Vertical :
    xor (base223 (edge223 P y 0 1 (by decide))) (turn223 (node223 P y 1)) =
    xor (turn223 (node223 P y 0)) (bit223 (sub209 y (line223 0 1 (by decide)))) := by
  let u : ⦋1⦌ ⟶ ⦋3⦌ := SimplexCategory.Hom.mk (line223 0 1 (by decide))
  let d := part223 P y u (by decide)
  have ok : valid217 (sub209 y (line223 0 1 (by decide))) d :=
    P.ok _ (Nat.lt_succ_of_le (le_trans (selectedV7217Rank _) (by decide : 1 ≤ 2)))
  have e (r : Fin 2) (i : Fin 4) (h : (δ₆ r ≫ u).toOrderHom 0 = i) :
      res217 (δ₆ r) d = node223 P y i := by
    unfold node223 d
    rw [selectedV7223Nat P y _ _ _ (by decide)]
    have eq : δ₆ r ≫ u = (SimplexCategory.Hom.mk (OrderHom.const _ i) : ⦋0⦌ ⟶ ⦋3⦌) := by
      ext j
      fin_cases j
      exact congrArg Fin.val h
    rw [eq]
  have a := selectedV7223Square _ _ ok
  rw [e 0 1 rfl,e 1 0 rfl] at a
  exact a

theorem selectedV7223Base (d : Data217 1) : base223 d = par₆ (d.1.val.1 0 1) := by
  rw [base223,bit223,selectedV7223Parity]
  rfl

theorem selectedV7223Bottom :
    base223 (edge223 P y 0 1 (by decide)) = par₆ ((side222 P y 3).val.1 0 1) ∧
    base223 (edge223 P y 0 2 (by decide)) =
      xor (base223 (edge223 P y 0 1 (by decide))) (base223 (edge223 P y 1 2 (by decide))) := by
  let d := part223 P y (δ₆ (3 : Fin 4)) le_rfl
  have e (i : Fin 3) (j k : Fin 4) (h : j ≤ k)
      (a : (δ₆ i ≫ δ₆ (3 : Fin 4)).toOrderHom 0 = j)
      (b : (δ₆ i ≫ δ₆ (3 : Fin 4)).toOrderHom 1 = k) :
      res217 (δ₆ i) d = edge223 P y j k h := by
    unfold d edge223
    rw [selectedV7223Nat P y _ _ _ (by decide)]
    have w : δ₆ i ≫ δ₆ (3 : Fin 4) = SimplexCategory.Hom.mk (line223 j k h) := by
      ext m
      fin_cases m
      · exact congrArg Fin.val a
      exact congrArg Fin.val b
    rw [w]
  rw [← e 2 0 1 (by decide) rfl rfl,← e 1 0 2 (by decide) rfl rfl,
    ← e 0 1 2 (by decide) rfl rfl]
  simp only [selectedV7223Base]
  exact ⟨rfl,(base207 d.1).property.2 0 1 2 (by decide) (by decide)⟩

theorem selectedV7223Algebra (a b c u v w : Bool) (x y z t p q r s l m : ℝ)
    (i : c = xor a b) (j : xor a v = xor u w) (k : x + y = sign213 w z + t) :
    (sign213 u x + p + sign213 a s - q) + (sign213 u y + q + sign213 c m - r) =
      sign213 a (sign213 v z + s + sign213 b m - l) + (sign213 u t + p + sign213 a l - r) := by
  subst c
  rw [show x = sign213 w z + t - y by linarith]
  have transport (x : ℝ) : sign213 a (sign213 v x) = sign213 u (sign213 w x) := by
    have comp (p q : Bool) : sign213 p (sign213 q x) = sign213 (xor p q) x := by
      cases p <;> cases q <;> simp [sign213]
    rw [comp,comp,j]
  have add (p : Bool) (l m : ℝ) : sign213 p (l + m) = sign213 p l + sign213 p m := by
    cases p
    · rfl
    change -(l + m) = -l + -m
    abel
  have sub (p : Bool) (l m : ℝ) : sign213 p (l - m) = sign213 p l - sign213 p m := by
    cases p
    · rfl
    change -(l - m) = -l - -m
    abel
  have ab : sign213 a (sign213 b m) = sign213 (xor a b) m := by
    cases a <;> cases b <;> simp [sign213]
  simp only [sub,add,transport,ab]
  abel

theorem selectedV7223Balance : balance223 (side222 P y) := by
  obtain ⟨e,i⟩ := selectedV7223Bottom P y
  unfold balance223
  rw [← e,selectedV7223Face P y 3,selectedV7223Face P y 1,
    selectedV7223Face P y 0,selectedV7223Face P y 2]
  exact selectedV7223Algebra
    (base223 (edge223 P y 0 1 (by decide))) (base223 (edge223 P y 1 2 (by decide)))
    (base223 (edge223 P y 0 2 (by decide))) (turn223 (node223 P y 0))
    (turn223 (node223 P y 1)) (bit223 (sub209 y (line223 0 1 (by decide))))
    _ _ _ _ (side223 (edge223 P y 0 1 (by decide))) (side223 (edge223 P y 0 2 (by decide)))
    (side223 (edge223 P y 0 3 (by decide))) (side223 (edge223 P y 1 2 (by decide)))
    (side223 (edge223 P y 1 3 (by decide))) (side223 (edge223 P y 2 3 (by decide)))
    i (selectedV7223Vertical P y) (selectedV7223Cycle y)

theorem selectedV7223Three : ∃! q : D₆ 3, ∀ r, face222 q r = side222 P y r :=
  selectedV7223Fill _ (selectedV7222Atlas (by decide) P y) (selectedV7223Balance P y)

theorem selectedV7223Tetra :
    let f := side222 P y
    SelectedV7120Tetra ((f 3).val.1 0 1) (val219 (f 3)) (val219 (f 1))
      (val219 (f 0)) (val219 (f 2)) :=
  (selectedV7222Three _ (selectedV7222Atlas (by decide) P y)).mp (selectedV7223Three P y)

end Boundary

theorem selectedV7223Skeleton (hn : 2 ≤ n) (P : Layer217 scheme217 (n+1)) (y : Y₇ _⦋n+1⦌) :
    ∃! q : D₆ (n+1), ∀ r : Fin (n+2), (N₆).map (δ₆ r).op q = side222 P y r := by
  rcases hn.eq_or_lt with h|h
  · subst n
    exact selectedV7223Three P y
  exact selectedV7222Skeleton P y h

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

def quarter223 (b : Bool) : A₁ := π₃ (if b then -(1/4 : ℝ) else 0)

theorem selectedV7223Quarter (a b : Bool) :
    rot210 a b = quarter223 a + quarter223 b - quarter223 (xor a b) := by
  unfold quarter223 rot210
  rw [← AddCircle.coe_add,← AddCircle.coe_sub]
  apply congrArg π₃
  cases a <;> cases b <;> norm_num [real210]

theorem selectedV7223Mod (y : Y₇ _⦋2⦌) (b : Bool) :
    π₃ (sign213 b (oriented215 y)) =
      quarter223 (bit223 (sub209 y (line223 0 1 (by decide)))) +
      quarter223 (bit223 (sub209 y (line223 1 2 (by decide)))) -
      quarter223 (bit223 (sub209 y (line223 0 2 (by decide)))) := by
  rw [selectedV7213Sign,selectedV7215Test.1,selectedV7223Triangle,
    selectedV7223Bit,selectedV7223Bit,← selectedV7223Quarter]
  cases b
  · rfl
  exact selectedV7215Rot _ _

/-- A lift to the pullback of the double cover along the parity projection. -/
def sheet223 (y : Y₇ _⦋n⦌) (b : Bool) (v : C(S₆ n,Up209)) :=
  (∀ p, upProj209 (v p) = proj209 (geo213 y p)) ∧ mark212 v 0 = b

theorem selectedV7223Lift (y : Y₇ _⦋n⦌) (b : Bool) : ∃! v, sheet223 y b v := by
  obtain ⟨v,h⟩ := selectedV7212Lift (proj209.comp (geo213 y))
  have ex : ∃ u, sheet223 y b u := by
    by_cases e : mark212 v 0 = b
    · exact ⟨v,h,e⟩
    refine ⟨flip210.comp v,h,?_⟩
    change orient212 (flip210 (v (V₆ 0))) = b
    rw [selectedV7212Flip]
    unfold mark212 at e
    revert e
    cases orient212 (v (V₆ 0)) <;> cases b <;> decide
  obtain ⟨u,a⟩ := ex
  refine ⟨u,a,fun w k => ?_⟩
  have eq (p) := (k.1 p).trans (a.1 p).symm
  apply selectedV7212Unique u w eq
  rcases selectedV7212Sheets _ _ (eq (V₆ 0)) with t|t
  · exact t
  have e : orient212 (w (V₆ 0)) = orient212 (u (V₆ 0)) := k.2.trans a.2.symm
  rw [t,selectedV7212Flip] at e
  cases h : orient212 (u (V₆ 0)) <;> rw [h] at e <;> contradiction

theorem selectedV7223Sheet (y : Y₇ _⦋n⦌) (b : Bool) (v : C(S₆ n,Up209))
    (h : sheet223 y b v) (i : J n) :
    mark212 v i = xor b ((at209 parity212 y).val 0 i) := by
  change mark212 v i = xor b ((decode212 (proj209.comp (geo213 y))).val 0 i)
  rw [selectedV7212Decode _ v h.1,selectedV7212Label _ (Fin.zero_le i),h.2]
  cases b <;> cases mark212 v i <;> rfl

def q223 (b : Bool) : ℝ := if b then -(1/4) else 0
def cob223 (y : Y₇ _⦋2⦌) :=
  q223 ((at209 parity212 y).val 0 1) + q223 ((at209 parity212 y).val 1 2) -
    q223 ((at209 parity212 y).val 0 2)

theorem selectedV7223Period (y : Y₇ _⦋2⦌) (b : Bool) :
    ∃ z : ℤ, (z : ℝ) = sign213 b (oriented215 y) - cob223 y := by
  have h := selectedV7223Mod y b
  simp only [selectedV7223Bit] at h
  have a : π₃ (sign213 b (oriented215 y) - cob223 y) = 0 := by
    rw [AddCircle.coe_sub,h,cob223,AddCircle.coe_sub,AddCircle.coe_add]
    exact sub_self _
  obtain ⟨z,e⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp a
  rw [zsmul_eq_mul,mul_one] at e
  exact ⟨z,by linarith⟩

def integral223 (y : Y₇ _⦋2⦌) (b : Bool) := (selectedV7223Period y b).choose

theorem selectedV7223Cocycle (y : Y₇ _⦋3⦌) (b : Bool) :
    integral223 (sub209 y (δ₆ (3 : Fin 4)).toOrderHom) b +
    integral223 (sub209 y (δ₆ (1 : Fin 4)).toOrderHom) b =
    integral223 (sub209 y (δ₆ (0 : Fin 4)).toOrderHom)
      (xor b ((at209 parity212 y).val 0 1)) +
    integral223 (sub209 y (δ₆ (2 : Fin 4)).toOrderHom) b := by
  have k := selectedV7223Cycle y
  rw [selectedV7223Bit] at k
  have t (x : Y₇ _⦋2⦌) (c : Bool) : (integral223 x c : ℝ) =
      sign213 c (oriented215 x) - cob223 x := (selectedV7223Period x c).choose_spec
  have e : cob223 (sub209 y (δ₆ (3 : Fin 4)).toOrderHom) +
      cob223 (sub209 y (δ₆ (1 : Fin 4)).toOrderHom) =
      cob223 (sub209 y (δ₆ (0 : Fin 4)).toOrderHom) +
      cob223 (sub209 y (δ₆ (2 : Fin 4)).toOrderHom) := by
    simp only [cob223,selectedV7209Sub]
    let a (i j : Fin 4) := q223 ((at209 parity212 y).val i j)
    change (a 0 1 + a 1 2 - a 0 2) + (a 0 2 + a 2 3 - a 0 3) =
      (a 1 2 + a 2 3 - a 1 3) + (a 0 1 + a 1 3 - a 0 3)
    abel
  apply (show Function.Injective ((↑) : ℤ → ℝ) from Int.cast_injective)
  rw [Int.cast_add,Int.cast_add,t,t,t,t]
  cases b <;> cases u : (at209 parity212 y).val 0 1 <;> rw [u] at k <;>
    simp [sign213] at k ⊢ <;> linarith

theorem selectedV7223Cob (y : Y₇ _⦋2⦌) :
    cob223 y =
      q223 (bit223 (sub209 y (line223 0 1 (by decide)))) +
      q223 (bit223 (sub209 y (line223 1 2 (by decide)))) -
      q223 (bit223 (sub209 y (line223 0 2 (by decide)))) := by
  simp only [selectedV7223Bit,cob223]

def pair223 (d : Data217 1) (b : Bool) :=
  integral223 (graph223 d p1_011 p1_001) b - integral223 (graph223 d p1_001 p1_011) b

theorem selectedV7223SidePeriod (y : Y₇ _⦋1⦌) (d : Data217 1) (h : valid217 y d) (b : Bool) :
    (pair223 d b : ℝ) = sign213 b (side223 d) - (q223 (base223 d) +
      q223 (turn223 (res217 (δ₆ (0 : Fin 2)) d)) -
      q223 (turn223 (res217 (δ₆ (1 : Fin 2)) d)) - q223 (bit223 y)) := by
  have a := selectedV7223Cob (graph223 d p1_011 p1_001)
  have c := selectedV7223Cob (graph223 d p1_001 p1_011)
  simp only [selectedV7223Sub,
    show p1_001.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_11 by ext j; fin_cases j <;> rfl] at c
  simp only [selectedV7223Sub,
    show p1_011.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_11 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl] at a
  obtain ⟨k,l⟩ := selectedV7223Ends y d h
  change graph223 d p1_01 p1_00 = _ at k
  change graph223 d p1_01 p1_11 = _ at l
  rw [k] at a
  rw [l] at c
  have sub (x y : ℝ) : sign213 b (x-y) = sign213 b x - sign213 b y := by
    cases b
    · rfl
    change -(x - y) = -x - -y
    abel
  have t (x : Y₇ _⦋2⦌) : (integral223 x b : ℝ) =
      sign213 b (oriented215 x) - cob223 x := (selectedV7223Period x b).choose_spec
  rw [pair223,Int.cast_sub,t,t,side223,sub,a,c,turn223,turn223,
    selectedV7223Restrict,selectedV7223Restrict]
  have e : (δ₆ (0 : Fin 2)).toOrderHom.comp (OrderHom.const (Fin 2) (0 : Fin 1)) = p1_11 := by
    ext i
    fin_cases i <;> rfl
  have f : (δ₆ (1 : Fin 2)).toOrderHom.comp (OrderHom.const (Fin 2) (0 : Fin 1)) = p1_00 := by
    ext i
    fin_cases i <;> rfl
  rw [e,f,show (OrderHom.id : Fin 2 →o Fin 2) = p1_01 by rfl,base223]
  abel

section Local
variable (L : Layer219) (x : Y₇ _⦋2⦌)
def target223 :=
  sign213 (turn223 (corner219 L x 0)) (oriented215 x) + side223 (rim219 L x 2) +
    sign213 (base223 (rim219 L x 2)) (side223 (rim219 L x 0)) - side223 (rim219 L x 1)

def flux223 (z : ℤ) := area223 (tile219 L x z) - target223 L x

theorem selectedV7223Linear (z t : ℤ) :
    flux223 L x (z+t) = flux223 L x z + (t : ℝ) := by
  have e (u : ℤ) := (selectedV7219Faces L x (tile219 L x u)).mp ((tiles219 L x).symm u).property
  have k : (tile219 L x z).val.1 = (tile219 L x (z+t)).val.1 := by
    funext i j
    by_cases p : j ≤ i
    · exact ((tile219 L x z).property.1 i j p).trans ((tile219 L x (z+t)).property.1 i j p).symm
    have w := (show ∀ i j : Fin 3, ¬ j ≤ i → (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 2) ∨ (i = 0 ∧ j = 2) by decide) i j p
    rcases w with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact (e _).1.trans (e _).1.symm
    · exact (e _).2.1.trans (e _).2.1.symm
    exact (e _).2.2.trans (e _).2.2.symm
  have h := selectedV7223Delta _ _ k
  rw [selectedV7219Coordinate,selectedV7219Coordinate,add_sub_cancel_left] at h
  unfold flux223
  linarith

theorem selectedV7223Corner (i : Fin 3) (j : Fin 2) :
    res217 (SimplexCategory.Hom.mk (OrderHom.const _ j) : ⦋0⦌ ⟶ ⦋1⦌) (rim219 L x i) =
      corner219 L x ((δ₆ i).toOrderHom j) := by
  let f : ⦋0⦌ ⟶ ⦋1⦌ := SimplexCategory.Hom.mk (OrderHom.const _ j)
  have e : f ≫ δ₆ i = at219 ((δ₆ i).toOrderHom j) := by rfl
  have h := L.nat f (face219 x i) (Nat.lt_succ_of_le (selectedV7217Rank _))
  have w : (Y₇).map f.op (face219 x i) = (Y₇).map (at219 ((δ₆ i).toOrderHom j)).op x := by
    unfold face219
    rw [← comp_apply,← Functor.map_comp,← op_comp,e]
  have k : corner219 L x ((δ₆ i).toOrderHom j) = res217 f (rim219 L x i) := by
    refine Eq.trans ?_ h
    unfold corner219
    simp only [w]
  exact k.symm

theorem selectedV7223Rim (i : Fin 3) (b : Bool) :
    (pair223 (rim219 L x i) b : ℝ) = sign213 b (side223 (rim219 L x i)) - ( q223 (base223 (rim219 L x i)) +
      q223 (turn223 (corner219 L x ((δ₆ i).toOrderHom 1))) -
      q223 (turn223 (corner219 L x ((δ₆ i).toOrderHom 0))) - q223 (bit223 (face219 x i))) := by
  have ok : valid217 (face219 x i) (rim219 L x i) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  rw [selectedV7223SidePeriod _ _ ok,← selectedV7223Corner,← selectedV7223Corner]
  have e (r j : Fin 2) (h : (δ₆ r).toOrderHom 0 = j) :
      δ₆ r = (SimplexCategory.Hom.mk (OrderHom.const _ j) : ⦋0⦌ ⟶ ⦋1⦌) := by
    ext l
    fin_cases l
    exact congrArg Fin.val h
  rw [e 0 1 rfl,e 1 0 rfl]

theorem selectedV7223Edges (y : Y₇ _⦋2⦌) :
    cob223 y =
      q223 (bit223 (face219 y 2)) + q223 (bit223 (face219 y 0)) -
      q223 (bit223 (face219 y 1)) := by
  rw [selectedV7223Cob,
    show line223 (0 : Fin 3) 1 (by decide) = (δ₆ (2 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (1 : Fin 3) 2 (by decide) = (δ₆ (0 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (0 : Fin 3) 2 (by decide) = (δ₆ (1 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl]
  rfl

def shell223 (z : ℤ) :=
  integral223 (unit223 (tile219 L x z)) false - integral223 x (turn223 (corner219 L x 0)) -
    pair223 (rim219 L x 2) false - pair223 (rim219 L x 0) (base223 (rim219 L x 2)) +
    pair223 (rim219 L x 1) false

theorem selectedV7223Shell (z : ℤ) : (shell223 L x z : ℝ) = flux223 L x z := by
  have fit : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  have w (i : Fin 3) : bit223 (face219 (unit223 (tile219 L x z)) i) = base223 (rim219 L x i) := by
    have e : face219 (unit223 (tile219 L x z)) i = unit223 (rim219 L x i).1 := by
      rw [← fit i,selectedV7223Natural]
      rfl
    rw [e]
    rfl
  have t (y : Y₇ _⦋2⦌) (b : Bool) : (integral223 y b : ℝ) =
      sign213 b (oriented215 y) - cob223 y := (selectedV7223Period y b).choose_spec
  rw [shell223,Int.cast_add,Int.cast_sub,Int.cast_sub,Int.cast_sub,t,t,
    selectedV7223Rim,selectedV7223Rim,selectedV7223Rim,selectedV7223Edges,selectedV7223Edges,w,w,w]
  rw [show (δ₆ (2 : Fin 3)).toOrderHom 1 = 1 by rfl,
      show (δ₆ (2 : Fin 3)).toOrderHom 0 = 0 by rfl,
      show (δ₆ (0 : Fin 3)).toOrderHom 1 = 2 by rfl,
      show (δ₆ (0 : Fin 3)).toOrderHom 0 = 1 by rfl,
      show (δ₆ (1 : Fin 3)).toOrderHom 1 = 2 by rfl,
      show (δ₆ (1 : Fin 3)).toOrderHom 0 = 0 by rfl]
  unfold flux223 target223 area223
  simp only [show ∀ a : ℝ, sign213 false a = a from fun _ => rfl]
  abel

theorem selectedV7223Integral (z : ℤ) : ∃ n : ℤ, flux223 L x z = (n : ℝ) :=
  ⟨_,(selectedV7223Shell L x z).symm⟩

theorem selectedV7223Root : ∃! z, flux223 L x z = 0 := by
  obtain ⟨n,h⟩ := selectedV7223Integral L x 0
  have e (z : ℤ) : flux223 L x z = ((n+z : ℤ) : ℝ) := by
    simpa only [zero_add,h,Int.cast_add] using selectedV7223Linear L x 0 z
  refine ⟨-n,by change flux223 L x (-n) = 0; rw [e,add_neg_cancel,Int.cast_zero],?_⟩
  intro z k
  rw [e] at k
  have a : n + z = 0 := by exact_mod_cast k
  omega

theorem selectedV7223Necessary (z : ℤ) (h : film219 L x z) : flux223 L x z = 0 := by
  obtain ⟨F,a,b⟩ := h
  let d : Data217 2 := (tile219 L x z,F)
  have k : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  have e (i : Fin 3) : res217 (δ₆ i) d = rim219 L x i := Prod.ext (k i) (b i).symm
  have c : res217 (at219 0) d = corner219 L x 0 := by
    have p := selectedV7223Corner L x 2 0
    rw [← e] at p
    let f : ⦋0⦌ ⟶ ⦋1⦌ := SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin 2))
    have w : res217 f (res217 (δ₆ (2 : Fin 3)) d) = res217 (at219 0) d :=
      scheme217.comp f (δ₆ (2 : Fin 3)) d
    exact w.symm.trans p
  have t := selectedV7223Prism x d a
  change area223 d.1 = sign213 (turn223 (res217 (at219 0) d)) (oriented215 x) + _ + _ - _ at t
  rw [c,e,e,e] at t
  exact sub_eq_zero.mpr t

theorem selectedV7223Unique {z t : ℤ} (a : film219 L x z) (b : film219 L x t) : z = t :=
  (selectedV7223Root L x).unique (selectedV7223Necessary L x z a) (selectedV7223Necessary L x t b)

/-- The remaining geometric comparison asks only for an integral period on based classes.
    Neither its sign nor its normalization on the generator is prescribed. -/
def period223 := ∃ p : M₂ →+ ℤ, ∀ n, flux223 L x n = (p (defect221 L x n) : ℝ)

theorem selectedV7223Unit (h : period223 L x) :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ n, wind221 L x (n+1) = wind221 L x n + s := by
  obtain ⟨p,hp⟩ := h
  obtain ⟨u,hu⟩ := selectedV7205Winding.2 1
  have e (v : M₂) : p v = d₈ v * p u := by
    have q : v = (d₈ v) • u := by
      apply selectedV7205Winding.1
      rw [map_zsmul,hu,zsmul_eq_mul,Int.cast_id,mul_one]
    exact (congrArg p q).trans (by rw [map_zsmul,zsmul_eq_mul,Int.cast_id])
  have step (n : ℤ) : (wind221 L x (n+1) - wind221 L x n) * p u = 1 := by
    have q := selectedV7223Linear L x n 1
    rw [hp,hp] at q
    have r : p (defect221 L x (n+1)) = p (defect221 L x n) + 1 := by exact_mod_cast q
    rw [e (defect221 L x (n+1)),e (defect221 L x n)] at r
    unfold wind221
    rw [sub_mul,r]
    omega
  have k : p u ∣ (1 : ℤ) := ⟨_,(step 0).symm.trans (mul_comm _ _)⟩
  have w : p u = 1 ∨ p u = -1 := Int.isUnit_iff.mp (isUnit_of_dvd_one k)
  refine ⟨_,w,fun n => ?_⟩
  have a := step n
  rcases w with b|b <;> rw [b] at a ⊢ <;> simp at a <;> omega

theorem selectedV7223Straight (h : period223 L x) : straight221 (wind221 L x) := by
  obtain ⟨s,a,b⟩ := selectedV7223Unit L x h
  intro n
  have i := b n
  have j := b (n+1)
  rw [add_assoc,show (1:ℤ)+1 = 2 by decide] at j
  omega

theorem selectedV7223Jump (h : period223 L x) :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ n,
      (eval207 (jump221 L x n)).HomotopicRel (eval207 (w₀ s)) b₉ :=
  selectedV7222Jump L x ((selectedV7222Criterion L x).mpr (selectedV7223Straight L x h))

end Local

def periods223 := ∀ (L : Layer219) (q : (Y₇).nonDegenerate 2), period223 L q.val

theorem selectedV7223Faces (h : periods223) : faces217 scheme217 1 :=
  selectedV7221Local (fun L q => selectedV7223Straight L q.val (h L q))

def extend223 := ∀ (n : ℕ) (_hn : 2 ≤ n) (P : Layer217 scheme217 (n+1))
    (y : (Y₇).nonDegenerate (n+1)) (q : D₆ (n+1)),
    (∀ r : Fin (n+2), (N₆).map (δ₆ r).op q = side222 P y.val r) →
    ∃ F : C(S₆ (n+1) × S₆ 1,X₀), valid217 y.val (q,F) ∧
      ∀ r : Fin (n+2), (res217 (δ₆ r) (q,F)).2 =
        (show Data217 n from P.val ((Y₇).map (δ₆ r).op y.val)
          (Nat.lt_succ_of_le (selectedV7217Rank _))).2

theorem selectedV7223Higher (h : periods223) (t : extend223) : higher218 := by
  intro n
  cases n with
  | zero => exact selectedV7223Faces h
  | succ n =>
    intro P y
    obtain ⟨q,k,_⟩ := selectedV7223Skeleton (n := n+2) (by omega) P y.val
    obtain ⟨F,a,b⟩ := t _ (by omega) P y q k
    exact ⟨(q,F),a,fun r => Prod.ext (k r).symm (b r).symm⟩

theorem selectedV7223Right (h : periods223) (t : extend223) : right214 decoder215 :=
  selectedV7218Right (selectedV7223Higher h t)

theorem selectedV7223Classification (h : periods223) (t : extend223)
    {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7218Classification (selectedV7223Higher h t) s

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
#print axioms selectedV7223Natural
#print axioms selectedV7223Closed
#print axioms selectedV7223Horn
#print axioms selectedV7223Fill
#print axioms selectedV7223Nat
#print axioms selectedV7223Face
#print axioms selectedV7223Vertical
#print axioms selectedV7223Base
#print axioms selectedV7223Bottom
#print axioms selectedV7223Algebra
#print axioms selectedV7223Balance
#print axioms selectedV7223Three
#print axioms selectedV7223Tetra
#print axioms selectedV7223Skeleton
#print axioms selectedV7223Quarter
#print axioms selectedV7223Mod
#print axioms selectedV7223Lift
#print axioms selectedV7223Sheet
#print axioms selectedV7223Period
#print axioms selectedV7223Cocycle
#print axioms selectedV7223Cob
#print axioms selectedV7223SidePeriod
#print axioms selectedV7223Linear
#print axioms selectedV7223Corner
#print axioms selectedV7223Rim
#print axioms selectedV7223Edges
#print axioms selectedV7223Shell
#print axioms selectedV7223Integral
#print axioms selectedV7223Root
#print axioms selectedV7223Necessary
#print axioms selectedV7223Unique
#print axioms selectedV7223Unit
#print axioms selectedV7223Straight
#print axioms selectedV7223Jump
#print axioms selectedV7223Faces
#print axioms selectedV7223Higher
#print axioms selectedV7223Right
#print axioms selectedV7223Classification
end
end KUOS.Architecture.QiC60KanV7223
