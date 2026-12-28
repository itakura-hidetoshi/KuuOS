import KUOS.Architecture.QiC60KanV7_166
import KUOS.Architecture.DependentOriginationEtaV139

/-! Closed coordinate relations, compact covers and effective descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7167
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






theorem selectedV7167Reduce (q : K _⦋m⦌) (x : S₂ m) :
    ∃ (k : ℕ) (p : K.nonDegenerate k) (r : ⦋m⦌ ⟶ ⦋m⦌) (f : ⦋m⦌ ⟶ ⦋k⦌),
      k ≤ m ∧ M₂ r x = x ∧ K.map r.op q = K.map f.op p.val ∧ M₂ f x ∉ R₂ k := by
  obtain ⟨r,e,h⟩ := selectedV7134Support x
  obtain ⟨k,f,hf,p,w⟩ := K.exists_nonDegenerate (K.map r.op q)
  obtain ⟨⟨s,a⟩⟩ := isSplitEpi_of_epi f
  have b : SelectedV7145Seen q x p.val := by
    refine ⟨s ≫ r,?_,fun i => h (s i)⟩
    rw [op_comp,K.map_comp,comp_apply,w,← comp_apply,← K.map_comp,← op_comp,a,op_id,K.map_id]
    rfl
  refine ⟨k,p,r,f,SimplexCategory.len_le_of_epi f,e,w,?_⟩
  apply (selectedV7153Interior p _).mp
  rw [← selectedV7145Pull,← w,selectedV7145Pull,e]
  exact b

theorem selectedV7167Match (q : K _⦋m⦌) (r : K _⦋n⦌) (x : S₂ m) (y : S₂ n) :
    R₇ K q x = R₇ K r y ↔
      ∃ (k : Fin (m+1)) (a : ⦋m⦌ ⟶ ⦋m⦌) (b : ⦋n⦌ ⟶ ⦋n⦌)
        (f : ⦋m⦌ ⟶ ⦋k.val⦌) (g : ⦋n⦌ ⟶ ⦋k.val⦌),
        (∃ p : K _⦋k.val⦌, K.map a.op q = K.map f.op p ∧ K.map b.op r = K.map g.op p) ∧
        M₂ a x = x ∧ M₂ b y = y ∧ M₂ f x = M₂ g y := by
  constructor
  · intro h
    obtain ⟨k,p,a,f,l,u,e,hx⟩ := selectedV7167Reduce (K := K) q x
    obtain ⟨j,t,b,g,_,v,d,hy⟩ := selectedV7167Reduce (K := K) r y
    have z : R₇ K p.val (M₂ f x) = R₇ K t.val (M₂ g y) := by
      rw [← selectedV7143Unit,← selectedV7143Unit,← e,← d,selectedV7143Unit,
        selectedV7143Unit,u,v,h]
    obtain ⟨eq,i,w,mono⟩ := selectedV7153Degree p t _ _ hx hy z
    subst j
    haveI : Mono i := mono
    rw [SimplexCategory.eq_id_of_mono i,op_id,K.map_id] at w
    have ht : t = p := Subtype.ext w
    subst t
    exact ⟨⟨k,Nat.lt_succ_of_le l⟩,a,b,f,g,⟨p.val,e,d⟩,u,v,selectedV7149Injective p hx hy z⟩
  rintro ⟨k,a,b,f,g,⟨p,e,d⟩,u,v,h⟩
  calc
    R₇ K q x = R₇ K (K.map a.op q) x := by rw [selectedV7143Unit,u]
    _ = R₇ K p (M₂ f x) := by rw [e,selectedV7143Unit]
    _ = R₇ K p (M₂ g y) := by rw [h]
    _ = R₇ K r y := by rw [← selectedV7143Unit,← d,selectedV7143Unit,v]

