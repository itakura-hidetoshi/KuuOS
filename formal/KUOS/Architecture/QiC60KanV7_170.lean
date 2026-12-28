import KUOS.Architecture.QiC60KanV7_169
import KUOS.Architecture.DependentOriginationEtaV139

/-! Closed coordinate patches and the obstruction to stationary interpolation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7170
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


def half170 (t : I) : I :=
  ⟨t.val / 2,by constructor <;> linarith [t.property.1,t.property.2]⟩

theorem selectedV7170Half (γ δ : Γ₈) (t : I) :
    (γ.trans δ) (half170 t) = γ t := by
  rw [Path.trans_apply]
  split
  · apply congrArg (fun z : I => γ z)
    apply Subtype.ext
    dsimp [half170]
    ring
  · rename_i h
    exfalso
    apply h
    change t.val / 2 ≤ 1 / 2
    linarith [t.property.2]

def stationary170 (γ : Γ₈) : Prop :=
  ∃ H : C(I × T₈,X₀),
    (∀ x, H (0,x) = e₈ (γ.trans γ) x) ∧
    (∀ x, H (1,x) = e₈ ((γ.trans γ).trans γ) x) ∧
    ∀ x, e₈ (γ.trans γ) x = e₈ ((γ.trans γ).trans γ) x →
      ∀ t, H (t,x) = e₈ (γ.trans γ) x

theorem selectedV7170Quarter (δ ε : Γ₈) (h : stationary170 (δ.trans ε)) :
    C₉ ε = 0 := by
  let γ := δ.trans ε
  let Q := fun x : T₈ => (half170 (half170 x.1),x.2)
  have c : Continuous half170 := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.div_const _
  have cq : Continuous Q :=
    (c.comp (c.comp continuous_fst)).prodMk continuous_snd
  have l (x : T₈) : e₈ (γ.trans γ) (Q x) = e₈ δ x := by
    change (γ.trans γ) (half170 (half170 x.1)) (fun _ => x.2) = δ x.1 (fun _ => x.2)
    rw [selectedV7170Half]
    unfold γ
    rw [selectedV7170Half]
  have r (x : T₈) : e₈ ((γ.trans γ).trans γ) (Q x) = e₈ γ x := by
    change ((γ.trans γ).trans γ) (half170 (half170 x.1)) (fun _ => x.2) = γ x.1 (fun _ => x.2)
    rw [selectedV7170Half,selectedV7170Half]
  obtain ⟨H,h₀,h₁,fix⟩ := h
  have eq : δ.Homotopic γ := by
    apply (selectedV7146Square δ γ).mpr
    refine ⟨{ toFun := fun y => H (y.1,Q y.2)
              continuous_toFun := H.continuous.comp (continuous_fst.prodMk (cq.comp continuous_snd))
              map_zero_left := fun x => (h₀ (Q x)).trans (l x)
              map_one_left := fun x => (h₁ (Q x)).trans (r x)
              prop' := ?_ }⟩
    intro t x hx
    have same := (l x).trans ((selectedV7146Rim δ x hx).trans
      ((selectedV7146Rim γ x hx).symm.trans (r x).symm))
    exact (fix (Q x) same t).trans (l x)
  have e := (selectedV7159Equal δ γ).mpr eq
  unfold γ at e
  rw [selectedV7159Add] at e
  exact add_left_cancel (e.symm.trans (add_zero _).symm)

theorem selectedV7170Obstruction :
    ∃ γ : Γ₈, SelectedV7139Closed γ ∧ γ.Homotopic (Path.refl z₀) ∧
      (e₈ (γ.trans γ)).HomotopicRel (e₈ ((γ.trans γ).trans γ)) b₉ ∧ ¬ stationary170 γ := by
  obtain ⟨δ,l⟩ := selectedV7159Onto (-(a₀ 1))
  obtain ⟨ε,r⟩ := selectedV7159Onto (a₀ 1)
  let γ := δ.trans ε
  have z : C₉ γ = 0 := (selectedV7159Add δ ε).trans (by rw [l,r,neg_add_cancel])
  have k := (selectedV7159Equal γ (Path.refl z₀)).mp (z.trans selectedV7159Zero.symm)
  refine ⟨γ,(selectedV7139Kernel _ γ (selectedV7159Read γ)).mp
    (by rw [z,map_zero]),k,(selectedV7146Square _ _).mp ((selectedV7165Powers γ).mpr k),?_⟩
  intro h
  have bad := congrArg d₈ (r.symm.trans (selectedV7170Quarter δ ε h))
  rw [selectedV7138Retract,map_zero] at bad
  exact one_ne_zero bad

def atlas170 {D : Type} (a b c : D) (γ : Γ₈) : Prop :=
  ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, N₂ _⦋d j⦌)
        (T : ∀ j, D → Set (S₂ (d j))),
        (∀ j i, IsClosed (T j i)) ∧ (∀ j i, Set.InjOn (R₇ N₂ (q j)) (T j i)) ∧
        (∀ x, ∃ j, e₈ (γ.trans γ) x ∈ R₇ N₂ (q j) '' core169 a b c (T j) ∧
          e₈ ((γ.trans γ).trans γ) x ∈ R₇ N₂ (q j) '' core169 a b c (T j)) ∧
        ∀ j k, ∃ (l : ℕ) (r : N₂ _⦋l⦌) (f : ⦋d j⦌ ⟶ ⦋l⦌) (g : ⦋d k⦌ ⟶ ⦋l⦌),
          (N₂).map f.op r = q j ∧ (N₂).map g.op r = q k ∧
          ∀ i, Set.InjOn (R₇ N₂ r) ((M₂ f '' T j i) ∪ (M₂ g '' T k i))

