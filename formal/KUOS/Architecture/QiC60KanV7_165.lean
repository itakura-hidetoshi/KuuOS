import KUOS.Architecture.QiC60KanV7_164
import KUOS.Architecture.DependentOriginationEtaV139

/-! Residual orbit transport and relative comparison of consecutive powers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7165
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




theorem selectedV7165Closed (γ : Γ₈) (h : SelectedV7139Closed γ) :
    ρ₇ (C₉ γ) = C₉ γ := by
  have d := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr h
  change C₉ γ - a₀ (d₈ (C₉ γ)) = C₉ γ
  rw [d,map_zero,sub_zero]

theorem selectedV7165Normalize (γ : Γ₈) :
    ∃ δ : Γ₈, SelectedV7139Closed δ ∧ C₉ δ = ρ₇ (C₉ γ) ∧
      (∀ ε : Γ₈, SelectedV7139Closed ε → ρ₇ (C₉ ε) = ρ₇ (C₉ γ) → ε.Homotopic δ) ∧
      (δ.Homotopic (Path.refl z₀) ↔ SelectedV7157Word γ) := by
  obtain ⟨δ,e⟩ := selectedV7159Onto (ρ₇ (C₉ γ))
  refine ⟨δ,(selectedV7139Kernel _ δ (selectedV7159Read δ)).mp ?_,e,?_,?_⟩
  · rw [e]
    exact (selectedV7157Projection _).1
  · intro ε h t
    rw [← selectedV7159Equal,e,← t,selectedV7165Closed ε h]
  rw [← selectedV7159Equal,e,selectedV7159Zero,selectedV7157Read _ _ (selectedV7159Read _)]

theorem selectedV7165Orbit {A : Type} (γ : Γ₈) (a : I)
    (u : A → ∀ t : I, Path z₀ (γ t)) (s : Equiv.Perm A) (B : Set A) (i : A) (hi : i ∈ B) :
    (∀ j ∈ B, ∀ k ∈ B, ρ₇ (J₁ γ (u (s j)) (u (s k)) a) = ρ₇ (J₁ γ (u j) (u k) a)) ↔
    ∃ δ : Γ₈, SelectedV7139Closed δ ∧
      ∀ j ∈ B, ρ₇ (J₁ γ (u j) (u (s j)) a) = C₉ δ := by
  constructor
  · intro h
    obtain ⟨δ,c,e,_⟩ := selectedV7165Normalize ((u i a).trans (u (s i) a).symm)
    refine ⟨δ,c,?_⟩
    intro j hj
    have t := h i hi j hj
    rw [selectedV7161Change γ (u i) (u j),map_add,map_sub] at t
    have z := add_left_cancel (t.trans (add_zero _).symm)
    exact (sub_eq_zero.mp z).trans e.symm
  rintro ⟨δ,_,h⟩ j hj k hk
  rw [selectedV7161Change γ (u j) (u k),map_add,map_sub,h j hj,h k hk,sub_self,add_zero]

theorem selectedV7165Pair (γ : Γ₈) (a : I) :
    (∃ δ : Γ₈, SelectedV7139Closed δ ∧
      ρ₇ (J₁ γ (P₇ γ) (T₀ γ) a) = C₉ δ ∧ ρ₇ (J₁ γ (T₀ γ) (P₇ γ) a) = C₉ δ) ↔
    ρ₇ (C₉ (γ.trans γ)) = 0 := by
  rw [← selectedV7163Flip γ a]
  constructor
  · rintro ⟨_,_,l,r⟩
    exact l.trans r.symm
  intro h
  obtain ⟨δ,c,e,_⟩ := selectedV7165Normalize γ
  have l := (congrArg ρ₇ (selectedV7161Boundary γ a).1).trans e.symm
  exact ⟨δ,c,l,h.symm.trans l⟩

