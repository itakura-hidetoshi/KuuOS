import KUOS.Architecture.QiC60KanV7_149

/-! Closed coordinate graphs, finite meshes and relative patch reduction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7150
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

theorem selectedV7150Graph {Y : Type} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    (q : K _⦋m⦌) (F : C(Y,SSet.toTop.obj K)) (P : Y → S₂ m → Prop)
    (closed : IsClosed (setOf (fun z : Y × S₂ m => P z.1 z.2)))
    (total : ∀ y, ∃ x, P y x)
    (single : ∀ y x z, P y x → P y z → x = z)
    (rep : ∀ y x, P y x → R₇ K q x = F y) :
    ∃ u : C(Y,S₂ m), ∀ y, P y (u y) ∧ R₇ K q (u y) = F y := by
  choose f h using total
  have c : Continuous f := by
    rw [continuous_iff_isClosed]
    intro S hs
    have eq : f ⁻¹' S = Prod.fst '' ((setOf (fun z : Y × S₂ m => P z.1 z.2)) ∩ Prod.snd ⁻¹' S) := by
      ext y
      constructor
      · exact fun a => ⟨(y,f y),⟨h y,a⟩,rfl⟩
      rintro ⟨⟨z,x⟩,⟨a,b⟩,rfl⟩
      change f z ∈ S
      rw [single z _ x (h z) a]
      exact b
    rw [eq]
    exact ((closed.inter (hs.preimage continuous_snd)).isCompact.image continuous_fst).isClosed
  exact ⟨⟨f,c⟩,fun y => ⟨h y,rep y _ (h y)⟩⟩

theorem selectedV7150Face (p : K _⦋n⦌) (g h : ⦋m⦌ ⟶ ⦋n⦌)
    (x y : S₂ m) (a b : S₂ n)
    (u : M₂ g x = a) (v : M₂ h y = a)
    (r s : S₂ m) (w : M₂ g r = b) (z : M₂ h s = b) (t : I) :
    R₇ K (K.map g.op p) (L₇ x r t) = R₇ K (K.map h.op p) (L₇ y s t) :=
  selectedV7148Coface p g h x r y s (u.trans v.symm) (w.trans z.symm) t

