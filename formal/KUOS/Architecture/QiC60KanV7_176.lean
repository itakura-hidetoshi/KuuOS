import KUOS.Architecture.QiC60KanV7_175
import KUOS.Architecture.DependentOriginationEtaV139

/-! Incidence differences and finite obstructions to compatible subcovers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7176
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






def diff176 {D : Type} (P : D → G₀) (i j : D) := P j - P i + a₀ 2

theorem selectedV7176Coherent {D : Type} (P : D → G₀) : coherent175 (diff176 P) := by
  intro i j k
  unfold diff176
  abel

theorem selectedV7176Change {D : Type} (P : D → G₀) (c i j : D) :
    diff176 (fun k => P k - P c) i j = diff176 P i j ∧
    diff176 P i j + diff176 P j i = a₀ 2 + a₀ 2 := by
  unfold diff176
  constructor
  · simp only [sub_eq_add_neg,neg_add_rev,neg_neg]
    abel
  abel

theorem selectedV7176Orbit (q : N₂ _⦋2⦌) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) q p x)
      (s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)),
      a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∃ P : SelectedV7158Occurrence (K := N₂) q p x → G₀,
        coherent175 (diff176 P) ∧ diff176 P a b ≠ diff176 P (s a) (s b) ∧
          diff176 P b c ≠ diff176 P (t b) (t c) := by
  obtain ⟨p,x,a,b,c,s,t,ab,bc,ac,i,j,sa,sb,sc,ta,tb,tc,_⟩ := selectedV7171Incidence q
  let P := fun y : SelectedV7158Occurrence (K := N₂) q p x => if y = b then a₀ 1 else 0
  have inj : Function.Injective a₀ := by
    intro u v e
    simpa only [selectedV7138Retract] using congrArg d₈ e
  have A : P a = 0 := if_neg ab
  have B : P b = a₀ 1 := if_pos rfl
  have C : P c = 0 := if_neg (Ne.symm bc)
  refine ⟨p,x,a,b,c,s,t,ab,bc,ac,i,j,sa,sb,sc,ta,tb,tc,P,selectedV7176Coherent P,?_,?_⟩
  · unfold diff176
    rw [sa,sb,A,B,sub_zero,zero_sub,← map_neg]
    intro e
    have h : (1 : ℤ) = -1 := inj (add_right_cancel e)
    norm_num at h
  unfold diff176
  rw [tb,tc,A,B,C,zero_sub,sub_self,← map_neg]
  intro e
  have h : (-1 : ℤ) = 0 := inj ((add_right_cancel e).trans (map_zero a₀).symm)
  norm_num at h

def safe176 (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))) (s : Finset (Fin n)) : Prop :=
  ∀ i ∈ s, ∀ j ∈ s, ∀ x u v w z, (x,u,v) ∈ closure (G i) → (x,w,z) ∈ closure (G j) →
    ∀ t ∈ ({α₈,β₈} : Set I), R₇ N₂ (q i) (L₇ u v t) = R₇ N₂ (q j) (L₇ w z t)

def hits176 {d : Fin n → ℕ} (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j)))
    (s : Finset (Fin n)) (x : T₈) : Prop := ∃ j ∈ s, ∃ u v, (x,u,v) ∈ G j

def restrict176 {d : Fin n → ℕ} (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j)))
    (s : Finset (Fin n)) (j : Fin n) := {z | j ∈ s ∧ z ∈ G j}

variable {d : Fin n → ℕ} {q : ∀ j, (N₂) _⦋d j⦌}
  {G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))} {s : Finset (Fin n)}

theorem selectedV7176Prune (h : ∀ U : Finset T₈,
    ∃ S, safe176 d q G S ∧ ∀ x ∈ U, hits176 G S x) :
    ∃ S, safe176 d q G S ∧ ∀ x, hits176 G S x := by
  obtain ⟨U,e⟩ := selectedV7173Sample (hits176 G)
  obtain ⟨S,l,r⟩ := h U
  exact ⟨S,l,e S r⟩

theorem selectedV7176Limit {i : Fin n} {y : T₈ × S₂ (d i) × S₂ (d i)}
    (h : y ∈ closure (restrict176 G s i)) : i ∈ s ∧ y ∈ closure (G i) := by
  refine ⟨?_,closure_mono (show restrict176 G s i ⊆ G i from fun _ e => e.2) h⟩
  by_contra k
  have e : restrict176 G s i = ∅ := Set.eq_empty_of_forall_notMem (fun _ b => k b.1)
  rw [e,closure_empty] at h
  exact h

