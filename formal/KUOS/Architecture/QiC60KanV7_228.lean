import KUOS.Architecture.QiC60KanV7_227

/-! Continuous higher prism seams and intrinsic obstruction maps.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7228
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



variable {n : ℕ}


def face228 (i : Fin (n+2)) : C(S₆ n,S₆ (n+1)) :=
  ⟨M₆ (δ₆ i).toOrderHom,_root_.stdSimplex.continuous_map _⟩

theorem selectedV7228Zero (i : Fin (n+2)) (p : S₆ n) :
    (face228 i p).val i = 0 := by
  change FunOnFinite.linearMap ℝ ℝ (δ₆ i).toOrderHom p.val i = 0
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
  apply Finset.sum_eq_zero
  intro j _
  exact if_neg (Fin.succAbove_ne i j)

theorem selectedV7228Read (i : Fin (n+2)) (p : S₆ n) (j : Fin (n+1)) :
    (face228 i p).val (i.succAbove j) = p.val j := by
  change FunOnFinite.linearMap ℝ ℝ (δ₆ i).toOrderHom p.val (i.succAbove j) = _
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
  change (∑ k, if i.succAbove k = i.succAbove j then p.val k else 0) = _
  simp

theorem selectedV7228Inject (i : Fin (n+2)) : Function.Injective (face228 i) := by
  intro p q h
  apply Subtype.ext
  funext j
  rw [← selectedV7228Read i p j,← selectedV7228Read i q j,h]

theorem selectedV7228Cover (p : S₆ (n+1)) (i : Fin (n+2)) (h : p.val i = 0) :
    ∃! y, face228 i y = p := by
  let y : S₆ n := ⟨fun j => p.val (i.succAbove j),fun j => p.property.1 _,by
    have t := p.property.2
    rw [Fin.sum_univ_succAbove p.val i,h,zero_add] at t
    exact t⟩
  have e : face228 i y = p := by
    apply Subtype.ext
    funext j
    by_cases w : j = i
    · subst j
      exact (selectedV7228Zero i y).trans h.symm
    obtain ⟨k,rfl⟩ := Fin.exists_succAbove_eq w
    exact selectedV7228Read i y k
  exact ⟨y,e,fun _ a => selectedV7228Inject i (a.trans e.symm)⟩

theorem selectedV7228Square (i j : Fin (n+2)) (h : i ≤ j) (p : S₆ n) :
    face228 j.succ (face228 i p) = face228 i.castSucc (face228 j p) := by
  change M₆ (δ₆ j.succ).toOrderHom (M₆ (δ₆ i).toOrderHom p) =
    M₆ (δ₆ i.castSucc).toOrderHom (M₆ (δ₆ j).toOrderHom p)
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  have a : (δ₆ j.succ).toOrderHom ∘ (δ₆ i).toOrderHom =
      (δ₆ i.castSucc).toOrderHom ∘ (δ₆ j).toOrderHom := by
    change ⇑(δ₆ i ≫ δ₆ j.succ).toOrderHom = ⇑(δ₆ j ≫ δ₆ i.castSucc).toOrderHom
    rw [SimplexCategory.δ_comp_δ h]
  rw [a]

theorem selectedV7228Cross (i j : Fin (n+2)) (h : i ≤ j) (p q : S₆ (n+1))
    (e : face228 j.succ p = face228 i.castSucc q) :
    ∃! w : S₆ n, face228 i w = p ∧ face228 j w = q := by
  have t : p.val i = 0 := by
    rw [← selectedV7228Read j.succ p i,Fin.succAbove_succ_of_le j i h,e,selectedV7228Zero]
  obtain ⟨w,rfl,_⟩ := selectedV7228Cover p i t
  have u := (selectedV7228Square i j h w).symm.trans e
  exact ⟨w,⟨rfl,selectedV7228Inject i.castSucc u⟩,fun _ k => selectedV7228Inject i k.1⟩

def wallData228 (P : Layer217 scheme217 (n+1)) (y : Y₇ _⦋n+1⦌)
    (r : Fin (n+2)) : Data217 n :=
  P.val ((Y₇).map (δ₆ r).op y) (Nat.lt_succ_of_le (selectedV7217Rank _))

theorem selectedV7228Double (P : Layer217 scheme217 (n+2)) (y : Y₇ _⦋n+2⦌)
    (i j : Fin (n+2)) (h : i ≤ j) :
    res217 (δ₆ i) (wallData228 P y j.succ) =
    res217 (δ₆ j) (wallData228 P y i.castSucc) := by
  have a := P.nat (δ₆ i) ((Y₇).map (δ₆ j.succ).op y) (Nat.lt_succ_of_le (selectedV7217Rank _))
  have b := P.nat (δ₆ j) ((Y₇).map (δ₆ i.castSucc).op y) (Nat.lt_succ_of_le (selectedV7217Rank _))
  have w : (Y₇).map (δ₆ i).op ((Y₇).map (δ₆ j.succ).op y) =
      (Y₇).map (δ₆ j).op ((Y₇).map (δ₆ i.castSucc).op y) := by
    rw [← comp_apply,← comp_apply,← Functor.map_comp,← Functor.map_comp,
      ← op_comp,← op_comp,SimplexCategory.δ_comp_δ h]
  refine Eq.trans a.symm (Eq.trans ?_ b)
  simp only [w]

theorem selectedV7228Ordered (P : Layer217 scheme217 (n+2)) (y : Y₇ _⦋n+2⦌)
    {i j : Fin (n+3)} (h : i < j) {p q : S₆ (n+1)}
    (e : face228 j p = face228 i q) (s : S₆ 1) :
    (wallData228 P y j).2 (p,s) = (wallData228 P y i).2 (q,s) := by
  obtain ⟨u,rfl⟩ : ∃ u : Fin (n+2), u.castSucc = i :=
    ⟨⟨i.val,by omega⟩,Fin.ext rfl⟩
  obtain ⟨v,rfl⟩ : ∃ v : Fin (n+2), v.succ = j :=
    ⟨⟨j.val-1,by omega⟩,Fin.ext (by simp only [Fin.val_succ]; omega)⟩
  have le : u ≤ v := Fin.castSucc_lt_succ_iff.mp h
  obtain ⟨w,⟨rfl,rfl⟩,_⟩ := selectedV7228Cross u v le p q e
  exact congrArg (fun d : Data217 n => d.2 (w,s)) (selectedV7228Double P y u v le)

theorem selectedV7228Seam (P : Layer217 scheme217 (n+2)) (y : Y₇ _⦋n+2⦌)
    {i j : Fin (n+3)} {p q : S₆ (n+1)} (s : S₆ 1) (e : face228 i p = face228 j q) :
    (wallData228 P y i).2 (p,s) = (wallData228 P y j).2 (q,s) := by
  rcases lt_trichotomy i j with h|rfl|h
  · exact (selectedV7228Ordered P y h e.symm s).symm
  · rw [selectedV7228Inject i e]
  exact selectedV7228Ordered P y h e s

