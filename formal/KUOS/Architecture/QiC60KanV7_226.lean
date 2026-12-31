import KUOS.Architecture.QiC60KanV7_225

/-! Lifted prism cycles and explicit tetrahedral differences.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7226
open KUOS.Architecture.QiC60KanV7225
open KUOS.Architecture.QiC60KanV7224
open KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7222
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


abbrev Edge226 := Y₇ _⦋1⦌ → Bool → ℤ
def cob226 (w : Edge226) (y : Y₇ _⦋2⦌) (b : Bool) : ℤ :=
  w (face219 y 2) b + w (face219 y 0) (xor b (bit223 (face219 y 2))) - w (face219 y 1) b

def cycle226 (c : Chain224) := ∀ w : Edge226, c (cob226 w) = 0

theorem selectedV7226Edges (w : Edge226) (y : Y₇ _⦋2⦌) (b : Bool) :
    cob226 w y b =
      w (sub209 y (line223 0 1 (by decide))) b +
      w (sub209 y (line223 1 2 (by decide))) (xor b (bit223 (sub209 y (line223 0 1 (by decide))))) -
      w (sub209 y (line223 0 2 (by decide))) b := by
  rw [show line223 (0 : Fin 3) 1 (by decide) = (δ₆ (2 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (1 : Fin 3) 2 (by decide) = (δ₆ (0 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (0 : Fin 3) 2 (by decide) = (δ₆ (1 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl]
  rfl

def rise226 (d : Data217 0) :=
  graph223 d (OrderHom.const _ 0) OrderHom.id

theorem selectedV7226Panel (w : Edge226) (y : Y₇ _⦋1⦌) (d : Data217 1)
    (h : valid217 y d) (b : Bool) :
    panel224 d b (cob226 w) = w (unit223 d.1) b +
      w (rise226 (res217 (δ₆ (0 : Fin 2)) d)) (xor b (base223 d)) -
      w (rise226 (res217 (δ₆ (1 : Fin 2)) d)) b -
      w y (xor b (turn223 (res217 (δ₆ (1 : Fin 2)) d))) := by
  have a := selectedV7226Edges w (graph223 d p1_011 p1_001) b
  have c := selectedV7226Edges w (graph223 d p1_001 p1_011) b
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
  rw [panel224,a,c,rise226,rise226,turn223,selectedV7223Restrict,selectedV7223Restrict]
  have e : (δ₆ (0 : Fin 2)).toOrderHom.comp (OrderHom.const (Fin 2) (0 : Fin 1)) = p1_11 := by
    ext i
    fin_cases i <;> rfl
  have f : (δ₆ (1 : Fin 2)).toOrderHom.comp (OrderHom.const (Fin 2) (0 : Fin 1)) = p1_00 := by
    ext i
    fin_cases i <;> rfl
  rw [e,f,show (OrderHom.id : Fin 2 →o Fin 2) = p1_01 by rfl,base223]
  abel

variable (L : Layer219) (x : Y₇ _⦋2⦌)

theorem selectedV7226Ends (i : Fin 3) (r : Fin 2) :
    res217 (δ₆ r) (rim219 L x i) = corner219 L x ((δ₆ i).toOrderHom ((δ₆ r).toOrderHom 0)) := by
  have e : δ₆ r = (SimplexCategory.Hom.mk (OrderHom.const _ ((δ₆ r).toOrderHom 0)) : ⦋0⦌ ⟶ ⦋1⦌) := by
    ext j
    fin_cases j
    rfl
  exact (congrArg (fun f => res217 f (rim219 L x i)) e).trans (selectedV7223Corner L x i _)

theorem selectedV7226Rim (w : Edge226) (i : Fin 3) (b : Bool) :
    panel224 (rim219 L x i) b (cob226 w) =
      w (unit223 (rim219 L x i).1) b +
      w (rise226 (corner219 L x ((δ₆ i).toOrderHom 1))) (xor b (base223 (rim219 L x i))) -
      w (rise226 (corner219 L x ((δ₆ i).toOrderHom 0))) b -
      w (face219 x i) (xor b (turn223 (corner219 L x ((δ₆ i).toOrderHom 0)))) := by
  have ok : valid217 (face219 x i) (rim219 L x i) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  rw [selectedV7226Panel _ _ _ ok,selectedV7226Ends,selectedV7226Ends]
  rfl

theorem selectedV7226Corner :
    xor (base223 (rim219 L x 2)) (turn223 (corner219 L x 1)) =
      xor (turn223 (corner219 L x 0)) (bit223 (face219 x 2)) := by
  have ok : valid217 (face219 x 2) (rim219 L x 2) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  have e := selectedV7223Square _ _ ok
  rw [selectedV7226Ends,selectedV7226Ends] at e
  exact e

theorem selectedV7226Cycle (z : ℤ) : cycle226 (prism224 L x z) := by
  intro w
  have fit : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  have f (i : Fin 3) : face219 (unit223 (tile219 L x z)) i = unit223 (rim219 L x i).1 := by
    rw [← fit i,selectedV7223Natural]
  have g : xor (base223 (rim219 L x 2)) (base223 (rim219 L x 0)) = base223 (rim219 L x 1) := by
    simp only [selectedV7223Base]
    exact (selectedV7219Parity L x).symm
  rw [prism224,selectedV7226Rim,selectedV7226Rim,selectedV7226Rim,cob226,cob226,f,f,f]
  rw [show (δ₆ (2 : Fin 3)).toOrderHom 1 = 1 by rfl,
      show (δ₆ (2 : Fin 3)).toOrderHom 0 = 0 by rfl,
      show (δ₆ (0 : Fin 3)).toOrderHom 1 = 2 by rfl,
      show (δ₆ (0 : Fin 3)).toOrderHom 0 = 1 by rfl,
      show (δ₆ (1 : Fin 3)).toOrderHom 1 = 2 by rfl,
      show (δ₆ (1 : Fin 3)).toOrderHom 0 = 0 by rfl]
  rw [g,selectedV7226Corner]
  simp only [Bool.false_xor]
  unfold base223
  abel

def atom226 (q : D₆ 2) : Chain224 := fun c => c (unit223 q) false
def sphere226 (n : ℤ) := atom226 (selectedV7120Sphere n)
def reduced226 (n : ℤ) := sphere226 n - sphere226 0

theorem selectedV7226Boundary (q : D₆ 3) (h : q.val.1 0 1 = 0) :
    atom226 (face222 q 3) + atom226 (face222 q 1) -
      (atom226 (face222 q 0) + atom226 (face222 q 2)) ∈ fillings224 := by
  have e (r : Fin 4) :
      sub209 (unit223 q) (δ₆ r).toOrderHom = unit223 (face222 q r) := by
    rw [face222,selectedV7223Natural]
    rfl
  have k : (at209 parity212 (unit223 q)).val 0 1 = false := by
    rw [selectedV7223Parity]
    change par₆ (q.val.1 0 1) = false
    rw [h]
    rfl
  apply AddSubgroup.subset_closure
  refine ⟨unit223 q,false,?_⟩
  funext c
  rw [boundary224,e,e,e,e,k]
  rfl

theorem selectedV7226Thin (e : D₆ 1) :
    sphere226 0 - atom226 (thin222 e) ∈ fillings224 := by
  have thin (g : ℤ) : SelectedV7120Triangle 0 g g 0 := by
    unfold SelectedV7120Triangle
    rw [zero_add,map_zero,add_zero]
  obtain ⟨q,a,b,c,d,f,g,i,j,k,l⟩ := selectedV7221Tetra 0 (edgeInt219 e) (edgeInt219 e)
    0 0 0 0 (thin _) (thin _) (thin _) (thin _) rfl
  have u : face222 q 3 = selectedV7120Sphere 0 := selectedV7222Ext a d b i
  have v : face222 q 1 = thin222 e := selectedV7222Thin _ _ b g c j
  have w : face222 q 0 = thin222 e := selectedV7222Thin _ _ d g f k
  have t : face222 q 2 = thin222 e := selectedV7222Thin _ _ a f c l
  have r := selectedV7226Boundary q a
  rw [u,v,w,t,add_sub_add_right_eq_sub] at r
  exact r

theorem selectedV7226Sum (m n : ℤ) :
    reduced226 m + reduced226 n - reduced226 (m+n) ∈ fillings224 := by
  have v : vec₆ m + vec₆ n = vec₆ (m+n) := by
    change (-m,m) + (-n,n) = (-(m+n),m+n)
    exact Prod.ext (by dsimp; omega) rfl
  obtain ⟨q,a,b,c,d,e,f,i,j,k,l⟩ := selectedV7221Tetra 0 0 0 (vec₆ m) (vec₆ n)
    (vec₆ (m+n)) (vec₆ 0) (selectedV7221Strip _ _) (selectedV7221Strip _ _)
    (selectedV7221Strip _ _) (selectedV7221Strip _ _)
    (by rw [v,show vec₆ 0 = 0 by simp [selectedV7120Vector],add_zero])
  have p : face222 q 3 = selectedV7120Sphere m := selectedV7222Ext a d b i
  have r : face222 q 1 = selectedV7120Sphere n := selectedV7222Ext b f c j
  have s : face222 q 0 = selectedV7120Sphere (m+n) := selectedV7222Ext d f e k
  have t : face222 q 2 = selectedV7120Sphere 0 := selectedV7222Ext a e c l
  have h := selectedV7226Boundary q a
  rw [p,r,s,t] at h
  rw [show reduced226 m + reduced226 n - reduced226 (m+n) =
    sphere226 m + sphere226 n - (sphere226 (m+n) + sphere226 0) by unfold reduced226; abel]
  exact h

theorem selectedV7226Difference (z t : ℤ) :
    prism224 L x (z+t) - prism224 L x z - reduced226 t ∈ fillings224 := by
  obtain ⟨q,r,k,l,a,b,c,d,e,f,g⟩ := selectedV7222Pair L x z t
  have u := selectedV7226Boundary q k
  have v := selectedV7226Boundary r l
  rw [a,c,d,e] at u
  rw [← b,f,g] at v
  have cancel (a b c d e f g : Chain224)
      (m : a + b - (c + d) ∈ fillings224)
      (n : e + a - (f + f) ∈ fillings224)
      (p : g - f ∈ fillings224) (s : g - d ∈ fillings224) :
      b - c - (e - g) ∈ fillings224 := by
    rw [show b - c - (e - g) = (a + b - (c + d) - (e + a - (f + f))) +
      ((g - f) + (g - f) - (g - d)) by abel]
    exact fillings224.add_mem (fillings224.sub_mem m n)
      (fillings224.sub_mem (fillings224.add_mem p p) s)
  have w : prism224 L x (z+t) - prism224 L x z =
      atom226 (tile219 L x (z+t)) - atom226 (tile219 L x z) := by
    funext p
    simp only [Pi.sub_apply,prism224,atom226]
    abel
  rw [w,reduced226]
  exact cancel _ _ _ _ _ _ _ u v (selectedV7226Thin (rim219 L x 2).1)
    (selectedV7226Thin (rim219 L x 1).1)

theorem selectedV7226Evaluate (n : ℤ) : evaluate224 (reduced226 n) = n := by
  obtain ⟨M⟩ := selectedV7218Skeleton
  let y := unit223 (selectedV7120Sphere 0)
  have e : evaluate224 (prism224 M y (0+n) - prism224 M y 0 - reduced226 n) = 0 :=
    selectedV7224Closed (selectedV7226Difference M y 0 n)
  rw [map_sub,selectedV7225Step,sub_eq_zero] at e
  exact e.symm

theorem selectedV7226Inject {m n : ℤ} :
    reduced226 m - reduced226 n ∈ fillings224 ↔ m = n := by
  constructor
  · intro h
    have e : evaluate224 (reduced226 m - reduced226 n) = 0 := selectedV7224Closed h
    rw [map_sub,selectedV7226Evaluate,selectedV7226Evaluate,sub_eq_zero] at e
    exact e
  rintro rfl
  rw [sub_self]
  exact fillings224.zero_mem

def represent226 (u : M₂) := reduced226 (d₈ u)

theorem selectedV7226Add (u v : M₂) :
    represent226 (u+v) - (represent226 u + represent226 v) ∈ fillings224 := by
  simp only [represent226,map_add]
  rw [← neg_sub]
  exact fillings224.neg_mem (selectedV7226Sum _ _)

theorem selectedV7226Faithful (u v : M₂) :
    represent226 u - represent226 v ∈ fillings224 ↔ u = v := by
  rw [represent226,represent226,selectedV7226Inject,selectedV7205Winding.1.eq_iff]

/-- Only constancy of the discrepancy modulo fillings is required.
    Its value at the origin is not prescribed. -/
def transport226 (H : M₂ → Chain224) :=
  ∀ n : ℤ, H (defect221 L x (n+1)) - H (defect221 L x n) - reduced226 1 ∈ fillings224

theorem selectedV7226Transport (H : M₂ → Chain224)
    (h : ∀ a b, H (a+b) - (H a + H b) ∈ fillings224)
    (k : transport226 L x H) : period223 L x := by
  let f := fun a => evaluate224 (H a)
  have add (a b) : f (a+b) = f a + f b := by
    have e : evaluate224 (H (a+b) - (H a + H b)) = 0 := selectedV7224Closed (h a b)
    rw [map_sub,map_add,sub_eq_zero] at e
    exact e
  have z := add 0 0
  rw [zero_add] at z
  let p : M₂ →+ ℤ := { toFun := f, map_zero' := by omega, map_add' := add }
  have step (n : ℤ) : p (defect221 L x (n+1)) = p (defect221 L x n) + 1 := by
    have e : evaluate224 (H (defect221 L x (n+1)) - H (defect221 L x n) - reduced226 1) = 0 :=
      selectedV7224Closed (k n)
    rw [map_sub,map_sub,selectedV7226Evaluate] at e
    change evaluate224 (H (defect221 L x (n+1))) = evaluate224 (H (defect221 L x n)) + 1
    omega
  obtain ⟨u,hu⟩ := selectedV7205Winding.2 1
  have read (v : M₂) : p v = d₈ v * p u := by
    have q : v = (d₈ v) • u := by
      apply selectedV7205Winding.1
      rw [map_zsmul,hu,zsmul_eq_mul,Int.cast_id,mul_one]
    exact (congrArg p q).trans (by rw [map_zsmul,zsmul_eq_mul,Int.cast_id])
  have mul (n : ℤ) : (wind221 L x (n+1) - wind221 L x n) * p u = 1 := by
    have a := step n
    rw [read (defect221 L x (n+1)),read (defect221 L x n)] at a
    unfold wind221
    rw [sub_mul,a]
    omega
  have d : p u ∣ (1 : ℤ) := ⟨_,(mul 0).symm.trans (mul_comm _ _)⟩
  have b : p u = 1 ∨ p u = -1 := Int.isUnit_iff.mp (isUnit_of_dvd_one d)
  apply (selectedV7224Iff L x).mpr
  intro n
  have a := mul n
  have c := mul (n+1)
  rw [add_assoc,show (1:ℤ)+1 = 2 by decide] at c
  rcases b with r|r <;> rw [r] at a c <;> simp at a c <;> omega

theorem selectedV7226Constant (H : M₂ → Chain224)
    (h : ∀ a b, H (a+b) - (H a + H b) ∈ fillings224)
    (k : ∀ n, (H (defect221 L x (n+1)) - prism224 L x (n+1)) -
        (H (defect221 L x n) - prism224 L x n) ∈ fillings224) : period223 L x := by
  apply selectedV7226Transport L x H h
  intro n
  rw [show H (defect221 L x (n+1)) - H (defect221 L x n) - reduced226 1 =
      ((H (defect221 L x (n+1)) - prism224 L x (n+1)) -
        (H (defect221 L x n) - prism224 L x n)) +
      (prism224 L x (n+1) - prism224 L x n - reduced226 1) by abel]
  exact fillings224.add_mem (k n) (selectedV7226Difference L x n 1)

abbrev Test226 := Y₇ _⦋2⦌ → Bool → ℤ
def sweep226 (d : Data217 2) (b : Bool) :=
  boundary224 (graph223 d p2_0122 p1_0001) b -
  boundary224 (graph223 d p2_0112 p1_0011) b +
  boundary224 (graph223 d p2_0012 p1_0111) b

theorem selectedV7226Sweep (d : Data217 2) (b : Bool) : sweep226 d b ∈ fillings224 := by
  have k (y : Y₇ _⦋3⦌) : boundary224 y b ∈ fillings224 :=
    AddSubgroup.subset_closure ⟨y,b,rfl⟩
  exact fillings224.add_mem (fillings224.sub_mem (k _) (k _)) (k _)

theorem selectedV7226Formula (y : Y₇ _⦋3⦌) (b : Bool) (c : Test226) :
    boundary224 y b c =
      c (sub209 y (δ₆ (3 : Fin 4)).toOrderHom) b + c (sub209 y (δ₆ (1 : Fin 4)).toOrderHom) b -
      (c (sub209 y (δ₆ (0 : Fin 4)).toOrderHom) (xor b (bit223 (sub209 y (line223 0 1 (by decide))))) +
      c (sub209 y (δ₆ (2 : Fin 4)).toOrderHom) b) := by
  rw [selectedV7223Bit]
  rfl

theorem selectedV7226Low (d : Data217 2) (b : Bool) (c : Test226) :
    boundary224 (graph223 d p2_0122 p1_0001) b c =
    c (graph223 d p2_012 p1_000) b + c (graph223 d p2_022 p1_001) b -
      (c (graph223 d p2_122 p1_001) (xor b (bit223 (graph223 d p2_01 p1_00))) + c (graph223 d p2_012 p1_001) b) := by
  have h := selectedV7226Formula (graph223 d p2_0122 p1_0001) b c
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

theorem selectedV7226Mid (d : Data217 2) (b : Bool) (c : Test226) :
    boundary224 (graph223 d p2_0112 p1_0011) b c =
    c (graph223 d p2_011 p1_001) b + c (graph223 d p2_012 p1_011) b -
      (c (graph223 d p2_112 p1_011) (xor b (bit223 (graph223 d p2_01 p1_00))) + c (graph223 d p2_012 p1_001) b) := by
  have h := selectedV7226Formula (graph223 d p2_0112 p1_0011) b c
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

theorem selectedV7226High (d : Data217 2) (b : Bool) (c : Test226) :
    boundary224 (graph223 d p2_0012 p1_0111) b c =
    c (graph223 d p2_001 p1_011) b + c (graph223 d p2_012 p1_011) b -
      (c (graph223 d p2_012 p1_111) (xor b (bit223 (graph223 d p2_00 p1_01))) + c (graph223 d p2_002 p1_011) b) := by
  have h := selectedV7226Formula (graph223 d p2_0012 p1_0111) b c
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

theorem selectedV7226Side0 (d : Data217 2) (b : Bool) (c : Test226) :
    panel224 (res217 (δ₆ (0 : Fin 3)) d) b c =
      c (graph223 d p2_122 p1_001) b - c (graph223 d p2_112 p1_011) b := by
  rw [panel224,selectedV7223Restrict,selectedV7223Restrict,
    show (δ₆ (0 : Fin 3)).toOrderHom.comp p1_011 = p2_122 by ext j; fin_cases j <;> rfl,
    show (δ₆ (0 : Fin 3)).toOrderHom.comp p1_001 = p2_112 by ext j; fin_cases j <;> rfl]

theorem selectedV7226Side1 (d : Data217 2) (b : Bool) (c : Test226) :
    panel224 (res217 (δ₆ (1 : Fin 3)) d) b c =
      c (graph223 d p2_022 p1_001) b - c (graph223 d p2_002 p1_011) b := by
  rw [panel224,selectedV7223Restrict,selectedV7223Restrict,
    show (δ₆ (1 : Fin 3)).toOrderHom.comp p1_011 = p2_022 by ext j; fin_cases j <;> rfl,
    show (δ₆ (1 : Fin 3)).toOrderHom.comp p1_001 = p2_002 by ext j; fin_cases j <;> rfl]

theorem selectedV7226Side2 (d : Data217 2) (b : Bool) (c : Test226) :
    panel224 (res217 (δ₆ (2 : Fin 3)) d) b c =
      c (graph223 d p2_011 p1_001) b - c (graph223 d p2_001 p1_011) b := by
  rw [panel224,selectedV7223Restrict,selectedV7223Restrict,
    show (δ₆ (2 : Fin 3)).toOrderHom.comp p1_011 = p2_011 by ext j; fin_cases j <;> rfl,
    show (δ₆ (2 : Fin 3)).toOrderHom.comp p1_001 = p2_001 by ext j; fin_cases j <;> rfl]

theorem selectedV7226Stokes (d : Data217 2) (b : Bool) (c : Test226) :
    sweep226 d b c = c (graph223 d p2_012 p1_000) b -
      c (graph223 d p2_012 p1_111) (xor b (bit223 (graph223 d p2_00 p1_01))) -
      panel224 (res217 (δ₆ (2 : Fin 3)) d) b c -
      panel224 (res217 (δ₆ (0 : Fin 3)) d) (xor b (bit223 (graph223 d p2_01 p1_00))) c +
      panel224 (res217 (δ₆ (1 : Fin 3)) d) b c := by
  simp only [sweep226,Pi.add_apply,Pi.sub_apply,selectedV7226Low,selectedV7226Mid,
    selectedV7226High,selectedV7226Side0,selectedV7226Side1,selectedV7226Side2]
  abel

theorem selectedV7226Film (z : ℤ) (h : film219 L x z) :
    ∃ d : Data217 2, valid217 x d ∧ prism224 L x z = sweep226 d false := by
  obtain ⟨F,a,b⟩ := h
  let d : Data217 2 := (tile219 L x z,F)
  have k : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  have e (i : Fin 3) : res217 (δ₆ i) d = rim219 L x i := Prod.ext (k i) (b i).symm
  have t : bit223 (graph223 d p2_00 p1_01) = turn223 (corner219 L x 0) := by
    have p := selectedV7223Corner L x 2 0
    rw [← e] at p
    let f : ⦋0⦌ ⟶ ⦋1⦌ := SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin 2))
    have w : res217 f (res217 (δ₆ (2 : Fin 3)) d) = res217 (at219 0) d :=
      scheme217.comp f (δ₆ (2 : Fin 3)) d
    have r : res217 (at219 0) d = corner219 L x 0 := w.symm.trans p
    rw [← r,turn223,selectedV7223Restrict]
    rfl
  have u : graph223 d p2_01 p1_00 = unit223 (rim219 L x 2).1 := by
    have ok : valid217 (face219 x 2) (rim219 L x 2) :=
      L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
    have p := (selectedV7223Ends _ _ ok).1
    change graph223 (rim219 L x 2) p1_01 p1_00 = _ at p
    have w : graph223 (res217 (δ₆ (2 : Fin 3)) d) p1_01 p1_00 =
        graph223 d p2_01 p1_00 := by
      rw [selectedV7223Restrict,
        show (δ₆ (2 : Fin 3)).toOrderHom.comp p1_01 = p2_01 by ext i; fin_cases i <;> rfl]
    rw [← w,e,p]
  obtain ⟨l,r⟩ := selectedV7223Ends x d a
  change graph223 d p2_012 p1_000 = _ at l
  change graph223 d p2_012 p1_111 = _ at r
  refine ⟨d,a,?_⟩
  funext c
  rw [selectedV7226Stokes,l,r,t,u,e,e,e,Bool.false_xor,Bool.false_xor]
  rfl

theorem selectedV7226Necessary (z : ℤ) (h : film219 L x z) :
    prism224 L x z ∈ fillings224 := by
  obtain ⟨d,_,w⟩ := selectedV7226Film L x z h
  rw [w]
  exact selectedV7226Sweep _ _

theorem selectedV7226Anchored (z : ℤ) (h : film219 L x z) (t : ℤ) :
    prism224 L x t - reduced226 (t-z) ∈ fillings224 := by
  have e := selectedV7226Difference L x z (t-z)
  rw [show z+(t-z) = t by omega] at e
  have a := fillings224.add_mem e (selectedV7226Necessary L x z h)
  rwa [show prism224 L x t - prism224 L x z - reduced226 (t-z) + prism224 L x z =
    prism224 L x t - reduced226 (t-z) by abel] at a


theorem selectedV7226Squared (y : Y₇ _⦋3⦌) (b : Bool) :
    cycle226 (boundary224 y b) := by
  intro w
  have c (u : Fin 3 →o Fin 4) (v : Fin 2 →o Fin 3) :
      sub209 (sub209 y u) v = sub209 y (u.comp v) :=
    ConcreteCategory.congr_hom ((Y₇).map_comp (op209 u) (op209 v)).symm y
  rw [selectedV7226Formula]
  simp only [selectedV7226Edges,c,
    show (δ₆ (3 : Fin 4)).toOrderHom.comp (line223 0 1 (by decide)) = line223 0 1 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (3 : Fin 4)).toOrderHom.comp (line223 1 2 (by decide)) = line223 1 2 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (3 : Fin 4)).toOrderHom.comp (line223 0 2 (by decide)) = line223 0 2 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (1 : Fin 4)).toOrderHom.comp (line223 0 1 (by decide)) = line223 0 2 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (1 : Fin 4)).toOrderHom.comp (line223 1 2 (by decide)) = line223 2 3 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (1 : Fin 4)).toOrderHom.comp (line223 0 2 (by decide)) = line223 0 3 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (0 : Fin 4)).toOrderHom.comp (line223 0 1 (by decide)) = line223 1 2 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (0 : Fin 4)).toOrderHom.comp (line223 1 2 (by decide)) = line223 2 3 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (0 : Fin 4)).toOrderHom.comp (line223 0 2 (by decide)) = line223 1 3 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (2 : Fin 4)).toOrderHom.comp (line223 0 1 (by decide)) = line223 0 1 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (2 : Fin 4)).toOrderHom.comp (line223 1 2 (by decide)) = line223 1 3 (by decide) by ext k; fin_cases k <;> rfl,
    show (δ₆ (2 : Fin 4)).toOrderHom.comp (line223 0 2 (by decide)) = line223 0 3 (by decide) by ext k; fin_cases k <;> rfl,selectedV7223Bit]
  have p := (at209 parity212 y).property.2 0 1 2 (by decide) (by decide)
  have assoc (i j k : Bool) : xor (xor i j) k = xor i (xor j k) := by cases i <;> cases j <;> cases k <;> rfl
  rw [p,assoc]
  abel

