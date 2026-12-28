import KUOS.Architecture.QiC60KanV7_174
import KUOS.Architecture.DependentOriginationEtaV139

/-! Anchored incidence, closure tests and finite detection of strict lifts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7175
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





theorem selectedV7175Pool (K : SSet.{0}) (n : ℕ) :
    ∃ x : S₂ n, (∀ i, x.val i ≠ 0) ∧
      ∀ y : SSet.toTop.obj K, ∃ Q : Finset (K _⦋n⦌),
        ∀ q, R₇ K q x = y → q ∈ Q := by
  obtain ⟨x,h⟩ := selectedV7145Center n
  refine ⟨x,h,?_⟩
  intro y
  obtain ⟨m,p,z,e⟩ := selectedV7143Present (K := K) y
  obtain ⟨V,_,_,read⟩ := selectedV7145Stars K n
  have fin : Finite (⦋n⦌ ⟶ ⦋m⦌) := by
    apply Finite.of_injective (fun f : ⦋n⦌ ⟶ ⦋m⦌ => (fun a : Fin (n+1) => (f a : Fin (m+1))))
    intro f g b
    apply ConcreteCategory.hom_ext
    exact congrFun b
  letI := Fintype.ofFinite (⦋n⦌ ⟶ ⦋m⦌)
  refine ⟨Finset.univ.image (fun f : ⦋n⦌ ⟶ ⦋m⦌ => K.map f.op p),?_⟩
  intro q a
  have b := (read n q x q).mpr ⟨𝟙 _,by rw [op_id,K.map_id]; rfl,fun i => h i⟩
  rw [a,← e] at b
  obtain ⟨f,l,_⟩ := (read m p z q).mp b
  exact Finset.mem_image.mpr ⟨f,Finset.mem_univ _,l⟩

theorem selectedV7175Detector (K : SSet.{0}) (F : S₂ n → SSet.toTop.obj K) :
    ∃ s : Finset (S₂ n), ∀ q : K _⦋n⦌,
      (∀ t ∈ s, R₇ K q t = F t) → ∀ t, R₇ K q t = F t := by
  obtain ⟨x,_,pool⟩ := selectedV7175Pool K n
  obtain ⟨Q,h⟩ := pool (F x)
  obtain ⟨s,d⟩ := selectedV7173Sample (fun (q : ↥Q) t => R₇ K q.val t = F t)
  refine ⟨insert x s,?_⟩
  intro q e
  exact d ⟨q,h q (e x (Finset.mem_insert_self _ _))⟩
    (fun t ht => e t (Finset.mem_insert_of_mem ht))

theorem selectedV7175Faces (K : SSet.{0}) (F : S₂ (n+1) → SSet.toTop.obj K) :
    ∃ s : Finset (Fin (n+2) × S₂ n), ∀ q : K _⦋n+1⦌,
      (∀ t ∈ s, R₇ K q (F₅ t.1 t.2) = F (F₅ t.1 t.2)) →
      ∀ j : Fin (n+2), ∀ t : S₂ n, R₇ K q (F₅ j t) = F (F₅ j t) := by
  choose s h using fun j : Fin (n+2) => selectedV7175Detector (n := n) K
    (fun t => F (F₅ j t))
  refine ⟨Finset.univ.biUnion (fun j => (s j).image (fun t => (j,t))),?_⟩
  intro q e j t
  have a (z : S₂ n) : R₇ K (K.map (δ₅ j).op q) z = R₇ K q (F₅ j z) :=
    selectedV7143Unit K (δ₅ j) q z
  refine (a t).symm.trans (h j (K.map (δ₅ j).op q) ?_ t)
  intro z hz
  exact (a z).trans (e (j,z) (Finset.mem_biUnion.mpr
    ⟨j,Finset.mem_univ _,Finset.mem_image.mpr ⟨z,hz,rfl⟩⟩))

