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

noncomputable def proj209 : C(X₀,Y₉) := ⟨p₉,(p₉).hom.continuous⟩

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
  have j : (p 0).2 = (p 1).1 :=
    (congrArg Prod.snd g).trans (congrArg Prod.fst k).symm
  have l : (p 0).1 = (p 1).2 :=
    (congrArg Prod.fst g).trans (congrArg Prod.snd k).symm
  exact ⟨congrArg (fun x => cone209 4 x t) j,congrArg (fun x => cone209 5 x t) l,
    congrArg (fun x => cone209 4 x t) l.symm,congrArg (fun x => cone209 5 x t) j.symm⟩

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

set_option maxHeartbeats 750000
/-! The parity cover retracts onto the realization of the *same*
normalized cocycle model as the simplicial fibre. -/
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "par₉" => selectedV7120Parity
local notation "base₉" => selectedV7124Base

theorem selectedV7209Parity (a : ℤ) (b d : Bool) :
    par₉ (g₉ b + a - g₉ d) = xor (xor b (par₉ a)) d := by
  cases v : par₉ a <;> cases b <;> cases d <;>
    simp [selectedV7120Section,selectedV7120Parity] at v ⊢ <;> omega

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
  apply Subtype.ext
  exact congrArg (fun a : D₆ m => fun i j k => (a.val.2 i j k).2)
    (selectedV7207Natural (even209 q b).val (fun _ => 1) f).symm