theorem selectedV7165Triple (γ : Γ₈) :
    ∃ w : ∀ t : I, Path z₀ (γ t), Continuous (fun p : I × I => w p.1 p.2) ∧
      ∀ a, (∃ δ : Γ₈, SelectedV7139Closed δ ∧
        ρ₇ (J₁ γ (P₇ γ) (T₀ γ) a) = C₉ δ ∧ ρ₇ (J₁ γ (T₀ γ) w a) = C₉ δ ∧
        ρ₇ (J₁ γ w (P₇ γ) a) = C₉ δ) ↔ ρ₇ (C₉ ((γ.trans γ).trans γ)) = 0 := by
  obtain ⟨w,c,h⟩ := selectedV7163Third γ
  refine ⟨w,c,?_⟩
  intro a
  rw [← (h a).2]
  constructor
  · rintro ⟨_,_,_,l,r⟩
    exact l.trans r.symm
  intro t
  obtain ⟨δ,k,e,_⟩ := selectedV7165Normalize γ
  have l := (congrArg ρ₇ (h a).1).trans e.symm
  exact ⟨δ,k,(congrArg ρ₇ (selectedV7161Boundary γ a).1).trans e.symm,l,t.symm.trans l⟩

theorem selectedV7165Powers (γ : Γ₈) :
    (γ.trans γ).Homotopic ((γ.trans γ).trans γ) ↔ γ.Homotopic (Path.refl z₀) := by
  rw [← selectedV7159Equal,← selectedV7159Equal,selectedV7159Add (γ.trans γ) γ,
    selectedV7159Zero]
  constructor
  · intro h
    exact add_left_cancel (h.symm.trans (add_zero _).symm)
  intro h
  rw [h,add_zero]

section Stars
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV135 (Link tailFace headFace different)
open KUOS.Architecture.DependentOriginationEtaV138 (starUnion cycleEdge)
local notation "R₁" => selectedV7161Panel
local notation "Sides₁" => selectedV7161Sides

theorem selectedV7165Panel (γ δ : Γ₈) (a b : Link → I) :
    R₁ γ a (Sides₁ γ) = R₁ δ b (Sides₁ δ) ↔ ρ₇ (C₉ γ) = ρ₇ (C₉ δ) := by
  have level (w : Γ₈) (t : I) := selectedV7163Endpoints w (P₇ w) (T₀ w) rfl
    (selectedV7160Suffix w).2 (selectedV7160Prefix w) (selectedV7160Suffix w).1 t
  constructor
  · intro e
    let c := cycleEdge 0
    have t := congrArg (fun v : Panels (fun _ => G₀) =>
      v (headFace c) c (starUnion c).2) e
    simp only [selectedV7161Panel,selectedV7161Sides,if_neg (Ne.symm (different c)),
      (level γ (a c)).2.1,(level δ (b c)).2.1] at t
    exact t
  intro h
  funext f c k
  unfold selectedV7161Panel selectedV7161Sides
  by_cases e : f = tailFace c
  · rw [if_pos e,if_pos e,(level γ (a c)).1,(level δ (b c)).1]
  rw [if_neg e,if_neg e,(level γ (a c)).2.1,(level δ (b c)).2.1,h]

theorem selectedV7165Audit (γ : Γ₈) (h : SelectedV7139Closed γ) (a b : Link → I) :
    R₁ (γ.trans γ) a (Sides₁ (γ.trans γ)) =
      R₁ ((γ.trans γ).trans γ) b (Sides₁ ((γ.trans γ).trans γ)) ↔
      (e₈ γ).HomotopicRel (ContinuousMap.const _ o₀) b₉ := by
  rw [selectedV7165Panel,selectedV7159Add (γ.trans γ) γ,map_add,selectedV7165Closed γ h,
    ← selectedV7139Null,← selectedV7159Equal,selectedV7159Zero]
  constructor
  · intro e
    exact add_left_cancel (e.symm.trans (add_zero _).symm)
  intro e
  rw [e,add_zero]

theorem selectedV7165Descent (γ : Γ₈) (h : SelectedV7139Closed γ) (a : Link → I) :
    (∃! b : Link → G₀, panelsOf b = R₁ γ a (Sides₁ γ)) ↔
      (e₈ (γ.trans γ)).HomotopicRel (e₈ ((γ.trans γ).trans γ)) b₉ := by
  rw [selectedV7161Star,selectedV7165Closed γ h,← selectedV7146Square,
    selectedV7165Powers,← selectedV7159Equal,selectedV7159Zero]
end Stars

