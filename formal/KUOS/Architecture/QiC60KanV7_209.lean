import KUOS.Architecture.QiC60KanV7_208

/-! The pulled-back parity class, the paired circle torsors and realization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7209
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
set_option maxHeartbeats 4000000
noncomputable section


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "v₇" => selectedV7137Vector
local notation "Z₇" => selectedV7137Phase
local notation "D₇" => selectedV7137FiberSet
local notation "r₇" => selectedV7137Pick
local notation "s₇" => selectedV7137Scale
local notation "R₉" => selectedV7143Simplex
local notation "T₉" => selectedV7136Phase
local notation "K₉" => selectedV7136Face
local notation "I₉" => selectedV7136Insert
local notation "g₉" => selectedV7120Section
variable {A : SSet.{0}}

/-! A single degree-two cochain. We test the differential only in degree
three, including the degenerate tetrahedra. No lift appears in the test. -/
def at209 (f : A ⟶ bar207) (x : A _⦋n⦌) : Bar207 n := f.app _ x

def op209 (u : J m →o J n) : op ⦋n⦌ ⟶ op ⦋m⦌ :=
  let a : ⦋m⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk u
  a.op

def sub209 (x : A _⦋n⦌) (u : J m →o J n) : A _⦋m⦌ :=
  A.map (op209 u) x

def tri209 (i j k : J n) (a : i ≤ j) (b : j ≤ k) : Fin 3 →o J n :=
  (selectedV7123Tuple i j k k a b le_rfl).comp (SimplexCategory.δ (3 : Fin 4)).toOrderHom

def co209 (c : A _⦋2⦌ → M₂) (x : A _⦋n⦌) (i j k : J n) :=
  if h : i ≤ j ∧ j ≤ k then c (sub209 x (tri209 i j k h.1 h.2)) else 0

theorem selectedV7209Sub (x : A _⦋n⦌) (u : J m →o J n) (f : A ⟶ bar207) :
    at209 f (sub209 x u) = restrict207 u (at209 f x) :=
  ConcreteCategory.congr_hom (f.naturality (op209 u)) x

theorem selectedV7209Tri (c : A _⦋2⦌ → M₂) (x : A _⦋n⦌) (u : J m →o J n)
    (i j k : J m) (a : i ≤ j) (b : j ≤ k) :
    co209 c (sub209 x u) i j k = co209 c x (u i) (u j) (u k) := by
  rw [co209,dif_pos ⟨a,b⟩,co209,dif_pos ⟨u.monotone a,u.monotone b⟩]
  have e : tri209 (u i) (u j) (u k) (u.monotone a) (u.monotone b) =
      u.comp (tri209 i j k a b) := by
    ext l
    fin_cases l <;> rfl
  rw [e]
  let p : ⦋m⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk u
  let q : ⦋2⦌ ⟶ ⦋m⦌ := SimplexCategory.Hom.mk (tri209 i j k a b)
  exact congrArg c (ConcreteCategory.congr_hom (A.map_comp p.op q.op).symm x)

def test209 (f : A ⟶ bar207) (c : A _⦋2⦌ → M₂) : Prop :=
  (∀ (d : ℕ) (x : A _⦋d⦌) (i j k : J d), j ≤ i ∨ k ≤ j → co209 c x i j k = 0) ∧
  ∀ x : A _⦋3⦌,
    let b := co209 c x
    let t := transport207 (at209 f x)
    b 0 1 2 + b 0 2 3 = action206 (t 0 1) (b 1 2 3) + b 0 1 3 +
                    standard207 (t 0 1) (t 1 2) (t 2 3)

theorem selectedV7209Field (f : A ⟶ bar207) (c : A _⦋2⦌ → M₂) (h : test209 f c)
    (x : A _⦋n⦌) : Field207 standard207 (at209 f x) (co209 c x) := by
  refine ⟨h.1 n x,?_⟩
  intro i j k l a b d
  let u := selectedV7123Tuple i j k l a b d
  have e := h.2 (sub209 x u)
  dsimp only at e
  rw [selectedV7209Sub,selectedV7209Tri c x u 0 1 2 (by decide) (by decide),
    selectedV7209Tri c x u 0 2 3 (by decide) (by decide),
    selectedV7209Tri c x u 1 2 3 (by decide) (by decide),
    selectedV7209Tri c x u 0 1 3 (by decide) (by decide)] at e
  exact e

theorem selectedV7209Natural (f : A ⟶ bar207) (c : A _⦋2⦌ → M₂) (h : test209 f c)
    (x : A _⦋n⦌) (u : J m →o J n) (i j k : J m) :
    co209 c (sub209 x u) i j k = co209 c x (u i) (u j) (u k) := by
  by_cases e : i ≤ j ∧ j ≤ k
  · exact selectedV7209Tri c x u i j k e.1 e.2
  have l : j ≤ i ∨ k ≤ j := by omega
  rw [h.1 _ _ _ _ _ l,h.1 n x (u i) (u j) (u k) (l.imp (fun w => u.monotone w) (fun w => u.monotone w))]

def lift209 (f : A ⟶ bar207) (c : A _⦋2⦌ → M₂) (h : test209 f c) : A ⟶ N₆ where
  app i := TypeCat.ofHom fun x =>
    unpack207 (at209 f (n := i.unop.len) x) (co209 c x) (selectedV7209Field f c h x)
  naturality i j a := by
    obtain ⟨⟨n⟩⟩ := i
    obtain ⟨⟨m⟩⟩ := j
    apply ConcreteCategory.hom_ext
    intro x
    let u := a.unop.toOrderHom
    change unpack207 (at209 f (sub209 x u)) _ (selectedV7209Field f c h _) =
      P₆ u (unpack207 (at209 f x) _ (selectedV7209Field f c h x))
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      dsimp only [unpack207]
      rw [selectedV7209Sub]
      rfl
    funext i j k
    dsimp only [unpack207]
    rw [selectedV7209Sub,selectedV7209Natural f c h]
    rfl

theorem selectedV7209Lift (f : A ⟶ bar207) (c : A _⦋2⦌ → M₂) (h : test209 f c) :
    lift209 f c h ≫ project207 = f := by
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  apply Subtype.ext
  funext i j
  exact (selectedV7120SectionLaw ((at209 f x).val i j) false).1

def read209 (s : A ⟶ N₆) (x : A _⦋n⦌) : D₆ n := normal207 (s.app _ x)

theorem selectedV7209Read (s : A ⟶ N₆) (x : A _⦋n⦌) (u : J m →o J n) :
    read209 s (sub209 x u) = P₆ u (read209 s x) := by
  have e : (s.app _ (sub209 x u) : D₆ m) = P₆ u (s.app _ x) :=
    ConcreteCategory.congr_hom (s.naturality (op209 u)) x
  rw [read209,e,(selectedV7207Coordinates _ u).1]
  rfl

def face209 (s : A ⟶ N₆) (x : A _⦋2⦌) := value207 (read209 s x) 0 1 2

theorem selectedV7209Face (s : A ⟶ N₆) (x : A _⦋n⦌) :
    co209 (face209 s) x = value207 (read209 s x) := by
  funext i j k
  unfold co209
  split
  · rw [face209,selectedV7209Read]
    rfl
  rename_i a
  have d : j ≤ i ∨ k ≤ j := by
    by_cases h : i ≤ j
    · exact Or.inr (le_of_not_ge (fun w => a ⟨h,w⟩))
    exact Or.inl (le_of_not_ge h)
  exact ((selectedV7207Field (read209 s x) (selectedV7207Small _)).1 i j k d).symm

