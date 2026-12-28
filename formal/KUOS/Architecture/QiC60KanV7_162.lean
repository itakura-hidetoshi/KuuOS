import KUOS.Architecture.QiC60KanV7_161
import KUOS.Architecture.DependentOriginationEtaV139

/-! Continuous realization, anchored incidence and descent defects.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7162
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

theorem selectedV7162Realize (γ : Γ₈) (y : G₀) :
    ∃ u : ∀ t : I, Path z₀ (γ t), Continuous (fun p : I × I => u p.1 p.2) ∧
      ∀ a, L₉ γ u a = y := by
  obtain ⟨δ,e⟩ := selectedV7159Onto y
  let u := fun a : I => ((P₇ γ a).symm.trans δ).symm
  have h := Path.symm_continuous_family (P₇ γ) (selectedV7160Prefix γ)
  have k := Path.trans_continuous_family (fun a => (P₇ γ a).symm) h
    (fun _ => δ) (δ.continuous.comp continuous_snd)
  refine ⟨u,Path.symm_continuous_family _ k,?_⟩
  intro a
  unfold selectedV7159Level
  dsimp only [u]
  rw [← e,selectedV7159Equal,Path.symm_symm]
  exact (Path.Homotopic.trans_assoc _ _ _).symm.trans
    (((Path.Homotopic.trans_symm _).hcomp (.refl δ)).trans (Path.Homotopic.refl_trans δ))

theorem selectedV7162Cocycle {A : Type} (γ : Γ₈) (r : A) (c : A → A → G₀)
    (law : ∀ i j k, c i j + c j k = c i k) :
    ∃ u : A → ∀ t : I, Path z₀ (γ t),
      (∀ i, Continuous (fun p : I × I => u i p.1 p.2)) ∧
      (∀ a, L₉ γ (u r) a = 0) ∧ ∀ i j a, J₁ γ (u i) (u j) a = c i j := by
  obtain ⟨p,⟨h,e⟩,_⟩ := selectedV7161Primitive r c law
  choose u k l using fun i => selectedV7162Realize γ (p i)
  refine ⟨u,k,fun a => (l r a).trans h,?_⟩
  intro i j a
  unfold selectedV7161Jump
  rw [selectedV7160Change γ (u i) (u j),l,l,e]

theorem selectedV7162Anchored (γ : Γ₈) (a : I) (q : K _⦋m⦌)
    (p : K.nonDegenerate n) (x : S₂ m)
    (u : SelectedV7158Occurrence (K := K) q p x → ∀ t : I, Path z₀ (γ t))
    (e : Equiv.Perm (SelectedV7158Occurrence (K := K) q p x))
    (h : e ∈ selectedV7159Incidence (K := K) q p x)
    (i : SelectedV7158Occurrence (K := K) q p x)
    (anchors : ∀ j, ∃ (b : SelectedV7158Occurrence (K := K) q p x) (k : Fin (n+1)),
      e b = b ∧ i.val j = b.val k) :
    SelectedV7157Word ((u i a).trans (u (e i) a).symm) := by
  rw [selectedV7159Fixed (K := K) q p x e h i anchors]
  exact (selectedV7161Member γ (u i) (u i) a).mpr rfl

theorem selectedV7162Action {A : Type} (γ : Γ₈) (a : I)
    (u : A → ∀ t : I, Path z₀ (γ t)) (e : Equiv.Perm A)
    (inv : ∀ i j, J₁ γ (u (e i)) (u (e j)) a = J₁ γ (u i) (u j) a)
    (b : A) (fixed : e b = b) (i : A) :
    (u i a).Homotopic (u (e i) a) ∧ SelectedV7157Word ((u i a).trans (u (e i) a).symm) := by
  have h := inv b i
  rw [fixed] at h
  unfold selectedV7161Jump at h
  rw [selectedV7160Change γ (u b) (u (e i)),selectedV7160Change γ (u b) (u i)] at h
  have z : L₉ γ (u i) a = L₉ γ (u (e i)) a := by
    have t := congrArg (fun z => z + L₉ γ (u b) a) h
    simpa only [sub_add_cancel] using t.symm
  have w : ((u i a).trans (u (e i) a).symm).Homotopic (Path.refl z₀) := by
    rw [← selectedV7159Equal,selectedV7160Change γ (u i) (u (e i)),z,sub_self,selectedV7159Zero]
  refine ⟨?_,(selectedV7161Member γ (u i) (u (e i)) a).mpr (congrArg ρ₇ z)⟩
  exact (Path.Homotopic.trans_refl _).symm.trans
    (((Path.Homotopic.refl _).hcomp (Path.Homotopic.symm_trans (u (e i) a)).symm).trans
      ((Path.Homotopic.trans_assoc _ _ _).symm.trans
        ((w.hcomp (.refl _)).trans (Path.Homotopic.refl_trans _))))