theorem selectedV7175Strict (K : SSet.{0}) (F : Δ[n] ⟶ S₆ K) :
    (∃! f : Δ[n] ⟶ K, f ≫ U₆ K = F) ↔
    ∀ s : Finset (S₂ n), ∃ q : K _⦋n⦌, ∀ t ∈ s, R₇ K q t = selectedV7128Eval F t := by
  rw [selectedV7146Descent,selectedV7149Top]
  constructor
  · rintro ⟨q,h⟩ s
    refine ⟨q,fun t _ => ?_⟩
    exact ContinuousMap.congr_fun
      (congrArg (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)) h) t
  intro h
  obtain ⟨s,d⟩ := selectedV7175Detector (n := n) K (selectedV7128Eval F)
  obtain ⟨q,k⟩ := h s
  refine ⟨q,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (d q k)


theorem selectedV7175Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (w : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n)), ∀ s : Finset (Fin (n+2) × S₂ n), ∃ b : K _⦋n+1⦌, ∀ t ∈ s,
          R₇ K b (F₅ t.1 t.2) = selectedV7128Eval w.map (F₅ t.1 t.2))
    (test : ∀ y, ∃ r : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x),
      val r = y ∧ ∀ s : Finset (S₂ n), ∃ a : K _⦋n⦌, ∀ t ∈ s,
        R₇ K a t = selectedV7128Eval r.map t) :
    Function.Bijective cmp := by
  refine ⟨selectedV7158Inject cl onto eq cmp ?_,selectedV7151Surject cl val cmp nat ?_⟩
  · intro f g e
    obtain ⟨w,k⟩ := lift f g e
    obtain ⟨s,d⟩ := selectedV7175Faces (n := n) K (selectedV7128Eval w.map)
    obtain ⟨b,h⟩ := k s
    exact ⟨w,b,d b h⟩
  intro y
  obtain ⟨r,value,k⟩ := test y
  obtain ⟨s,d⟩ := selectedV7175Detector (n := n) K (selectedV7128Eval r.map)
  obtain ⟨a,h⟩ := k s
  refine ⟨r,value,a,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (d a h)

theorem selectedV7175Obstruction :
    ∃ (F : Δ[0] ⟶ S₆ N₂) (s : Finset (S₂ 0)),
      ¬ ∃ q : N₂ _⦋0⦌, ∀ t ∈ s, R₇ N₂ q t = selectedV7128Eval F t := by
  by_contra bad
  have h (F : Δ[0] ⟶ S₆ N₂) (s : Finset (S₂ 0)) :
      ∃ q : N₂ _⦋0⦌, ∀ t ∈ s, R₇ N₂ q t = selectedV7128Eval F t :=
    Classical.byContradiction (fun e => bad ⟨F,s,e⟩)
  apply selectedV7170MissingVertex
  intro y
  let E := SSet.yonedaEquiv (X := S₆ N₂) (n := ⦋0⦌)
  have k := (selectedV7175Strict N₂ (E.symm y)).mpr (h (E.symm y))
  obtain ⟨q,e⟩ := (selectedV7149Top N₂ _).mp ((selectedV7146Descent N₂ _).mp k)
  exact ⟨q,e.trans (E.apply_symm_apply y)⟩

