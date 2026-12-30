import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_197
import KUOS.Architecture.DependentOriginationEtaV139

/-! Open witnesses, persistent repairs and synchronized quarter tracks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7198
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

def visits198 (i : Fin P.size) (U : Set (T₈ × Triple i)) : Set T₈ :=
  {y | P.idx y = i ∧ (y,data181 P i y) ∈ U}

def patch198 (i : Fin P.size) (U : Set (T₈ × Triple i)) := interior (visits198 P i U)

theorem selectedV7198Reach (h : saturated197 P) (x : T₈) (m : x ∉ b₉)
    (i : Fin P.size) (u : Triple i) (l : (x,u) ∈ closure (raw181 P Set.univ i))
    (U : Set (T₈ × Triple i)) (o : IsOpen U) (a : (x,u) ∈ U) :
    x ∈ closure (patch198 P i U) := by
  let S := visits198 P i U
  let D := (Sᶜ ∪ interior S) ∪ b₉
  have d : Dense D := by
    have t := selectedV7185Dense Sᶜ
    rw [compl_compl] at t
    exact t.mono Set.subset_union_left
  have c : IsClosed b₉ :=
    ((isClosed_eq continuous_fst continuous_const).union
      (isClosed_eq continuous_fst continuous_const)).union
    ((isClosed_eq continuous_snd continuous_const).union
      (isClosed_eq continuous_snd continuous_const))
  rw [← h D d Set.subset_union_right i] at l
  apply mem_closure_iff.mpr
  intro W g w
  have r := o.inter ((g.inter c.isOpen_compl).preimage
    (show Continuous (Prod.fst : T₈ × Triple i → T₈) from continuous_fst))
  obtain ⟨⟨y,v⟩,⟨z,p,q⟩,j,k,b⟩ := mem_closure_iff.mp l _ r ⟨a,w,m⟩
  change v = data181 P i y at b
  subst v
  have t : y ∈ S := ⟨k,z⟩
  have e : y ∈ D := j
  exact ⟨y,p,(e.resolve_right q).resolve_left (not_not.mpr t)⟩

theorem selectedV7198Return (x : T₈) (i : Fin P.size) (U : Set (T₈ × Triple i))
    (m : x ∈ closure (patch198 P i U)) :
    ∃ u, (x,u) ∈ closure (raw181 P Set.univ i) ∧ (x,u) ∈ closure U := by
  let C := closure (raw181 P Set.univ i) ∩ closure U
  have c : IsClosed C := isClosed_closure.inter isClosed_closure
  have a : patch198 P i U ⊆ Prod.fst '' C := by
    intro y e
    have t : y ∈ visits198 P i U := interior_subset e
    exact ⟨(y,data181 P i y),⟨subset_closure ⟨Set.mem_univ _,t.1,rfl⟩,subset_closure t.2⟩,rfl⟩
  obtain ⟨⟨y,u⟩,l,e⟩ := closure_minimal a (c.isCompact.image continuous_fst).isClosed m
  change y = x at e
  subst y
  exact ⟨u,l⟩

theorem selectedV7198Basis {X : Type} [TopologicalSpace X] [RegularSpace X]
    [SecondCountableTopology X] (x : X) (U : Set X) (o : IsOpen U) (a : x ∈ U) :
    ∃ V ∈ countableBasis X, x ∈ V ∧ closure V ⊆ U := by
  obtain ⟨W,w,c,l⟩ := exists_mem_nhds_isClosed_subset (o.mem_nhds a)
  obtain ⟨V,v,m,f⟩ := (isBasis_countableBasis X).mem_nhds_iff.mp w
  exact ⟨V,v,m,(closure_minimal f c).trans l⟩

def fork198 (x : T₈) : Prop :=
  ∃ (i j : Fin P.size) (U : Set (T₈ × Triple i)) (V : Set (T₈ × Triple j)),
    U ∈ countableBasis _ ∧ V ∈ countableBasis _ ∧
    x ∈ closure (patch198 P i U) ∧ x ∈ closure (patch198 P j V) ∧
    ∃ b, ∃ t ∈ times, ∀ y ∈ closure U, ∀ z ∈ closure V,
      out195 P i b t y.2 ≠ out195 P j b t z.2