theorem selectedV7162Powers (γ : Γ₈) :
    (ρ₇ (C₉ (γ.trans γ)) = 0 ∧ ρ₇ (C₉ ((γ.trans γ).trans γ)) = 0) ↔
      ρ₇ (C₉ γ) = 0 := by
  rw [selectedV7159Add (γ.trans γ) γ,map_add]
  constructor
  · rintro ⟨h,k⟩
    rwa [h,zero_add] at k
  intro h
  simp only [selectedV7159Add,map_add,h,zero_add,and_self]

section Stars
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV138 (starAt starUnion)
open KUOS.Architecture.DependentOriginationEtaV135 (Link tailFace)
local notation "R₁" => selectedV7161Panel

theorem selectedV7162Repair (γ : Γ₈) (a : Link → I)
    (u : Panels (fun _ => (∀ t : I, Path z₀ (γ t)))) :
    ∃ v : Panels (fun _ => (∀ t : I, Path z₀ (γ t))),
      (∀ f c h, Continuous (fun p : I × I => v f c h p.1 p.2)) ∧
      (∀ f c h t, d₈ (L₉ γ (v f c h) t) = d₈ (L₉ γ (u f c h) (a c))) ∧
      (∀ t : Link → I, ∃! b : Link → G₀, panelsOf b = R₁ γ t v) ∧
      ((∀ f c h, SelectedV7157Word ((u f c h (a c)).trans (v f c h (a c)).symm)) ↔
        ∃! b : Link → G₀, panelsOf b = R₁ γ a u) := by
  let b : Link → G₀ := fun c => R₁ γ a u (tailFace c) c (starUnion c).1
  let y := fun f c (h : c ∈ starAt f) => L₉ γ (u f c h) (a c)
  choose v k l using fun f c (h : c ∈ starAt f) =>
    selectedV7162Realize γ (a₀ (d₈ (y f c h)) + b c)
  have hb (c) : d₈ (b c) = 0 := (selectedV7157Projection _).1
  have hv (f c) (h : c ∈ starAt f) (t : I) : ρ₇ (L₉ γ (v f c h) t) = b c := by
    rw [l,map_add,(selectedV7157Projection _).2.2.mpr ⟨_,rfl⟩,zero_add]
    exact (selectedV7157Projection _).2.1
  refine ⟨v,k,?_,?_,?_⟩
  · intro f c h t
    rw [l,map_add,selectedV7138Retract,hb,add_zero]
  · intro t
    apply (selectedV7161Descent γ t v).mp
    intro f g c h i
    exact (selectedV7161Member γ (v f c h) (v g c i) (t c)).mpr
      ((hv f c h _).trans (hv g c i _).symm)
  rw [← selectedV7161Descent γ a u]
  constructor
  · intro H f g c h i
    have e (j) (s : c ∈ starAt j) := ((selectedV7161Member γ (u j c s) (v j c s) (a c)).mp
      (H j c s)).trans (hv j c s _)
    exact (selectedV7161Member γ (u f c h) (u g c i) (a c)).mpr ((e f h).trans (e g i).symm)
  intro H f c h
  apply (selectedV7161Member γ (u f c h) (v f c h) (a c)).mpr
  rw [hv]
  exact (selectedV7161Member γ (u f c h) (u (tailFace c) c (starUnion c).1) (a c)).mp
    (H f (tailFace c) c h (starUnion c).1)

end Stars

theorem selectedV7162Cycles (γ : Γ₈) (a : I)
    (u v w : ∀ t : I, Path z₀ (γ t))
    (turn : ρ₇ (J₁ γ u v a) = ρ₇ (J₁ γ v w a))
    (close : ρ₇ (J₁ γ v w a) = ρ₇ (J₁ γ w u a))
    (flip : ρ₇ (J₁ γ u v a) = ρ₇ (J₁ γ v u a)) :
    SelectedV7157Word ((u a).trans (v a).symm) := by
  have z : ρ₇ (J₁ γ v u a) + ρ₇ (J₁ γ u v a) = 0 := by
    rw [← map_add,selectedV7161Cocycle]
    unfold selectedV7161Jump
    rw [selectedV7160Change γ v v,sub_self,map_zero]
  have e := congrArg ρ₇ (selectedV7161Cocycle γ v w u a)
  rw [map_add,← close,← turn,← flip] at e
  rw [← flip,e] at z
  exact (selectedV7157Read _ _ (selectedV7159Read _)).mpr z