theorem selectedV7175Extension {A : SSet.{0}} (i : A ⟶ Δ[n]) (g : A ⟶ K)
    (unique : ∀ F H : Δ[n] ⟶ S₆ K, i ≫ F = g ≫ U₆ K → i ≫ H = g ≫ U₆ K → F = H) :
    (∃! f : Δ[n] ⟶ K, i ≫ f = g) ↔
    ∃ F : Δ[n] ⟶ S₆ K, i ≫ F = g ≫ U₆ K ∧
      ∀ s : Finset (S₂ n), ∃ q : K _⦋n⦌, ∀ t ∈ s, R₇ K q t = selectedV7128Eval F t := by
  have comp (f : Δ[n] ⟶ K) (e : i ≫ f = g) : i ≫ (f ≫ U₆ K) = g ≫ U₆ K :=
    (Category.assoc i f (U₆ K)).symm.trans (congrArg (fun a : A ⟶ K => a ≫ U₆ K) e)
  constructor
  · rintro ⟨f,e,_⟩
    refine ⟨f ≫ U₆ K,comp f e,(selectedV7175Strict K _).mp ?_⟩
    exact ⟨f,rfl,fun y h => selectedV7145Faithful K y f h⟩
  rintro ⟨F,e,h⟩
  obtain ⟨f,d,_⟩ := (selectedV7175Strict K F).mpr h
  have eq : (i ≫ f) ≫ U₆ K = g ≫ U₆ K :=
    (Category.assoc i f (U₆ K)).trans ((congrArg (fun a : Δ[n] ⟶ S₆ K => i ≫ a) d).trans e)
  refine ⟨f,selectedV7145Faithful K (i ≫ f) g eq,?_⟩
  intro y hy
  exact selectedV7145Faithful K y f ((unique _ F (comp y hy) e).trans d.symm)

def coherent175 {D : Type} (E : D → D → G₀) : Prop :=
  ∀ i j k, E i j + E j k = E i k + a₀ 2

theorem selectedV7175Potential {D : Type} (a : D) (E : D → D → G₀) (h : coherent175 E) :
    ∃! P : D → G₀, P a = 0 ∧ ∀ i j, E i j = P j - P i + a₀ 2 := by
  let P := fun i => E a i - a₀ 2
  have k : E a a = a₀ 2 := add_left_cancel (h a a a)
  refine ⟨P,⟨sub_eq_zero.mpr k,?_⟩,?_⟩
  · intro i j
    calc
      E i j = (E a i + E i j) - E a i := by abel
      _ = P j - P i + a₀ 2 := by rw [h a i j]; unfold P; abel
  rintro Q ⟨z,b⟩
  funext i
  unfold P
  rw [b a i,z,sub_zero,add_sub_cancel_right]

theorem selectedV7175Realize {D : Type} (a : D) (E : D → D → G₀) :
    coherent175 E ↔ ∃ F : D → Γ₈, C₉ (F a) = 0 ∧ ∀ i j, C₉ (edge174 F i j) = E i j := by
  constructor
  · intro h
    obtain ⟨P,⟨z,k⟩,_⟩ := selectedV7175Potential a E h
    choose F e using fun i => selectedV7159Onto (P i)
    refine ⟨F,(e a).trans z,?_⟩
    intro i j
    rw [selectedV7174Edge,e,e,k i j]
  rintro ⟨F,_,d⟩ i j k
  rw [← d i j,← d j k,← d i k,selectedV7174Edge,selectedV7174Edge,selectedV7174Edge]
  abel

theorem selectedV7175Anchor {D : Type} (a : D) (F H : D → Γ₈) (z : stage171 (F a) (H a))
    (h : ∀ i j, stage171 (edge174 F i j) (edge174 H i j)) :
    ∀ i, stage171 (F i) (H i) := by
  intro i
  have e := (selectedV7174Translate F H a).mp h i
  rw [(selectedV7171Stage _ _).mp z,sub_self] at e
  exact (selectedV7171Stage _ _).mpr (sub_eq_zero.mp e).symm

theorem selectedV7175Fixed {D : Type} (F : D → Γ₈) (s : Equiv.Perm D) (c : D) (sc : s c = c) :
    (∀ i j, stage171 (edge174 F i j) (edge174 F (s i) (s j))) ↔
      ∀ i, stage171 (F i) (F (s i)) := by
  constructor
  · exact selectedV7175Anchor c F (F ∘ s) ((selectedV7171Stage _ _).mpr (by simp [sc]))
  intro h i j
  rw [selectedV7171Stage,selectedV7174Edge,selectedV7174Edge,
    (selectedV7171Stage _ _).mp (h i),(selectedV7171Stage _ _).mp (h j)]

