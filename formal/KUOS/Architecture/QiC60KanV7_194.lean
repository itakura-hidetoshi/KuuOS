import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_193
import KUOS.Architecture.DependentOriginationEtaV139

/-! Closed nearest branches, compact plans and finite exclusion tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7194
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

section Switch
variable (q : N₂ _⦋m⦌) (z : X₀) (F : I → X₀)
  (H : Fin (m+1) → S₂ m → I → X₀)

def branch194 (a : Fin (m+1)) : Set (S₂ m) :=
  {u | ∃ v ∈ fiber193 (K := N₂) q z,
    (∀ w ∈ fiber193 (K := N₂) q z, dist u v ≤ dist u w) ∧ ∀ t, H a v t = F t}

theorem selectedV7194Branch (c : ∀ a t, Continuous fun u => H a u t) (a : Fin (m+1)) :
    IsClosed (branch194 q z F H a) := by
  let L := fiber193 (K := N₂) q z
  let D := setOf fun p : S₂ m × S₂ m => p.2 ∈ L ∧
    (∀ w ∈ L, dist p.1 p.2 ≤ dist p.1 w) ∧ ∀ t, H a p.2 t = F t
  have d : IsClosed (setOf fun p : S₂ m × S₂ m => ∀ w ∈ L, dist p.1 p.2 ≤ dist p.1 w) := by
    simp only [Set.setOf_forall]
    exact isClosed_iInter fun _ => isClosed_iInter fun _ =>
      isClosed_le (continuous_fst.dist continuous_snd) (continuous_fst.dist continuous_const)
  have e : IsClosed (setOf fun p : S₂ m × S₂ m => ∀ t, H a p.2 t = F t) := by
    simp only [Set.setOf_forall]
    exact isClosed_iInter fun t => (selectedV7193Single (F t)).preimage
      ((c a t).comp continuous_snd)
  have k : IsClosed D := ((selectedV7193Closed (K := N₂) q z).preimage continuous_snd).inter
    (d.inter e)
  have eq : branch194 q z F H a = Prod.fst '' D := by
    ext u
    constructor
    · rintro ⟨v,h,b,f⟩
      exact ⟨(u,v),⟨h,b,f⟩,rfl⟩
    rintro ⟨⟨u,v⟩,⟨h,b,f⟩,rfl⟩
    exact ⟨v,h,b,f⟩
  rw [eq]
  exact (k.isCompact.image continuous_fst).isClosed

theorem selectedV7194Center {u : S₂ m} (l : R₇ N₂ q u = z)
    {a : Fin (m+1)} (h : u ∈ branch194 q z F H a) : ∀ t, H a u t = F t := by
  obtain ⟨v,_,d,e⟩ := h
  have r := d u l
  rw [dist_self] at r
  exact (dist_le_zero.mp r).symm ▸ e

theorem selectedV7194Select (l : (fiber193 (K := N₂) q z).Nonempty)
    (h : rays193 z F)
    (e : ∀ a (u : S₂ m), (∀ i, u.val i ≠ 0 → a ≤ i) →
      ∀ t, H a u t = ray193 (K := N₂) q u a t) :
    ∃ p : S₂ m → Fin (m+1), ∀ u, u ∈ branch194 q z F H (p u) := by
  choose v hv d using selectedV7193Nearest (K := N₂) q z l
  choose p b f using fun u => h m q (v u) (hv u)
  exact ⟨p,fun u => ⟨v u,hv u,d u,fun t => (e _ _ (b u) t).trans (f u t)⟩⟩

theorem selectedV7194Switch (c : ∀ a t, Continuous fun u => H a u t)
    (p : S₂ m → Fin (m+1)) (s : ∀ u, u ∈ branch194 q z F H (p u))
    (u : S₂ m) (t : I) (h : ∀ i, u ∈ branch194 q z F H i → H i u t = H (p u) u t) :
    ContinuousAt (fun y => H (p y) y t) u := by
  apply tendsto_nhds.mpr
  intro U o e
  have k (i) : ∀ᶠ y in 𝓝 u, y ∈ branch194 q z F H i → H i y t ∈ U := by
    by_cases a : u ∈ branch194 q z F H i
    · have l : H i u t ∈ U := by rw [h i a]; exact e
      exact eventually_of_mem ((o.preimage (c i t)).mem_nhds l) fun _ m _ => m
    exact eventually_of_mem ((selectedV7194Branch q z F H c i).isOpen_compl.mem_nhds a)
      fun _ m b => (m b).elim
  filter_upwards [eventually_all.mpr k] with y hy
  exact hy (p y) (s y)

theorem selectedV7194Neighborhood (c : ∀ a t, Continuous fun u => H a u t)
    (p : S₂ m → Fin (m+1)) (s : ∀ u, u ∈ branch194 q z F H (p u))
    (V : Set (S₂ m)) (o : IsOpen V)
    (h : ∀ y ∈ V, ∀ i j, y ∈ branch194 q z F H i → y ∈ branch194 q z F H j →
      ∀ t, H i y t = H j y t) :
    ∀ u ∈ V, ∀ᶠ y in 𝓝 u, ∀ t, ContinuousAt (fun w => H (p w) w t) y := by
  intro u b
  filter_upwards [o.mem_nhds b] with y l t
  exact selectedV7194Switch q z F H c p s y t (fun i a => h y l i _ a (s y) t)

