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
  cases a <;> simp [scale251,eval251,win242,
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

theorem selectedV7251ABase :
    class245 2 (pair250 b247 b247) = mid245.symm 1 := by
  obtain ⟨P,e,h⟩ := selectedV7246OddSquare
  rw [← h]
  exact congrArg _ ((selectedV7250Pair b247 b247).unique (selectedV7250Pull _ _) (congrArg Subtype.val e))

theorem selectedV7251CBase : same251 (c251 ⋆ c251) (scale251 4 v251) := by
  obtain ⟨P,e,h⟩ := selectedV7246Square
  apply same251.baseEq (m := 4) (F := pair250 c247 c247) (G := (4:ℤ) • v245)
  rw [map_zsmul,← h]
  exact congrArg _ ((selectedV7250Pair c247 c247).unique (selectedV7250Pull _ _) (congrArg Subtype.val e))

def be251 := selectedV7247One.some
theorem selectedV7251BOne : be251 (cls247 0 b247) = 1 := by
  rw [← selectedV7248BClass]
  change be251 (be251.symm ((1:Q248).coeff 0)) = _
  rw [Polynomial.coeff_one_zero,AddEquiv.apply_symm_apply]

theorem selectedV7251COne : cAxis248 (cls247 1 c247) = 1 := by
  rw [← selectedV7248CClass]
  change cAxis248 (cAxis248.symm ((1:P248).coeff 0)) = _
  rw [Polynomial.coeff_one_zero,AddEquiv.apply_symm_apply]

theorem selectedV7251VC : same251 (v251 ⋆ c251) (c251 ⋆ v251) := by
  have a := (selectedV7251Replace _ _ selectedV7251CBase c251).1
  have b := (selectedV7251Replace _ _ selectedV7251CBase c251).2
  rw [selectedV7251Assoc,(selectedV7251Scale _ _ _).1] at a
  rw [(selectedV7251Scale _ _ _).2] at b
  have r {X Y : signed247 6} (e : same251 (twist X) (twist Y)) :
      cls247 5 X = cls247 5 Y := by cases e with | twistEq h => exact h
  have t : cls247 5 ((4:ℤ) • left250 v245 c247) = cls247 5 ((4:ℤ) • right250 c247 v245) :=
    (r a).symm.trans (r b)
  let f := (selectedV7247Groups 1).2.1.some
  have u := congrArg f t
  rw [map_zsmul,map_zsmul,map_zsmul,map_zsmul,zsmul_eq_mul,zsmul_eq_mul] at u
  have w : (4:ℤ) * f (cls247 5 (left250 v245 c247)) =
      4 * f (cls247 5 (right250 c247 v245)) := by simpa using u
  exact same251.twistEq (m := 6) (A := left250 v245 c247) (C' := right250 c247 v245)
    (f.injective (mul_left_cancel₀ (by decide : (4:ℤ) ≠ 0) w))

theorem selectedV7251VB : same251 (v251 ⋆ b251) (b251 ⋆ v251) := by
  let Z := left250 v245 b247
  have z : cls247 4 Z ≠ 0 := by
    intro h
    have e := selectedV7250Left Z 0 b247 (h.trans (map_zero _).symm)
    have r : pair250 (0 : signed247 5) b247 = 0 := by
      refine (selectedV7250Pair _ _).unique (selectedV7250Pull _ _) ?_
      apply selectedV7231Ext
      intro s
      simp [pull246,aw242,selectedV7231Basis,win242]
    have j : pair250 Z b247 = prod245 v245 (pair250 b247 b247) := by
      have y := selectedV7251Assoc v251 b251 b251
      exact Atom251.base.inj y |>.2 |> eq_of_heq
    rw [r,map_zero,j,← selectedV7245Exchange,selectedV7245Times,← selectedV7245Step,
      selectedV7251ABase] at e
    have s := (step245 2).injective (e.trans (map_zero _).symm)
    have t := congrArg mid245 s
    rw [AddEquiv.apply_symm_apply,map_zero] at t
    exact one_ne_zero t
  let f := (period247 0).symm.trans be251
  have a : f (cls247 4 Z) = 1 := by
    have t : ∀ i : ZMod 2, i = 0 ∨ i = 1 := by decide
    exact (t _).resolve_left fun h => z (f.injective (h.trans (map_zero _).symm))
  have b : cls247 4 Z = cls247 4 (right250 (p := 1) (q := 4) b247 v245) := by
    apply f.injective
    rw [a,selectedV7250Periodic]
    change 1 = be251 ((period247 0).symm (period247 0 (cls247 0 b247)))
    rw [AddEquiv.symm_apply_apply,selectedV7251BOne]
  exact same251.twistEq (m := 5) (A := Z) (C' := right250 b247 v245) b

def bit251 (x : Form248) (h : x+x = 0) : ZMod 2 →+ Form248 where
  toFun z := if z = 0 then 0 else x
  map_zero' := if_pos rfl
  map_add' a b := by
    have t : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
    rcases t a with rfl|rfl <;> rcases t b with rfl|rfl <;>
      simp [h,show (1:ZMod 2)+1 = 0 by decide]

def axis251 (x : Form248) : ℤ →+ Form248 where
  toFun m := m • x
  map_zero' := zero_zsmul _
  map_add' _ _ := add_zsmul _ _ _

def ord251 : (m : ℕ) → H245 m →+ Form248
  | 0 => (axis251 1).comp low245.toAddMonoidHom
  | 1 => 0
  | 2 => (bit251 (b248^2) (by rw [sq,← add_mul,selectedV7248Relations.1,zero_mul])).comp mid245.toAddMonoidHom
  | 3 => 0
  | m+4 => {
    toFun := fun x => ord251 m ((step245 m).symm x) * v248
    map_zero' := by rw [map_zero,map_zero,zero_mul]
    map_add' := by intros; rw [map_add,map_add,add_mul] }

def tw251 : (m : ℕ) → Twist247 m →+ Form248
  | 0 => (bit251 b248 selectedV7248Relations.1).comp be251.toAddMonoidHom
  | 1 => (axis251 c248).comp cAxis248.toAddMonoidHom
  | 2 => 0
  | 3 => 0
  | m+4 => {
    toFun := fun x => tw251 m ((period247 m).symm x) * v248
    map_zero' := by rw [map_zero,map_zero,zero_mul]
    map_add' := by intros; rw [map_add,map_add,add_mul] }

def code251 : Atom251 → Form248
  | @base m F => ord251 m (class245 m F)
  | @twist 0 _ => 0
  | @twist (m+1) A => tw251 m (cls247 m A)

theorem selectedV7251Same {a b : Atom251} (h : same251 a b) : code251 a = code251 b := by
  cases h with
  | baseEq h => rw [code251,code251,h]
  | @twistEq m A C' h =>
    cases m with
    | zero => rfl
    | succ m => exact congrArg (tw251 m) h

theorem selectedV7251Z (m : ℤ) (a : Atom251) : code251 (scale251 m a) = m • code251 a := by
  cases a with
  | base => rw [scale251,code251,code251,map_zsmul,map_zsmul]
  | @twist j A =>
    cases j with
    | zero => simp [scale251,code251]
    | succ j => rw [scale251,code251,code251,map_zsmul,map_zsmul]

theorem selectedV7251Shift (x : Atom251) : code251 (x ⋆ v251) = code251 x * v248 := by
  cases x with
  | @base m F =>
    rw [v251,mul251,code251,code251,selectedV7245Times,← selectedV7245Step]
    change ord251 m ((step245 m).symm (step245 m _)) * v248 = _
    rw [AddEquiv.symm_apply_apply]
  | @twist j A =>
    cases j with
    | zero => simp [v251,mul251,code251,tw251]
    | succ j =>
      change tw251 (j+4) (cls247 (j+4) (right250 (p := j+1) (q := 4) A v245)) = _
      rw [selectedV7250Periodic]
      change tw251 j ((period247 j).symm (period247 j _)) * v248 = _
      rw [AddEquiv.symm_apply_apply]
      rfl

theorem selectedV7251Span (P : Atom251 → Prop)
    (u : P u251) (b : P b251) (c : P c251) (a : P a251)
    (replace : ∀ x y, same251 x y → P x → P y)
    (z : ∀ x, P (scale251 0 x))
    (scale : ∀ m x, P x → P (scale251 m x))
    (shift : ∀ x, P x → P (x ⋆ v251)) (x : Atom251) : P x := by
  have bit : ∀ i : ZMod 2, i = 0 ∨ i = 1 := by decide
  have pos (m : ℕ) (F : coc244 m) : P (base F) := by
    induction m using Nat.strong_induction_on with
    | h m ih =>
      match m with
      | 0 =>
        rw [selectedV7245Const F]
        exact scale _ _ u
      | 1 =>
        refine replace _ _ (.baseEq (F := (0:ℤ) • F) ?_) (z (base F))
        rw [map_zsmul,zero_smul,selectedV7245Odd 0]
      | 2 =>
        rcases bit (mid245 (class245 2 F)) with h|h
        · refine replace _ _ (.baseEq (F := (0:ℤ) • F) ?_) (z (base F))
          apply mid245.injective
          rw [map_zsmul,zero_smul,map_zero,h]
        refine replace _ _ (.baseEq (F := pair250 b247 b247) ?_) a
        apply mid245.injective
        rw [selectedV7251ABase,AddEquiv.apply_symm_apply,h]
      | 3 =>
        refine replace _ _ (.baseEq (F := (0:ℤ) • F) ?_) (z (base F))
        rw [map_zsmul,zero_smul,selectedV7245Odd 1]
      | m+4 =>
        obtain ⟨G,t⟩ := selectedV7245Surj m (class245 _ F)
        refine replace _ _ (.baseEq (F := prod245 G v245) ?_) (shift _ (ih m (by omega) G))
        rw [selectedV7245Times]
        exact t
  have neg (m : ℕ) (A : signed247 (m+1)) : P (twist A) := by
    induction m using Nat.strong_induction_on with
    | h m ih =>
      match m with
      | 0 =>
        rcases bit (be251 (cls247 0 A)) with h|h
        · refine replace _ _ (.twistEq (A := (0:ℤ) • A) ?_) (z (twist A))
          change cls247 0 _ = cls247 0 A
          apply be251.injective
          rw [map_zsmul,zero_smul,map_zero,h]
        refine replace _ _ (.twistEq (A := b247) ?_) b
        exact be251.injective (selectedV7251BOne.trans h.symm)
      | 1 =>
        let r := cAxis248 (cls247 1 A)
        refine replace _ _ (.twistEq (A := r • c247) ?_) (scale r _ c)
        change cls247 1 _ = cls247 1 A
        apply cAxis248.injective
        rw [map_zsmul,map_zsmul,selectedV7251COne,zsmul_eq_mul,Int.cast_id,mul_one]
      | 2 =>
        refine replace _ _ (.twistEq (A := (0:ℤ) • A) ?_) (z (twist A))
        exact (selectedV7247Third _).trans (selectedV7247Third _).symm
      | 3 =>
        refine replace _ _ (.twistEq (A := (0:ℤ) • A) ?_) (z (twist A))
        exact (selectedV7247Fourth _).trans (selectedV7247Fourth _).symm
      | m+4 =>
        obtain ⟨C',t⟩ := selectedV7247Onto m (cls247 (m+4) A)
        refine replace _ _ (.twistEq (A := right250 (p := m+1) (q := 4) C' v245) ?_)
          (shift _ (ih m (by omega) C'))
        change cls247 (m+4) (right250 (p := m+1) (q := 4) C' v245) = cls247 (m+4) A
        rw [selectedV7250Periodic,selectedV7247Period]
        exact t
  cases x with
  | base F => exact pos _ F
  | @twist j A =>
    cases j with
    | zero =>
      have e : (0:ℤ) • A = A := selectedV7247Zero _ |>.trans (selectedV7247Zero A).symm
      exact replace _ _ (.twistEq (A := (0:ℤ) • A) (by rw [e])) (z (twist A))
    | succ j => exact neg j A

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
#print axioms selectedV7251ABase
#print axioms selectedV7251CBase
#print axioms selectedV7251BOne
#print axioms selectedV7251COne
#print axioms selectedV7251VC
#print axioms selectedV7251VB
#print axioms selectedV7251Same
#print axioms selectedV7251Z
#print axioms selectedV7251Shift
#print axioms selectedV7251Span
end
end KUOS.Architecture.QiC60KanV7251
