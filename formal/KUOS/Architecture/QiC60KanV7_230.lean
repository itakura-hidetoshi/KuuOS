import KUOS.Architecture.QiC60KanV7_229

/-! Degree two in the lifted singular chain model.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7229
open KUOS.Architecture.QiC60KanV7228
open KUOS.Architecture.QiC60KanV7227
open KUOS.Architecture.QiC60KanV7226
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
set_option maxHeartbeats 2400000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "Y₇" => sing211 N₆
local notation "o₀" => selectedV7128Base

local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "δ₆" => SimplexCategory.δ
local notation "par₆" => selectedV7120Parity
local notation "vec₆" => selectedV7120Vector
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "d₈" => selectedV7138Winding

/- Remove only the known spherical summand, not the kernel to be computed. -/
def rem230 : Chain224 →+ Ambient227 := cl227 - section227.comp evaluate224

def cell230 (y : Y₇ _⦋2⦌) (b : Bool) : Chain224 := fun w => w y b
def tile230 (q : D₆ 2) (b : Bool) := rem230 (cell230 (unit223 q) b)

theorem selectedV7230Kill {c : Chain224} (e : c ∈ fillings224) : rem230 c = 0 := by
  have a : cl227 c = cl227 0 := (selectedV7227Eq _ _).mpr (by rwa [sub_zero])
  change cl227 c - section227 (evaluate224 c) = 0
  rw [a,map_zero,show evaluate224 c = 0 from selectedV7224Closed e,map_zero,sub_zero]

theorem selectedV7230Sphere (z : ℤ) : rem230 (sphere226 z) = rem230 (sphere226 0) := by
  rw [← sub_eq_zero,← map_sub]
  change cl227 (reduced226 z) - section227 (evaluate224 (reduced226 z)) = 0
  rw [selectedV7226Evaluate]
  exact sub_self _

theorem selectedV7230Thin (e : D₆ 1) :
    rem230 (atom226 (thin222 e)) = rem230 (sphere226 0) := by
  have h := selectedV7230Kill (selectedV7226Thin e)
  rw [map_sub] at h
  exact (sub_eq_zero.mp h).symm

theorem selectedV7230Balance (q : D₆ 3) (h : q.val.1 0 1 = 0) :
    rem230 (atom226 (face222 q 3)) + rem230 (atom226 (face222 q 1)) =
    rem230 (atom226 (face222 q 0)) + rem230 (atom226 (face222 q 2)) := by
  have u := selectedV7230Kill (selectedV7226Boundary q h)
  rwa [map_sub,map_add,map_add,sub_eq_zero] at u

theorem selectedV7230Strip (q : D₆ 2) (e : D₆ 1) (z : ℤ)
    (a : q.val.1 0 1 = 0) (b : q.val.1 1 2 = edgeInt219 e)
    (c : q.val.1 0 2 = edgeInt219 e) (d : val219 q = vec₆ z) :
    rem230 (atom226 q) = rem230 (sphere226 0) := by
  have thin (g : ℤ) : SelectedV7120Triangle 0 g g 0 := by
    unfold SelectedV7120Triangle
    rw [zero_add,map_zero,add_zero]
  obtain ⟨r,k,l,m,n,o,p,u,v,w,y⟩ := selectedV7221Tetra 0 (edgeInt219 e) (edgeInt219 e)
    (vec₆ (-z)) (vec₆ z) 0 0 (selectedV7221Strip _ _) (selectedV7221Strip _ _)
    (thin _) (thin _) (by rw [show vec₆ (-z) = -vec₆ z by rfl,neg_add_cancel,add_zero])
  have h := selectedV7230Balance r k
  have i : face222 r 3 = selectedV7120Sphere (-z) := selectedV7222Ext k n l u
  have j : face222 r 1 = q := selectedV7222Ext (l.trans a.symm) (p.trans b.symm)
    (m.trans c.symm) (v.trans d.symm)
  rw [i,j,selectedV7222Thin (face222 r 0) e n p o w,selectedV7222Thin (face222 r 2) e k o m y,
    selectedV7230Thin] at h
  change rem230 (sphere226 (-z)) + rem230 (atom226 q) = rem230 (sphere226 0) + rem230 (sphere226 0) at h
  rw [selectedV7230Sphere] at h
  exact add_left_cancel h

theorem selectedV7230Same (q r : D₆ 2)
    (a : q.val.1 0 1 = r.val.1 0 1) (b : q.val.1 1 2 = r.val.1 1 2)
    (c : q.val.1 0 2 = r.val.1 0 2) : tile230 q false = tile230 r false := by
  have thin (g : ℤ) : SelectedV7120Triangle 0 g g 0 := by
    unfold SelectedV7120Triangle
    rw [zero_add,map_zero,add_zero]
  have law (t : D₆ 2) : SelectedV7120Triangle (t.val.1 0 1) (t.val.1 1 2) (t.val.1 0 2)
      (val219 t) := t.property.2.2.1 0 1 2 (by decide) (by decide)
  have l := law q
  rw [a,b,c] at l
  have e : selectedV7120D (val219 r - val219 q) = 0 := by
    have t := law r
    unfold SelectedV7120Triangle at l t
    rw [map_sub]
    omega
  let z := coord219 r - coord219 q
  have k : val219 r - val219 q = vec₆ z := (selectedV7120Kernel _).mp e
  obtain ⟨s,i,j,m,n,o,p,u,v,w,y⟩ := selectedV7221Tetra _ _ _ (vec₆ z) (val219 q)
    (val219 r) 0 (selectedV7221Strip _ _) l (law r) (thin _) (by rw [← k,sub_add_cancel,add_zero])
  have h := selectedV7230Balance s i
  have g : face222 s 1 = q := selectedV7222Ext (j.trans a.symm) (p.trans b.symm) (m.trans c.symm) v
  have f : face222 s 0 = r := selectedV7222Ext n p o w
  let e₁ : D₆ 1 := (N₆).map (δ₆ (2 : Fin 3)).op r
  let e₂ : D₆ 1 := (N₆).map (δ₆ (1 : Fin 3)).op r
  rw [g,f,selectedV7230Strip (face222 s 3) e₁ z i n j u,selectedV7222Thin (face222 s 2) e₂ i o m y,
    selectedV7230Thin,add_comm] at h
  exact add_right_cancel h

def tag230 (b : Bool) : ℤ := if b then 1 else 0
theorem selectedV7230Tag (b : Bool) : par₆ (tag230 b) = b := by cases b <;> decide

theorem selectedV7230Cap (b : Bool) (g : ℤ) :
    ∃ q : D₆ 2, q.val.1 0 1 = tag230 b ∧ q.val.1 1 2 = g ∧
      q.val.1 0 2 = tag230 (xor b (par₆ g)) :=
  (selectedV7124Triangle _ _ _).mpr (by rw [selectedV7230Tag,selectedV7230Tag])

def cap230 (b : Bool) (g : ℤ) := (selectedV7230Cap b g).choose
def edge230 (b : Bool) (g : ℤ) := tile230 (cap230 b g) false