end Switch

theorem selectedV7194Common (q : N₂ _⦋m⦌) (r : N₂ _⦋n⦌) (u : S₂ m) (v : S₂ n)
    (e : R₇ N₂ q u = R₇ N₂ r v) :
    ∃ a b, u.val a ≠ 0 ∧ v.val b ≠ 0 ∧
      (∀ i, u.val i ≠ 0 → a ≤ i) ∧ (∀ j, v.val j ≠ 0 → b ≤ j) ∧
      ∀ t, ray193 (K := N₂) q u a t = ray193 (K := N₂) r v b t := by
  obtain ⟨a,_,p,x,h,l,k,d,f⟩ := selectedV7193Support (K := N₂) q u
  obtain ⟨b,_,s,y,g,j,i,w,z⟩ := selectedV7193Support (K := N₂) r v
  have c := selectedV7193Unique p s x y k i (d.symm.trans (e.trans w))
  exact ⟨a,b,h,g,l,j,fun t => (f t).trans ((c t).trans (z t).symm)⟩

abbrev Space194 := (T₈ → Fin P.size) × (∀ j : Fin P.size, T₈ → Triple j)

def valid194 : Set (Space194 P) :=
  {p | ∀ j y, p.1 y = j →
    (R₇ N₂ (P.cell j) (p.2 j y).1 = e₈ δ y ∧ R₇ N₂ (P.cell j) (p.2 j y).2.1 = e₈ ε y) ∧
    (y ∈ b₉ → (p.2 j y).1 = (p.2 j y).2.2 ∧ (p.2 j y).2.1 = (p.2 j y).2.2)}

def start194 : Space194 P := (P.idx,data181 P)

theorem selectedV7194Start : start194 P ∈ valid194 P :=
  fun j y h => ⟨P.ends j y h,P.rim j y h⟩

def build194 (p : Space194 P) (h : p ∈ valid194 P) : Plan178 δ ε :=
  ⟨P.size,P.dim,P.cell,p.1,fun j y => (p.2 j y).1,fun j y => (p.2 j y).2.1,
    fun j y => (p.2 j y).2.2,fun j y e => (h j y e).1,fun j y e => (h j y e).2⟩

theorem selectedV7194Index (y : T₈) (j : Fin P.size) :
    IsOpen (setOf fun p : Space194 P => p.1 y = j) := by
  have c : Continuous (fun p : Space194 P => p.1 y) := (continuous_apply y).comp continuous_fst
  exact (isOpen_discrete ({j} : Set (Fin P.size))).preimage c

theorem selectedV7194Coordinate (j : Fin P.size) (y : T₈) :
    Continuous (fun p : Space194 P => p.2 j y) :=
  (continuous_apply y).comp ((continuous_apply j).comp continuous_snd)

theorem selectedV7194Compact : IsCompact (valid194 P) := by
  apply IsClosed.isCompact
  have aux (j : Fin P.size) (y : T₈) :
      IsClosed (setOf fun p : Space194 P => p.1 y = j →
        (R₇ N₂ (P.cell j) (p.2 j y).1 = e₈ δ y ∧ R₇ N₂ (P.cell j) (p.2 j y).2.1 = e₈ ε y) ∧
        (y ∈ b₉ → (p.2 j y).1 = (p.2 j y).2.2 ∧ (p.2 j y).2.1 = (p.2 j y).2.2)) := by
    have c := selectedV7194Coordinate P j y
    have a := (selectedV7193Closed (K := N₂) (P.cell j) (e₈ δ y)).preimage c.fst
    have b := (selectedV7193Closed (K := N₂) (P.cell j) (e₈ ε y)).preimage c.snd.fst
    have r : IsClosed (setOf fun p : Space194 P => y ∈ b₉ →
        (p.2 j y).1 = (p.2 j y).2.2 ∧ (p.2 j y).2.1 = (p.2 j y).2.2) := by
      by_cases m : y ∈ b₉
      · simp only [m,true_implies]
        exact (isClosed_eq c.fst c.snd.snd).inter (isClosed_eq c.snd.fst c.snd.snd)
      simp [m]
    simp_rw [show ∀ (p : Space194 P) (A : Prop), (p.1 y = j → A) ↔ p.1 y ≠ j ∨ A from
      fun _ _ => imp_iff_not_or]
    exact (selectedV7194Index P y j).isClosed_compl.union ((a.inter b).inter r)
  unfold valid194
  rw [Set.setOf_forall]
  refine isClosed_iInter fun j => ?_
  rw [Set.setOf_forall]
  exact isClosed_iInter (aux j)