abbrev Panels228 (m : ℕ) := S₆ (m+2) ⊕ (S₆ (m+2) ⊕ (Fin (m+3) × S₆ (m+1) × S₆ 1))
def enter228 : (Panels228 n) → PrismRadial227 (n+2) :=
  Sum.elim (fun y => (y,V₆ 0)) (Sum.elim (fun y => (y,V₆ 1))
    (fun p => (face228 p.1 p.2.1,p.2.2)))

theorem selectedV7228Enter (a : (Panels228 n)) : enter228 a ∈ shellRadial227 (n+2) := by
  rcases a with y|y|⟨i,y,t⟩
  · refine ⟨.inr 1,?_⟩
    change 2 * (V₆ 0 : S₆ 1).val 1 = 0
    exact mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ))
  · refine ⟨.inr 0,?_⟩
    change 2 * (V₆ 1 : S₆ 1).val 0 = 0
    exact mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (0 : Fin 2) ≠ 1) (1 : ℝ))
  exact ⟨.inl i,mul_eq_zero_of_right _ (selectedV7228Zero i y)⟩

def cover228 : C((Panels228 n),ShellRadial227 (n+2)) :=
  ⟨fun a => ⟨enter228 a,selectedV7228Enter a⟩,by
    apply Continuous.subtype_mk
    refine continuous_sum_dom.mpr ⟨continuous_id.prodMk continuous_const,?_⟩
    refine continuous_sum_dom.mpr ⟨continuous_id.prodMk continuous_const,?_⟩
    apply continuous_prod_of_discrete_left.mpr
    intro i
    exact ((face228 i).continuous.comp continuous_fst).prodMk continuous_snd⟩

