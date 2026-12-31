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
end
end KUOS.Architecture.QiC60KanV7226