theorem selectedV7194Tracks (γ : Γ₈) :
    ∃ (v w : Γ₈) (P : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      (valid194 P).Nonempty ∧ IsCompact (valid194 P) := by
  obtain ⟨v,h⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,k⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨B,_⟩ := selectedV7178Plan (normalized173 v) (normalized173 w) (fun _ => 0)
  exact ⟨v,w,B,h,k,⟨_,selectedV7194Start B⟩,selectedV7194Compact B⟩

structure Rule194 where
  i : Fin P.size
  j : Fin P.size
  U : Set (T₈ × Triple i)
  V : Set (T₈ × Triple j)
  leftOpen : IsOpen U
  rightOpen : IsOpen V

def hit194 (j : Fin P.size) (U : Set (T₈ × Triple j)) (y : T₈) : Set (Space194 P) :=
  {p | p.1 y = j ∧ (y,p.2 j y) ∈ U}

theorem selectedV7194Hit (j : Fin P.size) (U : Set (T₈ × Triple j)) (o : IsOpen U) (y : T₈) :
    IsOpen (hit194 P j U y) :=
  (selectedV7194Index P y j).inter
    (o.preimage (continuous_const.prodMk (selectedV7194Coordinate P j y)))

def safe194 (R : Rule194 P) (y z : T₈) : Set (Space194 P) :=
  (hit194 P R.i R.U y ∩ hit194 P R.j R.V z)ᶜ

theorem selectedV7194Safe (R : Rule194 P) (y z : T₈) : IsClosed (safe194 P R y z) :=
  ((selectedV7194Hit P _ _ R.leftOpen y).inter
    (selectedV7194Hit P _ _ R.rightOpen z)).isClosed_compl

def screens194 (D : Set (Rule194 P)) : Prop :=
  ∀ (x : T₈) (i j : Fin P.size) (u : Triple i) (v : Triple j) b, ∀ t ∈ times,
    R₇ N₂ (P.cell i) (value181 P i b t u) ≠ R₇ N₂ (P.cell j) (value181 P j b t v) →
    ∃ (U : Set (T₈ × Triple i)) (V : Set (T₈ × Triple j)) (o : IsOpen U) (l : IsOpen V),
      (x,u) ∈ U ∧ (x,v) ∈ V ∧ (⟨i,j,U,V,o,l⟩ : Rule194 P) ∈ D

def finite194 (D : Set (Rule194 P)) : Prop :=
  ∀ (L : Finset (↥D)) (F : Finset T₈), ∃ p ∈ valid194 P,
    ∀ r ∈ L, ∀ y ∈ F, ∀ z ∈ F, p ∈ safe194 P r.val y z

theorem selectedV7194Limit (D : Set (Rule194 P)) (h : finite194 P D) :
    ∃ p ∈ valid194 P, ∀ r ∈ D, ∀ y z, p ∈ safe194 P r y z := by
  let C := fun a : ↥D × T₈ × T₈ => safe194 P a.1.val a.2.1 a.2.2
  have cl (a) : IsClosed (C a) := selectedV7194Safe P _ _ _
  have f (L : Finset (↥D × T₈ × T₈)) : (valid194 P ∩ ⋂ a ∈ L, C a).Nonempty := by
    obtain ⟨p,v,b⟩ := h (L.image Prod.fst)
      (L.image (fun a => a.2.1) ∪ L.image (fun a => a.2.2))
    refine ⟨p,v,Set.mem_iInter.mpr fun a => Set.mem_iInter.mpr fun e => ?_⟩
    exact b a.1 (Finset.mem_image.mpr ⟨a,e,rfl⟩)
      a.2.1 (Finset.mem_union_left _ (Finset.mem_image.mpr ⟨a,e,rfl⟩))
      a.2.2 (Finset.mem_union_right _ (Finset.mem_image.mpr ⟨a,e,rfl⟩))
  obtain ⟨p,v,b⟩ := (selectedV7194Compact P).inter_iInter_nonempty C cl f
  exact ⟨p,v,fun r e y z => Set.mem_iInter.mp b (⟨r,e⟩,y,z)⟩

theorem selectedV7194Paste (D : Set (Rule194 P)) (c : screens194 P D)
    (p : Space194 P) (h : p ∈ valid194 P) (e : ∀ r ∈ D, ∀ y z, p ∈ safe194 P r y z) :
    good178 (build194 P p h) := by
  let Q := build194 P p h
  apply (selectedV7179Local Q).mpr
  intro x
  apply (selectedV7192Limit Q x).mpr
  intro i j u v a b k t l
  by_contra m
  obtain ⟨U,V,o,w,g,f,d⟩ := c x i j u v k t l m
  obtain ⟨⟨y,s⟩,r,_,iy,sy⟩ := mem_closure_iff.mp a U o g
  obtain ⟨⟨z,q⟩,n,_,jz,qz⟩ := mem_closure_iff.mp b V w f
  change s = data181 Q i y at sy
  change q = data181 Q j z at qz
  subst s
  subst q
  exact e _ d y z ⟨⟨iy,r⟩,⟨jz,n⟩⟩

def pass194 (δ ε : Γ₈) : Prop :=
  ∃ (B : Plan178 δ ε) (D : Set (Rule194 B)), screens194 B D ∧ finite194 B D

theorem selectedV7194Descent : pass194 δ ε ↔ local192 δ ε := by
  rw [selectedV7192Exact]
  constructor
  · rintro ⟨B,D,c,h⟩
    obtain ⟨p,v,b⟩ := selectedV7194Limit B D h
    exact ⟨_,selectedV7194Paste B D c p v b⟩
  rintro ⟨B,g⟩
  let D := setOf fun r : Rule194 B => ∀ y z, start194 B ∈ safe194 B r y z
  refine ⟨B,D,?_,fun _ _ => ⟨_,selectedV7194Start B,fun r _ y _ z _ => r.property y z⟩⟩
  intro x i j u v b t a n
  have c := (selectedV7192Limit B x).mp ((selectedV7179Local B).mp g x)
  by_cases l : (x,u) ∈ closure (raw181 B Set.univ i)
  · have r : (x,v) ∉ closure (raw181 B Set.univ j) := fun e => n (c i j u v l e b t a)
    refine ⟨Set.univ,(closure (raw181 B Set.univ j))ᶜ,isOpen_univ,isClosed_closure.isOpen_compl,Set.mem_univ _,r,?_⟩
    intro y z k
    exact k.2.2 (subset_closure (show (z,data181 B j z) ∈ raw181 B Set.univ j from
      ⟨Set.mem_univ _,k.2.1,rfl⟩))
  refine ⟨(closure (raw181 B Set.univ i))ᶜ,Set.univ,isClosed_closure.isOpen_compl,isOpen_univ,l,Set.mem_univ _,?_⟩
  intro y z k
  exact k.1.2 (subset_closure (show (y,data181 B i y) ∈ raw181 B Set.univ i from
    ⟨Set.mem_univ _,k.1.1,rfl⟩))

def tracks194 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ v w : Γ₈, track172 γ.symm v ∧
    track172 (sq172 γ).symm w ∧ pass194 (normalized173 v) (normalized173 w)

theorem selectedV7194Cover : tracks194 ↔ cover192 := by
  unfold tracks194 cover192
  simp only [selectedV7194Descent]

theorem selectedV7194Kernel (h : tracks194) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) ∧ Function.Bijective a₀ :=
  selectedV7193Kernel (selectedV7193Cover.mpr (selectedV7194Cover.mp h))

