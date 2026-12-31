import KUOS.Architecture.QiC60KanV7_221

/-! Realized tetrahedral cancellation and relative boundary uniqueness.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7222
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
set_option maxHeartbeats 1000000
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

def face222 (q : D₆ 3) (i : Fin 4) : D₆ 2 := (N₆).map (δ₆ i).op q
def thin222 (e : D₆ 1) : D₆ 2 := (N₆).map (SimplexCategory.σ (0 : Fin 2)).op e

theorem selectedV7222Ext {q r : D₆ 2}
    (a₁ : q.val.1 0 1 = r.val.1 0 1) (a₂ : q.val.1 1 2 = r.val.1 1 2)
    (a₃ : q.val.1 0 2 = r.val.1 0 2) (w : val219 q = val219 r) : q = r := by
  have b₁ := (rfl : r.val.1 0 1 = r.val.1 0 1)
  have b₂ := (rfl : r.val.1 1 2 = r.val.1 1 2)
  have b₃ := (rfl : r.val.1 0 2 = r.val.1 0 2)

  apply Subtype.ext
  apply Prod.ext
  · funext i j
    by_cases h : j ≤ i
    · exact (q.property.1 i j h).trans (r.property.1 i j h).symm
    have t := (show ∀ i j : Fin 3, ¬ j ≤ i → (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 2) ∨ (i = 0 ∧ j = 2) by decide) i j h
    rcases t with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact a₁.trans b₁.symm
    · exact a₂.trans b₂.symm
    exact a₃.trans b₃.symm
  funext i j k
  by_cases h : j ≤ i ∨ k ≤ j
  · exact (q.property.2.1 i j k h).trans (r.property.2.1 i j k h).symm
  obtain ⟨rfl,rfl,rfl⟩ := (show ∀ i j k : Fin 3, ¬ (j ≤ i ∨ k ≤ j) → i = 0 ∧ j = 1 ∧ k = 2 by decide) i j k h
  exact w

theorem selectedV7222Thin (q : D₆ 2) (e : D₆ 1)
    (a : q.val.1 0 1 = 0) (b : q.val.1 1 2 = edgeInt219 e)
    (c : q.val.1 0 2 = edgeInt219 e) (d : val219 q = 0) : q = thin222 e :=
  selectedV7222Ext (a.trans (e.property.1 0 0 le_rfl).symm) b c
    (d.trans (e.property.2.1 0 0 1 (.inl le_rfl)).symm)

theorem selectedV7222Real (q : D₆ 3) (i : Fin 4) (p : S₆ 2) :
    R₉ N₆ (face222 q i) p = R₉ N₆ q (M₆ (δ₆ i) p) :=
  selectedV7143Unit N₆ (δ₆ i) q p

theorem selectedV7222Collapse (e : D₆ 1) (p : S₆ 2) :
    R₉ N₆ (thin222 e) p = R₉ N₆ e (M₆ (SimplexCategory.σ (0 : Fin 2)) p) :=
  selectedV7143Unit N₆ _ e p

variable (L : Layer219) (x : Y₇ _⦋2⦌) (z : ℤ)

theorem selectedV7222Pair (t : ℤ) :
    ∃ q r : D₆ 3, q.val.1 0 1 = 0 ∧ r.val.1 0 1 = 0 ∧
      face222 q 3 = face222 r 1 ∧ face222 r 0 = face222 r 2 ∧
      face222 q 0 = tile219 L x z ∧ face222 q 1 = tile219 L x (z+t) ∧
      face222 q 2 = thin222 (rim219 L x 1).1 ∧ face222 r 3 = selectedV7120Sphere t ∧
      face222 r 0 = thin222 (rim219 L x 2).1 := by
  obtain ⟨⟨q,a,b,c,d,e,f,g,h,i,j⟩,⟨r,k,l,m,n,o,p,u,v,w,y⟩⟩ := selectedV7221Pair L x z t
  have edges (s : ℤ) := (selectedV7219Faces L x (tile219 L x s)).mp
    ((tiles219 L x).symm s).property
  refine ⟨q,r,a,k,?_,?_,?_,?_,?_,?_,?_⟩
  · exact selectedV7222Ext (a.trans l.symm) (d.trans p.symm) (b.trans m.symm) (g.trans v.symm)
  · exact selectedV7222Ext (n.trans k.symm) (p.trans o.symm) (o.trans m.symm) (w.trans y.symm)
  · exact selectedV7222Ext (d.trans (edges z).1.symm) (f.trans (edges z).2.1.symm)
      (e.trans (edges z).2.2.symm) i
  · exact selectedV7222Ext (b.trans (edges (z+t)).1.symm) (f.trans (edges (z+t)).2.1.symm)
      (c.trans (edges (z+t)).2.2.symm) h
  · exact selectedV7222Thin _ _ a e c j
  · exact selectedV7222Ext k n l u
  exact selectedV7222Thin _ _ n p o w

