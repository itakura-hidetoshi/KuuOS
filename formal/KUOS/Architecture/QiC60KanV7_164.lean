import KUOS.Architecture.QiC60KanV7_163
import KUOS.Architecture.DependentOriginationEtaV139

/-! Occurrence actions, fixed-point obstruction and descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7164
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



theorem selectedV7164Fixed {A : Type} (γ : Γ₈) (a : I)
    (u : A → ∀ t : I, Path z₀ (γ t)) (s : Equiv.Perm A)
    (k : A) (fix : s k = k) :
    (∃ δ : Γ₈, ∀ i, ((u i a).trans (u (s i) a).symm).Homotopic δ) ↔
      ∀ i, (u i a).Homotopic (u (s i) a) := by
  constructor
  · rintro ⟨δ,h⟩ i
    exact (selectedV7162Action γ a u s (selectedV7163Transport γ a u s δ h) k fix i).1
  intro h
  refine ⟨Path.refl z₀,fun i => ?_⟩
  exact ((h i).hcomp (.refl _)).trans (Path.Homotopic.trans_symm _)

theorem selectedV7164Obstruction {A : Type} (γ : Γ₈) (a : I)
    (u : A → ∀ t : I, Path z₀ (γ t)) (s : Equiv.Perm A)
    (i k : A) (fix : s k = k) (l : u i = P₇ γ) (r : u (s i) = T₀ γ)
    (h : ∃ δ : Γ₈, ∀ j, ((u j a).trans (u (s j) a).symm).Homotopic δ) :
    γ.Homotopic (Path.refl z₀) := by
  have e := (selectedV7164Fixed γ a u s k fix).mp h i
  rw [l,r] at e
  exact (selectedV7160Transition γ a).symm.trans
    ((e.hcomp (.refl _)).trans (Path.Homotopic.trans_symm _))

theorem selectedV7164Sphere :
    ∃ γ : Γ₈, d₈ (C₉ γ) = 1 ∧ SelectedV7157Word γ ∧
      ¬ γ.Homotopic (Path.refl z₀) := by
  obtain ⟨γ,h⟩ := selectedV7159Onto (a₀ 1)
  have d : d₈ (C₉ γ) = 1 := by rw [h,selectedV7138Retract]
  refine ⟨γ,d,(selectedV7157Read _ _ (selectedV7159Read _)).mpr
    ((selectedV7157Projection _).2.2.mpr ⟨1,h.symm⟩),?_⟩
  intro e
  rw [(selectedV7159Equal _ _).mpr e,selectedV7159Zero,map_zero] at d
  exact zero_ne_one d

