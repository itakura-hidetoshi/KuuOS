import KUOS.Architecture.QiC60KanV7_171
import KUOS.Architecture.DependentOriginationEtaV139

/-! Transport across the quarter seam and the residual of rotation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7171
open KUOS.Architecture.QiC60KanV7170
open KUOS.Architecture.QiC60KanV7169
open KUOS.Architecture.QiC60KanV7168
open KUOS.Architecture.QiC60KanV7167
open KUOS.Architecture.QiC60KanV7166
open KUOS.Architecture.QiC60KanV7165
open KUOS.Architecture.QiC60KanV7164
open KUOS.Architecture.QiC60KanV7163
open KUOS.Architecture.QiC60KanV7162
open KUOS.Architecture.QiC60KanV7161
open KUOS.Architecture.QiC60KanV7160
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7158
open KUOS.Architecture.QiC60KanV7157
open KUOS.Architecture.QiC60KanV7156
open KUOS.Architecture.QiC60KanV7155
open KUOS.Architecture.QiC60KanV7154
open KUOS.Architecture.QiC60KanV7153
open KUOS.Architecture.QiC60KanV7152
open KUOS.Architecture.QiC60KanV7151
open KUOS.Architecture.QiC60KanV7150
open KUOS.Architecture.QiC60KanV7149
open KUOS.Architecture.QiC60KanV7148
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7144
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7142
open KUOS.Architecture.QiC60KanV7141
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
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
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj

open CategoryTheory.Limits
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "A₂" => selectedV7133Cell
local notation "M₂" => _root_.stdSimplex.map
local notation "R₂" => SelectedV7134Rim

local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Sph₃" => selectedV7124Sphere

local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex

variable {K : SSet.{0}}

local notation "P₅" => selectedV7150Product
local notation "D₈" => selectedV7148Disk
local notation "V₅" => _root_.stdSimplex.vertex
local notation "δ₅" => SimplexCategory.δ
local notation "Q₅" => selectedV7137Square
local notation "F₅" => selectedV7128Face
local notation "J₅" => stdSimplexHomeomorphUnitInterval

local notation "Gap" => SelectedV7144Gap
local notation "Tri" => (fun s : Finset I => (SelectedV7150Band s × SelectedV7150Band s) × Bool)
local notation "A₅" => selectedV7150Map

local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "cl₈" => selectedV7128Class
local notation "ρ₇" => selectedV7157Residual
open scoped Classical

local notation "P₇" => selectedV7157Prefix

local notation "C₉" => selectedV7159Class

local notation "W₉" => selectedV7159Piece
local notation "L₉" => selectedV7159Level
local notation "Pair₉" => selectedV7159Pair

local notation "T₀" => selectedV7160Tail

local notation "J₁" => selectedV7161Jump

local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)


open KUOS.Architecture.DependentOriginationEtaV139



open KUOS.Architecture.DependentOriginationEtaV135 (Link)
local notation "R₁" => selectedV7161Panel
local notation "Sides₁" => selectedV7161Sides

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app


def mix172 (t a b : I) : I :=
  ⟨(1-t.val)*a.val + t.val*b.val,by
    have l := mul_nonneg (sub_nonneg.mpr t.property.2) a.property.1
    have r := mul_nonneg t.property.1 b.property.1
    have p := mul_le_mul_of_nonneg_left a.property.2 (sub_nonneg.mpr t.property.2)
    have q := mul_le_mul_of_nonneg_left b.property.2 t.property.1
    constructor <;> linarith⟩

