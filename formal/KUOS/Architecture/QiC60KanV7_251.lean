import KUOS.Architecture.QiC60KanV7_250

/-! Mixed Alexander-Whitney products and relative singular charts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))

local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)

local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ







section Atoms
inductive Atom251 where
  | base {m : ℕ} (F : coc244 m)
  | twist {m : ℕ} (A : signed247 m)
open Atom251
def deg251 : Atom251 → ℕ
  | @base m _ => m
  | @twist m _ => m
def parity251 : Atom251 → Bool
  | base _ => false
  | twist _ => true
def eval251 (s : Sim231 U n) (x : ℕ → Index249 n) : Atom251 → ℤ
  | base F => win242 (pull246 F).val s x
  | twist A => win242 A.val s x
def mul251 : Atom251 → Atom251 → Atom251
  | base F,base G => base (prod245 F G)
  | base F,twist A => twist (left250 F A)
  | twist A,base F => twist (right250 A F)
  | twist A,twist B' => base (pair250 A B')
def scale251 (m : ℤ) : Atom251 → Atom251
  | base F => base (m • F)
  | twist A => twist (m • A)
local infixl:70 " ⋆ " => mul251
def u251 := base one245
def b251 := twist b247
def c251 := twist c247
def v251 := base v245
def a251 := b251 ⋆ b251