theorem selectedV7175Single {D : Type} {a b c : D} {s : Equiv.Perm D} {F : D → Γ₈}
    {γ : Γ₈} (sa : s a = b) (sc : s c = c) (A : F a = Path.refl z₀) (B : F b = γ) :
    stage171 (edge174 F c a) (edge174 F (s c) (s a)) ↔ C₉ γ = 0 := by
  rw [sc,sa,selectedV7171Stage,selectedV7174Edge,selectedV7174Edge,A,B,selectedV7159Zero]
  constructor
  · intro h
    have e := congrArg (fun x => x + C₉ (F c)) (add_right_cancel h)
    simpa only [sub_add_cancel] using e.symm
  intro h
  rw [h]

theorem selectedV7175Orbit (q : N₂ _⦋2⦌) {γ u v w : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) q p x)
      (s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)),
      a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∃ F : SelectedV7158Occurrence (K := N₂) q p x → Γ₈,
        F a = Path.refl z₀ ∧ F b = γ ∧ F c = sq172 γ ∧ pattern174 a b c s t F u v w ∧
        (stage171 (edge174 F c a) (edge174 F (s c) (s a)) ↔
          stage171 (edge174 F a (s a)) (edge174 F b (s b)) ∧
          stage171 (edge174 F a (t a)) (edge174 F b (t b)) ∧
          stage171 (edge174 F b (t b)) (edge174 F c (t c))) ∧
        (stage171 (edge174 F c a) (edge174 F (s c) (s a)) ↔ supported172 v w q) := by
  obtain ⟨p,x,a,b,c,s,t,ab,bc,ac,i,j,sa,sb,sc,ta,tb,tc,F,A,B,C,P⟩ :=
    selectedV7174Incidence q h l r
  refine ⟨p,x,a,b,c,s,t,ab,bc,ac,i,j,sa,sb,sc,ta,tb,tc,F,A,B,C,P,?_,?_⟩
  · rw [selectedV7175Single sa sc A B,← selectedV7174Swap k h l r P,
      ← selectedV7174Cycle k h l r P,selectedV7173Joint k h]
  rw [selectedV7175Single sa sc A B,selectedV7173Descent k l r q]

theorem selectedV7175Common (δ ε : Γ₈) :
    ∃ s : Finset (Σ i : ℕ, (N₂) _⦋i⦌), ∀ x : T₈,
      ∃ (j : ↥s) (u v : S₂ j.val.1),
        R₇ N₂ j.val.2 u = e₈ δ x ∧
        R₇ N₂ j.val.2 v = e₈ ε x ∧
        (x ∈ b₉ → u = v ∧ ∀ z, R₇ N₂ j.val.2 z = o₀) := by
  let F := e₈ δ
  let G := e₈ ε
  obtain ⟨s,h⟩ := selectedV7166Finite N₂ (Set.range F ∪ Set.range G)
    ((isCompact_range F.continuous).union (isCompact_range G.continuous))
  let J := ↥s × ↥s
  choose w f g hw hg _ using fun i : J => selectedV7166Join i.1.val.2 i.2.val.2
  let W : J → (Σ i : ℕ, (N₂) _⦋i⦌) :=
    fun i => ⟨i.1.val.1+i.2.val.1+1,w i⟩
  let B : (Σ i : ℕ, (N₂) _⦋i⦌) := ⟨1,selectedV7124Base 1⟩
  let S := insert B (Finset.univ.image W)
  refine ⟨S,?_⟩
  intro x
  by_cases b : x ∈ b₉
  · refine ⟨⟨B,Finset.mem_insert_self _ _⟩,V₅ 0,V₅ 0,?_,?_,fun _ => ⟨rfl,selectedV7166Base 1⟩⟩
    · exact (selectedV7166Base 1 _).trans (selectedV7146Rim _ x b).symm
    exact (selectedV7166Base 1 _).trans (selectedV7146Rim _ x b).symm
  obtain ⟨i,u,_,l⟩ := h (F x) (.inl ⟨x,rfl⟩)
  obtain ⟨j,v,_,r⟩ := h (G x) (.inr ⟨x,rfl⟩)
  let p : J := (i,j)
  have mem : W p ∈ S := Finset.mem_insert_of_mem
    (Finset.mem_image.mpr ⟨p,Finset.mem_univ _,rfl⟩)
  refine ⟨⟨W p,mem⟩,M₂ (f p) u,M₂ (g p) v,?_,?_,fun e => (b e).elim⟩
  · exact (selectedV7143Unit N₂ (f p) (w p) u).symm.trans
      ((congrArg (fun q => R₇ N₂ q u) (hw p)).trans l)
  exact (selectedV7143Unit N₂ (g p) (w p) v).symm.trans
    ((congrArg (fun q => R₇ N₂ q v) (hg p)).trans r)