theorem selectedV7198Box {X Y Z : Type} [TopologicalSpace X] [TopologicalSpace Y]
    [RegularSpace X] [RegularSpace Y] [SecondCountableTopology X] [SecondCountableTopology Y]
    (f : X → Z) (g : Y → Z) (o : IsOpen (setOf fun w : X × Y => f w.1 ≠ g w.2))
    (x : X) (y : Y) (e : f x ≠ g y) :
    ∃ U ∈ countableBasis X, ∃ V ∈ countableBasis Y, x ∈ U ∧ y ∈ V ∧
      ∀ a ∈ closure U, ∀ b ∈ closure V, f a ≠ g b := by
  obtain ⟨A,B,l,r,h,k,w⟩ := selectedV7195Box o x y e
  obtain ⟨U,p,q,s⟩ := selectedV7198Basis x A l h
  obtain ⟨V,d,u,z⟩ := selectedV7198Basis y B r k
  exact ⟨U,p,V,d,q,u,fun a m b t => w (show (a,b) ∈ A ×ˢ B from ⟨s m,z t⟩)⟩

theorem selectedV7198Fork (h : saturated197 P) (x : T₈) (m : x ∉ b₉) :
    fixed183 P x ↔ fork198 P x := by
  rw [selectedV7197Fixed P h x,selectedV7192Limit]
  constructor
  · intro e
    unfold compatible181 at e
    push Not at e
    obtain ⟨i,j,u,v,l,r,b,t,k,n⟩ := e
    obtain ⟨U,p,V,d,q,y,w⟩ := selectedV7198Box
      (fun a : T₈ × Triple i => out195 P i b t a.2)
      (fun a : T₈ × Triple j => out195 P j b t a.2)
      (selectedV7195Open P i j b t) (x,u) (x,v) n
    exact ⟨i,j,U,V,p,d,selectedV7198Reach P h x m i u l U (isOpen_of_mem_countableBasis p) q,
      selectedV7198Reach P h x m j v r V (isOpen_of_mem_countableBasis d) y,b,t,k,w⟩
  rintro ⟨i,j,U,V,_,_,l,r,b,t,k,n⟩ c
  obtain ⟨u,a,g⟩ := selectedV7198Return P x i U l
  obtain ⟨v,d,f⟩ := selectedV7198Return P x j V r
  exact n _ g _ f (c i j u v a d b t k)

theorem selectedV7198Read (i : Fin P.size) (U : Set (T₈ × Triple i)) (y : T₈)
    (h : y ∈ patch198 P i U) (b : Bool) (t : I) :
    ∃ z ∈ closure U, obs181 P b t y = out195 P i b t z.2 := by
  have a : y ∈ visits198 P i U := interior_subset h
  refine ⟨(y,data181 P i y),subset_closure a.2,?_⟩
  have e := a.1
  subst i
  rfl

theorem selectedV7198Open (x : T₈) (h : fork198 P x) :
    ∃ A B : Set T₈, IsOpen A ∧ IsOpen B ∧ Disjoint A B ∧ x ∈ closure A ∧ x ∈ closure B ∧
      ∃ b, ∃ t ∈ times, ∀ y ∈ A, ∀ z ∈ B, obs181 P b t y ≠ obs181 P b t z := by
  obtain ⟨i,j,U,V,_,_,l,r,b,t,k,n⟩ := h
  have d (y) (a : y ∈ patch198 P i U) (z) (c : z ∈ patch198 P j V) :
      obs181 P b t y ≠ obs181 P b t z := by
    obtain ⟨u,g,e⟩ := selectedV7198Read P i U y a b t
    obtain ⟨v,f,p⟩ := selectedV7198Read P j V z c b t
    rw [e,p]
    exact n _ g _ f
  exact ⟨_,_,isOpen_interior,isOpen_interior,Set.disjoint_left.mpr
    (fun _ a c => d _ a _ c rfl),l,r,b,t,k,d⟩