theorem selectedV7165Patch {J D : Type} [Finite J] [TopologicalSpace D] [CompactSpace D]
    (γ : Γ₈) (a : J → C(D,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (u v : ∀ j, C(D,S₂ (d j)))
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ (γ.trans γ) (a j x))
    (stop : ∀ j x, R₇ N₂ (q j) (v j x) = e₈ ((γ.trans γ).trans γ) (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → ∃ (k : ℕ) (f : ⦋k⦌ ⟶ ⦋d j⦌) (l r : S₂ k),
      M₂ f l = u j x ∧ M₂ f r = v j x ∧
      ∀ z, R₇ N₂ ((N₂).map f.op (q j)) z = R₇ N₂ ((N₂).map f.op (q j)) l)
    (seam : ∀ i j x y, a i x = a j y →
      SelectedV7158Seam (K := N₂) (q i) (q j) (u i x) (v i x) (u j y) (v j y)) :
    γ.Homotopic (Path.refl z₀) := by
  apply (selectedV7165Powers γ).mp
  apply (selectedV7146Square _ _).mpr
  let H (j : J) : C(I × D,S₂ (d j)) :=
    ⟨fun z => L₇ (u j z.2) (v j z.2) z.1,by
      apply Continuous.subtype_mk
      change Continuous (fun z : I × D =>
        (1-z.1.val) • (u j z.2).val + z.1.val • (v j z.2).val)
      fun_prop⟩
  let P := fun j => (R₇ N₂ (q j)).comp (H j)
  have coh (i j : J) (t : I) (x y : D) (e : a i x = a j y) :
      P i (t,x) = P j (t,y) :=
    selectedV7158Seam (K := N₂) _ _ _ _ _ _
      ((start i x).trans ((congrArg (e₈ (γ.trans γ)) e).trans (start j y).symm)) (seam i j x y e) t
  refine selectedV7146Relative a cov _ _ _ P ?_ ?_ ?_ coh
  · exact fun j x => (congrArg (R₇ N₂ (q j)) (L₇ (u j x) (v j x)).source).trans (start j x)
  · exact fun j x => (congrArg (R₇ N₂ (q j)) (L₇ (u j x) (v j x)).target).trans (stop j x)
  intro j t x b
  obtain ⟨k,f,l,r,hl,hr,h⟩ := rim j x b
  change R₇ N₂ (q j) (L₇ (u j x) (v j x) t) = _
  rw [← start j x,← hl,← hr,← selectedV7147Affine,← selectedV7143Unit,← selectedV7143Unit]
  exact h _

theorem selectedV7165Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (n : ℕ) (a : Fin n → C(S₂ 2,T₈)) (d : Fin n → ℕ)
        (q : ∀ j, (N₂) _⦋d j⦌) (u v : ∀ j, C(S₂ 2,S₂ (d j))),
        (∀ y, ∃ j x, a j x = y) ∧
        (∀ j x, R₇ N₂ (q j) (u j x) = e₈ (γ.trans γ) (a j x)) ∧
        (∀ j x, R₇ N₂ (q j) (v j x) = e₈ ((γ.trans γ).trans γ) (a j x)) ∧
        (∀ j x, a j x ∈ b₉ → u j x = v j x) ∧
        ∀ i j x y, a i x = a j y →
          SelectedV7158Seam (K := N₂) (q i) (q j) (u i x) (v i x) (u j y) (v j y)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7164Kernel
  intro γ k
  obtain ⟨n,a,d,q,u,v,cov,l,r,b,s⟩ := h γ k
  obtain ⟨G,e,t⟩ := selectedV7158Relative (K := N₂) a cov (e₈ (γ.trans γ)) b₉ d q u v l b s
  have g : G = e₈ ((γ.trans γ).trans γ) := by
    apply ContinuousMap.ext
    intro y
    obtain ⟨j,x,rfl⟩ := cov y
    exact (t j x).trans (r j x)
  rw [g] at e
  refine ⟨fun _ => 0,fun _ => 0,(selectedV7165Audit γ k _ _).mpr ?_⟩
  exact (selectedV7139Null γ).mp ((selectedV7165Powers γ).mp ((selectedV7146Square _ _).mpr e))

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7165Detector {x : K _⦋0⦌} {A : Type}
    (f : A → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)) (q : A → K _⦋n⦌) :
    ∃ sample : A → S₂ n, ∀ i,
      selectedV7128Eval (f i).map (sample i) = R₇ K (q i) (sample i) →
        (U₆ K).app (op ⦋n⦌) (q i) = SSet.yonedaEquiv (f i).map := by
  have one (i : A) : ∃ t : S₂ n,
      selectedV7128Eval (f i).map t = R₇ K (q i) t →
        (U₆ K).app (op ⦋n⦌) (q i) = SSet.yonedaEquiv (f i).map := by
    by_cases e : ∀ t, selectedV7128Eval (f i).map t = R₇ K (q i) t
    · refine ⟨V₅ 0,fun _ => ?_⟩
      apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
      exact ContinuousMap.ext (fun t => (e t).symm)
    obtain ⟨t,h⟩ := not_forall.mp e
    exact ⟨t,fun z => (h z).elim⟩
  choose t ht using one
  exact ⟨t,ht⟩

theorem selectedV7165Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (sur : Function.Surjective val)
    {A : Type} [Fintype A]
    (q : D → K _⦋n⦌)
    (rep : A → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (full : Function.Surjective rep)
    (step : ∀ (sample : A → S₂ n) (f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)) (s : Finset A),
      (∀ i ∈ s, selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i)) →
      s ≠ Finset.univ → ∃ g, val g = val f ∧ ∃ j ∉ s, ∀ i ∈ insert j s,
        selectedV7128Eval g.map (sample i) = R₇ K (q (val g)) (sample i)) :
    Function.Bijective cmp := by
  obtain ⟨sample,h⟩ := selectedV7165Detector rep (fun i => q (val (rep i)))
  refine selectedV7164Compare cl onto eq val cmp nat lift sur q sample ?_ (step sample)
  intro f k
  obtain ⟨i,rfl⟩ := full f
  exact h i (k i)

