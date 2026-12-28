import KUOS.Architecture.QiC60KanV7_160
import KUOS.Architecture.DependentOriginationEtaV139

/-! Transition cocycles, C60 star descent and relative patching.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7161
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

def selectedV7161Jump (γ : Γ₈) (u v : (∀ t : I, Path z₀ (γ t))) (a : I) : G₀ :=
  C₉ ((u a).trans (v a).symm)

local notation "J₁" => selectedV7161Jump

theorem selectedV7161Cocycle (γ : Γ₈) (u v w : (∀ t : I, Path z₀ (γ t))) (a : I) :
    J₁ γ u v a + J₁ γ v w a = J₁ γ u w a := by
  unfold selectedV7161Jump
  rw [selectedV7160Change γ u v,selectedV7160Change γ v w,
    selectedV7160Change γ u w,add_comm,sub_add_sub_cancel]

theorem selectedV7161Change (γ : Γ₈) (u v r s : (∀ t : I, Path z₀ (γ t))) (a : I) :
    J₁ γ r s a = J₁ γ u v a + (J₁ γ v s a - J₁ γ u r a) := by
  rw [← add_sub_assoc,selectedV7161Cocycle,← selectedV7161Cocycle γ u r s,
    add_sub_cancel_left]

theorem selectedV7161Member (γ : Γ₈) (u v : (∀ t : I, Path z₀ (γ t))) (a : I) :
    SelectedV7157Word ((u a).trans (v a).symm) ↔
      ρ₇ (L₉ γ u a) = ρ₇ (L₉ γ v a) := by
  rw [selectedV7157Read _ _ (selectedV7159Read _),selectedV7160Change γ u v,
    map_sub,sub_eq_zero,eq_comm]

theorem selectedV7161Invariant (γ : Γ₈) (u v r s : (∀ t : I, Path z₀ (γ t))) (a : I)
    (h : SelectedV7157Word ((u a).trans (r a).symm))
    (k : SelectedV7157Word ((v a).trans (s a).symm)) :
    ρ₇ (J₁ γ r s a) = ρ₇ (J₁ γ u v a) := by
  have l : ρ₇ (J₁ γ u r a) = 0 := (selectedV7157Read _ _ (selectedV7159Read _)).mp h
  have t : ρ₇ (J₁ γ v s a) = 0 := (selectedV7157Read _ _ (selectedV7159Read _)).mp k
  rw [selectedV7161Change γ u v r s,map_add,map_sub,t,l,sub_zero,add_zero]

theorem selectedV7161Primitive {A : Type} (r : A) (c : A → A → G₀)
    (law : ∀ i j k, c i j + c j k = c i k) :
    ∃! p : A → G₀, p r = 0 ∧ ∀ i j, c i j = p j - p i := by
  have z : c r r = 0 := add_left_cancel ((law r r r).trans (add_zero _).symm)
  refine ⟨c r,⟨z,fun i j => eq_sub_iff_add_eq.mpr ((add_comm _ _).trans (law r i j))⟩,?_⟩
  rintro p ⟨h,k⟩
  funext i
  rw [k r i,h,sub_zero]

theorem selectedV7161Boundary (γ : Γ₈) (a : I) :
    J₁ γ (P₇ γ) (T₀ γ) a = C₉ γ ∧
    (SelectedV7157Word ((P₇ γ a).trans (T₀ γ a).symm) ↔ ρ₇ (C₉ γ) = 0) := by
  have e := (selectedV7159Equal _ _).mpr (selectedV7160Transition γ a)
  refine ⟨e,?_⟩
  rw [selectedV7157Read _ _ (selectedV7159Read _),e]

theorem selectedV7161Recover (γ : Γ₈) (a b : I) :
    J₁ ((γ.trans γ).trans γ) (P₇ _) (T₀ _) b -
      J₁ (γ.trans γ) (P₇ _) (T₀ _) a = C₉ γ := by
  rw [(selectedV7161Boundary _ _).1,(selectedV7161Boundary _ _).1,selectedV7159Add,
    add_sub_cancel_left]