theorem selectedV7209Exact (f : A ⟶ bar207) :
    (∃ c, test209 f c) ↔ ∃ s : A ⟶ N₆, s ≫ project207 = f := by
  constructor
  · rintro ⟨c,h⟩
    exact ⟨_,selectedV7209Lift f c h⟩
  rintro ⟨s,rfl⟩
  have e (d : ℕ) (x : A _⦋d⦌) :
      Field207 standard207 (at209 (s ≫ project207) x) (co209 (face209 s) x) := by
    have w : at209 (s ≫ project207) x = base207 (read209 s x) :=
      (selectedV7208Move (s.app _ x) (fun _ => 1)).symm
    rw [w,selectedV7209Face]
    exact selectedV7207Field _ (selectedV7207Small _)
  exact ⟨face209 s,fun d x => (e d x).1,fun x => (e 3 x).2 0 1 2 3 (by decide)
    (by decide) (by decide)⟩

theorem selectedV7209Nonzero : ¬ ∃ c, test209 (𝟙 bar207) c :=
  fun h => selectedV7207NoRightInverse ((selectedV7209Exact _).mp h)

theorem selectedV7209Pull (f : A ⟶ bar207) {B : SSet.{0}} (g : B ⟶ A)
    (h : ∃ c, test209 f c) : ∃ c, test209 (g ≫ f) c := by
  obtain ⟨s,rfl⟩ := (selectedV7209Exact f).mp h
  exact (selectedV7209Exact _).mpr ⟨g ≫ s,Category.assoc _ _ _⟩

/-! Pair the two lifts, retaining the half-integral defect of changing
sheet. The integral ambiguity cancels on *all* simplex operators. -/
theorem selectedV7209Flip (q : D₆ n) (b : Bool) (i : J n) :
    c₇ q (!b) i = !(c₇ q b i) := by
  unfold selectedV7136Color
  cases b <;> cases selectedV7129Color q i <;> rfl

theorem selectedV7209Double (q : D₆ n) (b : Bool) (i j k : J n) (a : i ≤ j) (h : j ≤ k) :
    2 * (K₉ q b i j k + K₉ q (!b) i j k) =
      q.val.1 i j + q.val.1 j k - q.val.1 i k := by
  have e : q.val.1 i j + q.val.1 j k = q.val.1 i k +
      2 * ((q.val.2 i j k).1 + (q.val.2 i j k).2) := q.property.2.2.1 i j k a h
  unfold selectedV7136Face
  rw [selectedV7209Flip]
  cases c₇ q b i <;> simp only [selectedV7136Read,Bool.not_true,Bool.not_false,
    Bool.false_eq_true,↓reduceIte] <;> omega

def dir209 (q : D₆ n) (j l : J n) := q.val.1 j l - q.val.1 l j

theorem selectedV7209Insert (q : D₆ n) (b : Bool) (j l : J n) :
    2 * (I₉ q b 0 j l + I₉ q (!b) 0 j l) =
      q.val.1 0 j + dir209 q j l - q.val.1 0 l := by
  unfold selectedV7136Insert dir209
  rw [selectedV7136Thin q b l 0 j (.inl (Fin.zero_le _)),
    selectedV7136Thin q (!b) l 0 j (.inl (Fin.zero_le _))]
  rcases le_total j l with h|h
  · rw [selectedV7136Thin q b 0 l j (.inr h),selectedV7136Thin q (!b) 0 l j (.inr h),
      q.property.1 l j h]
    have := selectedV7209Double q b 0 j l (Fin.zero_le _) h
    omega
  rw [selectedV7136Thin q b 0 j l (.inr h),selectedV7136Thin q (!b) 0 j l (.inr h),
    q.property.1 j l h]
  have := selectedV7209Double q b 0 l j (Fin.zero_le _) h
  omega

def mean209 (q : D₆ n) (x : S₆ n) (j : J n) : ℝ := ∑ l, x.val l * (dir209 q j l : ℝ)

