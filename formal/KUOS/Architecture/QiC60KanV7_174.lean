import KUOS.Architecture.QiC60KanV7_173
import KUOS.Architecture.DependentOriginationEtaV139

/-! Incidence potentials and the obstruction to uniform seam transport.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7174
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




def edge174 {D : Type} (F : D → Γ₈) (i j : D) : Γ₈ :=
  ((F i).symm.trans (F j)).trans (w₀ 2)

theorem selectedV7174Edge {D : Type} (F : D → Γ₈) (i j : D) :
    C₉ (edge174 F i j) = C₉ (F j) - C₉ (F i) + a₀ 2 := by
  unfold edge174
  rw [selectedV7159Add,selectedV7159Add,selectedV7173Reverse,selectedV7171Sphere,
    add_comm (-C₉ (F i)),sub_eq_add_neg]

theorem selectedV7174Chain {D : Type} (F : D → Γ₈) (i j k : D) :
    stage171 ((edge174 F i j).trans (edge174 F j k))
      ((edge174 F i k).trans (w₀ 2)) := by
  rw [selectedV7171Stage,selectedV7159Add,selectedV7159Add,selectedV7171Sphere,
    selectedV7174Edge,selectedV7174Edge,selectedV7174Edge]
  abel

theorem selectedV7174Natural {D : Type} (F : D → Γ₈) (g : Equiv.Perm D) (i j : D) :
    edge174 (F ∘ g) i j = edge174 F (g i) (g j) := rfl

theorem selectedV7174Translate {D : Type} (F G : D → Γ₈) (a : D) :
    (∀ i j, stage171 (edge174 F i j) (edge174 G i j)) ↔
      ∀ i, C₉ (G i) - C₉ (F i) = C₉ (G a) - C₉ (F a) := by
  constructor
  · intro h i
    have e := (selectedV7171Stage _ _).mp (h a i)
    rw [selectedV7174Edge,selectedV7174Edge] at e
    have k := add_right_cancel e
    calc
      C₉ (G i) - C₉ (F i) = (C₉ (G i) - C₉ (G a)) - (C₉ (F i) - C₉ (F a)) +
          (C₉ (G a) - C₉ (F a)) := by abel
      _ = C₉ (G a) - C₉ (F a) := by rw [k,sub_self,zero_add]
  intro h i j
  rw [selectedV7171Stage,selectedV7174Edge,selectedV7174Edge]
  apply congrArg (· + a₀ 2)
  have k := (h i).trans (h j).symm
  calc
    C₉ (F j) - C₉ (F i) = C₉ (G j) - C₉ (G i) + ((C₉ (G i) - C₉ (F i)) -
        (C₉ (G j) - C₉ (F j))) := by abel
    _ = C₉ (G j) - C₉ (G i) := by rw [k,sub_self,add_zero]

def pattern174 {D : Type} (a b c : D) (s t : Equiv.Perm D)
    (F : D → Γ₈) (u v w : Γ₈) : Prop :=
  stage171 (edge174 F a (s a)) u ∧ stage171 (edge174 F b (s b)) v ∧
  stage171 (edge174 F a (t a)) u ∧ stage171 (edge174 F b (t b)) u ∧
  stage171 (edge174 F c (t c)) w

