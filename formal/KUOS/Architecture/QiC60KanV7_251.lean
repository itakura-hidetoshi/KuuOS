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
noncomputable def deg251 : Atom251 → ℕ
  | @base m _ => m
  | @twist m _ => m
noncomputable def parity251 : Atom251 → Bool
  | base _ => false
  | twist _ => true
noncomputable def eval251 (s : Sim231 U n) (x : ℕ → Index249 n) : Atom251 → ℤ
  | base F => win242 (pull246 F).val s x
  | twist A => win242 A.val s x
noncomputable def mul251 : Atom251 → Atom251 → Atom251
  | base F,base G => base (prod245 F G)
  | base F,twist A => twist (left250 F A)
  | twist A,base F => twist (right250 A F)
  | twist A,twist B' => base (pair250 A B')
noncomputable def scale251 (m : ℤ) : Atom251 → Atom251
  | base F => base (m • F)
  | twist A => twist (m • A)
local infixl:70 " ⋆ " => mul251
noncomputable def u251 := base one245
noncomputable def b251 := twist b247
noncomputable def c251 := twist c247
noncomputable def v251 := base v245
noncomputable def a251 := b251 ⋆ b251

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

noncomputable def be251 := selectedV7247One.some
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
  have t : cls247 5 ((4:ℤ) • left250 (p := 4) (q := 2) v245 c247) = cls247 5 ((4:ℤ) • right250 (p := 2) (q := 4) c247 v245) :=
    (r a).symm.trans (r b)
  let f := (selectedV7247Groups 1).2.1.some
  have u := congrArg f t
  rw [map_zsmul,map_zsmul,map_zsmul,map_zsmul,zsmul_eq_mul,zsmul_eq_mul] at u
  have w : (4:ℤ) * f (cls247 5 (left250 (p := 4) (q := 2) v245 c247)) =
      4 * f (cls247 5 (right250 (p := 2) (q := 4) c247 v245)) := by simpa using u
  exact same251.twistEq (m := 6) (A := left250 (p := 4) (q := 2) v245 c247) (C' := right250 (p := 2) (q := 4) c247 v245)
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

noncomputable def bit251 (x : Form248) (h : x+x = 0) : ZMod 2 →+ Form248 where
  toFun z := if z = 0 then 0 else x
  map_zero' := if_pos rfl
  map_add' a b := by
    have t : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
    rcases t a with rfl|rfl <;> rcases t b with rfl|rfl <;>
      simp [h,show (1:ZMod 2)+1 = 0 by decide]

noncomputable def axis251 (x : Form248) : ℤ →+ Form248 where
  toFun m := m • x
  map_zero' := zero_zsmul _
  map_add' _ _ := add_zsmul _ _ _

noncomputable def ord251 : (m : ℕ) → H245 m →+ Form248
  | 0 => (axis251 1).comp low245.toAddMonoidHom
  | 1 => 0
  | 2 => (bit251 (b248^2) (by rw [sq,← add_mul,selectedV7248Relations.1,zero_mul])).comp mid245.toAddMonoidHom
  | 3 => 0
  | m+4 => {
    toFun := fun x => ord251 m ((step245 m).symm x) * v248
    map_zero' := by rw [map_zero,map_zero,zero_mul]
    map_add' := by intros; rw [map_add,map_add,add_mul] }

noncomputable def tw251 : (m : ℕ) → Twist247 m →+ Form248
  | 0 => (bit251 b248 selectedV7248Relations.1).comp be251.toAddMonoidHom
  | 1 => (axis251 c248).comp cAxis248.toAddMonoidHom
  | 2 => 0
  | 3 => 0
  | m+4 => {
    toFun := fun x => tw251 m ((period247 m).symm x) * v248
    map_zero' := by rw [map_zero,map_zero,zero_mul]
    map_add' := by intros; rw [map_add,map_add,add_mul] }

noncomputable def code251 : Atom251 → Form248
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
        rw [map_zsmul,zero_zsmul,selectedV7245Odd 0 (class245 1 F)]
      | 2 =>
        rcases bit (mid245 (class245 2 F)) with h|h
        · refine replace _ _ (.baseEq (F := (0:ℤ) • F) ?_) (z (base F))
          apply mid245.injective
          rw [map_zsmul,zero_zsmul,map_zero,h]
        refine replace _ _ (.baseEq (F := pair250 b247 b247) ?_) a
        apply mid245.injective
        rw [selectedV7251ABase,AddEquiv.apply_symm_apply,h]
      | 3 =>
        refine replace _ _ (.baseEq (F := (0:ℤ) • F) ?_) (z (base F))
        rw [map_zsmul,zero_zsmul,selectedV7245Odd 1 (class245 3 F)]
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
          rw [map_zsmul,zero_zsmul,map_zero,h]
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

theorem selectedV7251U : code251 u251 = 1 := by
  have e : low245 (class245 0 one245) = 1 := by
    apply low245.symm.injective
    rw [AddEquiv.symm_apply_apply]
    exact (one_zsmul _).symm
  change low245 (class245 0 one245) • (1:Form248) = 1
  rw [e,one_smul]

theorem selectedV7251B : code251 b251 = b248 := by
  change bit251 b248 selectedV7248Relations.1 (be251 (cls247 0 b247)) = _
  rw [selectedV7251BOne]
  rfl

theorem selectedV7251C : code251 c251 = c248 := by
  change cAxis248 (cls247 1 c247) • c248 = _
  rw [selectedV7251COne,one_smul]

theorem selectedV7251A : code251 a251 = b248^2 := by
  change ord251 2 (class245 2 (pair250 b247 b247)) = _
  rw [selectedV7251ABase]
  change (if mid245 (mid245.symm 1) = 0 then 0 else b248^2) = _
  rw [AddEquiv.apply_symm_apply,if_neg one_ne_zero]

theorem selectedV7251V : code251 v251 = v248 := by
  have t := selectedV7251Shift u251
  rwa [(selectedV7251Unit _).1,selectedV7251U,one_mul] at t

noncomputable def good251 (x y : Atom251) := code251 (x ⋆ y) = code251 x * code251 y

theorem selectedV7251Right (y : Atom251) (e : same251 (v251 ⋆ y) (y ⋆ v251))
    (b : good251 b251 y) (c : good251 c251 y) (a : good251 a251 y) (x : Atom251) :
    good251 x y := by
  refine selectedV7251Span (fun t => good251 t y) ?_ b c a ?_ ?_ ?_ ?_ x
  · change good251 u251 y
    rw [good251,(selectedV7251Unit _).1,selectedV7251U,one_mul]
  · intro t w h g
    unfold good251 at g ⊢
    rw [← selectedV7251Same (selectedV7251Replace _ _ h y).1,← selectedV7251Same h,g]
  · intro t
    rw [good251,(selectedV7251Scale _ _ _).1,selectedV7251Z,selectedV7251Z,zero_zsmul,zero_zsmul,zero_mul]
  · intro m t g
    unfold good251 at g ⊢
    rw [(selectedV7251Scale _ _ _).1,selectedV7251Z,selectedV7251Z,g,smul_mul_assoc]
  intro t g
  unfold good251 at g ⊢
  rw [selectedV7251Assoc,selectedV7251Same (selectedV7251Replace _ _ e t).2,
    ← selectedV7251Assoc,selectedV7251Shift,selectedV7251Shift,g,mul_right_comm]

theorem selectedV7251Product (x y : Atom251) : good251 x y := by
  have bc : good251 b251 c251 := by
    rw [good251,selectedV7251B,selectedV7251C,selectedV7248Relations.2.2.2.1]
    rfl
  have cb : good251 c251 b251 := by
    rw [good251,selectedV7251B,selectedV7251C,mul_comm,selectedV7248Relations.2.2.2.1]
    rfl
  have bb : good251 b251 b251 := by
    rw [good251,selectedV7251B,← sq]
    exact selectedV7251A
  have cc : good251 c251 c251 := by
    rw [good251,selectedV7251Same selectedV7251CBase,selectedV7251Z,selectedV7251V,
      selectedV7251C,← sq,selectedV7248Relations.2.2.2.2]
    rw [zsmul_eq_mul]
    push_cast
    ring
  have ab : good251 a251 b251 := by
    rw [good251,selectedV7251A,selectedV7251B,← pow_succ,selectedV7248Relations.2.2.1]
    rfl
  have ac : good251 a251 c251 := by
    rw [good251,selectedV7251A,selectedV7251C,sq,mul_assoc,selectedV7248Relations.2.2.2.1,mul_zero]
    have h : same251 (b251 ⋆ c251) (scale251 0 (b251 ⋆ c251)) := by
      apply same251.baseEq (m := 3) (F := pair250 b247 c247) (G := (0:ℤ) • pair250 b247 c247)
      exact (selectedV7245Odd 1 _).trans (selectedV7245Odd 1 _).symm
    rw [a251,selectedV7251Assoc,selectedV7251Same (selectedV7251Replace _ _ h b251).2,
      (selectedV7251Scale _ _ _).2,selectedV7251Z,zero_zsmul]
  have r := selectedV7251Right b251 selectedV7251VB bb cb ab
  have s := selectedV7251Right c251 selectedV7251VC bc cc ac
  refine selectedV7251Span (good251 x) ?_ (r x) (s x) ?_ ?_ ?_ ?_ ?_ y
  · rw [good251,(selectedV7251Unit _).2,selectedV7251U,mul_one]
  · unfold good251 at r bb ⊢
    rw [a251,← selectedV7251Assoc,r,r,bb,mul_assoc]
  · intro t w h g
    unfold good251 at g ⊢
    rw [← selectedV7251Same (selectedV7251Replace _ _ h x).2,← selectedV7251Same h,g]
  · intro t
    rw [good251,(selectedV7251Scale _ _ _).2,selectedV7251Z,selectedV7251Z,zero_zsmul,zero_zsmul,mul_zero]
  · intro m t g
    unfold good251 at g ⊢
    rw [(selectedV7251Scale _ _ _).2,selectedV7251Z,selectedV7251Z,g,mul_smul_comm]
  intro t g
  unfold good251 at g ⊢
  rw [← selectedV7251Assoc,selectedV7251Shift,selectedV7251Shift,g,mul_assoc]

noncomputable def sum251 : List Atom251 → Form248
  | [] => 0
  | a::l => code251 a + sum251 l

noncomputable def cross251 (l t : List Atom251) := l.flatMap (fun x => t.map (mul251 x))

theorem selectedV7251Append (x y : List Atom251) :
    sum251 (x ++ y) = sum251 x + sum251 y := by
  induction x with
  | nil => simp [sum251]
  | cons a x ih => rw [List.cons_append,sum251,sum251,ih,add_assoc]

theorem selectedV7251Cross (x y : List Atom251) :
    sum251 (cross251 x y) = sum251 x * sum251 y := by
  have r (a : Atom251) (l : List Atom251) : sum251 (l.map (mul251 a)) = code251 a * sum251 l := by
    induction l with
    | nil => simp [sum251]
    | cons b l ih =>
      have g := selectedV7251Product a b
      unfold good251 at g
      rw [List.map_cons,sum251,sum251,g,ih,mul_add]
  induction x with
  | nil => simp [cross251,sum251]
  | cons a x ih =>
    rw [show cross251 (a::x) y = y.map (mul251 a) ++ cross251 x y from rfl,
      selectedV7251Append,r,ih,sum251,add_mul]

theorem selectedV7251Onto : Function.Surjective sum251 := by
  let R := Set.range sum251
  have single (a : Atom251) : code251 a ∈ R := ⟨[a],by rw [sum251,sum251,add_zero]⟩
  have plus {a b : Form248} (h : a ∈ R) (g : b ∈ R) : a+b ∈ R := by
    obtain ⟨x,rfl⟩ := h
    obtain ⟨y,rfl⟩ := g
    exact ⟨x++y,selectedV7251Append _ _⟩
  have times {a b : Form248} (h : a ∈ R) (g : b ∈ R) : a*b ∈ R := by
    obtain ⟨x,rfl⟩ := h
    obtain ⟨y,rfl⟩ := g
    exact ⟨cross251 x y,selectedV7251Cross _ _⟩
  have pow (m : ℕ) : v248^m ∈ R := by
    induction m with
    | zero => rw [pow_zero,← selectedV7251U]; exact single _
    | succ m ih => rw [pow_succ]; exact times ih (selectedV7251V ▸ single v251)
  have scal (f : P248) : scal248 f ∈ R := by
    induction f using Polynomial.induction_on' with
    | add f g a b => rw [map_add]; exact plus a b
    | monomial n m =>
      rw [← Polynomial.C_mul_X_pow_eq_monomial,
        show Polynomial.C m = (m:P248) from map_intCast Polynomial.C m,
        map_mul,map_intCast,map_pow,show scal248 Polynomial.X = v248 from rfl]
      apply times _ (pow n)
      have e := single (scale251 m u251)
      rw [selectedV7251Z,selectedV7251U,zsmul_eq_mul,mul_one] at e
      exact e
  intro f
  obtain ⟨w,x,y,z,rfl⟩ := selectedV7248Normal f
  exact plus (plus (plus (scal w) (times (scal x) (selectedV7251B ▸ single b251)))
    (times (scal y) (selectedV7251A ▸ single a251))) (times (scal z) (selectedV7251C ▸ single c251))

structure Mixed251 where
  components : total250

noncomputable def equivalence251 : Mixed251 ≃ Form248 :=
  (show Mixed251 ≃ total250 from ⟨Mixed251.components,Mixed251.mk,fun _ => rfl,fun _ => rfl⟩).trans
    blocks250.symm.toEquiv

noncomputable def realize251 (l : List Atom251) : Mixed251 := ⟨blocks250 (sum251 l)⟩

theorem selectedV7251Realize (l : List Atom251) : equivalence251 (realize251 l) = sum251 l :=
  blocks250.symm_apply_apply _

theorem selectedV7251Represent : Function.Surjective realize251 := by
  intro x
  obtain ⟨l,h⟩ := selectedV7251Onto (equivalence251 x)
  exact ⟨l,equivalence251.injective ((selectedV7251Realize l).trans h)⟩

theorem selectedV7251Independent (a b c d : List Atom251)
    (h : realize251 a = realize251 c) (g : realize251 b = realize251 d) :
    realize251 (cross251 a b) = realize251 (cross251 c d) := by
  apply equivalence251.injective
  rw [selectedV7251Realize,selectedV7251Realize,selectedV7251Cross,selectedV7251Cross,
    ← selectedV7251Realize a,← selectedV7251Realize b,h,g,selectedV7251Realize,selectedV7251Realize]

noncomputable def choose251 (x : Mixed251) := (selectedV7251Represent x).choose
noncomputable def cup251 (x y : Mixed251) := realize251 (cross251 (choose251 x) (choose251 y))

theorem selectedV7251Descent (a b : List Atom251) :
    cup251 (realize251 a) (realize251 b) = realize251 (cross251 a b) :=
  selectedV7251Independent _ _ _ _ (selectedV7251Represent _).choose_spec
    (selectedV7251Represent _).choose_spec

theorem selectedV7251Multiply (x y : Mixed251) :
    equivalence251 (cup251 x y) = equivalence251 x * equivalence251 y := by
  obtain ⟨a,rfl⟩ := selectedV7251Represent x
  obtain ⟨b,rfl⟩ := selectedV7251Represent y
  rw [selectedV7251Descent,selectedV7251Realize,selectedV7251Cross,
    selectedV7251Realize,selectedV7251Realize]

theorem selectedV7251Laws (x y z : Mixed251) :
    cup251 (cup251 x y) z = cup251 x (cup251 y z) ∧ cup251 x y = cup251 y x ∧
    cup251 (realize251 [u251]) x = x ∧ cup251 x (realize251 [u251]) = x := by
  refine ⟨?_,?_,?_,?_⟩ <;> apply equivalence251.injective <;>
    simp only [selectedV7251Multiply,selectedV7251Realize,sum251,selectedV7251U,
      add_zero,one_mul,mul_comm]
  ac_rfl

instance : CommRing Mixed251 := equivalence251.commRing
noncomputable def ring251 : Mixed251 ≃+* Form248 := equivalence251.ringEquiv

theorem selectedV7251Ring :
    ∃ e : Mixed251 ≃+* Form248, (∀ l, e (realize251 l) = sum251 l) ∧
      (∀ x y, x*y = cup251 x y) ∧ (∀ x y : Mixed251, (x+y).components = x.components + y.components) := by
  refine ⟨ring251,selectedV7251Realize,?_,?_⟩
  · intro x y
    apply ring251.injective
    rw [map_mul]
    exact (selectedV7251Multiply x y).symm
  intro x y
  apply blocks250.symm.injective
  rw [map_add]
  exact map_add ring251 x y

section Geometry
noncomputable def visible251 : List Bool → (ℕ → ℝ) → List Bool
  | [],_ => []
  | a::l,w => let t := visible251 l (fun i => w (i+1))
              if 0 < w 0 then a::t else t

theorem selectedV7251Face (l : List Bool) (w : ℕ → ℝ) : below248 (visible251 l w) l := by
  induction l generalizing w with
  | nil => exact .same _
  | cons a l ih =>
    simp only [visible251]
    split
    · exact .keep _ (ih _)
    · exact .trans (ih _) (.drop _ _)

theorem selectedV7251Interior (l : List Bool) (w : ℕ → ℝ) (h : ∀ i, 0 < w i) :
    visible251 l w = l := by
  induction l generalizing w with
  | nil => rfl
  | cons a l ih => rw [visible251,if_pos (h 0),ih _ (fun i => h (i+1))]

noncomputable def center251 (m : ℕ) : D m :=
  ⟨fun _ => ((m:ℝ)+1)⁻¹,by
    constructor
    · intro i; positivity
    · simp [nsmul_eq_mul,mul_inv_cancel₀ (by positivity : (m:ℝ)+1 ≠ 0)]⟩

noncomputable def cell251 (p m : ℕ) (b : ℕ → Bool) :=
  ∀ t : D m, skeleton248 p (visible251 (trace249 (m+1) b) (fun i => t.val (ix242 m i)))

theorem selectedV7251Cell (p m : ℕ) (b : ℕ → Bool) :
    cell251 p m b ↔ skeleton248 p (trace249 (m+1) b) := by
  constructor
  · intro h
    have e := h (center251 m)
    rw [selectedV7251Interior _ _ (by intro i; change 0 < ((m:ℝ)+1)⁻¹; positivity)] at e
    exact e
  intro h t
  exact selectedV7248Skeleton p (selectedV7251Face _ _) h

theorem selectedV7251TraceEq {A : Type} (m : ℕ) (x y : ℕ → A) (h : ∀ i, i < m → x i = y i) :
    trace249 m x = trace249 m y := by
  induction m generalizing x y with
  | zero => rfl
  | succ m ih =>
    rw [trace249,trace249,h 0 (by omega),ih _ (fun i => y (i+1)) (fun i a => h (i+1) (by omega))]

theorem selectedV7251List {A : Type} (a : A) (l : List A) :
    trace249 l.length (read249 a l) = l := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    change x :: trace249 l.length (read249 a l) = x::l
    rw [ih]

variable (k : ℤ)
noncomputable def singular251 (f : charts250 k) (m : ℕ) (s : Sim231 U m) (b : ℕ → Bool) :=
  f.val m s (sample250 m b)

theorem selectedV7251Pullback (f : charts250 k) (s : Sim231 U n)
    (x : ℕ → Bool × Index249 n) (m : ℕ) :
    f.val n s (trace249 (m+1) x) =
      singular251 k f m (pack242 s (fun j => (x j.val).2)) (fun i => (x i).1) := by
  rw [singular251,← selectedV7250Restriction,sample250,selectedV7250MapTrace]
  apply congrArg (f.val n s)
  apply selectedV7251TraceEq
  intro i h
  simp [ix242,min_eq_left (by omega : i ≤ m)]

noncomputable def vanishes251 (i : ℤ) (f : charts250 k) :=
  ∀ (m : ℕ) (s : Sim231 U m) (b : ℕ → Bool) (p : ℕ), (p:ℤ) < i →
    cell251 p m b → singular251 k f m s b = 0

theorem selectedV7251Layer (i : ℤ) (f : charts250 k) :
    vanishes251 k i f ↔ f ∈ (tower250 k).level i := by
  constructor
  · intro a n s p h l t
    cases l with
    | nil => exact f.property.2 n s
    | cons z l =>
      have e : trace249 (l.length+1) (read249 z (z::l)) = z::l := selectedV7251List z (z::l)
      rw [← e,selectedV7251Pullback]
      apply a _ _ _ p h
      rw [selectedV7251Cell]
      rw [← e,selectedV7250MapTrace] at t
      exact t
  intro a m s b p h t
  apply a m s p h
  rw [sample250,selectedV7250MapTrace]
  exact (selectedV7251Cell _ _ _).mp t

end Geometry

section Relative
variable (k : ℤ)
abbrev Values251 := ∀ m : ℕ, Sim231 U m → (ℕ → Bool) → ℤ
noncomputable def sections251 : AddSubgroup Values251 where
  carrier := {F |
    (∀ m s b c, trace249 (m+1) b = trace249 (m+1) c → F m s b = F m s c) ∧
    ∀ m s b, F m (deck233.hom.comp s) (Bool.not ∘ b) = k * F m s b}
  zero_mem' := ⟨fun _ _ _ _ _ => rfl,fun _ _ _ => (mul_zero k).symm⟩
  add_mem' := by
    rintro f g ⟨h,a⟩ ⟨e,b⟩
    constructor
    · intro m s u v t
      exact congrArg₂ (· + ·) (h m s u v t) (e m s u v t)
    intro m s u
    exact (congrArg₂ (· + ·) (a m s u) (b m s u)).trans (mul_add _ _ _).symm
  neg_mem' := by
    rintro f ⟨h,a⟩
    exact ⟨fun m s u v t => congrArg Neg.neg (h m s u v t),
      fun m s u => (congrArg Neg.neg (a m s u)).trans (mul_neg _ _).symm⟩

noncomputable def readout251 : charts250 k →+ sections251 k where
  toFun f := ⟨singular251 k f,by
    constructor
    · intro m s b c e
      have z (i : ℕ) (a : i < m+1) : b i = c i := by
        rw [← selectedV7249Read false _ b i a,← selectedV7249Read false _ c i a,e]
      unfold singular251 sample250
      apply congrArg (f.val m s)
      exact selectedV7251TraceEq _ _ _ fun i a => Prod.ext (z i a) rfl
    intro m s b
    have a := selectedV7250Deck k f s (sample250 m b)
    rw [sample250,selectedV7250MapTrace] at a
    exact a⟩
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7251Inject : Function.Injective (readout251 k) := by
  intro f g e
  have z : singular251 k f = singular251 k g := congrArg Subtype.val e
  apply Subtype.ext
  funext n s l
  cases l with
  | nil => exact (f.property.2 n s).trans (g.property.2 n s).symm
  | cons a l =>
    have t : trace249 (l.length+1) (read249 a (a::l)) = a::l := selectedV7251List a (a::l)
    rw [← t,selectedV7251Pullback,selectedV7251Pullback,z]

noncomputable def raw251 (F : sections251 k) (m : ℕ) (l : List Bool) : Co242 m :=
  extend231 (X := U) fun s => if l.length = m+1 then F.val m s (read249 false l) else 0

theorem selectedV7251Raw (F : sections251 k) (m : ℕ) (l : List Bool) :
    turn243 (raw251 k F m (l.map Bool.not)) = k • raw251 k F m l := by
  apply selectedV7231Ext
  intro s
  simp only [turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis,raw251,
    AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,List.length_map]
  split
  · rename_i h
    refine Eq.trans ?_ (F.property.2 m s (read249 false l))
    apply F.property.1
    apply selectedV7251TraceEq
    intro i a
    exact selectedV7250ReadMap _ _ _ _ i (by omega)
  rw [mul_zero]

noncomputable def restore251 (F : sections251 k) : charts250 k := by
  let r := fun m => realize250 k (raw251 k F m) (selectedV7251Raw k F m)
  refine ⟨fun n s l => (r (l.length-1)).val n s l,?_,fun n s => (r 0).property.2 n s⟩
  intro m n s t u v j a l
  simp only [List.length_map]
  exact (r (l.length-1)).property.1 a l

theorem selectedV7251Restore (F : sections251 k) : readout251 k (restore251 k F) = F := by
  apply Subtype.ext
  funext m s b
  let r := fun j => realize250 k (raw251 k F j) (selectedV7251Raw k F j)
  change (r ((sample250 m b).length-1)).val m s (sample250 m b) = F.val m s b
  rw [show (sample250 m b).length = m+1 from selectedV7250Trace _ _,Nat.add_sub_cancel]
  unfold r
  rw [selectedV7250Evaluate,raw251,selectedV7231Basis,if_pos (selectedV7250Trace _ _)]
  exact F.property.1 _ _ _ _ (selectedV7251TraceEq _ _ _ (selectedV7249Read _ _ _))

noncomputable def compare251 : charts250 k ≃+ sections251 k :=
  AddEquiv.ofBijective (readout251 k) ⟨selectedV7251Inject k,
    fun F => ⟨_,selectedV7251Restore k F⟩⟩

noncomputable def relative251 (i : ℤ) : AddSubgroup (sections251 k) where
  carrier := {F | ∀ m s b (p : ℕ), (p:ℤ) < i → cell251 p m b → F.val m s b = 0}
  zero_mem' := by intro m s b p h a; rfl
  add_mem' := by
    intro F G h a m s b p t u
    change F.val m s b + G.val m s b = 0
    rw [h m s b p t u,a m s b p t u,add_zero]
  neg_mem' := by
    intro F h m s b p t u
    change -F.val m s b = 0
    rw [h m s b p t u,neg_zero]

theorem selectedV7251Relative (i : ℤ) (F : sections251 k) :
    F ∈ relative251 k i ↔ (compare251 k).symm F ∈ (tower250 k).level i := by
  rw [← selectedV7251Layer]
  change _ ↔ compare251 k ((compare251 k).symm F) ∈ relative251 k i
  rw [AddEquiv.apply_symm_apply]

noncomputable def singularTower251 : Tower245 (sections251 k) where
  level := relative251 k
  lower := by
    intro i j e f h m s b p a
    exact h m s b p (lt_of_lt_of_le a e)
  delta := (compare251 k).toAddMonoidHom.comp
    ((tower250 k).delta.comp (compare251 k).symm.toAddMonoidHom)
  square := by
    intro x
    simp only [AddMonoidHom.comp_apply,AddEquiv.coe_toAddMonoidHom,
      AddEquiv.symm_apply_apply,(tower250 k).square,map_zero]
  preserves := by
    intro i x h
    rw [selectedV7251Relative] at h ⊢
    simp only [AddMonoidHom.comp_apply,AddEquiv.coe_toAddMonoidHom,AddEquiv.symm_apply_apply]
    exact (tower250 k).preserves _ _ h

theorem selectedV7251Boundary (F : sections251 k) (s : Sim231 U (n+1)) (b : ℕ → Bool) :
    ((singularTower251 k).delta F).val (n+1) s b =
      alt242 (n+2) (fun i => F.val n
        (pack242 s (fun j : Index249 n => ix242 (n+1) (skip242 i j.val))) (b ∘ skip242 i)) := by
  obtain ⟨f,rfl⟩ := (compare251 k).surjective F
  change (compare251 k ((tower250 k).delta ((compare251 k).symm (compare251 k f)))).val _ _ _ = _
  rw [AddEquiv.symm_apply_apply]
  change faces248 (f.val (n+1) s) (sample250 (n+1) b) = _
  rw [sample250,selectedV7249Alt]
  apply selectedV7242Eq
  intro i _
  exact selectedV7251Pullback k f s _ n

noncomputable def toCharts251 : FilterMap245 (singularTower251 k) (tower250 k) where
  f := (compare251 k).symm.toAddMonoidHom
  levels := fun i x h => (selectedV7251Relative _ i x).mp h
  chain := fun _ => (compare251 k).symm_apply_apply _

noncomputable def fromCharts251 : FilterMap245 (tower250 k) (singularTower251 k) where
  f := (compare251 k).toAddMonoidHom
  levels := fun i x h => (selectedV7251Layer _ i x).mpr h
  chain := by
    intro x
    change compare251 k _ = compare251 k ((tower250 k).delta ((compare251 k).symm (compare251 k x)))
    rw [AddEquiv.symm_apply_apply]

theorem selectedV7251Inverse {M N : Type} [AddCommGroup M] [AddCommGroup N]
    {S : Tower245 M} {T : Tower245 N} (F : FilterMap245 S T) (G : FilterMap245 T S)
    (h : ∀ x, G.f (F.f x) = x) : retract245 F G := by
  refine ⟨0,fun i x _ => (S.level i).zero_mem,?_⟩
  intro x
  simp [h]

theorem selectedV7251SectionPages (r : ℕ) (i : ℤ) :
    Function.Bijective (pageMap245 (toCharts251 k) r i) := by
  have h := selectedV7251Inverse (toCharts251 k) (fromCharts251 k) (compare251 k).apply_symm_apply
  have g := selectedV7251Inverse (fromCharts251 k) (toCharts251 k) (compare251 k).symm_apply_apply
  exact ⟨Function.LeftInverse.injective (selectedV7245Retract _ _ h r i),
    Function.RightInverse.surjective (selectedV7245Retract _ _ g r i)⟩

noncomputable def comparison251 : FilterMap245 (singularTower251 k) (image250 (double250 k)) where
  f := (project250 (double250 k)).f.comp (toCharts251 k).f
  levels := fun i x h => (project250 (double250 k)).levels i _ ((toCharts251 k).levels i x h)
  chain := by
    intro x
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,(toCharts251 k).chain,
      (project250 (double250 k)).chain]

theorem selectedV7251Initial (i : ℤ) :
    Function.Bijective (pageMap245 (comparison251 k) 0 i) := by
  have e : (pageMap245 (comparison251 k) 0 i : Page245 (singularTower251 k) 0 i → _) =
      (pageMap245 (project250 (double250 k)) 0 i) ∘ (pageMap245 (toCharts251 k) 0 i) := by
    funext x
    obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 (singularTower251 k) 0 i) x
    rfl
  rw [e]
  exact (selectedV7250DoubleInitial k i).comp (selectedV7251SectionPages k 0 i)

theorem selectedV7251Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (singularTower251 k) r i ≃+ Page245 (image250 (double250 k)) r i,
      (∀ i x, e i x = pageMap245 (comparison251 k) r i x) ∧
      ∀ i x, pageD245 (image250 (double250 k)) r i (e i x) =
        e (i+r+1) (pageD245 (singularTower251 k) r i x) :=
  selectedV7246Comparison _ 0 (selectedV7251Initial k) r (Nat.zero_le _)
end Relative

section Coordinates
noncomputable def digits251 (j : ℕ) : Form248 →+ Digit248 where
  toFun := fun x => block248 j (decode248 x j)
  map_zero' := by
    change block248 j ((blocks250 0).val j) = 0
    rw [map_zero]
    exact map_zero _
  map_add' := by intro x y; rw [selectedV7248Read,map_add]

theorem selectedV7251Digits (j : ℕ) (x : Form248) : digits251 j x = digit248 x j :=
  (block248 j).apply_symm_apply _

noncomputable def block251 (k : ℕ) (x : Block248 k) : Form248 :=
  ord251 (4*k) x.1.1 + ord251 (4*k+2) x.1.2 +
    tw251 (4*k) x.2.1 + tw251 (4*k+1) x.2.2

theorem selectedV7251Bottom (x : Block248 0) (j : ℕ) :
    digits251 j (block251 0 x) = if j = 0 then block248 0 x else 0 := by
  let r := low245 x.1.1
  let s := mid245 x.1.2
  let t := be251 x.2.1
  let w := cAxis248 x.2.2
  change digits251 j (r • (1:Form248) + (if s = 0 then 0 else b248^2) +
    (if t = 0 then 0 else b248) + w • c248) = if j = 0 then ((r,s),t,w) else 0
  have bit : ∀ i : ZMod 2, i = 0 ∨ i = 1 := by decide
  have one : (1 : Form248) = ⟨1,0,0,0⟩ := rfl
  rcases bit s with h|h <;> rcases bit t with g|g <;>
    simp only [h,g,selectedV7248Relations.2.1,map_add,map_zsmul] <;>
    cases j <;>
    simp [Polynomial.coeff_one,selectedV7251Digits,one,digit248,a248,b248,c248,
      show (0:Form248) = ⟨0,0,0,0⟩ from rfl]

theorem selectedV7251DigitShift (x : Form248) (j : ℕ) :
    digits251 (j+1) (x*v248) = digits251 j x := by
  change block248 (j+1) (decode248 (x*v248) (j+1)) = block248 j (decode248 x j)
  rw [selectedV7248Period]
  exact selectedV7248Shift j (decode248 x j)

theorem selectedV7251DigitZero (x : Form248) :
    digits251 0 (x*v248) = 0 := by
  have a : x*v248 = Form248.mk (x.scalar*Polynomial.X) (x.odd*Polynomial.X)
      (x.square*Polynomial.X) (x.even*Polynomial.X) := by
    change times248 x v248 = _
    simp [times248,v248,mod248,mul_comm]
  rw [selectedV7251Digits,a]
  simp [digit248]

theorem selectedV7251Coordinate (k : ℕ) (x : Block248 k) (j : ℕ) :
    digits251 j (block251 k x) = if j = k then block248 k x else 0 := by
  induction k generalizing j with
  | zero => exact selectedV7251Bottom x j
  | succ k ih =>
    let y : Block248 k := (((step245 (4*k)).symm x.1.1,(step245 (4*k+2)).symm x.1.2),
      (period247 (4*k)).symm x.2.1,(period247 (4*k+1)).symm x.2.2)
    have e : block251 (k+1) x = block251 k y * v248 := by
      unfold block251
      rw [add_mul,add_mul,add_mul]
      rfl
    rw [e]
    cases j with
    | zero => rw [selectedV7251DigitZero,if_neg (Nat.zero_ne_add_one _)]
    | succ j =>
      rw [selectedV7251DigitShift,ih]
      by_cases h : j = k
      · rw [if_pos h,if_pos (congrArg Nat.succ h)]
        rfl
      rw [if_neg h,if_neg (by omega : j+1 ≠ k+1)]

theorem selectedV7251Block (k : ℕ) (x : Block248 k) :
    (blocks250 (block251 k x)).val k = x ∧
      ∀ j, j ≠ k → (blocks250 (block251 k x)).val j = 0 := by
  constructor
  · apply (block248 k).injective
    change digits251 k (block251 k x) = block248 k x
    rw [selectedV7251Coordinate,if_pos rfl]
  intro j h
  apply (block248 j).injective
  change digits251 j (block251 k x) = block248 j 0
  rw [selectedV7251Coordinate,if_neg h,map_zero]
end Coordinates

section Polygons
noncomputable def skip251 (a p t : ℕ) := if t ≤ a then t else t+p
def innerIndex251 (a : Fin (q+1)) (i : Fin (p+2)) : Fin (p+q+2) :=
  ⟨a.val+i.val,by omega⟩
def outerIndex251 (a : Fin (q+1)) (i : Fin (q+2)) : Fin (p+q+2) :=
  ⟨skip251 a.val p i.val,by unfold skip251; split <;> omega⟩

theorem selectedV7251Outer (a p x y : ℕ) :
    skip251 a p x < skip251 a p y ↔ x < y := by
  unfold skip251
  split_ifs <;> omega

theorem selectedV7251Nested (a p b r t : ℕ) (h : b ≤ p) :
    skip251 (a+b) r (skip251 a p t) = skip251 a (p+r) t ∧
    skip251 (a+b) r (a+t) = a + skip251 b r t := by
  unfold skip251
  split_ifs <;> omega

theorem selectedV7251Disjoint (a p b r t : ℕ) (h : a < b) :
    skip251 (p+b) r (skip251 a p t) = skip251 a p (skip251 b r t) := by
  unfold skip251
  split_ifs <;> omega

def chordMap251 {m n : ℕ} (f : Fin (m+2) → Fin (n+2)) (j : Chord248 m) :
    Chord248 n := (f j.1,f j.2)

theorem selectedV7251Crossing {m n : ℕ} (f : Fin (m+2) → Fin (n+2))
    (h : StrictMono f) (i j : Chord248 m) :
    interlace248 (chordMap251 f i) (chordMap251 f j) ↔ interlace248 i j := by
  simp only [interlace248,chordMap251,h.lt_iff_lt]

def seam251 (a : Fin (q+1)) (p : ℕ) : Chord248 (p+q) :=
  (⟨a.val,by omega⟩,⟨a.val+p+1,by omega⟩)

theorem selectedV7251InnerProper (a : Fin (q+1)) (i : Chord248 p) :
    proper248 i ↔ proper248 (chordMap251 (innerIndex251 a) i) ∧
      chordMap251 (innerIndex251 a) i ≠ seam251 a p := by
  simp only [proper248,chordMap251,innerIndex251,seam251,ne_eq,Prod.mk.injEq,Fin.mk.injEq]
  omega

theorem selectedV7251OuterProper (a : Fin (q+1)) (p : ℕ) (i : Chord248 q) :
    proper248 i ↔ proper248 (chordMap251 (outerIndex251 (p := p) a) i) ∧
      chordMap251 (outerIndex251 (p := p) a) i ≠ seam251 a p := by
  simp only [proper248,chordMap251,outerIndex251,seam251,ne_eq,Prod.mk.injEq,Fin.mk.injEq,skip251]
  split_ifs <;> omega

def restrictMetric251 {m n : ℕ} (f : Fin (m+2) → Fin (n+2)) (h : StrictMono f)
    (w : Metric248 n) (t : ∀ i, w.val (chordMap251 f i) ≠ 0 → proper248 i) :
    Metric248 m :=
  ⟨fun i => w.val (chordMap251 f i),t,fun i j a b e =>
    w.property.2 _ _ a b ((selectedV7251Crossing f h i j).mpr e)⟩

def split251 (a : Fin (q+1)) (w : facet249 (seam251 a p)) :
    Metric248 p × Metric248 q := by
  let x := detach249 _ w
  have t (j) (h : x.val.val j ≠ 0) : proper248 j ∧ j ≠ seam251 a p :=
    ⟨x.val.property.1 _ h,fun e => h (e.symm ▸ x.property.2)⟩
  exact (restrictMetric251 (innerIndex251 a)
      (by intro i j e; change a.val+i.val < a.val+j.val; omega) x.val
      (fun i h => (selectedV7251InnerProper a i).mpr (t _ h)),
    restrictMetric251 (outerIndex251 (p := p) a)
      (fun i j e => (selectedV7251Outer _ _ _ _).mpr e) x.val
      (fun i h => (selectedV7251OuterProper a p i).mpr (t _ h)))
end Polygons

section BaseCells
/- Homogeneous C₂ bars with zero coordinates removed before passing to the
   quotient.  Adjacent equal labels are joined and the deck flip is global. -/
abbrev Word251 := List (Bool × ℝ)
inductive Move251 : Word251 → Word251 → Prop where
  | join (l : Word251) (a : Bool) (x y : ℝ) (t : Word251) :
      Move251 (l ++ (a,x)::(a,y)::t) (l ++ (a,x+y)::t)
  | flip (l : Word251) : Move251 (l.map (Prod.map Bool.not id)) l

abbrev Bar251 := Quot Move251
noncomputable def point251 (l : Word251) := Quot.mk Move251 l

theorem selectedV7251PrefixOrder (l : List Bool) {x y : List Bool} (e : below248 x y) :
    below248 (l ++ x) (l ++ y) := by
  induction l with
  | nil => exact e
  | cons a l ih => exact .keep _ ih

noncomputable def skeletal251 (p : ℕ) : Bar251 → Prop :=
  Quot.lift (fun l : Word251 => skeleton248 p (l.map Prod.fst)) (by
    intro x y h
    apply propext
    cases h with
    | join l a r s t =>
      simp only [List.map_append,List.map_cons]
      exact ⟨selectedV7248Skeleton p (selectedV7251PrefixOrder _ (.drop a (a::t.map Prod.fst))),
        selectedV7248Skeleton p (selectedV7251PrefixOrder _ (.repeatHead a (t.map Prod.fst)))⟩
    | flip =>
      have a (l : Word251) : (l.map (Prod.map Bool.not id)).map Prod.fst = (l.map Prod.fst).map Bool.not := by
        simp only [List.map_map]; rfl
      exact (iff_of_eq (congrArg (skeleton248 p) (a y))).trans
        (selectedV7249Skeleton p (y.map Prod.fst)))

theorem selectedV7251Compress (a : Bool) (x : ℝ) (l : Word251) :
    ∃ y : ℝ, ∃ t : Word251, t.length = variation248 a (l.map Prod.fst) ∧
      ∀ u : Word251, point251 (u ++ (a,x)::l) = point251 (u ++ (a,y)::t) := by
  induction l generalizing a x with
  | nil => exact ⟨x,[],rfl,fun _ => rfl⟩
  | cons z l ih =>
    obtain ⟨b,r⟩ := z
    by_cases h : a = b
    · subst b
      obtain ⟨y,t,e,g⟩ := ih a (x+r)
      refine ⟨y,t,by simp [variation248,e],fun u => ?_⟩
      exact (Quot.sound (Move251.join u a x r l)).trans (g u)
    obtain ⟨y,t,e,g⟩ := ih b r
    refine ⟨x,(b,y)::t,by simp [variation248,h,e,Nat.add_comm],fun u => ?_⟩
    simpa only [List.append_assoc,List.singleton_append] using g (u ++ [(a,x)])

theorem selectedV7251Bound (a : Bool) (l : List Bool) : variation248 a l ≤ l.length := by
  induction l generalizing a with
  | nil => exact le_rfl
  | cons b l ih =>
    rw [variation248,List.length_cons]
    have h := ih b
    split <;> omega

theorem selectedV7251Short (p : ℕ) (z : Bar251) :
    skeletal251 p z ↔ ∃ w : Word251, w.length ≤ p+1 ∧ point251 w = z := by
  constructor
  · refine Quot.inductionOn z ?_
    intro l h
    cases l with
    | nil => exact ⟨[],by simp,rfl⟩
    | cons v l =>
      obtain ⟨a,x⟩ := v
      change skeleton248 p (a::l.map Prod.fst) at h
      obtain ⟨b,t⟩ := h
      rw [variation248] at t
      obtain ⟨y,r,e,g⟩ := selectedV7251Compress a x l
      exact ⟨(a,y)::r,by rw [List.length_cons,e]; omega,(g []).symm⟩
  rintro ⟨w,h,rfl⟩
  cases w with
  | nil => exact ⟨false,Nat.zero_le p⟩
  | cons v w =>
    refine ⟨v.1,?_⟩
    change variation248 v.1 (v.1::w.map Prod.fst) ≤ p
    have e := selectedV7251Bound v.1 (w.map Prod.fst)
    rw [List.length_map] at e
    rw [List.length_cons] at h
    simpa [variation248] using e.trans (by omega : w.length ≤ p)

noncomputable def weighted251 : List Bool → (ℕ → ℝ) → Word251
  | [],_ => []
  | a::l,w => let t := weighted251 l (fun i => w (i+1))
              if 0 < w 0 then (a,w 0)::t else t

theorem selectedV7251Support (l : List Bool) (w : ℕ → ℝ) :
    (weighted251 l w).map Prod.fst = visible251 l w := by
  induction l generalizing w with
  | nil => rfl
  | cons a l ih =>
    simp only [weighted251,visible251]
    split <;> simp only [List.map_cons,ih]

noncomputable def baseMap251 (m : ℕ) (b : ℕ → Bool) (t : D m) :=
  point251 (weighted251 (trace249 (m+1) b) (fun i => t.val (ix242 m i)))

theorem selectedV7251Preimage (p m : ℕ) (b : ℕ → Bool) :
    (∀ t : D m, ∃ w : Word251, w.length ≤ p+1 ∧ point251 w = baseMap251 m b t) ↔
      skeleton248 p (trace249 (m+1) b) := by
  rw [← selectedV7251Cell]
  simp only [← selectedV7251Short]
  apply forall_congr'
  intro t
  change skeleton248 p ((weighted251 _ _).map Prod.fst) ↔ _
  rw [selectedV7251Support]

theorem selectedV7251RelativeBase (k i : ℤ) (F : sections251 k) :
    F ∈ relative251 k i ↔
      ∀ m s b (p : ℕ), (p:ℤ) < i →
        (∀ t : D m, ∃ w : Word251, w.length ≤ p+1 ∧ point251 w = baseMap251 m b t) →
          F.val m s b = 0 := by
  constructor
  · intro h m s b p a e
    exact h m s b p a ((selectedV7251Cell _ _ _).mpr ((selectedV7251Preimage _ _ _).mp e))
  intro h m s b p a e
  exact h m s b p a ((selectedV7251Preimage _ _ _).mpr ((selectedV7251Cell _ _ _).mp e))
end BaseCells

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
#print axioms selectedV7251U
#print axioms selectedV7251B
#print axioms selectedV7251C
#print axioms selectedV7251A
#print axioms selectedV7251V
#print axioms selectedV7251Right
#print axioms selectedV7251Product
#print axioms selectedV7251Append
#print axioms selectedV7251Cross
#print axioms selectedV7251Onto
#print axioms selectedV7251Realize
#print axioms selectedV7251Represent
#print axioms selectedV7251Independent
#print axioms selectedV7251Descent
#print axioms selectedV7251Multiply
#print axioms selectedV7251Laws
#print axioms selectedV7251Ring
#print axioms selectedV7251Face
#print axioms selectedV7251Interior
#print axioms selectedV7251Cell
#print axioms selectedV7251TraceEq
#print axioms selectedV7251List
#print axioms selectedV7251Pullback
#print axioms selectedV7251Layer
#print axioms selectedV7251Inject
#print axioms selectedV7251Raw
#print axioms selectedV7251Restore
#print axioms selectedV7251Relative
#print axioms selectedV7251Boundary
#print axioms selectedV7251Inverse
#print axioms selectedV7251SectionPages
#print axioms selectedV7251Initial
#print axioms selectedV7251Pages
#print axioms selectedV7251Digits
#print axioms selectedV7251Bottom
#print axioms selectedV7251DigitShift
#print axioms selectedV7251DigitZero
#print axioms selectedV7251Coordinate
#print axioms selectedV7251Block
#print axioms selectedV7251Outer
#print axioms selectedV7251Nested
#print axioms selectedV7251Disjoint
#print axioms selectedV7251Crossing
#print axioms selectedV7251InnerProper
#print axioms selectedV7251OuterProper
#print axioms selectedV7251PrefixOrder
#print axioms selectedV7251Compress
#print axioms selectedV7251Bound
#print axioms selectedV7251Short
#print axioms selectedV7251Support
#print axioms selectedV7251Preimage
#print axioms selectedV7251RelativeBase
#print axioms split251
end
end KUOS.Architecture.QiC60KanV7251
