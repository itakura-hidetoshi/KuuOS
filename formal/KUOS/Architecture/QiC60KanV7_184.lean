import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_183
import KUOS.Architecture.DependentOriginationEtaV139

/-! One-sided seams, incidence transport and a constant-loop counterexample.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7184
open KUOS.Architecture.QiC60KanV7183
open KUOS.Architecture.QiC60KanV7182
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7180
open KUOS.Architecture.QiC60KanV7179
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7175
open KUOS.Architecture.QiC60KanV7174
open KUOS.Architecture.QiC60KanV7173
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
open scoped Classical Filter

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



variable {δ ε : Γ₈} (P : Plan178 δ ε)
local notation "Triple" => (fun j => S₂ (P.dim j) × S₂ (P.dim j) × S₂ (P.dim j))
local notation "times" => ({α₈,β₈} : Set I)

theorem selectedV7184Atlas (δ ε : Γ₈) :
    ∃ P : Plan178 δ ε, Dense (bulk182 P) ∧ P.pivot = P.left ∧
      ∀ x ∈ {y | ∀ᶠ z in 𝓝 y, P.idx z = P.idx y}, stable179 P x := by
  obtain ⟨n,A,c⟩ := selectedV7182Patches δ ε
  obtain ⟨J,e,d⟩ := selectedV7182Selector (fun j => (A j).S) (fun j => (A j).parts) c
  let P : Plan178 δ ε := ⟨n,fun j => (A j).dim,fun j => (A j).cell,J,
    fun j => (A j).u,fun j => (A j).v,fun j => (A j).u,by
      intro j x h
      subst j
      exact (A _).ends x (e x),by
      intro j x h b
      subst j
      exact ⟨rfl,((A _).rim x (e x) b).symm⟩⟩
  suffices h : {y | ∀ᶠ z in 𝓝 y, J z = J y} ⊆ {y | stable179 P y} from
    ⟨P,d.mono (interior_mono h),rfl,fun _ e => h e⟩
  intro x k
  change ∀ᶠ y in 𝓝 x, J y = J x at k
  have m : (A (J x)).S ∈ 𝓝 x :=
    Filter.mem_of_superset k (fun y h => (show J y = J x from h) ▸ e y)
  obtain ⟨a,b⟩ := (A (J x)).reg x m
  have l : ContinuousAt (data181 P (J x)) x := by
    unfold ContinuousAt at a b ⊢
    exact a.prodMk_nhds (b.prodMk_nhds a)
  apply (selectedV7181Stable P x).mpr
  intro i t _
  have h : ContinuousAt (fun y => R₇ N₂ (P.cell (J x))
      (value181 P (J x) i t (data181 P (J x) y))) x :=
    (R₇ N₂ (P.cell (J x))).continuous.continuousAt.comp
      ((selectedV7181Value P (J x) i t).continuousAt.comp l)
  apply h.congr
  apply k.mono
  intro y r
  change _ = R₇ N₂ (P.cell (J y)) (value181 P (J y) i t (data181 P (J y) y))
  rw [r]


variable (D : Set T₈) (x : T₈)

theorem selectedV7184Left (h : P.pivot = P.left) (u : fibre182 P D x) (t : I) :
    read182 P D x u true t = e₈ δ x := by
  obtain ⟨i,v,l⟩ := u
  have m : v.2.2 = v.1 := by
    have c := isClosed_eq
      (show Continuous (fun z : T₈ × Triple i => z.2.2.2) by fun_prop)
      (show Continuous (fun z : T₈ × Triple i => z.2.1) by fun_prop)
    refine closure_minimal ?_ c l
    rintro ⟨y,w⟩ ⟨_,_,a⟩
    change w = data181 P i y at a
    subst w
    change P.pivot i y = P.left i y
    rw [h]
  change R₇ N₂ (P.cell i) (L₇ v.1 v.2.2 t) = _
  rw [m,selectedV7147Fixed]
  exact (selectedV7181Ends P D i x v l).1