def cycles226 : AddSubgroup Chain224 where
  carrier := {c | cycle226 c}
  zero_mem' := fun _ => rfl
  add_mem' := by
    intro a b ha hb w
    change a (cob226 w) + b (cob226 w) = 0
    rw [ha w,hb w,add_zero]
  neg_mem' := by
    intro a ha w
    change -a (cob226 w) = 0
    rw [ha w,neg_zero]

theorem selectedV7226Complex : fillings224 ≤ cycles226 := by
  rw [fillings224,AddSubgroup.closure_le]
  rintro _ ⟨y,b,rfl⟩
  exact selectedV7226Squared y b

theorem selectedV7226Representative (t : ℤ) :
    reduced226 t ∈ cycles226 := by
  obtain ⟨P⟩ := selectedV7218Skeleton
  let y := unit223 (selectedV7120Sphere 0)
  have h := selectedV7226Complex (selectedV7226Difference P y 0 t)
  have a := cycles226.sub_mem (selectedV7226Cycle P y (0+t)) (selectedV7226Cycle P y 0)
  have k := cycles226.sub_mem a h
  rwa [sub_sub_cancel] at k

theorem selectedV7226Tail : extend223 ↔ tail221 := by
  constructor
  · intro t n P y
    obtain ⟨q,k,_⟩ := selectedV7223Skeleton (n := n+2) (by omega) P y.val
    obtain ⟨F,a,b⟩ := t _ (by omega) P y q k
    exact ⟨(q,F),a,fun r => Prod.ext (k r).symm (b r).symm⟩
  intro t n hn P y q k
  obtain ⟨m,rfl⟩ : ∃ m, n = m+2 := ⟨n-2,by omega⟩
  obtain ⟨⟨p,F⟩,a,b⟩ := t m P y
  have w : p = q := (selectedV7223Skeleton hn P y.val).unique
    (fun r => congrArg Prod.fst (b r).symm) k
  subst q
  exact ⟨F,a,fun r => congrArg Prod.snd (b r).symm⟩

