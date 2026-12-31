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
#print axioms selectedV7222Faces
#print axioms selectedV7222Unique
#print axioms selectedV7222Higher
#print axioms selectedV7222Right
#print axioms selectedV7222Classification
end
end KUOS.Architecture.QiC60KanV7222