abbrev Window198 := Σ i : Fin P.size, ↥(countableBasis (T₈ × Triple i))

def regular198 (w : Window198 P) : Set T₈ :=
  let A := patch198 P w.1 w.2.val
  A ∪ (closure A)ᶜ

theorem selectedV7198Dense (w : Window198 P) : Dense (regular198 P w) := by
  dsimp only [regular198]
  rw [← interior_compl]
  exact selectedV7185Dense _

theorem selectedV7198Generic (x : T₈) (h : x ∈ ⋂ w, regular198 P w) : ¬ fork198 P x := by
  rintro ⟨i,j,U,V,p,q,l,r,b,t,k,n⟩
  have a : x ∈ patch198 P i U :=
    (show x ∈ patch198 P i U ∪ (closure (patch198 P i U))ᶜ from
      Set.mem_iInter.mp h ⟨i,U,p⟩).resolve_right (not_not.mpr l)
  have c : x ∈ patch198 P j V :=
    (show x ∈ patch198 P j V ∪ (closure (patch198 P j V))ᶜ from
      Set.mem_iInter.mp h ⟨j,V,q⟩).resolve_right (not_not.mpr r)
  obtain ⟨u,g,e⟩ := selectedV7198Read P i U x a b t
  obtain ⟨v,f,s⟩ := selectedV7198Read P j V x c b t
  exact n _ g _ f (e.symm.trans s)

theorem selectedV7198Baire (h : saturated197 P) (m : ∀ x ∈ b₉, stable179 P x) :
    Dense {x | stable179 P x} := by
  have d : Dense (⋂ w, regular198 P w) :=
    dense_iInter_of_isOpen (fun _ => isOpen_interior.union isClosed_closure.isOpen_compl)
      (selectedV7198Dense P)
  refine d.mono ?_
  intro x l
  by_cases a : x ∈ b₉
  · exact m x a
  by_contra k
  exact selectedV7198Generic P x l ((selectedV7198Fork P h x a).mp
    ((selectedV7197Fixed P h x).mpr k))

local notation "cut₈" => half170 (half170 1)

theorem selectedV7198Quarter {a b c d u v : Γ₈}
    (H : Path.Homotopy a b) (K : Path.Homotopy c d) (L : Path.Homotopy u v) (t : I) :
    ((H.hcomp K).hcomp L) (t,cut₈) = z₀ := by
  rw [Path.Homotopy.hcomp_apply]
  have l : (cut₈ : I).val ≤ (1:ℝ)/2 := by norm_num [half170]
  rw [dif_pos l]
  have h : (⟨2 * (cut₈ : I).val,
      (unitInterval.mul_pos_mem_iff zero_lt_two).2 ⟨(cut₈ : I).property.1,l⟩⟩ : I) =
      ⟨1/2,by norm_num,by norm_num⟩ := Subtype.ext (by norm_num [half170])
  rw [h]
  exact Path.Homotopy.hcomp_half H K t

theorem selectedV7198Ends {u v : Γ₈} (H : Path.Homotopy u v) :
    (∃ A : Path.Homotopy (sq172 (split172 u)) (sq172 (split172 v)), ∀ t, A (t,cut₈) = z₀) ∧
    (∃ B : Path.Homotopy (mid172 u) (mid172 v), ∀ t, B (t,cut₈) = z₀) := by
  let L := Path.Homotopy.refl left171
  let R := (Path.Homotopy.refl (w₀ 1)).hcomp H
  let D := L.hcomp R
  exact ⟨⟨D.hcomp D,selectedV7198Quarter L R D⟩,
    ⟨(R.hcomp L).hcomp D,selectedV7198Quarter R L D⟩⟩

