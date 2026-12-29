import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_191
import KUOS.Architecture.DependentOriginationEtaV139

/-! Limit carriers, boundary collapse and finite compression of local interpolations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7192
open KUOS.Architecture.QiC60KanV7191
open KUOS.Architecture.QiC60KanV7190
open KUOS.Architecture.QiC60KanV7189
open KUOS.Architecture.QiC60KanV7188
open KUOS.Architecture.QiC60KanV7187
open KUOS.Architecture.QiC60KanV7186
open KUOS.Architecture.QiC60KanV7185
open KUOS.Architecture.QiC60KanV7184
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



open KUOS.Architecture.MandalaInclusionV1

theorem selectedV7192Limit (x : T₈) :
    stable179 P x ↔ compatible181 P Set.univ x := by
  have h : inside181 P Set.univ P := fun y =>
    ⟨P.idx y,data181 P (P.idx y) y,subset_closure ⟨Set.mem_univ _,rfl,rfl⟩,fun _ _ => rfl⟩
  exact ⟨selectedV7181Necessary P _ (fun _ _ _ _ _ => rfl),
    selectedV7181Sufficient P _ h⟩

def blocked192 (δ ε : Γ₈) (x : T₈) : Prop := ∀ Q : Plan178 δ ε, ¬ stable179 Q x

theorem selectedV7192Point (δ ε : Γ₈) (x : T₈) :
    blocked192 δ ε x ↔ ∀ Q : Plan178 δ ε, ∃ i j u v,
      (x,u) ∈ closure (raw181 Q Set.univ i) ∧ (x,v) ∈ closure (raw181 Q Set.univ j) ∧
      ∃ b, ∃ t ∈ times, R₇ N₂ (Q.cell i) (value181 Q i b t u) ≠
        R₇ N₂ (Q.cell j) (value181 Q j b t v) := by
  unfold blocked192
  simp only [selectedV7192Limit,compatible181]
  push Not
  rfl

theorem selectedV7192Thin (δ ε : Γ₈) :
    Dense {x | ¬ blocked192 δ ε x} ∧
      Disjoint {x | blocked192 δ ε x} (diag187 δ ε) := by
  obtain ⟨Q,d,m,_⟩ := selectedV7187Generate δ ε
  have a : bulk182 Q ⊆ {x | ¬ blocked192 δ ε x} :=
    fun x e f => f Q (interior_subset (s := {y | stable179 Q y}) e)
  exact ⟨d.mono a,Set.disjoint_left.mpr fun _ h k => a (m k) h⟩

/-- A pivot chosen directly from the left endpoint. -/
def anchor192 : Plan178 δ ε :=
  ⟨P.size,P.dim,P.cell,P.idx,P.left,P.right,P.left,P.ends,by
    intro j x e m
    obtain ⟨l,r⟩ := P.rim j x e m
    exact ⟨rfl,r.trans l.symm⟩⟩

theorem selectedV7192Anchor (j : Fin P.size) (x : T₈) (u : Triple j)
    (h : (x,u) ∈ closure (raw181 (anchor192 P) Set.univ j)) : u.2.2 = u.1 := by
  have c := isClosed_eq
    (show Continuous (fun z : T₈ × Triple j => z.2.2.2) by fun_prop)
    (show Continuous (fun z : T₈ × Triple j => z.2.1) by fun_prop)
  refine closure_minimal ?_ c h
  rintro ⟨y,v⟩ ⟨_,_,e⟩
  change v = data181 (anchor192 P) j y at e
  subst v
  rfl

def fan192 (x : T₈) (f : I → X₀) : Prop :=
  ∀ j (u : Triple j), (x,u) ∈ closure (raw181 (anchor192 P) Set.univ j) →
    ∀ t, R₇ N₂ (P.cell j) (L₇ u.2.1 u.1 t) = f t