theorem selectedV7230Cone (q : D₆ 2) (b : Bool) :
    tile230 q b = edge230 b (q.val.1 0 1) +
      edge230 (xor b (par₆ (q.val.1 0 1))) (q.val.1 1 2) - edge230 b (q.val.1 0 2) := by
  let g := q.val.1 0 1
  let h := q.val.1 1 2
  let i := q.val.1 0 2
  let t := xor b (par₆ g)
  have e : par₆ i = xor (par₆ g) (par₆ h) :=
    (selectedV7124Triangle g h i).mp ⟨q,rfl,rfl,rfl⟩
  have z : xor t (par₆ h) = xor b (par₆ i) := by rw [e]; exact Bool.xor_assoc _ _ _
  have law (u : Bool) (j : ℤ) : SelectedV7120Triangle (tag230 u) j
      (tag230 (xor u (par₆ j))) (val219 (cap230 u j)) := by
    obtain ⟨a,c,d⟩ := (selectedV7230Cap u j).choose_spec
    have r := (cap230 u j).property.2.2.1 0 1 2 (by decide) (by decide)
    unfold cap230 at r
    rw [a,c,d] at r
    exact r
  let E : Fin 4 → Fin 4 → ℤ := fun j k => if k = 1 then tag230 b else if k = 2 then
    (if j = 0 then tag230 t else g) else if j = 2 then h else if j = 1 then i else tag230 (xor b (par₆ i))
  let F : Fin 4 → Fin 4 → Fin 4 → ℤ × ℤ := fun j k _ =>
    if j = 1 then val219 q else if k = 1 then val219 (cap230 b i) else val219 (cap230 t h)
  have tr (j k l : Fin 4) (a : j < k) (c : k < l)
      (vis : SelectedV7123Visible (n := 3) 3 j k l l) :
      SelectedV7120Triangle (E j k) (E k l) (E j l) (F j k l) := by
    have p : ∀ j k l : Fin 4, j < k → k < l →
        (j = 0 ∧ k = 1 ∧ l = 2) ∨ (j = 0 ∧ k = 1 ∧ l = 3) ∨
        (j = 0 ∧ k = 2 ∧ l = 3) ∨ (j = 1 ∧ k = 2 ∧ l = 3) := by decide
    rcases p j k l a c with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
    · exact absurd vis (by unfold SelectedV7123Visible; decide)
    · exact law b i
    · have w := law t h
      rw [z] at w
      exact w
    exact q.property.2.2.1 0 1 2 (by decide) (by decide)
  obtain ⟨u,v,ug,va,hu,hv⟩ := selectedV7123Three 3 E F tr
  obtain ⟨r,a,c⟩ := selectedV7123Normalize (n := 3) u v hu hv
  have vis : ∀ j k : Fin 4, j < k → SelectedV7123Visible (n := 3) 3 j k k k := by
    unfold SelectedV7123Visible
    decide
  have ed (j k : Fin 4) (p : j < k) := (a j k p).trans (ug j k p (vis j k p))
  have fa (j k l : Fin 4) (p : j < k) (s : k < l)
      (w : SelectedV7123Visible (n := 3) 3 j k l l) :=
    (c j k l p s).trans (va j k l p s w)
  have w : tile230 (face222 r 3) false = edge230 b g := by
    obtain ⟨m,n,o⟩ := (selectedV7230Cap b g).choose_spec
    exact selectedV7230Same _ _ ((ed 0 1 (by decide)).trans m.symm)
      ((ed 1 2 (by decide)).trans n.symm) ((ed 0 2 (by decide)).trans o.symm)
  have x : face222 r 0 = q := selectedV7222Ext (ed 1 2 (by decide)) (ed 2 3 (by decide))
    (ed 1 3 (by decide)) (fa 1 2 3 (by decide) (by decide) (by unfold SelectedV7123Visible; decide))
  have y : face222 r 1 = cap230 t h := by
    obtain ⟨m,n,o⟩ := (selectedV7230Cap t h).choose_spec
    have oz := o.trans (congrArg tag230 z)
    exact selectedV7222Ext ((ed 0 2 (by decide)).trans m.symm) ((ed 2 3 (by decide)).trans n.symm)
      ((ed 0 3 (by decide)).trans oz.symm) (fa 0 2 3 (by decide) (by decide) (by unfold SelectedV7123Visible; decide))
  have d : face222 r 2 = cap230 b i := by
    obtain ⟨m,n,o⟩ := (selectedV7230Cap b i).choose_spec
    exact selectedV7222Ext ((ed 0 1 (by decide)).trans m.symm) ((ed 1 3 (by decide)).trans n.symm)
      ((ed 0 3 (by decide)).trans o.symm) (fa 0 1 3 (by decide) (by decide) (by unfold SelectedV7123Visible; decide))
  have k : (at209 parity212 (unit223 r)).val 0 1 = b := by
    rw [selectedV7223Parity]
    change par₆ (r.val.1 0 1) = b
    rw [ed 0 1 (by decide)]
    exact selectedV7230Tag b
  have l (j : Fin 4) : sub209 (unit223 r) (δ₆ j).toOrderHom = unit223 (face222 r j) := by
    rw [face222,selectedV7223Natural]
    rfl
  have m : cell230 (unit223 (face222 r 3)) false + cell230 (unit223 (face222 r 1)) false -
      (cell230 (unit223 (face222 r 0)) b + cell230 (unit223 (face222 r 2)) false) ∈ fillings224 := by
    apply AddSubgroup.subset_closure
    refine ⟨unit223 r,false,?_⟩
    funext p
    rw [boundary224,l,l,l,l,k,Bool.false_xor]
    rfl
  have r₀ := selectedV7230Kill m
  rw [map_sub,map_add,map_add,sub_eq_zero,x,y,d] at r₀
  change tile230 (face222 r 3) false + edge230 t h = tile230 q b + edge230 b i at r₀
  rw [w] at r₀
  exact (eq_sub_iff_add_eq.mpr r₀.symm)


theorem selectedV7230Plan : Nonempty Plan217 := by
  apply selectedV7217Global
  intro n
  cases n with
  | zero => exact selectedV7217Zero
  | succ k => exact selectedV7217Faces scheme217 (selectedV7229Faces k)

section Reduction
variable (P : Plan217)

def row230 : Layer219 where
  val x _ := P.val x
  ok x _ := P.ok x
  nat f x _ := P.nat f x

def rim230 (y : Y₇ _⦋1⦌) : Data217 1 := P.val y
def offset230 (y : Y₇ _⦋1⦌) (b : Bool) :=
  xor b (turn223 (res217 (δ₆ (1 : Fin 2)) (rim230 P y)))

def patch230 (d : Data217 1) (b : Bool) : Chain224 :=
  atom226 (cap230 b (edgeInt219 d.1)) - panel224 d b

def strip230 (y : Y₇ _⦋1⦌) (b : Bool) := patch230 (rim230 P y) (offset230 P y b)