theorem selectedV7198Concat {a b c d u v : Γ₈}
    (H : Path.Homotopy a b) (K : Path.Homotopy b c)
    (L : Path.Homotopy d u) (M : Path.Homotopy u v)
    (h : ∀ t, H (t,cut₈) = L (t,cut₈)) (k : ∀ t, K (t,cut₈) = M (t,cut₈)) (t : I) :
    H.trans K (t,cut₈) = L.trans M (t,cut₈) := by
  rw [Path.Homotopy.trans_apply,Path.Homotopy.trans_apply]
  split
  · exact h _
  exact k _

theorem selectedV7198Sync (u v : Γ₈) :
    (∃ w, track172 u w ∧ track172 v w) ↔ C₉ u = C₉ v := by
  constructor
  · rintro ⟨w,h,k⟩
    exact add_right_cancel ((selectedV7172Class h).symm.trans (selectedV7172Class k))
  intro e
  obtain ⟨H⟩ := (selectedV7159Equal u v).mp e
  obtain ⟨_,G,_⟩ := selectedV7172Exists u
  obtain ⟨⟨A,a⟩,_⟩ := selectedV7198Ends H.symm
  obtain ⟨_,⟨B,b⟩⟩ := selectedV7198Ends H
  obtain ⟨⟨L,l⟩,⟨R,r⟩⟩ := selectedV7198Ends (Path.Homotopy.refl u)
  let V := (L.trans G).trans R
  let W := (A.trans G).trans B
  obtain ⟨w,f,_⟩ := selectedV7172Transport left171 (right171 u) (split172 u)
    (right171 u) left171 (split172 u) V
  refine ⟨w,⟨V,f⟩,W,fun t => (f t).trans ?_⟩
  exact selectedV7198Concat _ _ _ _ (selectedV7198Concat L G A G
    (fun s => (l s).trans (a s).symm) (fun _ => rfl))
    (fun s => (r s).trans (b s).symm) t

def commonTrack198 (γ : Γ₈) : Prop :=
  ∃ v, track172 γ.symm v ∧ track172 (sq172 γ).symm v

theorem selectedV7198Cancel (γ : Γ₈) : commonTrack198 γ ↔ C₉ γ = 0 := by
  unfold commonTrack198
  rw [selectedV7198Sync,selectedV7173Reverse,selectedV7173Reverse,neg_inj]
  unfold sq172
  rw [selectedV7159Add]
  constructor
  · exact fun e => add_left_cancel (e.symm.trans (add_zero _).symm)
  intro e
  rw [e,zero_add]