section Stars
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV138 (starAt starUnion cycleEdge)
open KUOS.Architecture.DependentOriginationEtaV135 (Link tailFace headFace different)

def selectedV7161Panel (γ : Γ₈) (a : Link → I) (u : Panels (fun _ => (∀ t : I, Path z₀ (γ t)))) :
    Panels (fun _ => G₀) := fun f c h => ρ₇ (L₉ γ (u f c h) (a c))

local notation "R₁" => selectedV7161Panel

theorem selectedV7161Descent (γ : Γ₈) (a : Link → I) (u : Panels (fun _ => (∀ t : I, Path z₀ (γ t)))) :
    (∀ f g c (h : c ∈ starAt f) (k : c ∈ starAt g),
      SelectedV7157Word ((u f c h (a c)).trans (u g c k (a c)).symm)) ↔
    ∃! b : Link → G₀, panelsOf b = R₁ γ a u := by
  rw [← starDescent (R₁ γ a u)]
  constructor
  · intro t f g c h k
    exact (selectedV7161Member γ (u f c h) (u g c k) (a c)).mp (t f g c h k)
  intro t f g c h k
  exact (selectedV7161Member γ (u f c h) (u g c k) (a c)).mpr (t f g c h k)

def selectedV7161Sides (γ : Γ₈) : Panels (fun _ => (∀ t : I, Path z₀ (γ t))) :=
  fun f c _ => if f = tailFace c then P₇ γ else T₀ γ

local notation "Sides₁" => selectedV7161Sides

theorem selectedV7161Star (γ : Γ₈) (a : Link → I) :
    (∃! b : Link → G₀, panelsOf b = R₁ γ a (Sides₁ γ)) ↔ ρ₇ (C₉ γ) = 0 := by
  rw [← selectedV7161Descent γ a (Sides₁ γ)]
  constructor
  · intro h
    let c := cycleEdge 0
    have k := h (tailFace c) (headFace c) c (starUnion c).1 (starUnion c).2
    unfold selectedV7161Sides at k
    simp only [if_pos rfl,if_neg (Ne.symm (different c))] at k
    exact (selectedV7161Boundary γ (a c)).2.mp k
  intro z f g c h k
  apply (selectedV7161Member γ (Sides₁ γ f c h) (Sides₁ γ g c k) (a c)).mpr
  have e := (selectedV7161Member γ (P₇ γ) (T₀ γ) (a c)).mp
    ((selectedV7161Boundary γ (a c)).2.mpr z)
  unfold selectedV7161Sides
  by_cases i : f = tailFace c <;> by_cases j : g = tailFace c <;> simp [i,j,e]

theorem selectedV7161Detect (γ : Γ₈) (a : Link → I) :
    (¬ ∀ c, ρ₇ (J₁ γ (P₇ γ) (T₀ γ) (a c)) = 0) ↔
      ∃ f c, ∃ _ : c ∈ starAt f, ρ₇ (J₁ γ (P₇ γ) (T₀ γ) (a c)) ≠ 0 := by
  exact obstructionDescent (A := fun _ => G₀) (fun c => J₁ γ (P₇ γ) (T₀ γ) (a c))
    (fun _ x => ρ₇ x = 0)

theorem selectedV7161Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∀ δ : Γ₈, (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) →
    ∃ a : Link → I, ∃! b : Link → G₀, panelsOf b = R₁ δ a (Sides₁ δ)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7160Kernel
  intro γ h δ c
  obtain ⟨a,k⟩ := data γ h δ c
  exact ⟨0,(selectedV7161Boundary δ 0).2.mpr ((selectedV7161Star δ a).mp k)⟩

theorem selectedV7161Criterion :
    (∀ y, d₈ y = 0 → y = 0) ↔
      ∀ (γ : Γ₈) (a : Link → I) (u : Panels (fun _ => (∀ t : I, Path z₀ (γ t)))),
        ∃! b : Link → G₀, panelsOf b = R₁ γ a u := by
  constructor
  · intro h γ a u
    apply (selectedV7161Descent γ a u).mp
    intro f g c i j
    apply (selectedV7161Member γ (u f c i) (u g c j) (a c)).mpr
    exact (h _ (selectedV7157Projection _).1).trans (h _ (selectedV7157Projection _).1).symm
  intro h
  exact (selectedV7161Kernel (fun _ _ δ _ => ⟨fun _ => 0,h δ _ (Sides₁ δ)⟩)).1