theorem selectedV7164VertexPath (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate 0) (x : S₂ m)
    (i : SelectedV7158Occurrence (K := N₂) q p x) :
    ∃ c : Path (R₇ N₂ q x) (R₇ N₂ p.val (V₅ 0)),
      ∀ t, c t = R₇ N₂ q (L₇ x (V₅ (i.val 0)) t) := by
  refine ⟨{ toFun := fun t => R₇ N₂ q (L₇ x (V₅ (i.val 0)) t)
            continuous_toFun := (R₇ N₂ q).continuous.comp (L₇ x (V₅ (i.val 0))).continuous
            source' := ?_
            target' := ?_ },fun _ => rfl⟩
  · exact congrArg (R₇ N₂ q) (L₇ x (V₅ (i.val 0))).source
  have e := (selectedV7143Unit N₂ i.val q (V₅ 0)).symm
  rw [_root_.stdSimplex.map_vertex,i.property.1] at e
  exact (congrArg (R₇ N₂ q) (L₇ x (V₅ (i.val 0))).target).trans e

theorem selectedV7164Action {A B : Type} (u : A → B) (s t : Equiv.Perm A) :
    (fun i => u ((s * t) i)) = (fun i => (fun j => u (s j)) (t i)) ∧
      (fun i => u (s (s.symm i))) = u := by
  exact ⟨rfl,funext fun i => congrArg u (s.apply_symm_apply i)⟩

theorem selectedV7164Triple {A : Type} (γ : Γ₈) (i j k : A)
    (ij : i ≠ j) (jk : j ≠ k) (ik : i ≠ k) :
    ∃ u : A → ∀ t : I, Path z₀ (γ t),
      (∀ b, Continuous (fun p : I × I => u b p.1 p.2)) ∧ u i = P₇ γ ∧ u j = T₀ γ ∧
      ∀ a, J₁ γ (u i) (u j) a = C₉ γ ∧ J₁ γ (u j) (u k) a = C₉ γ ∧
        ((ρ₇ (J₁ γ (u i) (u j) a) = ρ₇ (J₁ γ (u j) (u i) a) ∧
          ρ₇ (J₁ γ (u j) (u k) a) = ρ₇ (J₁ γ (u k) (u i) a)) ↔
          SelectedV7157Word γ) := by
  obtain ⟨w,c,h⟩ := selectedV7163Third γ
  let u := fun b : A => if b = i then P₇ γ else if b = j then T₀ γ else w
  have l : u i = P₇ γ := by simp [u]
  have r : u j = T₀ γ := by simp [u,ij.symm]
  have v : u k = w := by simp [u,ik.symm,jk.symm]
  refine ⟨u,?_,l,r,?_⟩
  · intro b
    by_cases bi : b = i
    · subst b
      rw [l]
      exact selectedV7160Prefix γ
    by_cases bj : b = j
    · subst b
      rw [r]
      exact (selectedV7160Suffix γ).1
    have e : u b = w := by simp [u,bi,bj]
    rw [e]
    exact c
  intro a
  rw [l,r,v]
  refine ⟨(selectedV7161Boundary γ a).1,(h a).1,?_⟩
  rw [selectedV7163Flip,(h a).2,selectedV7162Powers,
    selectedV7157Read _ _ (selectedV7159Read _)]

theorem selectedV7164Counterexample (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate 0) (x : S₂ m)
    (a b c : SelectedV7158Occurrence (K := N₂) q p x) (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c) :
    ∃ (s : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)) (γ : Γ₈)
      (u : SelectedV7158Occurrence (K := N₂) q p x → ∀ t : I, Path z₀ (γ t)),
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧ s a = b ∧ s c = c ∧
      (∀ i, Continuous (fun z : I × I => u i z.1 z.2)) ∧
      (∀ t, SelectedV7157Word ((u a t).trans (u b t).symm)) ∧
      ∀ t, ¬ ∃ δ : Γ₈, ∀ i, ((u i t).trans (u (s i) t).symm).Homotopic δ := by
  obtain ⟨s,_,hs,_,i,_,k,_⟩ := selectedV7163Rotations q p x a b c ab bc ac
  obtain ⟨γ,_,h,nz⟩ := selectedV7164Sphere
  obtain ⟨u,cu,l,r,_⟩ := selectedV7164Triple γ a b c ab bc ac
  refine ⟨s,γ,u,hs,i,k,cu,?_,?_⟩
  · intro t
    rw [l,r,(selectedV7161Boundary γ t).2]
    exact (selectedV7157Read _ _ (selectedV7159Read _)).mp h
  intro t e
  exact nz (selectedV7164Obstruction γ t u s a c k l (by rw [i,r]) e)


theorem selectedV7164Level (γ : Γ₈) (u v : ∀ t : I, Path z₀ (γ t))
    (cu : Continuous (fun x : I × I => u x.1 x.2))
    (cv : Continuous (fun x : I × I => v x.1 x.2))
    (a : I) (h : u a = v a) (b : I) : (u b).Homotopic (v b) := by
  have constL (w : ∀ t : I, Path z₀ (γ t))
      (c : Continuous (fun x : I × I => w x.1 x.2)) : L₉ γ w b = L₉ γ w a := by
    have k := (selectedV7159Equal _ _).mpr (selectedV7160Local γ w c a b)
    rwa [selectedV7159Difference,selectedV7159Zero,sub_eq_zero] at k
  have e : L₉ γ u a = L₉ γ v a := by unfold selectedV7159Level; rw [h]
  have z : ((u b).trans (v b).symm).Homotopic (Path.refl z₀) := by
    rw [← selectedV7159Equal,selectedV7160Change γ u v,constL u cu,constL v cv,e,
      sub_self,selectedV7159Zero]
  exact (Path.Homotopic.trans_refl _).symm.trans
    (((Path.Homotopic.refl _).hcomp (Path.Homotopic.symm_trans (v b)).symm).trans
      ((Path.Homotopic.trans_assoc _ _ _).symm.trans
        ((z.hcomp (.refl _)).trans (Path.Homotopic.refl_trans _))))