include L x z in
theorem selectedV7222Glue (t : ℤ) :
    ∃ q r : D₆ 3, (∀ p : S₆ 2, R₉ N₆ q (M₆ (δ₆ (3 : Fin 4)) p) =
        R₉ N₆ r (M₆ (δ₆ (1 : Fin 4)) p)) ∧
      (∀ p : S₆ 2, R₉ N₆ r (M₆ (δ₆ (0 : Fin 4)) p) =
        R₉ N₆ r (M₆ (δ₆ (2 : Fin 4)) p)) ∧
      (∀ p : S₆ 2, R₉ N₆ r (M₆ (δ₆ (3 : Fin 4)) p) = R₉ N₆ (selectedV7120Sphere t) p) := by
  obtain ⟨q,r,_,_,a,b,_,_,_,c,_⟩ := selectedV7222Pair L x z t
  refine ⟨q,r,?_,?_,?_⟩
  · intro p
    rw [← selectedV7222Real,← selectedV7222Real,a]
  · intro p
    rw [← selectedV7222Real,← selectedV7222Real,b]
  intro p
  rw [← selectedV7222Real,c]

theorem selectedV7222Fixed (t : ℤ) :
    boundary220 L x z pole220 = boundary220 L x (z+t) pole220 ∧
    ∀ a : S₆ 2 ⊕ (Fin 3 × S₆ 1 × S₆ 1),
      boundary220 L x z (cover220 (.inr a)) = boundary220 L x (z+t) (cover220 (.inr a)) := by
  constructor
  · rw [selectedV7220Pole,selectedV7220Pole]
  intro a
  rw [selectedV7220Trace,selectedV7220Trace]
  rfl

def flux222 (F : D₆ 2 → ℤ) (q : D₆ 3) :=
  F (face222 q 0) - F (face222 q 1) + F (face222 q 2) - F (face222 q 3)

theorem selectedV7222Cancel (F : D₆ 2 → ℤ) (t : ℤ) :
    ∃ q r : D₆ 3, q.val.1 0 1 = 0 ∧ r.val.1 0 1 = 0 ∧
      flux222 F q - flux222 F r = F (tile219 L x z) - F (tile219 L x (z+t)) +
        F (thin222 (rim219 L x 1).1) + F (selectedV7120Sphere t) -
        2 * F (thin222 (rim219 L x 2).1) := by
  obtain ⟨q,r,k,l,a,b,c,d,e,f,g⟩ := selectedV7222Pair L x z t
  refine ⟨q,r,k,l,?_⟩
  unfold flux222
  rw [a,← b,c,d,e,f,g]
  ring

/-- Only tetrahedra with trivial initial edge are tested. No global trivialization. -/
def test222 (F : D₆ 2 → ℤ) :=
  (∀ e, F (thin222 e) = 0) ∧ ∀ q : D₆ 3, q.val.1 0 1 = 0 → flux222 F q = 0

theorem selectedV7222Transport (F : D₆ 2 → ℤ) (h : test222 F) (t : ℤ) :
    F (tile219 L x (z+t)) = F (tile219 L x z) + F (selectedV7120Sphere t) := by
  obtain ⟨q,r,a,b,c⟩ := selectedV7222Cancel L x z F t
  rw [h.2 q a,h.2 r b,h.1,h.1] at c
  omega

theorem selectedV7222Add (F : D₆ 2 → ℤ) (h : test222 F) (a b : ℤ)
    (M : Layer219) (y : Y₇ _⦋2⦌) :
    F (selectedV7120Sphere (a+b)) = F (selectedV7120Sphere a) + F (selectedV7120Sphere b) := by
  have i := selectedV7222Transport M y 0 F h (a+b)
  have j := selectedV7222Transport M y 0 F h a
  have k := selectedV7222Transport M y (0+a) F h b
  rw [add_assoc] at k
  omega