theorem selectedV7165Family {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B) (f : ∀ j, A j ⟶ Z)
    (cover : ∀ k (b : B.obj k), ∃ j x, (p j).app k x = b)
    (agree : ∀ k i j (x : (A i).obj k) (y : (A j).obj k),
      (p i).app k x = (p j).app k y → (f i).app k x = (f j).app k y) :
    ∃! g : B ⟶ Z, ∀ j, p j ≫ g = f j := by
  choose idx s hs using fun k b => cover k b
  let ev := fun k (b : B.obj k) => (f (idx k b)).app k (s k b)
  have loc (k) (j) (x : (A j).obj k) : ev k ((p j).app k x) = (f j).app k x :=
    agree k _ _ _ _ (hs k _)
  let g : B ⟶ Z :=
    { app := fun k => TypeCat.ofHom (ev k)
      naturality := by
        intro k l u
        apply ConcreteCategory.hom_ext
        intro b
        obtain ⟨j,x,rfl⟩ := cover k b
        change ev l (B.map u ((p j).app k x)) = Z.map u (ev k ((p j).app k x))
        have hp : (p j).app l ((A j).map u x) = B.map u ((p j).app k x) :=
          ConcreteCategory.congr_hom ((p j).naturality u) x
        rw [← hp,loc,loc]
        exact ConcreteCategory.congr_hom ((f j).naturality u) x }
  refine ⟨g,fun j => (selectedV7162Observe _ _).mpr (fun k => loc k j),?_⟩
  intro h e
  apply (selectedV7162Observe _ _).mpr
  intro k b
  obtain ⟨j,x,rfl⟩ := cover k b
  exact ((selectedV7162Observe _ _).mp (e j) k x).trans (loc k j x).symm

#print axioms selectedV7165Closed
#print axioms selectedV7165Normalize
#print axioms selectedV7165Orbit
#print axioms selectedV7165Pair
#print axioms selectedV7165Triple
#print axioms selectedV7165Powers
#print axioms selectedV7165Panel
#print axioms selectedV7165Audit
#print axioms selectedV7165Descent
#print axioms selectedV7165Patch
#print axioms selectedV7165Kernel
#print axioms selectedV7165Detector
#print axioms selectedV7165Compare
#print axioms selectedV7165Family
end
end KUOS.Architecture.QiC60KanV7165