theorem selectedV7176Glue (a : safe176 d q G s) (b : ∀ x, hits176 G s x) :
    ∃! H : C(I × T₈,X₀), ∀ j x u v, (x,u,v) ∈ closure (restrict176 G s j) →
      ∀ t, H (t,x) = R₇ N₂ (q j) (L₇ u v t) := by
  apply selectedV7167Glue d q (restrict176 G s)
  · intro x
    obtain ⟨j,h,u,v,e⟩ := b x
    exact ⟨j,u,v,h,e⟩
  intro i j x u v w z l r t
  obtain ⟨i₁,i₂⟩ := selectedV7176Limit l
  obtain ⟨j₁,j₂⟩ := selectedV7176Limit r
  have e := a i i₁ j j₁ x u v w z i₂ j₂
  apply subset_closure
  exact (selectedV7168Seam (K := N₂) (q i) (q j) u v w z).mpr
    ⟨e _ (Or.inl rfl),e _ (Or.inr rfl)⟩ t

theorem selectedV7176Observe (a : safe176 d q G s) (b : ∀ x, hits176 G s x)
    {D : Type} (r : D → I) :
    ∃ V : D → C(T₈,X₀), ∀ i j x u v, (x,u,v) ∈ closure (restrict176 G s j) →
      V i x = R₇ N₂ (q j) (L₇ u v (r i)) := by
  obtain ⟨H,e,_⟩ := selectedV7176Glue a b
  exact ⟨fun i => ⟨fun x => H (r i,x),H.continuous.comp
    (continuous_const.prodMk continuous_id)⟩,fun i j x u v h => e j x u v h (r i)⟩

def finite176 (δ ε : Γ₈) : Prop :=
  ∃ (m : ℕ) (D : Fin m → ℕ) (Q : ∀ j, (N₂) _⦋D j⦌)
    (B : ∀ j, Set (T₈ × S₂ (D j) × S₂ (D j))), raw175 δ ε D Q B ∧
    ∀ U : Finset T₈, ∃ S, safe176 D Q B S ∧ ∀ x ∈ U, hits176 B S x

theorem selectedV7176Vote {δ ε : Γ₈} (h : finite176 δ ε) : voted175 δ ε := by
  obtain ⟨m,D,Q,B,⟨_,rim⟩,tests⟩ := h
  obtain ⟨S,a,b⟩ := selectedV7176Prune tests
  refine ⟨m,D,Q,restrict176 B S,⟨?_,?_⟩,?_⟩
  · intro x
    obtain ⟨j,k,u,v,e⟩ := b x
    exact ⟨j,u,v,k,e⟩
  · exact fun j x u v e => rim j x u v e.2
  intro t _
  obtain ⟨V,e⟩ := selectedV7176Observe a b (fun _ : Fin 3 => t)
  exact ⟨V,fun j x u v k => Or.inl ⟨e 0 j x u v (subset_closure k),
    e 1 j x u v (subset_closure k)⟩⟩

theorem selectedV7176Obstruction {δ ε : Γ₈} (h : C₉ δ ≠ C₉ ε)
    (raw : raw175 δ ε d q G) :
    ∃ U : Finset T₈, ∀ S, safe176 d q G S → ∃ x ∈ U, ¬ hits176 G S x := by
  by_contra k
  apply h
  apply (selectedV7171Stage _ _).mp
  apply selectedV7174Patch
  apply selectedV7175Vote.mp
  apply selectedV7176Vote
  refine ⟨n,d,q,G,raw,?_⟩
  intro U
  by_contra bad
  apply k
  refine ⟨U,fun S a => ?_⟩
  by_contra e
  exact bad ⟨S,a,fun x b => Classical.byContradiction (fun z => e ⟨x,b,z⟩)⟩

theorem selectedV7176Chain {δ ε : Γ₈} (p : ℕ → Γ₈) (l : p 0 = δ) (r : p m = ε)
    (h : ∀ i < m, finite176 (p i) (p (i+1))) :
    _root_.Relation.ReflTransGen voted175 δ ε := by
  have aux (j : ℕ) (b : j ≤ m) : _root_.Relation.ReflTransGen voted175 δ (p j) := by
    induction j with
    | zero => rw [l]
    | succ i ih => exact .tail (ih (Nat.le_of_succ_le b)) (selectedV7176Vote (h i b))
  exact r ▸ aux m le_rfl

def join176 (v w : Γ₈) : Prop :=
  ∃ (p : ℕ → Γ₈) (m : ℕ), p 0 = normalized173 v ∧ p m = normalized173 w ∧
    ∀ i < m, finite176 (p i) (p (i+1))