theorem selectedV7209Sum (q : D₆ n) (b : Bool) (j : J n) (x : S₆ n) :
    2 * (T₉ q b 0 j x + T₉ q (!b) 0 j x) =
      (q.val.1 0 j : ℝ) + mean209 q x j - mean209 q x 0 := by
  have e : (q.val.1 0 j : ℝ) = ∑ l, x.val l * (q.val.1 0 j : ℝ) := by
    rw [← Finset.sum_mul,x.property.2,one_mul]
  rw [e]
  simp only [selectedV7136Phase,ContinuousMap.coe_mk,mean209,← Finset.sum_add_distrib,
    ← Finset.sum_sub_distrib,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro l _
  have h : (2 : ℝ) * ((I₉ q b 0 j l : ℝ) + (I₉ q (!b) 0 j l : ℝ)) =
      (q.val.1 0 j : ℝ) + (dir209 q j l : ℝ) - (q.val.1 0 l : ℝ) := by
    exact_mod_cast selectedV7209Insert q b j l
  rw [show dir209 q 0 l = q.val.1 0 l by
    rw [dir209,q.property.1 l 0 (Fin.zero_le _),sub_zero]]
  linear_combination x.val l * h

def phase209 (q : D₆ n) (b : Bool) (x : S₆ n) : A₁ :=
  π₃ ((mean209 q x 0 + (g₉ b : ℝ)) / 2)

theorem selectedV7209Mean (f : J m →o J n) (q : D₆ n) (x : S₆ m) :
    mean209 (P₆ f q) x 0 = mean209 q (M₆ f x) (f 0) :=
  (selectedV7129Sum f x (fun i => (dir209 q (f 0) i : ℝ))).symm

theorem selectedV7209Integer (g : ℤ) (b : Bool) :
    ∃ z : ℤ, g₉ (xor b (selectedV7120Parity g)) - g₉ b - g = 2 * z := by
  refine ⟨(g₉ (xor b (selectedV7120Parity g)) - g₉ b - g)/2,?_⟩
  cases b <;> unfold selectedV7120Section selectedV7120Parity <;> simp <;>
    split <;> omega

theorem selectedV7209Change (f : J m →o J n) (q : D₆ n) (b : Bool) (x : S₆ m) :
    phase209 (P₆ f q) (c₇ q b (f 0)) x = phase209 q b (M₆ f x) +
      U₇ q b 0 (f 0) (M₆ f x) + U₇ q (!b) 0 (f 0) (M₆ f x) := by
  obtain ⟨z,h⟩ := selectedV7209Integer (q.val.1 0 (f 0)) b
  have a : (g₉ (c₇ q b (f 0)) : ℝ) - (g₉ b : ℝ) - (q.val.1 0 (f 0) : ℝ) = 2 * (z : ℝ) := by
    unfold selectedV7136Color selectedV7129Color
    exact_mod_cast h
  simp only [phase209,selectedV7209Mean,selectedV7136Transition,ContinuousMap.coe_mk,
    ← AddCircle.coe_add]
  rw [← sub_eq_zero,← AddCircle.coe_sub]
  refine Eq.trans (congrArg π₃ ?_) (selectedV7131Zero z)
  linarith only [a,selectedV7209Sum q b (f 0) (M₆ f x)]

def half209 : A₁ := π₃ (1/2)

theorem selectedV7209Swap (q : D₆ n) (b : Bool) (x : S₆ n) :
    phase209 q (!b) x = phase209 q b x + half209 := by
  rw [phase209,phase209,half209,← AddCircle.coe_add,← sub_eq_zero,← AddCircle.coe_sub]
  refine Eq.trans (congrArg π₃ ?_) (selectedV7131Zero (-(g₉ b)))
  cases b <;> norm_num [selectedV7120Section] <;> ring

theorem selectedV7209Half : half209 ≠ 0 := by
  intro h
  obtain ⟨z,e⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp h
  rw [zsmul_eq_mul,mul_one] at e
  have a : (0 : ℤ) < z := by exact_mod_cast (show (0 : ℝ) < z by linarith)
  have b : z < (1 : ℤ) := by exact_mod_cast (show (z : ℝ) < 1 by linarith)
  omega

def entry209 (q : D₆ n) (b : Bool) (x : S₆ n) (i j : ℝ) : ℂ :=
  (AddCircle.toCircle (phase209 q b x) : ℂ) * (v₇ q b x i * v₇ q (!b) x j)

theorem selectedV7209Pair (f : J m →o J n) (q : D₆ n) (b : Bool) (x : S₆ m) :
    entry209 (P₆ f q) (c₇ q b (f 0)) x = entry209 q b (M₆ f x) := by
  funext i j
  rw [entry209,entry209,selectedV7209Change,AddCircle.toCircle_add,
    AddCircle.toCircle_add,selectedV7137Map,selectedV7137Map,selectedV7209Flip]
  simp only [selectedV7137Scale,selectedV7137Phase,Circle.coe_mul]
  ring

theorem selectedV7209Global :
    ∃ P : B₆ → ℝ → ℝ → ℂ, ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      P (L₇ q b x) = entry209 q b x :=
  selectedV7137Descend (fun _ => entry209) selectedV7209Pair

def pair209 := Classical.choose selectedV7209Global

theorem selectedV7209Chart (q : D₆ n) (b : Bool) (x : S₆ n) :
    pair209 (L₇ q b x) = entry209 q b x :=
  Classical.choose_spec selectedV7209Global _ q b x

theorem selectedV7209Continuous (i j : ℝ) : Continuous (fun p => pair209 p i j) := by
  apply selectedV7137Cont
  intro k q b
  simp only [selectedV7209Chart,entry209]
  have h : Continuous (fun x : S₆ k => mean209 q x 0) := by
    apply continuous_finset_sum
    intro l _
    exact ((continuous_apply l).comp continuous_subtype_val).mul continuous_const
  have a : Continuous (phase209 q b) :=
    (AddCircle.isCoveringMap_coe (1 : ℝ)).continuous.comp
      ((h.add continuous_const).div_const 2)
  exact (continuous_subtype_val.comp (AddCircle.continuous_toCircle.comp a)).mul
    (((continuous_apply i).comp (v₇ q b).continuous).mul
    ((continuous_apply j).comp (v₇ q (!b)).continuous))

local notation "E₉" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "V₉" => selectedV7129Vector
local notation "P₉" => selectedV7129Proj

def neg209 (v : E₆) : E₆ := ⟨-v.val,by
  obtain ⟨i,h⟩ := v.property
  exact ⟨i,neg_ne_zero.mpr h⟩⟩

theorem selectedV7209Neg (v : E₆) : P₉ (neg209 v) = P₉ v := by
  apply Subtype.ext
  funext i j
  exact neg_mul_neg _ _

def deck209 (p : B₆) : B₆ :=
  ⟨(p.val.1,neg209 p.val.2),(selectedV7209Neg _).trans p.property⟩

theorem selectedV7209Deck (q : D₆ n) (b : Bool) (x : S₆ n) :
    deck209 (L₇ q b x) = L₇ q (!b) x := by
  apply Subtype.ext
  refine Prod.ext rfl (Subtype.ext ?_)
  funext t
  change -selectedV7129Signal (c₇ q b) x.val t =
    selectedV7129Signal (c₇ q (!b)) x.val t
  rw [show c₇ q (!b) = fun i => xor true (c₇ q b i) by
    funext i
    rw [selectedV7209Flip]
    cases c₇ q b i <;> rfl,selectedV7129Flip]
  simp [selectedV7129Sign]

theorem selectedV7209Skew (p : B₆) (i j : ℝ) :
    pair209 (deck209 p) j i = (AddCircle.toCircle half209 : ℂ) * pair209 p i j := by
  obtain ⟨k,q,b,x,rfl⟩ := selectedV7137Present p
  rw [selectedV7209Deck,selectedV7209Chart,selectedV7209Chart,entry209,entry209,
    selectedV7209Swap,AddCircle.toCircle_add,Circle.coe_mul,Bool.not_not]
  ring

def matches209 (p : B₆) (v w : ℝ → ℂ) (a : A₁) : Prop :=
  ∀ i j, pair209 p i j = (AddCircle.toCircle a : ℂ) * (v i * w j)

theorem selectedV7209Ratio (p : B₆) (v w : ℝ → ℂ) (hv : v ∈ D₇ p)
    (hw : w ∈ D₇ (deck209 p)) : ∃ a, matches209 p v w a := by
  obtain ⟨k,q,b,x,rfl⟩ := selectedV7137Present p
  rw [selectedV7209Deck,selectedV7137Cell] at hw
  rw [selectedV7137Cell] at hv
  obtain ⟨a,rfl⟩ := hv
  obtain ⟨d,rfl⟩ := hw
  let z := AddCircle.toCircle (phase209 q b x) / (a*d)
  refine ⟨(E₉).symm z,?_⟩
  intro i j
  have e : AddCircle.toCircle ((E₉).symm z) * (a*d) = AddCircle.toCircle (phase209 q b x) := by
    rw [← AddCircle.homeomorphCircle_apply (one_ne_zero : (1 : ℝ) ≠ 0),
      (E₉).apply_symm_apply]
    exact div_mul_cancel _ _
  rw [selectedV7209Chart,entry209,← e]
  simp only [Circle.coe_mul,selectedV7137Scale]
  ring

theorem selectedV7209Unique {p : B₆} {v w : ℝ → ℂ} {a b : A₁}
    (hv : v ∈ D₇ p) (hw : w ∈ D₇ (deck209 p))
    (l : matches209 p v w a) (r : matches209 p v w b) : a = b := by
  obtain ⟨i,hi⟩ := (selectedV7137Regular _ _ hv).2
  obtain ⟨j,hj⟩ := (selectedV7137Regular _ _ hw).2
  apply (E₉).injective
  rw [AddCircle.homeomorphCircle_apply,AddCircle.homeomorphCircle_apply]
  exact Subtype.ext (mul_right_cancel₀ (mul_ne_zero hi hj) ((l i j).symm.trans (r i j)))

theorem selectedV7209Reverse {p : B₆} {v w : ℝ → ℂ} {a : A₁} (h : matches209 p v w a) :
    matches209 (deck209 p) w v (half209 + a) := by
  intro i j
  rw [selectedV7209Skew,h,AddCircle.toCircle_add,Circle.coe_mul]
  ring

theorem selectedV7209Family {Y : Type} [TopologicalSpace Y] (p : C(Y,B₆))
    (v w : C(Y,ℝ → ℂ)) (hv : ∀ y, v y ∈ D₇ (p y))
    (hw : ∀ y, w y ∈ D₇ (deck209 (p y))) :
    ∃ a : C(Y,A₁), ∀ y, matches209 (p y) (v y) (w y) (a y) := by
  choose a ha using fun y => selectedV7209Ratio _ _ _ (hv y) (hw y)
  refine ⟨⟨a,?_⟩,ha⟩
  have c : Continuous fun y => (AddCircle.toCircle (a y) : ℂ) := by
    apply continuous_iff_continuousAt.mpr
    intro y
    obtain ⟨i,hi⟩ := (selectedV7137Regular _ _ (hv y)).2
    obtain ⟨j,hj⟩ := (selectedV7137Regular _ _ (hw y)).2
    let d := fun z => v z i * w z j
    have cd : Continuous d := ((continuous_apply i).comp v.continuous).mul
      ((continuous_apply j).comp w.continuous)
    have e : d y ≠ 0 := mul_ne_zero hi hj
    refine (((selectedV7209Continuous i j).comp p.continuous).continuousAt.div
      cd.continuousAt e).congr_of_eventuallyEq ?_
    filter_upwards [cd.continuousAt.eventually_ne e] with z hz
    exact (eq_div_iff hz).mpr (ha z i j).symm
  have h : Continuous (fun y => E₉ (a y)) := by
    simp only [AddCircle.homeomorphCircle_apply]
    exact continuous_induced_rng.mpr c
  exact ((E₉).symm.continuous.comp h).congr (fun y => (E₉).symm_apply_apply (a y))

/-! An actual detector on the realized base, and path transport.
No comparison between a strict pullback and a realized path fibre is assumed. -/
local notation "Y₉" => (SSet.toTop.obj bar207)
local notation "p₉" => (SSet.toTop.map project207)

def vec209 (e : Bar207 n) := V₉ (e.val 0)

def matrix209 (e : Bar207 n) : C(S₆ n,Y₆) :=
  ⟨fun x => P₉ (vec209 e x),selectedV7129Continuous.comp (vec209 e).continuous⟩

theorem selectedV7209Matrix (u : J m →o J n) (e : Bar207 n) (x : S₆ m) :
    matrix209 (restrict207 u e) x = matrix209 e (M₆ u x) := by
  obtain ⟨q,rfl⟩ := selectedV7207OntoBase n e
  exact selectedV7129Natural u q x

def detector209 : bar207 ⟶ TopCat.toSSet.obj Y₆ where
  app i := TypeCat.ofHom fun e => (TopCat.toSSetObjEquiv Y₆ i).symm (matrix209 e)
  naturality {i j} f := by
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv Y₆ j).injective
    apply ContinuousMap.ext
    intro x
    exact selectedV7209Matrix f.unop.toOrderHom q x

