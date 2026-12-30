import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_199
import KUOS.Architecture.DependentOriginationEtaV139

/-! Finite support of stabilized charts and adaptive separation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7199
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7197
open KUOS.Architecture.QiC60KanV7196
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7194
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7192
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

open Filter

open TopologicalSpace



abbrev Cell200 := Σ d : ℕ, N₂ _⦋d⦌
def cell200 (x : T₈) : Cell200 := ⟨P.dim (P.idx x),P.cell (P.idx x)⟩

def local200 (x : T₈) (c : Cell200) (B : Plan178 δ ε) : Prop :=
  ∃ u v w : S₂ c.1, (R₇ N₂ c.2 u = e₈ δ x ∧ R₇ N₂ c.2 v = e₈ ε x) ∧
    (x ∈ b₉ → u = w ∧ v = w) ∧
    ∀ (b : Bool) (t : I), R₇ N₂ c.2 (L₇ (if b then u else v) w t) = obs181 B b t x

theorem selectedV7200Cell (x : T₈) : local200 x (cell200 P x) P :=
  ⟨P.left (P.idx x) x,P.right (P.idx x) x,P.pivot (P.idx x) x,P.ends _ x rfl,P.rim _ x rfl,fun _ _ => rfl⟩

theorem selectedV7200Assemble (B : T₈ → Plan178 δ ε)
    (f : (Set.range (fun x => cell200 (B x) x)).Finite) :
    ∃ Q : Plan178 δ ε, ∀ x b t, obs181 Q b t x = obs181 (B x) b t x := by
  let C := Set.range (fun x => cell200 (B x) x)
  letI : Fintype C := f.fintype
  let E := Fintype.equivFin C
  let c := fun i => (E.symm i).val
  let J := fun x : T₈ => E ⟨cell200 (B x) x, x, rfl⟩
  have a (x : T₈) : local200 x (c (J x)) (B x) := by
    unfold c J
    rw [Equiv.symm_apply_apply]
    exact selectedV7200Cell (B x) x
  have pick (i : Fin (Fintype.card C)) (x : T₈) :
      ∃ u v w : S₂ (c i).1, J x = i →
        (R₇ N₂ (c i).2 u = e₈ δ x ∧ R₇ N₂ (c i).2 v = e₈ ε x) ∧
        (x ∈ b₉ → u = w ∧ v = w) ∧
        ∀ (b : Bool) (t : I), R₇ N₂ (c i).2 (L₇ (if b then u else v) w t) =
          obs181 (B x) b t x := by
    by_cases e : J x = i
    · subst i
      obtain ⟨u,v,w,h⟩ := a x
      exact ⟨u,v,w,fun _ => h⟩
    exact ⟨V₅ 0,V₅ 0,V₅ 0,fun h => False.elim (e h)⟩
  choose U V W H using pick
  exact ⟨⟨_,fun i => (c i).1,fun i => (c i).2,J,U,V,W,
    fun i x e => (H i x e).1,fun i x e => (H i x e).2.1⟩,
    fun x => (H _ x rfl).2.2⟩

def support200 (A : ℕ → Plan178 δ ε) (s : ℕ → T₈) : Prop :=
  (Set.range (fun j => cell200 (A (j+1)) (s j))).Finite

theorem selectedV7200Range :
    (Set.range (cell200 P)).Finite := by
  apply (Set.finite_range (fun i : Fin P.size => (⟨P.dim i,P.cell i⟩ : Cell200))).subset
  rintro _ ⟨x,rfl⟩
  exact ⟨P.idx x,rfl⟩