def comparison226 := ∀ (P : Layer219) (y : (Y₇).nonDegenerate 2),
  ∃ H : M₂ → Chain224, (∀ a b, H (a+b) - (H a + H b) ∈ fillings224) ∧
    transport226 P y.val H

theorem selectedV7226Periods (h : comparison226) : periods223 := by
  intro P y
  obtain ⟨H,a,b⟩ := h P y
  exact selectedV7226Transport P y.val H a b

theorem selectedV7226Faces (h : comparison226) : faces217 scheme217 1 :=
  selectedV7223Faces (selectedV7226Periods h)

theorem selectedV7226Right (h : comparison226) (k : tail221) : right214 decoder215 :=
  selectedV7223Right (selectedV7226Periods h) (selectedV7226Tail.mpr k)

theorem selectedV7226Classification (h : comparison226) (k : tail221)
    {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7223Classification (selectedV7226Periods h) (selectedV7226Tail.mpr k) s

abbrev Patch226 (n : ℕ) := C(S₆ n,Shell220)
abbrev Motion226 := C(I × Shell220,X₀)
variable {n m : ℕ}

def cut226 (p : Patch226 n) (u : J m →o J n) : Patch226 m :=
  p.comp ⟨M₆ u,_root_.stdSimplex.continuous_map u⟩

def low226 : Patch226 2 := cover220.comp ⟨Sum.inl,continuous_inl⟩
def high226 : Patch226 2 := cover220.comp ⟨fun x => Sum.inr (Sum.inl x),by fun_prop⟩
def wall226 (i : Fin 3) (f g : J n →o J 1) : Patch226 n :=
  cover220.comp ⟨fun z => Sum.inr (Sum.inr (i,M₆ f z,M₆ g z)),by
    have a := _root_.stdSimplex.continuous_map (S := ℝ) f
    have b := _root_.stdSimplex.continuous_map (S := ℝ) g
    fun_prop⟩

theorem selectedV7226Cut (i : Fin 3) (f g : J n →o J 1) (u : J m →o J n) :
    cut226 (wall226 i f g) u = wall226 i (f.comp u) (g.comp u) := by
  apply ContinuousMap.ext
  intro z
  change cover220 (.inr (.inr (i,M₆ f (M₆ u z),M₆ g (M₆ u z)))) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

def stem226 (j : Fin 3) : Patch226 1 :=
  cover220.comp ⟨fun z => Sum.inr (Sum.inr ((if j = 0 then 2 else 0),
    (if j = 2 then V₆ 1 else V₆ 0),z)),by fun_prop⟩

theorem selectedV7226Stem (i : Fin 3) (j : Fin 2) :
    wall226 i (OrderHom.const _ j) p1_01 = stem226 ((δ₆ i).toOrderHom j) := by
  apply ContinuousMap.ext
  intro z
  apply Subtype.ext
  change (D₀ i (M₆ (OrderHom.const (Fin 2) j) z), M₆ id z) = _
  rw [selectedV7223Const,_root_.stdSimplex.map_id_apply]
  have e (r : Fin 3) (k : Fin 2) : D₀ r (V₆ k) = V₆ ((δ₆ r).toOrderHom k) :=
    _root_.stdSimplex.map_vertex _ _
  rw [e]
  have k (r : Fin 3) :
      (stem226 r z).val = (V₆ r,z) := by
    fin_cases r
    · exact Prod.ext (e 2 0) rfl
    · exact Prod.ext (e 0 0) rfl
    · exact Prod.ext (e 0 1) rfl
  exact (k _).symm

theorem selectedV7226LowEdge (i : Fin 3) :
    wall226 i p1_01 p1_00 = cut226 low226 (δ₆ i).toOrderHom := by
  apply ContinuousMap.ext
  intro z
  apply Subtype.ext
  change (D₀ i (M₆ id z), M₆ (OrderHom.const (Fin 2) (0 : Fin 2)) z) = _
  rw [_root_.stdSimplex.map_id_apply,selectedV7223Const]
  rfl

theorem selectedV7226HighEdge (i : Fin 3) :
    wall226 i p1_01 p1_11 = cut226 high226 (δ₆ i).toOrderHom := by
  apply ContinuousMap.ext
  intro z
  apply Subtype.ext
  change (D₀ i (M₆ id z), M₆ (OrderHom.const (Fin 2) (1 : Fin 2)) z) = _
  rw [_root_.stdSimplex.map_id_apply,selectedV7223Const]
  rfl

def obs226 (f : C(Shell220,X₀)) (p : Patch226 n) : Y₇ _⦋n⦌ :=
  (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).symm (f.comp p)

theorem selectedV7226Obs (f : C(Shell220,X₀)) (p : Patch226 n) (u : J m →o J n) :
    obs226 f (cut226 p u) = sub209 (obs226 f p) u := rfl

def movie226 (H : Motion226) (p : Patch226 n) (q : D₆ n) : Data217 n :=
  (q,⟨fun z => H (J₈ z.2,p z.1),H.continuous.comp
    ((stdSimplexHomeomorphUnitInterval.continuous.comp continuous_snd).prodMk (p.continuous.comp continuous_fst))⟩)

def vbit226 (H : Motion226) (a : Shell220) :=
  bit223 ((TopCat.toSSetObjEquiv X₀ (op ⦋1⦌)).symm
    ⟨fun t => H (J₈ t,a),H.continuous.comp (stdSimplexHomeomorphUnitInterval.continuous.prodMk continuous_const)⟩)

def start226 (H : Motion226) : C(Shell220,X₀) := ⟨fun a => H (0,a),by fun_prop⟩
def stop226 (H : Motion226) : C(Shell220,X₀) := ⟨fun a => H (1,a),by fun_prop⟩

theorem selectedV7226Start (H : Motion226) (p : Patch226 n) (q : D₆ n) :
    graph223 (movie226 H p q) OrderHom.id (OrderHom.const _ 0) = obs226 (start226 H) p := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro z
  change H (J₈ (M₆ (OrderHom.const (J n) (0 : Fin 2)) z),p (M₆ id z)) = _
  rw [selectedV7223Const,_root_.stdSimplex.map_id_apply,stdSimplexHomeomorphUnitInterval_zero]
  rfl

theorem selectedV7226Stop (H : Motion226) (p : Patch226 n) (q : D₆ n) :
    graph223 (movie226 H p q) OrderHom.id (OrderHom.const _ 1) = obs226 (stop226 H) p := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro z
  change H (J₈ (M₆ (OrderHom.const (J n) (1 : Fin 2)) z),p (M₆ id z)) = _
  rw [selectedV7223Const,_root_.stdSimplex.map_id_apply,stdSimplexHomeomorphUnitInterval_one]
  rfl

theorem selectedV7226Track (H : Motion226) (p : Patch226 n) (q : D₆ n) (j : J n) :
    bit223 (graph223 (movie226 H p q) (OrderHom.const _ j) p1_01) = vbit226 H (p (V₆ j)) := by
  have k (t : S₆ 1) : M₆ (OrderHom.const (Fin 2) j) t = V₆ j := by
    let f : Fin 1 → J n := fun _ => j
    let g : Fin 2 → Fin 1 := fun _ => 0
    change M₆ (f ∘ g) t = _
    rw [← _root_.stdSimplex.map_comp_apply,show M₆ g t = V₆ 0 from Subsingleton.elim _ _,
      _root_.stdSimplex.map_vertex]
  unfold vbit226
  apply congrArg bit223
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋1⦌)).injective
  apply ContinuousMap.ext
  intro z
  change H (J₈ (M₆ id z),p (M₆ (OrderHom.const (Fin 2) j) z)) = _
  rw [k,_root_.stdSimplex.map_id_apply]
  rfl