def bridge222 (M : Layer219) (y : Y₇ _⦋2⦌) :=
  ∃ (F : D₆ 2 → ℤ) (c : ℤ), test222 F ∧
    (F (selectedV7120Sphere 1) = 1 ∨ F (selectedV7120Sphere 1) = -1) ∧
    ∀ n, wind221 M y n = c + F (tile219 M y n)

theorem selectedV7222Jump (h : bridge222 L x) :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ n,
      (eval207 (jump221 L x n)).HomotopicRel (eval207 (w₀ s)) b₉ := by
  obtain ⟨F,c,a,b,e⟩ := h
  refine ⟨_,b,fun n => ?_⟩
  have k := selectedV7221Increment L x n
  rw [e,e,selectedV7222Transport L x n F a 1] at k
  have u : F (selectedV7120Sphere 1) = d₈ (class207 (jump221 L x n)) := by omega
  rw [← selectedV7207Class,u,selectedV7207Value]

theorem selectedV7222Straight (h : bridge222 L x) : straight221 (wind221 L x) := by
  obtain ⟨F,c,a,b,e⟩ := h
  intro n
  have i := selectedV7222Transport L x n F a 1
  have j := selectedV7222Transport L x (n+1) F a 1
  rw [add_assoc,show (1:ℤ)+1 = 2 by decide] at j
  simp only [e]
  omega

theorem selectedV7222Coordinate (s : ℤ) : test222 (fun q => s * coord219 q) := by
  constructor
  · intro e
    change s * (e.val.2 0 0 1).2 = 0
    rw [e.property.2.1 0 0 1 (.inl le_rfl)]
    exact mul_zero _
  intro q h
  have a := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  change SelectedV7120Tetra (q.val.1 0 1) (q.val.2 0 1 2) (q.val.2 0 2 3)
    (q.val.2 1 2 3) (q.val.2 0 1 3) at a
  unfold SelectedV7120Tetra at a
  rw [h,(selectedV7120Action 0 0 (q.val.2 1 2 3) 0).1] at a
  have b := congrArg Prod.snd a
  change (q.val.2 0 1 2).2 + (q.val.2 0 2 3).2 =
    (q.val.2 1 2 3).2 + (q.val.2 0 1 3).2 at b
  change s * (q.val.2 1 2 3).2 - s * (q.val.2 0 2 3).2 +
    s * (q.val.2 0 1 3).2 - s * (q.val.2 0 1 2).2 = 0
  rw [show (q.val.2 1 2 3).2 = (q.val.2 0 1 2).2 + (q.val.2 0 2 3).2 - (q.val.2 0 1 3).2 by omega]
  ring

/-- A bridge is exactly as strong as straightness. Its existence must be proved independently. -/
theorem selectedV7222Criterion : bridge222 L x ↔ straight221 (wind221 L x) := by
  refine ⟨selectedV7222Straight L x,fun h => ?_⟩
  let s := wind221 L x 1 - wind221 L x 0
  refine ⟨_,wind221 L x 0,selectedV7222Coordinate s,?_,?_⟩
  · change s * 1 = 1 ∨ s * 1 = -1
    rw [mul_one]
    have a := (h 0).1
    norm_num at a
    unfold s
    omega
  intro n
  rw [selectedV7219Coordinate]
  exact selectedV7221Signed _ h n

def all222 := ∀ (M : Layer219) (q : (Y₇).nonDegenerate 2), bridge222 M q.val

theorem selectedV7222Faces (h : all222) : faces217 scheme217 1 :=
  selectedV7221Local (fun M q => selectedV7222Straight M q.val (h M q))

/-- All prescribed faces determine at most one higher simplex, even off the basepoint. -/
theorem selectedV7222Unique {n : ℕ} (hn : 2 ≤ n) (q r : D₆ (n+1))
    (h : ∀ i : Fin (n+2), (N₆).map (δ₆ i).op q = (N₆).map (δ₆ i).op r) : q = r := by
  have eq (i j k : Fin (n+2)) : q.val.1 i j = r.val.1 i j ∧ q.val.2 i j k = r.val.2 i j k := by
    obtain ⟨m,a,b,c⟩ := selectedV7124Omit hn i j k
    obtain ⟨u,rfl⟩ := Fin.exists_succAbove_eq a
    obtain ⟨v,rfl⟩ := Fin.exists_succAbove_eq b
    obtain ⟨w,rfl⟩ := Fin.exists_succAbove_eq c
    exact ⟨congrArg (fun f : D₆ n => f.val.1 u v) (h m),
      congrArg (fun f : D₆ n => f.val.2 u v w) (h m)⟩
  apply Subtype.ext
  exact Prod.ext (funext fun i => funext fun j => (eq i j j).1)
    (funext fun i => funext fun j => funext fun k => (eq i j k).2)