theorem selectedV7200Template (A : ℕ → Plan178 δ ε) (s : ℕ → T₈)
    (f : support200 A s)
    (k : ∀ j, ∀ᶠ n in atTop, ∀ b t, obs181 (A n) b t (s j) = obs181 (A (j+1)) b t (s j))
    (r : ∀ x ∈ b₉, ∀ n b t, obs181 (A n) b t x = obs181 (A 0) b t x) :
    ∃ Q : Plan178 δ ε, trace199 Q (sample199 s) A := by
  let B := fun x : T₈ => if h : x ∈ Set.range s then A (h.choose+1) else A 0
  have g : (Set.range (fun x => cell200 (B x) x)).Finite := by
    apply (Set.Finite.union (show (Set.range (fun j => cell200 (A (j+1)) (s j))).Finite from f)
      (selectedV7200Range (A 0))).subset
    rintro _ ⟨x,rfl⟩
    by_cases h : x ∈ Set.range s
    · left
      refine ⟨h.choose,?_⟩
      simp only [B,dif_pos h,h.choose_spec]
    right
    exact ⟨x,by simp only [B,dif_neg h]⟩
  obtain ⟨Q,e⟩ := selectedV7200Assemble B g
  refine ⟨Q,?_⟩
  intro x l
  by_cases h : x ∈ Set.range s
  · have t := k h.choose
    rw [h.choose_spec] at t
    filter_upwards [t] with n a
    intro b u _
    rw [e,show B x = A (h.choose+1) from dif_pos h]
    exact a b u
  exact Eventually.of_forall fun n b t _ => by
    rw [e,show B x = A 0 from dif_neg h]
    exact r x (l.resolve_right h) n b t

theorem selectedV7200Invariant (h : saturated197 P) (D : Set T₈)
    (d : Dense D) (r : b₉ ⊆ D) (x : T₈) :
    gap199 P D x ↔ gap199 P Set.univ x := by
  unfold gap199
  simp only [h D d r]

theorem selectedV7200Vanish (h : saturated197 P) (D : Set T₈)
    (d : Dense D) (r : b₉ ⊆ D) (x : T₈) :
    ¬ gap199 P D x ↔ stable179 P x := by
  rw [selectedV7200Invariant P h D d r,selectedV7199Gap,not_not,selectedV7192Limit]

theorem selectedV7200Dense (h : saturated197 P) (m : ∀ x ∈ b₉, stable179 P x)
    (D : Set T₈) (d : Dense D) (r : b₉ ⊆ D) :
    Dense {x | ¬ gap199 P D x} :=
  (selectedV7198Baire P h m).mono fun x a => (selectedV7200Vanish P h D d r x).mpr a


def menu200 (γ : Γ₈) : Prop :=
  ∃ (v w : Γ₈) (k : ℕ) (B : Fin k → Plan178 (normalized173 v) (normalized173 w)),
    track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
    ∀ F : Finset T₈, ∃ i, ready197 v w F (B i)