section Stars
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV135 (Link tailFace)
local notation "R₁" => selectedV7161Panel

theorem selectedV7164Panels (γ : Γ₈) (a : Link → I)
    (u : Panels (fun _ => (∀ t : I, Path z₀ (γ t))))
    (cu : ∀ f c h, Continuous (fun z : I × I => u f c h z.1 z.2))
    (l : ∀ f c h, f = tailFace c → u f c h 0 = P₇ γ 0)
    (r : ∀ f c h, f ≠ tailFace c → u f c h 1 = (Path.refl z₀).cast rfl γ.target) :
    R₁ γ a u = R₁ γ a (selectedV7161Sides γ) ∧
    ((∃! b : Link → G₀, panelsOf b = R₁ γ a u) ↔ SelectedV7157Word γ) := by
  have e : R₁ γ a u = R₁ γ a (selectedV7161Sides γ) := by
    funext f c h
    change ρ₇ (L₉ γ (u f c h) (a c)) = ρ₇ (L₉ γ (selectedV7161Sides γ f c h) (a c))
    have v := selectedV7163Endpoints γ (P₇ γ) (T₀ γ) rfl (selectedV7160Suffix γ).2
      (selectedV7160Prefix γ) (selectedV7160Suffix γ).1 (a c)
    unfold selectedV7161Sides
    by_cases k : f = tailFace c
    · rw [if_pos k,(selectedV7163Endpoints γ (u f c h) (T₀ γ) (l f c h k)
        (selectedV7160Suffix γ).2 (cu f c h) (selectedV7160Suffix γ).1 (a c)).1,v.1]
    rw [if_neg k,(selectedV7163Endpoints γ (P₇ γ) (u f c h) rfl (r f c h k)
      (selectedV7160Prefix γ) (cu f c h) (a c)).2.1,v.2.1]
  refine ⟨e,?_⟩
  rw [e,selectedV7161Star,selectedV7157Read _ _ (selectedV7159Read _)]

theorem selectedV7164Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ a b : Link → I, R₁ (γ.trans γ) a (selectedV7161Sides (γ.trans γ)) =
        R₁ ((γ.trans γ).trans γ) b (selectedV7161Sides ((γ.trans γ).trans γ))) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7160Kernel
  intro γ k δ pick
  obtain ⟨a,b,e⟩ := h γ k
  let c := KUOS.Architecture.DependentOriginationEtaV138.cycleEdge 0
  let f := KUOS.Architecture.DependentOriginationEtaV135.headFace c
  have fc : f ≠ tailFace c := Ne.symm (KUOS.Architecture.DependentOriginationEtaV135.different c)
  have t := congrArg (fun v : Panels (fun _ => G₀) =>
    v f c (KUOS.Architecture.DependentOriginationEtaV138.starUnion c).2) e
  have side (w : Γ₈) (x : I) : L₉ w (T₀ w) x = C₉ w :=
    (selectedV7163Endpoints w (P₇ w) (T₀ w) rfl (selectedV7160Suffix w).2
      (selectedV7160Prefix w) (selectedV7160Suffix w).1 x).2.1
  simp only [selectedV7161Panel,selectedV7161Sides,if_neg fc,side] at t
  have z : ρ₇ (C₉ γ) = 0 := by
    have y := congrArg ρ₇ (selectedV7161Recover γ (a c) (b c))
    rw [map_sub,(selectedV7161Boundary _ _).1,(selectedV7161Boundary _ _).1,← t,sub_self] at y
    exact y.symm
  have p := (selectedV7162Powers γ).mpr z
  refine ⟨0,(selectedV7161Boundary δ 0).2.mpr ?_⟩
  rcases pick with rfl|rfl
  · exact p.1
  exact p.2
end Stars