theorem selectedV7167Relation (q : K _⦋m⦌) (r : K _⦋n⦌) :
    IsClosed (setOf fun z : S₂ m × S₂ n => R₇ K q z.1 = R₇ K r z.2) := by
  let C := fun (k : Fin (m+1)) (a : ⦋m⦌ ⟶ ⦋m⦌) (b : ⦋n⦌ ⟶ ⦋n⦌)
    (f : ⦋m⦌ ⟶ ⦋k.val⦌) (g : ⦋n⦌ ⟶ ⦋k.val⦌) =>
      setOf fun z : S₂ m × S₂ n =>
        (∃ p : K _⦋k.val⦌, K.map a.op q = K.map f.op p ∧ K.map b.op r = K.map g.op p) ∧
        M₂ a z.1 = z.1 ∧ M₂ b z.2 = z.2 ∧ M₂ f z.1 = M₂ g z.2
  have eq : (setOf fun z : S₂ m × S₂ n => R₇ K q z.1 = R₇ K r z.2) =
      ⋃ k, ⋃ a, ⋃ b, ⋃ f, ⋃ g, C k a b f g := by
    ext z
    simp only [Set.mem_iUnion,C,Set.mem_setOf_eq]
    exact selectedV7167Match (K := K) q r z.1 z.2
  have fin (i j : ℕ) : Finite (⦋i⦌ ⟶ ⦋j⦌) := by
    apply Finite.of_injective (fun f : ⦋i⦌ ⟶ ⦋j⦌ => (fun a : Fin (i+1) => (f a : Fin (j+1))))
    intro f g h
    apply ConcreteCategory.hom_ext
    exact congrFun h
  rw [eq]
  apply isClosed_iUnion_of_finite
  intro k
  letI := fin m m
  letI := fin n n
  letI := fin m k.val
  letI := fin n k.val
  refine isClosed_iUnion_of_finite (fun a => isClosed_iUnion_of_finite (fun b =>
    isClosed_iUnion_of_finite (fun f => isClosed_iUnion_of_finite (fun g => ?_))))
  by_cases h : ∃ p : K _⦋k.val⦌, K.map a.op q = K.map f.op p ∧ K.map b.op r = K.map g.op p
  · simp only [C,h,true_and]
    exact (isClosed_eq ((_root_.stdSimplex.continuous_map a).comp continuous_fst)
      continuous_fst).inter ((isClosed_eq ((_root_.stdSimplex.continuous_map b).comp continuous_snd)
        continuous_snd).inter (isClosed_eq ((_root_.stdSimplex.continuous_map f).comp continuous_fst)
          ((_root_.stdSimplex.continuous_map g).comp continuous_snd)))
  have z : C k a b f g = ∅ := Set.eq_empty_iff_forall_notMem.mpr fun _ e => h e.1
  rw [z]
  exact isClosed_empty

theorem selectedV7167Image (q : K _⦋m⦌) (T : Set (S₂ m)) (h : IsClosed T) :
    IsClosed ((R₇ K q) '' T) := by
  apply isOpen_compl_iff.mp
  apply selectedV7143Open
  intro n r
  let B := setOf fun z : S₂ n × S₂ m => R₇ K r z.1 = R₇ K q z.2
  have c : IsClosed (B ∩ (Prod.snd ⁻¹' T)) :=
    (selectedV7167Relation (K := K) r q).inter (h.preimage continuous_snd)
  have e : (R₇ K r) ⁻¹' ((R₇ K q) '' T) = Prod.fst '' (B ∩ (Prod.snd ⁻¹' T)) := by
    ext x
    constructor
    · rintro ⟨y,hy,a⟩
      exact ⟨(x,y),⟨a.symm,hy⟩,rfl⟩
    rintro ⟨⟨z,y⟩,⟨a,hy⟩,rfl⟩
    exact ⟨y,hy,Eq.symm a⟩
  rw [Set.preimage_compl,e]
  exact (c.isCompact.image continuous_fst).isClosed.isOpen_compl