theorem selectedV7222Omit {n : ℕ} (hn : 3 ≤ n) (i j k l : Fin (n+2)) :
    ∃ r, i ≠ r ∧ j ≠ r ∧ k ≠ r ∧ l ≠ r := by
  by_contra h
  have t : ({i,j,k,l} : Finset (Fin (n+2))) = Finset.univ := by
    ext r
    simp only [Finset.mem_univ,iff_true,Finset.mem_insert,Finset.mem_singleton]
    by_contra u
    exact h ⟨r,fun e => u (.inl e.symm),fun e => u (.inr (.inl e.symm)),
      fun e => u (.inr (.inr (.inl e.symm))),fun e => u (.inr (.inr (.inr e.symm)))⟩
  have b : ({i,j,k,l} : Finset (Fin (n+2))).card ≤ 4 := by
    exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ
      (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ
        (le_trans (Finset.card_insert_le _ _) (by simp)))))
  rw [t,Finset.card_univ,Fintype.card_fin] at b
  omega

/-- A compatible edge/triangle presentation of the prescribed faces. -/
def atlas222 {n : ℕ} (f : Fin (n+2) → D₆ n) :=
  ∃ (g : Fin (n+2) → Fin (n+2) → ℤ) (a : Fin (n+2) → Fin (n+2) → Fin (n+2) → ℤ × ℤ),
    (∀ r i j, g (Fin.succAbove r i) (Fin.succAbove r j) = (f r).val.1 i j) ∧
    ∀ r i j k, a (Fin.succAbove r i) (Fin.succAbove r j) (Fin.succAbove r k) = (f r).val.2 i j k

theorem selectedV7222Fill {n : ℕ} (hn : 3 ≤ n) (f : Fin (n+2) → D₆ n) :
    atlas222 f ↔ ∃! q : D₆ (n+1), ∀ r : Fin (n+2), (N₆).map (δ₆ r).op q = f r := by
  constructor
  · rintro ⟨g,a,b,c⟩
    have mono (r : Fin (n+2)) : StrictMono (Fin.succAbove r) := Fin.strictMono_succAbove r
    have e (i j : Fin (n+2)) (u : j ≤ i) : g i j = 0 := by
      obtain ⟨r,h,k,_⟩ := selectedV7222Omit hn i j j j
      obtain ⟨x,rfl⟩ := Fin.exists_succAbove_eq h
      obtain ⟨y,rfl⟩ := Fin.exists_succAbove_eq k
      rw [b]
      exact (f r).property.1 x y ((mono r).le_iff_le.mp u)
    have d (i j k : Fin (n+2)) (u : j ≤ i ∨ k ≤ j) : a i j k = 0 := by
      obtain ⟨r,h,p,s,_⟩ := selectedV7222Omit hn i j k k
      obtain ⟨x,rfl⟩ := Fin.exists_succAbove_eq h
      obtain ⟨y,rfl⟩ := Fin.exists_succAbove_eq p
      obtain ⟨w,rfl⟩ := Fin.exists_succAbove_eq s
      rw [c]
      exact (f r).property.2.1 x y w (u.imp (mono r).le_iff_le.mp (mono r).le_iff_le.mp)
    have tr (i j k : Fin (n+2)) (u : i ≤ j) (v : j ≤ k) :
        SelectedV7120Triangle (g i j) (g j k) (g i k) (a i j k) := by
      obtain ⟨r,h,p,s,_⟩ := selectedV7222Omit hn i j k k
      obtain ⟨x,rfl⟩ := Fin.exists_succAbove_eq h
      obtain ⟨y,rfl⟩ := Fin.exists_succAbove_eq p
      obtain ⟨w,rfl⟩ := Fin.exists_succAbove_eq s
      rw [b,b,b,c]
      exact (f r).property.2.2.1 x y w ((mono r).le_iff_le.mp u) ((mono r).le_iff_le.mp v)
    have tet (i j k l : Fin (n+2)) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l) :
        SelectedV7120Tetra (g i j) (a i j k) (a i k l) (a j k l) (a i j l) := by
      obtain ⟨r,h,p,s,t⟩ := selectedV7222Omit hn i j k l
      obtain ⟨x,rfl⟩ := Fin.exists_succAbove_eq h
      obtain ⟨y,rfl⟩ := Fin.exists_succAbove_eq p
      obtain ⟨z,rfl⟩ := Fin.exists_succAbove_eq s
      obtain ⟨m,rfl⟩ := Fin.exists_succAbove_eq t
      rw [b,c,c,c,c]
      exact (f r).property.2.2.2 x y z m ((mono r).le_iff_le.mp u)
        ((mono r).le_iff_le.mp v) ((mono r).le_iff_le.mp w)
    let q : D₆ (n+1) := ⟨(g,a),e,d,tr,tet⟩
    have eq (r : Fin (n+2)) : (N₆).map (δ₆ r).op q = f r := by
      apply Subtype.ext
      exact Prod.ext (funext fun i => funext fun j => b r i j)
        (funext fun i => funext fun j => funext fun k => c r i j k)
    exact ⟨q,eq,fun y hy => selectedV7222Unique (by omega) y q (fun i => (hy i).trans (eq i).symm)⟩
  rintro ⟨q,h,_⟩
  refine ⟨q.val.1,q.val.2,?_,?_⟩
  · intro r i j
    exact congrArg (fun p : D₆ n => p.val.1 i j) (h r)
  intro r i j k
  exact congrArg (fun p : D₆ n => p.val.2 i j k) (h r)