theorem selectedV7170Stationary {D : Type} (a b c : D) (γ : Γ₈)
    (atlas : atlas170 a b c γ) : stationary170 γ := by
  obtain ⟨n,d,q,T,cl,inj,cov,gl⟩ := atlas
  let U := fun j => core169 a b c (T j)
  have closed (j) : IsClosed (U j) := selectedV7169Closed a b c (T j) (cl j)
  let G := fun j => setOf fun z : T₈ × S₂ (d j) × S₂ (d j) =>
    (R₇ N₂ (q j) z.2.1 = e₈ (γ.trans γ) z.1 ∧
     R₇ N₂ (q j) z.2.2 = e₈ ((γ.trans γ).trans γ) z.1) ∧
    (z.2.1 ∈ U j ∧ z.2.2 ∈ U j)
  have cg (j) : IsClosed (G j) :=
    (selectedV7167Charts γ (q j)).inter
      (((closed j).preimage (continuous_fst.comp continuous_snd)).inter
       ((closed j).preimage (continuous_snd.comp continuous_snd)))
  have total : ∀ x, ∃ j u v, (x,u,v) ∈ G j := by
    intro x
    obtain ⟨j,⟨u,hu,l⟩,v,hv,r⟩ := cov x
    exact ⟨j,u,v,⟨l,r⟩,hu,hv⟩
  have agree : ∀ j k x u v w z, (x,u,v) ∈ closure (G j) → (x,w,z) ∈ closure (G k) →
      Dense (setOf fun t : I => R₇ N₂ (q j) (L₇ u v t) = R₇ N₂ (q k) (L₇ w z t)) := by
    intro j k x u v w z h₁ h₂ t
    rw [(cg j).closure_eq] at h₁
    rw [(cg k).closure_eq] at h₂
    obtain ⟨⟨l,r⟩,hu,hv⟩ := h₁
    obtain ⟨⟨l',r'⟩,hw,hz⟩ := h₂
    obtain ⟨m,p,f,g,hf,hg,one⟩ := gl j k
    have matchPoint (y : S₂ (d j)) (s : S₂ (d k)) (hy : y ∈ U j) (hs : s ∈ U k)
        (e : R₇ N₂ (q j) y = R₇ N₂ (q k) s) : M₂ f y = M₂ g s := by
      change supported169 a b c (fun i => y ∈ T j i) at hy
      change supported169 a b c (fun i => s ∈ T k i) at hs
      obtain ⟨i,iy,is'⟩ := selectedV7169Meet hy hs
      have lf : M₂ f y ∈ (M₂ f '' T j i) ∪ (M₂ g '' T k i) := Or.inl ⟨y,iy,rfl⟩
      have rt : M₂ g s ∈ (M₂ f '' T j i) ∪ (M₂ g '' T k i) := Or.inr ⟨s,is',rfl⟩
      apply one i lf rt
      rw [← selectedV7143Unit,← selectedV7143Unit,hf,hg]
      exact e
    have e₁ := matchPoint u w hu hw (l.trans l'.symm)
    have e₂ := matchPoint v z hv hz (r.trans r'.symm)
    apply subset_closure
    change R₇ N₂ (q j) (L₇ u v t) = R₇ N₂ (q k) (L₇ w z t)
    have left (y : S₂ (d j)) : R₇ N₂ (q j) y = R₇ N₂ p (M₂ f y) := by
      rw [← selectedV7143Unit,hf]
    have right (y : S₂ (d k)) : R₇ N₂ (q k) y = R₇ N₂ p (M₂ g y) := by
      rw [← selectedV7143Unit,hg]
    rw [left,right,selectedV7147Affine,selectedV7147Affine,e₁,e₂]
  obtain ⟨H,e⟩ := (selectedV7167Exact d q G total).mpr agree
  refine ⟨H,?_,?_,?_⟩
  · intro x
    obtain ⟨j,u,v,h⟩ := total x
    rw [e j x u v h,(L₇ u v).source]
    exact h.1.1
  · intro x
    obtain ⟨j,u,v,h⟩ := total x
    rw [e j x u v h,(L₇ u v).target]
    exact h.1.2
  intro x eq t
  obtain ⟨j,u,v,h⟩ := total x
  have same : u = v := selectedV7169Core a b c (T j) _ (inj j) h.2.1 h.2.2
    (h.1.1.trans (eq.trans h.1.2.symm))
  rw [e j x u v h,← same,selectedV7147Fixed]
  exact h.1.1

theorem selectedV7170NoAtlas :
    ∃ γ : Γ₈, SelectedV7139Closed γ ∧ γ.Homotopic (Path.refl z₀) ∧
      ∀ (D : Type) (a b c : D), ¬ atlas170 a b c γ := by
  obtain ⟨γ,h,k,_,bad⟩ := selectedV7170Obstruction
  exact ⟨γ,h,k,fun _ a b c v => bad (selectedV7170Stationary a b c γ v)⟩


theorem selectedV7170Bands {D Y Z : Type} [TopologicalSpace Y]
    (a b c : D) (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c)
    (τ : C(Y,ℝ)) (T : Set Y) (cl : IsClosed T) (f : Y → Z) (inj : Set.InjOn f T) :
    ∃ V : D → Set Y, (∀ i, IsClosed (V i) ∧ Set.InjOn f (V i)) ∧
      core169 a b c V = T ∧
      (∀ y ∈ T, y ∈ V a ↔ τ y ≤ 1/3 ∨ 2/3 ≤ τ y) ∧
      (∀ y ∈ T, y ∈ V b ↔ τ y ≤ 2/3) ∧
      (∀ y ∈ T, y ∈ V c ↔ 1/3 ≤ τ y) := by
  let A := setOf fun y => τ y ≤ 1/3 ∨ 2/3 ≤ τ y
  let B := setOf fun y => τ y ≤ 2/3
  let C := setOf fun y => 1/3 ≤ τ y
  have ca : IsClosed A := (isClosed_le τ.continuous continuous_const).union
    (isClosed_le continuous_const τ.continuous)
  have cb : IsClosed B := isClosed_le τ.continuous continuous_const
  have cc : IsClosed C := isClosed_le continuous_const τ.continuous
  let V := fun i : D => T ∩ (if i = a then A else if i = b then B else C)
  have va : V a = T ∩ A := by simp [V]
  have vb : V b = T ∩ B := by simp [V,Ne.symm ab]
  have vc : V c = T ∩ C := by simp [V,Ne.symm ac,Ne.symm bc]
  refine ⟨V,?_,?_,?_,?_,?_⟩
  · intro i
    refine ⟨cl.inter ?_,inj.mono Set.inter_subset_left⟩
    split_ifs <;> assumption
  · ext y
    change supported169 a b c (fun i => y ∈ V i) ↔ y ∈ T
    rw [show supported169 a b c (fun i => y ∈ V i) =
      ((y ∈ V a ∧ y ∈ V b) ∨ (y ∈ V b ∧ y ∈ V c) ∨ (y ∈ V c ∧ y ∈ V a)) from rfl,va,vb,vc]
    constructor
    · rintro (h|h|h) <;> exact h.1.1
    intro hy
    rcases le_total (τ y) (1/3) with l|l
    · exact Or.inl ⟨⟨hy,Or.inl l⟩,hy,le_trans l (by norm_num : (1:ℝ)/3 ≤ 2/3)⟩
    rcases le_total (τ y) (2/3) with r|r
    · exact Or.inr (Or.inl ⟨⟨hy,r⟩,hy,l⟩)
    exact Or.inr (Or.inr ⟨⟨hy,l⟩,hy,Or.inr r⟩)
  · intro y hy
    rw [va]
    exact and_iff_right hy
  · intro y hy
    rw [vb]
    exact and_iff_right hy
  · intro y hy
    rw [vc]
    exact and_iff_right hy

theorem selectedV7170Point (y : X₀) :
    ∃ (n : ℕ) (p : (N₂).nonDegenerate n) (T : Set (S₂ n)),
      IsClosed T ∧ Set.InjOn (R₇ N₂ p.val) T ∧ y ∈ R₇ N₂ p.val '' T := by
  obtain ⟨m,q,z,h⟩ := selectedV7143Present (K := N₂) y
  obtain ⟨n,p,r,f,_,e,w,i⟩ := selectedV7167Reduce (K := N₂) q z
  obtain ⟨T,c,t,b⟩ := selectedV7149Box _ i
  refine ⟨n,p,T,c.isClosed,fun _ l _ d => selectedV7149Injective p (b _ l) (b _ d),
    M₂ f z,mem_of_mem_nhds t,?_⟩
  rw [← selectedV7143Unit,← w,selectedV7143Unit,e]
  exact h

theorem selectedV7170Transport (q : N₂ _⦋m⦌) (r : N₂ _⦋n⦌)
    (f : ⦋m⦌ ⟶ ⦋n⦌) (h : (N₂).map f.op r = q)
    (T : Set (S₂ m)) (cl : IsClosed T) (inj : Set.InjOn (R₇ N₂ q) T) :
    IsClosed (M₂ f '' T) ∧ Set.InjOn (R₇ N₂ r) (M₂ f '' T) ∧
      R₇ N₂ r '' (M₂ f '' T) = R₇ N₂ q '' T := by
  have nat (x : S₂ m) : R₇ N₂ r (M₂ f x) = R₇ N₂ q x := by
    rw [← selectedV7143Unit,h]
  refine ⟨(cl.isCompact.image (_root_.stdSimplex.continuous_map f)).isClosed,?_,?_⟩
  · rintro _ ⟨x,hx,rfl⟩ _ ⟨y,hy,rfl⟩ e
    rw [nat,nat] at e
    exact congrArg (M₂ f) (inj hx hy e)
  rw [Set.image_image]
  exact congrArg (fun g : S₂ m → X₀ => g '' T) (funext nat)

theorem selectedV7170Separate (y z : X₀) :
    ∃ (n : ℕ) (q : N₂ _⦋n⦌) (T U : Set (S₂ n)),
      IsClosed T ∧ IsClosed U ∧ Set.InjOn (R₇ N₂ q) T ∧ Set.InjOn (R₇ N₂ q) U ∧
      y ∈ R₇ N₂ q '' T ∧ z ∈ R₇ N₂ q '' U := by
  obtain ⟨m,p,T,c,l,h⟩ := selectedV7170Point y
  obtain ⟨n,q,U,d,r,k⟩ := selectedV7170Point z
  obtain ⟨w,f,g,hf,hg,_⟩ := selectedV7166Join p.val q.val
  obtain ⟨a,b,e⟩ := selectedV7170Transport p.val w f hf T c l
  obtain ⟨i,j,s⟩ := selectedV7170Transport q.val w g hg U d r
  exact ⟨_,w,_,_,a,i,b,j,by rw [e]; exact h,by rw [s]; exact k⟩


theorem selectedV7170Cover (r : N₂ _⦋2⦌) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) r p x),
      a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
      ∀ y z : X₀, ∃ (n : ℕ) (q : N₂ _⦋n⦌)
        (V W : SelectedV7158Occurrence (K := N₂) r p x → Set (S₂ n)),
        (∀ i, IsClosed (V i) ∧ Set.InjOn (R₇ N₂ q) (V i)) ∧
        (∀ i, IsClosed (W i) ∧ Set.InjOn (R₇ N₂ q) (W i)) ∧
        y ∈ R₇ N₂ q '' core169 a b c V ∧ z ∈ R₇ N₂ q '' core169 a b c W := by
  obtain ⟨p,x,a,b,c,ab,bc,ac⟩ := selectedV7169Triple r
  refine ⟨p,x,a,b,c,ab,bc,ac,?_⟩
  intro y z
  obtain ⟨n,q,T,U,l,k,h,j,u,v⟩ := selectedV7170Separate y z
  let τ : C(S₂ n,ℝ) := ⟨fun t => t.val 0,(continuous_apply _).comp continuous_subtype_val⟩
  obtain ⟨V,d,e,_⟩ := selectedV7170Bands a b c ab bc ac τ T l _ h
  obtain ⟨W,g,s,_⟩ := selectedV7170Bands a b c ab bc ac τ U k _ j
  exact ⟨n,q,V,W,d,g,by rw [e]; exact u,by rw [s]; exact v⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7170Candidate {x : K _⦋0⦌}
    (f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (Q : Finset (K _⦋n⦌))
    (test : ∀ s : Finset (S₂ n), ∃ q : ↥Q, ∀ t ∈ s,
      R₇ K q.val t = selectedV7128Eval f.map t) :
    ∃! g : SSet.PtSimplex K n x, selectedV7151Unit g = f := by
  obtain ⟨q,h⟩ := (selectedV7169FiniteTest (fun (q : ↥Q) t =>
    R₇ K q.val t = selectedV7128Eval f.map t)).mpr test
  apply (selectedV7151Rep (K := K) (x := x) f).mpr
  refine ⟨q.val,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (fun t => h t)

theorem selectedV7170Relation {x : K _⦋0⦌} {i : Fin (n+1)} {f g : SSet.PtSimplex K n x}
    (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i)
    (Q : Finset (K _⦋n+1⦌))
    (test : ∀ s : Finset (Fin (n+2) × S₂ n), ∃ q : ↥Q, ∀ t ∈ s,
      R₇ K q.val (F₅ t.1 t.2) = selectedV7128Eval r.map (F₅ t.1 t.2)) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  obtain ⟨q,h⟩ := (selectedV7169FiniteTest (fun (q : ↥Q) (t : Fin (n+2) × S₂ n) =>
    R₇ K q.val (F₅ t.1 t.2) = selectedV7128Eval r.map (F₅ t.1 t.2))).mpr test
  exact selectedV7156Reflect r q.val (fun j t => h (j,t))

theorem selectedV7170Unit {J : Type} (A : J → SSet.{0}) (p : ∀ j, A j ⟶ K)
    (cover : ∀ n (b : K.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    (reach : ∀ n (b : (S₆ K).nonDegenerate n),
      ∃ j x, (p j ≫ U₆ K).app (op ⦋n⦌) x = b.val) :
    IsIso (U₆ K) := by
  apply selectedV7169Unit A p cover reach
  intro k i j x y e
  exact selectedV7145Unit K k.unop.len e


theorem selectedV7170Class (γ : Γ₈) (h : stationary170 γ) : C₉ γ = 0 := by
  obtain ⟨H,l,r,e⟩ := h
  have k : (γ.trans γ).Homotopic ((γ.trans γ).trans γ) := by
    apply (selectedV7146Square _ _).mpr
    refine ⟨{ toFun := H
              continuous_toFun := H.continuous
              map_zero_left := l
              map_one_left := r
              prop' := ?_ }⟩
    intro t x hx
    exact e x ((selectedV7146Rim _ x hx).trans (selectedV7146Rim _ x hx).symm) t
  exact ((selectedV7159Equal _ _).mpr ((selectedV7165Powers γ).mp k)).trans selectedV7159Zero

theorem selectedV7170Kernel
    (represent : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ δ ε : Γ₈, C₉ δ = C₉ (γ.trans γ) ∧ C₉ ε = C₉ ((γ.trans γ).trans γ) ∧
        stationary170 δ ∧ stationary170 ε) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7164Kernel
  intro γ k
  obtain ⟨δ,ε,l,r,u,v⟩ := represent γ k
  have eq := l.symm.trans ((selectedV7170Class δ u).trans
    ((selectedV7170Class ε v).symm.trans r))
  have z := (selectedV7165Powers γ).mp ((selectedV7159Equal _ _).mp eq)
  exact ⟨fun _ => 0,fun _ => 0,(selectedV7165Audit γ k _ _).mpr ((selectedV7139Null γ).mp z)⟩

theorem selectedV7170Higher {A : Type} [Finite A]
    (observe : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A) :
    ∃ a b : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), observe a = observe b ∧
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ a ≫ U₆ N₂ =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ b ≫ U₆ N₂ ∧
      a ≫ U₆ N₂ ≠ b ≫ U₆ N₂ := by
  obtain ⟨a,b,ne,eq,h,_⟩ := selectedV7158Finite observe
  exact ⟨a,b,eq,by rw [← Category.assoc,h,Category.assoc],
    fun e => ne (selectedV7145Faithful N₂ a b e)⟩


theorem selectedV7170Motion :
    ∃ γ : Γ₈, SelectedV7139Closed γ ∧ γ.Homotopic (Path.refl z₀) ∧
      ∀ H : C(I × T₈,X₀),
        (∀ x, H (0,x) = e₈ (γ.trans γ) x) →
        (∀ x, H (1,x) = e₈ ((γ.trans γ).trans γ) x) →
        (∀ x ∈ b₉, ∀ t, H (t,x) = o₀) →
        ∃ x ∉ b₉, e₈ (γ.trans γ) x = e₈ ((γ.trans γ).trans γ) x ∧
          ∃ t : I, t ≠ 0 ∧ t ≠ 1 ∧ H (t,x) ≠ H (0,x) := by
  obtain ⟨γ,h,k,_,bad⟩ := selectedV7170Obstruction
  refine ⟨γ,h,k,?_⟩
  intro H l r rim
  by_contra no
  apply bad
  refine ⟨H,l,r,?_⟩
  intro x eq t
  by_cases b : x ∈ b₉
  · exact (rim x b t).trans (selectedV7146Rim _ x b).symm
  by_cases z : t = 0
  · subst t
    exact l x
  by_cases u : t = 1
  · subst t
    exact (r x).trans eq.symm
  by_contra ne
  exact no ⟨x,b,eq,t,z,u,fun e => ne (e.trans (l x))⟩

theorem selectedV7170MissingVertex :
    ¬ Function.Surjective ((U₆ N₂).app (op ⦋0⦌)) := by
  obtain ⟨q,_,_,edge⟩ := selectedV7168Edge
  let y := R₇ N₂ q (L₇ (V₅ 0) (V₅ 1) α₈)
  let E := TopCat.toSSetObjEquiv (SSet.toTop.obj N₂) (op ⦋0⦌)
  intro onto
  obtain ⟨p,h⟩ := onto (E.symm (ContinuousMap.const _ y))
  have e := (congrArg E h).trans (E.apply_symm_apply _)
  have k : R₇ N₂ p (V₅ 0) = y := ContinuousMap.congr_fun e (V₅ 0)
  have a : p = selectedV7124Base 0 := selectedV7133Point p
  apply edge α₈ (by change (0:ℝ) < 1/3; norm_num) (by change (1:ℝ)/3 < 1; norm_num)
  rw [a] at k
  exact k.symm.trans (selectedV7166Base 0 (V₅ 0))

theorem selectedV7170NoStrictUnit : ¬ IsIso (U₆ N₂) := by
  intro h
  apply selectedV7170MissingVertex
  intro y
  exact ⟨(inv (U₆ N₂)).app _ y,ConcreteCategory.congr_hom
    (NatTrans.congr_app (IsIso.inv_hom_id (U₆ N₂)) (op ⦋0⦌)) y⟩

#print axioms selectedV7170Half
#print axioms selectedV7170Quarter
#print axioms selectedV7170Obstruction
#print axioms selectedV7170Stationary
#print axioms selectedV7170NoAtlas
#print axioms selectedV7170Bands
#print axioms selectedV7170Point
#print axioms selectedV7170Transport
#print axioms selectedV7170Separate
#print axioms selectedV7170Cover
#print axioms selectedV7170Candidate
#print axioms selectedV7170Relation
#print axioms selectedV7170Unit
#print axioms selectedV7170Class
#print axioms selectedV7170Kernel
#print axioms selectedV7170Higher
#print axioms selectedV7170Motion
#print axioms selectedV7170MissingVertex
#print axioms selectedV7170NoStrictUnit
end
end KUOS.Architecture.QiC60KanV7170