theorem selectedV7226Propagate (H : Motion226) (p : Patch226 1)
    (e : obs226 (start226 H) p = obs226 (stop226 H) p)
    (a : vbit226 H (p (V₆ 0)) = false) : vbit226 H (p (V₆ 1)) = false := by
  let q := (N₆).map (δ₆ (2 : Fin 3)).op (selectedV7120Sphere 0)
  let d := movie226 H p q
  have r := (selectedV7223East d).symm.trans (selectedV7223West d)
  have t (j : Fin 2) := selectedV7226Track H p q j
  have k : graph223 d p1_01 p1_00 = graph223 d p1_01 p1_11 :=
    (selectedV7226Start H p q).trans (e.trans (selectedV7226Stop H p q).symm)
  have u : bit223 (graph223 d p1_00 p1_01) = false := (t 0).trans a
  have v : bit223 (graph223 d p1_11 p1_01) = vbit226 H (p (V₆ 1)) := t 1
  rw [u,v,k,Bool.false_xor] at r
  revert r
  cases bit223 (graph223 d p1_01 p1_11) <;> cases vbit226 H (p (V₆ 1)) <;> decide

theorem selectedV7226Motion (z t : ℤ) (e : defect221 L x z = defect221 L x t) :
    ∃ H : Motion226, start226 H = boundary220 L x z ∧ stop226 H = boundary220 L x t ∧
      ∀ s, H (s,pole220) = o₀ := by
  have h := (selectedV7221Class L x z (loop221 L x t)).mp e
  rw [selectedV7221Eval] at h
  obtain ⟨H⟩ := h
  let U : C(I × T₈,X₀) := ⟨H,H.continuous⟩
  have wall (t : I) (p : T₈) (h : p ∈ b₉) : U (t,p) = o₀ := by
    have r := H.eq_fst t h
    change U (t,p) = square221 L x z p at r
    rw [square221,ContinuousMap.comp_apply,selectedV7221Pole h,selectedV7220Pole] at r
    exact r
  have k (a b : I × T₈) (h : cylinder221 a = cylinder221 b) : U a = U b := by
    obtain ⟨t,p⟩ := a
    obtain ⟨s,q⟩ := b
    change (t,chart221 p) = (s,chart221 q) at h
    obtain ⟨rfl,w⟩ := Prod.mk.inj h
    rcases selectedV7221Kernel w with rfl|⟨l,r⟩
    · rfl
    exact (wall t p l).trans (wall t q r).symm
  obtain ⟨F,f⟩ := selectedV7220Descend cylinder221 selectedV7221Cylinder U k
  refine ⟨F,?_,?_,?_⟩
  · apply ContinuousMap.ext
    intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    exact (f (0,p)).trans (H.apply_zero p)
  · apply ContinuousMap.ext
    intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    exact (f (1,p)).trans (H.apply_one p)
  intro t
  have h : ((0,0) : T₈) ∈ b₉ := .inl (.inl rfl)
  rw [← selectedV7221Pole h]
  exact (f (t,(0,0))).trans (wall t _ h)