theorem selectedV7162Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ (a : I) (w : ∀ t : I, Path z₀ (γ t)),
      ρ₇ (J₁ γ (P₇ γ) (T₀ γ) a) = ρ₇ (J₁ γ (T₀ γ) w a) ∧
      ρ₇ (J₁ γ (T₀ γ) w a) = ρ₇ (J₁ γ w (P₇ γ) a) ∧
      ρ₇ (J₁ γ (P₇ γ) (T₀ γ) a) = ρ₇ (J₁ γ (T₀ γ) (P₇ γ) a)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7160Kernel
  intro γ k δ d
  obtain ⟨a,w,i,j,l⟩ := h γ k
  have z := (selectedV7161Boundary γ a).2.mp
    (selectedV7162Cycles γ a (P₇ γ) (T₀ γ) w i j l)
  have p := (selectedV7162Powers γ).mpr z
  refine ⟨a,(selectedV7161Boundary δ a).2.mpr ?_⟩
  rcases d with rfl|rfl
  · exact p.1
  exact p.2

theorem selectedV7162Time {A : Type} [Finite A]
    (q : K _⦋m⦌) (r : K _⦋n⦌) (u : C(I,S₂ m)) (v : C(I,S₂ n))
    (k : A → ℕ) (f : ∀ i, ⦋k i⦌ ⟶ ⦋m⦌) (g : ∀ i, ⦋k i⦌ ⟶ ⦋n⦌)
    (eq : ∀ i, K.map (f i).op q = K.map (g i).op r)
    (dense : Dense (⋃ i, {t | (u t,v t) ∈ Pair₉ (f i) (g i)})) (t : I) :
    R₇ K q (u t) = R₇ K r (v t) := by
  have h := dense t
  rw [closure_iUnion_of_finite] at h
  obtain ⟨i,b⟩ := Set.mem_iUnion.mp h
  obtain ⟨x,l,w⟩ := selectedV7159Limit (f i) (g i) u v t b
  rw [← l,← w,← selectedV7143Unit,← selectedV7143Unit,eq i]