end Stars


theorem selectedV7161Orbit (γ : Γ₈) (a : I) (q : K _⦋m⦌)
    (p : K.nonDegenerate n) (x : S₂ m)
    (u : SelectedV7158Occurrence (K := K) q p x → (∀ t : I, Path z₀ (γ t)))
    (step : ∀ e ∈ selectedV7159Incidence (K := K) q p x, ∀ i,
      SelectedV7157Word ((u i a).trans (u (e i) a).symm))
    (i j : SelectedV7158Occurrence (K := K) q p x)
    (same : ∃ e ∈ selectedV7159Incidence (K := K) q p x, e i = j) :
    ρ₇ (L₉ γ (u i) a) = ρ₇ (L₉ γ (u j) a) := by
  refine (selectedV7160Orbit (K := K) q p x i j).mp same
    (fun k => ρ₇ (L₉ γ (u i) a) = ρ₇ (L₉ γ (u k) a)) ?_ rfl
  intro e h k t
  exact t.trans ((selectedV7161Member γ (u k) (u (e k)) a).mp (step e h k))

theorem selectedV7161Nearby {J Y : Type} [TopologicalSpace Y] (a : Y)
    (U V : J → Set Y) (W : Set Y) (hw : IsOpen W) (ha : a ∈ W)
    (t : Finset J) (cover : W ∩ (⋃ j, U j ∩ V j) ⊆ ⋃ j : ↥t, U j.val ∩ V j.val)
    (h : a ∈ closure (⋃ j, U j ∩ V j)) :
    ∃ j ∈ t, a ∈ closure (U j) ∧ a ∈ closure (V j) := by
  have z : a ∈ closure (W ∩ (⋃ j, U j ∩ V j)) := by
    apply mem_closure_iff.mpr
    intro B hb b
    obtain ⟨x,⟨i,k⟩,e⟩ := mem_closure_iff.mp h (B ∩ W) (hb.inter hw) ⟨b,ha⟩
    exact ⟨x,i,k,e⟩
  obtain ⟨j,r,l⟩ := selectedV7160Finite (fun j : ↥t => U j.val)
    (fun j : ↥t => V j.val) a (closure_mono cover z)
  exact ⟨j.val,j.property,r,l⟩