theorem selectedV7176Powers {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (j : join176 v w) :
    spherical173 (sq172 u) ∧ spherical173 (cube172 u) := by
  obtain ⟨p,m,a,b,c⟩ := j
  exact selectedV7175DoubleTriple k h l r (selectedV7176Chain p a b c)

theorem selectedV7176Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∀ v w : Γ₈, track172 γ.symm v → track172 (sq172 γ).symm w → join176 v w) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7175Kernel
  intro γ k
  obtain ⟨v,h⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,l⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨p,m,a,b,c⟩ := data γ k v w h l
  exact ⟨v,w,h,l,selectedV7176Chain p a b c⟩

def test176 (K : SSet.{0}) (F : Δ[n] ⟶ S₆ K) (s : Finset (S₂ n)) : Prop :=
  ∃ a : K _⦋n⦌, ∀ t ∈ s, R₇ K a t = selectedV7128Eval F t

def face176 (K : SSet.{0}) (F : Δ[n+1] ⟶ S₆ K)
    (s : Finset (Fin (n+2) × S₂ n)) : Prop :=
  ∃ b : K _⦋n+1⦌, ∀ t ∈ s, R₇ K b (F₅ t.1 t.2) = selectedV7128Eval F (F₅ t.1 t.2)

theorem selectedV7176Point (K : SSet.{0}) (F : Δ[n] ⟶ S₆ K) :
    ∃ s, test176 K F s → ∀ u, test176 K F u := by
  obtain ⟨s,d₁⟩ := selectedV7175Detector (n := n) K (selectedV7128Eval F)
  refine ⟨s,?_⟩
  rintro ⟨a,h⟩ u
  exact ⟨a,fun t _ => d₁ a h t⟩

theorem selectedV7176Face (K : SSet.{0}) (F : Δ[n+1] ⟶ S₆ K) :
    ∃ s, face176 K F s → ∀ u, face176 K F u := by
  obtain ⟨s,d₁⟩ := selectedV7175Faces (n := n) K (selectedV7128Eval F)
  refine ⟨s,?_⟩
  rintro ⟨a,h⟩ u
  exact ⟨a,fun t _ => d₁ a h t.1 t.2⟩

theorem selectedV7176Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∀ S : (Δ[n+1] ⟶ S₆ K) → Finset (Fin (n+2) × S₂ n),
      ∃ w : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n),
        face176 K w.map (S w.map))
    (test : ∀ y, ∀ S : (Δ[n] ⟶ S₆ K) → Finset (S₂ n),
      ∃ r : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x), val r = y ∧ test176 K r.map (S r.map)) :
    Function.Bijective cmp := by
  apply selectedV7175Compare cl onto eq val cmp nat
  · intro f g e
    choose S h using fun F : Δ[n+1] ⟶ S₆ K => selectedV7176Face (n := n) K F
    obtain ⟨w,l⟩ := lift f g e S
    exact ⟨w,h w.map l⟩
  intro y
  choose S h using fun F : Δ[n] ⟶ S₆ K => selectedV7176Point K F
  obtain ⟨r,k,l⟩ := test y S
  exact ⟨r,k,h r.map l⟩

theorem selectedV7176Restriction {A : SSet.{0}} (i : A ⟶ Δ[n]) (g : A ⟶ K) :
    (∃! f : Δ[n] ⟶ K, i ≫ f = g) ↔
    ∃! F : Δ[n] ⟶ S₆ K, i ≫ F = g ≫ U₆ K ∧ ∀ s, test176 K F s := by
  have comp (f : Δ[n] ⟶ K) (e : i ≫ f = g) : i ≫ (f ≫ U₆ K) = g ≫ U₆ K :=
    (Category.assoc i f (U₆ K)).symm.trans (congrArg (fun a : A ⟶ K => a ≫ U₆ K) e)
  have pass (f : Δ[n] ⟶ K) : ∀ s, test176 K (f ≫ U₆ K) s :=
    (selectedV7175Strict K _).mp ⟨f,rfl,fun y h => selectedV7145Faithful K y f h⟩
  have back (F : Δ[n] ⟶ S₆ K) (e : i ≫ F = g ≫ U₆ K) (h : ∀ s, test176 K F s) :
      ∃ f : Δ[n] ⟶ K, i ≫ f = g ∧ f ≫ U₆ K = F := by
    obtain ⟨f,rfl,_⟩ := (selectedV7175Strict K F).mpr h
    exact ⟨f,selectedV7145Faithful K _ _ ((Category.assoc i f (U₆ K)).trans e),rfl⟩
  constructor
  · rintro ⟨f,e,k⟩
    refine ⟨f ≫ U₆ K,⟨comp f e,pass f⟩,?_⟩
    rintro F ⟨l,h⟩
    obtain ⟨y,b,rfl⟩ := back F l h
    exact congrArg (fun z : Δ[n] ⟶ K => z ≫ U₆ K) (k y b)
  rintro ⟨F,⟨l,h⟩,k⟩
  obtain ⟨f,b,rfl⟩ := back F l h
  exact ⟨f,b,fun y e => selectedV7145Faithful K y f (k _ ⟨comp y e,pass y⟩)⟩