theorem selectedV7198Powers {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    commonTrack198 γ ↔ spherical173 (sq172 u) ∧ spherical173 (cube172 u) :=
  (selectedV7198Cancel γ).trans (selectedV7173Joint k h).symm

theorem selectedV7198Diagonal (v : Γ₈) (F : Finset T₈) :
    ∃ B, ready197 v v F B ∧ ∀ x, ¬ fixed183 B x := by
  obtain ⟨A,_⟩ := selectedV7195Expand (normalized173 v) (normalized173 v)
  obtain ⟨B,h,_,m⟩ := selectedV7197Repair (diagonal196 A)
  have l (x) := (m x (selectedV7196Diagonal A x (Eventually.of_forall fun _ => rfl))).1
  exact ⟨B,⟨h,fun x _ => l x⟩,fun x e => (selectedV7197Fixed B h x).mp e (l x)⟩

theorem selectedV7198NoFixed {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (p : spherical173 (sq172 u)) (q : spherical173 (cube172 u)) (F : Finset T₈) :
    ∃ v, track172 γ.symm v ∧ track172 (sq172 γ).symm v ∧
      ∃ B, ready197 v v F B ∧ ∀ x, ¬ fixed183 B x := by
  obtain ⟨v,l,r⟩ := (selectedV7198Powers k h).mpr ⟨p,q⟩
  exact ⟨v,l,r,selectedV7198Diagonal v F⟩

theorem selectedV7198Kernel (F : Finset T₈) :
    tracks197 F ↔ ∀ y, d₈ y = 0 → y = 0 := by
  refine ⟨fun h => (selectedV7197Kernel F h).2.1,?_⟩
  intro a γ k
  have e := a _ ((selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr k)
  obtain ⟨v,l,r⟩ := (selectedV7198Cancel γ).mpr e
  obtain ⟨B,h,g⟩ := selectedV7198Diagonal v F
  refine ⟨v,v,B,l,r,h,?_⟩
  rintro ⟨x,_,_,_,_,b⟩
  exact g x b

theorem selectedV7198Reflection (F : Finset T₈) :
    tracks197 F ↔ (∀ γ : Γ₈, SelectedV7139Closed γ → commonTrack198 γ) := by
  rw [selectedV7198Kernel]
  constructor
  · exact fun h γ k => (selectedV7198Cancel γ).mpr
      (h _ ((selectedV7139Kernel _ γ (selectedV7159Read γ)).mpr k))
  intro h y e
  obtain ⟨γ,t⟩ := selectedV7159Onto y
  have k := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp (by rw [t,e])
  exact t.symm.trans ((selectedV7198Cancel γ).mp (h γ k))

def spread198 (F : Finset T₈) : Prop :=
  ∃ x : T₈, x ∉ F ∧ x.1.val < 1/2 ∧ x ∉ common197 δ ε ∧ x ∉ b₉ ∧ fork198 P x

theorem selectedV7198Residual {v w : Γ₈} {F : Finset T₈}
    (B : Plan178 (normalized173 v) (normalized173 w)) (h : ready197 v w F B) :
    ¬ good178 B ↔ spread198 B F := by
  rw [selectedV7197Escape B h]
  constructor
  · rintro ⟨x,m,l,a,k,e⟩
    exact ⟨x,m,l,a,k,(selectedV7198Fork B h.1 x k).mp e⟩
  rintro ⟨x,m,l,a,k,e⟩
  exact ⟨x,m,l,a,k,(selectedV7198Fork B h.1 x k).mpr e⟩

theorem selectedV7198Regular {v w : Γ₈} {F : Finset T₈}
    (B : Plan178 (normalized173 v) (normalized173 w)) (h : ready197 v w F B) :
    Dense {x | stable179 B x} := by
  apply selectedV7198Baire B h.1
  intro x l
  exact h.2 x (Or.inl (Or.inl ⟨selectedV7146Rim _ x l,selectedV7146Rim _ x l⟩))

theorem selectedV7198Force {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (F : Finset T₈) (B : Plan178 (normalized173 v) (normalized173 w)) (h : ready197 v w F B) :
    spread198 B F := by
  obtain ⟨x,b,_⟩ := selectedV7181Persistent e l r B _ dense_univ (Set.subset_univ _)
  apply (selectedV7198Residual B h).mp
  exact fun g => b ((selectedV7192Limit B x).mp ((selectedV7179Local B).mp g x))

theorem selectedV7198Independent {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (F : Finset T₈) :
    (spherical173 (sq172 u) ∧ spherical173 (cube172 u)) ↔
      ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
        track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ ready197 v w F B ∧ ¬ spread198 B F := by
  constructor
  · rintro ⟨a,b⟩
    obtain ⟨v,l,r,B,z,g⟩ := selectedV7198NoFixed k h a b F
    refine ⟨v,v,B,l,r,z,?_⟩
    rintro ⟨x,_,_,_,m,j⟩
    exact g x ((selectedV7198Fork B z.1 x m).mpr j)
  rintro ⟨v,w,B,l,r,z,t⟩
  apply (selectedV7173Joint k h).mpr
  by_contra a
  exact t (selectedV7198Force a l r F B z)

def sites198 (s : ℕ → T₈) (n : ℕ) := (Finset.range n).image s

def region198 (v w : Γ₈) (s : ℕ → T₈) (n : ℕ) :=
  zone197 v w ∪ (↑(sites198 s n) : Set T₈)

theorem selectedV7198Closed (v w : Γ₈) (s : ℕ → T₈) (n : ℕ) :
    IsClosed (region198 v w s n) :=
  (selectedV7197Zone v w).union (sites198 s n).finite_toSet.isClosed

theorem selectedV7198Grow (v w : Γ₈) (s : ℕ → T₈) :
    Monotone (region198 v w s) := by
  intro i j l x h
  rcases h with e|e
  · exact Or.inl e
  obtain ⟨n,k,rfl⟩ := Finset.mem_image.mp (show x ∈ (Finset.range i).image s from e)
  exact Or.inr (Finset.mem_image.mpr ⟨n,Finset.range_mono l k,rfl⟩)

theorem selectedV7198Sequence (v w : Γ₈) (s : ℕ → T₈) :
    ∃ A : ℕ → Plan178 (normalized173 v) (normalized173 w),
      (∀ n, ready197 v w (sites198 s n) (A n)) ∧
      ∀ n m : ℕ, n ≤ m → ∀ x ∈ region198 v w s n,
        ∀ b t, obs181 (A m) b t x = obs181 (A n) b t x := by
  let Y := fun n => {B // ready197 v w (sites198 s n) B}
  have step (n) (B : Y n) : ∃ Q : Y (n+1),
      ∀ x ∈ region198 v w s n, ∀ b t, obs181 Q.val b t x = obs181 B.val b t x := by
    obtain ⟨Q,z,p,h⟩ := selectedV7197Keep B.val _ (selectedV7198Closed v w s n)
      (sites198 s (n+1)) B.property.2
    refine ⟨⟨Q,z,?_⟩,p⟩
    intro x l
    exact h x (l.imp_left (fun k => Or.inl k))
  choose T e using step
  obtain ⟨B,h⟩ := selectedV7197Ready v w (sites198 s 0)
  let A : ∀ n, Y n := Nat.rec (motive := Y) ⟨B,h⟩ T
  refine ⟨fun n => (A n).val,fun n => (A n).property,?_⟩
  intro n m l x a b t
  induction m, l using Nat.le_induction with
  | base => rfl
  | succ j r ih =>
    exact (e j (A j) x (selectedV7198Grow v w s r a) b t).trans ih

theorem selectedV7198NoGo (s : ℕ → T₈) :
    ∃ A : ℕ → Plan178 (normalized173 (w₀ 0)) (normalized173 (w₀ 1)),
      (∀ n, ready197 (w₀ 0) (w₀ 1) (sites198 s n) (A n) ∧ Dense {x | stable179 (A n) x} ∧
        spread198 (A n) (sites198 s n)) ∧
      ∀ j, ∀ᶠ n in atTop, ∀ b t, obs181 (A n) b t (s j) = obs181 (A (j+1)) b t (s j) := by
  obtain ⟨A,h,e⟩ := selectedV7198Sequence (w₀ 0) (w₀ 1) s
  refine ⟨A,fun n => ⟨h n,selectedV7198Regular _ (h n),?_⟩,?_⟩
  · apply (selectedV7198Residual _ (h n)).mp
    apply selectedV7178Conflict
    intro a
    unfold normalized173 at a
    rw [selectedV7159Add,selectedV7159Add] at a
    have t := add_right_cancel a
    rw [selectedV7171Sphere,selectedV7171Sphere] at t
    have q := congrArg d₈ t
    rw [selectedV7138Retract,selectedV7138Retract] at q
    exact zero_ne_one q
  intro j
  filter_upwards [eventually_ge_atTop (j+1)] with n l
  exact e _ n l (s j) (Or.inr (Finset.mem_image.mpr
    ⟨j,Finset.mem_range.mpr (Nat.lt_succ_self j),rfl⟩))

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7198Milnor (F : Finset T₈) :
    tracks197 F ↔ ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s := by
  rw [selectedV7198Kernel]
  constructor
  · exact fun k y => (selectedV7183Milnor y).mpr (k _ (selectedV7183Zero y))
  intro h y e
  have a := (selectedV7183Milnor y).mp (h y)
  rwa [defect183,e,map_zero,sub_zero] at a

theorem selectedV7198Defect (y : G₀) (h : defect183 y ≠ 0) :
    ∃ γ : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      ∀ v w : Γ₈, track172 γ.symm v → track172 (sq172 γ).symm w →
        ∀ B F, ready197 v w F B → spread198 B F := by
  obtain ⟨γ,t⟩ := selectedV7159Onto (defect183 y)
  have k := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp
    (by rw [t,selectedV7183Zero])
  exact ⟨γ,t,k,fun _ _ l r B F a => selectedV7198Force (fun e => h (t.symm.trans e)) l r F B a⟩

section Spine

def thin198 (q : D₂ n) : Prop := ∀ i j k, q.val.2 i j k = 0

theorem selectedV7198Vertex (u v : D₂ 0) : u = v := by
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    have e : j ≤ i := by omega
    exact (u.property.1 i j e).trans (v.property.1 i j e).symm
  funext i j k
  have e : j ≤ i := by omega
  exact (u.property.2.1 i j k (Or.inl e)).trans (v.property.2.1 i j k (Or.inl e)).symm

theorem selectedV7198Potential (a : Fin n → ℤ) :
    ∃ u : Fin (n+1) → ℤ, ∀ i : Fin n, u i.succ - u i.castSucc = a i := by
  let b := fun j : ℕ => if h : j < n then a ⟨j,h⟩ else 0
  let f : ℕ → ℤ := Nat.rec (motive := fun _ => ℤ) 0 (fun j z => z + b j)
  refine ⟨fun i => f i.val,?_⟩
  intro i
  change f i.val + b i.val - f i.val = a i
  rw [add_sub_cancel_left]
  exact dif_pos i.isLt

theorem selectedV7198Fill (p : SSet.Path N₂ n) :
    ∃ q : D₂ n, (N₂).spine n q = p ∧ thin198 q := by
  let a := fun i : Fin n => (show D₂ 1 from p.arrow i).val.1 0 1
  obtain ⟨u,h⟩ := selectedV7198Potential a
  let g := fun i j => u j - u i
  let z := fun _ _ _ : Fin (n+1) => (0 : ℤ × ℤ)
  have t (i j k) (_ : i < j) (_ : j < k) :
      SelectedV7120Triangle (g i j) (g j k) (g i k) (z i j k) := by
    unfold SelectedV7120Triangle g z
    rw [map_zero]
    abel
  have r (i j k l) (_ : i < j) (_ : j < k) (_ : k < l) :
      SelectedV7120Tetra (g i j) (z i j k) (z i k l) (z j k l) (z i j l) := by
    unfold SelectedV7120Tetra selectedV7120Act z
    split <;> rfl
  obtain ⟨q,e,f⟩ := selectedV7123Normalize (n := n) g z t r
  refine ⟨q,?_,?_⟩
  · apply SSet.Path.ext
    · funext i
      exact selectedV7198Vertex _ _
    funext i
    apply selectedV7124EdgeExt
    change q.val.1 i.castSucc i.succ = a i
    exact (e _ _ (show i.castSucc < i.succ from Fin.castSucc_lt_succ)).trans (h i)
  intro i j k
  by_cases b : j ≤ i ∨ k ≤ j
  · exact q.property.2.1 i j k b
  push Not at b
  exact f _ _ _ b.1 b.2

theorem selectedV7198Sum (q : D₂ n) (h : thin198 q) (i j : Fin (n+1)) (l : i ≤ j) :
    q.val.1 0 i + q.val.1 i j = q.val.1 0 j := by
  have e := q.property.2.2.1 0 i j (Fin.zero_le _) l
  unfold SelectedV7120Triangle at e
  rwa [h,map_zero,add_zero] at e

theorem selectedV7198Unique (q r : D₂ n) (a : thin198 q) (b : thin198 r)
    (e : (N₂).spine n q = (N₂).spine n r) : q = r := by
  have step (i : Fin n) : q.val.1 i.castSucc i.succ = r.val.1 i.castSucc i.succ :=
    congrArg (fun p : SSet.Path N₂ n => (show D₂ 1 from p.arrow i).val.1 0 1) e
  have base (j : Fin (n+1)) : q.val.1 0 j = r.val.1 0 j := by
    induction j using Fin.induction with
    | zero => exact (q.property.1 _ _ le_rfl).trans (r.property.1 _ _ le_rfl).symm
    | succ i ih =>
      rw [← selectedV7198Sum q a _ _ (show i.castSucc < i.succ from Fin.castSucc_lt_succ).le,
        ← selectedV7198Sum r b _ _ (show i.castSucc < i.succ from Fin.castSucc_lt_succ).le,ih,step]
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    rcases le_total j i with t|t
    · exact (q.property.1 _ _ t).trans (r.property.1 _ _ t).symm
    have l := selectedV7198Sum q a i j t
    rw [base i,base j] at l
    exact add_left_cancel (l.trans (selectedV7198Sum r b i j t).symm)
  funext i j k
  exact (a i j k).trans (b i j k).symm

theorem selectedV7198Segal (p : SSet.Path N₂ n) :
    ∃! q : D₂ n, (N₂).spine n q = p ∧ thin198 q := by
  obtain ⟨q,e,h⟩ := selectedV7198Fill p
  exact ⟨q,⟨e,h⟩,fun r b => selectedV7198Unique r q b.2 h (b.1.trans e.symm)⟩

theorem selectedV7198Restriction (q : D₂ n) (h : thin198 q) (e : ⦋m⦌ ⟶ ⦋n⦌) :
    thin198 (n := m) ((N₂).map e.op q) :=
  fun i j k => h (e i) (e j) (e k)

theorem selectedV7198Coherent :
    ∃ T : ∀ d : ℕ, SSet.Path N₂ d → D₂ d,
      (∀ d p, (N₂).spine d (T d p) = p ∧ thin198 (T d p)) ∧
      ∀ (a b : ℕ) (e : ⦋a⦌ ⟶ ⦋b⦌) (p : SSet.Path N₂ b),
        T a ((N₂).spine a ((N₂).map e.op (T b p))) = (N₂).map e.op (T b p) := by
  choose T h using fun (d : ℕ) (p : SSet.Path N₂ d) => selectedV7198Fill p
  refine ⟨T,h,?_⟩
  intro a b e p
  exact selectedV7198Unique _ _ (h a _).2 (selectedV7198Restriction _ (h b p).2 e) (h a _).1

end Spine

#print axioms selectedV7198Reach
#print axioms selectedV7198Return
#print axioms selectedV7198Basis
#print axioms selectedV7198Box
#print axioms selectedV7198Fork
#print axioms selectedV7198Read
#print axioms selectedV7198Open
#print axioms selectedV7198Dense
#print axioms selectedV7198Generic
#print axioms selectedV7198Baire
#print axioms selectedV7198Quarter
#print axioms selectedV7198Ends
#print axioms selectedV7198Concat
#print axioms selectedV7198Sync
#print axioms selectedV7198Cancel
#print axioms selectedV7198Powers
#print axioms selectedV7198Diagonal
#print axioms selectedV7198NoFixed
#print axioms selectedV7198Kernel
#print axioms selectedV7198Reflection
#print axioms selectedV7198Residual
#print axioms selectedV7198Regular
#print axioms selectedV7198Force
#print axioms selectedV7198Independent
#print axioms selectedV7198Closed
#print axioms selectedV7198Grow
#print axioms selectedV7198Sequence
#print axioms selectedV7198NoGo
#print axioms selectedV7198Milnor
#print axioms selectedV7198Defect
#print axioms selectedV7198Vertex
#print axioms selectedV7198Potential
#print axioms selectedV7198Fill
#print axioms selectedV7198Sum
#print axioms selectedV7198Unique
#print axioms selectedV7198Segal
#print axioms selectedV7198Restriction
#print axioms selectedV7198Coherent
end
end KUOS.Architecture.QiC60KanV7198
