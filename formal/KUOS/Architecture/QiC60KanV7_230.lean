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
end
end KUOS.Architecture.QiC60KanV7230