theorem selectedV7167Graph {Y : Type} [TopologicalSpace Y]
    (F : C(Y,SSet.toTop.obj K)) (q : K _⦋m⦌) :
    IsClosed (setOf fun z : Y × S₂ m => R₇ K q z.2 = F z.1) := by
  apply isOpen_compl_iff.mp
  apply isOpen_iff_mem_nhds.mpr
  rintro ⟨y,x⟩ h
  have o : IsOpen ((R₇ K q) ⁻¹' ({F y} : Set (SSet.toTop.obj K))ᶜ) := by
    obtain ⟨i,r,u,e⟩ := selectedV7143Present (K := K) (F y)
    have a := selectedV7167Image (K := K) r {u} isClosed_singleton
    rw [Set.image_singleton,e] at a
    exact a.isOpen_compl.preimage (R₇ K q).continuous
  obtain ⟨s,b,d,c⟩ := local_compact_nhds (o.mem_nhds (show x ∈ _ from h))
  have a := selectedV7167Image (K := K) q s c.isClosed
  have n : y ∈ F ⁻¹' ((R₇ K q) '' s)ᶜ := by
    rintro ⟨v,hv,e⟩
    exact d hv e
  have t := (a.isOpen_compl.preimage F.continuous).mem_nhds n
  rw [nhds_prod_eq]
  refine Filter.mem_of_superset (Filter.prod_mem_prod t b) ?_
  rintro ⟨z,w⟩ ⟨hz,hw⟩ e
  exact hz ⟨w,hw,e⟩


theorem selectedV7167Charts (γ : Γ₈) (q : N₂ _⦋m⦌) :
    IsClosed (setOf fun z : T₈ × S₂ m × S₂ m =>
      R₇ N₂ q z.2.1 = e₈ (γ.trans γ) z.1 ∧
      R₇ N₂ q z.2.2 = e₈ ((γ.trans γ).trans γ) z.1) := by
  have a := selectedV7167Graph (K := N₂) (e₈ (γ.trans γ)) q
  have b := selectedV7167Graph (K := N₂) (e₈ ((γ.trans γ).trans γ)) q
  exact (a.preimage (show Continuous (fun z : T₈ × S₂ m × S₂ m => (z.1,z.2.1)) by
    fun_prop)).inter (b.preimage (show Continuous (fun z : T₈ × S₂ m × S₂ m =>
      (z.1,z.2.2)) by fun_prop))

theorem selectedV7167Cover (γ : Γ₈) :
    ∃ (s : Finset (Σ i : ℕ, (N₂) _⦋i⦌)) (B : ↥s → Set T₈),
      (∀ j, IsClosed (B j)) ∧ (∀ x, ∃ j, x ∈ B j) ∧
      ∀ j x, x ∈ B j ↔ ∃ u v : S₂ j.val.1,
        R₇ N₂ j.val.2 u = e₈ (γ.trans γ) x ∧
        R₇ N₂ j.val.2 v = e₈ ((γ.trans γ).trans γ) x := by
  obtain ⟨s,h⟩ := selectedV7166Common γ
  let G := fun j : ↥s => setOf fun z : T₈ × S₂ j.val.1 × S₂ j.val.1 =>
    R₇ N₂ j.val.2 z.2.1 = e₈ (γ.trans γ) z.1 ∧
    R₇ N₂ j.val.2 z.2.2 = e₈ ((γ.trans γ).trans γ) z.1
  refine ⟨s,fun j => Prod.fst '' G j,?_,?_,?_⟩
  · exact fun j => ((selectedV7167Charts γ j.val.2).isCompact.image continuous_fst).isClosed
  · intro x
    obtain ⟨j,u,v,l,r,_⟩ := h x
    exact ⟨j,(x,u,v),⟨l,r⟩,rfl⟩
  intro j x
  constructor
  · rintro ⟨⟨y,u,v⟩,t,rfl⟩
    exact ⟨u,v,t⟩
  rintro ⟨u,v,t⟩
  exact ⟨(x,u,v),t,rfl⟩

theorem selectedV7167Coordinates (γ : Γ₈) (q : N₂ _⦋m⦌) (T : Set (S₂ m))
    (cl : IsClosed T) (inj : Set.InjOn (R₇ N₂ q) T)
    (B : Set T₈)
    (h : ∀ x ∈ B, e₈ (γ.trans γ) x ∈ (R₇ N₂ q) '' T ∧
      e₈ ((γ.trans γ).trans γ) x ∈ (R₇ N₂ q) '' T) :
    ∃ u v : C(↥B,S₂ m), (∀ x, R₇ N₂ q (u x) = e₈ (γ.trans γ) x.val ∧
      R₇ N₂ q (v x) = e₈ ((γ.trans γ).trans γ) x.val) ∧
      ∀ x, x.val ∈ b₉ → u x = v x := by
  have lift (F : C(T₈,X₀)) (a : ∀ x : ↥B, F x.val ∈ (R₇ N₂ q) '' T) :
      ∃ u : C(↥B,S₂ m), ∀ x, u x ∈ T ∧ R₇ N₂ q (u x) = F x.val := by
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
    exact ⟨⟨u,c⟩,fun x => ⟨t x,e x⟩⟩
  obtain ⟨u,l⟩ := lift _ (fun x => (h x.val x.property).1)
  obtain ⟨v,r⟩ := lift _ (fun x => (h x.val x.property).2)
  refine ⟨u,v,fun x => ⟨(l x).2,(r x).2⟩,?_⟩
  intro x hx
  apply inj (l x).1 (r x).1
  rw [(l x).2,(r x).2,selectedV7146Rim _ _ hx,selectedV7146Rim _ _ hx]

theorem selectedV7167Transition {Y : Type} [TopologicalSpace Y]
    (q : K _⦋m⦌) (r : K _⦋n⦌) (u : C(Y,S₂ m)) (v : C(Y,S₂ n))
    (S : Set Y) (e : ∀ x ∈ S, R₇ K q (u x) = R₇ K r (v x)) :
    ∀ x ∈ closure S, R₇ K q (u x) = R₇ K r (v x) := by
  have c := (selectedV7167Relation (K := K) q r).preimage
    (u.continuous.prodMk v.continuous)
  exact fun _ h => closure_minimal (fun x hx => e x hx) c h

theorem selectedV7167Seam (q : K _⦋m⦌) (r : K _⦋n⦌)
    (u v : S₂ m) (w z : S₂ n)
    (h : Dense (setOf fun t : I => R₇ K q (L₇ u v t) = R₇ K r (L₇ w z t))) (t : I) :
    R₇ K q (L₇ u v t) = R₇ K r (L₇ w z t) :=
  selectedV7167Transition (K := K) q r ⟨_,(L₇ u v).continuous⟩ ⟨_,(L₇ w z).continuous⟩
    _ (fun _ hx => hx) t (h t)

theorem selectedV7167Limits (γ : Γ₈) (q : N₂ _⦋m⦌)
    (G : Set (T₈ × S₂ m × S₂ m))
    (h : ∀ z ∈ G, R₇ N₂ q z.2.1 = e₈ (γ.trans γ) z.1 ∧
      R₇ N₂ q z.2.2 = e₈ ((γ.trans γ).trans γ) z.1) :
    ∀ z ∈ closure G, R₇ N₂ q z.2.1 = e₈ (γ.trans γ) z.1 ∧
      R₇ N₂ q z.2.2 = e₈ ((γ.trans γ).trans γ) z.1 :=
  fun _ hz => closure_minimal (fun z t => h z t) (selectedV7167Charts γ q) hz


theorem selectedV7167Glue {J : Type} [Finite J] (d : J → ℕ)
    (q : ∀ j, (N₂) _⦋d j⦌) (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j)))
    (cov : ∀ x, ∃ j u v, (x,u,v) ∈ G j)
    (agree : ∀ i j x u v w z, (x,u,v) ∈ closure (G i) → (x,w,z) ∈ closure (G j) →
      Dense (setOf fun t : I => R₇ N₂ (q i) (L₇ u v t) = R₇ N₂ (q j) (L₇ w z t))) :
    ∃! H : C(I × T₈,X₀), ∀ j x u v, (x,u,v) ∈ closure (G j) →
      ∀ t, H (t,x) = R₇ N₂ (q j) (L₇ u v t) := by
  choose j u v h using fun x => cov x
  let H := fun p : I × T₈ => R₇ N₂ (q (j p.2)) (L₇ (u p.2) (v p.2) p.1)
  have eq (i) (x) (w z) (a : (x,w,z) ∈ closure (G i)) (t : I) :
      H (t,x) = R₇ N₂ (q i) (L₇ w z t) :=
    selectedV7167Seam (K := N₂) _ _ _ _ _ _ (agree _ _ _ _ _ _ _ (subset_closure (h x)) a) t
  let P := fun i (p : I × T₈ × S₂ (d i) × S₂ (d i)) => (p.1,p.2.1)
  let A := fun i (p : I × T₈ × S₂ (d i) × S₂ (d i)) => L₇ p.2.2.1 p.2.2.2 p.1
  have ca (i) : Continuous (A i) := by
    apply Continuous.subtype_mk
    change Continuous (fun p : I × T₈ × S₂ (d i) × S₂ (d i) =>
      (1-p.1.val) • p.2.2.1.val + p.1.val • p.2.2.2.val)
    fun_prop
  have cont : Continuous H := by
    rw [continuous_iff_isClosed]
    intro T ht
    let B := fun i => (Prod.snd ⁻¹' closure (G i)) ∩ (A i ⁻¹' ((R₇ N₂ (q i)) ⁻¹' T))
    have cl (i) : IsClosed (B i) := (isClosed_closure.preimage continuous_snd).inter
      ((ht.preimage (R₇ N₂ (q i)).continuous).preimage (ca i))
    have E : H ⁻¹' T = ⋃ i, P i '' B i := by
      ext p
      obtain ⟨t,x⟩ := p
      constructor
      · intro a
        exact Set.mem_iUnion.mpr ⟨j x,(t,x,u x,v x),⟨subset_closure (h x),a⟩,rfl⟩
      intro a
      obtain ⟨i,l⟩ := Set.mem_iUnion.mp a
      obtain ⟨⟨r,y,b,c⟩,⟨e,k⟩,g⟩ := l
      change (r,y) = (t,x) at g
      change H (t,x) ∈ T
      rw [← g,eq i y b c e]
      exact k
    rw [E]
    exact isClosed_iUnion_of_finite fun i => ((cl i).isCompact.image
      (show Continuous (P i) by unfold P; fun_prop)).isClosed
  refine ⟨⟨H,cont⟩,eq,?_⟩
  intro F a
  apply ContinuousMap.ext
  rintro ⟨t,x⟩
  exact a _ _ _ _ (subset_closure (h x)) t

theorem selectedV7167Lifts (γ : Γ₈) (h : SelectedV7139Closed γ) :
    SelectedV7139Closed (γ.trans γ) ∧ SelectedV7139Closed ((γ.trans γ).trans γ) := by
  have z := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr h
  constructor
  · apply (selectedV7139Kernel _ _ (selectedV7159Read (γ.trans γ))).mp
    rw [selectedV7159Add,map_add,z,zero_add]
  apply (selectedV7139Kernel _ _ (selectedV7159Read ((γ.trans γ).trans γ))).mp
  rw [selectedV7159Add,selectedV7159Add,map_add,map_add,z,zero_add,zero_add]

theorem selectedV7167Exact {J : Type} [Finite J] (d : J → ℕ)
    (q : ∀ j, (N₂) _⦋d j⦌) (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j)))
    (cov : ∀ x, ∃ j u v, (x,u,v) ∈ G j) :
    (∃ H : C(I × T₈,X₀), ∀ j x u v, (x,u,v) ∈ G j →
      ∀ t, H (t,x) = R₇ N₂ (q j) (L₇ u v t)) ↔
    ∀ i j x u v w z, (x,u,v) ∈ closure (G i) → (x,w,z) ∈ closure (G j) →
      Dense (setOf fun t : I => R₇ N₂ (q i) (L₇ u v t) = R₇ N₂ (q j) (L₇ w z t)) := by
  constructor
  · rintro ⟨H,e⟩
    have a (j) (t : I) (x u v) (b : (x,u,v) ∈ closure (G j)) :
        R₇ N₂ (q j) (L₇ u v t) = H (t,x) := by
      let F : C(T₈,X₀) := ⟨fun y => H (t,y),H.continuous.comp
        (continuous_const.prodMk continuous_id)⟩
      let P := fun y : T₈ × S₂ (d j) × S₂ (d j) => L₇ y.2.1 y.2.2 t
      have c : Continuous P := by
        apply Continuous.subtype_mk
        change Continuous (fun y : T₈ × S₂ (d j) × S₂ (d j) =>
          (1-t.val) • y.2.1.val + t.val • y.2.2.val)
        fun_prop
      have cl := (selectedV7167Graph (K := N₂) F (q j)).preimage (continuous_fst.prodMk c)
      exact closure_minimal (fun y hy => (e j y.1 y.2.1 y.2.2 hy t).symm) cl b
    intro i j x u v w z l r t
    apply subset_closure
    exact (a i t x u v l).trans (a j t x w z r).symm
  intro h
  obtain ⟨H,e,_⟩ := selectedV7167Glue d q G cov h
  exact ⟨H,fun j x u v l => e j x u v (subset_closure l)⟩

