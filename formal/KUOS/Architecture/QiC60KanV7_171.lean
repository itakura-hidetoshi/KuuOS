import KUOS.Architecture.QiC60KanV7_170
import KUOS.Architecture.DependentOriginationEtaV139

/-! Rotating blocks, relative homotopies and the moving quarter seam.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7171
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

def middle171 (δ ε : Γ₈) : Γ₈ := (ε.trans δ).trans (δ.trans ε)

def stage171 (u v : Γ₈) := (e₈ u).HomotopicRel (e₈ v) b₉

theorem selectedV7171Stage (u v : Γ₈) : stage171 u v ↔ C₉ u = C₉ v :=
  (selectedV7146Square u v).symm.trans (selectedV7159Equal u v).symm

theorem selectedV7171Middle (δ ε : Γ₈) :
    C₉ (middle171 δ ε) = C₉ ((δ.trans ε).trans (δ.trans ε)) := by
  unfold middle171
  simp only [selectedV7159Add]
  rw [add_comm (C₉ ε) (C₉ δ)]

theorem selectedV7171First (δ ε : Γ₈) :
    stage171 ((δ.trans ε).trans (δ.trans ε)) (middle171 δ ε) :=
  (selectedV7171Stage _ _).mpr (selectedV7171Middle δ ε).symm

theorem selectedV7171Second (δ ε : Γ₈) :
    stage171 (middle171 δ ε) (((δ.trans ε).trans (δ.trans ε)).trans (δ.trans ε)) ↔
      C₉ δ + C₉ ε = 0 := by
  rw [selectedV7171Stage,selectedV7171Middle,selectedV7159Add ((δ.trans ε).trans (δ.trans ε)) (δ.trans ε)]
  simp only [selectedV7159Add]
  constructor
  · intro h
    exact add_left_cancel (h.symm.trans (add_zero _).symm)
  intro h
  simp only [h,add_zero]

theorem selectedV7171Join (u m v : Γ₈) (l : stage171 u m) (r : stage171 m v) :
    stage171 u v := (selectedV7171Stage _ _).mpr
  (((selectedV7171Stage _ _).mp l).trans ((selectedV7171Stage _ _).mp r))

def quarter171 (x : T₈) : T₈ := (half170 (half170 x.1),x.2)

theorem selectedV7171Trace (u v w : Γ₈) (x : T₈) :
    e₈ ((u.trans v).trans w) (quarter171 x) = e₈ u x := by
  change ((u.trans v).trans w) (half170 (half170 x.1)) (fun _ => x.2) = u x.1 (fun _ => x.2)
  rw [selectedV7170Half,selectedV7170Half]