theorem selectedV7226Fixed (H : Motion226) (h : ∀ s, H (s,pole220) = o₀) :
    vbit226 H pole220 = false := by
  let u : Y₇ _⦋2⦌ := (TopCat.toSSetObjEquiv X₀ (op ⦋2⦌)).symm (ContinuousMap.const _ o₀)
  let e : Y₇ _⦋1⦌ := (TopCat.toSSetObjEquiv X₀ (op ⦋1⦌)).symm (ContinuousMap.const _ o₀)
  have a (f : Fin 2 →o Fin 3) : sub209 u f = e := rfl
  have b := selectedV7223Triangle u
  rw [a,a,a] at b
  have k : vbit226 H pole220 = bit223 e := by
    unfold vbit226
    apply congrArg bit223
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋1⦌)).injective
    apply ContinuousMap.ext
    intro s
    exact h (J₈ s)
  rw [k]
  revert b
  cases bit223 e <;> decide

theorem selectedV7226TraceLow (z : ℤ) :
    obs226 (boundary220 L x z) low226 = unit223 (tile219 L x z) := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋2⦌)).injective
  apply ContinuousMap.ext
  intro p
  exact selectedV7220Trace L x z (.inl p)

theorem selectedV7226TraceHigh (z : ℤ) :
    obs226 (boundary220 L x z) high226 = x := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋2⦌)).injective
  apply ContinuousMap.ext
  intro p
  exact selectedV7220Trace L x z (.inr (.inl p))