theorem selectedV7192Fan (x : T₈) :
    stable179 (anchor192 P) x ↔ ∃ f, fan192 P x f := by
  constructor
  · intro s
    refine ⟨fun t => obs181 (anchor192 P) false t x,?_⟩
    intro j u h
    have a (t : I) (m : t ∈ times) :
        R₇ N₂ (P.cell j) (L₇ u.2.1 u.1 t) = obs181 (anchor192 P) false t x := by
      have k := selectedV7181Limit (anchor192 P) Set.univ (Q := anchor192 P)
        (fun _ _ _ _ _ => rfl) s j u h false t m
      change R₇ N₂ (P.cell j) (L₇ u.2.1 u.2.2 t) = _ at k
      rw [selectedV7192Anchor P j x u h] at k
      exact k
    unfold obs181 value181
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨a α₈ (by simp),a β₈ (by simp)⟩
  rintro ⟨f,k⟩
  apply (selectedV7192Limit _ _).mpr
  intro i j u v l r b t _
  change R₇ N₂ (P.cell i) (L₇ (if b then u.1 else u.2.1) u.2.2 t) =
    R₇ N₂ (P.cell j) (L₇ (if b then v.1 else v.2.1) v.2.2 t)
  rw [selectedV7192Anchor P i x u l,selectedV7192Anchor P j x v r]
  cases b
  · exact (k i u l t).trans (k j v r t).symm
  change R₇ N₂ (P.cell i) (L₇ u.1 u.1 t) = R₇ N₂ (P.cell j) (L₇ v.1 v.1 t)
  rw [selectedV7147Fixed,selectedV7147Fixed]
  exact (selectedV7181Ends (anchor192 P) Set.univ i x u l).1.trans
    (selectedV7181Ends (anchor192 P) Set.univ j x v r).1.symm

theorem selectedV7192Rim (x : T₈) (m : x ∈ b₉) :
    stable179 (anchor192 P) x ↔ fan192 P x (fun _ => e₈ δ x) := by
  refine ⟨fun s => ?_,fun h => (selectedV7192Fan P x).mpr ⟨_,h⟩⟩
  obtain ⟨f,k⟩ := (selectedV7192Fan P x).mp s
  intro j u h t
  have a := k (P.idx x) (data181 (anchor192 P) (P.idx x) x)
    (subset_closure ⟨Set.mem_univ _,rfl,rfl⟩) t
  exact (k j u h t).trans (a.symm.trans (selectedV7185Rim (anchor192 P) x m false t))

/-- Only the joint support must be fixed by r. The original lifts need not be equal. -/
def folds192 (q : N₂ _⦋m⦌) (u v : S₂ m) : Prop :=
  ∃ (k : ℕ) (p : N₂ _⦋k⦌) (r : ⦋m⦌ ⟶ ⦋m⦌) (f : ⦋m⦌ ⟶ ⦋k⦌),
    M₂ r u = u ∧ M₂ r v = v ∧ (N₂).map r.op q = (N₂).map f.op p ∧ M₂ f u = M₂ f v

theorem selectedV7192Fold (q : N₂ _⦋m⦌) (u v : S₂ m) (h : folds192 q u v) (t : I) :
    R₇ N₂ q (L₇ u v t) = R₇ N₂ q v := by
  obtain ⟨k,p,r,f,a,b,e,l⟩ := h
  have d : M₂ r (L₇ u v t) = L₇ u v t := by rw [selectedV7147Affine,a,b]
  calc
    _ = R₇ N₂ ((N₂).map r.op q) (L₇ u v t) := by rw [selectedV7143Unit,d]
    _ = R₇ N₂ ((N₂).map r.op q) v := by
      rw [e,selectedV7143Unit,selectedV7143Unit,selectedV7147Affine,l,selectedV7147Fixed]
    _ = _ := by rw [selectedV7143Unit,b]

theorem selectedV7192Exclude (x : T₈)
    (h : ∀ j (u : Triple j), (x,u) ∈ closure (raw181 (anchor192 P) Set.univ j) →
      folds192 (P.cell j) u.2.1 u.1) : ¬ blocked192 δ ε x := by
  intro z
  apply z (anchor192 P)
  refine (selectedV7192Fan P x).mpr ⟨fun _ => e₈ δ x,?_⟩
  intro j u l t
  exact (selectedV7192Fold _ _ _ (h j u l) t).trans
    (selectedV7181Ends (anchor192 P) Set.univ j x u l).1