theorem selectedV7172Square {x y : T₈} (a b : Path x y) : a.Homotopic b := by
  refine ⟨{ toFun := fun z =>
              (mix172 z.1 (a z.2).1 (b z.2).1,mix172 z.1 (a z.2).2 (b z.2).2)
            continuous_toFun := ?_
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · unfold mix172
    fun_prop
  · intro s
    apply Prod.ext <;> apply Subtype.ext <;> simp [mix172]
  · intro s
    apply Prod.ext <;> apply Subtype.ext <;> simp [mix172]
  · intro t s h
    have e : b s = a s := by
      change s = 0 ∨ s = 1 at h
      rcases h with h|h
      · rw [h,Path.source,Path.source]
      rw [h,Path.target,Path.target]
    change (mix172 t (a s).1 (b s).1,mix172 t (a s).2 (b s).2) = a s
    rw [e]
    apply Prod.ext <;> apply Subtype.ext <;> dsimp [mix172] <;> ring

theorem selectedV7172Balance (F : C(T₈,L₀)) (u p : Γ₈)
    (left : ∀ t, F (t,0) = z₀) (bot : ∀ t, F (0,t) = u t)
    (top : ∀ t, F (1,t) = p t) :
    ∃ trackLoop : Γ₈, (∀ t, trackLoop t = F (t,1)) ∧ C₉ trackLoop = C₉ p - C₉ u := by
  let a : Path ((0,0) : T₈) (0,1) := ⟨⟨fun s => (0,s),continuous_const.prodMk continuous_id⟩,rfl,rfl⟩
  let b : Path ((0,1) : T₈) (1,1) := ⟨⟨fun s => (s,1),continuous_id.prodMk continuous_const⟩,rfl,rfl⟩
  let c : Path ((0,0) : T₈) (1,0) := ⟨⟨fun s => (s,0),continuous_id.prodMk continuous_const⟩,rfl,rfl⟩
  let d : Path ((1,0) : T₈) (1,1) := ⟨⟨fun s => (1,s),continuous_const.prodMk continuous_id⟩,rfl,rfl⟩
  have i := (left 0).symm
  have j := ((bot 1).trans u.target).symm
  have k := (left 1).symm
  have l := ((top 1).trans p.target).symm
  let trackLoop : Γ₈ := (b.map F.continuous).cast j l
  have h := ((selectedV7172Square (a.trans b) (c.trans d)).map F).pathCast i l
  rw [Path.map_trans,Path.map_trans,Path.cast_trans (a.map F.continuous) (b.map F.continuous) i j l,
    Path.cast_trans (c.map F.continuous) (d.map F.continuous) i k l] at h
  have A : (a.map F.continuous).cast i j = u := Path.ext (funext bot)
  have C : (c.map F.continuous).cast i k = Path.refl z₀ := Path.ext (funext left)
  have D : (d.map F.continuous).cast k l = p := Path.ext (funext top)
  rw [A,C,D] at h
  have e := (selectedV7159Equal _ _).mpr h
  rw [selectedV7159Add,selectedV7159Add,selectedV7159Zero,zero_add] at e
  exact ⟨trackLoop,fun _ => rfl,eq_sub_iff_add_eq.mpr ((add_comm _ _).trans e)⟩

theorem selectedV7172Trace (u v w : Γ₈) (s : I) :
    ((u.trans v).trans w) (half170 (half170 s)) = u s := by
  rw [selectedV7170Half,selectedV7170Half]

theorem selectedV7172Transport (u v w p q r : Γ₈)
    (H : Path.Homotopy ((u.trans v).trans w) ((p.trans q).trans r)) :
    ∃ trackLoop : Γ₈, (∀ t, trackLoop t = H (t,half170 (half170 1))) ∧ C₉ trackLoop = C₉ p - C₉ u := by
  have c : Continuous half170 := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.div_const _
  let F : C(T₈,L₀) := ⟨fun x => H (x.1,half170 (half170 x.2)),
    H.continuous.comp (continuous_fst.prodMk (c.comp (c.comp continuous_snd)))⟩
  apply selectedV7172Balance F u p
  · intro t
    have z : half170 (half170 0) = 0 := Subtype.ext (by norm_num [half170])
    change H (t,half170 (half170 0)) = z₀
    rw [z]
    exact (H.prop t 0 (Or.inl rfl)).trans ((u.trans v).trans w).source
  · intro t
    exact (H.apply_zero _).trans (selectedV7172Trace u v w t)
  intro t
  exact (H.apply_one _).trans (selectedV7172Trace p q r t)


def split172 (γ : Γ₈) := left171.trans (right171 γ)
def mid172 (γ : Γ₈) := middle171 left171 (right171 γ)
def sq172 (γ : Γ₈) := γ.trans γ
def cube172 (γ : Γ₈) := (sq172 γ).trans γ
def track172 (γ trackLoop : Γ₈) : Prop :=
  ∃ H : Path.Homotopy (sq172 (split172 γ)) (mid172 γ),
    ∀ t, trackLoop t = H (t,half170 (half170 1))

theorem selectedV7172Exists (γ : Γ₈) : ∃ trackLoop : Γ₈, track172 γ trackLoop := by
  obtain ⟨H⟩ := (selectedV7146Square _ _).mpr (selectedV7171First left171 (right171 γ))
  obtain ⟨trackLoop,h,_⟩ := selectedV7172Transport left171 (right171 γ) (split172 γ)
    (right171 γ) left171 (split172 γ) H
  exact ⟨trackLoop,H,h⟩

theorem selectedV7172Class {γ trackLoop : Γ₈} (h : track172 γ trackLoop) :
    C₉ trackLoop = C₉ γ + a₀ 2 := by
  obtain ⟨H,l⟩ := h
  obtain ⟨τ,k,e⟩ := selectedV7172Transport left171 (right171 γ) (split172 γ)
    (right171 γ) left171 (split172 γ) H
  have eq : trackLoop = τ := Path.ext (funext fun t => (l t).trans (k t).symm)
  rw [eq,e]
  unfold right171 left171
  rw [selectedV7159Add,selectedV7171Sphere,selectedV7171Sphere,map_neg,sub_neg_eq_add,
    add_comm (a₀ 1) (C₉ γ),add_assoc,← map_add,show (1:ℤ) + 1 = 2 by norm_num]

theorem selectedV7172Reading {γ trackLoop : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ trackLoop) :
    d₈ (C₉ trackLoop) = 2 ∧ ρ₇ (C₉ trackLoop) = C₉ γ := by
  have d := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr k
  have e : d₈ (C₉ trackLoop) = 2 := by
    rw [selectedV7172Class h,map_add,d,selectedV7138Retract,zero_add]
  refine ⟨e,?_⟩
  change C₉ trackLoop - a₀ (d₈ (C₉ trackLoop)) = C₉ γ
  rw [e,selectedV7172Class h,add_sub_cancel_right]

theorem selectedV7172Range (y : G₀) :
    (∃ γ trackLoop : Γ₈, SelectedV7139Closed γ ∧ track172 γ trackLoop ∧ C₉ trackLoop = y) ↔ d₈ y = 2 := by
  constructor
  · rintro ⟨γ,trackLoop,k,h,rfl⟩
    exact (selectedV7172Reading k h).1
  intro e
  obtain ⟨γ,l⟩ := selectedV7159Onto (y - a₀ 2)
  obtain ⟨trackLoop,h⟩ := selectedV7172Exists γ
  refine ⟨γ,trackLoop,(selectedV7139Kernel _ γ (selectedV7159Read γ)).mp ?_,h,?_⟩
  · rw [l,map_sub,e,selectedV7138Retract,sub_self]
  rw [selectedV7172Class h,l,sub_add_cancel]

theorem selectedV7172Second {γ trackLoop : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ trackLoop) :
    stage171 (mid172 γ) (cube172 γ) ↔ stage171 trackLoop (w₀ 2) := by
  have e := selectedV7171Middle left171 (right171 γ)
  have m := (selectedV7159Add left171 (right171 γ)).trans (selectedV7171Split γ)
  rw [selectedV7159Add (left171.trans (right171 γ)),m,← selectedV7159Add] at e
  have d := (selectedV7172Reading k h).1
  have l := (selectedV7172Reading k h).2
  change C₉ trackLoop - a₀ (d₈ (C₉ trackLoop)) = C₉ γ at l
  rw [d] at l
  have z : C₉ trackLoop = a₀ 2 ↔ C₉ γ = 0 := by rw [← sub_eq_zero,l]
  unfold mid172 cube172 sq172
  rw [selectedV7171Stage,selectedV7171Stage,e,selectedV7159Add (γ.trans γ) γ,
    selectedV7171Sphere,z]
  constructor
  · intro eq
    exact add_left_cancel (eq.symm.trans (add_zero _).symm)
  intro eq
  rw [eq,add_zero]

theorem selectedV7172Return (γ : Γ₈)
    (H : Path.Homotopy (mid172 γ) (cube172 γ)) :
    ∃ trackLoop : Γ₈, (∀ t, trackLoop t = H (t,half170 (half170 1))) ∧ C₉ trackLoop = a₀ (-1) := by
  obtain ⟨trackLoop,h,e⟩ := selectedV7172Transport (right171 γ) left171 (split172 γ) γ γ γ H
  refine ⟨trackLoop,h,?_⟩
  rw [e]
  unfold right171
  rw [selectedV7159Add,selectedV7171Sphere,map_neg,add_comm (a₀ 1),← sub_sub,sub_self,zero_sub]


def supported172 (u v : Γ₈) (q : N₂ _⦋2⦌) : Prop :=
  ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
    (a b c : SelectedV7158Occurrence (K := N₂) q p x)
    (obs : SelectedV7158Occurrence (K := N₂) q p x → Panels (fun _ => G₀)),
    a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
    (∀ f e h, supported169 a b c (fun i =>
      obs i f e h = R₁ u (fun _ => 0) (Sides₁ u) f e h)) ∧
    (∀ f e h, supported169 a b c (fun i =>
      obs i f e h = R₁ v (fun _ => 1) (Sides₁ v) f e h))

theorem selectedV7172Support (u v : Γ₈) (q : N₂ _⦋2⦌) :
    supported172 u v q ↔ ρ₇ (C₉ u) = ρ₇ (C₉ v) := by
  constructor
  · rintro ⟨p,x,a,b,c,obs,_,_,_,l,r⟩
    exact selectedV7171Votes a b c u v _ _ obs l r
  intro e
  obtain ⟨p,x,a,b,c,ab,bc,ac⟩ := selectedV7169Triple q
  have eq := (selectedV7165Panel u v (fun _ => 0) (fun _ => 1)).mpr e
  let obs := fun i : SelectedV7158Occurrence (K := N₂) q p x =>
    if i = c then R₁ v (fun _ => 1) (Sides₁ v) else R₁ u (fun _ => 0) (Sides₁ u)
  refine ⟨p,x,a,b,c,obs,ab,bc,ac,?_,?_⟩
  · intro f j h
    exact Or.inl ⟨by simp [obs,ac],by simp [obs,bc]⟩
  intro f j h
  exact Or.inr (Or.inl ⟨by simp [obs,eq],by simp [obs]⟩)

theorem selectedV7172First (γ : Γ₈) (q : N₂ _⦋2⦌) :
    supported172 (sq172 γ) (mid172 γ) q := by
  apply (selectedV7172Support _ _ _).mpr
  have m := (selectedV7159Add left171 (right171 γ)).trans (selectedV7171Split γ)
  have e := selectedV7171Middle left171 (right171 γ)
  rw [selectedV7159Add (left171.trans (right171 γ)),m,← selectedV7159Add] at e
  exact congrArg ρ₇ e.symm

theorem selectedV7172Obstruction {γ trackLoop : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ trackLoop) (q : N₂ _⦋2⦌) :
    supported172 (mid172 γ) (cube172 γ) q ↔ C₉ trackLoop = a₀ 2 := by
  have e := selectedV7171Middle left171 (right171 γ)
  have m := (selectedV7159Add left171 (right171 γ)).trans (selectedV7171Split γ)
  rw [selectedV7159Add (left171.trans (right171 γ)),m,← selectedV7159Add] at e
  have z : C₉ trackLoop = a₀ 2 ↔ C₉ γ = 0 := by
    rw [selectedV7172Class h]
    exact ⟨fun t => add_right_cancel (t.trans (zero_add _).symm),fun t => by rw [t,zero_add]⟩
  rw [selectedV7172Support,z]
  unfold mid172 cube172 sq172
  rw [e,selectedV7159Add (γ.trans γ) γ,map_add,selectedV7165Closed γ k]
  constructor
  · intro eq
    exact add_left_cancel (eq.symm.trans (add_zero _).symm)
  intro eq
  rw [eq,add_zero]

theorem selectedV7172Bridge (γ : Γ₈) (k : SelectedV7139Closed γ) :
    bridges171 γ ↔ C₉ γ = 0 := by
  constructor
  · rintro ⟨D,a,b,c,s,t,obs,l,r⟩
    have e := selectedV7171Votes a b c (γ.trans γ) ((γ.trans γ).trans γ) s t obs l r
    rw [selectedV7159Add (γ.trans γ) γ,map_add,selectedV7165Closed γ k] at e
    exact add_left_cancel (e.symm.trans (add_zero _).symm)
  intro z
  have e : R₁ (γ.trans γ) (fun _ => 0) (Sides₁ (γ.trans γ)) =
      R₁ ((γ.trans γ).trans γ) (fun _ => 1) (Sides₁ ((γ.trans γ).trans γ)) := by
    apply (selectedV7165Panel _ _ _ _).mpr
    rw [selectedV7159Add (γ.trans γ) γ,z,add_zero]
  refine ⟨Fin 3,0,1,2,fun _ => 0,fun _ => 1,
    fun _ => R₁ (γ.trans γ) (fun _ => 0) (Sides₁ (γ.trans γ)),fun _ _ _ => Or.inl ⟨rfl,rfl⟩,?_⟩
  intro f j h
  rw [e]
  exact Or.inl ⟨rfl,rfl⟩

theorem selectedV7172Kernel
    (test : ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ trackLoop : Γ₈, track172 γ trackLoop ∧
      ∃ m n : ℤ, IsCoprime m n ∧ (∃ i, a₀ i = m • C₉ trackLoop) ∧ (∃ j, a₀ j = n • C₉ trackLoop)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7171Kernel
  intro γ k
  obtain ⟨trackLoop,h,m,n,c,a,b⟩ := test γ k
  exact (selectedV7172Bridge γ k).mpr (((selectedV7172Reading k h).2).symm.trans
    (selectedV7157Bezout _ m n c a b))


theorem selectedV7172Refine (γ trackLoop : Γ₈) :
    ∃ (s t : Finset (Σ i : ℕ, (N₂) _⦋i⦌)) (B : ↥s × ↥t → Set T₈),
      (∀ k, IsClosed (B k)) ∧ (∀ x, ∃ k, x ∈ B k) ∧
      ∀ k x, x ∈ B k ↔
        (∃ u v : S₂ k.2.val.1, R₇ N₂ k.2.val.2 u = e₈ (sq172 trackLoop) x ∧
          R₇ N₂ k.2.val.2 v = e₈ (cube172 trackLoop) x) ∧
        ∃ u v : S₂ k.1.val.1, R₇ N₂ k.1.val.2 u = e₈ (sq172 γ) x ∧
          R₇ N₂ k.1.val.2 v = e₈ (cube172 γ) x := by
  obtain ⟨t,U,c,h,e⟩ := selectedV7167Cover trackLoop
  obtain ⟨s,B,l,r,a⟩ := selectedV7169Refine γ U c h
  refine ⟨s,t,B,fun k => (l k).1,r,fun k x => ?_⟩
  exact (a k x).trans (and_congr_left fun _ => e k.2 x)

theorem selectedV7172Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    {B : Type} [Finite B] (gen : B → K _⦋n+1⦌)
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n)), ∀ s : Finset (Fin (n+2) × S₂ n), ∃ b, ∀ t ∈ s,
          R₇ K (gen b) (F₅ t.1 t.2) = selectedV7128Eval r.map (F₅ t.1 t.2))
    {A : Type} [Finite A] (q : D → A → K _⦋n⦌)
    (r : D → A → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (value : ∀ y a, val (r y a) = y)
    (test : ∀ y (s : Finset (S₂ n)), ∃ a, ∀ t ∈ s,
      R₇ K (q y a) t = selectedV7128Eval (r y a).map t) :
    Function.Bijective cmp := by
  refine selectedV7169Compare cl onto eq val cmp nat ?_ q r value test
  intro f g e
  obtain ⟨w,k⟩ := lift f g e
  obtain ⟨b,h⟩ := (selectedV7169FiniteTest (fun b (t : Fin (n+2) × S₂ n) =>
    R₇ K (gen b) (F₅ t.1 t.2) = selectedV7128Eval w.map (F₅ t.1 t.2))).mpr k
  exact ⟨w,gen b,fun j t => h (j,t)⟩

theorem selectedV7172Higher {J A : Type} [Fintype A]
    (observe : J → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A)
    (s : Finset J) :
    ∃ a b : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), (∀ j ∈ s, observe j a = observe j b) ∧
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ a ≫ U₆ N₂ =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ b ≫ U₆ N₂ ∧
      a ≫ U₆ N₂ ≠ b ≫ U₆ N₂ := by
  obtain ⟨a,b,h,k,l⟩ := selectedV7171Higher (fun _ : ↥s => A) (fun i => observe i.val)
  exact ⟨a,b,fun j hj => h ⟨j,hj⟩,k,l⟩

#print axioms selectedV7172Square
#print axioms selectedV7172Balance
#print axioms selectedV7172Trace
#print axioms selectedV7172Transport
#print axioms selectedV7172Exists
#print axioms selectedV7172Class
#print axioms selectedV7172Reading
#print axioms selectedV7172Range
#print axioms selectedV7172Second
#print axioms selectedV7172Return
#print axioms selectedV7172Support
#print axioms selectedV7172First
#print axioms selectedV7172Obstruction
#print axioms selectedV7172Bridge
#print axioms selectedV7172Kernel
#print axioms selectedV7172Refine
#print axioms selectedV7172Compare
#print axioms selectedV7172Higher
end
end KUOS.Architecture.QiC60KanV7172