def operator230 : Chain224 →+ Chain224 where
  toFun c w := c (cob226 (fun y b => strip230 P y b w))
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7230Offset (x : Y₇ _⦋2⦌) (b : Bool) :
    let L := row230 P
    let a := xor b (turn223 (corner219 L x 0))
    strip230 P (face219 x 2) b = patch230 (rim219 L x 2) a ∧
    strip230 P (face219 x 0) (xor b (bit223 (face219 x 2))) =
      patch230 (rim219 L x 0) (xor a (base223 (rim219 L x 2))) ∧
    strip230 P (face219 x 1) b = patch230 (rim219 L x 1) a := by
  intro L a
  have t (i : Fin 3) (s : Bool) : strip230 P (face219 x i) s =
      patch230 (rim219 L x i) (xor s (turn223 (corner219 L x ((δ₆ i).toOrderHom 0)))) := by
    change patch230 (rim219 L x i) (xor s (turn223 (res217 (δ₆ (1 : Fin 2)) (rim219 L x i)))) = _
    exact congrArg (fun u => patch230 (rim219 L x i) (xor s (turn223 u))) (selectedV7226Ends L x i 1)
  simp only [t]
  refine ⟨rfl,?_,rfl⟩
  have h := selectedV7226Corner L x
  have bit (i j k l m : Bool) (e : xor j k = xor l m) :
      xor (xor i m) k = xor (xor i l) j := by
    cases i <;> cases j <;> cases k <;> cases l <;> cases m <;> revert e <;> decide
  exact congrArg (patch230 (rim219 L x 0)) (bit b _ _ _ _ h)

theorem selectedV7230Sweep (x : Y₇ _⦋2⦌) (a : Bool) :
    let L := row230 P
    let d : Data217 2 := P.val x
    tile230 d.1 a - rem230 (cell230 x (xor a (turn223 (corner219 L x 0)))) -
      rem230 (panel224 (rim219 L x 2) a) -
      rem230 (panel224 (rim219 L x 0) (xor a (base223 (rim219 L x 2)))) +
      rem230 (panel224 (rim219 L x 1) a) = 0 := by
  intro L d
  have e (i : Fin 3) : res217 (δ₆ i) d = rim219 L x i := (P.nat (δ₆ i) x).symm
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
    have p := (selectedV7223Ends _ (rim219 L x 2) (P.ok (face219 x 2))).1
    change graph223 (rim219 L x 2) p1_01 p1_00 = _ at p
    have w : graph223 (res217 (δ₆ (2 : Fin 3)) d) p1_01 p1_00 =
        graph223 d p2_01 p1_00 := by
      rw [selectedV7223Restrict,
        show (δ₆ (2 : Fin 3)).toOrderHom.comp p1_01 = p2_01 by ext i; fin_cases i <;> rfl]
    rw [← w,e,p]
  obtain ⟨l,r⟩ := selectedV7223Ends x d (P.ok x)
  change graph223 d p2_012 p1_000 = _ at l
  change graph223 d p2_012 p1_111 = _ at r
  unfold tile230
  rw [← map_sub,← map_sub,← map_sub,← map_add]
  apply selectedV7230Kill
  have eq : sweep226 d a = cell230 (unit223 d.1) a -
      cell230 x (xor a (turn223 (corner219 L x 0))) - panel224 (rim219 L x 2) a -
      panel224 (rim219 L x 0) (xor a (base223 (rim219 L x 2))) + panel224 (rim219 L x 1) a := by
    funext w
    rw [selectedV7226Stokes,l,r,t,u,e,e,e]
    rfl
  rw [← eq]
  exact selectedV7226Sweep d a

theorem selectedV7230Atom (x : Y₇ _⦋2⦌) (b : Bool) :
    rem230 (cell230 x b) = rem230 (operator230 P (cell230 x b)) := by
  let L := row230 P
  let d : Data217 2 := P.val x
  let a := xor b (turn223 (corner219 L x 0))
  have h := selectedV7230Sweep P x a
  have z : xor a (turn223 (corner219 L x 0)) = b := by
    unfold a
    cases b <;> cases turn223 (corner219 L x 0) <;> rfl
  have fit : fits219 L x d.1 := fun i => congrArg Prod.fst (P.nat (δ₆ i) x).symm
  obtain ⟨i,j,k⟩ := (selectedV7219Faces L x d.1).mp fit
  have e : base223 (rim219 L x 2) = par₆ (rimInt219 L x 2) := selectedV7223Base _
  have op : operator230 P (cell230 x b) =
      strip230 P (face219 x 2) b + strip230 P (face219 x 0) (xor b (bit223 (face219 x 2))) -
      strip230 P (face219 x 1) b := rfl
  obtain ⟨u,v,w⟩ := selectedV7230Offset P x b
  rw [op,u,v,w]
  change tile230 d.1 a - rem230 (cell230 x (xor a (turn223 (corner219 L x 0)))) -
      rem230 (panel224 (rim219 L x 2) a) -
      rem230 (panel224 (rim219 L x 0) (xor a (base223 (rim219 L x 2)))) +
      rem230 (panel224 (rim219 L x 1) a) = 0 at h
  rw [z,selectedV7230Cone,i,j,k,← e] at h
  unfold patch230
  simp only [map_sub,map_add]
  change _ = edge230 a (rimInt219 L x 2) - rem230 (panel224 (rim219 L x 2) a) +
    (edge230 (xor a (base223 (rim219 L x 2))) (rimInt219 L x 0) -
      rem230 (panel224 (rim219 L x 0) (xor a (base223 (rim219 L x 2))))) -
    (edge230 a (rimInt219 L x 1) - rem230 (panel224 (rim219 L x 1) a))
  apply sub_eq_zero.mp
  rw [← neg_eq_zero,← h]
  abel

theorem selectedV7230Finite : finite227 ≤ (rem230 - rem230.comp (operator230 P)).ker := by
  rw [finite227,AddSubgroup.closure_le]
  rintro _ ⟨x,b,rfl⟩
  exact sub_eq_zero.mpr (selectedV7230Atom P x b)

end Reduction

theorem selectedV7230Reduce (c : Chain224) (f : c ∈ finite227) (h : c ∈ cycles226) :
    cl227 c = section227 (evaluate224 c) := by
  obtain ⟨P⟩ := selectedV7230Plan
  have e : operator230 P c = 0 := by
    funext w
    exact h (fun y b => strip230 P y b w)
  have k : rem230 c - rem230 (operator230 P c) = 0 := selectedV7230Finite P f
  rw [e,map_zero,sub_zero] at k
  exact sub_eq_zero.mp k

theorem selectedV7230Exact (c : Chain224) (f : c ∈ finite227) (h : c ∈ cycles226) :
    evaluate224 c = 0 ↔ c ∈ fillings224 := by
  constructor
  · intro t
    have e := selectedV7230Reduce c f h
    rw [t,map_zero] at e
    simpa only [sub_zero] using (selectedV7227Eq c 0).mp (e.trans (map_zero cl227).symm)
  exact fun e => selectedV7224Closed e

theorem selectedV7230Recover (x : homology227) : section227 (pair227 x.val) = x.val := by
  obtain ⟨x,c,f,rfl⟩ := x
  exact (selectedV7230Reduce c f.1 f.2).symm

def degree230 : homology227 ≃+ ℤ where
  toFun x := pair227 x.val
  invFun z := ⟨section227 z,selectedV7227Reduced z⟩
  left_inv x := Subtype.ext (selectedV7230Recover x)
  right_inv := selectedV7227Split
  map_add' x y := map_add pair227 x.val y.val


/- This map is the reduced fundamental chain of the lifted sphere.
   The degree calculation follows from adjacent actual prism classes. -/
def fundamental230 : M₂ →+ Ambient227 := shellMap227 rep227 selectedV7227SplitMaps