theorem selectedV7194Refute (h : ¬ local192 δ ε) (D : Set (Rule194 P))
    (c : screens194 P D) :
    ∃ (L : Finset (↥D)) (F : Finset T₈), ∀ p ∈ valid194 P,
      ∃ r ∈ L, ∃ y ∈ F, ∃ z ∈ F, p ∉ safe194 P r.val y z := by
  have n : ¬ finite194 P D := fun k => h (selectedV7194Descent.mp ⟨P,D,c,k⟩)
  unfold finite194 at n
  push Not at n
  exact n

theorem selectedV7194NoGo :
    (∀ F : Finset T₈, ∃ Q : Plan178 (w₀ 0) (w₀ 1), ∀ x ∈ F, stable179 Q x) ∧
    ∀ (B : Plan178 (w₀ 0) (w₀ 1)) (D : Set (Rule194 B)), screens194 B D →
      ∃ (L : Finset (↥D)) (F : Finset T₈), ∀ p ∈ valid194 B,
        ∃ r ∈ L, ∃ y ∈ F, ∃ z ∈ F, p ∉ safe194 B r.val y z :=
  ⟨selectedV7193NoGo.1,fun B => selectedV7194Refute B selectedV7193NoGo.2⟩

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7194Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ∨
    ∃ γ : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      ∀ v w : Γ₈, track172 γ.symm v → track172 (sq172 γ).symm w →
        ∀ (B : Plan178 (normalized173 v) (normalized173 w)) (D : Set (Rule194 B)),
          screens194 B D → ¬ finite194 B D := by
  by_cases e : defect183 y = 0
  · exact Or.inl ((selectedV7183Milnor y).mpr e)
  obtain ⟨γ,t⟩ := selectedV7159Onto (defect183 y)
  have c := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp
    (by rw [t,selectedV7183Zero])
  refine Or.inr ⟨γ,t,c,?_⟩
  intro v w l r B D s h
  obtain ⟨Q,g⟩ := selectedV7192Exact.mp (selectedV7194Descent.mp ⟨B,D,s,h⟩)
  obtain ⟨x,_,b⟩ := selectedV7181Persistent (fun a => e (t.symm.trans a)) l r Q
    Set.univ dense_univ (Set.subset_univ _)
  exact b Q (fun _ _ _ _ _ => rfl) ((selectedV7179Local Q).mp g x)

theorem selectedV7194Higher (K : SSet.{0}) {Z : SSet.{0}} (i : Z ⟶ Δ[n]) (g : Z ⟶ K)
    {A : Type} [TopologicalSpace A] [CompactSpace A] (f : A → (Δ[n] ⟶ S₆ K))
    (b : ∀ a, i ≫ f a = g ≫ U₆ K)
    (c : ∀ S, IsClosed (setOf fun a => test176 K (f a) S))
    (p : ∀ S, ∃ a, test176 K (f a) S)
    (u : ∀ F G : Δ[n] ⟶ S₆ K, i ≫ F = g ≫ U₆ K → i ≫ G = g ≫ U₆ K →
      F ≠ G → ∃ S, ¬ test176 K F S ∨ ¬ test176 K G S) :
    ∃! H : Δ[n] ⟶ K, i ≫ H = g := by
  let C := fun S => setOf fun a => test176 K (f a) S
  have l (L : Finset (Finset (S₂ n))) : (Set.univ ∩ ⋂ S ∈ L, C S).Nonempty := by
    obtain ⟨a,q,h⟩ := p (L.biUnion id)
    refine ⟨a,Set.mem_univ _,Set.mem_iInter.mpr fun S => Set.mem_iInter.mpr fun e => ?_⟩
    exact ⟨q,fun t m => h t (Finset.mem_biUnion.mpr ⟨S,e,m⟩)⟩
  obtain ⟨a,_,k⟩ := isCompact_univ.inter_iInter_nonempty C c l
  have h : ∀ S, test176 K (f a) S := fun S => Set.mem_iInter.mp k S
  refine (selectedV7192Higher K i g).mpr ⟨f a,b a,h,?_⟩
  intro G e d
  obtain ⟨S,r⟩ := u G (f a) e (b a) d
  exact ⟨S,r.resolve_right (not_not.mpr (h S))⟩