theorem selectedV7251Ext (a b : Atom251) (h : deg251 a = deg251 b)
    (e : parity251 a = parity251 b)
    (t : ∀ (m : ℕ) (s : Sim231 U m) (x : ℕ → Index249 m), eval251 s x a = eval251 s x b) :
    a = b := by
  cases a with
  | @base m F =>
    cases b with
    | twist => cases e
    | @base j G =>
      change m = j at h
      subst j
      have z : (pull246 F).val = (pull246 G).val := by
        apply selectedV7231Ext
        intro s
        rw [← selectedV7242Id,← selectedV7242Id (pull246 G).val]
        exact t _ _ _
      apply congrArg base
      apply Subtype.ext
      apply AddMonoidHom.ext
      intro y
      have r := DFunLike.congr_fun z (lift238 m y)
      change F.val (dn m (lift238 m y)) = G.val (dn m (lift238 m y)) at r
      rwa [selectedV7238Lift] at r
  | @twist m A =>
    cases b with
    | base => cases e
    | @twist j C' =>
      change m = j at h
      subst j
      apply congrArg twist
      apply Subtype.ext
      apply selectedV7231Ext
      intro s
      rw [← selectedV7242Id,← selectedV7242Id C'.val]
      exact t _ _ _

theorem selectedV7251Down (F : coc244 p) (s : Sim231 U n) (x : ℕ → Index249 n) :
    win242 (pull246 F).val s x = win245 F.val (down230.comp s) x := by
  change F.val (dn p (B (pack242 s (fun i : Fin (p+1) => x i.val)))) = _
  rw [selectedV7245Basis]
  rfl

theorem selectedV7251AW (a b : Atom251) (s : Sim231 U n) (x : ℕ → Index249 n) :
    eval251 s x (a ⋆ b) = eval251 s x a * eval251 s (adv242 (deg251 a) x) b := by
  cases a <;> cases b <;> simp only [mul251,eval251,deg251]
  · rw [selectedV7251Down,selectedV7251Down,selectedV7251Down]
    exact selectedV7245AW _ _ _ _
  · exact selectedV7242AW _ _ _ _
  · exact selectedV7242AW _ _ _ _
  · rw [selectedV7250Pull,selectedV7242AW]

theorem selectedV7251Deg (a b : Atom251) : deg251 (a ⋆ b) = deg251 a + deg251 b := by
  cases a <;> cases b <;> rfl

theorem selectedV7251Assoc (a b c : Atom251) : (a ⋆ b) ⋆ c = a ⋆ (b ⋆ c) := by
  apply selectedV7251Ext
  · simp only [selectedV7251Deg,Nat.add_assoc]
  · cases a <;> cases b <;> cases c <;> rfl
  intro m s x
  rw [selectedV7251AW,selectedV7251AW,selectedV7251AW,selectedV7251AW,selectedV7251Deg,
    mul_assoc,show adv242 (deg251 a + deg251 b) x = adv242 (deg251 b) (adv242 (deg251 a) x)
      by funext i; simp [adv242,Nat.add_assoc]]

theorem selectedV7251One (s : Sim231 U n) (x : ℕ → Index249 n) : eval251 s x u251 = 1 := by
  rw [u251,eval251,selectedV7251Down,win245,one245,selectedV7231Basis]

theorem selectedV7251Unit (a : Atom251) : u251 ⋆ a = a ∧ a ⋆ u251 = a := by
  constructor
  · apply selectedV7251Ext
    · rw [selectedV7251Deg,show deg251 u251 = 0 by rfl,zero_add]
    · cases a <;> rfl
    intro m s x
    rw [selectedV7251AW,selectedV7251One,one_mul]
    have e : adv242 (deg251 u251) x = x := by funext i; simp [adv242,u251,deg251]
    rw [e]
  apply selectedV7251Ext
  · rw [selectedV7251Deg]; rfl
  · cases a <;> rfl
  intro m s x
  rw [selectedV7251AW,selectedV7251One,mul_one]

theorem selectedV7251EvalScale (m : ℤ) (a : Atom251) (s : Sim231 U n) (x : ℕ → Index249 n) :
    eval251 s x (scale251 m a) = m * eval251 s x a := by
  cases a <;> simp [scale251,eval251,selectedV7251Down,win245,win242,
    pull246,AddMonoidHom.smul_apply]

theorem selectedV7251Scale (m : ℤ) (a b : Atom251) :
    scale251 m a ⋆ b = scale251 m (a ⋆ b) ∧ a ⋆ scale251 m b = scale251 m (a ⋆ b) := by
  have e : deg251 (scale251 m a) = deg251 a := by cases a <;> rfl
  constructor <;> apply selectedV7251Ext
  · cases a <;> cases b <;> rfl
  · cases a <;> cases b <;> rfl
  · intro i s x
    rw [selectedV7251AW,selectedV7251EvalScale,selectedV7251EvalScale,selectedV7251AW,e,mul_assoc]
  · cases a <;> cases b <;> rfl
  · cases a <;> cases b <;> rfl
  intro i s x
  rw [selectedV7251AW,selectedV7251EvalScale,selectedV7251EvalScale,selectedV7251AW,mul_left_comm]

inductive same251 : Atom251 → Atom251 → Prop where
  | baseEq {m : ℕ} {F G : coc244 m} (h : class245 m F = class245 m G) :
      same251 (base F) (base G)
  | twistEq {m : ℕ} {A C' : signed247 m} (h : class250 m A = class250 m C') :
      same251 (twist A) (twist C')

theorem selectedV7251Replace (a b : Atom251) (e : same251 a b) (c : Atom251) :
    same251 (a ⋆ c) (b ⋆ c) ∧ same251 (c ⋆ a) (c ⋆ b) := by
  cases e with
  | @baseEq m F G h =>
    cases c with
    | base H => exact ⟨.baseEq (selectedV7245Left _ _ _ h),.baseEq (selectedV7245Right _ _ _ h)⟩
    | @twist j A =>
      cases j with
      | zero =>
        rw [selectedV7247Zero A]
        have l (W : coc244 m) : left250 W (0 : signed247 0) = 0 := by
          apply Subtype.ext; apply selectedV7231Ext; intro s
          simp [left250,aw242,selectedV7231Basis,win242]
        have r (W : coc244 m) : right250 (0 : signed247 0) W = 0 := by
          apply Subtype.ext; apply selectedV7231Ext; intro s
          simp [right250,aw242,selectedV7231Basis,win242]
        simp only [mul251,l,r]
        exact ⟨.twistEq rfl,.twistEq rfl⟩
      | succ j =>
        have t := selectedV7250Actions A A F G rfl h
        exact ⟨.twistEq t.2,.twistEq t.1⟩
  | @twistEq m A C' h =>
    cases m with
    | zero =>
      rw [selectedV7247Zero A,selectedV7247Zero C']
      cases c <;> first | exact ⟨.twistEq rfl,.twistEq rfl⟩ | exact ⟨.baseEq rfl,.baseEq rfl⟩
    | succ m =>
      change cls247 m A = cls247 m C' at h
      cases c with
      | base F =>
        have t := selectedV7250Actions A C' F F h rfl
        exact ⟨.twistEq t.1,.twistEq t.2⟩
      | twist H => exact ⟨.baseEq (selectedV7250Left _ _ _ h),.baseEq (selectedV7250Right _ _ _ h)⟩

end Atoms
#print axioms selectedV7251Ext
#print axioms selectedV7251Down
#print axioms selectedV7251AW
#print axioms selectedV7251Deg
#print axioms selectedV7251Assoc
#print axioms selectedV7251One
#print axioms selectedV7251Unit
#print axioms selectedV7251EvalScale
#print axioms selectedV7251Scale
#print axioms selectedV7251Replace
end
end KUOS.Architecture.QiC60KanV7251