theorem selectedV7228CoverOnto : Function.Surjective (cover228 (n := n)) := by
  rintro ⟨⟨y,t⟩,i,h⟩
  cases i with
  | inl i =>
    change width227 (n+2) * y.val i = 0 at h
    obtain ⟨u,rfl,_⟩ := selectedV7228Cover y i ((mul_eq_zero.mp h).resolve_left (selectedV7227Width _).ne')
    exact ⟨.inr (.inr (i,u,t)),Subtype.ext rfl⟩
  | inr i =>
    change 2 * t.val i = 0 at h
    obtain ⟨k,rfl⟩ := selectedV7220Vertex t i ((mul_eq_zero.mp h).resolve_left (by norm_num))
    fin_cases k
    · exact ⟨.inl y,Subtype.ext rfl⟩
    exact ⟨.inr (.inl y),Subtype.ext rfl⟩

section
variable (P : Layer217 scheme217 (n+2)) (y : Y₇ _⦋n+2⦌) (q : D₆ (n+2))

def fits228 := ∀ i : Fin (n+3), (N₆).map (δ₆ i).op q = side222 P y i

variable (fit : fits228 P y q)

include fit in
theorem selectedV7228Bottom (i : Fin (n+3)) (p : S₆ (n+1)) :
    (wallData228 P y i).2 (p,V₆ 0) = R₉ N₆ q (face228 i p) := by
  have h : valid217 ((Y₇).map (δ₆ i).op y) (wallData228 P y i) :=
    P.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  refine (h.1 p).trans ?_
  change R₉ N₆ (side222 P y i) p = _
  rw [← fit i]
  exact selectedV7143Unit N₆ (δ₆ i) q p

theorem selectedV7228Top (i : Fin (n+3)) (p : S₆ (n+1)) :
    (wallData228 P y i).2 (p,V₆ 1) = geo213 y (face228 i p) := by
  have h : valid217 ((Y₇).map (δ₆ i).op y) (wallData228 P y i) :=
    P.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  exact h.2 p

def panels228 : C((Panels228 n),X₀) :=
  ⟨Sum.elim (R₉ N₆ q) (Sum.elim (geo213 y)
    (fun p => (wallData228 P y p.1).2 p.2)),by
    refine continuous_sum_dom.mpr ⟨(R₉ N₆ q).continuous,?_⟩
    refine continuous_sum_dom.mpr ⟨(geo213 y).continuous,?_⟩
    apply continuous_prod_of_discrete_left.mpr
    intro i
    exact (wallData228 P y i).2.continuous⟩

include fit in
theorem selectedV7228Paste (a b : (Panels228 n)) (e : cover228 a = cover228 b) :
    panels228 P y q a = panels228 P y q b := by
  have h : enter228 a = enter228 b := congrArg Subtype.val e
  have ne : (V₆ 0 : S₆ 1) ≠ V₆ 1 := by
    intro k
    have w := congrArg (⇑J₈) k
    rw [stdSimplexHomeomorphUnitInterval_zero,stdSimplexHomeomorphUnitInterval_one] at w
    exact zero_ne_one w
  rcases a with v|v|⟨i,v,t⟩ <;> rcases b with w|w|⟨j,w,s⟩ <;>
    simp only [enter228,Sum.elim_inl,Sum.elim_inr,Prod.mk.injEq] at h
  · exact congrArg (R₉ N₆ q) h.1
  · exact (ne h.2).elim
  · obtain ⟨rfl,rfl⟩ := h
    exact (selectedV7228Bottom P y q fit j w).symm
  · exact (ne h.2.symm).elim
  · exact congrArg (geo213 y) h.1
  · obtain ⟨rfl,rfl⟩ := h
    exact (selectedV7228Top P y j w).symm
  · obtain ⟨rfl,rfl⟩ := h
    exact selectedV7228Bottom P y q fit i v
  · obtain ⟨rfl,rfl⟩ := h
    exact selectedV7228Top P y i v
  obtain ⟨a,rfl⟩ := h
  exact selectedV7228Seam P y t a


def boundary228 (a : fits228 P y q) : C(ShellRadial227 (n+2),X₀) :=
  (selectedV7220Descend cover228 selectedV7228CoverOnto (panels228 P y q)
    (selectedV7228Paste P y q a)).choose

theorem selectedV7228Trace (a : fits228 P y q) (p : Panels228 n) :
    boundary228 P y q a (cover228 p) = panels228 P y q p :=
  (selectedV7220Descend cover228 selectedV7228CoverOnto (panels228 P y q)
    (selectedV7228Paste P y q a)).choose_spec p

theorem selectedV7228Unique (a : fits228 P y q) :
    ∃! g : C(ShellRadial227 (n+2),X₀), ∀ p, g (cover228 p) = panels228 P y q p := by
  refine ⟨_,selectedV7228Trace P y q a,?_⟩
  intro g h
  apply ContinuousMap.ext
  intro x
  obtain ⟨p,rfl⟩ := selectedV7228CoverOnto x
  exact (h p).trans (selectedV7228Trace P y q a p).symm

def film228 := ∃ F : C(PrismRadial227 (n+2),X₀), valid217 y (q,F) ∧
  ∀ i : Fin (n+3), (res217 (δ₆ i) (q,F)).2 = (wallData228 P y i).2

theorem selectedV7228Cone (a : fits228 P y q) :
    film228 P y q ↔ nullRadial227 (n+2) (boundary228 P y q a) := by
  rw [selectedV7227RadialCone]
  constructor
  · rintro ⟨F,h,e⟩
    refine ⟨F,fun p => ?_⟩
    obtain ⟨b,rfl⟩ := selectedV7228CoverOnto p
    rw [selectedV7228Trace]
    rcases b with v|v|⟨i,v,t⟩
    · exact h.1 v
    · exact h.2 v
    exact ContinuousMap.congr_fun (e i) (v,t)
  rintro ⟨F,h⟩
  have k (b : Panels228 n) := (h (cover228 b)).trans (selectedV7228Trace P y q a b)
  refine ⟨F,⟨fun v => k (.inl v),fun v => k (.inr (.inl v))⟩,?_⟩
  intro i
  exact ContinuousMap.ext fun u => k (.inr (.inr (i,u)))

end

section
variable (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌)

def core228 : D₆ (n+3) := (selectedV7223Skeleton (n := n+2) (by omega) P y).exists.choose

theorem selectedV7228Fit : fits228 P y (core228 P y) :=
  (selectedV7223Skeleton (n := n+2) (by omega) P y).exists.choose_spec

theorem selectedV7228Core (q : D₆ (n+3)) (h : fits228 P y q) : q = core228 P y :=
  (selectedV7223Skeleton (n := n+2) (by omega) P y).unique h (selectedV7228Fit P y)

def shell228 := boundary228 P y (core228 P y) (selectedV7228Fit P y)

theorem selectedV7228Canonical :
    ∃! q : D₆ (n+3), fits228 P y q ∧
      ∀ a, shell228 P y (cover228 a) = panels228 P y q a :=
  ⟨core228 P y,⟨selectedV7228Fit P y,selectedV7228Trace P y _ (selectedV7228Fit P y)⟩,
    fun q h => selectedV7228Core P y q h.1⟩

def accepts228 := ∃ d : Data217 (n+3), valid217 y d ∧
  ∀ i : Fin (n+4), wallData228 P y i = res217 (δ₆ i) d

theorem selectedV7228Accept :
    accepts228 P y ↔ nullRadial227 (n+3) (shell228 P y) := by
  unfold shell228
  rw [← selectedV7228Cone]
  constructor
  · rintro ⟨⟨q,F⟩,a,b⟩
    have e := selectedV7228Core P y q (fun i => congrArg Prod.fst (b i).symm)
    subst q
    exact ⟨F,a,fun i => congrArg Prod.snd (b i).symm⟩
  rintro ⟨F,a,b⟩
  exact ⟨(_,F),a,fun i => Prod.ext (selectedV7228Fit P y i).symm (b i).symm⟩

theorem selectedV7228Old (h : rank217 y < n+3) : accepts228 P y := by
  refine ⟨P.val y h,P.ok y h,?_⟩
  intro i
  exact P.nat (δ₆ i) y h

theorem selectedV7228Degenerate (h : rank217 y < n+3) :
    nullRadial227 (n+3) (shell228 P y) :=
  (selectedV7228Accept P y).mp (selectedV7228Old P y h)

end

def clear228 (n : ℕ) := ∀ (P : Layer217 scheme217 (n+3))
  (y : (Y₇).nonDegenerate (n+3)), nullRadial227 (n+3) (shell228 P y.val)

theorem selectedV7228Faces (n : ℕ) : faces217 scheme217 (n+2) ↔ clear228 n :=
  forall_congr' fun P => forall_congr' fun y => selectedV7228Accept P y.val

theorem selectedV7228Tail : tail221 ↔ ∀ n, clear228 n :=
  forall_congr' selectedV7228Faces

theorem selectedV7228Extension : extension217 ↔ ∀ n, clear228 n := by
  constructor
  · exact fun h => selectedV7228Tail.mp (fun n => h (n+2))
  intro h n
  rcases n with _|(_|n)
  · exact selectedV7218One
  · exact selectedV7227Two
  exact selectedV7228Tail.mpr h n

theorem selectedV7228Next (h : clear228 n) (P : Layer217 scheme217 (n+3)) :
    ∃ M : Layer217 scheme217 (n+4), ∀ {m} (u : Y₇ _⦋m⦌) (a : rank217 u < n+3),
      M.val u (Nat.lt_succ_of_lt a) = P.val u a :=
  selectedV7217Step scheme217 P (selectedV7217Faces scheme217 ((selectedV7228Faces n).mpr h))

theorem selectedV7228Full (h : ∀ n, clear228 n) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  selectedV7227Classification (selectedV7228Tail.mpr h)

theorem selectedV7228Obstruction (h : ¬ right214 decoder215) :
    ∃ n, (∀ m < n, clear228 m) ∧ ∃ (P : Layer217 scheme217 (n+3))
      (y : (Y₇).nonDegenerate (n+3)), ¬ nullRadial227 (n+3) (shell228 P y.val) := by
  classical
  have e : ∃ n, ¬ clear228 n := by
    by_contra! b
    exact h (selectedV7228Full b).1
  refine ⟨Nat.find e,fun _ k => not_not.mp (Nat.find_min e k),?_⟩
  have a := Nat.find_spec e
  unfold clear228 at a
  obtain ⟨P,b⟩ := not_forall.mp a
  exact ⟨P,not_forall.mp b⟩

section Sphere
variable {d : ℕ}

abbrev Vec228 (m : ℕ) := (Fin m → ℝ) × ℝ
def size228 (v : Vec228 d) : ℝ := 2 * ‖v.1‖ + |v.2|
abbrev Unit228 (m : ℕ) := {v : Vec228 m // size228 v = 1}

theorem selectedV7228Size (v : Vec228 d) (t : ℝ) :
    size228 (t • v) = |t| * size228 v := by
  change 2 * ‖t • v.1‖ + |t * v.2| = |t| * (2 * ‖v.1‖ + |v.2|)
  rw [norm_smul,Real.norm_eq_abs,abs_mul]
  ring

theorem selectedV7228Positive (v : Vec228 d) (e : v ≠ 0) : 0 < size228 v := by
  by_contra! h
  unfold size228 at h
  apply e
  exact Prod.ext (norm_eq_zero.mp (by linarith [norm_nonneg v.1,abs_nonneg v.2] : ‖v.1‖ = 0))
    (abs_eq_zero.mp (by linarith [norm_nonneg v.1,abs_nonneg v.2] : |v.2| = 0))

def raw228 (v : Vec228 d) : IndexRadial227 d → ℝ :=
  Sum.elim (Fin.cons (-(∑ i, v.1 i)) v.1) ![-v.2,v.2]

def vector228 (q : ShellRadial227 d) : Vec228 d :=
  (fun i => weightRadial227 d q.val (.inl i.succ) - 1,
    weightRadial227 d q.val (.inr 1) - 1)

theorem selectedV7228Raw (v : Vec228 d) :
    (∑ i, raw228 v (.inl i)) = 0 ∧ (∑ i, raw228 v (.inr i)) = 0 := by
  constructor
  · rw [Fin.sum_univ_succ]
    simp [raw228]
  rw [Fin.sum_univ_two]
  exact neg_add_cancel v.2

theorem selectedV7228Scale (v : Vec228 d) (a : ℝ) (i : IndexRadial227 d) :
    raw228 (a • v) i = a * raw228 v i := by
  cases i with
  | inl j =>
    cases j using Fin.cases with
    | zero => simp [raw228,Finset.mul_sum]
    | succ k => simp [raw228]
  | inr j =>
    fin_cases j
    · change -(a * v.2) = a * -v.2
      rw [mul_neg]
    rfl

theorem selectedV7228Weights (q : ShellRadial227 d) (i : IndexRadial227 d) :
    raw228 (vector228 q) i = weightRadial227 d q.val i - 1 := by
  cases i with
  | inl j =>
    cases j using Fin.cases with
    | succ k => simp [raw228,vector228]
    | zero =>
      have z : (∑ k : Fin (d+1), (width227 d * q.val.1.val k - 1)) = 0 := by
        rw [Finset.sum_sub_distrib,← Finset.mul_sum,q.val.1.property.2,selectedV7227Total d]
        ring
      rw [Fin.sum_univ_succ] at z
      simp only [raw228,Sum.elim_inl,Fin.cons_zero,vector228,weightRadial227]
      linarith
  | inr j =>
    have z := q.val.2.property.2
    rw [Fin.sum_univ_two] at z
    fin_cases j
    · change -(2 * q.val.2.val 1 - 1) = 2 * q.val.2.val 0 - 1
      linarith
    rfl

theorem selectedV7228Nonzero (q : ShellRadial227 d) : 0 < (size228 (vector228 q)) := by
  apply selectedV7228Positive
  intro h
  obtain ⟨i,k⟩ := q.property
  have e := selectedV7228Scale (vector228 q) 0 i
  rw [zero_smul,zero_mul,← h,selectedV7228Weights,k] at e
  norm_num at e

theorem selectedV7228Ray (p q : ShellRadial227 d) (t : ℝ)
    (e : vector228 p = t • vector228 q) : t ≤ 1 := by
  obtain ⟨i,h⟩ := q.property
  have z := selectedV7228Weights p i
  rw [e,selectedV7228Scale,selectedV7228Weights,h] at z
  linarith [selectedV7227RadialPositive d p.val i]

theorem selectedV7228Ext (p q : ShellRadial227 d) (e : vector228 p = vector228 q) : p = q := by
  apply Subtype.ext
  apply selectedV7227RadialPoint
  intro i
  have k := selectedV7228Weights p i
  rw [e,selectedV7228Weights] at k
  linarith

def radial228 (q : ShellRadial227 d) : Unit228 d :=
  ⟨(size228 (vector228 q))⁻¹ • vector228 q,by
    rw [selectedV7228Size,abs_of_pos (inv_pos.mpr (selectedV7228Nonzero q)),
      inv_mul_cancel₀ (selectedV7228Nonzero q).ne']⟩

theorem selectedV7228Recover (p : ShellRadial227 d) :
    (size228 (vector228 p)) • (radial228 p).val = vector228 p :=
  smul_inv_smul₀ (selectedV7228Nonzero p).ne' _

theorem selectedV7228Direction {p q : ShellRadial227 d} (e : radial228 p = radial228 q) :
    (size228 (vector228 p)) ≤ (size228 (vector228 q)) := by
  apply (div_le_one (selectedV7228Nonzero q)).mp
  apply selectedV7228Ray p q
  rw [div_eq_mul_inv,mul_smul]
  exact (selectedV7228Recover p).symm.trans (congrArg (fun z : Unit228 d => size228 (vector228 p) • z.val) e)

theorem selectedV7228RadialInject : Function.Injective (radial228 (d := d)) := by
  intro p q e
  apply selectedV7228Ext
  have k := le_antisymm (selectedV7228Direction e) (selectedV7228Direction e.symm)
  exact (selectedV7228Recover p).symm.trans (by rw [k,e,selectedV7228Recover])

theorem selectedV7228Negative (v : Unit228 d) : ∃ i, raw228 v.val i < 0 := by
  by_contra! h
  have a := (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ)
    (fun i _ => h (.inl i))).mp (selectedV7228Raw v.val).1
  have b := (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ)
    (fun i _ => h (.inr i))).mp (selectedV7228Raw v.val).2
  have e : v.val = 0 := by
    apply Prod.ext
    · funext i
      have k := a i.succ (Finset.mem_univ _)
      simpa [raw228] using k
    exact b 1 (Finset.mem_univ _)
  have u := v.property
  rw [e] at u
  norm_num [size228] at u

theorem selectedV7228RadialOnto : Function.Surjective (radial228 (d := d)) := by
  intro v
  obtain ⟨i,_,k⟩ := Finset.exists_min_image Finset.univ (raw228 v.val) Finset.univ_nonempty
  obtain ⟨j,h⟩ := selectedV7228Negative v
  let t := -raw228 v.val i
  have ht : 0 < t := neg_pos.mpr (lt_of_le_of_lt (k j (Finset.mem_univ _)) h)
  let w := fun r => 1 + raw228 v.val r / t
  have a (r) : 0 ≤ w r := by
    have y : -1 ≤ raw228 v.val r / t := (le_div_iff₀ ht).mpr (by
      unfold t
      linarith [k r (Finset.mem_univ _)])
    unfold w
    linarith
  let p : PrismRadial227 d :=
    (⟨fun r => w (.inl r) / width227 d,fun r => div_nonneg (a _) (selectedV7227Width d).le,by
       unfold w
       rw [← Finset.sum_div,Finset.sum_add_distrib,selectedV7227Total d,← Finset.sum_div,
         (selectedV7228Raw v.val).1,zero_div,add_zero,mul_one,div_self (selectedV7227Width d).ne']⟩,
     ⟨fun r => w (.inr r) / 2,fun r => div_nonneg (a _) (by norm_num),by
       unfold w
       rw [← Finset.sum_div,Finset.sum_add_distrib,← Finset.sum_div,(selectedV7228Raw v.val).2,
         zero_div,add_zero,Fin.sum_univ_two]
       norm_num⟩)
  have eq (r) : weightRadial227 d p r = w r := by
    cases r with
    | inl r => exact mul_div_cancel₀ _ (selectedV7227Width d).ne'
    | inr r => exact mul_div_cancel₀ _ (by norm_num : (2:ℝ) ≠ 0)
  have z : weightRadial227 d p i = 0 := by
    rw [eq]
    change 1 + raw228 v.val i / t = 0
    rw [show raw228 v.val i = -t by unfold t; ring,neg_div,div_self ht.ne']
    ring
  let q : ShellRadial227 d := ⟨p,i,z⟩
  have b : vector228 q = t⁻¹ • v.val := by
    apply Prod.ext
    · funext r
      change weightRadial227 d p (.inl r.succ) - 1 = t⁻¹ * v.val.1 r
      rw [eq]
      simp [w,raw228,div_eq_mul_inv,mul_comm]
    change weightRadial227 d p (.inr 1) - 1 = t⁻¹ * v.val.2
    rw [eq]
    change 1 + v.val.2 / t - 1 = _
    ring
  refine ⟨q,Subtype.ext ?_⟩
  change (size228 (vector228 q))⁻¹ • vector228 q = v.val
  rw [b,selectedV7228Size,abs_of_pos (inv_pos.mpr ht),v.property,mul_one,
    inv_smul_smul₀ (inv_pos.mpr ht).ne']

theorem selectedV7228Continuous : Continuous (radial228 (d := d)) := by
  have h : Continuous (vector228 (d := d)) := by
    unfold vector228 weightRadial227
    simp only [Sum.elim_inl,Sum.elim_inr]
    apply Continuous.prodMk
    · apply continuous_pi
      intro i
      exact (continuous_const.mul ((continuous_apply i.succ).comp
        (continuous_subtype_val.comp (continuous_fst.comp continuous_subtype_val)))).sub continuous_const
    exact (continuous_const.mul ((continuous_apply (1 : Fin 2)).comp
      (continuous_subtype_val.comp (continuous_snd.comp continuous_subtype_val)))).sub continuous_const
  apply Continuous.subtype_mk
  have z : Continuous (fun p : ShellRadial227 d => size228 (vector228 p)) :=
    (continuous_const.mul h.fst.norm).add h.snd.abs
  exact (z.inv₀ (fun p => (selectedV7228Nonzero p).ne')).smul h

local instance : CompactSpace (ShellRadial227 d) :=
  isCompact_iff_compactSpace.mp (selectedV7227RadialClosed d).isCompact

def sphere228 (m : ℕ) : ShellRadial227 m ≃ₜ Unit228 m :=
  Continuous.homeoOfEquivCompactToT2
    (f := Equiv.ofBijective (radial228 (d := m)) ⟨selectedV7228RadialInject,selectedV7228RadialOnto⟩)
    selectedV7228Continuous

def trivial228 (f : C(Unit228 d,X₀)) :=
  ∃ x : X₀, (ContinuousMap.const (Unit228 d) x).Homotopic f

def pin228 : Unit228 d := ⟨(0,-1),by norm_num [size228]⟩


section Pole


def reflect228 (v : Vec228 d) : Vec228 d := (fun i => v.2 - v.1 i,v.2)

theorem selectedV7228Reflect (v : Vec228 d) : reflect228 (reflect228 v) = v := by
  apply Prod.ext
  · funext i
    exact sub_sub_cancel v.2 (v.1 i)
  rfl

theorem selectedV7228Linear (v : Vec228 d) (t : ℝ) :
    reflect228 (t • v) = t • reflect228 v := by
  apply Prod.ext
  · funext i
    exact (mul_sub t v.2 (v.1 i)).symm
  rfl

theorem selectedV7228Strict (p : Unit228 d) : 0 < size228 (reflect228 p.val) := by
  apply selectedV7228Positive
  intro h
  have a := selectedV7228Reflect p.val
  rw [h] at a
  have e := p.property
  rw [← a] at e
  have z : reflect228 (0 : Vec228 d) = 0 := by
    apply Prod.ext
    · funext i
      exact sub_self (0 : ℝ)
    rfl
  rw [z] at e
  norm_num [size228] at e

def swap228 (p : Unit228 d) : Unit228 d :=
  ⟨(size228 (reflect228 p.val))⁻¹ • reflect228 p.val,by
    rw [selectedV7228Size,abs_of_pos (inv_pos.mpr (selectedV7228Strict p)),
      inv_mul_cancel₀ (selectedV7228Strict p).ne']⟩

theorem selectedV7228Involution (p : Unit228 d) : swap228 (swap228 p) = p := by
  apply Subtype.ext
  change (size228 (reflect228 ((size228 (reflect228 p.val))⁻¹ • reflect228 p.val)))⁻¹ •
    reflect228 ((size228 (reflect228 p.val))⁻¹ • reflect228 p.val) = p.val
  rw [selectedV7228Linear,selectedV7228Reflect,selectedV7228Size,
    abs_of_pos (inv_pos.mpr (selectedV7228Strict p)),p.property,mul_one,
    inv_smul_smul₀ (inv_pos.mpr (selectedV7228Strict p)).ne']

theorem selectedV7228Swap : Continuous (swap228 (d := d)) := by
  have h : Continuous (fun p : Unit228 d => reflect228 p.val) := by unfold reflect228; fun_prop
  have k : Continuous (fun p : Unit228 d => size228 (reflect228 p.val)) :=
    (continuous_const.mul h.fst.norm).add h.snd.abs
  apply Continuous.subtype_mk
  exact (k.inv₀ (fun p => (selectedV7228Strict p).ne')).smul h

def turn228 (m : ℕ) : Unit228 m ≃ₜ Unit228 m where
  toFun := swap228
  invFun := swap228
  left_inv := selectedV7228Involution
  right_inv := selectedV7228Involution
  continuous_toFun := selectedV7228Swap
  continuous_invFun := selectedV7228Swap

def globe228 (m : ℕ) := (sphere228 m).trans (turn228 m)

theorem selectedV7228Base :
    (globe228 d).symm pin228 = bottom227 (V₆ 0) := by
  have u : vector228 (bottom227 (V₆ 0 : S₆ d)) = reflect228 (pin228 (d := d)).val := by
    apply Prod.ext
    · funext i
      change width227 d * (V₆ 0 : S₆ d).val i.succ - 1 = (-1 : ℝ) - 0
      rw [show (V₆ 0 : S₆ d).val i.succ = 0 from Pi.single_eq_of_ne (Fin.succ_ne_zero i) (1 : ℝ)]
      ring
    change 2 * (V₆ 0 : S₆ 1).val 1 - 1 = (-1 : ℝ)
    rw [show (V₆ 0 : S₆ 1).val 1 = 0 from Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ)]
    ring
  apply (sphere228 d).injective
  change sphere228 d ((sphere228 d).symm (swap228 pin228)) = radial228 (bottom227 (V₆ 0 : S₆ d))
  rw [Homeomorph.apply_symm_apply]
  apply Subtype.ext
  change (size228 (reflect228 (pin228 (d := d)).val))⁻¹ • reflect228 (pin228 (d := d)).val =
    (size228 (vector228 (bottom227 (V₆ 0 : S₆ d))))⁻¹ • vector228 (bottom227 (V₆ 0 : S₆ d))
  rw [u]

end Pole

theorem selectedV7228Sphere (g : C(ShellRadial227 d,X₀)) :
    nullRadial227 d g ↔ trivial228 (g.comp ⟨(globe228 d).symm,(globe228 d).symm.continuous⟩) := by
  constructor
  · rintro ⟨H,a,b⟩
    let o := Classical.choice (selectedV7227RadialTip d)
    exact ⟨H (0,o),⟨{
                       toFun := fun u => H (u.1,(globe228 d).symm u.2)
                       continuous_toFun := H.continuous.comp
                         (continuous_fst.prodMk ((globe228 d).symm.continuous.comp continuous_snd))
                       map_zero_left := fun _ => a _ o
                       map_one_left := fun _ => b _ }⟩⟩
  rintro ⟨x,⟨H⟩⟩
  let F : C(I × ShellRadial227 d,X₀) := ⟨fun u => H (u.1,globe228 d u.2),
    H.continuous.comp (continuous_fst.prodMk ((globe228 d).continuous.comp continuous_snd))⟩
  refine ⟨F,fun p q => (H.apply_zero (globe228 d p)).trans (H.apply_zero (globe228 d q)).symm,?_⟩
  intro p
  refine (H.apply_one (globe228 d p)).trans ?_
  exact congrArg g ((globe228 d).symm_apply_apply p)

end Sphere

section Cube
variable {d : ℕ}
abbrev Box228 (m : ℕ) := Fin m → I

def pos228 (p : Box228 d) : Fin d → ℝ := fun i => line221 (p i)
def radius228 (p : Box228 d) := ‖pos228 p‖

theorem selectedV7228Radius (p : Box228 d) :
    radius228 p ≤ 1 ∧ (radius228 p = 1 ↔ p ∈ Cube.boundary (Fin d)) := by
  have h : ‖pos228 p‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mpr fun i => by
    rw [Real.norm_eq_abs]
    exact (selectedV7221Line _).1
  refine ⟨h,?_,?_⟩
  · intro e
    by_contra k
    have t : ‖pos228 p‖ < 1 := (pi_norm_lt_iff zero_lt_one).mpr fun i => by
      rw [Real.norm_eq_abs]
      exact (selectedV7221Line (p i)).1.lt_of_ne (fun a => k ⟨i,(selectedV7221Line _).2.mp a⟩)
    exact t.ne e
  rintro ⟨i,u⟩
  have z := norm_le_pi_norm (pos228 p) i
  rw [Real.norm_eq_abs] at z
  exact le_antisymm h (((selectedV7221Line _).2.mpr u).symm.le.trans z)



def chart228 : C(Box228 d,Unit228 d) :=
  ⟨fun p => ⟨(factor221 (radius228 p) • pos228 p,1-2*radius228 p),by
    change 2 * ‖factor221 (radius228 p) • pos228 p‖ + abs (1-2*radius228 p) = 1
    have h := (selectedV7228Radius p).1
    have a : 0 ≤ factor221 (radius228 p) :=
      div_nonneg (sub_nonneg.mpr h) (selectedV7221Den _).le
    rw [norm_smul,Real.norm_eq_abs,abs_of_nonneg a]
    exact selectedV7221Factor _⟩,by
    apply Continuous.subtype_mk
    have u : Continuous (pos228 (d := d)) := by unfold pos228 line221; fun_prop
    have r : Continuous (radius228 (d := d)) := u.norm
    have f : Continuous factor221 := (continuous_const.sub continuous_id).div
      (continuous_id.max (continuous_const.sub continuous_id)) (fun x => (selectedV7221Den x).ne')
    exact ((f.comp r).smul u).prodMk (continuous_const.sub (continuous_const.mul r))⟩

theorem selectedV7228Wall {p : Box228 d} (h : p ∈ Cube.boundary (Fin d)) :
    chart228 p = pin228 := by
  apply Subtype.ext
  change (factor221 (radius228 p) • pos228 p,1-2*radius228 p) = ((0,-1) : Vec228 d)
  rw [(selectedV7228Radius p).2.mpr h]
  norm_num [factor221]

theorem selectedV7228Fibres {p q : Box228 d} (h : chart228 p = chart228 q) :
    p = q ∨ (p ∈ Cube.boundary (Fin d) ∧ q ∈ Cube.boundary (Fin d)) := by
  have e := congrArg Subtype.val h
  change (factor221 (radius228 p) • pos228 p,1-2*radius228 p) =
    (factor221 (radius228 q) • pos228 q,1-2*radius228 q) at e
  have r : radius228 p = radius228 q := by linarith [(Prod.mk.inj e).2]
  by_cases a : radius228 p = 1
  · exact .inr ⟨(selectedV7228Radius p).2.mp a,(selectedV7228Radius q).2.mp (r.symm.trans a)⟩
  have f : 0 < factor221 (radius228 p) :=
    div_pos (sub_pos.mpr ((selectedV7228Radius p).1.lt_of_ne a)) (selectedV7221Den _)
  have k := (Prod.mk.inj e).1
  rw [← r] at k
  left
  funext i
  have t := congrFun k i
  change factor221 (radius228 p) * line221 (p i) = factor221 (radius228 p) * line221 (q i) at t
  have z := mul_left_cancel₀ f.ne' t
  unfold line221 at z
  exact Subtype.ext (by linarith)


theorem selectedV7228Onto [Nonempty (Fin d)] : Function.Surjective (chart228 (d := d)) := by
  rintro ⟨v,h⟩
  let r := (1-v.2)/2
  have u : 1-2*r = v.2 := by unfold r; ring
  change 2 * ‖v.1‖ + |v.2| = 1 at h
  have hr : r ≤ 1 := by unfold r; linarith [neg_le_abs v.2,norm_nonneg v.1]
  have m : ‖v.1‖ = factor221 r * r := by
    have k := selectedV7221Factor r
    rw [u] at k
    linarith
  rcases hr.eq_or_lt with e|e
  · have w : (0 : Box228 d) ∈ Cube.boundary (Fin d) :=
      ⟨Classical.arbitrary _,.inl rfl⟩
    have a : factor221 r = 0 := by simp [e,factor221]
    rw [a,zero_mul] at m
    refine ⟨0,?_⟩
    rw [selectedV7228Wall w]
    exact Subtype.ext (Prod.ext (norm_eq_zero.mp m).symm (by change (-1 : ℝ) = v.2; linarith))
  have f : 0 < factor221 r := div_pos (sub_pos.mpr e) (selectedV7221Den _)
  have get (i : Fin d) : ∃ s, line221 s = v.1 i / factor221 r := by
    have a := norm_le_pi_norm v.1 i
    rw [Real.norm_eq_abs,m] at a
    have k : |v.1 i / factor221 r| ≤ r := by
      rw [abs_div,abs_of_pos f,div_le_iff₀ f,mul_comm]
      exact a
    obtain ⟨b,c⟩ := abs_le.mp (k.trans hr)
    refine ⟨⟨(v.1 i / factor221 r+1)/2,by constructor <;> linarith⟩,?_⟩
    change 2*((v.1 i / factor221 r+1)/2)-1 = _
    ring
  choose p hp using get
  have a : factor221 r • pos228 p = v.1 := by
    funext i
    change factor221 r * line221 (p i) = _
    rw [hp,mul_div_cancel₀ _ f.ne']
  have z := congrArg norm a
  rw [norm_smul,Real.norm_eq_abs,abs_of_pos f,m] at z
  have t : radius228 p = r := mul_left_cancel₀ f.ne' z
  refine ⟨p,Subtype.ext ?_⟩
  change (factor221 (radius228 p) • pos228 p,1-2*radius228 p) = v
  rw [t,a,u]

def basedMap228 (f : C(Unit228 d,X₀)) : GenLoop (Fin d) X₀ (f pin228) :=
  ⟨f.comp chart228,fun _ h => congrArg f (selectedV7228Wall h)⟩

def obstruction228 (f : C(Unit228 d,X₀)) : HomotopyGroup.Pi d X₀ (f pin228) :=
  Quotient.mk (GenLoop.Homotopic.setoid (Fin d) (f pin228)) (basedMap228 f)

def origin228 (f : C(Unit228 d,X₀)) : HomotopyGroup.Pi d X₀ (f pin228) :=
  Quotient.mk (GenLoop.Homotopic.setoid (Fin d) (f pin228)) GenLoop.const

theorem selectedV7228Kill [Nonempty (Fin d)] (f : C(Unit228 d,X₀))
    (h : origin228 f = obstruction228 f) : trivial228 f := by
  have a : (ContinuousMap.const (Box228 d) (f pin228)).HomotopicRel
      (f.comp chart228) (Cube.boundary (Fin d)) :=
    Quotient.exact (s := GenLoop.Homotopic.setoid (Fin d) (f pin228)) h
  obtain ⟨H⟩ := a
  let U : C(I × Box228 d,X₀) := ⟨H,H.continuous⟩
  let c : C(I × Box228 d,I × Unit228 d) :=
    ⟨fun z => (z.1,chart228 z.2),continuous_fst.prodMk (chart228.continuous.comp continuous_snd)⟩
  have sur : Function.Surjective c := by
    rintro ⟨t,q⟩
    obtain ⟨p,rfl⟩ := selectedV7228Onto q
    exact ⟨(t,p),rfl⟩
  have k (p q) (e : c p = c q) : U p = U q := by
    obtain ⟨t,x⟩ := p
    obtain ⟨s,y⟩ := q
    change (t,chart228 x) = (s,chart228 y) at e
    obtain ⟨rfl,b⟩ := Prod.mk.inj e
    rcases selectedV7228Fibres b with rfl|⟨i,j⟩
    · rfl
    exact (H.eq_fst t i).trans (H.eq_fst t j).symm
  obtain ⟨F,b⟩ := selectedV7220Descend c sur U k
  refine ⟨f pin228,⟨{
                    toFun := F
                    continuous_toFun := F.continuous
                    map_zero_left := ?_
                    map_one_left := ?_ }⟩⟩
  · intro x
    obtain ⟨p,rfl⟩ := selectedV7228Onto x
    exact (b (0,p)).trans (H.apply_zero p)
  intro x
  obtain ⟨p,rfl⟩ := selectedV7228Onto x
  exact (b (1,p)).trans (H.apply_one p)

end Cube

def test228 (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :=
  (shell228 P y).comp ⟨(globe228 (n+3)).symm,(globe228 (n+3)).symm.continuous⟩

theorem selectedV7228Local (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌)
    (e : origin228 (test228 P y) = obstruction228 (test228 P y)) :
    accepts228 P y :=
  (selectedV7228Accept P y).mpr ((selectedV7228Sphere _).mpr (selectedV7228Kill _ e))

def vanishes228 := ∀ (n : ℕ) (x : X₀), Subsingleton (HomotopyGroup.Pi (n+3) X₀ x)

theorem selectedV7228Clear (h : vanishes228) (m : ℕ) : clear228 m := by
  intro P y
  apply (selectedV7228Accept P y.val).mp
  exact selectedV7228Local P y.val ((h m _).elim _ _)

theorem selectedV7228Classification (h : vanishes228) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  selectedV7228Full (selectedV7228Clear h)

theorem selectedV7228Witness (h : ¬ right214 decoder215) :
    ∃ n, (∀ m < n, clear228 m) ∧ ∃ (P : Layer217 scheme217 (n+3))
      (y : (Y₇).nonDegenerate (n+3)),
      origin228 (test228 P y.val) ≠ obstruction228 (test228 P y.val) := by
  obtain ⟨m,a,P,y,k⟩ := selectedV7228Obstruction h
  exact ⟨m,a,P,y,fun e => k ((selectedV7228Accept _ _).mp (selectedV7228Local _ _ e))⟩


theorem selectedV7228Pole (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :
    test228 P y pin228 = o₀ := by
  change shell228 P y ((globe228 (n+3)).symm pin228) = o₀
  rw [selectedV7228Base]
  exact (selectedV7228Trace P y (core228 P y) (selectedV7228Fit P y) (.inl (V₆ 0))).trans
    (selectedV7133Vertex _ 0)

def basedVanish228 := ∀ m : ℕ, Subsingleton (HomotopyGroup.Pi (m+3) X₀ o₀)

theorem selectedV7228Based (h : basedVanish228) (m : ℕ) : clear228 m := by
  intro P y
  have t : Subsingleton (HomotopyGroup.Pi (m+3) X₀ (test228 P y.val pin228)) := by
    rw [selectedV7228Pole]
    exact h m
  exact (selectedV7228Accept P y.val).mp (selectedV7228Local P y.val (t.elim _ _))

theorem selectedV7228OnlyBase (h : basedVanish228) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  selectedV7228Full (selectedV7228Based h)

theorem selectedV7228NoGo (h : ¬ right214 decoder215) :
    ∃ m, (∀ k < m, clear228 k) ∧ Nontrivial (HomotopyGroup.Pi (m+3) X₀ o₀) := by
  obtain ⟨m,a,P,y,e⟩ := selectedV7228Witness h
  refine ⟨m,a,?_⟩
  rw [← selectedV7228Pole P y.val]
  exact ⟨⟨_,_,e⟩⟩


section Exact
variable {d : ℕ}

def blend228 (p : S₆ d) : C(I × S₆ d,S₆ d) :=
  ⟨fun u => ⟨fun i => (1-u.1.val)*p.val i + u.1.val*u.2.val i,by
    constructor
    · intro i
      exact add_nonneg (mul_nonneg (sub_nonneg.mpr u.1.property.2) (p.property.1 i))
        (mul_nonneg u.1.property.1 (u.2.property.1 i))
    rw [Finset.sum_add_distrib,← Finset.mul_sum,← Finset.mul_sum,p.property.2,u.2.property.2]
    ring⟩,by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).mul continuous_const).add
      ((continuous_subtype_val.comp continuous_fst).mul ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_snd)))⟩

theorem selectedV7228Blend (p q : S₆ d) (t : I) :
    blend228 p (0,q) = p ∧ blend228 p (1,q) = q ∧ blend228 p (t,p) = p := by
  refine ⟨Subtype.ext ?_,Subtype.ext ?_,Subtype.ext ?_⟩ <;> funext i <;>
    simp [blend228] <;> ring

def shrink228 (p : PrismRadial227 d) : C(I × PrismRadial227 d,PrismRadial227 d) :=
  ⟨fun u => (blend228 p.1 (u.1,u.2.1),blend228 p.2 (u.1,u.2.2)),
    ((blend228 p.1).continuous.comp (continuous_fst.prodMk (continuous_fst.comp continuous_snd))).prodMk
      ((blend228 p.2).continuous.comp (continuous_fst.prodMk (continuous_snd.comp continuous_snd)))⟩

theorem selectedV7228Contract (p q : PrismRadial227 d) (t : I) :
    shrink228 p (0,q) = p ∧ shrink228 p (1,q) = q ∧ shrink228 p (t,p) = p := by
  obtain ⟨a,b,c⟩ := selectedV7228Blend p.1 q.1 t
  obtain ⟨x,y,z⟩ := selectedV7228Blend p.2 q.2 t
  exact ⟨Prod.ext a x,Prod.ext b y,Prod.ext c z⟩

theorem selectedV7228Return (g : C(ShellRadial227 d,X₀)) (h : nullRadial227 d g) :
    let f := g.comp (⟨(globe228 d).symm,(globe228 d).symm.continuous⟩ : C(Unit228 d,ShellRadial227 d))
    origin228 f = obstruction228 f := by
  intro f
  obtain ⟨F,r⟩ := (selectedV7227RadialCone d g).mp h
  let p := (globe228 d).symm pin228
  let b : C(Box228 d,ShellRadial227 d) :=
    ⟨fun x => (globe228 d).symm (chart228 x),(globe228 d).symm.continuous.comp chart228.continuous⟩
  let H : C(I × Box228 d,X₀) := F.comp ((shrink228 p.val).comp
    ⟨fun u => (u.1,(b u.2).val),continuous_fst.prodMk
      (continuous_subtype_val.comp (b.continuous.comp continuous_snd))⟩)
  apply Quotient.sound (s := GenLoop.Homotopic.setoid (Fin d) (f pin228))
  change (ContinuousMap.const (Box228 d) (f pin228)).HomotopicRel (f.comp chart228) (Cube.boundary (Fin d))
  refine ⟨{
    toFun := H
    continuous_toFun := H.continuous
    map_zero_left := fun x => (congrArg F (selectedV7228Contract p.val (b x).val 0).1).trans (r p)
    map_one_left := fun x => (congrArg F (selectedV7228Contract p.val (b x).val 1).2.1).trans (r (b x))
    prop' := ?_ }⟩
  intro t x hx
  have e : b x = p := congrArg (globe228 d).symm (selectedV7228Wall hx)
  change F (shrink228 p.val (t,(b x).val)) = g p
  rw [e,(selectedV7228Contract p.val p.val t).2.2,r]

end Exact

theorem selectedV7228Exact (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :
    accepts228 P y ↔ origin228 (test228 P y) = obstruction228 (test228 P y) :=
  ⟨fun h => selectedV7228Return _ ((selectedV7228Accept P y).mp h),selectedV7228Local P y⟩

theorem selectedV7228All : extension217 ↔ ∀ (m : ℕ) (P : Layer217 scheme217 (m+3))
    (y : (Y₇).nonDegenerate (m+3)),
    origin228 (test228 P y.val) = obstruction228 (test228 P y.val) := by
  rw [selectedV7228Extension]
  exact ⟨fun h m P y => selectedV7228Return _ (h m P y),
    fun h m P y => (selectedV7228Accept P y.val).mp (selectedV7228Local P y.val (h m P y))⟩

#print axioms selectedV7228Zero
#print axioms selectedV7228Read
#print axioms selectedV7228Inject
#print axioms selectedV7228Cover
#print axioms selectedV7228Square
#print axioms selectedV7228Cross
#print axioms selectedV7228Double
#print axioms selectedV7228Ordered
#print axioms selectedV7228Seam
#print axioms selectedV7228Enter
#print axioms selectedV7228CoverOnto
#print axioms selectedV7228Bottom
#print axioms selectedV7228Top
#print axioms selectedV7228Paste
#print axioms selectedV7228Trace
#print axioms selectedV7228Unique
#print axioms selectedV7228Cone
#print axioms selectedV7228Fit
#print axioms selectedV7228Core
#print axioms selectedV7228Canonical
#print axioms selectedV7228Accept
#print axioms selectedV7228Old
#print axioms selectedV7228Degenerate
#print axioms selectedV7228Faces
#print axioms selectedV7228Tail
#print axioms selectedV7228Extension
#print axioms selectedV7228Next
#print axioms selectedV7228Full
#print axioms selectedV7228Obstruction
#print axioms selectedV7228Size
#print axioms selectedV7228Positive
#print axioms selectedV7228Raw
#print axioms selectedV7228Scale
#print axioms selectedV7228Weights
#print axioms selectedV7228Nonzero
#print axioms selectedV7228Ray
#print axioms selectedV7228Ext
#print axioms selectedV7228Recover
#print axioms selectedV7228Direction
#print axioms selectedV7228RadialInject
#print axioms selectedV7228Negative
#print axioms selectedV7228RadialOnto
#print axioms selectedV7228Continuous
#print axioms selectedV7228Reflect
#print axioms selectedV7228Linear
#print axioms selectedV7228Strict
#print axioms selectedV7228Involution
#print axioms selectedV7228Swap
#print axioms selectedV7228Base
#print axioms selectedV7228Sphere
#print axioms selectedV7228Radius
#print axioms selectedV7228Wall
#print axioms selectedV7228Fibres
#print axioms selectedV7228Onto
#print axioms selectedV7228Kill
#print axioms selectedV7228Local
#print axioms selectedV7228Clear
#print axioms selectedV7228Classification
#print axioms selectedV7228Witness
#print axioms selectedV7228Pole
#print axioms selectedV7228Based
#print axioms selectedV7228OnlyBase
#print axioms selectedV7228NoGo
#print axioms selectedV7228Blend
#print axioms selectedV7228Contract
#print axioms selectedV7228Return
#print axioms selectedV7228Exact
#print axioms selectedV7228All
end
end KUOS.Architecture.QiC60KanV7228