theorem selectedV7226TraceWall (z : ℤ) (i : Fin 3) (f g : J n →o J 1) :
    obs226 (boundary220 L x z) (wall226 i f g) = graph223 (rim219 L x i) f g := by
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro p
  exact selectedV7220Trace L x z (.inr (.inr (i,M₆ f p,M₆ g p)))

def stripe226 (H : Motion226) (p : Patch226 1) (b : Bool) :=
  panel224 (movie226 H p ((N₆).map (δ₆ (2 : Fin 3)).op (selectedV7120Sphere 0))) b

def run226 (H : Motion226) (p : Patch226 2) (b : Bool) :=
  sweep226 (movie226 H p (selectedV7120Sphere 0)) b

def trail226 (H : Motion226) (p : Patch226 2) (b : Bool) (c : Test226) :=
  stripe226 H (cut226 p (line223 0 1 (by decide))) b c +
  stripe226 H (cut226 p (line223 1 2 (by decide)))
    (xor b (bit223 (obs226 (start226 H) (cut226 p (line223 0 1 (by decide)))))) c -
  stripe226 H (cut226 p (line223 0 2 (by decide))) b c

theorem selectedV7226Run (H : Motion226) (p : Patch226 2) (b : Bool) (c : Test226)
    (h : vbit226 H (p (V₆ 0)) = false) :
    run226 H p b c = c (obs226 (start226 H) p) b - c (obs226 (stop226 H) p) b -
      trail226 H p b c := by
  let d := movie226 H p (selectedV7120Sphere 0)
  have a : graph223 d p2_012 p1_000 = obs226 (start226 H) p := selectedV7226Start _ _ _
  have e : graph223 d p2_012 p1_111 = obs226 (stop226 H) p := selectedV7226Stop _ _ _
  have v : bit223 (graph223 d p2_00 p1_01) = false :=
    (selectedV7226Track H p (selectedV7120Sphere 0) 0).trans h
  have u : graph223 d p2_01 p1_00 = obs226 (start226 H) (cut226 p (line223 0 1 (by decide))) := by
    rw [selectedV7226Obs,← a,selectedV7223Sub,
      show p2_012.comp (line223 0 1 (by decide)) = p2_01 by ext i; fin_cases i <;> rfl,
      show p1_000.comp (line223 0 1 (by decide)) = p1_00 by ext i; fin_cases i <;> rfl]
  have k (i : Fin 3) (j : Bool) : panel224 (res217 (δ₆ i) d) j =
      stripe226 H (cut226 p (δ₆ i).toOrderHom) j := rfl
  change sweep226 d b c = _
  rw [selectedV7226Stokes,a,e,v,Bool.xor_false,u,k,k,k,trail226,
    show line223 (0 : Fin 3) 1 (by decide) = (δ₆ (2 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (1 : Fin 3) 2 (by decide) = (δ₆ (0 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (0 : Fin 3) 2 (by decide) = (δ₆ (1 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl]
  abel

def flank226 (H : Motion226) (i : Fin 3) (b : Bool) :=
  run226 H (wall226 i p1_011 p1_001) b - run226 H (wall226 i p1_001 p1_011) b

theorem selectedV7226Flank (H : Motion226) (z t : ℤ)
    (a : start226 H = boundary220 L x z) (e : stop226 H = boundary220 L x t)
    (i : Fin 3) (b : Bool) (c : Test226)
    (h : vbit226 H (low226 (V₆ ((δ₆ i).toOrderHom 0))) = false) :
    flank226 H i b c =
      -(stripe226 H (cut226 low226 (δ₆ i).toOrderHom) b c +
        stripe226 H (stem226 ((δ₆ i).toOrderHom 1)) (xor b (base223 (rim219 L x i))) c -
        stripe226 H (stem226 ((δ₆ i).toOrderHom 0)) b c -
        stripe226 H (cut226 high226 (δ₆ i).toOrderHom)
          (xor b (turn223 (corner219 L x ((δ₆ i).toOrderHom 0)))) c) := by
  have r (f g : Fin 3 →o Fin 2) (u : f 0 = 0) (v : g 0 = 0) :
      wall226 i f g (V₆ 0) = low226 (V₆ ((δ₆ i).toOrderHom 0)) := by
    apply Subtype.ext
    change (D₀ i (M₆ f (V₆ 0)),M₆ g (V₆ 0)) = _
    rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,u,v]
    exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ i).toOrderHom (0 : Fin 2)) rfl
  rw [flank226,Pi.sub_apply,selectedV7226Run H (wall226 i p1_011 p1_001) b c (by rw [r p1_011 p1_001 rfl rfl]; exact h),
    selectedV7226Run H (wall226 i p1_001 p1_011) b c (by rw [r p1_001 p1_011 rfl rfl]; exact h)]
  simp only [trail226,selectedV7226Cut,
    show p1_001.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_11 by ext j; fin_cases j <;> rfl,a,e,selectedV7226TraceWall]
  have ok : valid217 (face219 x i) (rim219 L x i) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  have l : graph223 (rim219 L x i) p1_01 p1_00 = unit223 (rim219 L x i).1 :=
    (selectedV7223Ends _ _ ok).1
  have m : bit223 (graph223 (rim219 L x i) p1_00 p1_01) =
      turn223 (corner219 L x ((δ₆ i).toOrderHom 0)) := by
    rw [← selectedV7223Corner L x i 0,turn223,selectedV7223Restrict]
    rfl
  have s : wall226 i p1_00 p1_01 = stem226 ((δ₆ i).toOrderHom 0) := selectedV7226Stem i 0
  have w : wall226 i p1_11 p1_01 = stem226 ((δ₆ i).toOrderHom 1) := selectedV7226Stem i 1
  rw [l,m,s,w,selectedV7226LowEdge,selectedV7226HighEdge,base223]
  abel

set_option maxHeartbeats 3200000 in
theorem selectedV7226SweepShell (z t : ℤ) (eq : defect221 L x z = defect221 L x t) :
    prism224 L x z - prism224 L x t ∈ fillings224 := by
  obtain ⟨H,a,e,h⟩ := selectedV7226Motion L x z t eq
  have p : vbit226 H (low226 (V₆ 0)) = false := selectedV7226Fixed H h
  have prop (f g : Fin 2 →o Fin 2) (u : f 0 = 0) (v : g 0 = 0) :
      vbit226 H (low226 (V₆ 0)) = false →
      vbit226 H (wall226 2 f g (V₆ 1)) = false := by
    intro r
    apply selectedV7226Propagate H (wall226 2 f g)
    · rw [a,e,selectedV7226TraceWall,selectedV7226TraceWall]
    have w : wall226 2 f g (V₆ 0) = low226 (V₆ 0) := by
      apply Subtype.ext
      change (D₀ 2 (M₆ f (V₆ 0)),M₆ g (V₆ 0)) = _
      rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,u,v]
      exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (0 : Fin 2)) rfl
    rw [w,r]
  have q := prop p1_01 p1_00 rfl rfl p
  have r := prop p1_00 p1_01 rfl rfl p
  have j : wall226 2 p1_01 p1_00 (V₆ 1) = low226 (V₆ 1) := by
    rw [selectedV7226LowEdge]
    exact congrArg low226 (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (1 : Fin 2))
  have k : wall226 2 p1_00 p1_01 (V₆ 1) = high226 (V₆ 0) := by
    apply Subtype.ext
    change (D₀ 2 (M₆ p1_00 (V₆ 1)),M₆ p1_01 (V₆ 1)) = _
    rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex]
    exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (0 : Fin 2)) rfl
  rw [j] at q
  rw [k] at r
  have mem (y : Patch226 2) (b : Bool) : run226 H y b ∈ fillings224 := selectedV7226Sweep _ _
  have side (i : Fin 3) (b : Bool) : flank226 H i b ∈ fillings224 :=
    fillings224.sub_mem (mem _ _) (mem _ _)
  let b := turn223 (corner219 L x 0)
  let d := base223 (rim219 L x 2)
  have A := fillings224.add_mem (fillings224.sub_mem (fillings224.sub_mem
    (fillings224.sub_mem (mem low226 false) (mem high226 b)) (side 2 false)) (side 0 d)) (side 1 false)
  refine Eq.mpr (congrArg (fun v => v ∈ fillings224) (show prism224 L x z - prism224 L x t =
    run226 H low226 false - run226 H high226 b - flank226 H 2 false - flank226 H 0 d +
      flank226 H 1 false from ?_)) A
  funext c
  simp only [Pi.add_apply,Pi.sub_apply]
  rw [selectedV7226Run _ _ _ _ p,selectedV7226Run _ _ _ _ r,
    selectedV7226Flank L x H z t a e 2 false c p,selectedV7226Flank L x H z t a e 0 d c q,
    selectedV7226Flank L x H z t a e 1 false c p]
  dsimp only [d,b]
  simp only [trail226,a,e,selectedV7226Obs,selectedV7226TraceLow,selectedV7226TraceHigh,
    show line223 (0 : Fin 3) 1 (by decide) = (δ₆ (2 : Fin 3)).toOrderHom by ext i; fin_cases i <;> rfl,
    show line223 (1 : Fin 3) 2 (by decide) = (δ₆ (0 : Fin 3)).toOrderHom by ext i; fin_cases i <;> rfl,
    show line223 (0 : Fin 3) 2 (by decide) = (δ₆ (1 : Fin 3)).toOrderHom by ext i; fin_cases i <;> rfl,
    Bool.false_xor,prism224]
  have fit : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  have f : sub209 (unit223 (tile219 L x z)) (δ₆ (2 : Fin 3)).toOrderHom =
      unit223 (rim219 L x 2).1 := by
    rw [← fit 2,selectedV7223Natural]
    rfl
  have g : xor (base223 (rim219 L x 2)) (base223 (rim219 L x 0)) = base223 (rim219 L x 1) := by
    simp only [selectedV7223Base]
    exact (selectedV7219Parity L x).symm
  rw [show (δ₆ (2 : Fin 3)).toOrderHom 1 = 1 by rfl,
      show (δ₆ (2 : Fin 3)).toOrderHom 0 = 0 by rfl,
      show (δ₆ (0 : Fin 3)).toOrderHom 1 = 2 by rfl,
      show (δ₆ (0 : Fin 3)).toOrderHom 0 = 1 by rfl,
      show (δ₆ (1 : Fin 3)).toOrderHom 1 = 2 by rfl,
      show (δ₆ (1 : Fin 3)).toOrderHom 0 = 0 by rfl]
  rw [g,selectedV7226Corner]
  rw [f,show sub209 x (δ₆ (2 : Fin 3)).toOrderHom = face219 x 2 by rfl]
  unfold base223
  abel