def raw175 (δ ε : Γ₈) {n : ℕ} (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))) : Prop :=
  (∀ x, ∃ j u v, (x,u,v) ∈ G j) ∧
  (∀ j x u v, (x,u,v) ∈ G j → R₇ N₂ (q j) u = e₈ δ x ∧
    R₇ N₂ (q j) v = e₈ ε x ∧ (x ∈ b₉ → u = v))

theorem selectedV7175Raw (δ ε : Γ₈) :
    ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
      (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))), raw175 δ ε d q G := by
  obtain ⟨s,h⟩ := selectedV7175Common δ ε
  let E := Fintype.equivFin ↥s
  let d := fun i => (E.symm i).val.1
  let q : ∀ i, (N₂) _⦋d i⦌ := fun i => (E.symm i).val.2
  let G := fun i => setOf fun z : T₈ × S₂ (d i) × S₂ (d i) =>
    R₇ N₂ (q i) z.2.1 = e₈ δ z.1 ∧ R₇ N₂ (q i) z.2.2 = e₈ ε z.1 ∧
    (z.1 ∈ b₉ → z.2.1 = z.2.2)
  refine ⟨_,d,q,G,?_,fun _ _ _ _ e => e⟩
  intro x
  obtain ⟨j,u,v,l,r,b⟩ := h x
  obtain ⟨i,rfl⟩ := E.symm.surjective j
  exact ⟨i,u,v,l,r,fun e => (b e).1⟩

theorem selectedV7175Continuous {D : Type} (a b c : D) (V : D → C(T₈,X₀))
    (F : T₈ → X₀) (h : ∀ x, supported169 a b c (fun i => V i x = F x)) :
    Continuous F := by
  rw [continuous_iff_isClosed]
  intro S k
  have e : F ⁻¹' S = setOf fun x => supported169 a b c (fun i => V i x ∈ S) := by
    ext x
    change F x ∈ S ↔ supported169 a b c (fun i => V i x ∈ S)
    constructor
    · intro u
      have mem {y : X₀} (p : y = F x) : y ∈ S := p.symm ▸ u
      rcases h x with ⟨l,r⟩ | ⟨l,r⟩ | ⟨l,r⟩
      · exact Or.inl ⟨mem l,mem r⟩
      · exact Or.inr (Or.inl ⟨mem l,mem r⟩)
      exact Or.inr (Or.inr ⟨mem l,mem r⟩)
    intro v
    obtain ⟨i,l,r⟩ := selectedV7169Meet (h x) v
    exact l ▸ r
  rw [e]
  exact selectedV7169Closed a b c (fun i => V i ⁻¹' S) (fun i => k.preimage (V i).continuous)

def voted175 (δ ε : Γ₈) : Prop :=
  ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))), raw175 δ ε d q G ∧
    ∀ t ∈ ({α₈,β₈} : Set I), ∃ V : Fin 3 → C(T₈,X₀), ∀ j x u v, (x,u,v) ∈ G j →
      supported169 (0 : Fin 3) 1 2 (fun i => V i x = R₇ N₂ (q j) (L₇ u v t))