theorem selectedV7209Reduce :
    ∃ r : C(B₆,Z₉), ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      r (L₇ q b x) = R₉ K208 (get208 (even209 q b)) x := by
  obtain ⟨r,h⟩ := selectedV7137Descend (T := Z₉)
    (fun _ q b x => R₉ K208 (get208 (even209 q b)) x) (by
      intro i j f q b x
      dsimp only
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

theorem selectedV7209GetPut (z : Z208 n) : get208 (put208 z) = z := by
  apply Subtype.ext
  exact congrArg (fun a : D₆ n => fun j k l => (a.val.2 j k l).2)
    (selectedV7208Stationary z (fun _ => 1))

set_option maxHeartbeats 2200000 in
theorem selectedV7209Retract (z : Z₉) : red209 (inc209 z) = z := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  have h : even209 (encode208 q) false = put208 q := by
    apply Subtype.ext
    exact selectedV7209Zero (encode208 q)
  have w := selectedV7209GetPut (n := n) q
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
  dsimp only [v] at a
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
  change Continuous (fun w : S₆ n × I => (mass209 w.1 w.2).val j)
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
  have uyu : M₆ u.toOrderHom y = y := uy
  rw [← uyu,← pv,selectedV7209Stage,selectedV7209Stage]
  have a : H.row.comp p = f.comp (G.row.comp u.toOrderHom) := DFunLike.ext _ _ pos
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
    have a := congrArg (fun z => M₆ G.row z) uy
    dsimp only at a
    rw [_root_.stdSimplex.map_comp_apply] at a
    exact a.trans (selectedV7209Law x t).1
  change stage209 q b G.row G.key y = _
  have uyu : M₆ u.toOrderHom y = y := uy
  rw [← uyu,selectedV7209Stage,w]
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

/-! The actual double cover of the base. Its extra initial vertex gives a
based contraction, independently of any claim about realization of limits. -/
def mat209 : C(Y₉,↥(Set.range selectedV7129Matrix)) := ⟨det209,det209.hom.continuous⟩
abbrev Up209 := {p : Y₉ × E₆ // P₉ p.2 = mat209 p.1}
def upProj209 := selectedV7131Proj mat209 P₉

theorem selectedV7209UpCover : IsCoveringMap upProj209 :=
  selectedV7131Pull _ _ selectedV7129Cover

theorem selectedV7209UpDouble (y : Y₉) : IsEvenlyCovered upProj209 y Bool :=
  selectedV7131Even _ _ (selectedV7129Double _)

def colors209 (e : Bar207 n) (b : Bool) (i : J n) := xor b (e.val 0 i)

def chart209 (e : Bar207 n) (b : Bool) : C(S₆ n,Up209) := by
  have h (x : S₆ n) : P₉ (V₉ (colors209 e b) x) = mat209 (R₉ bar207 e x) := by
    refine Eq.trans ?_ (selectedV7209Unit e x).symm
    apply Subtype.ext
    funext i j
    change selectedV7129Signal (colors209 e b) x.val i *
      selectedV7129Signal (colors209 e b) x.val j =
      selectedV7129Signal (e.val 0) x.val i * selectedV7129Signal (e.val 0) x.val j
    unfold colors209
    rw [selectedV7129Flip,selectedV7129Flip,mul_mul_mul_comm]
    rw [show selectedV7129Sign b * selectedV7129Sign b = 1 by
      cases b <;> norm_num [selectedV7129Sign],one_mul]
  exact ⟨fun x => ⟨(R₉ bar207 e x,V₉ (colors209 e b) x),h x⟩,
    Continuous.subtype_mk ((R₉ bar207 e).continuous.prodMk (V₉ (colors209 e b)).continuous) _⟩

theorem selectedV7209Colors (f : J m →o J n) (e : Bar207 n) (b : Bool) :
    colors209 (restrict207 f e) (colors209 e b (f 0)) = colors209 e b ∘ f := by
  obtain ⟨q,rfl⟩ := selectedV7207OntoBase n e
  exact selectedV7136Change f q b

theorem selectedV7209ChartMap (f : J m →o J n) (e : Bar207 n) (b : Bool) (x : S₆ m) :
    chart209 (restrict207 f e) (colors209 e b (f 0)) x = chart209 e b (M₆ f x) := by
  refine Subtype.ext (Prod.ext (selectedV7143Unit bar207 (SimplexCategory.Hom.mk f) e x)
    (Subtype.ext ?_))
  funext t
  change selectedV7129Signal (colors209 (restrict207 f e) (colors209 e b (f 0))) x.val t =
    selectedV7129Signal (colors209 e b) (M₆ f x).val t
  rw [selectedV7209Colors,selectedV7129Push f f.monotone]

theorem selectedV7209UpDistinct (q : Bar207 n) (x : S₆ n) :
    Function.Injective (fun b => chart209 q b x) := by
  obtain ⟨t,ht⟩ := selectedV7129Nonzero (q.val 0) x
  intro b d e
  have h := congrArg (fun p : Up209 => p.val.2.val t) e
  change selectedV7129Signal (colors209 q b) x.val t = selectedV7129Signal (colors209 q d) x.val t at h
  unfold colors209 at h
  rw [selectedV7129Flip,selectedV7129Flip] at h
  have u := mul_right_cancel₀ ht h
  cases b <;> cases d
  · rfl
  · norm_num [selectedV7129Sign] at u
  · norm_num [selectedV7129Sign] at u
  · rfl

theorem selectedV7209UpFiber (q : Bar207 n) (x : S₆ n) (p : Up209) (e : upProj209 p = (R₉ bar207) q x) :
    ∃ b, chart209 q b x = p := by
  let a := (selectedV7209UpDouble ((R₉ bar207) q x)).fiberHomeomorph
  let f : Bool → ↥(upProj209 ⁻¹' {(R₉ bar207) q x}) := fun b => ⟨chart209 q b x,rfl⟩
  have inj : Function.Injective (a.symm ∘ f) :=
    a.symm.injective.comp (fun _ _ h => selectedV7209UpDistinct q x (congrArg Subtype.val h))
  obtain ⟨b,hb⟩ := Finite.surjective_of_injective inj (a.symm ⟨p,e⟩)
  exact ⟨b,congrArg Subtype.val (a.symm.injective hb)⟩

theorem selectedV7209UpPresent (p : Up209) :
    ∃ (k : ℕ) (q : Bar207 k) (b : Bool) (x : S₆ k), chart209 q b x = p := by
  obtain ⟨k,q,x,h⟩ := selectedV7143Present (K := bar207) (upProj209 p)
  obtain ⟨b,e⟩ := selectedV7209UpFiber q x p h.symm
  exact ⟨k,q,b,x,e⟩

theorem selectedV7209UpOpen (W : Set Up209)
    (h : ∀ k (q : Bar207 k) (b : Bool), IsOpen ((chart209 q b) ⁻¹' W)) : IsOpen W := by
  apply isOpen_iff_mem_nhds.mpr
  intro p hp
  obtain ⟨V,o,pv,inj⟩ := selectedV7209UpCover.isLocalHomeomorph.isLocallyInjective p
  have a : IsOpen (upProj209 '' (V ∩ W)) := by
    apply selectedV7143Open (K := bar207)
    intro k q
    have eq : ((R₉ bar207) q) ⁻¹' (upProj209 '' (V ∩ W)) = ⋃ b : Bool, (chart209 q b) ⁻¹' (V ∩ W) := by
      ext x
      constructor
      · rintro ⟨y,hy,e⟩
        obtain ⟨b,rfl⟩ := selectedV7209UpFiber q x y e
        exact Set.mem_iUnion.mpr ⟨b,hy⟩
      · intro e
        obtain ⟨b,hb⟩ := Set.mem_iUnion.mp e
        exact ⟨chart209 q b x,hb,rfl⟩
    rw [eq]
    exact isOpen_iUnion fun b => (o.preimage (chart209 q b).continuous).inter (h k q b)
  refine Filter.mem_of_superset ((o.inter (a.preimage selectedV7209UpCover.continuous)).mem_nhds
    (show p ∈ V ∩ (upProj209 ⁻¹' (upProj209 '' (V ∩ W))) from ⟨pv,p,⟨pv,hp⟩,rfl⟩)) ?_
  rintro y ⟨hy,z,⟨hz,hw⟩,e⟩
  exact (inj hz hy e) ▸ hw

theorem selectedV7209UpDescend {T : Type}
    (d : ∀ k, Bar207 k → Bool → S₆ k → T)
    (coh : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : Bar207 j) (b : Bool) (x : S₆ i),
      d i (restrict207 f q) (colors209 q b (f 0)) x = d j q b (M₆ f x)) :
    ∃ D : Up209 → T, ∀ k (q : Bar207 k) (b : Bool) (x : S₆ k), D (chart209 q b x) = d k q b x := by
  let graph (k : ℕ) (q : Bar207 k) (x : S₆ k) : Set (Up209 × T) :=
    Set.range (fun b => (chart209 q b x,d k q b x))
  have nat : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : Bar207 j) (x : S₆ i),
      graph i (restrict207 f q) x = graph j q (M₆ f x) := by
    intro i j f q x
    ext y
    constructor
    · rintro ⟨a,rfl⟩
      let b := xor a (q.val 0 (f 0))
      have e : colors209 q b (f 0) = a := by
        unfold colors209 b
        cases a <;> cases q.val 0 (f 0) <;> rfl
      refine ⟨b,?_⟩
      rw [← e]
      exact Prod.ext (selectedV7209ChartMap f q b x).symm (coh f q b x).symm
    · rintro ⟨b,rfl⟩
      refine ⟨colors209 q b (f 0),?_⟩
      exact Prod.ext (selectedV7209ChartMap f q b x) (coh f q b x)
  obtain ⟨G,h⟩ := selectedV7143Descend (K := bar207) graph (fun f => nat f.toOrderHom)
  have ex (p : Up209) : ∃ t, (p,t) ∈ G (upProj209 p) := by
    obtain ⟨k,q,b,x,rfl⟩ := selectedV7209UpPresent p
    change ∃ t, (chart209 q b x,t) ∈ G ((R₉ bar207) q x)
    rw [h]
    exact ⟨_,b,rfl⟩
  choose D hd using ex
  refine ⟨D,?_⟩
  intro k q b x
  have a : (chart209 q b x,D (chart209 q b x)) ∈ G ((R₉ bar207) q x) := hd (chart209 q b x)
  rw [h] at a
  obtain ⟨b',e⟩ := a
  have eq : b' = b := selectedV7209UpDistinct q x (congrArg Prod.fst e)
  subst b'
  exact (congrArg Prod.snd e).symm

def label209 (w : J n → Bool) : Bar207 n := base207 (vertexLift207 w)
def simplex209 (w : J n → Bool) := chart209 (label209 w) (w 0)

theorem selectedV7209Label (w : J n → Bool) (f : J m →o J n) :
    restrict207 f (label209 w) = label209 (w ∘ f) := by
  have e : P₆ f (vertexLift207 w) = vertexLift207 (w ∘ f) :=
    selectedV7206Gauge (base₉ n) (fun i => g₉ (w i)) f
  exact congrArg base207 e

theorem selectedV7209Root (w : J n → Bool) (i : J n) :
    colors209 (label209 w) (w 0) i = w i := by
  change xor (w 0) (par₉ (if (0 : J n) ≤ i then g₉ (w 0) + 0 - g₉ (w i) else 0)) = _
  rw [if_pos (Fin.zero_le _)]
  cases w 0 <;> cases w i <;> decide

theorem selectedV7209Simplex (w : J n → Bool) (f : J m →o J n) (x : S₆ m) :
    simplex209 w (M₆ f x) = simplex209 (w ∘ f) x := by
  rw [simplex209,← selectedV7209ChartMap,selectedV7209Label,selectedV7209Root]
  rfl

theorem selectedV7209Recover (e : Bar207 n) (b : Bool) :
    simplex209 (colors209 e b) = chart209 e b := by
  have h : label209 (colors209 e b) = e := by
    apply Subtype.ext
    funext i j
    by_cases a : i ≤ j
    · have p (w : J n → Bool) : (label209 w).val i j = xor (w i) (w j) := by
        change par₉ (if i ≤ j then g₉ (w i) + 0 - g₉ (w j) else 0) = _
        rw [if_pos a]
        cases w i <;> cases w j <;> decide
      rw [p]
      unfold colors209
      rw [e.property.2 0 i j (Fin.zero_le _) a]
      exact (show ∀ x y z : Bool, xor (xor x y) (xor x (xor y z)) = z from by decide) _ _ _
    exact ((label209 _).property.1 _ _ (le_of_not_ge a)).trans
      (e.property.1 _ _ (le_of_not_ge a)).symm
  rw [simplex209,h,show colors209 e b 0 = b by
    rw [colors209,e.property.1 0 0 le_rfl]; cases b <;> rfl]

def anchor209 : Up209 := simplex209 (n := 0) (fun _ => false) (V₆ 0)

theorem selectedV7209Anchor (x : S₆ n) : simplex209 (fun _ => false) x = anchor209 := by
  let f : J n →o J 0 := ⟨fun _ => 0,fun _ _ _ => le_rfl⟩
  have h := selectedV7209Simplex (n := 0) (fun _ => false) f x
  rw [show M₆ f x = V₆ 0 from Subsingleton.elim _ _] at h
  exact h.symm

def next209 (n : ℕ) : J n →o J (n+1) := ⟨Fin.succ,fun _ _ h => Fin.succ_le_succ_iff.mpr h⟩

def extra209 (w : J n → Bool) : J (n+1) → Bool := Fin.cases false w

def arc209 (w : J n → Bool) (x : S₆ n) : C(I,Up209) :=
  (simplex209 (extra209 w)).comp (line₉ (M₆ (next209 n) x) (V₆ 0)).toContinuousMap

theorem selectedV7209Arc (w : J n → Bool) (f : J m →o J n) (x : S₆ m) :
    arc209 (w ∘ f) x = arc209 w (M₆ f x) := by
  let g : J (m+1) →o J (n+1) := ⟨Fin.cases 0 (fun i => (f i).succ),by
    intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact Fin.zero_le _
    · exact Fin.zero_le _
    · exact False.elim (Nat.not_succ_le_zero _ h)
    · exact Fin.succ_le_succ_iff.mpr (f.monotone (Fin.succ_le_succ_iff.mp h))⟩
  have a : extra209 w ∘ g = extra209 (w ∘ f) := by
    funext i
    cases i using Fin.cases <;> rfl
  apply ContinuousMap.ext
  intro t
  let p : ⦋m+1⦌ ⟶ ⦋n+1⦌ := SimplexCategory.Hom.mk g
  have e := selectedV7209Simplex (extra209 w) g (line₉ (M₆ (next209 m) x) (V₆ 0) t)
  rw [a] at e
  refine e.symm.trans ?_
  change simplex209 (extra209 w) (M₆ p (line₉ _ _ t)) =
    simplex209 (extra209 w) (line₉ (M₆ (next209 n) (M₆ f x)) (V₆ 0) t)
  rw [selectedV7147Affine,_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_comp_apply,
    _root_.stdSimplex.map_comp_apply]
  rfl

theorem selectedV7209ArcEnds (w : J n → Bool) (x : S₆ n) :
    arc209 w x 0 = simplex209 w x ∧ arc209 w x 1 = anchor209 := by
  let p := line₉ (M₆ (next209 n) x) (V₆ 0)
  constructor
  · exact (congrArg (simplex209 (extra209 w)) p.source).trans
      (selectedV7209Simplex _ (next209 n) x)
  let f : J 0 →o J (n+1) := ⟨fun _ => 0,fun _ _ _ => le_rfl⟩
  have e := selectedV7209Simplex (extra209 w) f (V₆ 0)
  rw [_root_.stdSimplex.map_vertex] at e
  exact (congrArg (simplex209 (extra209 w)) p.target).trans e

theorem selectedV7209Contraction : ∃ C : C(Up209,C(I,Up209)),
    (∀ p, C p 0 = p ∧ C p 1 = anchor209) ∧ ∀ t, C anchor209 t = anchor209 := by
  obtain ⟨F,h⟩ := selectedV7209UpDescend (fun _ e b => arc209 (colors209 e b)) (by
    intro i j f e b x
    dsimp only
    rw [selectedV7209Colors,selectedV7209Arc])
  have c : Continuous F := by
    apply continuous_def.mpr
    intro W o
    apply selectedV7209UpOpen
    intro k e b
    change IsOpen ((fun x => F (chart209 e b x)) ⁻¹' W)
    simp only [h]
    apply o.preimage
    apply ContinuousMap.continuous_of_continuous_uncurry
    refine (simplex209 (extra209 (colors209 e b))).continuous.comp ?_
    apply Continuous.subtype_mk
    change Continuous (fun x : S₆ k × I => (1-x.2.val) • (M₆ (next209 k) x.1).val +
      x.2.val • (V₆ 0 : S₆ (k+1)).val)
    have a := (_root_.stdSimplex.continuous_map (next209 k)).comp
      (continuous_fst : Continuous (Prod.fst : S₆ k × I → S₆ k))
    exact (continuous_const.sub (continuous_subtype_val.comp continuous_snd)).smul
      (continuous_subtype_val.comp a) |>.add
        ((continuous_subtype_val.comp continuous_snd).smul continuous_const)
  refine ⟨⟨F,c⟩,?_,?_⟩
  · intro p
    obtain ⟨n,e,b,x,rfl⟩ := selectedV7209UpPresent p
    have a := selectedV7209ArcEnds (colors209 e b) x
    rw [selectedV7209Recover] at a
    change F _ 0 = _ ∧ F _ 1 = _
    rw [h]
    exact a
  intro t
  let w := fun _ : J 0 => false
  change F (chart209 (label209 w) (w 0) (V₆ 0)) t = anchor209
  rw [h,show colors209 (label209 w) (w 0) = w from funext (selectedV7209Root w)]
  have a : extra209 w = (fun _ => false) := by
    funext i
    cases i using Fin.cases <;> rfl
  unfold arc209
  rw [a]
  exact selectedV7209Anchor _

/-! A path model for the topological homotopy fibre. -/
def y209 := upProj209 anchor209
abbrev HF209 := {p : X₀ × C(I,Y₉) // p.2 0 = y209 ∧ p.2 1 = proj209 p.1}

def over209 : C(B₆,Up209) :=
  ⟨fun p => ⟨(proj209 p.val.1,p.val.2),p.property.trans (selectedV7209Over p.val.1).symm⟩,
    Continuous.subtype_mk ((proj209.continuous.comp
      (continuous_fst.comp continuous_subtype_val)).prodMk
      (continuous_snd.comp continuous_subtype_val)) _⟩

def ev209 : C(I × HF209,Y₉) :=
  ⟨fun z => z.2.val.2 z.1,continuous_eval.comp
    ((continuous_snd.comp (continuous_subtype_val.comp continuous_snd)).prodMk continuous_fst)⟩

theorem selectedV7209PathLift :
    ∃ W : C(I × HF209,Up209), (∀ t x, upProj209 (W (t,x)) = x.val.2 t) ∧
      ∀ x, W (0,x) = anchor209 := by
  let c := selectedV7209UpCover
  let f := ContinuousMap.const HF209 anchor209
  have h (x) : ev209 (0,x) = upProj209 (f x) := x.property.1
  exact ⟨c.liftHomotopy ev209 f h,fun t x => congrFun (c.liftHomotopy_lifts ev209 f h) (t,x),
    c.liftHomotopy_zero ev209 f h⟩

def W209 := Classical.choose selectedV7209PathLift
def C209 := Classical.choose selectedV7209Contraction

theorem selectedV7209W (t : I) (x : HF209) : upProj209 (W209 (t,x)) = x.val.2 t :=
  (Classical.choose_spec selectedV7209PathLift).1 t x

theorem selectedV7209C (p : Up209) : C209 p 0 = p ∧ C209 p 1 = anchor209 :=
  (Classical.choose_spec selectedV7209Contraction).1 p

theorem selectedV7209Fixed (t : I) : C209 anchor209 t = anchor209 :=
  (Classical.choose_spec selectedV7209Contraction).2 t

def end209 : C(HF209,B₆) := by
  have h (x : HF209) : P₉ (W209 (1,x)).val.2 = selectedV7131Real x.val.1 := by
    refine (W209 (1,x)).property.trans ?_
    change mat209 (upProj209 (W209 (1,x))) = _
    rw [selectedV7209W,x.property.2]
    exact selectedV7209Over _
  exact ⟨fun x => ⟨(x.val.1,(W209 (1,x)).val.2),h x⟩,
    Continuous.subtype_mk ((continuous_fst.comp continuous_subtype_val).prodMk
      (continuous_snd.comp (continuous_subtype_val.comp
        (W209.continuous.comp (continuous_const.prodMk continuous_id))))) _⟩

theorem selectedV7209Endpoint (x : HF209) : over209 (end209 x) = W209 (1,x) :=
  Subtype.ext (Prod.ext ((selectedV7209W 1 x).trans x.property.2).symm rfl)

def route209 (p : B₆) : C(I,Up209) :=
  ⟨fun t => C209 (over209 p) (σ t),(C209 _).continuous.comp unitInterval.continuous_symm⟩

def back209 : C(B₆,HF209) := by
  let g := fun p : B₆ => (⟨fun t => upProj209 (route209 p t),
    selectedV7209UpCover.continuous.comp (route209 p).continuous⟩ : C(I,Y₉))
  have c : Continuous g := by
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact selectedV7209UpCover.continuous.comp (continuous_eval.comp
      ((C209.continuous.comp (over209.continuous.comp continuous_fst)).prodMk
      (unitInterval.continuous_symm.comp continuous_snd)))
  have h (p : B₆) : g p 0 = y209 ∧ g p 1 = proj209 p.val.1 := by
    change upProj209 (C209 (over209 p) (σ 0)) = _ ∧ upProj209 (C209 (over209 p) (σ 1)) = _
    rw [unitInterval.symm_zero,unitInterval.symm_one,(selectedV7209C _).1,(selectedV7209C _).2]
    exact ⟨rfl,rfl⟩
  exact ⟨fun p => ⟨(p.val.1,g p),h p⟩,
    Continuous.subtype_mk ((continuous_fst.comp continuous_subtype_val).prodMk c) _⟩

theorem selectedV7209Return (p : B₆) : end209 (back209 p) = p := by
  let x := back209 p
  let a : C(I,Up209) := ⟨fun t => W209 (t,x),W209.continuous.comp
    (continuous_id.prodMk continuous_const)⟩
  have h : x.val.2 0 = upProj209 anchor209 := x.property.1
  let c := selectedV7209UpCover
  have l : a = c.liftPath x.val.2 anchor209 h :=
    (c.eq_liftPath_iff' h).mpr ⟨funext fun t => selectedV7209W t x,
      (Classical.choose_spec selectedV7209PathLift).2 x⟩
  have r : route209 p = c.liftPath x.val.2 anchor209 h := by
    refine (c.eq_liftPath_iff' h).mpr ⟨rfl,?_⟩
    change C209 (over209 p) (σ 0) = _
    rw [unitInterval.symm_zero,(selectedV7209C _).2]
  have e : W209 (1,x) = over209 p := by
    refine (DFunLike.congr_fun (l.trans r.symm) 1).trans ?_
    change C209 (over209 p) (σ 1) = _
    rw [unitInterval.symm_one,(selectedV7209C _).1]
  exact Subtype.ext (Prod.ext rfl (congrArg (fun v : Up209 => v.val.2) e))

/-! First deform a lifted path radially while keeping its ends.
Then move its parameter to the terminal value. -/
def shift209 (s t : I) : I := σ (σ s * σ t)

theorem selectedV7209Shift (s : I) :
    shift209 s 0 = s ∧ shift209 s 1 = 1 ∧ shift209 1 s = 1 := by
  simp [shift209]

def smooth209 (x : HF209) (a b : I) (h : b = 0 ∨ a = 1) : HF209 := by
  let v : C(I,Y₉) :=
    ⟨fun s => upProj209 (C209 (W209 (shift209 s b,x)) (a * σ s)),by
      refine selectedV7209UpCover.continuous.comp (continuous_eval.comp
        ((C209.continuous.comp (W209.continuous.comp ?_)).prodMk ?_))
      · exact (unitInterval.continuous_symm.comp
          (unitInterval.continuous_symm.mul continuous_const)).prodMk continuous_const
      exact continuous_const.mul unitInterval.continuous_symm⟩
  refine ⟨(x.val.1,v),?_,?_⟩
  · change upProj209 (C209 (W209 (shift209 0 b,x)) (a * σ 0)) = _
    rcases h with rfl|rfl
    · rw [(selectedV7209Shift 0).1,show W209 (0,x) = anchor209 from
        (Classical.choose_spec selectedV7209PathLift).2 x,
        selectedV7209Fixed]
      rfl
    rw [unitInterval.symm_zero,one_mul,(selectedV7209C _).2]
    rfl
  change upProj209 (C209 (W209 (shift209 1 b,x)) (a * σ 1)) = proj209 x.val.1
  rw [(selectedV7209Shift b).2.2,unitInterval.symm_one,mul_zero,
    (selectedV7209C _).1,selectedV7209W,x.property.2]

theorem selectedV7209Smooth {Z : Type} [TopologicalSpace Z]
    {x : Z → HF209} {a b : Z → I} (cx : Continuous x) (ca : Continuous a) (cb : Continuous b)
    (h : ∀ z, b z = 0 ∨ a z = 1) :
    Continuous (fun z => smooth209 (x z) (a z) (b z) (h z)) := by
  apply Continuous.subtype_mk
  refine ((continuous_fst.comp (continuous_subtype_val.comp cx))).prodMk ?_
  apply ContinuousMap.continuous_of_continuous_uncurry
  have cs := unitInterval.continuous_symm.comp (continuous_snd : Continuous (Prod.snd : Z × I → I))
  exact selectedV7209UpCover.continuous.comp (continuous_eval.comp
    ((C209.continuous.comp (W209.continuous.comp
      ((unitInterval.continuous_symm.comp
        (cs.mul (unitInterval.continuous_symm.comp (cb.comp continuous_fst)))).prodMk
          (cx.comp continuous_fst)))).prodMk ((ca.comp continuous_fst).mul cs)))

theorem selectedV7209Paths : ContinuousMap.Homotopic (back209.comp end209) (ContinuousMap.id HF209) := by
  let g : C(HF209,HF209) := ⟨fun x => smooth209 x 1 0 (.inl rfl),
    selectedV7209Smooth continuous_id continuous_const continuous_const (fun _ => .inl rfl)⟩
  have a : ContinuousMap.Homotopic (ContinuousMap.id HF209) g := by
    refine ⟨{ toFun := fun z => smooth209 z.2 z.1 0 (.inl rfl)
              continuous_toFun := selectedV7209Smooth continuous_snd continuous_fst
                continuous_const (fun _ => .inl rfl)
              map_zero_left := ?_
              map_one_left := fun _ => rfl }⟩
    intro x
    apply Subtype.ext
    refine Prod.ext rfl (ContinuousMap.ext ?_)
    intro s
    change upProj209 (C209 (W209 (shift209 s 0,x)) (0 * σ s)) = x.val.2 s
    rw [(selectedV7209Shift s).1,zero_mul,(selectedV7209C _).1,selectedV7209W]
  have b : ContinuousMap.Homotopic g (back209.comp end209) := by
    refine ⟨{ toFun := fun z => smooth209 z.2 1 z.1 (.inr rfl)
              continuous_toFun := selectedV7209Smooth continuous_snd continuous_const
                continuous_fst (fun _ => .inr rfl)
              map_zero_left := fun _ => rfl
              map_one_left := ?_ }⟩
    intro x
    apply Subtype.ext
    refine Prod.ext rfl (ContinuousMap.ext ?_)
    intro s
    change upProj209 (C209 (W209 (shift209 s 1,x)) (1 * σ s)) =
      upProj209 (C209 (over209 (end209 x)) (σ s))
    rw [(selectedV7209Shift s).2.1,one_mul,selectedV7209Endpoint]
  exact (a.trans b).symm

def coverEquiv209 : ContinuousMap.HomotopyEquiv HF209 B₆ where
  toFun := end209
  invFun := back209
  left_inv := selectedV7209Paths
  right_inv := by
    rw [show end209.comp back209 = ContinuousMap.id B₆ from ContinuousMap.ext selectedV7209Return]

theorem selectedV7209CoverModel : ContinuousMap.Homotopic (inc209.comp red209) (ContinuousMap.id B₆) := by
  obtain ⟨T,h⟩ := selectedV7209Deform
  exact ContinuousMap.Homotopic.symm ⟨{ toFun := fun z => T z.2 z.1
                                        continuous_toFun := continuous_eval.comp
                                          ((T.continuous.comp continuous_snd).prodMk continuous_fst)
                                        map_zero_left := fun p => (h p).1
                                        map_one_left := fun p => (h p).2 }⟩

def modelEquiv209 : ContinuousMap.HomotopyEquiv B₆ Z₉ where
  toFun := red209
  invFun := inc209
  left_inv := selectedV7209CoverModel
  right_inv := by
    rw [show red209.comp inc209 = ContinuousMap.id Z₉ from ContinuousMap.ext selectedV7209Retract]

def fibreEquiv209 : ContinuousMap.HomotopyEquiv HF209 (SSet.toTop.obj K208) :=
  coverEquiv209.trans modelEquiv209

theorem selectedV7209Fibre :
    ∃ e : ContinuousMap.HomotopyEquiv HF209 (SSet.toTop.obj K208),
      ∀ z, e (e.symm z) = z := by
  refine ⟨fibreEquiv209,?_⟩
  intro z
  change red209 (end209 (back209 (inc209 z))) = z
  rw [selectedV7209Return,selectedV7209Retract]

/-! Homotopy invariance on an arbitrary source. Vertical edges vary
with the vertex. Rigidity on the reduced base alone would not suffice. -/
open CategoryTheory.MonoidalCategory
open CategoryTheory.Limits

theorem selectedV7209Section (f : A ⟶ bar207) :
    (∃ c, test209 f c) ↔
      ∃ s : A ⟶ pullback f project207, s ≫ pullback.fst f project207 = 𝟙 A := by
  rw [selectedV7209Exact]
  constructor
  · rintro ⟨u,e⟩
    exact ⟨pullback.lift (𝟙 A) u (by rw [Category.id_comp,e]),pullback.lift_fst ..⟩
  rintro ⟨s,h⟩
  exact ⟨s ≫ pullback.snd f project207,by
    rw [Category.assoc,← pullback.condition,← Category.assoc,h,Category.id_comp]⟩

section
variable (H : A ⊗ T₁ ⟶ bar207)

def prism209 (x : A _⦋n⦌) (t : J n →o Fin 2) : Bar207 n :=
  H.app (op ⦋n⦌) (x,SSet.stdSimplex.objMk (m := op ⦋n⦌) t)

theorem selectedV7209Prism (x : A _⦋n⦌) (t : J n →o Fin 2) (u : J m →o J n) :
    prism209 H (sub209 x u) (t.comp u) = restrict207 u (prism209 H x t) := by
  let g : ⦋m⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk u
  let y : (A ⊗ T₁) _⦋n⦌ := (x,SSet.stdSimplex.objMk (m := op ⦋n⦌) t)
  exact ConcreteCategory.congr_hom (H.naturality g.op) y

def diag209 (x : A _⦋n⦌) (i j : J n) (h : i ≤ j) :=
  (prism209 H (sub209 x (seg208 i j h)) (OrderHom.id : Fin 2 →o Fin 2)).val 0 1

theorem selectedV7209Diag (x : A _⦋n⦌) (u : J m →o J n) (i j : J m) (h : i ≤ j) :
    diag209 H (sub209 x u) i j h = diag209 H x (u i) (u j) (u.monotone h) := by
  have e : seg208 (u i) (u j) (u.monotone h) = u.comp (seg208 i j h) := by
    apply DFunLike.ext
    intro a
    fin_cases a <;> rfl
  have l : sub209 (sub209 x u) (seg208 i j h) = sub209 x (u.comp (seg208 i j h)) :=
    ConcreteCategory.congr_hom (A.map_comp (op209 u) (op209 (seg208 i j h))).symm x
  rw [diag209,diag209,l,e]

theorem selectedV7209Cross (x : A _⦋n⦌) (i j : J n) (h : i ≤ j)
    (t : J n →o Fin 2) (a : t i = 0) (b : t j = 1) :
    (prism209 H x t).val i j = diag209 H x i j h := by
  have e : t.comp (seg208 i j h) = OrderHom.id := by
    apply DFunLike.ext
    intro k
    fin_cases k
    · exact a
    exact b
  have r := selectedV7209Prism H x t (seg208 i j h)
  rw [e] at r
  exact congrArg (fun q : Bar207 1 => q.val 0 1) r.symm

theorem selectedV7209Boundary (x : A _⦋n⦌) (i j : J n) (h : i ≤ j) :
    (at209 (SSet.ι₁ ≫ H) x).val i j = xor (xor (diag209 H x i i le_rfl)
      ((at209 (SSet.ι₀ ≫ H) x).val i j)) (diag209 H x j j le_rfl) := by
  let p := tri209 i j j h le_rfl
  let q := tri209 i i j le_rfl h
  let a := (SimplexCategory.σ (0 : Fin 2)).toOrderHom
  let b := (SimplexCategory.σ (1 : Fin 2)).toOrderHom
  have l : diag209 H x i j h = xor ((at209 (SSet.ι₀ ≫ H) x).val i j)
      (diag209 H x j j le_rfl) := by
    have e := (prism209 H (sub209 x p) a).property.2 0 1 2 (by decide) (by decide)
    rw [selectedV7209Cross H _ 0 2 (by decide) a rfl rfl,
      selectedV7209Cross H _ 1 2 (by decide) a rfl rfl,selectedV7209Diag,selectedV7209Diag] at e
    have g : (prism209 H (sub209 x p) a).val 0 1 = (at209 (SSet.ι₀ ≫ H) x).val i j := by
      let u := seg208 (n := 2) 0 1 (by decide)
      have w : a.comp u = OrderHom.const _ 0 := by
        apply DFunLike.ext
        intro k
        fin_cases k <;> rfl
      have t := selectedV7209Prism H (sub209 x p) a u
      rw [w,show sub209 (sub209 x p) u = sub209 x (p.comp u) from
        ConcreteCategory.congr_hom (A.map_comp (op209 p) (op209 u)).symm x] at t
      exact congrArg (fun z : Bar207 1 => z.val 0 1)
        (t.symm.trans (selectedV7209Prism H x (OrderHom.const _ 0) (p.comp u)))
    rw [g] at e
    exact e
  have r : diag209 H x i j h = xor (diag209 H x i i le_rfl)
      ((at209 (SSet.ι₁ ≫ H) x).val i j) := by
    have e := (prism209 H (sub209 x q) b).property.2 0 1 2 (by decide) (by decide)
    rw [selectedV7209Cross H _ 0 2 (by decide) b rfl rfl,
      selectedV7209Cross H _ 0 1 (by decide) b rfl rfl,selectedV7209Diag,selectedV7209Diag] at e
    have g : (prism209 H (sub209 x q) b).val 1 2 = (at209 (SSet.ι₁ ≫ H) x).val i j := by
      let u := seg208 (n := 2) 1 2 (by decide)
      have w : b.comp u = OrderHom.const _ 1 := by
        apply DFunLike.ext
        intro k
        fin_cases k <;> rfl
      have t := selectedV7209Prism H (sub209 x q) b u
      rw [w,show sub209 (sub209 x q) u = sub209 x (q.comp u) from
        ConcreteCategory.congr_hom (A.map_comp (op209 q) (op209 u)).symm x] at t
      exact congrArg (fun z : Bar207 1 => z.val 0 1)
        (t.symm.trans (selectedV7209Prism H x (OrderHom.const _ 1) (q.comp u)))
    rw [g] at e
    exact e
  exact (show ∀ i j a b : Bool, xor a j = xor i b → b = xor (xor i a) j from by decide)
    _ _ _ _ (l.symm.trans r)
end

def adjust209 (H : A ⊗ T₁ ⟶ bar207) (s : A ⟶ N₆) : A ⟶ N₆ where
  app i := TypeCat.ofHom fun x =>
    gauge206 (n := i.unop.len) (s.app i x) (fun j => g₉ (diag209 H x j j le_rfl))
  naturality i j a := by
    obtain ⟨⟨n⟩⟩ := i
    obtain ⟨⟨m⟩⟩ := j
    apply ConcreteCategory.hom_ext
    intro x
    let f := a.unop.toOrderHom
    have e : (s.app _ (sub209 x f) : D₆ m) = P₆ f (s.app _ x) :=
      ConcreteCategory.congr_hom (s.naturality a) x
    change gauge206 (s.app _ (sub209 x f)) (fun j => g₉ (diag209 H (sub209 x f) j j le_rfl)) =
      P₆ f (gauge206 (s.app _ x) (fun j => g₉ (diag209 H x j j le_rfl)))
    simp only [e,selectedV7209Diag,selectedV7206Gauge]

theorem selectedV7209Adjust (H : A ⊗ T₁ ⟶ bar207) (s : A ⟶ N₆) (x : A _⦋n⦌)
    (i j : J n) (h : i ≤ j) :
    (at209 (adjust209 H s ≫ project207) x).val i j =
      xor (xor (diag209 H x i i le_rfl) ((at209 (s ≫ project207) x).val i j))
        (diag209 H x j j le_rfl) := by
  let q : D₆ n := s.app _ x
  change par₉ (if i ≤ j then g₉ (diag209 H x i i le_rfl) + q.val.1 i j -
    g₉ (diag209 H x j j le_rfl) else 0) = _
  rw [if_pos h,selectedV7209Parity]
  rfl

theorem selectedV7209Step {f g : A ⟶ bar207} (e : step206 f g) :
    (∃ c, test209 f c) ↔ ∃ c, test209 g c := by
  obtain ⟨H,rfl,rfl⟩ := e
  rw [selectedV7209Exact,selectedV7209Exact]
  have ext' {a b : A ⟶ bar207}
      (h : ∀ n (x : A _⦋n⦌) (i j : J n), i ≤ j →
        (at209 a x).val i j = (at209 b x).val i j) : a = b := by
    apply NatTrans.ext
    funext i
    obtain ⟨⟨n⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro x
    apply Subtype.ext
    funext i j
    rcases le_total i j with l|l
    · exact h n x i j l
    exact ((at209 a x).property.1 i j l).trans ((at209 b x).property.1 i j l).symm
  constructor
  · rintro ⟨s,t⟩
    refine ⟨adjust209 H s,ext' ?_⟩
    intro n x i j h
    rw [selectedV7209Adjust H s x i j h,t,selectedV7209Boundary H x i j h]
  rintro ⟨s,t⟩
  refine ⟨adjust209 H s,ext' ?_⟩
  intro n x i j h
  rw [selectedV7209Adjust H s x i j h,t,selectedV7209Boundary H x i j h]
  exact (show ∀ x y z : Bool, xor (xor x (xor (xor x y) z)) z = y from by decide) _ _ _

theorem selectedV7209Invariant {f g : A ⟶ bar207} (e : Relation.EqvGen step206 f g) :
    (∃ c, test209 f c) ↔ ∃ c, test209 g c := by
  induction e with
  | rel _ _ h => exact selectedV7209Step h
  | refl => exact Iff.rfl
  | symm _ _ _ h => exact h.symm
  | trans _ _ _ _ _ l r => exact l.trans r

theorem selectedV7209HomotopyLift (f : A ⟶ bar207) :
    (∃ c, test209 f c) ↔ ∃ s : A ⟶ N₆, Relation.EqvGen step206 (s ≫ project207) f := by
  constructor
  · intro h
    obtain ⟨s,rfl⟩ := (selectedV7209Exact _).mp h
    exact ⟨s,.refl _⟩
  rintro ⟨s,h⟩
  exact (selectedV7209Invariant h).mp ((selectedV7209Exact _).mpr ⟨s,rfl⟩)

theorem selectedV7209Local (f : Δ[n] ⟶ bar207) : ∃ c, test209 f c := by
  obtain ⟨q,h⟩ := selectedV7207OntoBase n (SSet.yonedaEquiv f)
  apply (selectedV7209Exact f).mpr
  refine ⟨(SSet.yonedaEquiv (X := N₆) (n := ⦋n⦌)).symm q,?_⟩
  apply SSet.yonedaEquiv.injective
  rw [SSet.yonedaEquiv_comp,Equiv.apply_symm_apply]
  exact h

theorem selectedV7209NoGo (f : A ⟶ bar207) (h : equiv206 f) :
    (∀ n (u : Δ[n] ⟶ A), ∃ c, test209 (u ≫ f) c) ∧ ¬ ∃ c, test209 f c :=
  ⟨fun _ _ => selectedV7209Local _,fun w =>
    selectedV7208NoReplacement f h ((selectedV7209HomotopyLift f).mp w)⟩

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
#print axioms selectedV7209GetPut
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
#print axioms selectedV7209UpCover
#print axioms selectedV7209UpDouble
#print axioms selectedV7209Colors
#print axioms selectedV7209ChartMap
#print axioms selectedV7209UpDistinct
#print axioms selectedV7209UpFiber
#print axioms selectedV7209UpPresent
#print axioms selectedV7209UpOpen
#print axioms selectedV7209UpDescend
#print axioms selectedV7209Label
#print axioms selectedV7209Root
#print axioms selectedV7209Simplex
#print axioms selectedV7209Recover
#print axioms selectedV7209Anchor
#print axioms selectedV7209Arc
#print axioms selectedV7209ArcEnds
#print axioms selectedV7209Contraction
#print axioms selectedV7209PathLift
#print axioms selectedV7209W
#print axioms selectedV7209C
#print axioms selectedV7209Fixed
#print axioms selectedV7209Endpoint
#print axioms selectedV7209Return
#print axioms selectedV7209Shift
#print axioms selectedV7209Smooth
#print axioms selectedV7209Paths
#print axioms selectedV7209CoverModel
#print axioms selectedV7209Fibre
#print axioms selectedV7209Section
#print axioms selectedV7209Prism
#print axioms selectedV7209Diag
#print axioms selectedV7209Cross
#print axioms selectedV7209Boundary
#print axioms selectedV7209Adjust
#print axioms selectedV7209Step
#print axioms selectedV7209Invariant
#print axioms selectedV7209HomotopyLift
#print axioms selectedV7209Local
#print axioms selectedV7209NoGo
end
end KUOS.Architecture.QiC60KanV7209