theorem selectedV7192Extend (Q : Plan178 δ ε) (D : Set T₈) (d : Dense D)
    (x : T₈) (a : stable179 P x) (c : stable179 Q x) (b : Bool) (t : I) (m : t ∈ times)
    (h : ∀ᶠ y in 𝓝 x, y ∈ D → obs181 P b t y = obs181 Q b t y) :
    obs181 P b t x = obs181 Q b t x := by
  obtain ⟨j,u,l⟩ := selectedV7181Cover P D d x
  exact (selectedV7181Limit P D (fun _ _ _ _ _ => rfl) a j u l b t m).symm.trans
    (selectedV7185Limit P D c j u l b t m h)

variable (A : T₈ → Plan178 δ ε) (U : T₈ → Set T₈)

/-- Dense tests may depend on both charts and the observation. -/
def overlap192 : Prop :=
  ∀ i j b, ∀ t ∈ times, ∃ D : Set T₈, Dense D ∧
    ∀ y ∈ D, y ∈ U i → y ∈ U j → y ∉ b₉ → obs181 (A i) b t y = obs181 (A j) b t y

theorem selectedV7192Shrink (w : ∀ x, U x ∈ 𝓝 x) :
    ∃ (k : ℕ) (a : Fin k → T₈) (p : T₈ → Fin k),
      ∀ x i, active190 p Set.univ x i → x ∈ U (a i) := by
  choose C m s c using fun x => local_compact_nhds (w x)
  obtain ⟨F,h⟩ := isCompact_univ.elim_finite_subcover (fun x => interior (C x))
    (fun _ => isOpen_interior) (fun x _ =>
      Set.mem_iUnion.mpr ⟨x,mem_interior_iff_mem_nhds.mpr (m x)⟩)
  let e := (Fintype.equivFin ↥F).symm
  let a := fun i => (e i).val
  have v (y : T₈) : ∃ i, y ∈ C (a i) := by
    obtain ⟨z,r⟩ := Set.mem_iUnion.mp (h (Set.mem_univ y))
    obtain ⟨l,b⟩ := Set.mem_iUnion.mp r
    refine ⟨e.symm ⟨z,l⟩,?_⟩
    unfold a
    rw [e.apply_symm_apply]
    exact interior_subset b
  choose p g using v
  refine ⟨_,a,p,?_⟩
  intro x i l
  apply s (a i)
  refine closure_minimal ?_ (c (a i)).isClosed l
  rintro y ⟨_,rfl⟩
  exact g y

theorem selectedV7192Compress (o : ∀ i, IsOpen (U i)) (m : ∀ i, i ∈ U i)
    (s : ∀ i, ∀ x ∈ U i, stable179 (A i) x) (h : overlap192 A U) :
    ∃ (k : ℕ) (a : Fin k → T₈) (V : T₈ → Set T₈), (∀ x, V x ∈ 𝓝 x) ∧
      finite191 (fun i => A (a i)) V := by
  obtain ⟨k,a,p,r⟩ := selectedV7192Shrink U (fun i => (o i).mem_nhds (m i))
  let B := fun i => A (a i)
  have g (x : T₈) : regular190 B p Set.univ x ∧ aligned190 B p Set.univ x := by
    refine ⟨fun i l => s _ _ (r x i l),?_⟩
    intro i j l q b
    apply (selectedV7190Carrier _ _ _ _).mpr
    intro t u
    obtain ⟨D,d,f⟩ := h (a i) (a j) b t u
    have v := r x i l
    have z := r x j q
    refine selectedV7192Extend (A (a i)) (A (a j)) D d x (s _ _ v) (s _ _ z) b t u ?_
    apply Filter.eventually_of_mem ((o _).inter (o _) |>.mem_nhds
      (show x ∈ U (a i) ∩ U (a j) from ⟨v,z⟩))
    intro y e n
    by_cases w : y ∈ b₉
    · exact (selectedV7185Rim _ y w b t).trans (selectedV7185Rim _ y w b t).symm
    exact f y n e.1 e.2 w
  obtain ⟨V,w,b⟩ := (selectedV7191Exact B p).mp g
  exact ⟨k,a,V,w,fun _ => ⟨p,fun x _ y _ => b x y⟩⟩

def local192 (δ ε : Γ₈) : Prop :=
  ∃ (B : T₈ → Plan178 δ ε) (W : T₈ → Set T₈), (∀ i, IsOpen (W i)) ∧
    (∀ i, i ∈ W i) ∧ (∀ i, ∀ x ∈ W i, compatible181 (B i) Set.univ x) ∧ overlap192 B W