def det209 : Y₉ ⟶ Y₆ := (sSetTopAdj.homEquiv bar207 Y₆).symm detector209

theorem selectedV7209Unit (e : Bar207 n) (x : S₆ n) :
    det209 (R₉ bar207 e x) = P₉ (vec209 e x) := by
  have h : sSetTopAdj.unit.app bar207 ≫ TopCat.toSSet.map det209 = detector209 :=
    (sSetTopAdj.homEquiv bar207 Y₆).apply_symm_apply _
  exact congrArg (fun a : bar207 ⟶ TopCat.toSSet.obj Y₆ =>
    TopCat.toSSetObjEquiv Y₆ (op ⦋n⦌) (a.app _ e) x) h

theorem selectedV7209Over (x : X₀) : det209 (p₉ x) = selectedV7131Real x := by
  obtain ⟨n,q,u,rfl⟩ := selectedV7143Present (K := N₆) x
  have a : p₉ (R₉ N₆ q u) = R₉ bar207 (base207 q) u := by
    have e := ConcreteCategory.congr_hom
      (NatTrans.congr_app (sSetTopAdj.unit.naturality project207) (op ⦋n⦌)) q
    exact congrArg (fun v => TopCat.toSSetObjEquiv Y₉ (op ⦋n⦌) v u) e.symm
  rw [a,selectedV7209Unit]
  exact (congrArg (fun v : N₆ ⟶ TopCat.toSSet.obj Y₆ =>
    TopCat.toSSetObjEquiv Y₆ (op ⦋n⦌) (v.app _ q) u) selectedV7129Unit).symm

theorem selectedV7209NegCont : Continuous neg209 :=
  Continuous.subtype_mk continuous_subtype_val.neg _