theorem selectedV7171Seam (u v w p q r : Γ₈) (ne : C₉ u ≠ C₉ p)
    (H : C(I × T₈,X₀))
    (l : ∀ x, H (0,x) = e₈ ((u.trans v).trans w) x)
    (k : ∀ x, H (1,x) = e₈ ((p.trans q).trans r) x)
    (rim : ∀ x ∈ b₉, ∀ t, H (t,x) = o₀) :
    ∃ y : I, y ≠ 0 ∧ y ≠ 1 ∧
      H (0,quarter171 (1,y)) = o₀ ∧ H (1,quarter171 (1,y)) = o₀ ∧
      ∃ t : I, t ≠ 0 ∧ t ≠ 1 ∧ H (t,quarter171 (1,y)) ≠ o₀ := by
  by_contra no
  have c : Continuous half170 := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.div_const _
  have cq : Continuous quarter171 :=
    (c.comp (c.comp continuous_fst)).prodMk continuous_snd
  have a (x : T₈) := (l (quarter171 x)).trans (selectedV7171Trace u v w x)
  have b (x : T₈) := (k (quarter171 x)).trans (selectedV7171Trace p q r x)
  apply ne
  apply (selectedV7171Stage u p).mp
  refine ⟨{ toFun := fun y => H (y.1,quarter171 y.2)
            continuous_toFun := H.continuous.comp (continuous_fst.prodMk (cq.comp continuous_snd))
            map_zero_left := a
            map_one_left := b
            prop' := ?_ }⟩
  intro t x hx
  refine Eq.trans ?_ (selectedV7146Rim u x hx).symm
  by_cases h : quarter171 x ∈ b₉
  · exact rim _ h t
  obtain ⟨s,y⟩ := x
  have e : s = 1 := by
    change (s = 0 ∨ s = 1) ∨ (y = 0 ∨ y = 1) at hx
    rcases hx with (z|z)|z
    · subst s
      exact False.elim (h (Or.inl (Or.inl (Subtype.ext (by norm_num [quarter171,half170])))))
    · exact z
    · exact False.elim (h (Or.inr z))
  subst s
  have j := (a (1,y)).trans (selectedV7146Rim u _ hx)
  have i := (b (1,y)).trans (selectedV7146Rim p _ hx)
  by_cases z : t = 0
  · subst t
    exact j
  by_cases d : t = 1
  · subst t
    exact i
  by_contra bad
  exact no ⟨y,fun f => h (Or.inr (Or.inl f)),fun f => h (Or.inr (Or.inr f)),
    j,i,t,z,d,bad⟩


theorem selectedV7171Example :
    ∃ δ ε : Γ₈, C₉ δ ≠ C₉ ε ∧ C₉ ε ≠ C₉ (δ.trans ε) ∧
      stage171 ((δ.trans ε).trans (δ.trans ε)) (middle171 δ ε) ∧
      stage171 (middle171 δ ε) (((δ.trans ε).trans (δ.trans ε)).trans (δ.trans ε)) := by
  obtain ⟨δ,l⟩ := selectedV7159Onto (-(a₀ 1))
  obtain ⟨ε,r⟩ := selectedV7159Onto (a₀ 1)
  have z : C₉ δ + C₉ ε = 0 := by rw [l,r,neg_add_cancel]
  refine ⟨δ,ε,?_,?_,selectedV7171First δ ε,(selectedV7171Second δ ε).mpr z⟩
  · intro e
    have t := congrArg d₈ (l.symm.trans (e.trans r))
    rw [map_neg,selectedV7138Retract] at t
    omega
  intro e
  have t := congrArg d₈ (r.symm.trans (e.trans ((selectedV7159Add δ ε).trans z)))
  rw [selectedV7138Retract,map_zero] at t
  exact one_ne_zero t

theorem selectedV7171Finite {J : Type} (U : J → Set T₈)
    (h : ∀ x, ∃ j, x ∈ interior (U j)) :
    ∃ s : Finset J, ∀ x, ∃ j ∈ s, x ∈ U j := by
  have c : (Set.univ : Set T₈) ⊆ ⋃ j, interior (U j) :=
    fun x _ => Set.mem_iUnion.mpr (h x)
  obtain ⟨s,k⟩ := isCompact_univ.elim_finite_subcover (fun j => interior (U j)) (fun _ => isOpen_interior) c
  refine ⟨s,fun x => ?_⟩
  obtain ⟨j,l⟩ := Set.mem_iUnion.mp (k (Set.mem_univ x))
  obtain ⟨m,n⟩ := Set.mem_iUnion.mp l
  exact ⟨j,m,interior_subset n⟩

theorem selectedV7171Refine (γ : Γ₈) {J : Type} (U : J → Set T₈)
    (cl : ∀ j, IsClosed (U j)) (h : ∀ x, ∃ j, x ∈ interior (U j)) :
    ∃ (s : Finset J) (p : Finset (Σ i : ℕ, (N₂) _⦋i⦌))
      (B : ↥p × ↥s → Set T₈), (∀ k, IsClosed (B k) ∧ B k ⊆ U k.2.val) ∧
      (∀ x, ∃ k, x ∈ B k) ∧
      ∀ k x, x ∈ B k ↔ x ∈ U k.2.val ∧ ∃ u v : S₂ k.1.val.1,
        R₇ N₂ k.1.val.2 u = e₈ (γ.trans γ) x ∧
        R₇ N₂ k.1.val.2 v = e₈ ((γ.trans γ).trans γ) x := by
  obtain ⟨s,k⟩ := selectedV7171Finite U h
  refine ⟨s,selectedV7169Refine γ (fun j : ↥s => U j.val) (fun j => cl j.val) ?_⟩
  intro x
  obtain ⟨j,a,b⟩ := k x
  exact ⟨⟨j,a⟩,b⟩

theorem selectedV7171Votes {D : Type} (a b c : D) (u v : Γ₈)
    (s t : Link → I) (obs : D → Panels (fun _ => G₀))
    (l : ∀ f e h, supported169 a b c (fun i =>
      obs i f e h = R₁ u s (Sides₁ u) f e h))
    (r : ∀ f e h, supported169 a b c (fun i =>
      obs i f e h = R₁ v t (Sides₁ v) f e h)) :
    ρ₇ (C₉ u) = ρ₇ (C₉ v) := by
  apply (selectedV7165Panel u v s t).mp
  funext f e h
  obtain ⟨i,p,q⟩ := selectedV7169Meet (l f e h) (r f e h)
  exact p.symm.trans q

def bridges171 (γ : Γ₈) : Prop :=
  ∃ (D : Type) (a b c : D) (s t : Link → I) (obs : D → Panels (fun _ => G₀)),
    (∀ f e h, supported169 a b c (fun i =>
      obs i f e h = R₁ (γ.trans γ) s (Sides₁ (γ.trans γ)) f e h)) ∧
    (∀ f e h, supported169 a b c (fun i =>
      obs i f e h = R₁ ((γ.trans γ).trans γ) t (Sides₁ ((γ.trans γ).trans γ)) f e h))

theorem selectedV7171Kernel (h : ∀ γ : Γ₈, SelectedV7139Closed γ → bridges171 γ) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7164Kernel
  intro γ k
  obtain ⟨D,a,b,c,s,t,obs,l,r⟩ := h γ k
  have q := selectedV7171Votes a b c (γ.trans γ) ((γ.trans γ).trans γ) s t obs l r
  exact ⟨s,t,(selectedV7165Panel _ _ s t).mpr q⟩

theorem selectedV7171Pool {A B : Type} [Finite A] (gen : A → B) :
    ∃ Q : Finset B, ∀ a, gen a ∈ Q := by
  letI := Fintype.ofFinite A
  exact ⟨Finset.univ.image gen,fun a => Finset.mem_image.mpr ⟨a,Finset.mem_univ _,rfl⟩⟩

theorem selectedV7171Candidate {A : Type} [Finite A] {x : K _⦋0⦌}
    (f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (gen : A → K _⦋n⦌)
    (test : ∀ s : Finset (S₂ n), ∃ q : A, ∀ t ∈ s,
      R₇ K (gen q) t = selectedV7128Eval f.map t) :
    ∃! g : SSet.PtSimplex K n x, selectedV7151Unit g = f := by
  obtain ⟨Q,h⟩ := selectedV7171Pool gen
  apply selectedV7170Candidate (K := K) (x := x) f Q
  intro s
  obtain ⟨q,l⟩ := test s
  exact ⟨⟨gen q,h q⟩,l⟩

theorem selectedV7171Relation {A : Type} [Finite A] {x : K _⦋0⦌} {i : Fin (n+1)} {f g : SSet.PtSimplex K n x}
    (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i)
    (gen : A → K _⦋n+1⦌)
    (test : ∀ s : Finset (Fin (n+2) × S₂ n), ∃ q : A, ∀ t ∈ s,
      R₇ K (gen q) (F₅ t.1 t.2) = selectedV7128Eval r.map (F₅ t.1 t.2)) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  obtain ⟨Q,h⟩ := selectedV7171Pool gen
  apply selectedV7170Relation r Q
  intro s
  obtain ⟨q,l⟩ := test s
  exact ⟨⟨gen q,h q⟩,l⟩

theorem selectedV7171Higher {J : Type} [Fintype J] (A : J → Type) [∀ j, Fintype (A j)]
    (observe : ∀ j, ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A j) :
    ∃ a b : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), (∀ j, observe j a = observe j b) ∧
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ a ≫ U₆ N₂ =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ b ≫ U₆ N₂ ∧
      a ≫ U₆ N₂ ≠ b ≫ U₆ N₂ := by
  obtain ⟨a,b,e,h,k⟩ := selectedV7170Higher (A := ∀ j, A j) (fun f j => observe j f)
  exact ⟨a,b,fun j => congrFun e j,h,k⟩


theorem selectedV7171Sphere (n : ℤ) : C₉ (w₀ n) = a₀ n := by
  have e : (C₉ (w₀ n)).toMul = (a₀ n).toMul :=
    (s₀).injective ((selectedV7159Read _).trans (selectedV7130Read n).symm)
  exact congrArg Additive.ofMul e

def left171 : Γ₈ := w₀ (-1)
def right171 (γ : Γ₈) : Γ₈ := (w₀ 1).trans γ

theorem selectedV7171Split (γ : Γ₈) :
    C₉ left171 + C₉ (right171 γ) = C₉ γ := by
  unfold left171 right171
  rw [selectedV7159Add,selectedV7171Sphere,selectedV7171Sphere,map_neg,
    ← add_assoc,neg_add_cancel,zero_add]

theorem selectedV7171Lift (U : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉) :
    ∃ γ : Γ₈, e₈ γ = (q₉).comp U ∧
      let ε := right171 γ
      let η := left171.trans ε
      let M := middle171 left171 ε
      stage171 γ η ∧ stage171 (γ.trans γ) M ∧
        C₉ left171 ≠ C₉ ε ∧ C₉ ε ≠ C₉ η ∧
        (stage171 M ((γ.trans γ).trans γ) ↔ C₉ γ = 0) := by
  have h : ∀ x ∈ b₉, ((q₉).comp U) x = o₀ := by
    intro x hx
    change q₉ (U x) = o₀
    rw [bd x hx]
    exact selectedV7138Proj
  obtain ⟨γ,e⟩ := selectedV7139Represent _ h
  have k : SelectedV7139Closed γ := ⟨U,bd,e.symm⟩
  have d := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr k
  have m := (selectedV7159Add left171 (right171 γ)).trans (selectedV7171Split γ)
  have t := selectedV7171Middle left171 (right171 γ)
  rw [selectedV7159Add (left171.trans (right171 γ)),m,← selectedV7159Add] at t
  have a : d₈ (C₉ left171) = -1 := by
    unfold left171
    rw [selectedV7171Sphere,selectedV7138Retract]
  have b : d₈ (C₉ (right171 γ)) = 1 := by
    unfold right171
    rw [selectedV7159Add,map_add,selectedV7171Sphere,selectedV7138Retract,d,add_zero]
  refine ⟨γ,e,(selectedV7171Stage _ _).mpr m.symm,(selectedV7171Stage _ _).mpr t.symm,?_,?_,?_⟩
  · intro eq
    have z := a.symm.trans ((congrArg d₈ eq).trans b)
    omega
  · intro eq
    exact one_ne_zero (b.symm.trans ((congrArg d₈ (eq.trans m)).trans d))
  rw [selectedV7171Stage,t,selectedV7159Add (γ.trans γ) γ]
  constructor
  · intro eq
    exact add_left_cancel (eq.symm.trans (add_zero _).symm)
  intro eq
  rw [eq,add_zero]


theorem selectedV7171Incidence (q : N₂ _⦋2⦌) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) q p x)
      (s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)),
      a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∀ P Q : SelectedV7158Occurrence (K := N₂) q p x → Prop, supported169 a b c (P ∘ s) → supported169 a b c (Q ∘ t) →
        ∃ i, P i ∧ Q i := by
  obtain ⟨p,x,a,b,c,ab,bc,ac⟩ := selectedV7169Triple q
  obtain ⟨s,t,l,r,u,v,w,d,e,f,h⟩ := selectedV7169Incidence q p x a b c ab bc ac
  refine ⟨p,x,a,b,c,s,t,ab,bc,ac,l,r,u,v,w,d,e,f,?_⟩
  intro P Q j k
  exact selectedV7169Meet ((h P).1.mp j) ((h Q).2.mp k)

#print axioms selectedV7171Stage
#print axioms selectedV7171Middle
#print axioms selectedV7171First
#print axioms selectedV7171Second
#print axioms selectedV7171Join
#print axioms selectedV7171Trace
#print axioms selectedV7171Seam
#print axioms selectedV7171Example
#print axioms selectedV7171Finite
#print axioms selectedV7171Refine
#print axioms selectedV7171Votes
#print axioms selectedV7171Kernel
#print axioms selectedV7171Pool
#print axioms selectedV7171Candidate
#print axioms selectedV7171Relation
#print axioms selectedV7171Higher
#print axioms selectedV7171Sphere
#print axioms selectedV7171Split
#print axioms selectedV7171Lift
#print axioms selectedV7171Incidence
end
end KUOS.Architecture.QiC60KanV7171
