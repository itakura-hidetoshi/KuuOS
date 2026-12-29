import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_179
import KUOS.Architecture.DependentOriginationEtaV139

/-! Finite orbit separation, connected obstructions, and ranked local repairs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7180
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

section Orbits
variable (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate n) (x : S₂ m)
local notation "Occ" => SelectedV7158Occurrence (K := N₂) q p x

theorem selectedV7180Orbit :
    ∃ U : Finset (Occ → Prop),
      (∀ F ∈ U, ∀ s : Equiv.Perm Occ, sym179 s → ∀ c, F (s c) ↔ F c) ∧
      ∀ a b : Occ, (∃ s : Equiv.Perm Occ, sym179 s ∧ s a = b) ↔
        ∀ F ∈ U, F b ↔ F a := by
  letI : Finite Occ := by
    apply Finite.of_injective (fun a : Occ => fun i : Fin (n+1) => (a.val i : Fin (m+1)))
    intro a b e
    apply Subtype.ext
    apply ConcreteCategory.hom_ext
    exact congrFun e
  let D := {F : Occ → Prop // ∀ s : Equiv.Perm Occ, sym179 s → ∀ c, F (s c) ↔ F c}
  obtain ⟨S,k⟩ := selectedV7173Sample (fun z : Occ × Occ => fun F : D => F.val z.2 ↔ F.val z.1)
  refine ⟨S.image Subtype.val,?_,?_⟩
  · intro F e
    obtain ⟨g,_,rfl⟩ := Finset.mem_image.mp e
    exact g.property
  intro a b
  rw [selectedV7179Orbit]
  constructor
  · intro h F e
    obtain ⟨g,_,rfl⟩ := Finset.mem_image.mp e
    exact h g.val g.property
  intro h F l
  exact k (a,b) (fun g u => h g.val (Finset.mem_image.mpr ⟨g,u,rfl⟩)) ⟨F,l⟩

end Orbits

section Finite
variable {k : ℕ} {δ ε : Γ₈} (A : (Fin k → Bool) → Plan178 δ ε)
local notation "W" => (Fin k → Bool)

def fits180 (U : Finset T₈) : Prop := ∃ w, ∀ x ∈ U, stable179 (A w) x

def core180 (U : Finset T₈) : Prop :=
  ¬ fits180 A U ∧ ∀ V : Finset T₈, V ⊂ U → fits180 A V

theorem selectedV7180Core (h : ¬ ∃ w, good178 (A w)) :
    ∃ U, core180 A U := by
  have b := not_forall.mp (mt (selectedV7179Finite A).mpr h)
  obtain ⟨U,e⟩ := b
  let B := U.powerset.filter (fun V => ¬ fits180 A V)
  have a : B.Nonempty := ⟨U,Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr (fun _ i => i),e⟩⟩
  obtain ⟨V,l,minimal⟩ := Finset.exists_min_image B Finset.card a
  obtain ⟨t,f⟩ := Finset.mem_filter.mp l
  have r := Finset.mem_powerset.mp t
  refine ⟨V,f,?_⟩
  intro Y s
  by_contra z
  have u : Y ∈ B := Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr (fun _ i => r (s.1 i)),z⟩
  exact (not_lt_of_ge (minimal Y u)) (Finset.card_lt_card s)

theorem selectedV7180Private {U : Finset T₈} (h : core180 A U) :
    ∃ f : ↥U → W, Function.Injective f ∧ ∀ x y : ↥U,
      stable179 (A (f x)) y.val ↔ y ≠ x := by
  have one (x : ↥U) : ∃ w, ∀ y : ↥U, stable179 (A w) y.val ↔ y ≠ x := by
    obtain ⟨w,b⟩ := h.2 _ (Finset.erase_ssubset x.property)
    refine ⟨w,fun y => ⟨?_,?_⟩⟩
    · intro e r
      subst y
      apply h.1
      refine ⟨w,?_⟩
      intro z u
      by_cases a : z = x.val
      · rw [a]
        exact e
      exact b z (Finset.mem_erase.mpr ⟨a,u⟩)
    intro d
    exact b y.val (Finset.mem_erase.mpr ⟨fun t => d (Subtype.ext t),y.property⟩)
  choose f e using one
  refine ⟨f,?_,e⟩
  intro x y l
  by_contra z
  have k₁ := (e y x).mpr z
  rw [← l] at k₁
  exact (e x x).mp k₁ rfl

theorem selectedV7180Bound {U : Finset T₈} (h : core180 A U) :
    U.card ≤ 2 ^ k := by
  obtain ⟨f,inj,_⟩ := selectedV7180Private A h
  simpa only [Fintype.card_coe,Fintype.card_fun,Fintype.card_bool,Fintype.card_fin] using
    Fintype.card_le_of_injective f inj

theorem selectedV7180Connected {U : Finset T₈} (h : core180 A U)
    (B C : Finset T₈) (l : B ⊂ U) (r : C ⊂ U) (cover : U ⊆ B ∪ C) :
    ∃ x ∈ B, ∃ y ∈ C, ∃ i, i ∈ need179 A x ∧ i ∈ need179 A y := by
  obtain ⟨u,a⟩ := h.2 B l
  obtain ⟨v,b⟩ := h.2 C r
  by_contra e
  let w := fun i : Fin k => if ∃ x ∈ B, i ∈ need179 A x then u i else v i
  apply h.1
  refine ⟨w,?_⟩
  intro y t
  have keep := (selectedV7179Least A y (need179 A y)).mpr (fun _ z => z)
  rcases Finset.mem_union.mp (cover t) with j|j
  · refine (keep w u ?_).mpr (a y j)
    intro i f
    exact if_pos ⟨y,j,f⟩
  refine (keep w v ?_).mpr (b y j)
  intro i f
  apply if_neg
  rintro ⟨x,d,g⟩
  exact e ⟨x,d,y,j,i,g,f⟩

theorem selectedV7180Test :
    (∃ w, good178 (A w)) ↔ ∀ U : Finset T₈, U.card ≤ 2 ^ k → fits180 A U := by
  constructor
  · exact fun h U _ => (selectedV7179Finite A).mp h U
  intro b
  by_contra e
  obtain ⟨U,t⟩ := selectedV7180Core A e
  exact t.1 (b U (selectedV7180Bound A t))

def gain180 (u v : W) : Prop :=
  (∀ y, stable179 (A u) y → stable179 (A v) y) ∧
  ∃ x, ¬ stable179 (A u) x ∧ stable179 (A v) x

def higher180 (u : W) : Finset W := Finset.univ.filter (gain180 A u)

theorem selectedV7180Decrease {u v : W} (h : gain180 A u v) :
    (higher180 A v).card < (higher180 A u).card := by
  apply Finset.card_lt_card
  constructor
  · intro w b
    have c := (Finset.mem_filter.mp b).2
    obtain ⟨x,e,f⟩ := h.2
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,
      fun y l => c.1 y (h.1 y l),x,e,c.1 x f⟩
  intro b
  have k₁ : v ∈ higher180 A u := Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩
  have k₂ : gain180 A v v := (Finset.mem_filter.mp (b k₁)).2
  obtain ⟨_,e,f⟩ := k₂.2
  exact e f

def allowed180 (u : W) (x : T₈) (v : W) : Prop :=
  ¬ stable179 (A u) x ∧ stable179 (A v) x ∧
    ∀ y, stable179 (A u) y → ∀ i ∈ need179 A x, i ∈ need179 A y → v i = u i

theorem selectedV7180Patch {u v : W} {x : T₈} (h : allowed180 A u x v) :
    gain180 A u (patch179 A x u v) := by
  refine ⟨?_,x,h.1,(selectedV7179Repair A x u v h.2.1).1⟩
  intro y e
  have keep := (selectedV7179Least A y (need179 A y)).mpr (fun _ z => z)
  refine (keep (patch179 A x u v) u ?_).mpr e
  intro i a
  unfold patch179
  split
  · exact h.2.2 y e i (by assumption) a
  rfl

def moves180 (u : W) : Prop := ∃ x v, allowed180 A u x v

def next180 (u : W) : W :=
  if h : moves180 A u then patch179 A (Classical.choose h) u
    (Classical.choose (Classical.choose_spec h)) else u

theorem selectedV7180Step {u : W} (h : moves180 A u) :
    gain180 A u (next180 A u) := by
  unfold next180
  rw [dif_pos h]
  exact selectedV7180Patch A (Classical.choose_spec (Classical.choose_spec h))

def target180 : Set W := {u | good178 (A u)}

theorem selectedV7180Stop (u : W) :
    ∃ n ≤ (higher180 A u).card, ¬ moves180 A ((next180 A)^[n] u) := by
  apply boundedHit (next180 A) {v | ¬ moves180 A v} (fun v => (higher180 A v).card) _ _ u le_rfl
  intro v e
  exact selectedV7180Decrease A (selectedV7180Step A (Classical.byContradiction e))

theorem selectedV7180Trap :
    NoTrap (next180 A) (target180 A) ↔ ∀ u, ¬ good178 (A u) → moves180 A u := by
  constructor
  · intro h u bad
    by_contra e
    have fixed : next180 A u = u := by
      unfold next180
      rw [dif_neg e]
    apply h
    refine ⟨{u},⟨u,rfl⟩,?_,?_⟩
    · rintro _ rfl
      exact bad
    rintro _ rfl
    exact fixed
  intro h
  apply (inclusionIff (next180 A) (target180 A)).2.1.mpr
  exact ⟨fun u => (higher180 A u).card,fun u b =>
    selectedV7180Decrease A (selectedV7180Step A (h u b))⟩

theorem selectedV7180Reach (h : ∀ u, ¬ good178 (A u) → moves180 A u) (u : W) :
    ∃ n < 2 ^ k, good178 (A ((next180 A)^[n] u)) := by
  obtain ⟨n,l,e⟩ := selectedV7180Stop A u
  have s : higher180 A u ⊂ Finset.univ := by
    refine ⟨Finset.subset_univ _,?_⟩
    intro b
    have r : gain180 A u u := (Finset.mem_filter.mp (b (Finset.mem_univ u))).2
    obtain ⟨_,a,f⟩ := r.2
    exact a f
  have bound : (higher180 A u).card < 2 ^ k := by
    simpa only [Finset.card_univ,Fintype.card_fun,Fintype.card_fin,Fintype.card_bool] using
      Finset.card_lt_card s
  exact ⟨n,lt_of_le_of_lt l bound,Classical.byContradiction (fun z => e (h _ z))⟩

theorem selectedV7180Deadlock (u : W) (bad : ¬ good178 (A u)) (halt : ¬ moves180 A u)
    :
    ∃ x, ¬ stable179 (A u) x ∧ ∀ v, stable179 (A v) x →
      ∃ y, stable179 (A u) y ∧ ∃ i ∈ need179 A x, i ∈ need179 A y ∧ v i ≠ u i := by
  obtain ⟨x,b⟩ := not_forall.mp (mt (selectedV7179Local _).mpr bad)
  refine ⟨x,b,?_⟩
  intro v e
  by_contra z
  apply halt
  refine ⟨x,v,b,e,?_⟩
  intro y a i l r
  exact Classical.byContradiction (fun t => z ⟨y,a,i,l,r,t⟩)
end Finite

local notation "zΓ" => (Path.refl z₀ : Γ₈)

theorem selectedV7180Spike (x : T₈) (nx : x ∉ b₉) :
    ∃ P : Plan178 zΓ zΓ, ∀ y, stable179 P y ↔ y ≠ x := by
  obtain ⟨q,l,_,edge⟩ := selectedV7168Edge
  let δ : Γ₈ := Path.refl z₀
  let u : S₂ 1 := V₅ 0
  let v : S₂ 1 := V₅ 1
  let P : Plan178 δ δ :=
    ⟨1,fun _ => 1,fun _ => q,fun _ => 0,fun _ _ => u,fun _ _ => u,
     fun _ y => if y = x then v else u,fun _ _ _ => ⟨l,l⟩,by
       intro j y _ b
       have n : y ≠ x := fun e => nx (e ▸ b)
       exact ⟨(if_neg n).symm,(if_neg n).symm⟩⟩
  have eq (y : T₈) (b : y ≠ x) (t : I) : slice179 P P.left t y = R₇ N₂ q u := by
    change R₇ N₂ q (L₇ u (if y = x then v else u) t) = _
    rw [if_neg b,selectedV7147Fixed]
  have hit : slice179 P P.left α₈ x = R₇ N₂ q (L₇ u v α₈) := by
    change R₇ N₂ q (L₇ u (if x = x then v else u) α₈) = _
    rw [if_pos rfl]
  have off : R₇ N₂ q (L₇ u v α₈) ≠ R₇ N₂ q u := by
    rw [show R₇ N₂ q u = o₀ from l]
    exact edge _ (by change (0:ℝ) < 1/3; norm_num) (by change (1:ℝ)/3 < 1; norm_num)
  have fail : ¬ pairs178 P.dim P.cell (graph178 P P.left) := by
    intro h
    have k : ((0,0) : T₈) ≠ x := by
      intro e
      apply nx
      rw [← e]
      exact Or.inl (Or.inl rfl)
    apply off
    refine selectedV7179TwoValues q _ _ _ (selectedV7179Slice P P.left h α₈) ?_ x (0,0) hit (eq _ k _)
    intro y
    by_cases e : y = x
    · subst y
      exact Or.inl hit
    exact Or.inr (eq y e _)
  have away (y : T₈) (e : y ≠ x) : stable179 P y := by
    intro t _
    have c : ContinuousAt (fun _ : T₈ => R₇ N₂ q u) y := continuousAt_const
    have k : ContinuousAt (slice179 P P.left t) y :=
      c.congr ((eventually_ne_nhds e).mono (fun z h => (eq z h t).symm))
    exact ⟨k,k⟩
  refine ⟨P,fun y => ⟨?_,away y⟩⟩
  intro h e
  apply fail
  apply ((selectedV7179Local P).mpr ?_).1
  intro z
  by_cases b : z = x
  · rw [b,← e]
    exact h
  exact away z b

theorem selectedV7180Interior :
    ∃ f : ℕ → T₈, Function.Injective f ∧ ∀ i, f i ∉ b₉ := by
  let r (i : ℕ) : I := ⟨1 / ((i:ℝ) + 2),by
    constructor
    · positivity
    apply (div_le_iff₀ (by positivity : 0 < (i:ℝ) + 2)).mpr
    linarith [Nat.cast_nonneg (α := ℝ) i]⟩
  have pos (i : ℕ) : 0 < (r i).val := by
    change (0:ℝ) < 1 / ((i:ℝ) + 2)
    positivity
  have lt (i : ℕ) : (r i).val < 1 := by
    change (1:ℝ) / ((i:ℝ) + 2) < 1
    apply (div_lt_iff₀ (by positivity : 0 < (i:ℝ) + 2)).mpr
    linarith [Nat.cast_nonneg (α := ℝ) i]
  refine ⟨fun i => (r i,r i),?_,?_⟩
  · intro i j h
    have e := congrArg (fun z : T₈ => z.1.val) h
    change (1:ℝ) / ((i:ℝ) + 2) = 1 / ((j:ℝ) + 2) at e
    rw [one_div,one_div,inv_inj] at e
    have a : (i:ℝ) = (j:ℝ) := add_right_cancel e
    exact_mod_cast a
  intro i
  have a : r i ≠ 0 := fun h => (ne_of_gt (pos i)) (congrArg Subtype.val h)
  have b : r i ≠ 1 := fun h => (ne_of_lt (lt i)) (congrArg Subtype.val h)
  change ¬ ((r i = 0 ∨ r i = 1) ∨ (r i = 0 ∨ r i = 1))
  exact fun h => h.elim (fun t => t.elim a b) (fun t => t.elim a b)

theorem selectedV7180Sharp (k : ℕ) :
    ∃ (A : (Fin k → Bool) → Plan178 zΓ zΓ) (U : Finset T₈),
      core180 A U ∧ U.card = 2 ^ k ∧
      (∀ V : Finset T₈, V.card < 2 ^ k → fits180 A V) ∧
      (¬ ∃ w, good178 (A w)) ∧ ∃ P : Plan178 zΓ zΓ, good178 P := by
  obtain ⟨f,b,h⟩ := selectedV7180Interior
  let E := Fintype.equivFin (Fin k → Bool)
  let g := fun w : Fin k → Bool => f (E w).val
  have inj : Function.Injective g := fun _ _ e => E.injective (Fin.ext (b e))
  choose A a using fun w => selectedV7180Spike (g w) (h (E w).val)
  let U := Finset.univ.image g
  have card : U.card = 2 ^ k := by
    unfold U
    rw [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_fun,
      Fintype.card_bool,Fintype.card_fin]
  have bad : ¬ fits180 A U := by
    rintro ⟨w,e⟩
    exact (a w _).mp (e (g w) (Finset.mem_image.mpr ⟨w,Finset.mem_univ _,rfl⟩)) rfl
  have small (V : Finset T₈) (l : V.card < 2 ^ k) : fits180 A V := by
    have miss : ¬ U ⊆ V := fun e => (not_lt_of_ge (Finset.card_le_card e)) (card.symm ▸ l)
    obtain ⟨x,m,n₁⟩ := Finset.not_subset.mp miss
    obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp m
    exact ⟨w,fun y t => (a w y).mpr (fun e => n₁ (e ▸ t))⟩
  refine ⟨A,U,⟨bad,fun V s => small V ?_⟩,card,small,?_,selectedV7179Diagonal _⟩
  · rw [← card]
    exact Finset.card_lt_card s
  exact fun e => bad ((selectedV7179Finite A).mp e U)

theorem selectedV7180LocalFailure :
    ∃ A : (Fin 1 → Bool) → Plan178 zΓ zΓ,
      (∀ x, ∃ w, stable179 (A w) x) ∧ (¬ ∃ w, good178 (A w)) ∧
      ∃ x y : T₈, x ≠ y ∧ ∃ i, i ∈ need179 A x ∧ i ∈ need179 A y := by
  obtain ⟨A,_,_,_,small,bad,_⟩ := selectedV7180Sharp 1
  have each (x : T₈) : ∃ w, stable179 (A w) x := by
    obtain ⟨w,h⟩ := small {x} (by simp)
    exact ⟨w,h x (Finset.mem_singleton_self x)⟩
  exact ⟨A,each,bad,selectedV7179Overlap A each bad⟩

def progress180 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (k : ℕ)
      (A : (Fin k → Bool) → Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ u, ¬ good178 (A u) → moves180 A u

theorem selectedV7180Tracks (h : progress180) : local178 := by
  intro γ c
  obtain ⟨v,w,k,A,l,r,b⟩ := h γ c
  obtain ⟨n,_,g⟩ := selectedV7180Reach A b (fun _ => false)
  exact ⟨v,w,A ((next180 A)^[n] (fun _ => false)),l,r,g⟩

theorem selectedV7180Powers (h : progress180) {γ u : Γ₈}
    (c : SelectedV7139Closed γ) (t : track172 γ u) :
    spherical173 (sq172 u) ∧ spherical173 (cube172 u) := by
  obtain ⟨v,w,P,l,r,b⟩ := selectedV7180Tracks h γ c
  exact selectedV7177Powers c t l r (selectedV7178Bridge P b)

theorem selectedV7180Kernel (h : progress180) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7178Kernel (selectedV7180Tracks h)

theorem selectedV7180Standard (h : progress180) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ := by
  have k := selectedV7178Standard (selectedV7180Tracks h)
  exact ⟨k,selectedV7178Weak.mp k⟩

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7180Labels {D : Type} [Finite D] (label : P₂ → D) :
    ¬ ∃ read : D → (Fin 3 → (Δ[1] ⟶ S₆ N₂)) → G₀,
      ∀ f : P₂, (∀ s, test176 N₂ f.map s) →
        read (label f) (fun i => stdSimplex.δ i ≫ f.map) = val₂ f := by
  rintro ⟨read,h⟩
  have inj : Function.Injective (fun z : ℤ => label (rep177 z)) := by
    intro z w e
    obtain ⟨b,k⟩ := selectedV7178Boundary z w
    apply k.mp
    exact (h _ (selectedV7177Pass z).2).symm.trans
      ((congrArg₂ read e (funext b)).trans (h _ (selectedV7177Pass w).2))
  letI : Fintype D := Fintype.ofFinite D
  have l := Fintype.card_le_of_injective
    (fun i : Fin (Fintype.card D + 1) => label (rep177 (i.val : ℤ)))
    (fun i j e => Fin.ext (Int.ofNat_inj.mp (inj e)))
  rw [Fintype.card_fin] at l
  omega

#print axioms selectedV7180Orbit
#print axioms selectedV7180Core
#print axioms selectedV7180Private
#print axioms selectedV7180Bound
#print axioms selectedV7180Connected
#print axioms selectedV7180Test
#print axioms selectedV7180Decrease
#print axioms selectedV7180Patch
#print axioms selectedV7180Step
#print axioms selectedV7180Stop
#print axioms selectedV7180Trap
#print axioms selectedV7180Reach
#print axioms selectedV7180Deadlock
#print axioms selectedV7180Spike
#print axioms selectedV7180Interior
#print axioms selectedV7180Sharp
#print axioms selectedV7180LocalFailure
#print axioms selectedV7180Tracks
#print axioms selectedV7180Powers
#print axioms selectedV7180Kernel
#print axioms selectedV7180Standard
#print axioms selectedV7180Labels
end
end KUOS.Architecture.QiC60KanV7180
