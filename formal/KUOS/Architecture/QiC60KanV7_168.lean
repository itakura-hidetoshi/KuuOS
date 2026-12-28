import KUOS.Architecture.QiC60KanV7_167
import KUOS.Architecture.DependentOriginationEtaV139

/-! Two interior evaluations detect affine seams in any simplicial realization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7168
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

theorem selectedV7168Support (x y : S₂ m) (i : Fin (m+1)) :
    (L₇ x y α₈).val i ≠ 0 ↔ (L₇ x y β₈).val i ≠ 0 := by
  change (1-1/3) * x.val i + 1/3 * y.val i ≠ 0 ↔
    (1-2/3) * x.val i + 2/3 * y.val i ≠ 0
  constructor <;> intro h e <;> apply h <;> linarith [x.property.1 i,y.property.1 i]

theorem selectedV7168Two (x y u v : S₂ m)
    (h : L₇ x y α₈ = L₇ u v α₈) (k : L₇ x y β₈ = L₇ u v β₈) :
    x = u ∧ y = v := by
  have a (i : Fin (m+1)) : x.val i = u.val i ∧ y.val i = v.val i := by
    have e := congrArg (fun z : S₂ m => z.val i) h
    have f := congrArg (fun z : S₂ m => z.val i) k
    change (1-1/3)*x.val i + 1/3*y.val i = (1-1/3)*u.val i + 1/3*v.val i at e
    change (1-2/3)*x.val i + 2/3*y.val i = (1-2/3)*u.val i + 2/3*v.val i at f
    constructor <;> linarith
  exact ⟨Subtype.ext (funext fun i => (a i).1),Subtype.ext (funext fun i => (a i).2)⟩

theorem selectedV7168Carrier (q : K _⦋m⦌) (x y : S₂ m) :
    ∃ (k : ℕ) (p : K.nonDegenerate k) (u v : S₂ k),
      (∀ t, R₇ K q (L₇ x y t) = R₇ K p.val (L₇ u v t)) ∧
      L₇ u v α₈ ∉ R₂ k ∧ L₇ u v β₈ ∉ R₂ k := by
  let z := L₇ x y α₈
  let S := Finset.univ.filter (fun i => z.val i ≠ 0)
  obtain ⟨a,_,ha⟩ := selectedV7134Support z
  have ne : S.Nonempty := ⟨a 0,Finset.mem_filter.mpr ⟨Finset.mem_univ _,ha 0⟩⟩
  obtain ⟨r,hr,fix⟩ := selectedV7134Retract S ne
  have e : M₂ r z = z := selectedV7134Fix r z fun i h =>
    fix i (Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩)
  have d : M₂ r (L₇ x y β₈) = L₇ x y β₈ := selectedV7134Fix r _ fun i h =>
    fix i (Finset.mem_filter.mpr ⟨Finset.mem_univ _,(selectedV7168Support x y i).mpr h⟩)
  unfold z at e
  rw [selectedV7147Affine] at e d
  obtain ⟨ex,ey⟩ := selectedV7168Two _ _ _ _ e d
  obtain ⟨k,f,hf,p,w⟩ := K.exists_nonDegenerate (K.map r.op q)
  obtain ⟨⟨s,b⟩⟩ := isSplitEpi_of_epi f
  have seen : SelectedV7145Seen q z p.val := by
    refine ⟨s ≫ r,?_,fun i => (Finset.mem_filter.mp (hr (s i))).2⟩
    rw [op_comp,K.map_comp,comp_apply,w,← comp_apply,← K.map_comp,← op_comp,b,op_id,K.map_id]
    rfl
  have fixed (t : I) : M₂ r (L₇ x y t) = L₇ x y t := by
    rw [selectedV7147Affine,ex,ey]
  have interior : L₇ (M₂ f x) (M₂ f y) α₈ ∉ R₂ k := by
    apply (selectedV7153Interior p _).mp
    rw [← selectedV7147Affine,← selectedV7145Pull,← w,selectedV7145Pull,fixed]
    exact seen
  refine ⟨k,p,M₂ f x,M₂ f y,?_,interior,?_⟩
  · intro t
    rw [← selectedV7147Affine,← selectedV7143Unit,← w,selectedV7143Unit,fixed]
  rintro ⟨i,h⟩
  exact (selectedV7168Support (M₂ f x) (M₂ f y) i).mp (fun l => interior ⟨i,l⟩) h