def min194 (u : S₂ m) (a : Fin (m+1)) : Prop :=
  u.val a ≠ 0 ∧ ∀ i, u.val i ≠ 0 → a ≤ i

theorem selectedV7194Tie (q : N₂ _⦋m⦌) (r : N₂ _⦋n⦌) (z : X₀)
    (u : S₂ m) (v : S₂ n) (a : Fin (m+1)) (b : Fin (n+1))
    (l : u ∈ fiber193 (K := N₂) q z) (k : v ∈ fiber193 (K := N₂) r z)
    (h : min194 u a) (g : min194 v b) :
    ∀ t, ray193 (K := N₂) q u a t = ray193 (K := N₂) r v b t := by
  obtain ⟨i,j,x,y,p,s,f⟩ := selectedV7194Common q r u v
    ((show R₇ N₂ q u = z from l).trans (show R₇ N₂ r v = z from k).symm)
  have e := le_antisymm (h.2 i x) (p a h.1)
  have d := le_antisymm (g.2 j y) (s b g.1)
  rw [e,d]
  exact f

theorem selectedV7194Local {A : Type} [TopologicalSpace A] (q : N₂ _⦋m⦌)
    (r : N₂ _⦋n⦌) (u : A → S₂ m) (v : A → S₂ n) (a : A → Fin (m+1))
    (b : A → Fin (n+1)) (x : A)
    (e : ∀ᶠ y in 𝓝 x, R₇ N₂ q (u y) = R₇ N₂ r (v y))
    (l : ∀ᶠ y in 𝓝 x, min194 (u y) (a y)) (k : ∀ᶠ y in 𝓝 x, min194 (v y) (b y)) :
    ∀ᶠ y in 𝓝 x, ∀ t, ray193 (K := N₂) q (u y) (a y) t =
      ray193 (K := N₂) r (v y) (b y) t := by
  filter_upwards [e,l,k] with y h f g
  exact selectedV7194Tie q r (R₇ N₂ r (v y)) _ _ _ _ h rfl f g

theorem selectedV7194Edge :
    ∃ q : N₂ _⦋1⦌, ∀ a : S₂ 1 → Fin 2, (∀ u, min194 u (a u)) →
      ¬ ContinuousAt (fun u => ray193 (K := N₂) q u (a u) α₈) (V₅ 1) := by
  obtain ⟨q,_,r,d⟩ := selectedV7168Edge
  refine ⟨q,?_⟩
  intro a h c
  let u : S₂ 1 := V₅ 0
  let v : S₂ 1 := V₅ 1
  let f := fun y => ray193 (K := N₂) q y (a y) α₈
  have av : a v = 1 := by
    have k := (h v).1
    by_contra l
    exact k (by simp [v,_root_.stdSimplex.vertex,l])
  have endval : f v = o₀ := by
    unfold f ray193
    rw [av]
    exact (congrArg (R₇ N₂ q) (selectedV7147Fixed v α₈)).trans r
  let L := L₇ u v
  let G := fun s : I => L₇ (L s) u α₈
  have b : Continuous G := by
    apply Continuous.subtype_mk
    change Continuous (fun s : I => (1-(α₈).val) • (L s).val + (α₈).val • u.val)
    fun_prop
  have cf : ContinuousAt (fun s => f (L s)) (1 : I) := by
    have z : ContinuousAt f (L 1) := by rw [L.target]; exact c
    exact z.comp L.continuous.continuousAt
  have closed := selectedV7167Graph (K := N₂) (ContinuousMap.id X₀) q
  have t : R₇ N₂ q (G 1) = f (L 1) := by
    by_contra n
    have o : ∀ᶠ s in 𝓝 (1 : I), R₇ N₂ q (G s) ≠ f (L s) :=
      (cf.tendsto.prodMk_nhds (b.tendsto 1)).eventually
        (closed.isOpen_compl.eventually_mem (show (f (L 1),G 1) ∉
          (setOf fun w : X₀ × S₂ 1 => R₇ N₂ q w.2 = (ContinuousMap.id X₀) w.1) from n))
    have one : IsOpen ({1} : Set I) := by
      apply isOpen_iff_mem_nhds.mpr
      rintro s (rfl : s = 1)
      filter_upwards [o] with s bad
      change s = 1
      by_contra ne
      have nz : (L s).val 0 ≠ 0 := by
        change (1-s.val) * u.val 0 + s.val * v.val 0 ≠ 0
        have k : s.val ≠ 1 := fun z => ne (Subtype.ext z)
        simp [u,v,sub_ne_zero.mpr (Ne.symm k)]
      have z := le_antisymm ((h (L s)).2 0 nz) (Fin.zero_le _)
      apply bad
      unfold f ray193
      rw [z] <;> rfl
    obtain ⟨s,_,p,k⟩ := isPreconnected_closed_iff.mp
      (isPreconnected_univ : _root_.IsPreconnected (Set.univ : Set I)) _ _
      (show IsClosed ({1} : Set I) from isClosed_singleton) one.isClosed_compl
      (fun y _ => Classical.em (y ∈ ({1} : Set I)))
      ⟨1,Set.mem_univ _,rfl⟩ ⟨0,Set.mem_univ _,show (0 : I) ≠ 1 from zero_ne_one⟩
    exact k p
  unfold G at t
  rw [L.target,endval] at t
  have e : L₇ v u α₈ = L₇ u v β₈ := by
    apply Subtype.ext
    change (1-(1:ℝ)/3) • v.val + ((1:ℝ)/3) • u.val =
      (1-(2:ℝ)/3) • u.val + ((2:ℝ)/3) • v.val
    rw [show 1-(1:ℝ)/3 = 2/3 by norm_num,show 1-(2:ℝ)/3 = 1/3 by norm_num] <;> exact add_comm _ _
  rw [e] at t
  exact d β₈ (by change (0:ℝ) < 2/3; norm_num) (by change (2:ℝ)/3 < 1; norm_num) t