theorem selectedV7209Opposite (u v : C(I,E₆)) (a : v 0 = neg209 (u 0))
    (b : ∀ t, P₉ (u t) = P₉ (v t)) : ∀ t, v t = neg209 (u t) := by
  let w : C(I,E₆) := ⟨fun t => neg209 (u t),selectedV7209NegCont.comp u.continuous⟩
  let g : C(I,↥(Set.range selectedV7129Matrix)) :=
    ⟨fun t => P₉ (v t),selectedV7129Continuous.comp v.continuous⟩
  have h : g 0 = P₉ (v 0) := rfl
  have l : v = selectedV7129Cover.liftPath g (v 0) h :=
    (selectedV7129Cover.eq_liftPath_iff' h).mpr ⟨rfl,rfl⟩
  have r : w = selectedV7129Cover.liftPath g (v 0) h :=
    (selectedV7129Cover.eq_liftPath_iff' h).mpr
      ⟨funext fun t => (selectedV7209Neg _).trans (b t),a.symm⟩
  exact fun t => DFunLike.congr_fun (l.trans r.symm) t

def related209 (e : Bar207 n) (x y : S₆ n) : Prop :=
  R₉ bar207 e x = R₉ bar207 e y ∧ vec209 e y = neg209 (vec209 e x)

def proj209 : C(X₀,Y₉) := ⟨p₉,(p₉).hom.continuous⟩

theorem selectedV7209Transport (e : Bar207 n) (s : C(Y₉,X₀))
    (H : ContinuousMap.Homotopy (ContinuousMap.id Y₉) (proj209.comp s)) :
    ∃ U : C(S₆ n,B₆), (∀ x, (U x).val.1 = s (R₉ bar207 e x)) ∧
      ∀ x y, related209 e x y → U y = deck209 (U x) := by
  let r : C(S₆ n,Y₉) := R₉ bar207 e
  let G : C(I × S₆ n,↥(Set.range selectedV7129Matrix)) :=
    ⟨fun z => det209 (H (z.1,r z.2)),det209.hom.continuous.comp
      (H.continuous.comp (continuous_fst.prodMk (r.continuous.comp continuous_snd)))⟩
  have h (x) : G (0,x) = P₉ (vec209 e x) := by
    change det209 (H (0,r x)) = _
    exact (congrArg (fun y => det209 y) (H.map_zero_left (r x))).trans (selectedV7209Unit e x)
  let W := selectedV7129Cover.liftHomotopy G (vec209 e) h
  have l (t x) : P₉ (W (t,x)) = det209 (H (t,r x)) :=
    congrFun (selectedV7129Cover.liftHomotopy_lifts G (vec209 e) h) (t,x)
  have a (x) : P₉ (W (1,x)) = selectedV7131Real (s (r x)) := by
    exact (l 1 x).trans ((congrArg (fun y => det209 y) (H.map_one_left (r x))).trans
      (selectedV7209Over (s (r x))))
  let U : C(S₆ n,B₆) := ⟨fun x => ⟨(s (r x),W (1,x)),a x⟩,
    Continuous.subtype_mk ((s.continuous.comp r.continuous).prodMk
      (W.continuous.comp (continuous_const.prodMk continuous_id))) _⟩
  refine ⟨U,fun _ => rfl,?_⟩
  intro x y rel
  have eq : r x = r y := rel.1
  let v := fun z : S₆ n => (⟨fun t => W (t,z),
    W.continuous.comp (continuous_id.prodMk continuous_const)⟩ : C(I,E₆))
  have w (z) : v z 0 = vec209 e z := selectedV7129Cover.liftHomotopy_zero G (vec209 e) h z
  apply Subtype.ext
  refine Prod.ext (congrArg s eq.symm) (selectedV7209Opposite (v x) (v y) ?_ ?_ 1)
  · rw [w,w,rel.2]
  intro t
  exact (l t x).trans ((congrArg (fun z => det209 (H (t,z))) eq).trans (l t y).symm)

theorem selectedV7209Frame (U : C(S₆ n,B₆)) :
    ∃ v : C(S₆ n,ℝ → ℂ), ∀ x, v x ∈ D₇ (U x) := by
  let o : S₆ n := V₆ 0
  let H : C(I × S₆ n,S₆ n) := ⟨fun z => selectedV7133Line o z.2 z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₆ n => (1 - z.1.val) • o.val + z.1.val • z.2.val)
    fun_prop⟩
  have a (x) : H (0,x) = o := (selectedV7133Line o x).source
  have b (x) : H (1,x) = x := (selectedV7133Line o x).target
  obtain ⟨v,h,_⟩ := selectedV7137Relative (U.comp H) (ContinuousMap.const _ (r₇ (U o)))
    (fun x => by rw [ContinuousMap.comp_apply,a]; exact selectedV7137PickMem _)
  exact ⟨v,fun x => by simpa only [ContinuousMap.comp_apply,b] using h x⟩

/-! The obstruction is already detected by the two cones on an
equatorial path. Repeated vertices on the two short sides are essential. -/
open KUOS.Architecture.QiC60KanV7147
local notation "line₉" => selectedV7133Line
local notation "S₉" => S₆ 5

def colour209 (i : Fin 6) : Bool := decide (i = 1 ∨ i = 2 ∨ i = 5)

def cell209 : Bar207 5 := base207 (vertexLift207 colour209)

theorem selectedV7209Triangle (u v : Fin 3 →o Fin 6)
    (h : restrict207 u cell209 = restrict207 v cell209)
    (d : ∀ i, cell209.val 0 (v i) = xor true (cell209.val 0 (u i))) (x : S₆ 2) :
    related209 cell209 (M₆ u x) (M₆ v x) := by
  constructor
  · let f : ⦋2⦌ ⟶ ⦋5⦌ := SimplexCategory.Hom.mk u
    let g : ⦋2⦌ ⟶ ⦋5⦌ := SimplexCategory.Hom.mk v
    refine (selectedV7143Unit bar207 f cell209 x).symm.trans ?_
    exact (congrArg (fun e : Bar207 2 => R₉ bar207 e x) h).trans
      (selectedV7143Unit bar207 g cell209 x)
  apply Subtype.ext
  funext t
  let c := cell209.val 0
  have e : c ∘ v = fun i => xor true ((c ∘ u) i) := funext d
  change selectedV7129Signal c (M₆ v x).val t = -selectedV7129Signal c (M₆ u x).val t
  rw [selectedV7129Push v v.monotone,selectedV7129Push u u.monotone,e,selectedV7129Flip]
  simp [selectedV7129Sign]

def cone209 (i : Fin 6) (x : S₉) (t : I) : S₉ := line₉ (V₆ i) x t

def edge209 (i j : Fin 6) (s : I) : S₉ := line₉ (V₆ i) (V₆ j) s

def check209 (u v : Fin 3 →o Fin 6) : Prop :=
  (∀ i j, (restrict207 u cell209).val i j = (restrict207 v cell209).val i j) ∧
  ∀ i, cell209.val 0 (v i) = xor true (cell209.val 0 (u i))

theorem selectedV7209Cone (u v : Fin 3 →o Fin 6) (h : check209 u v) (s t : I) :
    related209 cell209 (cone209 (u 2) (edge209 (u 0) (u 1) s) t)
      (cone209 (v 2) (edge209 (v 0) (v 1) s) t) := by
  let z : S₆ 2 := line₉ (V₆ 2) (line₉ (V₆ 0) (V₆ 1) s) t
  have e (a : Fin 3 →o Fin 6) :
      M₆ a z = cone209 (a 2) (edge209 (a 0) (a 1) s) t := by
    let f : ⦋2⦌ ⟶ ⦋5⦌ := SimplexCategory.Hom.mk a
    change M₆ f z = _
    unfold z cone209 edge209
    rw [selectedV7147Affine f,selectedV7147Affine f,_root_.stdSimplex.map_vertex,
      _root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex]
    rfl
  rw [← e u,← e v]
  exact selectedV7209Triangle _ _ (Subtype.ext (funext fun i => funext (h.1 i))) h.2 _

def sides209 (z : S₉ × S₉) : Prop := ∀ t,
  related209 cell209 (cone209 4 z.1 t) (cone209 5 z.2 t) ∧
  related209 cell209 (cone209 4 z.2 t) (cone209 5 z.1 t)

def pt209 (i j : Fin 6) : S₉ × S₉ := (V₆ i,V₆ j)

def side209 (i j k l : Fin 6) : Path (pt209 i k) (pt209 j l) where
  toFun s := (edge209 i j s,edge209 k l s)
  continuous_toFun := (line₉ _ _).continuous.prodMk (line₉ _ _).continuous
  source' := Prod.ext (line₉ _ _).source (line₉ _ _).source
  target' := Prod.ext (line₉ _ _).target (line₉ _ _).target

theorem selectedV7209Join {a b c : S₉ × S₉} (p : Path a b) (q : Path b c)
    (h : ∀ t, sides209 (p t)) (g : ∀ t, sides209 (q t)) :
    ∀ t, sides209 ((p.trans q) t) := by
  intro t
  rw [Path.trans_apply]
  split
  · exact h _
  exact g _

theorem selectedV7209Equator : ∃ p : Path (pt209 0 2) (pt209 2 0), ∀ s, sides209 (p s) := by
  refine ⟨((side209 0 1 2 3).trans (side209 1 2 3 3)).trans (side209 2 2 0 3).symm,
    selectedV7209Join _ _ (selectedV7209Join _ _ ?_ ?_) ?_⟩
  · intro s t
    constructor
    · exact selectedV7209Cone
        (tri209 (n := 5) 0 1 4 (by decide) (by decide))
        (tri209 (n := 5) 2 3 5 (by decide) (by decide))
        (by unfold check209; decide) s t
    exact selectedV7209Cone
      (tri209 (n := 5) 2 3 4 (by decide) (by decide))
      (tri209 (n := 5) 0 1 5 (by decide) (by decide))
      (by unfold check209; decide) s t
  · intro s t
    constructor
    · exact selectedV7209Cone
        (tri209 (n := 5) 1 2 4 (by decide) (by decide))
        (tri209 (n := 5) 3 3 5 (by decide) (by decide))
        (by unfold check209; decide) s t
    exact selectedV7209Cone
      (tri209 (n := 5) 3 3 4 (by decide) (by decide))
      (tri209 (n := 5) 1 2 5 (by decide) (by decide))
      (by unfold check209; decide) s t
  · intro s t
    constructor
    · exact selectedV7209Cone
        (tri209 (n := 5) 2 2 4 (by decide) (by decide))
        (tri209 (n := 5) 0 3 5 (by decide) (by decide))
        (by unfold check209; decide) (σ s) t
    exact selectedV7209Cone
      (tri209 (n := 5) 0 3 4 (by decide) (by decide))
      (tri209 (n := 5) 2 2 5 (by decide) (by decide))
      (by unfold check209; decide) (σ s) t

def disk209 (i : Fin 6) (p : C(I,S₉)) : C(I × I,S₉) where
  toFun z := cone209 i (p z.2) z.1
  continuous_toFun := by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × I =>
      (1 - z.1.val) • (V₆ i : S₉).val + z.1.val • (p z.2).val)
    fun_prop