theorem selectedV7161Approx {J : Type} (γ : Γ₈) (s : Finset I)
    (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (d : Tri s → ℕ) (q : ∀ j, D₂ (d j)) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (A₅ s j x))
    (rim : ∀ j x, A₅ s j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, A₅ s i x = A₅ s j y →
      ∃ (k : J → ℕ) (g : ∀ l, ⦋k l⦌ ⟶ ⦋d i⦌) (h : ∀ l, ⦋k l⦌ ⟶ ⦋d j⦌),
        (∀ l, (N₂).map (g l).op (q i) = (N₂).map (h l).op (q j)) ∧
        let U := fun l => setOf fun p : S₂ 2 × S₂ 2 => (u i p.1,u j p.2) ∈ Pair₉ (g l) (h l)
        let V := fun l => setOf fun p : S₂ 2 × S₂ 2 => (M₂ (f i) p.1,M₂ (f j) p.2) ∈ Pair₉ (g l) (h l)
        ∃ (W : Set (S₂ 2 × S₂ 2)) (t : Finset J), IsOpen W ∧ (x,y) ∈ W ∧
          W ∩ (⋃ l, U l ∩ V l) ⊆ (⋃ l : ↥t, U l.val ∩ V l.val) ∧
          (x,y) ∈ closure (⋃ l, U l ∩ V l)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  apply selectedV7159Approx γ s z o d q u f start rim
  intro i j x y e
  obtain ⟨k,g,h,r,W,t,hw,ha,cover,b⟩ := seam i j x y e
  obtain ⟨l,_,c,v⟩ := selectedV7161Nearby (x,y)
    (fun l => setOf fun p : S₂ 2 × S₂ 2 => (u i p.1,u j p.2) ∈ Pair₉ (g l) (h l))
    (fun l => setOf fun p : S₂ 2 × S₂ 2 => (M₂ (f i) p.1,M₂ (f j) p.2) ∈ Pair₉ (g l) (h l))
    W hw ha t cover b
  exact ⟨k l,g l,h l,r l,c,v⟩


theorem selectedV7161Sphere (γ : Γ₈) (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (F : C(T₈,X₀)) (h : (e₈ γ).HomotopicRel F b₉)
    (n : ℤ) (tiles : ∀ (j : Tri s) x, F (A₅ s j x) = e₈ (w₀ n) (A₅ s j x)) :
    C₉ γ = a₀ n ∧ ρ₇ (C₉ γ) = 0 := by
  have e : F = e₈ (w₀ n) := by
    apply ContinuousMap.ext
    intro y
    obtain ⟨j,x,rfl⟩ := selectedV7158Cover s z o y
    exact tiles j x
  rw [e] at h
  have r := (selectedV7159Equal _ _).mpr ((selectedV7146Square γ (w₀ n)).mpr h)
  have v : C₉ (w₀ n) = a₀ n := by
    have p : (C₉ (w₀ n)).toMul = (a₀ n).toMul :=
      (s₀).injective ((selectedV7159Read _).trans (selectedV7130Read n).symm)
    exact congrArg Additive.ofMul p
  exact ⟨r.trans v,(selectedV7157Projection _).2.2.mpr ⟨n,(r.trans v).symm⟩⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7161Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (sur : Function.Surjective val)
    {A : Type} (missing : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → Finset A)
    (step : ∀ f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x),
      (∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv f.map) ∨
      ∃ g, missing g ⊂ missing f ∧ val g = val f) :
    Function.Bijective cmp := by
  apply selectedV7160Compare cl onto eq val cmp nat lift sur (fun f => (missing f).card)
  intro f
  rcases step f with h|⟨g,r,e⟩
  · exact Or.inl h
  exact Or.inr ⟨g,Finset.card_lt_card r,e⟩

theorem selectedV7161UniversalFamily :
    ∃ F : ℤ → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), Function.Injective F ∧
      (∀ (A : Type) [Finite A] (observe : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A),
        ∃ a, Infinite {i : ℤ // observe (F i) = a}) ∧
      ∀ i j,
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F i =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F j ∧
      ∀ v : (Δ[2] : SSet.{0}) _⦋0⦌,
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F i =
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F j := by
  obtain ⟨F,inj,h⟩ := selectedV7157Blind
  refine ⟨F,inj,?_,h⟩
  intro A inst observe
  by_contra bad
  let f : ℤ → A := fun i => observe (F i)
  haveI : ∀ a, Finite {i : ℤ // f i = a} :=
    fun a => Finite.of_not_infinite (fun l => bad ⟨a,l⟩)
  haveI : Finite ℤ := Finite.of_injective _ (Equiv.sigmaFiberEquiv f).symm.injective
  exact not_finite ℤ

#print axioms selectedV7161Jump
#print axioms selectedV7161Cocycle
#print axioms selectedV7161Change
#print axioms selectedV7161Member
#print axioms selectedV7161Invariant
#print axioms selectedV7161Primitive
#print axioms selectedV7161Boundary
#print axioms selectedV7161Recover
#print axioms selectedV7161Panel
#print axioms selectedV7161Descent
#print axioms selectedV7161Sides
#print axioms selectedV7161Star
#print axioms selectedV7161Detect
#print axioms selectedV7161Kernel
#print axioms selectedV7161Criterion
#print axioms selectedV7161Orbit
#print axioms selectedV7161Nearby
#print axioms selectedV7161Approx
#print axioms selectedV7161Sphere
#print axioms selectedV7161Compare
#print axioms selectedV7161UniversalFamily
end
end KUOS.Architecture.QiC60KanV7161