theorem selectedV7226WindInjective : Function.Injective (wind221 L x) := by
  intro z t e
  exact selectedV7224Rigid L x (selectedV7226SweepShell L x z t (selectedV7205Winding.1 e))

theorem selectedV7226NoFold (z : ℤ) : wind221 L x (z+2) ≠ wind221 L x z :=
  fun h => (show z+2 ≠ z by omega) (selectedV7226WindInjective L x h)

theorem selectedV7226Bound
    (bound : ∀ n, -1 ≤ wind221 L x (n+1) - wind221 L x n ∧
      wind221 L x (n+1) - wind221 L x n ≤ 1) : period223 L x :=
  selectedV7225Transfer L x (fun n k _ _ => selectedV7226SweepShell L x (n+k) n) bound

def bounded226 := ∀ n, -1 ≤ wind221 L x (n+1) - wind221 L x n ∧
  wind221 L x (n+1) - wind221 L x n ≤ 1

theorem selectedV7226Criterion : period223 L x ↔ bounded226 L x := by
  refine ⟨fun h n => ?_,selectedV7226Bound L x⟩
  obtain ⟨s,a,b⟩ := selectedV7223Unit L x h
  rw [b n]
  omega

theorem selectedV7226Jump (h : bounded226 L x) :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ n,
      (eval207 (jump221 L x n)).HomotopicRel (eval207 (w₀ s)) b₉ :=
  selectedV7223Jump L x (selectedV7226Bound L x h)