theorem selectedV7230Jump (L : Layer219) (x : Y₇ _⦋2⦌) (z : ℤ) :
    fundamental230 (delta227 L x z) = section227 1 := by
  rw [delta227,map_sub,← selectedV7227Shell L x z]
  change reducedSurface227 rep227 _ - reducedSurface227 rep227 _ = _
  unfold reducedSurface227 shell227
  rw [selectedV7227Match L x rep227 (selectedV7227Matches L x),
      selectedV7227Match L x rep227 (selectedV7227Matches L x)]
  abel

theorem selectedV7230Generator :
    ∃ u : M₂, fundamental230 u = section227 1 ∧ ∀ v : M₂, ∃ k : ℤ, v = k • u := by
  obtain ⟨L⟩ := selectedV7218Skeleton
  let x := unit223 (selectedV7120Sphere 0)
  obtain ⟨s,e,h⟩ := selectedV7227Step L x
  let u := delta227 L x 0
  have a : d₈ u = s := by
    unfold u delta227
    rw [map_sub]
    change wind221 L x (0+1) - wind221 L x 0 = s
    rw [h]
    abel
  refine ⟨u,selectedV7230Jump L x 0,fun v => ⟨d₈ v * s,?_⟩⟩
  apply selectedV7205Winding.1
  rw [map_zsmul,a,zsmul_eq_mul,Int.cast_id]
  rcases e with rfl|rfl <;> ring

theorem selectedV7230Image (u : M₂) : fundamental230 u ∈ homology227 := by
  obtain ⟨v,h,q⟩ := selectedV7230Generator
  obtain ⟨k,rfl⟩ := q u
  rw [map_zsmul,h]
  exact homology227.zsmul_mem (selectedV7227Reduced 1) k

def hur230 : M₂ →+ homology227 :=
  fundamental230.codRestrict homology227 selectedV7230Image

theorem selectedV7230Degree (v : M₂) (h : fundamental230 v = section227 1) (k : ℤ) :
    degree230 (hur230 (k • v)) = k := by
  change pair227 (fundamental230 (k • v)) = k
  rw [map_zsmul,h,map_zsmul,selectedV7227Split,zsmul_eq_mul,Int.cast_id,mul_one]

theorem selectedV7230Bijective : Function.Bijective hur230 := by
  obtain ⟨v,h,q⟩ := selectedV7230Generator
  constructor
  · intro a b e
    obtain ⟨i,rfl⟩ := q a
    obtain ⟨j,rfl⟩ := q b
    have w := congrArg degree230 e
    rw [selectedV7230Degree v h,selectedV7230Degree v h] at w
    rw [w]
  intro y
  exact ⟨degree230 y • v,degree230.injective (selectedV7230Degree v h _)⟩

def sphereIso230 : M₂ ≃+ homology227 := AddEquiv.ofBijective hur230 selectedV7230Bijective