theorem selectedV7209Disk :
    ∃ x y u v : C(I × I,S₉),
      (∀ z, related209 cell209 (x z) (y z)) ∧ (∀ z, related209 cell209 (u z) (v z)) ∧
      (∀ s, u (0,s) = x (0,s) ∧ v (0,s) = y (0,s)) ∧
      (∀ s, u (1,s) = y (1,s) ∧ v (1,s) = x (1,s)) ∧
      (∀ t, u (t,0) = x (t,1) ∧ v (t,0) = y (t,1) ∧
        u (t,1) = x (t,0) ∧ v (t,1) = y (t,0)) := by
  obtain ⟨p,h⟩ := selectedV7209Equator
  let a : C(I,S₉) := ⟨fun s => (p s).1,p.continuous.fst⟩
  let b : C(I,S₉) := ⟨fun s => (p s).2,p.continuous.snd⟩
  refine ⟨disk209 4 a,disk209 5 b,disk209 4 b,disk209 5 a,
    fun z => (h z.2 z.1).1,fun z => (h z.2 z.1).2,?_,?_,?_⟩
  · intro s
    simp [disk209,cone209]
  · intro s
    simp [disk209,cone209]
  intro t
  have g : p 0 = pt209 0 2 := p.source
  have k : p 1 = pt209 2 0 := p.target
  simp [disk209,a,b,g,k,pt209]

theorem selectedV7209Square (D : C(I × I,A₁)) (a : ∀ s, D (0,s) = 0)
    (b : ∀ s, D (1,s) = half209) (e : ∀ t, D (t,0) + D (t,1) = 0) : False := by
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  let z := ContinuousMap.const I (0 : ℝ)
  have h (s) : D (0,s) = π₃ (z s) := (a s).trans (AddCircle.coe_zero 1).symm
  let W := c.liftHomotopy D z h
  have l (t s) : π₃ (W (t,s)) = D (t,s) := congrFun (c.liftHomotopy_lifts D z h) (t,s)
  have k (s) : W (0,s) = 0 := c.liftHomotopy_zero D z h s
  have u (s : I) : Continuous (fun t => W (t,s)) :=
    W.continuous.comp (continuous_id.prodMk continuous_const)
  have w (t : I) : π₃ (W (t,0) + W (t,1)) = 0 := by
    rw [AddCircle.coe_add,l,l,e]
  have f : W (1,0) + W (1,1) = W (0,0) + W (0,1) :=
    c.const_of_comp ((u 0).add (u 1)) (fun t r => (w t).trans (w r).symm) 1 0
  have g : W (1,0) = W (1,1) := c.const_of_comp
    (show Continuous (fun s => W (1,s)) from W.continuous.comp (continuous_const.prodMk continuous_id))
    (fun s r => ((l 1 s).trans (b s)).trans ((l 1 r).trans (b r)).symm) 0 1
  have r : W (1,0) = 0 := by linarith [k 0,k 1]
  exact selectedV7209Half (((b 0).symm.trans (l 1 0).symm).trans
    ((congrArg π₃ r).trans (AddCircle.coe_zero 1)))

