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
  rw [i,j,selectedV7222Thin _ e n p o w,selectedV7222Thin _ e k o m y,
    selectedV7230Thin] at h
  change rem230 (sphere226 (-z)) + _ = _ at h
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
  rw [g,f,selectedV7230Strip _ e₁ z i n j u,selectedV7222Thin _ e₂ i o m y,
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
    rw [z] at o
    exact selectedV7222Ext ((ed 0 2 (by decide)).trans m.symm) ((ed 2 3 (by decide)).trans n.symm)
      ((ed 0 3 (by decide)).trans o.symm) (fa 0 2 3 (by decide) (by decide) (by unfold SelectedV7123Visible; decide))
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

#print axioms selectedV7230Kill
#print axioms selectedV7230Sphere
#print axioms selectedV7230Thin
#print axioms selectedV7230Balance
#print axioms selectedV7230Strip
#print axioms selectedV7230Same
#print axioms selectedV7230Tag
#print axioms selectedV7230Cap
#print axioms selectedV7230Cone
end
end KUOS.Architecture.QiC60KanV7230