/- Identify lifted singular simplices with singular simplices of the
   actual double cover of the target, in every degree. -/
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
abbrev Cover230 := {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
def down230 : C(Cover230,X₀) :=
  ⟨selectedV7131Proj selectedV7131Real selectedV7129Proj,selectedV7131Cover.continuous⟩

variable {m n : ℕ}

def assemble230 {T : Type} [TopologicalSpace T] (g : C(T,X₀)) (v : C(T,Up209))
    (h : ∀ x, upProj209 (v x) = proj209 (g x)) : C(T,Cover230) :=
  ⟨fun x => ⟨(g x,(v x).val.2),by
    refine (v x).property.trans ?_
    change mat209 (upProj209 (v x)) = _
    rw [h]
    exact selectedV7209Over (g x)⟩,
   Continuous.subtype_mk (g.continuous.prodMk (continuous_snd.comp
     (continuous_subtype_val.comp v.continuous))) _⟩

def simplex230 (y : Y₇ _⦋n⦌) (b : Bool) : C(S₆ n,Cover230) :=
  assemble230 (geo213 y) (lift227 y b) (selectedV7227Lift y b).1

theorem selectedV7230Over {T : Type} [TopologicalSpace T] (g : C(T,X₀)) (v : C(T,Up209))
    (h : ∀ x, upProj209 (v x) = proj209 (g x)) :
    over209.comp (assemble230 g v h) = v := by
  apply ContinuousMap.ext
  intro x
  exact Subtype.ext (Prod.ext (h x).symm rfl)

def code230 (g : C(S₆ n,Cover230)) : Y₇ _⦋n⦌ × Bool :=
  (project227 down230 g,mark212 (over209.comp g) 0)

theorem selectedV7230Encode (y : Y₇ _⦋n⦌) (b : Bool) :
    code230 (simplex230 y b) = (y,b) := by
  apply Prod.ext
  · exact (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).symm_apply_apply y
  change mark212 (over209.comp (assemble230 (geo213 y) (lift227 y b) (selectedV7227Lift y b).1)) 0 = b
  rw [selectedV7230Over]
  exact (selectedV7227Lift y b).2

theorem selectedV7230Decode (g : C(S₆ n,Cover230)) :
    simplex230 (code230 g).1 (code230 g).2 = g := by
  have e : geo213 (code230 g).1 = down230.comp g :=
    (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).apply_symm_apply _
  have l : sheet223 (code230 g).1 (code230 g).2 (over209.comp g) := by
    refine ⟨?_,rfl⟩
    intro x
    rw [e]
    rfl
  have a := (selectedV7223Lift _ _).unique (selectedV7227Lift _ _) l
  apply ContinuousMap.ext
  intro x
  exact Subtype.ext (Prod.ext (DFunLike.congr_fun e x)
    (congrArg (fun v : Up209 => v.val.2) (DFunLike.congr_fun a x)))

def singular230 (k : ℕ) : (Y₇ _⦋k⦌ × Bool) ≃ C(S₆ k,Cover230) where
  toFun p := simplex230 p.1 p.2
  invFun := code230
  left_inv p := selectedV7230Encode p.1 p.2
  right_inv := selectedV7230Decode

theorem selectedV7230Natural (y : Y₇ _⦋n⦌) (b : Bool) (f : J m →o J n) :
    (simplex230 y b).comp (cut227 f) =
      simplex230 (sub209 y f) (xor b ((at209 parity212 y).val 0 (f 0))) := by
  have e := selectedV7227Restrict y b f
  apply ContinuousMap.ext
  intro x
  exact Subtype.ext (Prod.ext rfl
    (congrArg (fun v : Up209 => v.val.2) (DFunLike.congr_fun e x)))

theorem selectedV7230Base :
    ∃ p : Cover230, down230 p = o₀ ∧ orient212 (over209 p) = false := by
  let g := ContinuousMap.const Shell220 o₀
  obtain ⟨v,h,k⟩ := selectedV7227Global g
  refine ⟨assemble230 g v h pole220,rfl,?_⟩
  exact (congrArg orient212 (DFunLike.congr_fun (selectedV7230Over g v h) pole220)).trans k

def base230 := selectedV7230Base.choose
theorem selectedV7230Point : down230 base230 = o₀ := selectedV7230Base.choose_spec.1
theorem selectedV7230Orient : orient212 (over209 base230) = false := selectedV7230Base.choose_spec.2
local notation "U₂" => Additive (HomotopyGroup.Pi 2 Cover230 base230)

theorem selectedV7230Null : SelectedV7131Null selectedV7131Origin.val := selectedV7134PiOne.2

def loop230 (p : GenLoop (Fin 2) Cover230 base230) : GenLoop (Fin 2) X₀ o₀ :=
  ⟨down230.comp p.val,fun x hx => (congrArg down230 (p.property x hx)).trans selectedV7230Point⟩

theorem selectedV7230Reflect (p q : GenLoop (Fin 2) Cover230 base230) :
    GenLoop.Homotopic p q ↔ GenLoop.Homotopic (loop230 p) (loop230 q) := by
  let x : Fin 2 → I := fun _ => 0
  have a : x ∈ Cube.boundary (Fin 2) := ⟨0,.inl rfl⟩
  exact selectedV7131Cover.homotopicRel_iff_comp (f₀ := p.val) (f₁ := q.val)
    (S := Cube.boundary (Fin 2)) ⟨x,a,(p.property x a).trans (q.property x a).symm⟩

def project230 : HomotopyGroup.Pi 2 Cover230 base230 → HomotopyGroup.Pi 2 X₀ o₀ :=
  Quotient.map loop230 (fun p q => (selectedV7230Reflect p q).mp)

theorem selectedV7230Bij : Function.Bijective project230 := by
  constructor
  · intro x y
    induction x using Quotient.inductionOn with
    | _ p =>
      induction y using Quotient.inductionOn with
      | _ q =>
        intro h
        exact Quotient.sound ((selectedV7230Reflect p q).mpr
          (Quotient.exact (s := GenLoop.Homotopic.setoid (Fin 2) o₀) h))
  intro x
  induction x using Quotient.inductionOn with
  | _ p =>
    obtain ⟨V,l,w⟩ := selectedV7206Lift selectedV7131Cover base230 (fun _ => True)
      (0 : Fin 2) 1 trivial trivial (by decide) p.val
      (fun x ⟨i,_,h⟩ => (p.property x ⟨i,h⟩).trans (show down230 base230 = o₀ from selectedV7230Point).symm)
    let q : GenLoop (Fin 2) Cover230 base230 := ⟨V,fun x ⟨i,h⟩ => w x ⟨i,trivial,h⟩⟩
    have e : loop230 q = p := Subtype.ext (ContinuousMap.ext l)
    exact ⟨Quotient.mk (GenLoop.Homotopic.setoid (Fin 2) base230) q,
      congrArg (Quotient.mk (GenLoop.Homotopic.setoid (Fin 2) o₀)) e⟩

theorem selectedV7230Mul (x y : HomotopyGroup.Pi 2 Cover230 base230) :
    project230 (x*y) = project230 x * project230 y := by
  induction x using Quotient.inductionOn with
  | _ p =>
    induction y using Quotient.inductionOn with
    | _ q =>
      have e : loop230 (GenLoop.transAt 0 q p) =
          GenLoop.transAt 0 (loop230 q) (loop230 p) := by
        apply Subtype.ext
        apply ContinuousMap.ext
        intro x
        change down230 (GenLoop.transAt 0 q p x) = GenLoop.transAt 0 (loop230 q) (loop230 p) x
        simp only [GenLoop.transAt,GenLoop.coe_copy]
        split <;> rfl
      exact (congrArg project230 (HomotopyGroup.mul_spec (i := (0 : Fin 2)) (p := p) (q := q))).trans
        ((congrArg (Quotient.mk (GenLoop.Homotopic.setoid (Fin 2) o₀)) e).trans
          (HomotopyGroup.mul_spec (i := (0 : Fin 2)) (p := loop230 p) (q := loop230 q)).symm)

def liftIso230 : U₂ ≃+ M₂ where
  toFun u := Additive.ofMul (project230 u.toMul)
  invFun v := Additive.ofMul (Function.invFun project230 v.toMul)
  left_inv u := congrArg Additive.ofMul (Function.leftInverse_invFun selectedV7230Bij.1 u.toMul)
  right_inv v := congrArg Additive.ofMul (Function.rightInverse_invFun selectedV7230Bij.2 v.toMul)
  map_add' x y := congrArg Additive.ofMul (selectedV7230Mul x.toMul y.toMul)

def hurewicz230 : U₂ ≃+ homology227 := liftIso230.trans sphereIso230

theorem selectedV7230Hurewicz : Function.Bijective (fun u : U₂ => hur230 (liftIso230 u)) :=
  hurewicz230.bijective


def decorate230 (f : C(Shell220,Cover230)) : Decor227 := (down230.comp f,over209.comp f)

theorem selectedV7230Constant :
    cl227 (surface227 (rep227 0)) = 0 := by
  let f := decorate230 (ContinuousMap.const Shell220 base230)
  have m : models227 f (Path.refl GenLoop.const) := by
    refine ⟨⟨fun _ => rfl,selectedV7230Orient⟩,selectedV7230Point,?_⟩
    exact ContinuousMap.ext (fun _ => selectedV7230Point)
  rw [selectedV7227Connect (selectedV7227Related m selectedV7221Constant)]
  have e (p q : Patch226 2) : entry227 f p = entry227 f q := by
    rfl
  have k (i : Fin 3) : side227 f i = 0 := sub_eq_zero.mpr (e _ _)
  rw [surface227,k,k,k,e low226 high226,sub_self,sub_zero,sub_zero,add_zero,map_zero]

theorem selectedV7230Fundamental (u : U₂) (f : C(Shell220,Cover230))
    (a : f pole220 = base230) (p : Loop207 o₀) (h : class207 p = liftIso230 u)
    (e : (down230.comp f).comp chart221 = eval207 p) :
    (hurewicz230 u).val = cl227 (surface227 (decorate230 f)) := by
  have k : models227 (decorate230 f) p := by
    refine ⟨⟨fun _ => rfl,?_⟩,?_,e⟩
    · change orient212 (over209 (f pole220)) = false
      rw [a,selectedV7230Orient]
    change down230 (f pole220) = o₀
    rw [a,selectedV7230Point]
  change cl227 (surface227 (rep227 (liftIso230 u))) - cl227 (surface227 (rep227 0)) = _
  rw [selectedV7230Constant,sub_zero]
  exact selectedV7227Connect (selectedV7227Related k h)

theorem selectedV7230Realized (u : U₂) :
    ∃ f : C(Shell220,Cover230), f pole220 = base230 ∧
      (down230.comp f).comp chart221 = eval207 (rep207 (liftIso230 u)) ∧
      (hurewicz230 u).val = cl227 (surface227 (decorate230 f)) := by
  let p := rep207 (liftIso230 u)
  obtain ⟨⟨g,v⟩,⟨l,b⟩,a,e⟩ := selectedV7227Represent p
  change g pole220 = o₀ at a
  let f := assemble230 g v l
  have r : v pole220 = over209 base230 := by
    have w : upProj209 (v pole220) = upProj209 (over209 base230) := by
      change _ = proj209 (down230 base230)
      rw [l,a,selectedV7230Point]
    rcases selectedV7212Sheets _ _ w with h|h
    · exact h
    change orient212 (v pole220) = false at b
    rw [h,selectedV7212Flip,selectedV7230Orient] at b
    contradiction
  have m : f pole220 = base230 :=
    Subtype.ext (Prod.ext (a.trans selectedV7230Point.symm)
      (congrArg (fun t : Up209 => t.val.2) r))
  exact ⟨f,m,e,selectedV7230Fundamental u f m p (selectedV7207Chosen _) e⟩

theorem selectedV7230Reach (v : Cover230) : Nonempty (Path selectedV7131Origin.val v) := by
  obtain ⟨p⟩ := selectedV7207Reach (down230 v)
  let c := selectedV7131Cover
  let w := c.liftPath p.symm.toContinuousMap v p.symm.source
  have k : down230 (w 1) = o₀ := by
    exact (congrFun (c.liftPath_lifts p.symm.toContinuousMap v p.symm.source) 1).trans p.symm.target
  obtain ⟨b,h⟩ := selectedV7131Sheets.2 ⟨w 1,k⟩
  have start : selectedV7131Lift b 0 = selectedV7131Origin.val := by
    refine Subtype.ext (Prod.ext ((selectedV7129Loop b).source.trans (selectedV7129Loop false).source.symm) (Subtype.ext ?_))
    exact funext fun t => (selectedV7129Start b t).trans (selectedV7129Start false t).symm
  have stop : selectedV7131Lift b 1 = w 1 :=
    (selectedV7131Point b).symm.trans (congrArg Subtype.val h)
  let q : Path selectedV7131Origin.val (w 1) := ⟨selectedV7131Lift b,start,stop⟩
  let r : Path v (w 1) := ⟨w,c.liftPath_zero _ _ _,rfl⟩
  exact ⟨q.trans r.symm⟩


theorem selectedV7230Simply : SimplyConnectedSpace Cover230 := by
  apply simply_connected_iff_paths_homotopic'.mpr
  constructor
  · refine ⟨⟨base230⟩,?_⟩
    intro x y
    obtain ⟨u⟩ := selectedV7230Reach x
    obtain ⟨v⟩ := selectedV7230Reach y
    exact ⟨u.symm.trans v⟩
  intro x y p q
  obtain ⟨l⟩ := selectedV7230Reach x
  have same (u v : Path selectedV7131Origin.val y) : u.Homotopic v := by
    have k := (selectedV7230Null (u.trans v.symm)).hcomp (Path.Homotopic.refl v)
    exact (Path.Homotopic.trans_refl u).symm.trans
      (((Path.Homotopic.refl u).hcomp (Path.Homotopic.symm_trans v).symm).trans
        ((Path.Homotopic.trans_assoc u v.symm v).symm.trans
          (k.trans (Path.Homotopic.refl_trans v))))
  have cancel (w : Path x y) : (l.symm.trans (l.trans w)).Homotopic w :=
    (Path.Homotopic.trans_assoc l.symm l w).symm.trans
      (((Path.Homotopic.symm_trans l).hcomp (Path.Homotopic.refl w)).trans
        (Path.Homotopic.refl_trans w))
  exact (cancel p).symm.trans (((Path.Homotopic.refl l.symm).hcomp
    (same (l.trans p) (l.trans q))).trans (cancel q))

theorem selectedV7230Universal : IsCoveringMap down230 ∧ SimplyConnectedSpace Cover230 :=
  ⟨selectedV7131Cover,selectedV7230Simply⟩


/- Ordinary integer singular chains, without discarding degenerate simplices. -/
abbrev simplexSpace230 (k : ℕ) := C(S₆ k,Cover230)
abbrev chains230 (k : ℕ) := simplexSpace230 k →₀ ℤ
def basis230 (s : simplexSpace230 n) : chains230 n := Finsupp.single s 1

section Free
variable {G : Type} [AddCommGroup G]

def extend230 (f : simplexSpace230 n → G) : chains230 n →+ G :=
  Finsupp.liftAddHom (fun s => {
    toFun := fun k : ℤ => k • f s
    map_zero' := zero_zsmul _
    map_add' := fun _ _ => by rw [add_zsmul] })

theorem selectedV7230Basis (f : simplexSpace230 n → G) (s : simplexSpace230 n) :
    extend230 f (basis230 s) = f s := by
  rw [extend230,basis230,Finsupp.liftAddHom_apply_single]
  exact one_zsmul _

theorem selectedV7230Ext (f g : chains230 n →+ G)
    (h : ∀ s, f (basis230 s) = g (basis230 s)) : f = g := by
  apply Finsupp.liftAddHom.symm.injective
  funext s
  apply AddMonoidHom.ext
  intro k
  rw [Finsupp.liftAddHom_symm_apply_apply,Finsupp.liftAddHom_symm_apply_apply]
  have e : Finsupp.single s k = k • basis230 s := by
    change Finsupp.single s k = k • (Finsupp.singleAddHom s : ℤ →+ chains230 n) 1
    rw [← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one]
    rfl
  rw [e,map_zsmul,map_zsmul,h]

theorem selectedV7230Range (f : simplexSpace230 n → G) :
    (extend230 f).range = AddSubgroup.closure (Set.range f) := by
  apply le_antisymm
  · let H := AddSubgroup.closure (Set.range f)
    let a : simplexSpace230 n → H := fun s => ⟨f s,AddSubgroup.subset_closure ⟨s,rfl⟩⟩
    have e : extend230 f = H.subtype.comp (extend230 a) := by
      apply selectedV7230Ext
      intro s
      rw [selectedV7230Basis,AddMonoidHom.comp_apply,selectedV7230Basis]
      rfl
    rintro _ ⟨c,rfl⟩
    rw [e]
    exact (extend230 a c).property
  rw [AddSubgroup.closure_le]
  rintro _ ⟨s,rfl⟩
  exact ⟨basis230 s,selectedV7230Basis f s⟩

end Free

def face230 (s : simplexSpace230 (n+1)) (i : Fin (n+2)) : simplexSpace230 n :=
  s.comp (cut227 (δ₆ i).toOrderHom)

def dTwo230 : chains230 2 →+ chains230 1 := extend230 fun s =>
  basis230 (face230 s 2) + basis230 (face230 s 0) - basis230 (face230 s 1)

def dThree230 : chains230 3 →+ chains230 2 := extend230 fun s =>
  basis230 (face230 s 0) + basis230 (face230 s 2) -
    (basis230 (face230 s 3) + basis230 (face230 s 1))

def encode230 : chains230 2 →+ Chain224 :=
  extend230 fun s => cell230 (code230 s).1 (code230 s).2

theorem selectedV7230Cell (x : Y₇ _⦋2⦌) (b : Bool) :
    encode230 (basis230 (simplex230 x b)) = cell230 x b := by
  rw [encode230,selectedV7230Basis,selectedV7230Encode]

theorem selectedV7230Span : encode230.range = finite227 := by
  rw [encode230,selectedV7230Range,finite227]
  congr 1
  ext c
  constructor
  · rintro ⟨s,rfl⟩
    exact ⟨(code230 s).1,(code230 s).2,rfl⟩
  rintro ⟨x,b,rfl⟩
  exact ⟨simplex230 x b,congrArg (fun p : Y₇ _⦋2⦌ × Bool => cell230 p.1 p.2) (selectedV7230Encode x b)⟩

def observe230 (w : Test226) : Chain224 →+ ℤ where
  toFun c := c w
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7230Injective : Function.Injective encode230 := by
  classical
  intro a b e
  ext s
  let w : Test226 := fun x i => if simplex230 x i = s then 1 else 0
  have r : (observe230 w).comp encode230 = Finsupp.applyAddHom s := by
    apply selectedV7230Ext
    intro u
    rw [AddMonoidHom.comp_apply,encode230,selectedV7230Basis]
    change (if simplex230 (code230 u).1 (code230 u).2 = s then 1 else 0) =
      (Finsupp.single u (1 : ℤ)) s
    rw [selectedV7230Decode,Finsupp.single_apply]
  exact (DFunLike.congr_fun r a).symm.trans
    ((congrArg (observe230 w) e).trans (DFunLike.congr_fun r b))

theorem selectedV7230Face (s : simplexSpace230 (n+1)) (i : Fin (n+2)) :
    code230 (face230 s i) =
      (sub209 (code230 s).1 (δ₆ i).toOrderHom,
       xor (code230 s).2 ((at209 parity212 (code230 s).1).val 0 ((δ₆ i).toOrderHom 0))) := by
  obtain ⟨⟨x,b⟩,rfl⟩ := (singular230 (n+1)).surjective s
  change code230 ((simplex230 x b).comp (cut227 (δ₆ i).toOrderHom)) = _
  rw [selectedV7230Natural,selectedV7230Encode]
  change _ = (sub209 (code230 (simplex230 x b)).1 (δ₆ i).toOrderHom,
    xor (code230 (simplex230 x b)).2 ((at209 parity212 (code230 (simplex230 x b)).1).val 0 ((δ₆ i).toOrderHom 0)))
  rw [selectedV7230Encode]

theorem selectedV7230Boundary (x : Y₇ _⦋3⦌) (b : Bool) :
    encode230 (dThree230 (basis230 (simplex230 x b))) = -boundary224 x b := by
  have z : (at209 parity212 x).val 0 0 = false := (at209 parity212 x).property.1 0 0 le_rfl
  rw [dThree230,selectedV7230Basis,map_sub,map_add,map_add]
  simp only [encode230,selectedV7230Basis,selectedV7230Face,selectedV7230Encode,
    show (δ₆ (0 : Fin 4)).toOrderHom 0 = 1 by rfl,
    show (δ₆ (1 : Fin 4)).toOrderHom 0 = 0 by rfl,
    show (δ₆ (2 : Fin 4)).toOrderHom 0 = 0 by rfl,
    show (δ₆ (3 : Fin 4)).toOrderHom 0 = 0 by rfl,z,Bool.xor_false]
  funext w
  simp only [Pi.sub_apply,Pi.add_apply,Pi.neg_apply,cell230,boundary224]
  abel

theorem selectedV7230Boundaries : (encode230.comp dThree230).range = fillings224 := by
  let F : simplexSpace230 3 → Chain224 := fun s => -boundary224 (code230 s).1 (code230 s).2
  have e : encode230.comp dThree230 = extend230 F := by
    apply selectedV7230Ext
    intro s
    obtain ⟨⟨x,b⟩,rfl⟩ := (singular230 3).surjective s
    change encode230 (dThree230 (basis230 (simplex230 x b))) = extend230 F (basis230 (simplex230 x b))
    rw [selectedV7230Boundary,selectedV7230Basis]
    unfold F
    rw [selectedV7230Encode]
  rw [e,selectedV7230Range]
  apply le_antisymm
  · rw [AddSubgroup.closure_le]
    rintro _ ⟨s,rfl⟩
    exact fillings224.neg_mem (AddSubgroup.subset_closure ⟨_,_,rfl⟩)
  rw [fillings224,AddSubgroup.closure_le]
  rintro _ ⟨x,b,rfl⟩
  apply (AddSubgroup.neg_mem_iff _).mp
  exact AddSubgroup.subset_closure ⟨simplex230 x b,by unfold F; rw [selectedV7230Encode]⟩


def cost230 (w : Edge226) (s : simplexSpace230 1) := w (code230 s).1 (code230 s).2

theorem selectedV7230Stokes (w : Edge226) :
    (observe230 (cob226 w)).comp encode230 = (extend230 (cost230 w)).comp dTwo230 := by
  apply selectedV7230Ext
  intro s
  obtain ⟨⟨x,b⟩,rfl⟩ := (singular230 2).surjective s
  have z : (at209 parity212 x).val 0 0 = false := (at209 parity212 x).property.1 0 0 le_rfl
  have t : bit223 (face219 x 2) = (at209 parity212 x).val 0 1 := by
    have e : (δ₆ (2 : Fin 3)).toOrderHom = line223 0 1 (by decide) := by
      ext i
      fin_cases i <;> rfl
    change bit223 (sub209 x (δ₆ (2 : Fin 3)).toOrderHom) = _
    rw [e,selectedV7223Bit]
  change observe230 (cob226 w) (encode230 (basis230 (simplex230 x b))) =
    extend230 (cost230 w) (dTwo230 (basis230 (simplex230 x b)))
  rw [selectedV7230Cell,dTwo230,selectedV7230Basis,map_sub,map_add]
  change cob226 w x b = _
  rw [cob226,t]
  simp only [selectedV7230Basis,cost230,selectedV7230Face,selectedV7230Encode,
    show (δ₆ (0 : Fin 3)).toOrderHom 0 = 1 by rfl,
    show (δ₆ (1 : Fin 3)).toOrderHom 0 = 0 by rfl,
    show (δ₆ (2 : Fin 3)).toOrderHom 0 = 0 by rfl,z,Bool.xor_false]
  rfl

theorem selectedV7230Cycles (c : chains230 2) :
    dTwo230 c = 0 ↔ encode230 c ∈ cycles226 := by
  classical
  constructor
  · intro h w
    exact (DFunLike.congr_fun (selectedV7230Stokes w) c).trans
      ((congrArg (extend230 (cost230 w)) h).trans (map_zero _))
  intro h
  ext s
  let w : Edge226 := fun x i => if simplex230 x i = s then 1 else 0
  have e : extend230 (cost230 w) = Finsupp.applyAddHom s := by
    apply selectedV7230Ext
    intro u
    rw [selectedV7230Basis]
    change (if simplex230 (code230 u).1 (code230 u).2 = s then 1 else 0) =
      (Finsupp.single u (1 : ℤ)) s
    rw [selectedV7230Decode,Finsupp.single_apply]
  exact (DFunLike.congr_fun e (dTwo230 c)).symm.trans
    ((DFunLike.congr_fun (selectedV7230Stokes w) c).symm.trans (h w))

theorem selectedV7230Complex : dThree230.range ≤ dTwo230.ker := by
  rintro _ ⟨c,rfl⟩
  apply (selectedV7230Cycles _).mpr
  apply selectedV7226Complex
  rw [← selectedV7230Boundaries]
  exact ⟨c,rfl⟩

def classes230 : dTwo230.ker →+ homology227 :=
  (cl227.comp (encode230.comp dTwo230.ker.subtype)).codRestrict homology227 (by
    intro c
    refine ⟨encode230 c.val,⟨?_,(selectedV7230Cycles _).mp c.property⟩,rfl⟩
    rw [← selectedV7230Span]
    exact ⟨c.val,rfl⟩)

theorem selectedV7230Onto : Function.Surjective classes230 := by
  rintro ⟨_,c,⟨f,h⟩,rfl⟩
  rw [← selectedV7230Span] at f
  obtain ⟨d,rfl⟩ := f
  exact ⟨⟨d,(selectedV7230Cycles _).mpr h⟩,rfl⟩

theorem selectedV7230Kernel : classes230.ker = dThree230.range.comap dTwo230.ker.subtype := by
  ext c
  change classes230 c = 0 ↔ c.val ∈ dThree230.range
  have e : classes230 c = 0 ↔ cl227 (encode230 c.val) = cl227 0 := by
    rw [map_zero]
    exact ⟨fun h => congrArg Subtype.val h,fun h => Subtype.ext h⟩
  rw [e,selectedV7227Eq,sub_zero,← selectedV7230Boundaries]
  constructor
  · rintro ⟨d,h⟩
    exact ⟨d,selectedV7230Injective h⟩
  rintro ⟨d,h⟩
  exact ⟨d,congrArg encode230 h⟩

abbrev Htwo230 := dTwo230.ker ⧸ dThree230.range.comap dTwo230.ker.subtype

def byKernel230 (K : AddSubgroup dTwo230.ker) (h : classes230.ker = K) :
    (dTwo230.ker ⧸ K) ≃+ homology227 := by
  subst K
  exact QuotientAddGroup.quotientKerEquivOfSurjective classes230 selectedV7230Onto

def compare230 : Htwo230 ≃+ homology227 := byKernel230 _ selectedV7230Kernel

theorem selectedV7230Class (c : dTwo230.ker) :
    compare230 (QuotientAddGroup.mk c) = classes230 c := by
  have h (K : AddSubgroup dTwo230.ker) (e : classes230.ker = K) :
      byKernel230 K e (QuotientAddGroup.mk c) = classes230 c := by
    subst K
    rfl
  exact h _ selectedV7230Kernel

def singularHurewicz230 : U₂ ≃+ Htwo230 := hurewicz230.trans compare230.symm

theorem selectedV7230Singular (u : U₂) :
    ∃ f : C(Shell220,Cover230), f pole220 = base230 ∧
      (down230.comp f).comp chart221 = eval207 (rep207 (liftIso230 u)) ∧
      (compare230 (singularHurewicz230 u)).val = cl227 (surface227 (decorate230 f)) := by
  obtain ⟨f,a,b,c⟩ := selectedV7230Realized u
  refine ⟨f,a,b,?_⟩
  change (compare230 (compare230.symm (hurewicz230 u))).val = _
  rw [AddEquiv.apply_symm_apply,c]


def panel230 (f : C(Shell220,Cover230)) (i : Fin 3) : chains230 2 :=
  basis230 (f.comp (wall226 i p1_011 p1_001)) - basis230 (f.comp (wall226 i p1_001 p1_011))

def surface230 (f : C(Shell220,Cover230)) : chains230 2 :=
  basis230 (f.comp low226) - basis230 (f.comp high226) -
    panel230 f 2 - panel230 f 0 + panel230 f 1

theorem selectedV7230Surface (f : C(Shell220,Cover230)) :
    encode230 (surface230 f) = surface227 (decorate230 f) := by
  have k (q : Patch226 2) : encode230 (basis230 (f.comp q)) = entry227 (decorate230 f) q := by
    rw [encode230,selectedV7230Basis]
    rfl
  simp only [surface230,panel230,map_add,map_sub,k,surface227,side227]

theorem selectedV7230Push (u : U₂) (f : C(Shell220,Cover230))
    (a : f pole220 = base230) (p : Loop207 o₀) (h : class207 p = liftIso230 u)
    (e : (down230.comp f).comp chart221 = eval207 p) :
    ∃ z : dTwo230.ker, z.val = surface230 f ∧ singularHurewicz230 u = QuotientAddGroup.mk z := by
  have r := selectedV7230Fundamental u f a p h e
  rw [← selectedV7230Surface] at r
  have t : cl227 (encode230 (surface230 f)) ∈ homology227 := r ▸ (hurewicz230 u).property
  obtain ⟨c,hc,w⟩ := t
  have k := selectedV7226Complex ((selectedV7227Eq _ _).mp w)
  have l : encode230 (surface230 f) ∈ cycles226 := by
    have i := cycles226.sub_mem hc.2 k
    rwa [sub_sub_cancel] at i
  let z : dTwo230.ker := ⟨surface230 f,(selectedV7230Cycles _).mpr l⟩
  refine ⟨z,rfl,compare230.injective ?_⟩
  change compare230 (compare230.symm (hurewicz230 u)) = _
  rw [AddEquiv.apply_symm_apply,selectedV7230Class]
  exact Subtype.ext r

theorem selectedV7230Integral :
    ∃ H : U₂ ≃+ Htwo230, ∀ u : U₂, ∃ (f : C(Shell220,Cover230)) (z : dTwo230.ker),
      f pole220 = base230 ∧ (down230.comp f).comp chart221 = eval207 (rep207 (liftIso230 u)) ∧
      z.val = surface230 f ∧ H u = QuotientAddGroup.mk z := by
  refine ⟨singularHurewicz230,fun u => ?_⟩
  obtain ⟨f,a,e,_⟩ := selectedV7230Realized u
  obtain ⟨z,k,r⟩ := selectedV7230Push u f a _ (selectedV7207Chosen _) e
  exact ⟨f,z,a,e,k,r⟩

#print axioms selectedV7230Kill
#print axioms selectedV7230Sphere
#print axioms selectedV7230Thin
#print axioms selectedV7230Balance
#print axioms selectedV7230Strip
#print axioms selectedV7230Same
#print axioms selectedV7230Tag
#print axioms selectedV7230Cap
#print axioms selectedV7230Cone
#print axioms selectedV7230Plan
#print axioms selectedV7230Offset
#print axioms selectedV7230Sweep
#print axioms selectedV7230Atom
#print axioms selectedV7230Finite
#print axioms selectedV7230Reduce
#print axioms selectedV7230Exact
#print axioms selectedV7230Recover
#print axioms selectedV7230Jump
#print axioms selectedV7230Generator
#print axioms selectedV7230Image
#print axioms selectedV7230Degree
#print axioms selectedV7230Bijective
#print axioms selectedV7230Over
#print axioms selectedV7230Encode
#print axioms selectedV7230Decode
#print axioms selectedV7230Natural
#print axioms selectedV7230Base
#print axioms selectedV7230Point
#print axioms selectedV7230Orient
#print axioms selectedV7230Null
#print axioms selectedV7230Reflect
#print axioms selectedV7230Bij
#print axioms selectedV7230Mul
#print axioms selectedV7230Hurewicz
#print axioms selectedV7230Constant
#print axioms selectedV7230Fundamental
#print axioms selectedV7230Realized
#print axioms selectedV7230Reach
#print axioms selectedV7230Simply
#print axioms selectedV7230Universal
#print axioms selectedV7230Basis
#print axioms selectedV7230Ext
#print axioms selectedV7230Range
#print axioms selectedV7230Cell
#print axioms selectedV7230Span
#print axioms selectedV7230Injective
#print axioms selectedV7230Face
#print axioms selectedV7230Boundary
#print axioms selectedV7230Boundaries
#print axioms selectedV7230Stokes
#print axioms selectedV7230Cycles
#print axioms selectedV7230Complex
#print axioms selectedV7230Onto
#print axioms selectedV7230Kernel
#print axioms selectedV7230Class
#print axioms selectedV7230Singular
#print axioms selectedV7230Surface
#print axioms selectedV7230Push
#print axioms selectedV7230Integral
end
end KUOS.Architecture.QiC60KanV7230