theorem selectedV7184Right (h : P.pivot = P.left) (a : fixed183 P x) :
    ∃ f g : Bool → I → X₀, (∃ t ∈ times, f false t ≠ g false t) ∧
      ∀ S : Set T₈, Dense S → b₉ ⊆ S → f ∈ spectrum183 P S x ∧ g ∈ spectrum183 P S x := by
  obtain ⟨f,g,⟨b,t,m,e⟩,r⟩ := a
  refine ⟨f,g,⟨t,m,?_⟩,r⟩
  cases b
  · exact e
  obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := r Set.univ dense_univ (Set.subset_univ _)
  exact False.elim (e ((selectedV7184Left P _ x h u t).trans
    (selectedV7184Left P _ x h v t).symm))

theorem selectedV7184Seam {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    ∃ A : Plan178 (normalized173 v) (normalized173 w), Dense (bulk182 A) ∧
      A.pivot = A.left ∧ ∃ z ∉ bulk182 A,
        z ∈ frontier {y | A.idx y = A.idx z} ∧ fixed183 A z := by
  obtain ⟨A,d,h,k⟩ := selectedV7184Atlas (normalized173 v) (normalized173 w)
  obtain ⟨z,n,f⟩ := selectedV7182Localize e l r A d
  obtain ⟨a,b,_⟩ := selectedV7182Trace A d
  have m := f _ a b
  refine ⟨A,d,h,z,n,⟨subset_closure (show z ∈ {y | A.idx y = A.idx z} from rfl),?_⟩,
    (selectedV7183Fixed A z d).mpr m⟩
  intro q
  exact m (selectedV7181Necessary A _ (Q := A) (fun _ _ _ _ _ => rfl)
    (k z (mem_interior_iff_mem_nhds.mp q)))


theorem selectedV7184Rigid (h : P.pivot = P.left) (u v : fibre182 P D x) :
    Equiv.swap u v ∈ group182 P D x ↔
      ∀ t ∈ times, read182 P D x u false t = read182 P D x v false t := by
  rw [selectedV7183Generator]
  refine ⟨fun l t _ => congrFun (congrFun l false) t,?_⟩
  intro l
  funext b
  cases b
  · funext t
    have a := l α₈ (by simp)
    have c := l β₈ (by simp)
    unfold read182 value181 at a c ⊢
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨a,c⟩ t
  funext t
  exact (selectedV7184Left P D x h u t).trans (selectedV7184Left P D x h v t).symm

def common184 (u v : fibre182 P D x) : Prop :=
  ∃ (m : ℕ) (q : (N₂).nonDegenerate m) (a b : S₂ m),
    ∀ t, read182 P D x u false t = R₇ N₂ q.val (L₇ a b t) ∧
      read182 P D x v false t = R₇ N₂ q.val (L₇ a b t)

theorem selectedV7184Common (h : P.pivot = P.left) (u v : fibre182 P D x) :
    common184 P D x u v ↔ Equiv.swap u v ∈ group182 P D x := by
  constructor
  · rintro ⟨m,q,a,b,f⟩
    exact (selectedV7184Rigid P D x h u v).mpr fun t _ => (f t).1.trans (f t).2.symm
  intro g
  have l := (selectedV7183Generator P D x u v).mp g
  obtain ⟨m,q,a,b,f,_⟩ := selectedV7168Carrier (K := N₂) (P.cell u.1) u.2.val.2.1 u.2.val.2.2
  refine ⟨m,q,a,b,fun t => ⟨f t,?_⟩⟩
  rw [← l]
  exact f t

theorem selectedV7184Chain (h : P.pivot = P.left) (u v : fibre182 P D x) :
    Relation.ReflTransGen (common184 P D x) u v ↔ common184 P D x u v := by
  refine ⟨fun l => ?_,Relation.ReflTransGen.single⟩
  induction l with
  | refl =>
    apply (selectedV7184Common P D x h _ _).mpr
    exact (selectedV7183Generator P D x _ _).mpr rfl
  | tail _ a ih =>
    rw [selectedV7184Common P D x h,selectedV7183Generator] at a ih ⊢
    exact ih.trans a

theorem selectedV7184Obstruction (h : P.pivot = P.left) (a : fixed183 P x)
    (d : Dense D) (k : b₉ ⊆ D) :
    ∃ u v : fibre182 P D x, ¬ Relation.ReflTransGen (common184 P D x) u v := by
  obtain ⟨f,g,⟨t,_,e⟩,r⟩ := selectedV7184Right P x h a
  obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := r D d k
  refine ⟨u,v,fun l => ?_⟩
  obtain ⟨_,_,_,_,w⟩ := (selectedV7184Chain P D x h u v).mp l
  exact e ((w t).1.trans (w t).2.symm)

theorem selectedV7184Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
        track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
        A.pivot = A.left ∧
        (∀ y, (∀ᶠ z in 𝓝 y, A.idx z = A.idx y) → stable179 A y) ∧
        ∀ z ∈ frontier {y | A.idx y = A.idx z}, ∃ S : Set T₈, Dense S ∧ b₉ ⊆ S ∧
          ∀ u v : fibre182 A S z, Relation.ReflTransGen (common184 A S z) u v) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7183Kernel
  intro γ c
  obtain ⟨v,w,A,l,r,d,p,j,f⟩ := h γ c
  refine ⟨v,w,A,l,r,d,fun z _ a => ?_⟩
  have b : z ∈ frontier {y | A.idx y = A.idx z} := by
    refine ⟨subset_closure (show z ∈ {y | A.idx y = A.idx z} from rfl),fun q => ?_⟩
    exact (selectedV7183Fixed A z d).mp a
      (selectedV7181Necessary A _ (Q := A) (fun _ _ _ _ _ => rfl)
        (j z (mem_interior_iff_mem_nhds.mp q)))
  obtain ⟨S,m,n,t⟩ := f z b
  obtain ⟨u,v',e⟩ := selectedV7184Obstruction A S z p a m n
  exact e (t u v')


theorem selectedV7184Constant (c : ∀ i y z, data181 P i y = data181 P i z)
    (a : ∀ᶠ y in 𝓝 x, P.idx y = P.idx x) : stable179 P x := by
  apply (selectedV7181Stable P x).mpr
  intro b t _
  have h : ContinuousAt (fun _ : T₈ => obs181 P b t x) x := continuousAt_const
  apply h.congr
  apply a.mono
  intro y e
  unfold obs181
  rw [e,c (P.idx x) y x]

theorem selectedV7184Rim :
    ∃ z ∈ b₉, z ∈ closure b₉ᶜ := by
  obtain ⟨_,_,_,y,e,_⟩ := selectedV7179Spike
  have cl : IsClosed b₉ :=
    ((isClosed_eq continuous_fst continuous_const).union
      (isClosed_eq continuous_fst continuous_const)).union
      ((isClosed_eq continuous_snd continuous_const).union
      (isClosed_eq continuous_snd continuous_const))
  obtain ⟨z,_,a,b⟩ := isPreconnected_closed_iff.mp
    (isPreconnected_univ : _root_.IsPreconnected (Set.univ : Set T₈))
    b₉ (closure b₉ᶜ) cl isClosed_closure
    (fun i _ => (em (i ∈ b₉)).imp id (fun h => subset_closure h))
    ⟨(0,0),Set.mem_univ _,Or.inl (Or.inl rfl)⟩ ⟨y,Set.mem_univ _,subset_closure e⟩
  exact ⟨z,a,b⟩

theorem selectedV7184Counterexample :
    ∃ P Q : Plan178 (Path.refl z₀) (Path.refl z₀),
      P.pivot = P.left ∧ Q.pivot = Q.left ∧ Dense (bulk182 P) ∧ good178 Q ∧
      ∃ z ∈ b₉, z ∈ frontier {y | P.idx y = P.idx z} ∧ fixed183 P z := by
  obtain ⟨q,l,r,edge⟩ := selectedV7168Edge
  let u : S₂ 1 := V₅ 0
  let v : S₂ 1 := V₅ 1
  let J : T₈ → Fin 2 := fun y => if y ∈ b₉ then 0 else 1
  let F : Fin 2 → S₂ 1 := fun i => if i = 0 then u else v
  let P : Plan178 (Path.refl z₀) (Path.refl z₀) :=
    ⟨2,fun _ => 1,fun _ => q,J,fun i _ => F i,fun _ _ => u,fun i _ => F i,by
      intro j y _
      refine ⟨?_,l⟩
      change R₇ N₂ q (F j) = o₀
      unfold F
      split
      · exact l
      exact r,by
      intro j y h a
      subst j
      exact ⟨rfl,by simp [J,F,a]⟩⟩
  let Q : Plan178 (Path.refl z₀) (Path.refl z₀) :=
    ⟨1,fun _ => 1,fun _ => q,fun _ => 0,fun _ _ => u,fun _ _ => u,fun _ _ => u,
     fun _ _ _ => ⟨l,l⟩,fun _ _ _ _ => ⟨rfl,rfl⟩⟩
  have cl : IsClosed b₉ :=
    ((isClosed_eq continuous_fst continuous_const).union
      (isClosed_eq continuous_fst continuous_const)).union
      ((isClosed_eq continuous_snd continuous_const).union
      (isClosed_eq continuous_snd continuous_const))
  have reg (W : Set T₈) (w : IsOpen W) (a : W ⊆ b₉ ∨ W ⊆ b₉ᶜ) :
      W ⊆ bulk182 P := by
    apply interior_maximal _ w
    intro y b
    apply selectedV7184Constant P y (fun _ _ _ => rfl)
    apply Filter.eventually_of_mem (w.mem_nhds b)
    intro z m
    change J z = J y
    unfold J
    rcases a with k|k
    · rw [if_pos (k m),if_pos (k b)]
    rw [if_neg (k m),if_neg (k b)]
  have d : Dense (bulk182 P) := by
    intro y
    apply mem_closure_iff.mpr
    intro W w a
    obtain ⟨V,o,⟨z,b⟩,h,k⟩ := selectedV7182Closed cl W w ⟨y,a⟩
    exact ⟨z,h b,reg V o k b⟩
  have g : good178 Q := (selectedV7179Local Q).mpr fun y =>
    selectedV7184Constant Q y (fun _ _ _ => rfl) (Filter.Eventually.of_forall fun _ => rfl)
  obtain ⟨z,a,b⟩ := selectedV7184Rim
  refine ⟨P,Q,rfl,rfl,d,g,z,a,?_,(selectedV7183Fixed P z d).mpr ?_⟩
  · refine ⟨subset_closure (show z ∈ {y | P.idx y = P.idx z} from rfl),fun h => ?_⟩
    obtain ⟨y,e,n⟩ := mem_closure_iff_nhds.mp b _ (mem_interior_iff_mem_nhds.mp h)
    change J y = J z at e
    change y ∉ b₉ at n
    simp [J,a,n] at e
  intro bad
  have first : (z,data181 P 0 z) ∈ closure (raw181 P (trace182 P) 0) :=
    subset_closure ⟨Or.inr a,show J z = 0 by simp [J,a],rfl⟩
  have second : (z,data181 P 1 z) ∈ closure (raw181 P (trace182 P) 1) := by
    have m : (fun y : T₈ => (y,data181 P 1 z)) '' b₉ᶜ ⊆ raw181 P (trace182 P) 1 := by
      rintro _ ⟨y,n,rfl⟩
      change y ∉ b₉ at n
      exact ⟨Or.inl (reg _ cl.isOpen_compl (Or.inr (Set.Subset.refl _)) n),
        show J y = 1 by simp [J,n],rfl⟩
    exact closure_mono m (image_closure_subset_closure_image
      (continuous_id.prodMk continuous_const) ⟨z,b,rfl⟩)
  have f := bad 1 0 _ _ second first false α₈ (by simp)
  change R₇ N₂ q (L₇ u (F 1) α₈) = R₇ N₂ q (L₇ u (F 0) α₈) at f
  rw [show F 1 = v by simp [F],show F 0 = u by simp [F],selectedV7147Fixed] at f
  exact edge _ (by change (0:ℝ) < 1/3; norm_num) (by change (1:ℝ)/3 < 1; norm_num)
    (f.trans l)

#print axioms selectedV7184Atlas
#print axioms selectedV7184Left
#print axioms selectedV7184Right
#print axioms selectedV7184Seam
#print axioms selectedV7184Rigid
#print axioms selectedV7184Common
#print axioms selectedV7184Chain
#print axioms selectedV7184Obstruction
#print axioms selectedV7184Kernel
#print axioms selectedV7184Constant
#print axioms selectedV7184Rim
#print axioms selectedV7184Counterexample
end
end KUOS.Architecture.QiC60KanV7184