theorem selectedV7222Three (f : Fin 4 → D₆ 2) (h : atlas222 f) :
    (∃! q : D₆ 3, ∀ r, face222 q r = f r) ↔
      SelectedV7120Tetra ((f 3).val.1 0 1) (val219 (f 3)) (val219 (f 1))
        (val219 (f 0)) (val219 (f 2)) := by
  constructor
  · rintro ⟨q,e,_⟩
    simp only [← e]
    exact q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  intro t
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
  obtain ⟨q,e,d⟩ := selectedV7123Normalize (n := 3) g a tr (by
    intro i j k l u v w
    obtain ⟨rfl,rfl,rfl,rfl⟩ := (show ∀ i j k l : Fin 4, i < j → j < k → k < l →
      i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3 by decide) i j k l u v w
    unfold val219 at t
    rw [← b 3 0 1,← c 3 0 1 2,← c 1 0 1 2,← c 0 0 1 2,← c 2 0 1 2] at t
    exact t)
  have eq (r : Fin 4) : face222 q r = f r := by
    have edge (i j : Fin 3) (u : i < j) :=
      (e _ _ (Fin.strictMono_succAbove r u)).trans (b r i j)
    exact selectedV7222Ext (edge 0 1 (by decide)) (edge 1 2 (by decide)) (edge 0 2 (by decide))
      ((d _ _ _ (Fin.strictMono_succAbove r (show (0 : Fin 3) < 1 by decide))
        (Fin.strictMono_succAbove r (show (1 : Fin 3) < 2 by decide))).trans (c r 0 1 2))
  exact ⟨q,eq,fun y hy => selectedV7222Unique (n := 2) (by decide) y q
    (fun i => (hy i).trans (eq i).symm)⟩

def tri222 {n : ℕ} (i j k : Fin (n+1)) (u : i ≤ j) (v : j ≤ k) : ⦋2⦌ ⟶ ⦋n⦌ :=
  δ₆ (3 : Fin 4) ≫ SimplexCategory.Hom.mk (selectedV7123Tuple i j k k u v le_rfl)

section Boundary
variable {n : ℕ} (hn : 2 ≤ n) (P : Layer217 scheme217 (n+1)) (y : Y₇ _⦋n + 1⦌)

def side222 (r : Fin (n+2)) : D₆ n :=
  (show Data217 n from P.val ((Y₇).map (δ₆ r).op y) (Nat.lt_succ_of_le (selectedV7217Rank _))).1

