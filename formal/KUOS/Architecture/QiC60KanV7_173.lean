import KUOS.Architecture.QiC60KanV7_172
import KUOS.Architecture.DependentOriginationEtaV139

/-! Opposite tracks, spherical powers and descent of local coordinates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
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



def normalized173 (u : Γ₈) := u.trans (w₀ (-2))
def spherical173 (u : Γ₈) : Prop := ∃ i, a₀ i = C₉ u

theorem selectedV7173Lift {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    ¬ SelectedV7139Closed u ∧ SelectedV7139Closed (normalized173 u) ∧
      stage171 (normalized173 u) γ := by
  have e : C₉ (normalized173 u) = C₉ γ := by
    unfold normalized173
    rw [selectedV7159Add,selectedV7172Class h,selectedV7171Sphere,map_neg,
      add_assoc,add_neg_cancel,add_zero]
  refine ⟨?_,(selectedV7139Kernel _ _ (selectedV7159Read (normalized173 u))).mp ?_,
    (selectedV7171Stage _ _).mpr e⟩
  · intro c
    have z := (selectedV7139Kernel _ u (selectedV7159Read u)).mpr c
    have d := (selectedV7172Reading k h).1
    omega
  rw [e]
  exact (selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr k

theorem selectedV7173Reverse (γ : Γ₈) : C₉ γ.symm = -C₉ γ := by
  have e := (selectedV7159Equal _ _).mpr (Path.Homotopic.trans_symm γ)
  rw [selectedV7159Add,selectedV7159Zero] at e
  exact add_left_cancel (e.trans (add_neg_cancel _).symm)

theorem selectedV7173Closed (γ : Γ₈) (k : SelectedV7139Closed γ) :
    SelectedV7139Closed γ.symm := by
  apply (selectedV7139Kernel _ _ (selectedV7159Read γ.symm)).mp
  rw [selectedV7173Reverse,map_neg,
    (selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr k,neg_zero]

theorem selectedV7173Partners (γ : Γ₈) (k : SelectedV7139Closed γ) :
    ∃ v w : Γ₈, track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      d₈ (C₉ v) = 2 ∧ d₈ (C₉ w) = 2 ∧
      ρ₇ (C₉ v) = -C₉ γ ∧ ρ₇ (C₉ w) = -(C₉ γ + C₉ γ) := by
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨a,b⟩ := selectedV7172Reading (selectedV7173Closed γ k) l
  obtain ⟨c,d⟩ := selectedV7172Reading
    (selectedV7173Closed (sq172 γ) (selectedV7167Lifts γ k).1) r
  refine ⟨v,w,l,r,a,c,b.trans (selectedV7173Reverse γ),?_⟩
  rw [d,selectedV7173Reverse]
  exact congrArg Neg.neg (selectedV7159Add γ γ)

theorem selectedV7173Cancel {γ u v w : Γ₈} (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    stage171 (u.trans v) (w₀ 4) ∧ stage171 ((sq172 u).trans w) (w₀ 6) := by
  have a : a₀ 4 = a₀ 2 + a₀ 2 := by rw [← map_add,show (2:ℤ) + 2 = 4 by norm_num]
  have b : a₀ 6 = a₀ 2 + a₀ 2 + a₀ 2 := by
    rw [← map_add,← map_add,show (2:ℤ) + 2 + 2 = 6 by norm_num]
  unfold sq172 at r ⊢
  constructor
  · rw [selectedV7171Stage,selectedV7159Add,selectedV7171Sphere,selectedV7172Class h,
      selectedV7172Class l,selectedV7173Reverse,a]
    abel
  rw [selectedV7171Stage,selectedV7159Add,selectedV7159Add,selectedV7171Sphere,
    selectedV7172Class h,selectedV7172Class r,selectedV7173Reverse,selectedV7159Add,b]
  abel

theorem selectedV7173Index (u : Γ₈) (d : d₈ (C₉ u) = 2) :
    spherical173 (sq172 u) ↔ stage171 (sq172 u) (w₀ 4) := by
  rw [selectedV7171Stage,selectedV7171Sphere]
  constructor
  · rintro ⟨i,e⟩
    have t := congrArg d₈ e
    unfold sq172 at t
    rw [selectedV7138Retract,selectedV7159Add,map_add,d] at t
    have a : i = 4 := by omega
    exact e.symm.trans (congrArg a₀ a)
  exact fun e => ⟨4,e.symm⟩

theorem selectedV7173Degree (u : Γ₈) (d : d₈ (C₉ u) = 2) :
    spherical173 (cube172 u) ↔ stage171 (cube172 u) (w₀ 6) := by
  rw [selectedV7171Stage,selectedV7171Sphere]
  constructor
  · rintro ⟨i,e⟩
    have t := congrArg d₈ e
    unfold cube172 sq172 at t
    rw [selectedV7138Retract,selectedV7159Add,selectedV7159Add,map_add,map_add,d] at t
    have a : i = 6 := by omega
    exact e.symm.trans (congrArg a₀ a)
  exact fun e => ⟨6,e.symm⟩

theorem selectedV7173Tests {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    (spherical173 (sq172 u) ↔ C₉ γ + C₉ γ = 0) ∧
    (spherical173 (cube172 u) ↔ C₉ γ + C₉ γ + C₉ γ = 0) := by
  have b (v : Γ₈) : spherical173 v ↔ ρ₇ (C₉ v) = 0 := (selectedV7157Projection _).2.2.symm
  have e := (selectedV7172Reading k h).2
  unfold cube172 sq172
  constructor <;> simp only [b,selectedV7159Add,map_add,e]

theorem selectedV7173Joint {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    spherical173 (sq172 u) ∧ spherical173 (cube172 u) ↔ C₉ γ = 0 := by
  obtain ⟨p,q⟩ := selectedV7173Tests k h
  rw [p,q]
  constructor
  · rintro ⟨a,b⟩
    rwa [a,zero_add] at b
  intro e
  simp [e]

theorem selectedV7173Fixed {γ u v w : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    (spherical173 (sq172 u) ↔ stage171 u v) ∧
    (spherical173 (cube172 u) ↔ stage171 u w) := by
  obtain ⟨a,b⟩ := selectedV7173Cancel h l r
  have d := (selectedV7172Reading k h).1
  rw [selectedV7173Index u d,selectedV7173Degree u d]
  unfold cube172 sq172
  unfold sq172 at b
  rw [selectedV7171Stage,selectedV7159Add] at a b
  constructor
  · rw [selectedV7171Stage,selectedV7171Stage,← a,selectedV7159Add]
    exact ⟨add_left_cancel,congrArg (C₉ u + ·)⟩
  rw [selectedV7171Stage,selectedV7171Stage,← b,selectedV7159Add (u.trans u) u]
  exact ⟨add_left_cancel,congrArg (C₉ (u.trans u) + ·)⟩


theorem selectedV7173Descent {γ v w : Γ₈} (k : SelectedV7139Closed γ)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) (q : N₂ _⦋2⦌) :
    supported172 v w q ↔ C₉ γ = 0 := by
  have a := (selectedV7172Reading (selectedV7173Closed γ k) l).2
  have b := (selectedV7172Reading
    (selectedV7173Closed (sq172 γ) (selectedV7167Lifts γ k).1) r).2
  rw [selectedV7172Support,a,b,selectedV7173Reverse,selectedV7173Reverse,neg_inj]
  unfold sq172
  rw [selectedV7159Add]
  constructor
  · intro e
    exact add_left_cancel (e.symm.trans (add_zero _).symm)
  intro e
  rw [e,add_zero]

theorem selectedV7173Second {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    stage171 (mid172 γ) (cube172 γ) ↔
      spherical173 (sq172 u) ∧ spherical173 (cube172 u) := by
  rw [selectedV7172Second k h,selectedV7173Joint k h,selectedV7171Stage,selectedV7171Sphere,
    selectedV7172Class h]
  exact ⟨fun t => add_right_cancel (t.trans (zero_add _).symm),fun t => by rw [t,zero_add]⟩

abbrev fibre173 := {y : G₀ // d₈ y = 2}

def translate173 : fibre173 ≃ (d₈).ker where
  toFun y := ⟨y.val - a₀ 2,by
    change d₈ (y.val - a₀ 2) = 0
    rw [map_sub,y.property,selectedV7138Retract,sub_self]⟩
  invFun y := ⟨y.val + a₀ 2,by
    have t : d₈ y.val = 0 := y.property
    rw [map_add,t,selectedV7138Retract,zero_add]⟩
  left_inv y := Subtype.ext (sub_add_cancel _ _)
  right_inv y := Subtype.ext (add_sub_cancel_right _ _)

theorem selectedV7173Fibre :
    Subsingleton fibre173 ↔ ∀ y, d₈ y = 0 → y = 0 := by
  constructor
  · intro s y h
    let u : (d₈).ker := ⟨y,h⟩
    have e : translate173.symm u = translate173.symm 0 := s.elim _ _
    exact congrArg Subtype.val (translate173.symm.injective e)
  intro h
  constructor
  intro x y
  apply translate173.injective
  apply Subtype.ext
  exact (h _ (translate173 x).property).trans (h _ (translate173 y).property).symm

theorem selectedV7173Kernel
    (agree : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (v w : Γ₈) (q : N₂ _⦋2⦌), track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
        supported172 v w q) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have ker : ∀ y, d₈ y = 0 → y = 0 := by
    intro y e
    obtain ⟨γ,t⟩ := selectedV7159Onto y
    have k := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp (by rw [t,e])
    obtain ⟨v,w,q,l,r,s⟩ := agree γ k
    exact t.symm.trans ((selectedV7173Descent k l r q).mp s)
  exact ⟨selectedV7173Fibre.mpr ker,ker,
    ⟨AddEquiv.ofBijective a₀ (selectedV7138Complete.mpr ker)⟩⟩

theorem selectedV7173Witness (h : ¬ Subsingleton fibre173) :
    ∃ γ u : Γ₈, SelectedV7139Closed γ ∧ track172 γ u ∧
      (¬ spherical173 (sq172 u) ∨ ¬ spherical173 (cube172 u)) := by
  by_contra no
  apply h
  apply selectedV7173Fibre.mpr
  intro y e
  obtain ⟨γ,t⟩ := selectedV7159Onto y
  have k := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp (by rw [t,e])
  obtain ⟨u,l⟩ := selectedV7172Exists γ
  apply t.symm.trans
  apply (selectedV7173Joint k l).mp
  exact ⟨Classical.byContradiction fun z => no ⟨γ,u,k,l,Or.inl z⟩,
    Classical.byContradiction fun z => no ⟨γ,u,k,l,Or.inr z⟩⟩

theorem selectedV7173Local (q : N₂ _⦋m⦌) (T : Set (S₂ m))
    (cl : IsClosed T) (inj : Set.InjOn (R₇ N₂ q) T) (B : Set T₈)
    (F : C(T₈,X₀)) (a : ∀ x : ↥B, F x.val ∈ (R₇ N₂ q) '' T) :
      ∃! u : C(↥B,S₂ m), ∀ x, u x ∈ T ∧ R₇ N₂ q (u x) = F x.val := by
    choose u t e using fun x => a x
    have c : Continuous u := by
      rw [continuous_iff_isClosed]
      intro S k
      have eq : u ⁻¹' S = (fun x : ↥B => F x.val) ⁻¹' ((R₇ N₂ q) '' (T ∩ S)) := by
        ext x
        constructor
        · intro hx
          exact ⟨u x,⟨t x,hx⟩,e x⟩
        rintro ⟨y,⟨hy,hs⟩,l⟩
        change u x ∈ S
        rw [← inj hy (t x) (l.trans (e x).symm)]
        exact hs
      rw [eq]
      exact (selectedV7167Image (K := N₂) q _ (cl.inter k)).preimage
        (F.continuous.comp continuous_subtype_val)
    refine ⟨⟨u,c⟩,fun x => ⟨t x,e x⟩,?_⟩
    intro v hv
    exact ContinuousMap.ext fun x => inj (hv x).1 (t x) ((hv x).2.trans (e x).symm)

theorem selectedV7173Coordinates {D : Type} (a b c : D) (q : N₂ _⦋m⦌)
    (V W : D → Set (S₂ m))
    (l : ∀ i, IsClosed (V i) ∧ Set.InjOn (R₇ N₂ q) (V i))
    (r : ∀ i, IsClosed (W i) ∧ Set.InjOn (R₇ N₂ q) (W i))
    (B : Set T₈) (F G : C(T₈,X₀))
    (left : ∀ x : ↥B, F x.val ∈ (R₇ N₂ q) '' core169 a b c V)
    (right : ∀ x : ↥B, G x.val ∈ (R₇ N₂ q) '' core169 a b c W) :
    (∃! u : C(↥B,S₂ m), ∀ x, u x ∈ core169 a b c V ∧ R₇ N₂ q (u x) = F x.val) ∧
    (∃! v : C(↥B,S₂ m), ∀ x, v x ∈ core169 a b c W ∧ R₇ N₂ q (v x) = G x.val) :=
  ⟨selectedV7173Local q _ (selectedV7169Closed a b c V (fun i => (l i).1))
    (selectedV7169Core a b c V _ (fun i => (l i).2)) B F left,
   selectedV7173Local q _ (selectedV7169Closed a b c W (fun i => (r i).1))
    (selectedV7169Core a b c W _ (fun i => (r i).2)) B G right⟩

theorem selectedV7173Sample {A B : Type} [Finite A] (ok : A → B → Prop) :
    ∃ s : Finset B, ∀ a, (∀ i ∈ s, ok a i) → ∀ i, ok a i := by
  let bad := {a : A // ¬ ∀ i, ok a i}
  have fail (a : bad) := not_forall.mp a.property
  choose t ht using fail
  letI := Fintype.ofFinite bad
  refine ⟨Finset.univ.image t,?_⟩
  intro a h
  by_contra z
  let u : bad := ⟨a,z⟩
  exact ht u (h _ (Finset.mem_image.mpr ⟨u,Finset.mem_univ _,rfl⟩))

theorem selectedV7173Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    {B : Type} [Finite B] (gen : B → K _⦋n+1⦌)
    {A : Type} [Finite A] (q : D → A → K _⦋n⦌)
    (r : D → A → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (value : ∀ y a, val (r y a) = y)
    (rel : ∀ f g, cmp (cl f) = cmp (cl g) →
      SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n)) :
    ∃ (s : D → Finset (S₂ n))
      (t : ∀ f g, cmp (cl f) = cmp (cl g) → Finset (Fin (n+2) × S₂ n)),
      (∀ y, ∃ a, ∀ i ∈ s y, R₇ K (q y a) i = selectedV7128Eval (r y a).map i) →
      (∀ f g e, ∃ b, ∀ i ∈ t f g e,
        R₇ K (gen b) (F₅ i.1 i.2) = selectedV7128Eval (rel f g e).map (F₅ i.1 i.2)) →
      Function.Bijective cmp := by
  have point (y : D) := selectedV7173Sample (fun a i =>
    R₇ K (q y a) i = selectedV7128Eval (r y a).map i)
  have face (f g : SSet.PtSimplex K n x) (e : cmp (cl f) = cmp (cl g)) :=
    selectedV7173Sample (fun b (i : Fin (n+2) × S₂ n) =>
      R₇ K (gen b) (F₅ i.1 i.2) = selectedV7128Eval (rel f g e).map (F₅ i.1 i.2))
  choose s hs using point
  choose t ht using face
  refine ⟨s,t,?_⟩
  intro a b
  refine selectedV7172Compare cl onto eq val cmp nat gen ?_ q r value ?_
  · intro f g e
    obtain ⟨j,h⟩ := b f g e
    exact ⟨rel f g e,fun _ => ⟨j,fun i _ => ht f g e j h i⟩⟩
  intro y _
  obtain ⟨j,h⟩ := a y
  exact ⟨j,fun i _ => hs y j h i⟩

theorem selectedV7173Family {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B) (f : ∀ j, A j ⟶ Z)
    (cover : ∀ n (b : B.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    {C : SSet.{0}} (u : Z ⟶ C) (v : B ⟶ C)
    (overMap : ∀ j, f j ≫ u = p j ≫ v)
    {D : Type} (a b c : D)
    (obs : ∀ k, D → B.obj k → Z.obj k)
    (support : ∀ k j (x : (A j).obj k), supported169 a b c (fun i =>
      obs k i ((p j).app k x) = (f j).app k x)) :
    ∃! g : B ⟶ Z, (∀ j, p j ≫ g = f j) ∧ g ≫ u = v := by
  apply selectedV7167Family A p f cover u v overMap
  intro k i j x y e
  obtain ⟨d,l,r⟩ := selectedV7169Meet (support k i x) (support k j y)
  exact l.symm.trans ((congrArg (obs k d) e).trans r)

#print axioms selectedV7173Lift
#print axioms selectedV7173Reverse
#print axioms selectedV7173Closed
#print axioms selectedV7173Partners
#print axioms selectedV7173Cancel
#print axioms selectedV7173Index
#print axioms selectedV7173Degree
#print axioms selectedV7173Tests
#print axioms selectedV7173Joint
#print axioms selectedV7173Fixed
#print axioms selectedV7173Descent
#print axioms selectedV7173Second
#print axioms selectedV7173Fibre
#print axioms selectedV7173Kernel
#print axioms selectedV7173Witness
#print axioms selectedV7173Local
#print axioms selectedV7173Coordinates
#print axioms selectedV7173Sample
#print axioms selectedV7173Compare
#print axioms selectedV7173Family
end
end KUOS.Architecture.QiC60KanV7173