theorem selectedV7168Seam (q : K _⦋m⦌) (r : K _⦋n⦌) (x y : S₂ m) (u v : S₂ n) :
    (∀ t, R₇ K q (L₇ x y t) = R₇ K r (L₇ u v t)) ↔
    R₇ K q (L₇ x y α₈) = R₇ K r (L₇ u v α₈) ∧
    R₇ K q (L₇ x y β₈) = R₇ K r (L₇ u v β₈) := by
  refine ⟨fun h => ⟨h _,h _⟩,?_⟩
  rintro ⟨a,b⟩
  obtain ⟨k,p,c,d,e,h,l⟩ := selectedV7168Carrier (K := K) q x y
  obtain ⟨j,s,f,g,w,i,o⟩ := selectedV7168Carrier (K := K) r u v
  rw [e,w] at a b
  obtain ⟨eq,t,z,mono⟩ := selectedV7153Degree p s _ _ h i a
  subst j
  haveI : Mono t := mono
  rw [SimplexCategory.eq_id_of_mono t,op_id,K.map_id] at z
  have hs : s = p := Subtype.ext z
  subst s
  obtain ⟨rfl,rfl⟩ := selectedV7168Two c d f g
    (selectedV7149Injective p h i a) (selectedV7149Injective p l o b)
  exact fun t => (e t).trans (w t).symm


theorem selectedV7168Piece (F : C(T₈,X₀)) (x : T₈) :
    ∃ (n : ℕ) (p : (N₂).nonDegenerate n) (T : Set (S₂ n)) (B : Set T₈),
      IsClosed T ∧ Set.InjOn (R₇ N₂ p.val) T ∧ IsClosed B ∧ x ∈ B ∧
      (∃! u : C(↥B,S₂ n), ∀ y, u y ∈ T ∧ R₇ N₂ p.val (u y) = F y.val) := by
  obtain ⟨m,q,z,h⟩ := selectedV7143Present (K := N₂) (F x)
  obtain ⟨n,p,r,f,_,e,w,i⟩ := selectedV7167Reduce (K := N₂) q z
  obtain ⟨T,c,t,b⟩ := selectedV7149Box _ i
  let B := F ⁻¹' ((R₇ N₂ p.val) '' T)
  refine ⟨n,p,T,B,c.isClosed,fun _ l _ d => selectedV7149Injective p (b _ l) (b _ d),
    (selectedV7167Image (K := N₂) p.val T c.isClosed).preimage F.continuous,
    ⟨M₂ f z,mem_of_mem_nhds t,?_⟩,?_⟩
  · rw [← selectedV7143Unit,← w,selectedV7143Unit,e]
    exact h
  exact selectedV7149Lift p T c.isClosed b
    ⟨fun y : ↥B => F y.val,F.continuous.comp continuous_subtype_val⟩ (fun y => y.property)

theorem selectedV7168Coordinates (γ : Γ₈) (x : T₈) :
    ∃ (B : Set T₈) (n : ℕ) (q : N₂ _⦋n⦌) (u v : C(↥B,S₂ n)),
      IsClosed B ∧ x ∈ B ∧ ∀ y : ↥B,
        R₇ N₂ q (u y) = e₈ (γ.trans γ) y.val ∧
        R₇ N₂ q (v y) = e₈ ((γ.trans γ).trans γ) y.val := by
  obtain ⟨m,p,_,S,_,_,a,b,u,e,_⟩ := selectedV7168Piece (e₈ (γ.trans γ)) x
  obtain ⟨n,r,_,T,_,_,c,d,v,h,_⟩ := selectedV7168Piece (e₈ ((γ.trans γ).trans γ)) x
  obtain ⟨q,f,g,l,k,_⟩ := selectedV7166Join p.val r.val
  let i : C(↥(S ∩ T),↥S) := ⟨fun y => ⟨y.val,y.property.1⟩,continuous_subtype_val.subtype_mk _⟩
  let j : C(↥(S ∩ T),↥T) := ⟨fun y => ⟨y.val,y.property.2⟩,continuous_subtype_val.subtype_mk _⟩
  refine ⟨S ∩ T,_,q,⟨fun y => M₂ f (u (i y)),(_root_.stdSimplex.continuous_map f).comp
    (u.continuous.comp i.continuous)⟩,⟨fun y => M₂ g (v (j y)),
    (_root_.stdSimplex.continuous_map g).comp (v.continuous.comp j.continuous)⟩,
    a.inter c,⟨b,d⟩,?_⟩
  intro y
  change R₇ N₂ q (M₂ f (u (i y))) = _ ∧ R₇ N₂ q (M₂ g (v (j y))) = _
  rw [← selectedV7143Unit,← selectedV7143Unit,l,k]
  exact ⟨(e (i y)).2,(h (j y)).2⟩