include hn in
theorem selectedV7222Atlas : atlas222 (side222 P y) := by
  let read (i j k : Fin (n+2)) (u : i ≤ j) (v : j ≤ k) : Data217 2 :=
    P.val ((Y₇).map (tri222 i j k u v).op y)
      (Nat.lt_succ_of_le (le_trans (selectedV7217Rank _) hn))
  have natural (r : Fin (n+2)) (i j k : Fin (n+1)) (u : i ≤ j) (v : j ≤ k) :
      (read (r.succAbove i) (r.succAbove j) (r.succAbove k)
        ((Fin.strictMono_succAbove r).monotone u) ((Fin.strictMono_succAbove r).monotone v)).1 =
        (N₆).map (tri222 i j k u v).op (side222 P y r) := by
    let f := tri222 i j k u v
    have e : f ≫ δ₆ r = tri222 (r.succAbove i) (r.succAbove j) (r.succAbove k)
        ((Fin.strictMono_succAbove r).monotone u) ((Fin.strictMono_succAbove r).monotone v) := by
      ext m
      fin_cases m <;> rfl
    have a := P.nat f ((Y₇).map (δ₆ r).op y) (Nat.lt_succ_of_le (selectedV7217Rank _))
    have w : (Y₇).map f.op ((Y₇).map (δ₆ r).op y) =
        (Y₇).map (tri222 (r.succAbove i) (r.succAbove j) (r.succAbove k)
        ((Fin.strictMono_succAbove r).monotone u) ((Fin.strictMono_succAbove r).monotone v)).op y := by
      rw [← comp_apply,← Functor.map_comp,← op_comp,e]
    refine Eq.trans ?_ (congrArg (fun d : Data217 2 => d.1) a)
    unfold read
    simp only [w]
  refine ⟨fun i j => if u : i ≤ j then (read i j j u le_rfl).1.val.1 0 1 else 0,
    fun i j k => if u : i ≤ j ∧ j ≤ k then val219 (read i j k u.1 u.2).1 else 0,?_,?_⟩
  · intro r i j
    dsimp only
    by_cases u : i ≤ j
    · rw [dif_pos ((Fin.strictMono_succAbove r).monotone u)]
      exact congrArg (fun d : D₆ 2 => d.val.1 0 1) (natural r i j j u le_rfl)
    rw [dif_neg (mt (Fin.strictMono_succAbove r).le_iff_le.mp u)]
    exact ((side222 P y r).property.1 i j (le_of_not_ge u)).symm
  intro r i j k
  dsimp only
  by_cases u : i ≤ j ∧ j ≤ k
  · rw [dif_pos (And.intro ((Fin.strictMono_succAbove r).monotone u.1)
      ((Fin.strictMono_succAbove r).monotone u.2))]
    exact congrArg val219 (natural r i j k u.1 u.2)
  rw [dif_neg (fun h : r.succAbove i ≤ r.succAbove j ∧ r.succAbove j ≤ r.succAbove k => u ⟨(Fin.strictMono_succAbove r).le_iff_le.mp h.1,
    (Fin.strictMono_succAbove r).le_iff_le.mp h.2⟩)]
  exact ((side222 P y r).property.2.1 i j k (by omega)).symm

theorem selectedV7222Skeleton (h : 3 ≤ n) :
    ∃! q : D₆ (n+1), ∀ r : Fin (n+2), (N₆).map (δ₆ r).op q = side222 P y r :=
  (selectedV7222Fill h _).mp (selectedV7222Atlas (by omega) P y)

end Boundary

theorem selectedV7222Higher (h : all222) (t : tail221) : higher218 := by
  intro n
  cases n with
  | zero => exact selectedV7222Faces h
  | succ n => exact t n

theorem selectedV7222Right (h : all222) (t : tail221) : right214 decoder215 :=
  selectedV7218Right (selectedV7222Higher h t)

theorem selectedV7222Classification (h : all222) (t : tail221)
    {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7218Classification (selectedV7222Higher h t) s

#print axioms selectedV7222Ext
#print axioms selectedV7222Thin
#print axioms selectedV7222Real
#print axioms selectedV7222Collapse
#print axioms selectedV7222Pair
#print axioms selectedV7222Glue
#print axioms selectedV7222Fixed
#print axioms selectedV7222Cancel
#print axioms selectedV7222Transport
#print axioms selectedV7222Add
#print axioms selectedV7222Jump
#print axioms selectedV7222Straight
#print axioms selectedV7222Coordinate
#print axioms selectedV7222Criterion
#print axioms selectedV7222Faces
#print axioms selectedV7222Unique
#print axioms selectedV7222Omit
#print axioms selectedV7222Fill
#print axioms selectedV7222Three
#print axioms selectedV7222Atlas
#print axioms selectedV7222Skeleton
#print axioms selectedV7222Higher
#print axioms selectedV7222Right
#print axioms selectedV7222Classification
end
end KUOS.Architecture.QiC60KanV7222