theorem selectedV7209NoFrame (U : C(S₉,B₆)) (v : C(S₉,ℝ → ℂ))
    (hv : ∀ z, v z ∈ D₇ (U z)) (opp : ∀ x y, related209 cell209 x y → U y = deck209 (U x)) :
    False := by
  obtain ⟨x,y,u,w,a,b,l,r,e⟩ := selectedV7209Disk
  have m {i j : S₉} (q : related209 cell209 i j) : v j ∈ D₇ (deck209 (U i)) :=
    (opp i j q) ▸ hv j
  obtain ⟨c,hc⟩ := selectedV7209Family (U.comp x) (v.comp x) (v.comp y)
    (fun z => hv (x z)) (fun z => m (a z))
  obtain ⟨d,hd⟩ := selectedV7209Family (U.comp u) (v.comp u) (v.comp w)
    (fun z => hv (u z)) (fun z => m (b z))
  simp only [ContinuousMap.comp_apply] at hc hd
  have same (z z' : I × I) (i : u z = x z') (j : w z = y z') : d z = c z' := by
    have t := hd z
    rw [i,j] at t
    exact selectedV7209Unique (hv _) (m (a z')) t (hc z')
  refine selectedV7209Square (d - c) ?_ ?_ ?_
  · intro s
    exact sub_eq_zero.mpr (same _ _ (l s).1 (l s).2)
  · intro s
    have t := selectedV7209Reverse (hc (1,s))
    rw [← opp _ _ (a (1,s)),← (r s).1,← (r s).2] at t
    exact sub_eq_iff_eq_add.mpr (selectedV7209Unique (hv _) (m (b _)) (hd _) t)
  intro t
  obtain ⟨i,j,k,o⟩ := e t
  change d (t,0) - c (t,0) + (d (t,1) - c (t,1)) = 0
  rw [same _ _ i j,same _ _ k o]
  abel

theorem selectedV7209NoHomotopySection :
    ¬ ∃ s : C(Y₉,X₀), ContinuousMap.Homotopic (proj209.comp s) (ContinuousMap.id Y₉) := by
  rintro ⟨s,⟨H⟩⟩
  obtain ⟨U,_,h⟩ := selectedV7209Transport cell209 s H.symm
  obtain ⟨v,e⟩ := selectedV7209Frame U
  exact selectedV7209NoFrame U v e h

theorem selectedV7209NoSection :
    ¬ ∃ s : C(Y₉,X₀), ∀ x, proj209 (s x) = x := by
  rintro ⟨s,h⟩
  have e : proj209.comp s = ContinuousMap.id Y₉ := ContinuousMap.ext h
  exact selectedV7209NoHomotopySection ⟨s,by rw [e]⟩

/-! The parity cover retracts onto the realization of the *same*
normalized cocycle model as the simplicial fibre. -/
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "par₉" => selectedV7120Parity
local notation "base₉" => selectedV7124Base

theorem selectedV7209Parity (a : ℤ) (b d : Bool) :
    par₉ (g₉ b + a - g₉ d) = xor (xor b (par₉ a)) d := by
  cases b <;> cases d <;> unfold selectedV7120Parity selectedV7120Section <;>
    simp <;> omega

theorem selectedV7209Even (q : D₆ n) (b : Bool) : even208 (gauge206 q (g₉ ∘ c₇ q b)) := by
  intro i j
  by_cases h : i ≤ j
  · change par₉ (if i ≤ j then g₉ (c₇ q b i) + q.val.1 i j - g₉ (c₇ q b j) else 0) = false
    rw [if_pos h,selectedV7209Parity,← selectedV7136Step q b i j h]
    cases c₇ q b j <;> rfl
  rw [(gauge206 q _).property.1 i j (le_of_not_ge h)]
  rfl

def even209 (q : D₆ n) (b : Bool) : F208 n :=
  ⟨gauge206 q (g₉ ∘ c₇ q b),selectedV7209Even q b⟩

theorem selectedV7209Get (f : J m →o J n) (q : D₆ n) (b : Bool) :
    get208 (even209 (P₆ f q) (c₇ q b (f 0))) = res208 f (get208 (even209 q b)) := by
  have a : even209 (P₆ f q) (c₇ q b (f 0)) =
      fibre208.toSSet.map (op209 f) (even209 q b) := by
    apply Subtype.ext
    change gauge206 (P₆ f q) (g₉ ∘ c₇ (P₆ f q) (c₇ q b (f 0))) =
      P₆ f (gauge206 q (g₉ ∘ c₇ q b))
    rw [selectedV7206Gauge,selectedV7136Change]
    rfl
  rw [a]
  exact ConcreteCategory.congr_hom (reduce208.naturality (op209 f)) (even209 q b)

theorem selectedV7209Reduce :
    ∃ r : C(B₆,Z₉), ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      r (L₇ q b x) = R₉ K208 (get208 (even209 q b)) x := by
  obtain ⟨r,h⟩ := selectedV7137Descend (T := Z₉)
    (fun _ q b x => R₉ K208 (get208 (even209 q b)) x) (by
      intro i j f q b x
      rw [selectedV7209Get]
      exact selectedV7143Unit K208 (SimplexCategory.Hom.mk f) _ x)
  refine ⟨⟨r,selectedV7137Cont _ ?_⟩,h⟩
  intro k q b
  simp only [h]
  exact (R₉ K208 _).continuous

def red209 := Classical.choose selectedV7209Reduce

theorem selectedV7209Include :
    ∃ i : C(Z₉,B₆), ∀ k (z : Z208 k) (x : S₆ k),
      i (R₉ K208 z x) = L₇ (encode208 z) false x := by
  obtain ⟨i,h⟩ := selectedV7143Descend (K := K208) (B := B₆)
    (fun _ z x => L₇ (encode208 z) false x) (by
      intro a b f z x
      exact selectedV7136LiftMap f.toOrderHom (encode208 z) false x)
  refine ⟨⟨i,?_⟩,h⟩
  apply continuous_def.mpr
  intro W o
  apply selectedV7143Open
  intro k z
  change IsOpen ((fun x => i (R₉ K208 z x)) ⁻¹' W)
  simp only [h]
  exact o.preimage (L₇ _ _).continuous

def inc209 := Classical.choose selectedV7209Include

theorem selectedV7209Zero (q : D₆ n) : gauge206 q (fun _ => 0) = q := by
  rw [selectedV7206Constant]
  apply Subtype.ext
  refine Prod.ext rfl ?_
  funext i j k
  exact (selectedV7120Action 0 0 _ 0).1

theorem selectedV7209Retract (z : Z₉) : red209 (inc209 z) = z := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  have h : even209 (encode208 q) false = put208 q :=
    Subtype.ext (selectedV7209Zero _)
  have w : get208 (put208 q) = q :=
    ConcreteCategory.congr_hom (NatTrans.congr_app selectedV7208Return (op ⦋n⦌)) q
  rw [inc209,Classical.choose_spec selectedV7209Include n q x,red209,
    Classical.choose_spec selectedV7209Reduce n _ _ x,h,w]

/-! Use the actual v7.205 mass grid. Straight interpolation on two
copies of each vertex would fail under a non-injective operator. -/
def mask209 (i : ℤ) (a : Bool) := if i = 0 then a else false
def push209 (i : ℤ) (a : Bool) := if i = 0 then false else a
def tag209 (i : ℤ) : Fin 2 := if i = 0 then 0 else 1

def move209 (q : D₆ n) (b : Bool) (u : J n → ℤ) :=
  move207 (gauge206 q (fun i => g₉ (push209 (u i) (c₇ q b i)))) (tag209 ∘ u)

theorem selectedV7209Colour (q : D₆ n) (b : Bool) (u : J n → ℤ) (i : J n) :
    c₇ (move209 q b u) (mask209 (u 0) b) i = mask209 (u i) (c₇ q b i) := by
  let v := fun j => g₉ (push209 (u j) (c₇ q b j))
  have a := congrArg (fun e : Bar207 n => e.val 0 i)
    (selectedV7208Move (gauge206 q v) (tag209 ∘ u))
  change xor _ ((base207 (move209 q b u)).val 0 i) = _
  unfold move209
  rw [a]
  change xor _ (par₉ (if (0 : J n) ≤ i then v 0 + q.val.1 0 i - v i else 0)) = _
  rw [if_pos (Fin.zero_le _)]
  unfold v
  rw [selectedV7209Parity,selectedV7205Origin]
  change xor _ (xor (xor _ (selectedV7129Color q i)) _) = _
  unfold mask209 push209 selectedV7136Color
  split_ifs <;> cases b <;> cases selectedV7129Color q i <;> rfl

def turn209 (q : D₆ n) (b : Bool) (u : J n → ℤ) :=
  L₇ (move209 q b u) (mask209 (u 0) b)

theorem selectedV7209Turn (q : D₆ n) (b : Bool) (u : J n → ℤ)
    (f : J m →o J n) (x : S₆ m) :
    turn209 q b u (M₆ f x) =
      turn209 (P₆ f q) (c₇ q b (f 0)) (u ∘ f) x := by
  unfold turn209
  rw [← selectedV7136LiftMap,selectedV7209Colour]
  unfold move209
  rw [selectedV7207Natural,selectedV7206Gauge,selectedV7136Change]
  rfl

def stage209 (q : D₆ n) (b : Bool) (r : J m →o J n) (u : J m → ℤ) :=
  turn209 (P₆ r q) (c₇ q b (r 0)) u

theorem selectedV7209Stage (q : D₆ n) (b : Bool) (r : J m →o J n) (u : J m → ℤ)
    {d : ℕ} (p : J d →o J m) (x : S₆ d) :
    stage209 q b r u (M₆ p x) = stage209 q b (r.comp p) (u ∘ p) x := by
  rw [stage209,selectedV7209Turn,selectedV7136Change]
  rfl

def grid209 (n : ℕ) := Classical.choose (selectedV7205Grid 1 n)

theorem selectedV7209Mass (x : S₆ n) (t : I) :
    ∃ y, law205 (grid209 n) x (fun _ => t.val) y :=
  Classical.choose_spec (selectedV7205Grid 1 n) x _ (fun _ => by
    rw [abs_of_nonneg t.property.1,Nat.cast_one]; exact t.property.2)

def mass209 (x : S₆ n) (t : I) := Classical.choose (selectedV7209Mass x t)

theorem selectedV7209Law (x : S₆ n) (t : I) :
    law205 (grid209 n) x (fun _ => t.val) (mass209 x t) :=
  Classical.choose_spec (selectedV7209Mass x t)

theorem selectedV7209MassCont (n : ℕ) : Continuous (fun w : S₆ n × I => mass209 w.1 w.2) := by
  let G := grid209 n
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  have e : (fun w : S₆ n × I => (mass209 w.1 w.2).val j) =
      fun w => weight205 w.1 (G.row j) w.2.val (G.key j) :=
    funext fun w => (selectedV7209Law w.1 w.2).2.1 j
  rw [e]
  have cx (i : J n) : Continuous (fun w : S₆ n × I => w.1.val i) :=
    (continuous_apply i).comp (continuous_subtype_val.comp continuous_fst)
  have cp : Continuous (fun w : S₆ n × I => pre205 w.1 (G.row j)) :=
    continuous_finset_sum _ fun i _ => cx i
  have cl : Continuous (fun w : S₆ n × I => w.2.val) := continuous_subtype_val.comp continuous_snd
  have cc (F : S₆ n × I → ℝ) (c : Continuous F) :
      Continuous (fun w => clip205 w.2.val (G.key j) (F w)) :=
    (continuous_const.max ((c.add cl).sub continuous_const)).sub
      (continuous_const.max ((c.add cl).sub continuous_const))
  exact (cc _ (cp.add (cx (G.row j)))).sub (cc _ cp)

def track209 (q : D₆ n) (b : Bool) (x : S₆ n) : C(I,B₆) :=
  ⟨fun t => stage209 q b (grid209 n).row (grid209 n).key (mass209 x t),
    (stage209 q b _ _).continuous.comp
      ((selectedV7209MassCont n).comp (continuous_const.prodMk continuous_id))⟩

theorem selectedV7209Track (f : J m →o J n) (q : D₆ n) (b : Bool) (x : S₆ m) :
    track209 (P₆ f q) (c₇ q b (f 0)) x = track209 q b (M₆ f x) := by
  apply ContinuousMap.ext
  intro t
  let G := grid209 m
  let H := grid209 n
  let y := mass209 x t
  let v := mass209 (M₆ f x) t
  obtain ⟨u,p,uy,pv,pos,lab⟩ := selectedV7205Delete f G H x (fun _ => t.val) (fun _ => 0)
    y v (by simpa only [Int.cast_zero,add_zero] using selectedV7209Law x t)
    (selectedV7209Law (M₆ f x) t)
  change stage209 (P₆ f q) (c₇ q b (f 0)) G.row G.key y = stage209 q b H.row H.key v
  rw [← uy,← pv,selectedV7209Stage _ _ _ _ u.toOrderHom,selectedV7209Stage]
  have a : H.row.comp p = f.comp (G.row.comp u.toOrderHom) := OrderHom.ext pos
  have w : H.key ∘ p = G.key ∘ u.toOrderHom := funext fun i => by
    simpa only [Function.comp_apply,add_zero] using (lab i).symm
  rw [a,w,stage209,selectedV7136Change]
  rfl

theorem selectedV7209End (q : D₆ n) (b : Bool) (x : S₆ n) (t : I) (k : ℤ)
    (h : t.val = (k : ℝ)) :
    track209 q b x t = turn209 q b (fun _ => k) x := by
  let G := grid209 n
  let y := mass209 x t
  obtain ⟨u,uy,live,_⟩ := selectedV7205Support y
  have w : G.key ∘ u.toOrderHom = fun _ => k := by
    funext i
    have e : y.val (u i) = weight205 x (G.row (u i)) t.val (G.key (u i)) :=
      (selectedV7209Law x t).2.1 (u i)
    have nz : weight205 x (G.row (u i)) 0 (G.key (u i) - k) ≠ 0 := by
      have a := selectedV7205Translate x (G.row (u i)) 0 (G.key (u i) - k) k
      rw [zero_add,sub_add_cancel,← h] at a
      exact fun l => live i (e.trans (a.trans l))
    obtain ⟨j,hj⟩ := selectedV7205Range _ _ _ 0 (by norm_num) _ nz
    change G.key (u i) = k
    unfold key205 at hj
    omega
  have m : M₆ (G.row.comp u.toOrderHom) y = x := by
    rw [show M₆ (G.row.comp u.toOrderHom) y = M₆ G.row (M₆ u y) from
      (_root_.stdSimplex.map_comp_apply _ _ _).symm,uy]
    exact (selectedV7209Law x t).1
  change stage209 q b G.row G.key y = _
  rw [← uy,selectedV7209Stage _ _ _ _ u.toOrderHom,w]
  exact ((selectedV7209Turn q b (fun _ => k) (G.row.comp u.toOrderHom) y).symm.trans
    (congrArg (turn209 q b (fun _ => k)) m))

theorem selectedV7209Start (q : D₆ n) (b : Bool) (x : S₆ n) :
    track209 q b x 0 = L₇ q b x := by
  rw [selectedV7209End q b x 0 0 (by simp)]
  have e : move209 q b (fun _ => 0) = q := by
    change move207 (gauge206 q (fun _ => 0)) (fun _ => 0) = q
    rw [selectedV7209Zero,selectedV7207Stationary _ _ (.inl fun _ => rfl)]
  rw [turn209,e]
  rfl

theorem selectedV7209Finish (q : D₆ n) (b : Bool) (x : S₆ n) :
    track209 q b x 1 = inc209 (red209 (L₇ q b x)) := by
  rw [selectedV7209End q b x 1 1 (by simp),red209,
    Classical.choose_spec selectedV7209Reduce n q b x,inc209,
    Classical.choose_spec selectedV7209Include n _ x]
  have a : encode208 (get208 (even209 q b)) = normal207 (even209 q b).val :=
    selectedV7208Other _
  rw [a]
  rfl

theorem selectedV7209Deform :
    ∃ T : C(B₆,C(I,B₆)), ∀ p, T p 0 = p ∧ T p 1 = inc209 (red209 p) := by
  obtain ⟨F,h⟩ := selectedV7137Descend (fun _ => track209) selectedV7209Track
  have c : Continuous F := by
    apply selectedV7137Cont
    intro k q b
    simp only [h]
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact (stage209 q b _ _).continuous.comp (selectedV7209MassCont k)
  refine ⟨⟨F,c⟩,?_⟩
  intro p
  obtain ⟨k,q,b,x,rfl⟩ := selectedV7137Present p
  change F _ 0 = _ ∧ F _ 1 = _
  rw [h]
  exact ⟨selectedV7209Start _ _ _,selectedV7209Finish _ _ _⟩

#print axioms selectedV7209Sub
#print axioms selectedV7209Tri
#print axioms selectedV7209Field
#print axioms selectedV7209Natural
#print axioms selectedV7209Lift
#print axioms selectedV7209Read
#print axioms selectedV7209Face
#print axioms selectedV7209Exact
#print axioms selectedV7209Nonzero
#print axioms selectedV7209Pull
#print axioms selectedV7209Flip
#print axioms selectedV7209Double
#print axioms selectedV7209Insert
#print axioms selectedV7209Sum
#print axioms selectedV7209Mean
#print axioms selectedV7209Integer
#print axioms selectedV7209Change
#print axioms selectedV7209Swap
#print axioms selectedV7209Half
#print axioms selectedV7209Pair
#print axioms selectedV7209Global
#print axioms selectedV7209Chart
#print axioms selectedV7209Continuous
#print axioms selectedV7209Neg
#print axioms selectedV7209Deck
#print axioms selectedV7209Skew
#print axioms selectedV7209Ratio
#print axioms selectedV7209Unique
#print axioms selectedV7209Reverse
#print axioms selectedV7209Family
#print axioms selectedV7209Matrix
#print axioms selectedV7209Unit
#print axioms selectedV7209Over
#print axioms selectedV7209NegCont
#print axioms selectedV7209Opposite
#print axioms selectedV7209Transport
#print axioms selectedV7209Frame
#print axioms selectedV7209Triangle
#print axioms selectedV7209Cone
#print axioms selectedV7209Join
#print axioms selectedV7209Equator
#print axioms selectedV7209Disk
#print axioms selectedV7209Square
#print axioms selectedV7209NoFrame
#print axioms selectedV7209NoHomotopySection
#print axioms selectedV7209NoSection
#print axioms selectedV7209Parity
#print axioms selectedV7209Even
#print axioms selectedV7209Get
#print axioms selectedV7209Reduce
#print axioms selectedV7209Include
#print axioms selectedV7209Zero
#print axioms selectedV7209Retract
#print axioms selectedV7209Colour
#print axioms selectedV7209Turn
#print axioms selectedV7209Stage
#print axioms selectedV7209Mass
#print axioms selectedV7209Law
#print axioms selectedV7209MassCont
#print axioms selectedV7209Track
#print axioms selectedV7209End
#print axioms selectedV7209Start
#print axioms selectedV7209Finish
#print axioms selectedV7209Deform
end
end KUOS.Architecture.QiC60KanV7209
