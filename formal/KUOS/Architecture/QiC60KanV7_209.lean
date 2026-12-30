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

def sub209 (x : A _⦋n⦌) (u : J m →o J n) : A _⦋m⦌ :=
  A.map (SimplexCategory.Hom.mk u : ⦋m⦌ ⟶ ⦋n⦌).op x

def tri209 (i j k : J n) (a : i ≤ j) (b : j ≤ k) : Fin 3 →o J n :=
  (selectedV7123Tuple i j k k a b le_rfl).comp (SimplexCategory.δ (3 : Fin 4)).toOrderHom

def co209 (c : A _⦋2⦌ → M₂) (x : A _⦋n⦌) (i j k : J n) :=
  if h : i ≤ j ∧ j ≤ k then c (sub209 x (tri209 i j k h.1 h.2)) else 0

theorem selectedV7209Sub (x : A _⦋n⦌) (u : J m →o J n) (f : A ⟶ bar207) :
    at209 f (sub209 x u) = restrict207 u (at209 f x) :=
  ConcreteCategory.congr_hom (f.naturality (SimplexCategory.Hom.mk u : ⦋m⦌ ⟶ ⦋n⦌).op) x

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
  rw [h.1 _ _ _ _ _ l,h.1 _ _ _ _ _ (l.imp u.monotone u.monotone)]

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
    ConcreteCategory.congr_hom (s.naturality (SimplexCategory.Hom.mk u : ⦋m⦌ ⟶ ⦋n⦌).op) x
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
  exact ((selectedV7207Field (read209 s x) (selectedV7207Small _)).1 i j k (by omega)).symm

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
end
end KUOS.Architecture.QiC60KanV7209