theorem selectedV7174Label {D : Type} (a b c : D) (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c)
    (s t : Equiv.Perm D) (sa : s a = b) (sb : s b = a)
    (ta : t a = b) (tb : t b = c) (tc : t c = a)
    {γ u v w : Γ₈} (h : track172 γ u) (l : track172 γ.symm v)
    (r : track172 (sq172 γ).symm w) :
    ∃ F : D → Γ₈, F a = Path.refl z₀ ∧ F b = γ ∧ F c = sq172 γ ∧
      pattern174 a b c s t F u v w := by
  let F := fun i : D => if i = a then Path.refl z₀ else if i = b then γ else sq172 γ
  have A : F a = Path.refl z₀ := by simp [F]
  have B : F b = γ := by simp [F,Ne.symm ab]
  have C : F c = sq172 γ := by simp [F,Ne.symm ac,Ne.symm bc]
  refine ⟨F,A,B,C,?_⟩
  unfold pattern174
  rw [sa,sb,ta,tb,tc]
  have p : stage171 (edge174 F a b) u := by
    rw [selectedV7171Stage,selectedV7174Edge,A,B,selectedV7159Zero,sub_zero,selectedV7172Class h]
  refine ⟨p,?_,p,?_,?_⟩
  · rw [selectedV7171Stage,selectedV7174Edge,A,B,selectedV7159Zero,zero_sub,
      selectedV7172Class l,selectedV7173Reverse]
  · rw [selectedV7171Stage,selectedV7174Edge,B,C,selectedV7172Class h]
    unfold sq172
    rw [selectedV7159Add,add_sub_cancel_right]
  rw [selectedV7171Stage,selectedV7174Edge,A,C,selectedV7159Zero,zero_sub,
    selectedV7172Class r,selectedV7173Reverse]

theorem selectedV7174Incidence (q : N₂ _⦋2⦌) {γ u v w : Γ₈} (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) q p x)
      (s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)),
      a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∃ F : SelectedV7158Occurrence (K := N₂) q p x → Γ₈,
        F a = Path.refl z₀ ∧ F b = γ ∧ F c = sq172 γ ∧ pattern174 a b c s t F u v w := by
  obtain ⟨p,x,a,b,c,s,t,ab,bc,ac,i,j,sa,sb,sc,ta,tb,tc,_⟩ := selectedV7171Incidence q
  exact ⟨p,x,a,b,c,s,t,ab,bc,ac,i,j,sa,sb,sc,ta,tb,tc,
    selectedV7174Label a b c ab bc ac s t sa sb ta tb tc h l r⟩