theorem selectedV7192Finite (h : local192 δ ε) :
    ∃ (k : ℕ) (B : Fin k → Plan178 δ ε) (V : T₈ → Set T₈),
      (∀ x, V x ∈ 𝓝 x) ∧ finite191 B V := by
  obtain ⟨B,W,o,m,s,l⟩ := h
  obtain ⟨k,a,V,w,c⟩ := selectedV7192Compress B W o m
    (fun i x e => (selectedV7192Limit _ _).mpr (s i x e)) l
  exact ⟨k,fun i => B (a i),V,w,c⟩

theorem selectedV7192Descent (h : local192 δ ε) :
    ∃ B : Plan178 δ ε, good178 B ∧ ∀ x : T₈,
      (∀ u v : fibre182 B Set.univ x, ∃ g ∈ group182 B Set.univ x, g u = v) ∧
      ∀ p : Panels (fun _ => fibre182 B Set.univ x),
        ∃! a : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) a =
          (fun f c k => read182 B Set.univ x (p f c k)) := by
  obtain ⟨_,B,V,w,c⟩ := selectedV7192Finite h
  exact selectedV7191Descent B V w c

theorem selectedV7192Exact : local192 δ ε ↔ ∃ Q : Plan178 δ ε, good178 Q := by
  constructor
  · intro h
    obtain ⟨B,g,_⟩ := selectedV7192Descent h
    exact ⟨B,g⟩
  rintro ⟨Q,g⟩
  exact ⟨fun _ => Q,fun _ => Set.univ,fun _ => isOpen_univ,fun _ => Set.mem_univ _,
    fun _ x _ => (selectedV7192Limit Q x).mp ((selectedV7179Local Q).mp g x),
    fun _ _ _ _ _ => ⟨Set.univ,dense_univ,fun _ _ _ _ _ => rfl⟩⟩

theorem selectedV7192Stop (F : Finset T₈) (h : ∀ x ∈ F, ¬ blocked192 δ ε x) :
    ∃ T : Plan178 δ ε → Plan178 δ ε,
      (∀ Q, (missed191 F Q).Nonempty → missed191 F (T Q) ⊂ missed191 F Q) ∧
      NoTrap T {Q | missed191 F Q = ∅} ∧
      ∀ Q, ∃ k ≤ (missed191 F Q).card, missed191 F (T^[k] Q) = ∅ := by
  apply selectedV7191Stop F
  intro x m
  by_contra l
  exact h x m (fun Q s => l ⟨Q,s⟩)

local notation "zΓ" => (Path.refl z₀ : Γ₈)

theorem selectedV7192Escape :
    ∃ B : ℕ → Plan178 zΓ zΓ, (∀ i, IsOpen {x | stable179 (B i) x}) ∧
      (∀ F : Finset T₈, ∃ i, ∀ x ∈ F, stable179 (B i) x) ∧
      ∀ L : Finset ℕ, ∃ F : Finset T₈, ∀ i ∈ L, ∃ x ∈ F, ¬ stable179 (B i) x := by
  obtain ⟨f,j,b⟩ := selectedV7180Interior
  choose B h using fun i => selectedV7180Spike (f i) (b i)
  refine ⟨B,?_,?_,?_⟩
  · intro i
    have e : {x | stable179 (B i) x} = ({f i} : Set T₈)ᶜ := Set.ext (h i)
    rw [e]
    exact isClosed_singleton.isOpen_compl
  · intro F
    by_contra n
    push Not at n
    have sub : Set.range f ⊆ (F : Set T₈) := by
      rintro _ ⟨i,rfl⟩
      obtain ⟨y,m,l⟩ := n i
      have q : y = f i := Classical.byContradiction fun a => l ((h i y).mpr a)
      exact q ▸ m
    exact (Set.infinite_range_of_injective j) (F.finite_toSet.subset sub)
  intro L
  exact ⟨L.image f,fun i m => ⟨f i,Finset.mem_image_of_mem f m,fun s => (h i _).mp s rfl⟩⟩