theorem selectedV7164Approx {J : Type} [Finite J] (γ : Γ₈)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → x ∈ closure {y | u j y = M₂ (f j) y})
    (seam : ∀ i j x y, a i x = a j y →
      ∃ (k : ℕ) (g : ⦋k⦌ ⟶ ⦋d i⦌) (h : ⦋k⦌ ⟶ ⦋d j⦌),
        (N₂).map g.op (q i) = (N₂).map h.op (q j) ∧
        (u i x,u j y) ∈ Pair₉ g h ∧ (M₂ (f i) x,M₂ (f j) y) ∈ Pair₉ g h) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (a j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  refine selectedV7163Approx γ a cov d q u f start ?_ seam
  intro j x h
  have c : Continuous (fun y : S₂ 2 => M₂ (f j) y) := _root_.stdSimplex.continuous_map (f j)
  have e := rim j x h
  rw [(isClosed_eq (u j).continuous c).closure_eq] at e
  exact e

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7164Compare {x : K _⦋0⦌} {C D : Type}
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
    (q : D → K _⦋n⦌) (sample : A → S₂ n)
    (detect : ∀ f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x),
      (∀ i, selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i)) →
      (U₆ K).app (op ⦋n⦌) (q (val f)) = SSet.yonedaEquiv f.map)
    (extendCheck : ∀ (f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)) (s : Finset A),
      (∀ i ∈ s, selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i)) →
      s ≠ Finset.univ → ∃ g, val g = val f ∧ ∃ j ∉ s, ∀ i ∈ insert j s,
        selectedV7128Eval g.map (sample i) = R₇ K (q (val g)) (sample i)) :
    Function.Bijective cmp := by
  let good := fun f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) =>
    Finset.univ.filter (fun i => selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i))
  apply selectedV7161Compare cl onto eq val cmp nat lift sur (fun f => Finset.univ \ good f)
  intro f
  have ok : ∀ i ∈ good f, selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i) :=
    fun _ h => (Finset.mem_filter.mp h).2
  by_cases e : good f = Finset.univ
  · exact Or.inl ⟨_,detect f (fun i => ok i (by rw [e]; exact Finset.mem_univ _))⟩
  obtain ⟨g,v,j,hj,w⟩ := extendCheck f (good f) ok e
  have t : ∀ i ∈ insert j (good f), i ∈ good g :=
    fun i h => Finset.mem_filter.mpr ⟨Finset.mem_univ _,w i h⟩
  refine Or.inr ⟨g,⟨?_,?_⟩,v⟩
  · intro i h
    exact Finset.mem_sdiff.mpr ⟨Finset.mem_univ _,fun k =>
      (Finset.mem_sdiff.mp h).2 (t i (Finset.mem_insert_of_mem k))⟩
  intro sub
  exact (Finset.mem_sdiff.mp (sub (Finset.mem_sdiff.mpr ⟨Finset.mem_univ j,hj⟩))).2
    (t j (Finset.mem_insert_self _ _))

theorem selectedV7164Tower {A B D Z : SSet.{0}} (p : A ⟶ B) (q : B ⟶ D) (f : A ⟶ Z)
    (hp : ∀ k, Function.Surjective (p.app k)) (hq : ∀ k, Function.Surjective (q.app k))
    (agree : ∀ k (x y : A.obj k), q.app k (p.app k x) = q.app k (p.app k y) →
      f.app k x = f.app k y) :
    ∃! g : B ⟶ Z, p ≫ g = f ∧ ∃! h : D ⟶ Z, q ≫ h = g := by
  obtain ⟨g,e,u⟩ := selectedV7163Effective p f hp
    (fun k x y t => agree k x y (congrArg (q.app k) t))
  refine ⟨g,⟨e,selectedV7163Effective q g hq ?_⟩,fun b hb => u b hb.1⟩
  intro k x y h
  obtain ⟨i,rfl⟩ := hp k x
  obtain ⟨j,rfl⟩ := hp k y
  have a := (selectedV7162Observe _ _).mp e k
  exact (a i).trans ((agree k i j h).trans (a j).symm)

#print axioms selectedV7164Fixed
#print axioms selectedV7164Obstruction
#print axioms selectedV7164Sphere
#print axioms selectedV7164VertexPath
#print axioms selectedV7164Action
#print axioms selectedV7164Triple
#print axioms selectedV7164Counterexample
#print axioms selectedV7164Level
#print axioms selectedV7164Panels
#print axioms selectedV7164Kernel
#print axioms selectedV7164Approx
#print axioms selectedV7164Compare
#print axioms selectedV7164Tower
end
end KUOS.Architecture.QiC60KanV7164