theorem selectedV7162Approx {A J : Type} [Finite A] [Finite J] (γ : Γ₈)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, a i x = a j y →
      ∃ (k : A → ℕ) (g : ∀ l, ⦋k l⦌ ⟶ ⦋d i⦌) (h : ∀ l, ⦋k l⦌ ⟶ ⦋d j⦌),
        (∀ l, (N₂).map (g l).op (q i) = (N₂).map (h l).op (q j)) ∧
        Dense (⋃ l, setOf fun t : I => (L₇ (u i x) (M₂ (f i) x) t,L₇ (u j y) (M₂ (f j) y) t)
          ∈ Pair₉ (g l) (h l))) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (a j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  let H (j : J) : C(I × S₂ 2,S₂ (d j)) :=
    ⟨fun z => L₇ (u j z.2) (M₂ (f j) z.2) z.1,by
      have c : Continuous (fun x : S₂ 2 => M₂ (f j) x) := _root_.stdSimplex.continuous_map (f j)
      apply Continuous.subtype_mk
      change Continuous (fun z : I × S₂ 2 =>
        (1-z.1.val) • (u j z.2).val + z.1.val • (M₂ (f j) z.2).val)
      fun_prop⟩
  let P := fun j => (R₇ N₂ (q j)).comp (H j)
  have fixed (j : J) (t : I) (x : S₂ 2) (h : u j x = M₂ (f j) x) :
      P j (t,x) = e₈ γ (a j x) := by
    change R₇ N₂ (q j) (L₇ (u j x) (M₂ (f j) x) t) = _
    rw [← h,selectedV7147Fixed]
    exact start j x
  have coh (i j : J) (t : I) (x y : S₂ 2) (e : a i x = a j y) : P i (t,x) = P j (t,y) :=
    by
      obtain ⟨k,g,h,l,w⟩ := seam i j x y e
      exact selectedV7162Time (K := N₂) (q i) (q j)
        ⟨fun b => H i (b,x),(H i).continuous.comp (continuous_id.prodMk continuous_const)⟩
        ⟨fun b => H j (b,y),(H j).continuous.comp (continuous_id.prodMk continuous_const)⟩
        k g h l w t
  let endMap : J → C(S₂ 2,X₀) := fun j => ⟨fun x => P j (1,x),
    (P j).continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨G,h,_⟩ := selectedV7146Glue a cov endMap (fun i j => coh i j 1)
  refine ⟨G,selectedV7146Relative a cov _ _ _ P ?_ ?_ ?_ coh,?_⟩
  · exact fun j x => (congrArg (R₇ N₂ (q j)) (L₇ (u j x) (M₂ (f j) x)).source).trans (start j x)
  · exact fun j x => (h j x).symm
  · exact fun j t x b => fixed j t x (rim j x b)
  intro j x
  exact (h j x).trans ((congrArg (R₇ N₂ (q j)) (L₇ (u j x) (M₂ (f j) x)).target).trans
    (selectedV7143Unit N₂ (f j) (q j) x).symm)


local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7162Compare {x : K _⦋0⦌} {C D : Type}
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
    (ok : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → A → Prop)
    (finish : ∀ f, (∀ i, ok f i) →
      ∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv f.map)
    (repair : ∀ f i, ¬ ok f i → ∃ g, val g = val f ∧ ok g i ∧ ∀ j, ok f j → ok g j) :
    Function.Bijective cmp := by
  let bad := fun f => Finset.univ.filter (fun i => ¬ ok f i)
  apply selectedV7161Compare cl onto eq val cmp nat lift sur bad
  intro f
  by_cases h : ∀ i, ok f i
  · exact Or.inl (finish f h)
  obtain ⟨i,hi⟩ := not_forall.mp h
  obtain ⟨g,e,t,k⟩ := repair f i hi
  refine Or.inr ⟨g,⟨?_,?_⟩,e⟩
  · intro j hj
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,fun a => (Finset.mem_filter.mp hj).2 (k j a)⟩
  intro sub
  exact (Finset.mem_filter.mp (sub (show i ∈ bad f from
    Finset.mem_filter.mpr ⟨Finset.mem_univ _,hi⟩))).2 t

theorem selectedV7162Probes {A B X Z : SSet.{0}} {J : Type}
    (i : A ⟶ B) (v : J → (X ⟶ B))
    (cover : ∀ k, Function.Surjective (selectedV7156Pieces i v k))
    (f g : B ⟶ Z) (base : i ≫ f = i ≫ g) (obs : ∀ j, v j ≫ f = v j ≫ g) :
    f = g := by
  apply NatTrans.ext
  funext k
  apply ConcreteCategory.hom_ext
  intro b
  obtain ⟨x,rfl⟩ := cover k b
  rcases x with a|⟨j,y⟩
  · exact ConcreteCategory.congr_hom (NatTrans.congr_app base k) a
  exact ConcreteCategory.congr_hom (NatTrans.congr_app (obs j) k) y

theorem selectedV7162Observe {B Z : SSet.{0}} (f g : B ⟶ Z) :
    f = g ↔ ∀ (k : SimplexCategoryᵒᵖ) (x : B.obj k), f.app k x = g.app k x := by
  constructor
  · rintro rfl k x
    rfl
  intro h
  apply NatTrans.ext
  funext k
  apply ConcreteCategory.hom_ext
  exact h k

theorem selectedV7162Separate :
    ∃ F : ℤ → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂),
      (∀ (A : Type) [Finite A] (observe : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A),
        ∃ a, Infinite {i : ℤ // observe (F i) = a}) ∧
      ∀ i j, i ≠ j → ∃ k, ∃ x, (F i).app k x ≠ (F j).app k x := by
  obtain ⟨F,h,k,_⟩ := selectedV7161UniversalFamily
  refine ⟨F,k,?_⟩
  intro i j ne
  by_contra bad
  apply ne
  apply h
  exact (selectedV7162Observe _ _).mpr (fun l x => by
    by_contra e
    exact bad ⟨l,x,e⟩)

#print axioms selectedV7162Realize
#print axioms selectedV7162Cocycle
#print axioms selectedV7162Anchored
#print axioms selectedV7162Action
#print axioms selectedV7162Powers
#print axioms selectedV7162Repair
#print axioms selectedV7162Cycles
#print axioms selectedV7162Kernel
#print axioms selectedV7162Time
#print axioms selectedV7162Approx
#print axioms selectedV7162Compare
#print axioms selectedV7162Probes
#print axioms selectedV7162Observe
#print axioms selectedV7162Separate
end
end KUOS.Architecture.QiC60KanV7162