def bounds226 := ∀ (P : Layer219) (y : (Y₇).nonDegenerate 2), bounded226 P y.val

theorem selectedV7226All : periods223 ↔ bounds226 :=
  forall_congr' fun P => forall_congr' fun y => selectedV7226Criterion P y.val

theorem selectedV7226Skeletal (h : bounds226) : faces217 scheme217 1 :=
  selectedV7223Faces (selectedV7226All.mpr h)

theorem selectedV7226Full (h : bounds226) (k : tail221) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  ⟨selectedV7223Right (selectedV7226All.mpr h) (selectedV7226Tail.mpr k),
    fun {_} {_} s => selectedV7223Classification (selectedV7226All.mpr h) (selectedV7226Tail.mpr k) s⟩

#print axioms selectedV7226Edges
#print axioms selectedV7226Panel
#print axioms selectedV7226Ends
#print axioms selectedV7226Rim
#print axioms selectedV7226Corner
#print axioms selectedV7226Cycle
#print axioms selectedV7226Boundary
#print axioms selectedV7226Thin
#print axioms selectedV7226Sum
#print axioms selectedV7226Difference
#print axioms selectedV7226Evaluate
#print axioms selectedV7226Inject
#print axioms selectedV7226Add
#print axioms selectedV7226Faithful
#print axioms selectedV7226Transport
#print axioms selectedV7226Constant
#print axioms selectedV7226Sweep
#print axioms selectedV7226Formula
#print axioms selectedV7226Low
#print axioms selectedV7226Mid
#print axioms selectedV7226High
#print axioms selectedV7226Side0
#print axioms selectedV7226Side1
#print axioms selectedV7226Side2
#print axioms selectedV7226Stokes
#print axioms selectedV7226Film
#print axioms selectedV7226Necessary
#print axioms selectedV7226Anchored
#print axioms selectedV7226Squared
#print axioms selectedV7226Complex
#print axioms selectedV7226Representative
#print axioms selectedV7226Tail
#print axioms selectedV7226Periods
#print axioms selectedV7226Faces
#print axioms selectedV7226Right
#print axioms selectedV7226Classification
#print axioms selectedV7226Cut
#print axioms selectedV7226Stem
#print axioms selectedV7226LowEdge
#print axioms selectedV7226HighEdge
#print axioms selectedV7226Obs
#print axioms selectedV7226Start
#print axioms selectedV7226Stop
#print axioms selectedV7226Track
#print axioms selectedV7226Propagate
#print axioms selectedV7226Motion
#print axioms selectedV7226Fixed
#print axioms selectedV7226TraceLow
#print axioms selectedV7226TraceHigh
#print axioms selectedV7226TraceWall
#print axioms selectedV7226Run
#print axioms selectedV7226Flank
#print axioms selectedV7226SweepShell
#print axioms selectedV7226WindInjective
#print axioms selectedV7226NoFold
#print axioms selectedV7226Bound
#print axioms selectedV7226Criterion
#print axioms selectedV7226Jump
#print axioms selectedV7226All
#print axioms selectedV7226Skeletal
#print axioms selectedV7226Full
end
end KUOS.Architecture.QiC60KanV7226