theorem selectedV7176Realize {D : Type} (P : D → G₀) (a : D) :
    ∃ F : D → Γ₈, C₉ (F a) = 0 ∧
      (∀ i, C₉ (F i) = P i - P a) ∧ ∀ i j, C₉ (edge174 F i j) = diff176 P i j := by
  obtain ⟨F,z,h⟩ := (selectedV7175Realize a _).mp (selectedV7176Coherent P)
  refine ⟨F,z,?_,h⟩
  intro i
  have e := h a i
  rw [selectedV7174Edge,z,sub_zero] at e
  exact add_right_cancel e

theorem selectedV7176Detector (D : Fin n → ℕ) (Q : ∀ j, (N₂) _⦋D j⦌)
    (B : ∀ j, Set (T₈ × S₂ (D j) × S₂ (D j))) :
    ∃ U : Finset T₈, ∀ S, safe176 D Q B S →
      ((∀ x ∈ U, hits176 B S x) ↔ ∀ x, hits176 B S x) := by
  obtain ⟨U,h⟩ := selectedV7173Sample (fun S : {s // safe176 D Q B s} => hits176 B S.val)
  exact ⟨U,fun S a => ⟨h ⟨S,a⟩,fun b x _ => b x⟩⟩

theorem selectedV7176Cut (p : ℕ → Γ₈) (bad : C₉ (p 0) ≠ C₉ (p m)) :
    ∃ i < m, C₉ (p i) ≠ C₉ (p (i+1)) := by
  by_contra k
  have aux (j : ℕ) (b : j ≤ m) : C₉ (p 0) = C₉ (p j) := by
    induction j with
    | zero => rfl
    | succ i ih =>
      exact (ih (Nat.le_of_succ_le b)).trans
        (Classical.byContradiction (fun e => k ⟨i,b,e⟩))
  exact bad (aux m le_rfl)

theorem selectedV7176Dichotomy {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    (spherical173 (sq172 u) ∧ spherical173 (cube172 u)) ∨
    ∀ (p : ℕ → Γ₈) (m : ℕ), p 0 = normalized173 v → p m = normalized173 w →
      ∃ i < m, ∀ (n : ℕ) (D : Fin n → ℕ) (Q : ∀ j, (N₂) _⦋D j⦌)
        (B : ∀ j, Set (T₈ × S₂ (D j) × S₂ (D j))), raw175 (p i) (p (i+1)) D Q B →
        ∃ U : Finset T₈, ∀ S, safe176 D Q B S → ∃ x ∈ U, ¬ hits176 B S x := by
  by_cases e : stage171 v w
  · exact Or.inl ((selectedV7174Collision k h l r).mp e)
  right
  intro p m a b
  have bad : C₉ (p 0) ≠ C₉ (p m) := by
    rw [a,b]
    unfold normalized173
    rw [selectedV7159Add,selectedV7159Add]
    exact fun z => e ((selectedV7171Stage _ _).mpr (add_right_cancel z))
  obtain ⟨i,t,f⟩ := selectedV7176Cut p bad
  exact ⟨i,t,fun _ _ _ _ raw => selectedV7176Obstruction f raw⟩

#print axioms selectedV7176Coherent
#print axioms selectedV7176Change
#print axioms selectedV7176Orbit
#print axioms selectedV7176Prune
#print axioms selectedV7176Limit
#print axioms selectedV7176Glue
#print axioms selectedV7176Observe
#print axioms selectedV7176Vote
#print axioms selectedV7176Obstruction
#print axioms selectedV7176Chain
#print axioms selectedV7176Powers
#print axioms selectedV7176Kernel
#print axioms selectedV7176Point
#print axioms selectedV7176Face
#print axioms selectedV7176Compare
#print axioms selectedV7176Restriction
#print axioms selectedV7176Realize
#print axioms selectedV7176Detector
#print axioms selectedV7176Cut
#print axioms selectedV7176Dichotomy
end
end KUOS.Architecture.QiC60KanV7176