theorem selectedV7167Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
        (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))),
        (∀ x, ∃ j u v, (x,u,v) ∈ G j) ∧
        (∀ j x u v, (x,u,v) ∈ G j → R₇ N₂ (q j) u = e₈ (γ.trans γ) x ∧
          R₇ N₂ (q j) v = e₈ ((γ.trans γ).trans γ) x ∧ (x ∈ b₉ → u = v)) ∧
        ∀ i j x u v w z, (x,u,v) ∈ closure (G i) → (x,w,z) ∈ closure (G j) →
          Dense (setOf fun t : I => R₇ N₂ (q i) (L₇ u v t) = R₇ N₂ (q j) (L₇ w z t))) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7161Kernel
  intro γ k δ pick
  obtain ⟨n,d,q,G,cov,b,h⟩ := data γ k
  obtain ⟨H,e,_⟩ := selectedV7167Glue d q G cov h
  have a : (e₈ (γ.trans γ)).HomotopicRel (e₈ ((γ.trans γ).trans γ)) b₉ := by
    refine ⟨{ toFun := H
              continuous_toFun := H.continuous
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro x
      obtain ⟨j,u,v,l⟩ := cov x
      rw [e j x u v (subset_closure l),(L₇ u v).source]
      exact (b j x u v l).1
    · intro x
      obtain ⟨j,u,v,l⟩ := cov x
      rw [e j x u v (subset_closure l),(L₇ u v).target]
      exact (b j x u v l).2.1
    intro t x hx
    obtain ⟨j,u,v,l⟩ := cov x
    change H (t,x) = e₈ (γ.trans γ) x
    rw [e j x u v (subset_closure l),← (b j x u v l).2.2 hx,selectedV7147Fixed]
    exact (b j x u v l).1
  have z := (selectedV7163Descent γ (fun _ => 0)).mp
    ((selectedV7165Descent γ k _).mpr a)
  rcases pick with rfl|rfl
  · exact ⟨_,z.1⟩
  exact ⟨_,z.2⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app



theorem selectedV7167Pool {A B : Type} [Nonempty A] [TopologicalSpace A] [CompactSpace A]
    (ok : A → B → Prop) (cl : ∀ b, IsClosed (setOf fun a => ok a b))
    (one : ∀ b, ∃ a, ok a b)
    (merge : ∀ a b, ∃ c, ∀ i, ok a i ∨ ok b i → ok c i) :
    ∃ a, ∀ i, ok a i := by
  have repair (s : Finset B) : ∃ a, ∀ i ∈ s, ok a i := by
    induction s using Finset.induction_on with
    | empty => exact ⟨Classical.arbitrary A,by simp⟩
    | @insert i s _ ih =>
      obtain ⟨a,h⟩ := one i
      obtain ⟨b,k⟩ := ih
      obtain ⟨c,l⟩ := merge a b
      refine ⟨c,?_⟩
      intro j e
      rcases Finset.mem_insert.mp e with rfl|t
      · exact l _ (.inl h)
      exact l _ (.inr (k _ t))
  by_contra h
  let U := fun i => (setOf fun a => ok a i)ᶜ
  have cover : (Set.univ : Set A) ⊆ ⋃ i, U i := by
    intro a _
    obtain ⟨i,t⟩ := not_forall.mp (fun p => h ⟨a,p⟩)
    exact Set.mem_iUnion.mpr ⟨i,t⟩
  obtain ⟨s,t⟩ := isCompact_univ.elim_finite_subcover U (fun i => (cl i).isOpen_compl) cover
  obtain ⟨a,l⟩ := repair s
  obtain ⟨i,k⟩ := Set.mem_iUnion.mp (t (Set.mem_univ a))
  obtain ⟨hi,w⟩ := Set.mem_iUnion.mp k
  exact w (l i hi)

theorem selectedV7167Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (q : D → K _⦋n⦌)
    {A : Type} [Nonempty A] [TopologicalSpace A] [CompactSpace A]
    (r : D → A → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (value : ∀ y a, val (r y a) = y)
    (cont : ∀ y t, Continuous (fun a => selectedV7128Eval (r y a).map t))
    (one : ∀ y t, ∃ a, selectedV7128Eval (r y a).map t = R₇ K (q y) t)
    (merge : ∀ y a b, ∃ c, ∀ t,
      selectedV7128Eval (r y a).map t = R₇ K (q y) t ∨
      selectedV7128Eval (r y b).map t = R₇ K (q y) t →
      selectedV7128Eval (r y c).map t = R₇ K (q y) t) :
    Function.Bijective cmp := by
  refine ⟨selectedV7158Inject cl onto eq cmp lift,selectedV7151Surject cl val cmp nat ?_⟩
  intro y
  let ok := fun a t => selectedV7128Eval (r y a).map t = R₇ K (q y) t
  have closed (t) : IsClosed (setOf fun a => ok a t) := by
    have h := selectedV7167Image (K := K) (q y) {t} isClosed_singleton
    rw [Set.image_singleton] at h
    exact h.preimage (cont y t)
  obtain ⟨a,e⟩ := selectedV7167Pool ok closed (one y) (merge y)
  refine ⟨r y a,value y a,q y,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (fun t => (e t).symm)

theorem selectedV7167Family {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B) (f : ∀ j, A j ⟶ Z)
    (cover : ∀ n (b : B.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    {C : SSet.{0}} (u : Z ⟶ C) (v : B ⟶ C)
    (overMap : ∀ j, f j ≫ u = p j ≫ v)
    (agree : ∀ k i j (x : (A i).obj k) (y : (A j).obj k),
      (p i).app k x = (p j).app k y → (f i).app k x = (f j).app k y) :
    ∃! g : B ⟶ Z, (∀ j, p j ≫ g = f j) ∧ g ≫ u = v := by
  obtain ⟨g,e,t⟩ := selectedV7166Family A p f cover agree
  refine ⟨g,⟨e,?_⟩,fun h l => t h l.1⟩
  obtain ⟨_,_,uniq⟩ := selectedV7166Family A p (fun j => p j ≫ v) cover
    (fun k _ _ _ _ h => congrArg (v.app k) h)
  exact (uniq (g ≫ u) (fun j => by rw [← Category.assoc,e,overMap])).trans
    (uniq v (fun _ => rfl)).symm

#print axioms selectedV7167Reduce
#print axioms selectedV7167Match
#print axioms selectedV7167Relation
#print axioms selectedV7167Image
#print axioms selectedV7167Graph
#print axioms selectedV7167Charts
#print axioms selectedV7167Cover
#print axioms selectedV7167Coordinates
#print axioms selectedV7167Transition
#print axioms selectedV7167Seam
#print axioms selectedV7167Limits
#print axioms selectedV7167Glue
#print axioms selectedV7167Lifts
#print axioms selectedV7167Exact
#print axioms selectedV7167Kernel
#print axioms selectedV7167Pool
#print axioms selectedV7167Compare
#print axioms selectedV7167Family
end
end KUOS.Architecture.QiC60KanV7167