theorem selectedV7174Swap {D : Type} {a b c : D} {s t : Equiv.Perm D} {F : D → Γ₈}
    {γ u v w : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (p : pattern174 a b c s t F u v w) :
    spherical173 (sq172 u) ↔ stage171 (edge174 F a (s a)) (edge174 F b (s b)) := by
  obtain ⟨A,B,_⟩ := p
  rw [(selectedV7173Fixed k h l r).1,selectedV7171Stage,selectedV7171Stage,
    (selectedV7171Stage _ _).mp A,(selectedV7171Stage _ _).mp B]

theorem selectedV7174Cycle {D : Type} {a b c : D} {s t : Equiv.Perm D} {F : D → Γ₈}
    {γ u v w : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (p : pattern174 a b c s t F u v w) :
    spherical173 (cube172 u) ↔
      stage171 (edge174 F a (t a)) (edge174 F b (t b)) ∧
      stage171 (edge174 F b (t b)) (edge174 F c (t c)) := by
  obtain ⟨_,_,A,B,C⟩ := p
  rw [(selectedV7173Fixed k h l r).2]
  rw [selectedV7171Stage,selectedV7171Stage,selectedV7171Stage,
    (selectedV7171Stage _ _).mp A,(selectedV7171Stage _ _).mp B,(selectedV7171Stage _ _).mp C]
  exact ⟨fun e => ⟨rfl,e⟩,fun e => e.2⟩

theorem selectedV7174Gap {γ u v w : Γ₈} (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    stage171 (v.trans w.symm) (normalized173 u) := by
  unfold normalized173
  rw [selectedV7171Stage,selectedV7159Add,selectedV7159Add,selectedV7173Reverse w,
    selectedV7172Class h,selectedV7172Class l,selectedV7172Class r,
    selectedV7173Reverse,selectedV7173Reverse,selectedV7171Sphere,map_neg]
  unfold sq172
  rw [selectedV7159Add]
  abel

theorem selectedV7174Corrected {γ u v w : Γ₈} (h : track172 γ u)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) (q : N₂ _⦋2⦌) :
    stage171 v ((normalized173 u).trans w) ∧
      supported172 v ((normalized173 u).trans w) q := by
  have e := (selectedV7171Stage _ _).mp (selectedV7174Gap h l r)
  rw [selectedV7159Add,selectedV7173Reverse,← sub_eq_add_neg] at e
  have z : C₉ v = C₉ ((normalized173 u).trans w) := by
    rw [selectedV7159Add,← e,sub_add_cancel]
  exact ⟨(selectedV7171Stage _ _).mpr z,(selectedV7172Support _ _ q).mpr (congrArg ρ₇ z)⟩

theorem selectedV7174Rigid {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (q : N₂ _⦋2⦌) :
    supported172 v w q ↔ stage171 (normalized173 u) (Path.refl z₀) := by
  have e := (selectedV7171Stage _ _).mp (selectedV7173Lift k h).2.2
  rw [selectedV7173Descent k l r q,selectedV7171Stage,e,selectedV7159Zero]

theorem selectedV7174Collision {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    stage171 v w ↔ spherical173 (sq172 u) ∧ spherical173 (cube172 u) := by
  have e := (selectedV7171Stage _ _).mp (selectedV7174Gap h l r)
  have a := (selectedV7171Stage _ _).mp (selectedV7173Lift k h).2.2
  rw [selectedV7159Add,selectedV7173Reverse,← sub_eq_add_neg,a] at e
  rw [selectedV7171Stage,selectedV7173Joint k h,← e,sub_eq_zero]

theorem selectedV7174NoGo {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (bad : C₉ γ ≠ 0) :
    ¬ stage171 v w ∧ (¬ stage171 u v ∨ ¬ stage171 u w) := by
  have ne : ¬ stage171 v w := fun e => bad ((selectedV7173Joint k h).mp
    ((selectedV7174Collision k h l r).mp e))
  refine ⟨ne,?_⟩
  by_cases a : stage171 u v
  · exact Or.inr fun b => ne ((selectedV7171Stage _ _).mpr
      (((selectedV7171Stage _ _).mp a).symm.trans ((selectedV7171Stage _ _).mp b)))
  exact Or.inl a


def patch174 (v₀ w₁ : Γ₈) : Prop :=
      ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
        (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))),
        (∀ x, ∃ j u v, (x,u,v) ∈ G j) ∧
        (∀ j x u v, (x,u,v) ∈ G j → R₇ N₂ (q j) u = e₈ v₀ x ∧
          R₇ N₂ (q j) v = e₈ w₁ x ∧ (x ∈ b₉ → u = v)) ∧
        ∀ i j x u v w z, (x,u,v) ∈ closure (G i) → (x,w,z) ∈ closure (G j) →
          Dense (setOf fun t : I => R₇ N₂ (q i) (L₇ u v t) = R₇ N₂ (q j) (L₇ w z t))

theorem selectedV7174Patch {v₀ w₁ : Γ₈} (data : patch174 v₀ w₁) : stage171 v₀ w₁ := by
  obtain ⟨n,d,q,G,cov,b,h⟩ := data
  obtain ⟨H,e,_⟩ := selectedV7167Glue d q G cov h
  refine ⟨{ toFun := H
            continuous_toFun := H.continuous
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro x
    obtain ⟨j,u,v,l⟩ := cov x
    rw [e j x u v (subset_closure l),(L₇ u v).source]
    exact (b j x u v l).1
  · intro x
    obtain ⟨j,u,v,l⟩ := cov x
    rw [e j x u v (subset_closure l),(L₇ u v).target]
    exact (b j x u v l).2.1
  intro t x hx
  obtain ⟨j,u,v,l⟩ := cov x
  change H (t,x) = e₈ v₀ x
  rw [e j x u v (subset_closure l),← (b j x u v l).2.2 hx,selectedV7147Fixed]
  exact (b j x u v l).1

inductive Steps174 : Γ₈ → Γ₈ → Prop where
  | initial174 (u : Γ₈) : Steps174 u u
  | extend174 {u v w : Γ₈} : Steps174 u v → patch174 v w → Steps174 u w

theorem selectedV7174Steps {u v : Γ₈} (s : Steps174 u v) : stage171 u v := by
  induction s with
  | initial174 x => exact (selectedV7171Stage x x).mpr rfl
  | extend174 _ h ih => exact selectedV7171Join _ _ _ ih (selectedV7174Patch h)

theorem selectedV7174Generate {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (s : Steps174 (normalized173 v) (normalized173 w)) (q : N₂ _⦋2⦌) :
    supported172 v w q ∧ spherical173 (sq172 u) ∧ spherical173 (cube172 u) := by
  have e := (selectedV7171Stage _ _).mp (selectedV7174Steps s)
  unfold normalized173 at e
  rw [selectedV7159Add,selectedV7159Add] at e
  have f := add_right_cancel e
  exact ⟨(selectedV7172Support v w q).mpr (congrArg ρ₇ f),
    (selectedV7174Collision k h l r).mp ((selectedV7171Stage _ _).mpr f)⟩

theorem selectedV7174Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ v w : Γ₈, track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
        Steps174 (normalized173 v) (normalized173 w)) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7173Kernel
  intro γ k
  obtain ⟨v,w,l,r,s⟩ := data γ k
  let q : N₂ _⦋2⦌ := selectedV7124Base 2
  obtain ⟨u,h⟩ := selectedV7172Exists γ
  exact ⟨v,w,q,l,r,(selectedV7174Generate k h l r s q).1⟩


theorem selectedV7174Single (q : N₂ _⦋m⦌) (u v : Γ₈)
    (a b : C(T₈,S₂ m)) (l : ∀ x, R₇ N₂ q (a x) = e₈ u x)
    (r : ∀ x, R₇ N₂ q (b x) = e₈ v x)
    (rim : ∀ x ∈ b₉, a x = b x) : patch174 u v := by
  let G := setOf fun z : T₈ × S₂ m × S₂ m => z.2.1 = a z.1 ∧ z.2.2 = b z.1
  have cl : IsClosed G :=
    (isClosed_eq (continuous_fst.comp continuous_snd) (a.continuous.comp continuous_fst)).inter
      (isClosed_eq (continuous_snd.comp continuous_snd) (b.continuous.comp continuous_fst))
  refine ⟨1,fun _ => m,fun _ => q,fun _ => G,fun x => ⟨0,a x,b x,rfl,rfl⟩,?_,?_⟩
  · intro j x i k e
    change i = a x ∧ k = b x at e
    rw [e.1,e.2]
    exact ⟨l x,r x,rim x⟩
  intro i j x p z w t h k
  rw [cl.closure_eq] at h k
  change p = a x ∧ z = b x at h
  change w = a x ∧ t = b x at k
  rw [h.1,h.2,k.1,k.2]
  intro y
  apply subset_closure
  rfl

theorem selectedV7174Compact {A B : Type} [TopologicalSpace A] [CompactSpace A]
    (ok : A → B → Prop) (cl : ∀ b, IsClosed (setOf fun a => ok a b))
    (repair : ∀ s : Finset B, ∃ a, ∀ b ∈ s, ok a b) :
    ∃ a, ∀ b, ok a b := by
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

theorem selectedV7174Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (w : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (Q : Finset (K _⦋n+1⦌)), ∀ s : Finset (Fin (n+2) × S₂ n), ∃ b : ↥Q, ∀ t ∈ s,
          R₇ K b.val (F₅ t.1 t.2) = selectedV7128Eval w.map (F₅ t.1 t.2))
    (test : ∀ y, ∃ (Q : Finset (K _⦋n⦌)) (r : ↥Q → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)),
      (∀ a, val (r a) = y) ∧ ∀ s : Finset (S₂ n), ∃ a : ↥Q, ∀ t ∈ s,
        R₇ K a.val t = selectedV7128Eval (r a).map t) :
    Function.Bijective cmp := by
  refine ⟨selectedV7158Inject cl onto eq cmp ?_,selectedV7151Surject cl val cmp nat ?_⟩
  · intro f g e
    obtain ⟨w,Q,k⟩ := lift f g e
    obtain ⟨b,h⟩ := (selectedV7169FiniteTest (fun (b : ↥Q) (t : Fin (n+2) × S₂ n) =>
      R₇ K b.val (F₅ t.1 t.2) = selectedV7128Eval w.map (F₅ t.1 t.2))).mpr k
    exact ⟨w,b.val,fun j t => h (j,t)⟩
  intro y
  obtain ⟨Q,r,value,k⟩ := test y
  obtain ⟨a,e⟩ := (selectedV7169FiniteTest (fun (a : ↥Q) t =>
    R₇ K a.val t = selectedV7128Eval (r a).map t)).mpr k
  refine ⟨r a,value a,a.val,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (fun t => e t)

theorem selectedV7174Family {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B) (f : ∀ j, A j ⟶ Z)
    (cover : ∀ n (b : B.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    {C : SSet.{0}} (u : Z ⟶ C) (v : B ⟶ C)
    (overMap : ∀ j, f j ≫ u = p j ≫ v)
    (q : N₂ _⦋2⦌) (p₀ : (N₂).nonDegenerate 0) (x₀ : S₂ 2)
    (a b c : SelectedV7158Occurrence (K := N₂) q p₀ x₀)
    (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c)
    (obs : ∀ k, SelectedV7158Occurrence (K := N₂) q p₀ x₀ → B.obj k → Z.obj k) :
    ∃ s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p₀ x₀),
      s ∈ selectedV7159Incidence (K := N₂) q p₀ x₀ ∧
      t ∈ selectedV7159Incidence (K := N₂) q p₀ x₀ ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ((∀ k j (x : (A j).obj k),
        supported169 a b c (fun i => obs k (s i) ((p j).app k x) = (f j).app k x) ∨
        supported169 a b c (fun i => obs k (t i) ((p j).app k x) = (f j).app k x)) →
      ∃! g : B ⟶ Z, (∀ j, p j ≫ g = f j) ∧ g ≫ u = v) := by
  obtain ⟨s,t,i,j,sa,sb,sc,ta,tb,tc,h⟩ := selectedV7169Incidence q p₀ x₀ a b c ab bc ac
  refine ⟨s,t,i,j,sa,sb,sc,ta,tb,tc,?_⟩
  intro support
  apply selectedV7173Family A p f cover u v overMap a b c obs
  intro k m x
  have e := h (fun i => obs k i ((p m).app k x) = (f m).app k x)
  exact (support k m x).elim e.1.mp e.2.mp

#print axioms selectedV7174Edge
#print axioms selectedV7174Chain
#print axioms selectedV7174Natural
#print axioms selectedV7174Translate
#print axioms selectedV7174Label
#print axioms selectedV7174Incidence
#print axioms selectedV7174Swap
#print axioms selectedV7174Cycle
#print axioms selectedV7174Gap
#print axioms selectedV7174Corrected
#print axioms selectedV7174Rigid
#print axioms selectedV7174Collision
#print axioms selectedV7174NoGo
#print axioms selectedV7174Patch
#print axioms selectedV7174Steps
#print axioms selectedV7174Generate
#print axioms selectedV7174Kernel
#print axioms selectedV7174Single
#print axioms selectedV7174Compact
#print axioms selectedV7174Compare
#print axioms selectedV7174Family
end
end KUOS.Architecture.QiC60KanV7174