theorem selectedV7175Vote {δ ε : Γ₈} : voted175 δ ε ↔ patch174 δ ε := by
  constructor
  · rintro ⟨n,d,q,G,⟨cov,rim⟩,h⟩
    refine ⟨n,d,q,G,cov,rim,(selectedV7167Exact d q G cov).mp
      ((selectedV7168Exact d q G cov).mpr ?_)⟩
    have value (t : I) (ht : t ∈ ({α₈,β₈} : Set I)) :
        ∃ A : C(T₈,X₀), ∀ j x u v, (x,u,v) ∈ G j → R₇ N₂ (q j) (L₇ u v t) = A x := by
      obtain ⟨V,p⟩ := h t ht
      choose j u v e using cov
      let F := fun x => R₇ N₂ (q (j x)) (L₇ (u x) (v x) t)
      have m := fun x => p (j x) x (u x) (v x) (e x)
      refine ⟨⟨F,selectedV7175Continuous 0 1 2 V F m⟩,?_⟩
      intro i x w z l
      obtain ⟨_,a,b⟩ := selectedV7169Meet (p i x w z l) (m x)
      exact a.symm.trans b
    obtain ⟨A,l⟩ := value α₈ (Set.mem_insert _ _)
    obtain ⟨B,r⟩ := value β₈ (Set.mem_insert_of_mem _ rfl)
    exact ⟨A,B,fun i x u v e => ⟨l i x u v e,r i x u v e⟩⟩
  rintro ⟨n,d,q,G,cov,rim,h⟩
  obtain ⟨H,e⟩ := (selectedV7167Exact d q G cov).mpr h
  refine ⟨n,d,q,G,⟨cov,rim⟩,?_⟩
  intro t _
  let V : C(T₈,X₀) := ⟨fun x => H (t,x),H.continuous.comp (continuous_const.prodMk continuous_id)⟩
  exact ⟨fun _ => V,fun i x u v l => Or.inl ⟨e i x u v l t,e i x u v l t⟩⟩

theorem selectedV7175Chain {δ ε : Γ₈} (h : _root_.Relation.ReflTransGen voted175 δ ε) :
    _root_.Relation.ReflTransGen patch174 δ ε := by
  induction h with
  | refl => exact .refl
  | tail _ l ih => exact .tail ih (selectedV7175Vote.mp l)

theorem selectedV7175DoubleTriple {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (s : _root_.Relation.ReflTransGen voted175 (normalized173 v) (normalized173 w)) :
    spherical173 (sq172 u) ∧ spherical173 (cube172 u) :=
  (selectedV7174Generate k h l r (selectedV7175Chain s) (selectedV7124Base 2)).2

theorem selectedV7175Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ v w : Γ₈, track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
        _root_.Relation.ReflTransGen voted175 (normalized173 v) (normalized173 w)) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7174Kernel
  intro γ k
  obtain ⟨v,w,h,l,s⟩ := data γ k
  exact ⟨v,w,h,l,selectedV7175Chain s⟩

#print axioms selectedV7175Pool
#print axioms selectedV7175Detector
#print axioms selectedV7175Faces
#print axioms selectedV7175Strict
#print axioms selectedV7175Compare
#print axioms selectedV7175Obstruction
#print axioms selectedV7175Extension
#print axioms selectedV7175Potential
#print axioms selectedV7175Realize
#print axioms selectedV7175Anchor
#print axioms selectedV7175Fixed
#print axioms selectedV7175Single
#print axioms selectedV7175Orbit
#print axioms selectedV7175Common
#print axioms selectedV7175Raw
#print axioms selectedV7175Continuous
#print axioms selectedV7175Vote
#print axioms selectedV7175Chain
#print axioms selectedV7175DoubleTriple
#print axioms selectedV7175Kernel
end
end KUOS.Architecture.QiC60KanV7175