theorem selectedV7168Limit (q : N₂ _⦋m⦌) (F : C(T₈,X₀)) (t : I)
    (G : Set (T₈ × S₂ m × S₂ m))
    (e : ∀ x u v, (x,u,v) ∈ G → R₇ N₂ q (L₇ u v t) = F x)
    (x u v) (b : (x,u,v) ∈ closure G) : R₇ N₂ q (L₇ u v t) = F x := by
  let P := fun y : T₈ × S₂ m × S₂ m => L₇ y.2.1 y.2.2 t
  have c : Continuous P := by
    apply Continuous.subtype_mk
    change Continuous (fun y : T₈ × S₂ m × S₂ m =>
      (1-t.val) • y.2.1.val + t.val • y.2.2.val)
    fun_prop
  have cl := (selectedV7167Graph (K := N₂) F q).preimage (continuous_fst.prodMk c)
  exact closure_minimal (fun y hy => e y.1 y.2.1 y.2.2 hy) cl b

theorem selectedV7168Exact {J : Type} [Finite J] (d : J → ℕ)
    (q : ∀ j, (N₂) _⦋d j⦌) (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j)))
    (cov : ∀ x, ∃ j u v, (x,u,v) ∈ G j) :
    (∃ H : C(I × T₈,X₀), ∀ j x u v, (x,u,v) ∈ G j →
      ∀ t, H (t,x) = R₇ N₂ (q j) (L₇ u v t)) ↔
    ∃ A B : C(T₈,X₀), ∀ j x u v, (x,u,v) ∈ G j →
      R₇ N₂ (q j) (L₇ u v α₈) = A x ∧ R₇ N₂ (q j) (L₇ u v β₈) = B x := by
  constructor
  · rintro ⟨H,e⟩
    let E (t : I) : C(T₈,X₀) :=
      ⟨fun x => H (t,x),H.continuous.comp (continuous_const.prodMk continuous_id)⟩
    exact ⟨E α₈,E β₈,fun j x u v b => ⟨(e j x u v b _).symm,(e j x u v b _).symm⟩⟩
  rintro ⟨A,B,e⟩
  apply (selectedV7167Exact d q G cov).mpr
  intro i j x u v w z l r t
  apply subset_closure
  refine (selectedV7168Seam (K := N₂) (q i) (q j) u v w z).mpr ?_ t
  exact ⟨(selectedV7168Limit _ A α₈ _ (fun _ _ _ h => (e i _ _ _ h).1) x u v l).trans
    (selectedV7168Limit _ A α₈ _ (fun _ _ _ h => (e j _ _ _ h).1) x w z r).symm,
    (selectedV7168Limit _ B β₈ _ (fun _ _ _ h => (e i _ _ _ h).2) x u v l).trans
    (selectedV7168Limit _ B β₈ _ (fun _ _ _ h => (e j _ _ _ h).2) x w z r).symm⟩