def edgeRay194 (q : N₂ _⦋1⦌) (a : Fin 2) (u : S₂ 1) :=
  ray193 (K := N₂) q u a

theorem selectedV7194EdgeSeparate (q : N₂ _⦋1⦌)
    (l : R₇ N₂ q (V₅ 0) = o₀)
    (d : R₇ N₂ q (L₇ (V₅ 0) (V₅ 1) α₈) ≠ o₀)
    (u : S₂ 1) (h : ∀ i, u.val i ≠ 0) :
    ∃ t ∈ times, edgeRay194 q 0 u t ≠ edgeRay194 q 1 u t := by
  obtain ⟨k,f,hf,p,w⟩ := (N₂).exists_nonDegenerate q
  obtain ⟨⟨s,b⟩⟩ := isSplitEpi_of_epi f
  have int (i : Fin 2) (t : I) (e : t ∈ times) :
      M₂ f (L₇ u (V₅ i) t) ∉ R₂ k := by
    apply (selectedV7153Interior p _).mp
    rw [← selectedV7145Pull,← w]
    refine ⟨s,?_,?_⟩
    · rw [w,← comp_apply,← Functor.map_comp,← op_comp,b,op_id,(N₂).map_id]
      rfl
    intro j
    have a := lt_of_le_of_ne (u.property.1 (s j)) (Ne.symm (h (s j)))
    have v := (V₅ i : S₂ 1).property.1 (s j)
    have ht : t.val < 1 := by
      rcases Set.mem_insert_iff.mp e with e|e
      · rw [e]
        change (1:ℝ)/3 < 1
        norm_num
      have et : t = β₈ := e
      rw [et]
      change (2:ℝ)/3 < 1
      norm_num
    change (1-t.val) * u.val (s j) + t.val * (V₅ i : S₂ 1).val (s j) ≠ 0
    exact ne_of_gt (add_pos_of_pos_of_nonneg (mul_pos (sub_pos.mpr ht) a)
      (mul_nonneg t.property.1 v))
  by_contra n
  push Not at n
  have eq (t : I) (e : t ∈ times) :
      L₇ (M₂ f u) (M₂ f (V₅ 0)) t = L₇ (M₂ f u) (M₂ f (V₅ 1)) t := by
    rw [← selectedV7147Affine,← selectedV7147Affine]
    apply selectedV7149Injective p (int 0 t e) (int 1 t e)
    rw [← selectedV7143Unit,← selectedV7143Unit,← w]
    exact n t e
  have r := (selectedV7168Two _ _ _ _ (eq α₈ (by simp)) (eq β₈ (by simp))).2
  apply d
  rw [← l,w,selectedV7143Unit,selectedV7143Unit,selectedV7147Affine,r,selectedV7147Fixed]