local notation "Gap" => SelectedV7144Gap
abbrev SelectedV7150Band (s : Finset I) := {p : ↥s × ↥s // Gap s p.1.val p.2.val}
local notation "Band" => SelectedV7150Band
open scoped Classical
local notation "Tile" => (fun s : Finset I => Band s × Band s)
local notation "Tri" => (fun s : Finset I => Tile s × Bool)

def selectedV7150Map (s : Finset I) (j : Tri s) : C(S₂ 2,T₈) :=
  selectedV7143Tri j.1.1.val.1.val j.1.1.val.2.val j.1.2.val.1.val j.1.2.val.2.val j.2

local notation "A₅" => selectedV7150Map

theorem selectedV7150Mesh (γ : Γ₈) (l : ℕ) :
    ∃ (s : Finset I) (L : (N₂).Subcomplex) (_ : SSet.Finite L),
      (∀ y, ∃ (j : Tri s) (x : S₂ 2), A₅ s j x = y) ∧
      ∀ j : Tile s, ∃ p : L.toSSet _⦋l⦌, ∀ side u,
        ∃ (k : ℕ) (q : L.toSSet _⦋k⦌) (x : S₂ k),
          SSet.toTop.map L.ι (R₇ L.toSSet q x) = e₈ γ (A₅ s (j,side) u) ∧
          SelectedV7145Seen q x p := by
  obtain ⟨L,fin,G,_,s,h,_,cov,bands⟩ := selectedV7148Grid γ l
  refine ⟨s,L,fin,?_,?_⟩
  · intro y
    obtain ⟨a,b,c,d,i,j,t,u,e⟩ := cov y
    exact ⟨((⟨(⟨a,i.1⟩,⟨b,i.2.1⟩),i⟩,⟨(⟨c,j.1⟩,⟨d,j.2.1⟩),j⟩),t),u,e⟩
  intro j
  obtain ⟨p,v⟩ := bands _ _ _ _ j.1.property j.2.property
  refine ⟨p,?_⟩
  intro t u
  obtain ⟨k,q,x,b,r⟩ := v t u
  exact ⟨k,q,x,(congrArg (SSet.toTop.map L.ι) b).trans (h _),r⟩

theorem selectedV7150Approx (γ : Γ₈) (s : Finset I)
    (cov : ∀ y, ∃ (j : Tri s) (x : S₂ 2), A₅ s j x = y)
    (q : Tri s → (N₂) _⦋m⦌) (f : Tri s → (⦋2⦌ ⟶ ⦋m⦌))
    (P : Tri s → S₂ 2 → S₂ m → Prop)
    (closed : ∀ j, IsClosed (setOf (fun z : S₂ 2 × S₂ m => P j z.1 z.2)))
    (total : ∀ j x, ∃ u, P j x u)
    (single : ∀ j x u v, P j x u → P j x v → u = v)
    (rep : ∀ j x u, P j x u → R₇ N₂ (q j) u = e₈ γ (A₅ s j x))
    (rim : ∀ j x, A₅ s j x ∈ b₉ → P j x (M₂ (f j) x))
    (join : ∀ i j x y, A₅ s i x = A₅ s j y →
      (P i x (M₂ (f i) x) ∧ P j y (M₂ (f j) y)) ∨
      ∃ (k : ℕ) (p : (N₂) _⦋k⦌) (g h : ⦋m⦌ ⟶ ⦋k⦌),
        (N₂).map g.op p = q i ∧ (N₂).map h.op p = q j ∧
        (∀ u v, P i x u → P j y v → M₂ g u = M₂ h v) ∧
        M₂ g (M₂ (f i) x) = M₂ h (M₂ (f j) y)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  choose u hu using fun j => selectedV7150Graph (K := N₂) (q j)
    ((e₈ γ).comp (A₅ s j)) (P j) (closed j) (total j) (single j) (rep j)
  refine selectedV7149Approx γ (A₅ s) cov q u f (fun j x => (hu j x).2)
    (fun j x b => single j x _ _ (hu j x).1 (rim j x b)) ?_
  intro i j x y e
  rcases join i j x y e with ⟨a,b⟩|⟨k,p,g,h,a,b,c,d⟩
  · exact Or.inl ⟨single i x _ _ (hu i x).1 a,single j y _ _ (hu j y).1 b⟩
  exact Or.inr ⟨k,p,g,h,a,b,c _ _ (hu i x).1 (hu j y).1,d⟩

local notation "U₅" => selectedV7143Interval
def selectedV7150Rect (s : Finset I) (j : Tile s) : C(T₈,T₈) :=
  selectedV7143Rect j.1.val.1.val j.1.val.2.val j.2.val.1.val j.2.val.2.val

local notation "B₅" => selectedV7150Rect

theorem selectedV7150Cover (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s) :
    ∀ y, ∃ (j : Tile s) (x : T₈), B₅ s j x = y := by
  intro y
  obtain ⟨a,b,i,h⟩ := selectedV7144Cover s z o y.1
  obtain ⟨c,d,j,k⟩ := selectedV7144Cover s z o y.2
  obtain ⟨u,e⟩ := (selectedV7143Span a b i.2.2.1.le _).mp h
  obtain ⟨v,f⟩ := (selectedV7143Span c d j.2.2.1.le _).mp k
  exact ⟨(⟨(⟨a,i.1⟩,⟨b,i.2.1⟩),i⟩,⟨(⟨c,j.1⟩,⟨d,j.2.1⟩),j⟩),(u,v),Prod.ext e f⟩

theorem selectedV7150Inside {a b t : I} (h : a < b) (p : t ≠ 0) (r : t ≠ 1) :
    a < U₅ a b t ∧ U₅ a b t < b := by
  have ht : 0 < t.val := lt_of_le_of_ne t.property.1 (fun e => p (Subtype.ext e.symm))
  have kt : t.val < 1 := lt_of_le_of_ne t.property.2 (fun e => r (Subtype.ext e))
  have ab : a.val < b.val := h
  change a.val < (1-t.val)*a.val+t.val*b.val ∧ (1-t.val)*a.val+t.val*b.val < b.val
  constructor <;> nlinarith [mul_pos ht (sub_pos.mpr ab),mul_pos (sub_pos.mpr kt) (sub_pos.mpr ab)]

theorem selectedV7150Uniq {s : Finset I} (i j : Band s) (x y : I)
    (e : U₅ i.val.1.val i.val.2.val x = U₅ j.val.1.val j.val.2.val y)
    (p : x ≠ 0) (r : x ≠ 1) : i = j ∧ x = y := by
  obtain ⟨a,b⟩ := selectedV7150Inside i.property.2.2.1 p r
  have c := (selectedV7143Span _ _ j.property.2.2.1.le _).mpr ⟨y,e.symm⟩
  have lo := (i.property.2.2.2 _ j.property.1).resolve_right (not_le.mpr (lt_of_le_of_lt c.1 b))
  have hi := (i.property.2.2.2 _ j.property.2.1).resolve_left (not_le.mpr (lt_of_lt_of_le a c.2))
  have l := (j.property.2.2.2 _ i.property.1).resolve_right (not_le.mpr (lt_of_lt_of_le a c.2))
  have u := (j.property.2.2.2 _ i.property.2.1).resolve_left (not_le.mpr (lt_of_le_of_lt c.1 b))
  have ij : i = j := Subtype.ext (Prod.ext (Subtype.ext (le_antisymm l lo))
    (Subtype.ext (le_antisymm hi u)))
  subst j
  refine ⟨rfl,Subtype.ext ?_⟩
  have h : i.val.1.val.val < i.val.2.val.val := i.property.2.2.1
  have k := congrArg (fun t : I => t.val) e
  change (1-x.val)*i.val.1.val.val+x.val*i.val.2.val.val =
    (1-y.val)*i.val.1.val.val+y.val*i.val.2.val.val at k
  apply mul_right_cancel₀ (sub_ne_zero.mpr h.ne')
  linarith

theorem selectedV7150Meet (s : Finset I) (i j : Tile s) (x y : T₈)
    (e : B₅ s i x = B₅ s j y) : (i = j ∧ x = y) ∨ (x ∈ b₉ ∧ y ∈ b₉) := by
  have aux : ∀ (a b : Tile s) (u v : T₈), B₅ s a u = B₅ s b v →
      u ∉ b₉ → a = b ∧ u = v := by
    intro a b u v d h
    obtain ⟨l,p⟩ := selectedV7150Uniq a.1 b.1 u.1 v.1 (congrArg Prod.fst d)
      (fun z => h (.inl (.inl z))) (fun z => h (.inl (.inr z)))
    obtain ⟨r,q⟩ := selectedV7150Uniq a.2 b.2 u.2 v.2 (congrArg Prod.snd d)
      (fun z => h (.inr (.inl z))) (fun z => h (.inr (.inr z)))
    exact ⟨Prod.ext l r,Prod.ext p q⟩
  by_cases a : x ∈ b₉
  · by_cases b : y ∈ b₉
    · exact .inr ⟨a,b⟩
    obtain ⟨u,v⟩ := aux j i y x e.symm b
    exact .inl ⟨u.symm,v.symm⟩
  exact .inl (aux i j x y e a)

theorem selectedV7150Rim (s : Finset I) (j : Tile s) (x : T₈) (h : B₅ s j x ∈ b₉) :
    x ∈ b₉ := by
  by_contra k
  obtain ⟨a,b⟩ := selectedV7150Inside j.1.property.2.2.1
    (t := x.1) (fun z => k (.inl (.inl z))) (fun z => k (.inl (.inr z)))
  obtain ⟨c,d⟩ := selectedV7150Inside j.2.property.2.2.1
    (t := x.2) (fun z => k (.inr (.inl z))) (fun z => k (.inr (.inr z)))
  rcases h with (h|h)|(h|h)
  · exact (lt_of_le_of_lt (show (0 : I) ≤ j.1.val.1.val from j.1.val.1.val.property.1) a).ne' h
  · exact (lt_of_lt_of_le b (show j.1.val.2.val ≤ (1 : I) from j.1.val.2.val.property.2)).ne h
  · exact (lt_of_le_of_lt (show (0 : I) ≤ j.2.val.1.val from j.2.val.1.val.property.1) c).ne' h
  · exact (lt_of_lt_of_le d (show j.2.val.2.val ≤ (1 : I) from j.2.val.2.val.property.2)).ne h

theorem selectedV7150Diagonal (s : Finset I) (j : Tile s) (t : I) (a : t ≠ 0) (b : t ≠ 1) :
    B₅ s j (t,t) ∉ b₉ ∧ ∃ u, A₅ s (j,false) u = B₅ s j (t,t) ∧
      A₅ s (j,true) u = B₅ s j (t,t) := by
  refine ⟨?_,selectedV7143Diagonal _ _ _ _ t⟩
  intro h
  rcases selectedV7150Rim s j _ h with (h|h)|(h|h)
  · exact a h
  · exact b h
  · exact a h
  · exact b h

theorem selectedV7150Flip (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (F G : C(T₈,X₀)) (tiles : ∀ j, F.comp (B₅ s j) = G.comp (B₅ s j) ∨
      ∃ q : D₂ 3, F.comp (B₅ s j) = (R₇ N₂ q).comp (selectedV7148Disk true) ∧
        G.comp (B₅ s j) = (R₇ N₂ q).comp (selectedV7148Disk false)) :
    F.HomotopicRel G b₉ :=
  selectedV7149Flip _ (selectedV7150Cover s z o) (selectedV7150Meet s) (selectedV7150Rim s) F G tiles

theorem selectedV7150Patches (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (F G : C(T₈,X₀)) (h : ∀ j, (F.comp (B₅ s j)).HomotopicRel (G.comp (B₅ s j)) b₉) :
    ∃ D : Finset (Tile s) → C(T₈,X₀), D Finset.univ = F ∧ D ∅ = G ∧
      (∀ r j, (D r).comp (B₅ s j) = if j ∈ r then F.comp (B₅ s j) else G.comp (B₅ s j)) ∧
      ∀ r j, (D r).HomotopicRel (D (r.erase j)) b₉ := by
  let V := fun (r : Finset (Tile s)) (j : Tile s) =>
    if j ∈ r then F.comp (B₅ s j) else G.comp (B₅ s j)
  have fixed (r) (j) (x) (a : x ∈ b₉) : V r j x = F (B₅ s j x) := by
    unfold V
    split
    · rfl
    let H := Classical.choice (h j)
    exact (H.apply_one x).symm.trans (H.eq_fst 1 a)
  have coh (r) (i j : Tile s) (x y : T₈) (e : B₅ s i x = B₅ s j y) :
      V r i x = V r j y := by
    rcases selectedV7150Meet s i j x y e with ⟨rfl,rfl⟩|⟨a,b⟩
    · rfl
    exact (fixed r i x a).trans ((congrArg F e).trans (fixed r j y b).symm)
  have cov := selectedV7150Cover s z o
  choose D val using fun r => (selectedV7146Glue _ cov (V r) (coh r)).exists
  have patch (r j) : (D r).comp (B₅ s j) = V r j := ContinuousMap.ext (val r j)
  refine ⟨D,?_,?_,patch,?_⟩
  · apply ContinuousMap.ext
    intro y
    obtain ⟨j,x,rfl⟩ := cov y
    rw [val]
    simp [V]
  · apply ContinuousMap.ext
    intro y
    obtain ⟨j,x,rfl⟩ := cov y
    rw [val]
    simp [V]
  intro r j
  apply selectedV7149Global _ cov (selectedV7150Meet s) (selectedV7150Rim s)
  intro i
  rw [patch,patch]
  unfold V
  by_cases a : i ∈ r
  · rw [if_pos a]
    split
    · exact ContinuousMap.HomotopicRel.refl _
    exact h i
  rw [if_neg a,if_neg (fun b => a (Finset.mem_of_mem_erase b))]
  exact ContinuousMap.HomotopicRel.refl _

def selectedV7150Weight (x : T₈) : ℝ := x.1.val * x.2.val

theorem selectedV7150Bounds (x : T₈) :
    0 ≤ selectedV7150Weight x ∧ x.1.val + x.2.val - 1 ≤ selectedV7150Weight x ∧
    selectedV7150Weight x ≤ x.1.val ∧ selectedV7150Weight x ≤ x.2.val := by
  change 0 ≤ x.1.val * x.2.val ∧ x.1.val + x.2.val - 1 ≤ x.1.val * x.2.val ∧
    x.1.val * x.2.val ≤ x.1.val ∧ x.1.val * x.2.val ≤ x.2.val
  have a := x.1.property.1
  have b := x.1.property.2
  have c := x.2.property.1
  have d := x.2.property.2
  exact ⟨mul_nonneg a c,by nlinarith [mul_nonneg (sub_nonneg.mpr b) (sub_nonneg.mpr d)],
    by nlinarith [mul_nonneg a (sub_nonneg.mpr d)],by nlinarith [mul_nonneg c (sub_nonneg.mpr b)]⟩

def selectedV7150Product : C(T₈,S₂ 3) := by
  have mem (x : T₈) : selectedV7148Coords x (selectedV7150Weight x) ∈
      _root_.stdSimplex ℝ (Fin 4) := by
    obtain ⟨a,b,c,d⟩ := selectedV7150Bounds x
    constructor
    · intro i
      fin_cases i
      · change 0 ≤ 1 - x.1.val - x.2.val + selectedV7150Weight x
        linarith
      · exact sub_nonneg.mpr c
      · exact a
      · exact sub_nonneg.mpr d
    · rw [Fin.sum_univ_succ,Fin.sum_univ_three]
      change 1 - x.1.val - x.2.val + selectedV7150Weight x +
        (x.1.val - selectedV7150Weight x + selectedV7150Weight x +
        (x.2.val - selectedV7150Weight x)) = 1
      ring
  refine ⟨fun x => ⟨selectedV7148Coords x (selectedV7150Weight x),mem x⟩,?_⟩
  apply Continuous.subtype_mk
  have c : Continuous (selectedV7150Weight) := by
    unfold selectedV7150Weight
    fun_prop
  apply continuous_pi
  intro i
  fin_cases i
  · change Continuous (fun x : T₈ => 1 - x.1.val - x.2.val + selectedV7150Weight x)
    fun_prop
  · change Continuous (fun x : T₈ => x.1.val - selectedV7150Weight x)
    fun_prop
  · exact c
  · change Continuous (fun x : T₈ => x.2.val - selectedV7150Weight x)
    fun_prop

theorem selectedV7150RimProduct (x : T₈) (h : x ∈ b₉) : selectedV7148Disk true x = selectedV7150Product x := by
  apply Subtype.ext
  change selectedV7148Coords x (selectedV7148Weight true x) = selectedV7148Coords x (selectedV7150Weight x)
  apply congrArg (selectedV7148Coords x)
  obtain ⟨a,b,c,d⟩ := selectedV7148Bounds true x
  obtain ⟨e,f,g,k⟩ := selectedV7150Bounds x
  rcases h with (h|h)|(h|h)
  · have z : x.1.val = 0 := congrArg Subtype.val h
    linarith
  · have z : x.1.val = 1 := congrArg Subtype.val h
    linarith
  · have z : x.2.val = 0 := congrArg Subtype.val h
    linarith
  · have z : x.2.val = 1 := congrArg Subtype.val h
    linarith

theorem selectedV7150Smooth (q : K _⦋3⦌) :
    ((R₇ K q).comp (selectedV7148Disk true)).HomotopicRel ((R₇ K q).comp (selectedV7150Product)) b₉ := by
  let H : C(I × T₈,S₂ 3) := ⟨fun z => L₇ (selectedV7148Disk true z.2) (selectedV7150Product z.2) z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × T₈ =>
      (1-z.1.val) • (selectedV7148Disk true z.2).val + z.1.val • (selectedV7150Product z.2).val)
    fun_prop⟩
  refine ⟨{ toFun := (R₇ K q).comp H
            continuous_toFun := ((R₇ K q).comp H).continuous
            map_zero_left := fun x => congrArg (R₇ K q) (L₇ (selectedV7148Disk true x) (selectedV7150Product x)).source
            map_one_left := fun x => congrArg (R₇ K q) (L₇ (selectedV7148Disk true x) (selectedV7150Product x)).target
            prop' := ?_ }⟩
  intro t x hx
  change R₇ K q (L₇ (selectedV7148Disk true x) (selectedV7150Product x) t) = R₇ K q (selectedV7148Disk true x)
  rw [← selectedV7150RimProduct x hx,selectedV7147Fixed]



theorem selectedV7150Remove (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (F : C(T₈,X₀)) (q : Tile s → D₂ 3)
    (tiles : ∀ j, F.comp (B₅ s j) = (R₇ N₂ (q j)).comp (selectedV7148Disk true)) :
    ∃ D : Finset (Tile s) → C(T₈,X₀), D Finset.univ = F ∧
      (∀ r j, (D r).comp (B₅ s j) = if j ∈ r then F.comp (B₅ s j)
        else (R₇ N₂ (q j)).comp selectedV7150Product) ∧
      ∀ r j, (D r).HomotopicRel (D (r.erase j)) b₉ := by
  let V := fun j => (R₇ N₂ (q j)).comp selectedV7150Product
  have rim (j) (x) (h : x ∈ b₉) : V j x = F (B₅ s j x) := by
    change R₇ N₂ (q j) (selectedV7150Product x) = F.comp (B₅ s j) x
    rw [tiles,← selectedV7150RimProduct x h] <;> rfl
  have coh (i j : Tile s) (x y : T₈) (e : B₅ s i x = B₅ s j y) : V i x = V j y := by
    rcases selectedV7150Meet s i j x y e with ⟨rfl,rfl⟩|⟨a,b⟩
    · rfl
    exact (rim i x a).trans ((congrArg F e).trans (rim j y b).symm)
  obtain ⟨G,k,_⟩ := selectedV7146Glue _ (selectedV7150Cover s z o) V coh
  have patch (j) : G.comp (B₅ s j) = (R₇ N₂ (q j)).comp selectedV7150Product :=
    ContinuousMap.ext (k j)
  have h (j) : (F.comp (B₅ s j)).HomotopicRel (G.comp (B₅ s j)) b₉ := by
    rw [tiles,patch]
    exact selectedV7150Smooth (K := N₂) (q j)
  obtain ⟨D,a,_,b,c⟩ := selectedV7150Patches s z o F G h
  exact ⟨D,a,fun r j => by rw [b,patch],c⟩

theorem selectedV7150Terminal (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (F G : C(T₈,X₀)) (l : List ℤ), (e₈ γ).HomotopicRel F b₉ ∧
        (∀ j, (F.comp (B₅ s j)).HomotopicRel (G.comp (B₅ s j)) b₉) ∧
        G.HomotopicRel (e₈ (selectedV7146Word l)) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  let C₅ := {γ : Γ₈ // SelectedV7139Closed γ}
  choose F G l a h b using fun c : C₅ => data c.val c.property
  choose D startD last patchD move using fun c => selectedV7150Patches s z o (F c) (G c) (h c)
  let S := C₅ × Finset (Tile s)
  let step := fun u v : S => ∃ j ∈ u.2, v = (u.1,u.2.erase j)
  apply selectedV7149Terminal (fun u : S => u.2) (fun u => D u.1 u.2) step
  · rintro u _ ⟨j,p,rfl⟩
    exact ⟨j,p,rfl⟩
  · rintro u _ ⟨j,_,rfl⟩
    exact move u.1 u.2 j
  · intro γ c
    refine ⟨(⟨γ,c⟩,Finset.univ),?_⟩
    change (e₈ γ).HomotopicRel (D ⟨γ,c⟩ Finset.univ) b₉
    rw [startD]
    exact a ⟨γ,c⟩
  · rintro u ⟨j,p⟩
    exact ⟨(u.1,u.2.erase j),j,p,rfl⟩
  intro u e
  refine ⟨l u.1,?_⟩
  change u.2 = ∅ at e
  change (D u.1 u.2).HomotopicRel _ b₉
  rw [e,last]
  exact b u.1

section Comparison
variable {A B X Y : SSet.{0}}
local notation "U₆" => sSetTopAdj.unit.app
local notation "Sing₆" => TopCat.toSSet.obj

theorem selectedV7150Retract (T : TopCat.{0}) :
    U₆ (Sing₆ T) ≫ TopCat.toSSet.map (sSetTopAdj.counit.app T) = 𝟙 (Sing₆ T) :=
  sSetTopAdj.right_triangle_components T

theorem selectedV7150Cylinder (T : TopCat.{0}) (i j : A ⟶ B) (f g : A ⟶ Sing₆ T)
    (F : B ⟶ Sing₆ (SSet.toTop.obj (Sing₆ T)))
    (a : i ≫ F = f ≫ U₆ (Sing₆ T)) (b : j ≫ F = g ≫ U₆ (Sing₆ T)) :
    ∃ H : B ⟶ Sing₆ T, i ≫ H = f ∧ j ≫ H = g := by
  refine ⟨F ≫ TopCat.toSSet.map (sSetTopAdj.counit.app T),?_,?_⟩
  · rw [← Category.assoc,a]
    exact (Category.assoc f _ _).trans ((congrArg (fun w : Sing₆ T ⟶ Sing₆ T => f ≫ w)
      (selectedV7150Retract T)).trans (Category.comp_id f))
  rw [← Category.assoc,b]
  exact (Category.assoc g _ _).trans ((congrArg (fun w : Sing₆ T ⟶ Sing₆ T => g ≫ w)
    (selectedV7150Retract T)).trans (Category.comp_id g))

theorem selectedV7150Lift (T V : TopCat.{0}) (p : T ⟶ V) (j : X ⟶ Y)
    (f : X ⟶ Sing₆ T) (g : Y ⟶ Sing₆ V) (sq : CommSq f j (TopCat.toSSet.map p) g)
    (F : Y ⟶ Sing₆ (SSet.toTop.obj (Sing₆ T)))
    (a : j ≫ F = f ≫ U₆ (Sing₆ T))
    (b : F ≫ TopCat.toSSet.map (SSet.toTop.map (TopCat.toSSet.map p)) = g ≫ U₆ (Sing₆ V)) :
    sq.HasLift := by
  refine CommSq.HasLift.mk' { l := F ≫ TopCat.toSSet.map (sSetTopAdj.counit.app T), fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,a]
    exact (Category.assoc f _ _).trans ((congrArg (fun w : Sing₆ T ⟶ Sing₆ T => f ≫ w)
      (selectedV7150Retract T)).trans (Category.comp_id f))
  have nat : SSet.toTop.map (TopCat.toSSet.map p) ≫ sSetTopAdj.counit.app V =
      sSetTopAdj.counit.app T ≫ p := sSetTopAdj.counit.naturality p
  have w : TopCat.toSSet.map (sSetTopAdj.counit.app T) ≫ TopCat.toSSet.map p =
      TopCat.toSSet.map (SSet.toTop.map (TopCat.toSSet.map p)) ≫ TopCat.toSSet.map (sSetTopAdj.counit.app V) :=
    (TopCat.toSSet.map_comp _ _).symm.trans ((congrArg (fun k : SSet.toTop.obj (Sing₆ T) ⟶ V =>
      TopCat.toSSet.map k) nat.symm).trans (TopCat.toSSet.map_comp _ _))
  refine (Category.assoc F _ _).trans ?_
  refine (congrArg (fun k : Sing₆ (SSet.toTop.obj (Sing₆ T)) ⟶ Sing₆ V => F ≫ k) w).trans ?_
  refine (Category.assoc F (TopCat.toSSet.map (SSet.toTop.map (TopCat.toSSet.map p)))
    (TopCat.toSSet.map (sSetTopAdj.counit.app V))).symm.trans ?_
  refine (congrArg (fun k : Y ⟶ Sing₆ (SSet.toTop.obj (Sing₆ V)) =>
    k ≫ TopCat.toSSet.map (sSetTopAdj.counit.app V)) b).trans ?_
  exact (Category.assoc g _ _).trans ((congrArg (fun k : Sing₆ V ⟶ Sing₆ V => g ≫ k)
    (selectedV7150Retract V)).trans (Category.comp_id g))

local notation "Row₉" => selectedV7125Row
local notation "res₉" => selectedV7125Restrict
local notation "const₂" => selectedV7126Const

open scoped SSet.modelCategoryQuillen
theorem selectedV7150Fibration (i : A ⟶ B) (v : A _⦋0⦌)
    (h : ∀ (n : ℕ) (p : Fin (n+2)) (f : (Λ[n+1,p] : SSet.{0}) ⟶ Row₉ B)
      (g : Δ[n+1] ⟶ Row₉ A), CommSq f Λ[n+1,p].ι (res₉ i) g →
      (¬ ∃ (a : (Λ[n+1,p] : SSet.{0}) ⟶ N₂) (b : Δ[n+1] ⟶ N₂),
        f = a ≫ const₂ B ∧ g = b ≫ const₂ A) →
      ∃ F : Δ[n+1] ⟶ Sing₆ (SSet.toTop.obj (Row₉ B)),
        Λ[n+1,p].ι ≫ F = f ≫ U₆ (Row₉ B) ∧
        F ≫ TopCat.toSSet.map (SSet.toTop.map (res₉ i)) = g ≫ U₆ (Row₉ A) ∧
        ∃ q : (Row₉ B) _⦋n+1⦌, (U₆ (Row₉ B)).app (op ⦋n+1⦌) q = SSet.yonedaEquiv F) :
    HomotopicalAlgebra.Fibration (res₉ i) := by
  apply selectedV7142Fibration i v
  intro n p f g sq nc
  exact (selectedV7149Frame i _ f g sq).mpr (h n p f g sq nc)

end Comparison

#print axioms selectedV7150Graph
#print axioms selectedV7150Face
#print axioms SelectedV7150Band
#print axioms selectedV7150Map
#print axioms selectedV7150Mesh
#print axioms selectedV7150Approx
#print axioms selectedV7150Rect
#print axioms selectedV7150Cover
#print axioms selectedV7150Inside
#print axioms selectedV7150Uniq
#print axioms selectedV7150Meet
#print axioms selectedV7150Rim
#print axioms selectedV7150Diagonal
#print axioms selectedV7150Flip
#print axioms selectedV7150Patches
#print axioms selectedV7150Weight
#print axioms selectedV7150Bounds
#print axioms selectedV7150Product
#print axioms selectedV7150RimProduct
#print axioms selectedV7150Smooth
#print axioms selectedV7150Remove
#print axioms selectedV7150Terminal
#print axioms selectedV7150Retract
#print axioms selectedV7150Cylinder
#print axioms selectedV7150Lift
#print axioms selectedV7150Fibration
end
end KUOS.Architecture.QiC60KanV7150