def cover192 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ v w : Γ₈, track172 γ.symm v ∧
    track172 (sq172 γ).symm w ∧ local192 (normalized173 v) (normalized173 w)

theorem selectedV7192Uniform : cover192 ↔ uniform191 := by
  constructor
  · intro h γ c
    obtain ⟨v,w,l,r,b⟩ := h γ c
    obtain ⟨k,B,V,m,f⟩ := selectedV7192Finite b
    exact ⟨v,w,k,B,V,l,r,m,f⟩
  intro h γ c
  obtain ⟨v,w,k,B,V,l,r,m,f⟩ := h γ c
  obtain ⟨Q,g,_⟩ := selectedV7191Descent B V m f
  exact ⟨v,w,l,r,selectedV7192Exact.mpr ⟨Q,g⟩⟩

theorem selectedV7192Kernel (h : cover192) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7191Kernel (selectedV7192Uniform.mp h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7192Milnor (h : cover192) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ ∧
      ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7188Comparison (selectedV7189Repair
    (selectedV7190Regenerate (selectedV7191Renew (selectedV7192Uniform.mp h))))

/-- A single challenger at a time suffices for uniqueness. -/
theorem selectedV7192Higher (K : SSet.{0}) {Z : SSet.{0}} (i : Z ⟶ Δ[n]) (g : Z ⟶ K) :
    (∃! f : Δ[n] ⟶ K, i ≫ f = g) ↔
      ∃ F : Δ[n] ⟶ S₆ K, i ≫ F = g ≫ U₆ K ∧ (∀ T, test176 K F T) ∧
        ∀ H : Δ[n] ⟶ S₆ K, i ≫ H = g ≫ U₆ K → H ≠ F → ∃ S, ¬ test176 K H S := by
  rw [selectedV7176Restriction i g]
  constructor
  · rintro ⟨F,⟨e,t⟩,u⟩
    refine ⟨F,e,t,?_⟩
    intro H a h
    by_contra k
    push Not at k
    exact h (u H ⟨a,k⟩)
  rintro ⟨F,e,t,u⟩
  refine ⟨F,⟨e,t⟩,?_⟩
  rintro H ⟨a,b⟩
  by_contra h
  obtain ⟨S,l⟩ := u H a h
  exact l (b S)

section Apex
local notation "bd" => selectedV7120D
local notation "ac" => selectedV7120Act
variable (q : D₂ m) (a i j k : Fin (m+1))

def edge192 : ℤ := q.val.1 0 i - q.val.1 0 a + bd (q.val.2 0 a i)
def face192 : ℤ × ℤ :=
  ac (-(q.val.1 0 a)) (q.val.2 0 a i + q.val.2 0 i j - q.val.2 0 a j)

theorem selectedV7192Tail (l : a ≤ i) (h : i ≤ j) :
    edge192 q a i = q.val.1 a i ∧ face192 q a i j = q.val.2 a i j := by
  have e := q.property.2.2.1 0 a i (Fin.zero_le _) l
  have f := q.property.2.2.2 0 a i j (Fin.zero_le _) l h
  unfold SelectedV7120Triangle at e
  unfold SelectedV7120Tetra at f
  unfold edge192 face192
  exact ⟨by omega,by rw [f,add_sub_cancel_right,selectedV7166Invert]⟩

theorem selectedV7192Triangle (h : i ≤ j) :
    edge192 q a j - edge192 q a i + bd (face192 q a i j) = q.val.1 i j := by
  have e := q.property.2.2.1 0 i j (Fin.zero_le _) h
  unfold SelectedV7120Triangle at e
  unfold edge192 face192
  rw [(selectedV7120Crossed _ _ 0).1,map_sub,map_add]
  omega

theorem selectedV7192Tetra (h : i ≤ j) (l : j ≤ k) :
    ac (-(edge192 q a i)) (face192 q a i j + face192 q a j k - face192 q a i k) =
      q.val.2 i j k := by
  have e := q.property.2.2.2 0 i j k (Fin.zero_le _) h l
  unfold SelectedV7120Tetra at e
  have d : face192 q a i j + face192 q a j k =
      ac (edge192 q a i) (q.val.2 i j k) + face192 q a i k := by
    have z : ac (edge192 q a i) (q.val.2 i j k) =
        ac (-(q.val.1 0 a)) (ac (q.val.1 0 i) (q.val.2 i j k)) := by
      unfold edge192
      rw [(selectedV7120Action _ _ _ 0).2.1,(selectedV7120Crossed 0 _ _).2,
        add_sub_cancel_left,← (selectedV7120Action _ _ _ 0).2.1,show q.val.1 0 i - q.val.1 0 a = -(q.val.1 0 a) + q.val.1 0 i by abel]
    unfold face192
    rw [z,← (selectedV7120Action _ 0 _ _).2.2,← (selectedV7120Action _ 0 _ _).2.2]
    congr 1
    rw [show ac (q.val.1 0 i) (q.val.2 i j k) =
      q.val.2 0 i j + q.val.2 0 j k - q.val.2 0 i k by rw [e,add_sub_cancel_right]]
    abel
  rw [d,add_sub_cancel_right,selectedV7166Invert]

theorem selectedV7192Apex :
    ∃ w : D₂ (m+1),
      (∀ i j : Fin (m+1), w.val.1 i.succ j.succ = q.val.1 i j) ∧
      (∀ i j k : Fin (m+1), w.val.2 i.succ j.succ k.succ = q.val.2 i j k) ∧
      ∀ i j : Fin (m+1), a ≤ i → i ≤ j →
        w.val.1 0 i.succ = q.val.1 a i ∧ w.val.2 0 i.succ j.succ = q.val.2 a i j := by
  let g : Fin (m+1+1) → ℤ := Fin.cases 0 (edge192 q a)
  let b : Fin (m+1+1) → Fin (m+1+1) → ℤ × ℤ :=
    Fin.cases (fun _ => 0) (fun i => Fin.cases 0 (face192 q a i))
  have dg (r) : b r r = 0 := by
    cases r using Fin.cases with
    | zero => rfl
    | succ i =>
      change face192 q a i i = 0
      unfold face192
      rw [q.property.2.1 0 i i (.inr le_rfl),add_zero,sub_self]
      unfold selectedV7120Act
      split <;> rfl
  obtain ⟨w,e,t⟩ := selectedV7166Build g b dg
  refine ⟨w,?_,?_,?_⟩
  · intro i j
    rcases le_total i j with h|h
    · rw [e _ _ (Fin.succ_le_succ_iff.mpr h)]
      exact selectedV7192Triangle q a i j h
    rw [w.property.1 _ _ (Fin.succ_le_succ_iff.mpr h),q.property.1 _ _ h]
  · intro i j k
    rcases le_total i j with h|h
    · rcases le_total j k with l|l
      · rw [t _ _ _ (Fin.succ_le_succ_iff.mpr h) (Fin.succ_le_succ_iff.mpr l)]
        exact selectedV7192Tetra q a i j k h l
      rw [w.property.2.1 _ _ _ (.inr (Fin.succ_le_succ_iff.mpr l)),q.property.2.1 _ _ _ (.inr l)]
    rw [w.property.2.1 _ _ _ (.inl (Fin.succ_le_succ_iff.mpr h)),q.property.2.1 _ _ _ (.inl h)]
  intro i j h l
  rw [e _ _ (Fin.zero_le _),t _ _ _ (Fin.zero_le _) (Fin.succ_le_succ_iff.mpr l)]
  change edge192 q a i - 0 + bd 0 = _ ∧ ac (-(0 : ℤ)) (0 + face192 q a i j - 0) = _
  rw [sub_zero,map_zero,add_zero,neg_zero,zero_add,sub_zero,(selectedV7120Action 0 0 _ 0).1]
  exact selectedV7192Tail q a i j h l

end Apex

theorem selectedV7192Wedge (q : N₂ _⦋m⦌) (r : N₂ _⦋n⦌) :
    ∃ (w : N₂ _⦋m+n+1⦌) (f : ⦋m⦌ ⟶ ⦋m+n+1⦌) (g : ⦋n⦌ ⟶ ⦋m+n+1⦌),
      (N₂).map f.op w = q ∧ (N₂).map g.op w = r ∧
      f 0 = g 0 := by
  let A := Fin (m+n+1+1)
  let l : Fin (m+1) →o A :=
    ⟨fun i => ⟨i.val,by omega⟩,fun _ _ h => h⟩
  let p : Fin (n+1) →o A :=
    ⟨fun i => if i = 0 then 0 else ⟨m+1+i.val,by omega⟩,by
      intro i j h
      change (if i = 0 then (0 : A) else ⟨m+1+i.val,by omega⟩) ≤
        (if j = 0 then (0 : A) else ⟨m+1+j.val,by omega⟩)
      by_cases z : i = 0
      · rw [if_pos z]
        exact Fin.zero_le _
      have u : j ≠ 0 := fun e => z (le_antisymm (h.trans (le_of_eq e)) (Fin.zero_le _))
      rw [if_neg z,if_neg u]
      exact Nat.add_le_add_left h _⟩
  let L := fun i : A => if h : i.val < m+1 then (⟨i.val,h⟩ : Fin (m+1)) else 0
  let R := fun i : A => (⟨i.val - (m+1),by unfold A at i; omega⟩ : Fin (n+1))
  have ll (i) : L (l i) = i := by
    apply Fin.ext
    change (if h : i.val < m+1 then (⟨i.val,h⟩ : Fin (m+1)) else 0).val = i.val
    rw [dif_pos i.isLt]
  have lr (i) : L (p i) = 0 := by
    by_cases h : i = 0
    · subst i
      exact ll 0
    change L (if i = 0 then 0 else ⟨m+1+i.val,by omega⟩) = _
    rw [if_neg h]
    exact dif_neg (show ¬ m+1+i.val < m+1 by omega)
  have rl (i) : R (l i) = 0 := by
    apply Fin.ext
    change i.val - (m+1) = 0
    omega
  have rr (i) : R (p i) = i := by
    by_cases h : i = 0
    · subst i
      exact rl 0
    change R (if i = 0 then 0 else ⟨m+1+i.val,by omega⟩) = _
    rw [if_neg h]
    apply Fin.ext
    change m+1+i.val - (m+1) = i.val
    omega
  let Q : D₂ m := q
  let T : D₂ n := r
  let a := fun i => Q.val.1 0 (L i) + T.val.1 0 (R i)
  let b := fun i j => Q.val.2 0 (L i) (L j) + T.val.2 0 (R i) (R j)
  have diag (i) : b i i = 0 := by
    unfold b
    rw [Q.property.2.1 _ _ _ (.inr le_rfl),T.property.2.1 _ _ _ (.inr le_rfl),add_zero]
  obtain ⟨w,e,t⟩ := selectedV7166Build a b diag
  refine ⟨w,SimplexCategory.Hom.mk l,SimplexCategory.Hom.mk p,?_,?_,?_⟩
  · apply selectedV7166Restrict a b w e t Q l
    · intro i
      simp only [a,ll,rl,T.property.1 0 0 le_rfl,add_zero]
    intro i j
    simp only [b,ll,rl,T.property.2.1 0 0 0 (.inr le_rfl),add_zero]
  · apply selectedV7166Restrict a b w e t T p
    · intro i
      simp only [a,lr,rr,Q.property.1 0 0 le_rfl,zero_add]
    intro i j
    simp only [b,lr,rr,Q.property.2.1 0 0 0 (.inr le_rfl),zero_add]
  rfl


#print axioms selectedV7192Limit
#print axioms selectedV7192Point
#print axioms selectedV7192Thin
#print axioms selectedV7192Anchor
#print axioms selectedV7192Fan
#print axioms selectedV7192Rim
#print axioms selectedV7192Fold
#print axioms selectedV7192Exclude
#print axioms selectedV7192Extend
#print axioms selectedV7192Shrink
#print axioms selectedV7192Compress
#print axioms selectedV7192Finite
#print axioms selectedV7192Descent
#print axioms selectedV7192Exact
#print axioms selectedV7192Stop
#print axioms selectedV7192Escape
#print axioms selectedV7192Uniform
#print axioms selectedV7192Kernel
#print axioms selectedV7192Milnor
#print axioms selectedV7192Higher
#print axioms selectedV7192Tail
#print axioms selectedV7192Triangle
#print axioms selectedV7192Tetra
#print axioms selectedV7192Apex
#print axioms selectedV7192Wedge
end
end KUOS.Architecture.QiC60KanV7192