theorem selectedV7168Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
        (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))),
        (∀ x, ∃ j u v, (x,u,v) ∈ G j) ∧
        (∀ j x u v, (x,u,v) ∈ G j → R₇ N₂ (q j) u = e₈ (γ.trans γ) x ∧
          R₇ N₂ (q j) v = e₈ ((γ.trans γ).trans γ) x ∧ (x ∈ b₉ → u = v)) ∧
        ∃ A B : C(T₈,X₀), ∀ j x u v, (x,u,v) ∈ G j →
          R₇ N₂ (q j) (L₇ u v α₈) = A x ∧ R₇ N₂ (q j) (L₇ u v β₈) = B x) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7167Kernel
  intro γ h
  obtain ⟨n,d,q,G,cov,b,e⟩ := data γ h
  exact ⟨n,d,q,G,cov,b,(selectedV7167Exact d q G cov).mp
    ((selectedV7168Exact d q G cov).mpr e)⟩


theorem selectedV7168Orbit {J : Type} (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (u v : ∀ j, S₂ (d j)) (perm : Equiv.Perm J)
    (a : ∀ j, R₇ N₂ (q j) (L₇ (u j) (v j) α₈) =
      R₇ N₂ (q (perm j)) (L₇ (u (perm j)) (v (perm j)) α₈))
    (b : ∀ j, R₇ N₂ (q j) (L₇ (u j) (v j) β₈) =
      R₇ N₂ (q (perm j)) (L₇ (u (perm j)) (v (perm j)) β₈)) (j : J) (n : ℕ) (t : I) :
    R₇ N₂ (q j) (L₇ (u j) (v j) t) =
      R₇ N₂ (q ((perm ^ n) j)) (L₇ (u ((perm ^ n) j)) (v ((perm ^ n) j)) t) := by
  induction n with
  | zero => rw [pow_zero]; rfl
  | succ n ih =>
    rw [pow_succ']
    exact ih.trans ((selectedV7168Seam (K := N₂) (q ((perm ^ n) j)) (q (perm ((perm ^ n) j)))
      (u ((perm ^ n) j)) (v ((perm ^ n) j)) (u (perm ((perm ^ n) j))) (v (perm ((perm ^ n) j)))).mpr
      ⟨a ((perm ^ n) j),b ((perm ^ n) j)⟩ t)

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7168Repair {A B : Type} [Nonempty A] [TopologicalSpace A] [CompactSpace A]
    (ok : A → B → Prop) (cl : ∀ b, IsClosed (setOf fun a => ok a b))
    (step : ∀ (s : Finset B) a, (∀ i ∈ s, ok a i) → ∀ j, ¬ ok a j →
      ∃ b, ok b j ∧ ∀ i ∈ s, ok b i) :
    ∃ a, ∀ i, ok a i := by
  have repair (s : Finset B) : ∃ a, ∀ i ∈ s, ok a i := by
    induction s using Finset.induction_on with
    | empty => exact ⟨Classical.arbitrary A,by simp⟩
    | @insert i s _ ih =>
      obtain ⟨a,h⟩ := ih
      have e : ∃ b, ok b i ∧ ∀ j ∈ s, ok b j := by
        by_cases t : ok a i
        · exact ⟨a,t,h⟩
        exact step s a h i t
      obtain ⟨b,k,l⟩ := e
      exact ⟨b,fun j hj => (Finset.mem_insert.mp hj).elim (fun t => t.symm ▸ k) (l j)⟩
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

theorem selectedV7168Compare {x : K _⦋0⦌} {C D : Type}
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
    (step : ∀ y (s : Finset (S₂ n)) a,
      (∀ t ∈ s, selectedV7128Eval (r y a).map t = R₇ K (q y) t) →
      ∀ j, selectedV7128Eval (r y a).map j ≠ R₇ K (q y) j →
      ∃ b, selectedV7128Eval (r y b).map j = R₇ K (q y) j ∧
        ∀ t ∈ s, selectedV7128Eval (r y b).map t = R₇ K (q y) t) :
    Function.Bijective cmp := by
  refine ⟨selectedV7158Inject cl onto eq cmp lift,selectedV7151Surject cl val cmp nat ?_⟩
  intro y
  let ok := fun a t => selectedV7128Eval (r y a).map t = R₇ K (q y) t
  have closed (t) : IsClosed (setOf fun a => ok a t) := by
    have h := selectedV7167Image (K := K) (q y) {t} isClosed_singleton
    rw [Set.image_singleton] at h
    exact h.preimage (cont y t)
  obtain ⟨a,e⟩ := selectedV7168Repair ok closed (step y)
  refine ⟨r y a,value y a,q y,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (fun t => (e t).symm)


theorem selectedV7168Detect {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B)
    (cover : ∀ n (b : B.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    (f g : B ⟶ Z) (h : ∀ j, p j ≫ f = p j ≫ g) : f = g := by
  obtain ⟨_,_,uniq⟩ := selectedV7166Family A p (fun j => p j ≫ g) cover
    (fun k _ _ _ _ e => congrArg (g.app k) e)
  exact (uniq f h).trans (uniq g fun _ => rfl).symm

theorem selectedV7168Family {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B) (f : ∀ j, A j ⟶ Z)
    (cover : ∀ n (b : B.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    (cover' : ∀ n (b : Z.nonDegenerate n), ∃ j x, (f j).app (op ⦋n⦌) x = b.val)
    (agree : ∀ k i j (x : (A i).obj k) (y : (A j).obj k),
      (p i).app k x = (p j).app k y ↔ (f i).app k x = (f j).app k y) :
    ∃! e : B ≅ Z, ∀ j, p j ≫ e.hom = f j := by
  obtain ⟨g,h,_⟩ := selectedV7166Family A p f cover (fun k i j x y => (agree k i j x y).mp)
  obtain ⟨u,v,_⟩ := selectedV7166Family A f p cover' (fun k i j x y => (agree k i j x y).mpr)
  have a : g ≫ u = 𝟙 B := selectedV7168Detect A p cover _ _ fun j => by
    rw [← Category.assoc,h,v,Category.comp_id]
  have b : u ≫ g = 𝟙 Z := selectedV7168Detect A f cover' _ _ fun j => by
    rw [← Category.assoc,v,h,Category.comp_id]
  refine ⟨⟨g,u,a,b⟩,h,?_⟩
  intro e he
  apply CategoryTheory.Iso.ext
  exact selectedV7168Detect A p cover e.hom g fun j => (he j).trans (h j).symm

theorem selectedV7168Edge :
    ∃ q : N₂ _⦋1⦌, R₇ N₂ q (V₅ 0) = o₀ ∧ R₇ N₂ q (V₅ 1) = o₀ ∧
      ∀ t : I, 0 < t.val → t.val < 1 → R₇ N₂ q (L₇ (V₅ 0) (V₅ 1) t) ≠ o₀ := by
  obtain ⟨w,e,_,_⟩ := (selectedV7124Triangle 1 0 1).mpr (by
    cases selectedV7120Parity 1 <;> rfl)
  let q : N₂ _⦋1⦌ := (N₂).δ 2 w
  refine ⟨q,selectedV7133Vertex q 0,selectedV7133Vertex q 1,?_⟩
  intro t a b h
  obtain ⟨U,_,_,d⟩ := selectedV7145Stars N₂ 1
  have m := (d 1 q (L₇ (V₅ 0) (V₅ 1) t) q).mpr (by
    refine ⟨𝟙 _,by rw [op_id,(N₂).map_id]; rfl,?_⟩
    intro i
    change (1-t.val) * (V₅ 0 : S₂ 1).val i + t.val * (V₅ 1 : S₂ 1).val i ≠ 0
    have nt : t ≠ 0 := fun e => (ne_of_gt a) (congrArg Subtype.val e)
    fin_cases i <;> norm_num [_root_.stdSimplex.vertex,Pi.single_apply,nt] <;> linarith)
  rw [h,← selectedV7166Base 0 (V₅ 0)] at m
  obtain ⟨f,hf,_⟩ := (d 0 (selectedV7124Base 0) (V₅ 0) q).mp m
  have z := congrArg (fun r : D₂ 1 => r.val.1 0 1) hf
  change (0 : ℤ) = w.val.1 0 1 at z
  exact zero_ne_one (z.trans e)

theorem selectedV7168Incidence (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate 0) (x : S₂ m)
    (a b c : SelectedV7158Occurrence (K := N₂) q p x) (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c) :
    ∃ s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x),
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∀ (d : SelectedV7158Occurrence (K := N₂) q p x → ℕ)
        (r : ∀ i, (N₂) _⦋d i⦌) (u v : ∀ i, S₂ (d i)),
        let F := fun i t => R₇ N₂ (r i) (L₇ (u i) (v i) t)
        ∀ perm ∈ ({s,t} : Set _), (∀ i, F i α₈ = F (perm i) α₈) →
          (∀ i, F i β₈ = F (perm i) β₈) → ∀ i (n : ℕ) z, F i z = F ((perm ^ n) i) z := by
  obtain ⟨s,t,hs,ht,l,k,h,o,r,w,_⟩ := selectedV7163Rotations q p x a b c ab bc ac
  exact ⟨s,t,hs,ht,l,k,h,o,r,w,fun d f u v perm _ => selectedV7168Orbit d f u v perm⟩

theorem selectedV7168Slices (γ : Γ₈)
    (s : Finset (Σ i : ℕ, (N₂) _⦋i⦌))
    (H : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x))
    (lines : ∀ x, ∃ (j : ↥s) (u v : S₂ j.val.1), ∀ t, H x t = R₇ N₂ j.val.2 (L₇ u v t)) :
    Continuous (fun z : I × T₈ => H z.2 z.1) ↔
      Continuous (fun x => H x α₈) ∧ Continuous (fun x => H x β₈) := by
  constructor
  · intro h
    have c (t : I) : Continuous (fun x => H x t) :=
      h.comp (continuous_const.prodMk continuous_id)
    exact ⟨c _,c _⟩
  rintro ⟨a,b⟩
  let G := fun j : ↥s => setOf fun z : T₈ × S₂ j.val.1 × S₂ j.val.1 =>
    ∀ t, H z.1 t = R₇ N₂ j.val.2 (L₇ z.2.1 z.2.2 t)
  obtain ⟨F,e⟩ := (selectedV7168Exact (fun j : ↥s => j.val.1) (fun j => j.val.2)
    G lines).mpr ⟨⟨_,a⟩,⟨_,b⟩,fun _ _ _ _ h => ⟨(h _).symm,(h _).symm⟩⟩
  apply F.continuous.congr
  rintro ⟨t,x⟩
  obtain ⟨j,u,v,h⟩ := lines x
  exact (e j x u v h t).trans (h t).symm

theorem selectedV7168Descent
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      SelectedV7139Closed (γ.trans γ) → SelectedV7139Closed ((γ.trans γ).trans γ) →
      ∃ (s : Finset (Σ i : ℕ, (N₂) _⦋i⦌))
        (H : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x)),
        (∀ x ∈ b₉, ∀ t, H x t = o₀) ∧
        (∀ x, ∃ (j : ↥s) (u v : S₂ j.val.1), ∀ t, H x t = R₇ N₂ j.val.2 (L₇ u v t)) ∧
        Continuous (fun x => H x α₈) ∧ Continuous (fun x => H x β₈)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7164Kernel
  intro γ k
  obtain ⟨l,r⟩ := selectedV7167Lifts γ k
  obtain ⟨s,H,b,e,c⟩ := h γ k l r
  have z : γ.Homotopic (Path.refl z₀) := by
    apply (selectedV7165Powers γ).mp
    apply (selectedV7146Square _ _).mpr
    exact ⟨{ toFun := fun p => H p.2 p.1
             continuous_toFun := (selectedV7168Slices γ s H e).mpr c
             map_zero_left := fun x => (H x).source
             map_one_left := fun x => (H x).target
             prop' := fun t x hx => (b x hx t).trans (selectedV7146Rim _ x hx).symm }⟩
  exact ⟨fun _ => 0,fun _ => 0,(selectedV7165Audit γ k _ _).mpr ((selectedV7139Null γ).mp z)⟩

theorem selectedV7168Conflict :
    ∃ (γ : Γ₈) (q : N₂ _⦋1⦌) (G : Set (T₈ × S₂ 1 × S₂ 1)),
      SelectedV7139Closed γ ∧ IsClosed G ∧ (∀ x, ∃ u v, (x,u,v) ∈ G) ∧
      (∀ x u v, (x,u,v) ∈ G → R₇ N₂ q u = e₈ (γ.trans γ) x ∧
        R₇ N₂ q v = e₈ ((γ.trans γ).trans γ) x ∧ (x ∈ b₉ → u = v)) ∧
      ∀ t : I, 0 < t.val → t.val < 1 →
        ¬ ∃ H : T₈ → X₀, ∀ x u v, (x,u,v) ∈ G → H x = R₇ N₂ q (L₇ u v t) := by
  obtain ⟨q,l,r,edge⟩ := selectedV7168Edge
  let γ : Γ₈ := Path.refl z₀
  let x : T₈ := (α₈,α₈)
  have nx : x ∉ b₉ := by
    have h : α₈ ≠ 0 := fun e => by
      have a := congrArg Subtype.val e
      change (1:ℝ)/3 = 0 at a
      norm_num at a
    have k : α₈ ≠ 1 := fun e => by
      have a := congrArg Subtype.val e
      change (1:ℝ)/3 = 1 at a
      norm_num at a
    change ¬ ((α₈ = 0 ∨ α₈ = 1) ∨ (α₈ = 0 ∨ α₈ = 1))
    exact fun e => e.elim (fun z => z.elim h k) (fun z => z.elim h k)
  let u : S₂ 1 := V₅ 0
  let v : S₂ 1 := V₅ 1
  let G : Set (T₈ × S₂ 1 × S₂ 1) := (Prod.snd ⁻¹' {(u,u)}) ∪ {(x,u,v)}
  have a (y : T₈) : e₈ (γ.trans γ) y = o₀ := by
    change (γ.trans γ) y.1 (fun _ => y.2) = _
    rw [Path.trans_apply]
    split <;> rfl
  have b (y : T₈) : e₈ ((γ.trans γ).trans γ) y = o₀ := by
    change ((γ.trans γ).trans γ) y.1 (fun _ => y.2) = _
    rw [Path.trans_apply]
    split
    · rw [Path.trans_apply]
      split <;> rfl
    rfl
  refine ⟨γ,q,G,(selectedV7139Kernel _ γ (selectedV7159Read γ)).mp ?_,
    (isClosed_singleton.preimage continuous_snd).union isClosed_singleton,
    fun y => ⟨u,u,Or.inl rfl⟩,?_,?_⟩
  · unfold γ
    rw [selectedV7159Zero,map_zero]
  · intro y w z h
    rw [a,b]
    change (w,z) = (u,u) ∨ (y,w,z) = (x,u,v) at h
    rcases h with h|h
    · obtain ⟨rfl,rfl⟩ := Prod.mk.inj h
      exact ⟨l,l,fun _ => rfl⟩
    obtain ⟨hy,k⟩ := Prod.mk.inj h
    subst y
    obtain ⟨rfl,rfl⟩ := Prod.mk.inj k
    exact ⟨l,r,fun e => (nx e).elim⟩
  rintro t ht kt ⟨H,h⟩
  have d := h x u u (Or.inl rfl)
  rw [selectedV7147Fixed] at d
  exact edge t ht kt ((h x u v (Or.inr rfl)).symm.trans (d.trans l))

#print axioms selectedV7168Support
#print axioms selectedV7168Two
#print axioms selectedV7168Carrier
#print axioms selectedV7168Seam
#print axioms selectedV7168Piece
#print axioms selectedV7168Coordinates
#print axioms selectedV7168Limit
#print axioms selectedV7168Exact
#print axioms selectedV7168Kernel
#print axioms selectedV7168Orbit
#print axioms selectedV7168Repair
#print axioms selectedV7168Compare
#print axioms selectedV7168Detect
#print axioms selectedV7168Family
#print axioms selectedV7168Edge
#print axioms selectedV7168Incidence
#print axioms selectedV7168Slices
#print axioms selectedV7168Descent
#print axioms selectedV7168Conflict
end
end KUOS.Architecture.QiC60KanV7168