theorem selectedV7200Exclude {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    {k : ℕ} (B : Fin k → Plan178 (normalized173 v) (normalized173 w))
    (F : Finset T₈) (h : ∀ i, ready197 v w F (B i)) :
    ∃ G : Finset T₈, F ⊆ G ∧ ∀ i, ∃ x ∈ G, x ∉ F ∧ gap199 (B i) Set.univ x ∧
      ¬ ready197 v w G (B i) := by
  choose p a using fun i => selectedV7199Escape e l r F (B i) (h i)
  refine ⟨F ∪ Finset.univ.image p,Finset.subset_union_left,?_⟩
  intro i
  have m : p i ∈ F ∪ Finset.univ.image p :=
    Finset.mem_union_right _ (Finset.mem_image_of_mem p (Finset.mem_univ i))
  refine ⟨p i,m,(a i).1,(a i).2.2,fun b => ?_⟩
  exact (selectedV7200Vanish (B i) b.1 _ dense_univ (Set.subset_univ _) _).mpr
    (b.2 _ (Or.inr m)) (a i).2.2

theorem selectedV7200Menu (γ : Γ₈) : menu200 γ ↔ C₉ γ = 0 := by
  constructor
  · rintro ⟨v,w,k,B,l,r,h⟩
    obtain ⟨i,g⟩ := (selectedV7169FiniteTest (fun i x => stable179 (B i) x)).mpr
      (fun F => by
        obtain ⟨i,a⟩ := h F
        exact ⟨i,fun x m => a.2 x (Or.inr m)⟩)
    by_contra e
    obtain ⟨x,b,_⟩ := selectedV7181Persistent e l r (B i) _ dense_univ (Set.subset_univ _)
    exact b ((selectedV7192Limit (B i) x).mp (g x))
  intro e
  obtain ⟨v,l,r⟩ := (selectedV7198Cancel γ).mpr e
  obtain ⟨B,h,g⟩ := selectedV7198Diagonal v ∅
  exact ⟨v,v,1,fun _ => B,l,r,fun _ => ⟨0,h.1,fun x _ =>
    not_not.mp (fun n => g x ((selectedV7197Fixed B h.1 x).mpr n))⟩⟩

theorem selectedV7200Double {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    spherical173 (sq172 u) ↔ menu200 (sq172 γ) := by
  rw [(selectedV7173Tests k h).1,selectedV7200Menu]
  unfold sq172
  rw [selectedV7159Add]

theorem selectedV7200Triple {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    spherical173 (cube172 u) ↔ menu200 (cube172 γ) := by
  rw [(selectedV7173Tests k h).2,selectedV7200Menu]
  unfold cube172 sq172
  rw [selectedV7159Add,selectedV7159Add]

theorem selectedV7200Joint (γ : Γ₈) :
    menu200 γ ↔ menu200 (sq172 γ) ∧ menu200 (cube172 γ) := by
  simp only [selectedV7200Menu,cube172,sq172,selectedV7159Add]
  constructor
  · intro e
    simp [e]
  rintro ⟨a,b⟩
  rwa [a,zero_add] at b

def bounded200 := ∀ γ : Γ₈, SelectedV7139Closed γ → menu200 γ

theorem selectedV7200Tracks (F : Finset T₈) : bounded200 ↔ tracks197 F := by
  rw [selectedV7198Reflection]
  simp only [bounded200,selectedV7200Menu,selectedV7198Cancel]

theorem selectedV7200Kernel : bounded200 ↔ ∀ y, d₈ y = 0 → y = 0 :=
  (selectedV7200Tracks ∅).trans (selectedV7198Kernel ∅)

theorem selectedV7200Integer (h : bounded200) : Nonempty (ℤ ≃+ G₀) :=
  (selectedV7197Kernel ∅ ((selectedV7200Tracks ∅).mp h)).2.2.1

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7200Milnor :
    bounded200 ↔ ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  (selectedV7200Tracks ∅).trans (selectedV7198Milnor ∅)

theorem selectedV7200Fill (p : SSet.Path N₂ n)
    (g : Fin (n+1) → Fin (n+1) → ℤ)
    (z : Fin (n+1) → Fin (n+1) → Fin (n+1) → ℤ × ℤ)
    (h : ∀ i : Fin n, g i.castSucc i.succ = (show D₂ 1 from p.arrow i).val.1 0 1)
    (a : ∀ i j k, j ≤ i ∨ k ≤ j → z i j k = 0)
    (t : ∀ i j k, i < j → j < k → SelectedV7120Triangle (g i j) (g j k) (g i k) (z i j k))
    (r : ∀ i j k l, i < j → j < k → k < l →
      SelectedV7120Tetra (g i j) (z i j k) (z i k l) (z j k l) (z i j l)) :
    ∃! q : D₂ n, (N₂).spine n q = p ∧ q.val.2 = z := by
  obtain ⟨q,e,f⟩ := selectedV7123Normalize (n := n) g z t r
  have b : (N₂).spine n q = p := by
    apply SSet.Path.ext
    · funext i
      exact selectedV7198Vertex _ _
    funext i
    apply selectedV7124EdgeExt
    exact (e _ _ (show i.castSucc < i.succ from Fin.castSucc_lt_succ)).trans (h i)
  have c : q.val.2 = z := by
    funext i j k
    by_cases u : j ≤ i ∨ k ≤ j
    · exact (q.property.2.1 i j k u).trans (a i j k u).symm
    push Not at u
    exact f _ _ _ u.1 u.2
  exact ⟨q,⟨b,c⟩,fun y d => selectedV7199Labels y q (d.1.trans b.symm) (d.2.trans c.symm)⟩

#print axioms selectedV7200Cell
#print axioms selectedV7200Assemble
#print axioms selectedV7200Range
#print axioms selectedV7200Template
#print axioms selectedV7200Invariant
#print axioms selectedV7200Vanish
#print axioms selectedV7200Dense
#print axioms selectedV7200Exclude
#print axioms selectedV7200Menu
#print axioms selectedV7200Double
#print axioms selectedV7200Triple
#print axioms selectedV7200Joint
#print axioms selectedV7200Tracks
#print axioms selectedV7200Kernel
#print axioms selectedV7200Integer
#print axioms selectedV7200Milnor
#print axioms selectedV7200Fill
end
end KUOS.Architecture.QiC60KanV7200