theorem selectedV7194NearestConflict :
    ∃ (q : N₂ _⦋1⦌) (u : S₂ 1),
      (∀ i, u ∈ branch194 q o₀ (fun _ => o₀) (edgeRay194 q) i) ∧
      ∃ t ∈ times, edgeRay194 q 0 u t ≠ edgeRay194 q 1 u t := by
  obtain ⟨q,l,r,d⟩ := selectedV7168Edge
  let H := edgeRay194 q
  let F := fun _ : I => o₀
  let L := L₇ (V₅ (0 : Fin 2)) (V₅ 1)
  have h : rays193 o₀ F := by
    obtain ⟨G,a⟩ := selectedV7193Ray N₂ o₀
    obtain ⟨_,_,b⟩ := a 1 (selectedV7124Base 1) (V₅ 0) (selectedV7166Base 1 _)
    have eq : G = F := funext fun t => (b t).symm.trans (selectedV7166Base 1 _)
    rw [← eq]
    exact a
  have cont (a : Fin 2) (t : I) : Continuous (fun u => H a u t) := by
    have c : Continuous (fun u : S₂ 1 => L₇ u (V₅ a) t) := by
      apply Continuous.subtype_mk
      change Continuous (fun u : S₂ 1 => (1-t.val) • u.val + t.val • (V₅ a : S₂ 1).val)
      fun_prop
    exact (R₇ N₂ q).continuous.comp c
  obtain ⟨p,b⟩ := selectedV7194Select q o₀ F H ⟨_,l⟩ h (fun _ _ _ _ => rfl)
  have cover : (Set.univ : Set I) ⊆ L ⁻¹' branch194 q o₀ F H 0 ∪ L ⁻¹' branch194 q o₀ F H 1 := by
    intro t _
    have z := b (L t)
    have two (i : Fin 2) : i = 0 ∨ i = 1 := by fin_cases i <;> simp
    rcases two (p (L t)) with e|e
    · rw [e] at z
      exact Or.inl z
    rw [e] at z
    exact Or.inr z
  have first : L 0 ∈ branch194 q o₀ F H 0 := by
    rw [L.source]
    refine ⟨V₅ 0,l,fun w _ => by rw [dist_self]; exact dist_nonneg,?_⟩
    intro t
    unfold H edgeRay194 ray193
    rw [selectedV7147Fixed]
    exact l
  have last : L 1 ∈ branch194 q o₀ F H 1 := by
    rw [L.target]
    refine ⟨V₅ 1,r,fun w _ => by rw [dist_self]; exact dist_nonneg,?_⟩
    intro t
    unfold H edgeRay194 ray193
    rw [selectedV7147Fixed]
    exact r
  obtain ⟨t,_,a,g⟩ := isPreconnected_closed_iff.mp
    (isPreconnected_univ : _root_.IsPreconnected (Set.univ : Set I)) _ _
    ((selectedV7194Branch q o₀ F H cont 0).preimage L.continuous)
    ((selectedV7194Branch q o₀ F H cont 1).preimage L.continuous)
    cover ⟨0,Set.mem_univ _,first⟩ ⟨1,Set.mem_univ _,last⟩
  have bad := d α₈ (by change (0:ℝ) < 1/3; norm_num) (by change (1:ℝ)/3 < 1; norm_num)
  have nt : t ≠ 0 := by
    intro e
    change L t ∈ branch194 q o₀ F H 1 at g
    rw [e,L.source] at g
    exact bad (selectedV7194Center q o₀ F H l g α₈)
  have no : t ≠ 1 := by
    intro e
    change L t ∈ branch194 q o₀ F H 0 at a
    rw [e,L.target] at a
    have k := selectedV7194Center q o₀ F H r a β₈
    have eq : L₇ (V₅ (1 : Fin 2)) (V₅ 0) β₈ = L α₈ := by
      apply Subtype.ext
      change (1-(2:ℝ)/3) • (V₅ 1 : S₂ 1).val + ((2:ℝ)/3) • (V₅ 0 : S₂ 1).val =
        (1-(1:ℝ)/3) • (V₅ 0 : S₂ 1).val + ((1:ℝ)/3) • (V₅ 1 : S₂ 1).val
      rw [show 1-(1:ℝ)/3 = 2/3 by norm_num,show 1-(2:ℝ)/3 = 1/3 by norm_num] <;> exact add_comm _ _
    exact bad ((congrArg (R₇ N₂ q) eq.symm).trans k)
  refine ⟨q,L t,?_,selectedV7194EdgeSeparate q l bad (L t) ?_⟩
  · intro i
    fin_cases i
    · exact a
    exact g
  intro i
  change (1-t.val) * (V₅ 0 : S₂ 1).val i + t.val * (V₅ 1 : S₂ 1).val i ≠ 0
  have k : t.val ≠ 1 := fun z => no (Subtype.ext z)
  have j : t.val ≠ 0 := fun z => nt (Subtype.ext z)
  fin_cases i
  · simpa using (sub_ne_zero.mpr (Ne.symm k))
  · simpa using j

def stableSet194 (x : T₈) : Set (Space194 P) :=
  {p | ∃ h : p ∈ valid194 P, stable179 (build194 P p h) x}

theorem selectedV7194Nonclosed :
    ∃ (B : Plan178 (Path.refl z₀) (Path.refl z₀)) (x : T₈),
      IsCompact (valid194 B) ∧ start194 B ∈ closure (stableSet194 B x) ∧
      start194 B ∉ stableSet194 B x ∧ ¬ IsClosed (stableSet194 B x) := by
  obtain ⟨f,_,k⟩ := selectedV7180Interior
  let x := f 0
  have nx : x ∉ b₉ := k 0
  obtain ⟨B,b⟩ := selectedV7180Spike x nx
  let s := fun (F : Finset T₈) (y : T₈) => if y ∈ F ∨ y ∈ b₉ then y else x
  let p : Finset T₈ → Space194 B := fun F =>
    (fun y => B.idx (s F y),fun j y => data181 B j (s F y))
  have valid (F) : p F ∈ valid194 B := by
    intro j y e
    refine ⟨B.ends j (s F y) e,?_⟩
    intro r
    exact B.rim j (s F y) e (by rw [show s F y = y from if_pos (.inr r)]; exact r)
  have cl : IsClosed b₉ :=
    ((isClosed_eq continuous_fst continuous_const).union
      (isClosed_eq continuous_fst continuous_const)).union
    ((isClosed_eq continuous_snd continuous_const).union
      (isClosed_eq continuous_snd continuous_const))
  have st (F) : p F ∈ stableSet194 B x := by
    have o := (F.erase x).finite_toSet.isClosed.union cl
    have n : x ∉ (↑(F.erase x) : Set T₈) ∪ b₉ :=
      fun h => h.elim (fun l => (Finset.mem_erase.mp l).1 rfl) nx
    have a : ∀ᶠ y in 𝓝 x, s F y = x := by
      filter_upwards [o.isOpen_compl.mem_nhds n] with y h
      unfold s
      split
      · rename_i m
        by_contra e
        exact h (m.elim (fun l => Or.inl (Finset.mem_erase.mpr ⟨e,l⟩)) Or.inr)
      rfl
    refine ⟨valid F,(selectedV7181Stable _ x).mpr ?_⟩
    intro i t _
    have c : ContinuousAt (fun _ : T₈ => obs181 B i t x) x := continuousAt_const
    apply c.congr
    filter_upwards [a] with y h
    change obs181 B i t x = obs181 B i t (s F y)
    rw [h]
  have lim : Tendsto p atTop (𝓝 (start194 B)) := by
    have e (y : T₈) : ∀ᶠ F : Finset T₈ in atTop, s F y = y := by
      filter_upwards [eventually_ge_atTop ({y} : Finset T₈)] with F h
      exact if_pos (Or.inl (h (Finset.mem_singleton_self y)))
    change Tendsto (fun F => ((p F).1,(p F).2)) atTop (𝓝 ((start194 B).1,(start194 B).2))
    apply Tendsto.prodMk_nhds
    · apply tendsto_pi_nhds.mpr
      intro y
      exact tendsto_const_nhds.congr' ((e y).mono fun F h =>
        show B.idx y = B.idx (s F y) by rw [h])
    apply tendsto_pi_nhds.mpr
    intro j
    apply tendsto_pi_nhds.mpr
    intro y
    exact tendsto_const_nhds.congr' ((e y).mono fun F h =>
      show data181 B j y = data181 B j (s F y) by rw [h])
  have d : start194 B ∈ closure (stableSet194 B x) :=
    mem_closure_of_tendsto lim (Eventually.of_forall st)
  have bad : start194 B ∉ stableSet194 B x := by
    rintro ⟨_,t⟩
    exact (b x).mp t rfl
  exact ⟨B,x,selectedV7194Compact B,d,bad,fun h => bad (h.closure_subset d)⟩

theorem selectedV7194Triangles :
    ∃ f : ℤ → (Δ[2] ⟶ N₂), Function.Injective f ∧
      ∀ z w : ℤ, ∀ i : Fin 3, stdSimplex.δ i ≫ f z = stdSimplex.δ i ≫ f w := by
  refine ⟨fun z => (selectedV7124Sphere z).map,?_,?_⟩
  · intro z w e
    apply selectedV7177Separate
    apply SSet.RelativeMorphism.ext
    exact congrArg (fun g : Δ[2] ⟶ N₂ => g ≫ U₆ N₂) e
  intro z w i
  apply selectedV7145Faithful N₂
  rw [Category.assoc,Category.assoc]
  exact selectedV7177Boundary z w i

theorem selectedV7194Spine :
    ¬ Function.Injective (fun f : Δ[2] ⟶ N₂ =>
      (stdSimplex.δ (0 : Fin 3) ≫ f,stdSimplex.δ (2 : Fin 3) ≫ f)) := by
  obtain ⟨f,j,h⟩ := selectedV7194Triangles
  intro k
  exact (zero_ne_one : (0 : ℤ) ≠ 1)
    (j (@k (f 0) (f 1) (Prod.ext (h 0 1 0) (h 0 1 2))))

#print axioms selectedV7194Branch
#print axioms selectedV7194Center
#print axioms selectedV7194Select
#print axioms selectedV7194Switch
#print axioms selectedV7194Neighborhood
#print axioms selectedV7194Common
#print axioms selectedV7194Start
#print axioms selectedV7194Index
#print axioms selectedV7194Coordinate
#print axioms selectedV7194Compact
#print axioms selectedV7194Tracks
#print axioms selectedV7194Hit
#print axioms selectedV7194Safe
#print axioms selectedV7194Limit
#print axioms selectedV7194Paste
#print axioms selectedV7194Descent
#print axioms selectedV7194Cover
#print axioms selectedV7194Kernel
#print axioms selectedV7194Refute
#print axioms selectedV7194NoGo
#print axioms selectedV7194Milnor
#print axioms selectedV7194Higher
#print axioms selectedV7194Tie
#print axioms selectedV7194Local
#print axioms selectedV7194Edge
#print axioms selectedV7194EdgeSeparate
#print axioms selectedV7194NearestConflict
#print axioms selectedV7194Nonclosed
#print axioms selectedV7194Triangles
#print axioms selectedV7194Spine
end
end KUOS.Architecture.QiC60KanV7194
