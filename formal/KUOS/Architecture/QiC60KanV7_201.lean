import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_200
import KUOS.Architecture.DependentOriginationEtaV139

/-! Uniform simplex support for actual saturated repairs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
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



theorem selectedV7201Side (δ : Γ₈) :
    ∃ s : Finset Cell₃, ∀ x : T₈, ∃ (G : T₈ → I → X₀),
      (∀ t, ContinuousAt (fun y => G y t) x) ∧
      (∀ y ∈ b₉, ∀ t, G y t = o₀) ∧
      ∀ y ∉ b₉, ∃ (j : ↥s) (u : S₂ j.val.1),
        R₇ N₂ j.val.2 u = e₈ δ y ∧ ∀ t, ray193 (K := N₂) j.val.2 u 0 t = G y t := by
  let E := e₈ δ
  obtain ⟨s,cov⟩ := selectedV7166Finite N₂ (Set.range E) (isCompact_range E.continuous)
  choose j u _ eu using fun y => cov (E y) ⟨y,rfl⟩
  let d := fun i : ↥s => i.val.1
  let q := fun i : ↥s => i.val.2
  choose w hw z using fun (i : ↥s) (a : Fin (d i+1)) => selectedV7193Lift (q i) a
  let H := fun (i : ↥s) (a : Fin (d i+1)) (v : S₂ (d i)) =>
    ray193 (K := N₂) (w i a) (M₂ (shift193 (d i)) v) 0
  have cont (i : ↥s) (a : Fin (d i+1)) (t : I) : Continuous (fun v => H i a v t) := by
    have l : Continuous (fun v : S₂ (d i+1) => L₇ v (V₅ 0) t) := by
      apply Continuous.subtype_mk
      change Continuous (fun v : S₂ (d i+1) => (1-t.val) • v.val + t.val • (V₅ (0 : Fin (d i+1+1)) : S₂ (d i+1)).val)
      fun_prop
    exact (R₇ N₂ (w i a)).continuous.comp (l.comp (_root_.stdSimplex.continuous_map _))
  let J := Σ i : ↥s, Fin (d i+1)
  let W : J → Cell₃ := fun i => ⟨d i.1+1,w i.1 i.2⟩
  refine ⟨Finset.univ.image W,?_⟩
  intro x
  obtain ⟨F,h⟩ := selectedV7193Ray N₂ (E x)
  choose p r using fun i => selectedV7193Select (q i) (E x) F h (H i) (cont i) (z i)
  let G := fun y t => if y ∈ b₉ then o₀ else H (j y) (p (j y) (u y)) (u y) t
  refine ⟨G,?_,fun y hy t => if_pos hy,?_⟩
  · intro t
    have rim (l : x ∈ b₉) : o₀ = F t := by
      obtain ⟨a,_,k⟩ := h 1 (selectedV7124Base 1) (V₅ 0)
        ((selectedV7166Base 1 _).trans (selectedV7146Rim δ x l).symm)
      exact (selectedV7166Base 1 _).symm.trans (k t)
    have near : ∀ᶠ y in 𝓝 x, y ∈ b₉ → o₀ = F t := by
      by_cases l : x ∈ b₉
      · exact Eventually.of_forall fun _ _ => rim l
      have c : IsClosed b₉ :=
        ((isClosed_eq continuous_fst continuous_const).union
          (isClosed_eq continuous_fst continuous_const)).union
        ((isClosed_eq continuous_snd continuous_const).union
          (isClosed_eq continuous_snd continuous_const))
      exact eventually_of_mem (c.isOpen_compl.mem_nhds l) fun _ a b => (a b).elim
    have lim : ∀ U : Set X₀, IsOpen U → F t ∈ U → ∀ᶠ y in 𝓝 x, G y t ∈ U := by
      intro U o m
      have all := eventually_all.mpr (fun i => (E.continuous.tendsto x).eventually (r i t U o m))
      filter_upwards [all,near] with y a b
      unfold G
      split
      · rename_i hy
        rwa [b hy]
      exact a (j y) (u y) (eu y)
    have eq : G x t = F t := by
      by_contra l
      exact (lim _ (selectedV7193Single (G x t)).isOpen_compl
        (show F t ∉ ({G x t} : Set X₀) from Ne.symm l)).self_of_nhds rfl
    change Tendsto (fun y => G y t) (𝓝 x) (𝓝 (G x t))
    rw [eq]
    exact tendsto_nhds.mpr lim
  intro y hy
  let a := p (j y) (u y)
  let i : J := ⟨j y,a⟩
  refine ⟨⟨W i,Finset.mem_image.mpr ⟨i,Finset.mem_univ _,rfl⟩⟩,
    M₂ (shift193 (d (j y))) (u y),?_,fun t => (if_neg hy).symm⟩
  exact (selectedV7143Unit N₂ _ (w (j y) a) (u y)).symm.trans
    ((congrArg (fun k => R₇ N₂ k (u y)) (hw (j y) a)).trans (eu y))

def uses201 (S : Finset Cell200) : Prop :=
  ∀ i : Fin P.size, (⟨P.dim i,P.cell i⟩ : Cell200) ∈ S

theorem selectedV7201Point (δ ε : Γ₈) :
    ∃ S : Finset Cell200, ∀ x : T₈, ∃ Q : Plan178 δ ε, uses201 Q S ∧ stable179 Q x := by
  obtain ⟨s,H⟩ := selectedV7201Side δ
  obtain ⟨r,K⟩ := selectedV7201Side ε
  let J := ↥s × ↥r
  choose w f g hw hg e using fun i : J => selectedV7192Wedge i.1.val.2 i.2.val.2
  let W : J → Cell₃ := fun i => ⟨i.1.val.1+i.2.val.1+1,w i⟩
  let B : Cell₃ := ⟨1,selectedV7124Base 1⟩
  let S := insert B (Finset.univ.image W)
  let E := Fintype.equivFin ↥S
  let D := fun i => (E.symm i).val.1
  let q : ∀ i, N₂ _⦋D i⦌ := fun i => (E.symm i).val.2
  refine ⟨S,?_⟩
  intro x
  obtain ⟨F,c,b,h⟩ := H x
  obtain ⟨G,d,a,k⟩ := K x
  let A := fun (y : T₈) (j : Cell₃) (u v p : S₂ j.1) =>
    (R₇ N₂ j.2 u = e₈ δ y ∧ R₇ N₂ j.2 v = e₈ ε y) ∧
    (y ∈ b₉ → u = p ∧ v = p) ∧
    ∀ t, R₇ N₂ j.2 (L₇ u p t) = F y t ∧ R₇ N₂ j.2 (L₇ v p t) = G y t
  have cov (y : T₈) : ∃ (j : ↥S) (u v p : S₂ j.val.1), A y j.val u v p := by
    by_cases m : y ∈ b₉
    · refine ⟨⟨B,Finset.mem_insert_self _ _⟩,V₅ 0,V₅ 0,V₅ 0,⟨?_,?_⟩,fun _ => ⟨rfl,rfl⟩,?_⟩
      · exact (selectedV7166Base 1 _).trans (selectedV7146Rim δ y m).symm
      · exact (selectedV7166Base 1 _).trans (selectedV7146Rim ε y m).symm
      exact fun t => ⟨(selectedV7166Base 1 _).trans (b y m t).symm,
        (selectedV7166Base 1 _).trans (a y m t).symm⟩
    obtain ⟨i,u,l,z⟩ := h y m
    obtain ⟨j,v,o,t⟩ := k y m
    let p : J := (i,j)
    have mem : W p ∈ S := Finset.mem_insert_of_mem
      (Finset.mem_image.mpr ⟨p,Finset.mem_univ _,rfl⟩)
    obtain ⟨u₁,u₂⟩ := selectedV7193Move _ _ _ (hw p) u
    obtain ⟨v₁,v₂⟩ := selectedV7193Move _ _ _ (hg p) v
    rw [← e p] at v₂
    exact ⟨⟨W p,mem⟩,M₂ (f p) u,M₂ (g p) v,V₅ (f p 0),
      ⟨u₁.trans l,v₁.trans o⟩,fun n => (m n).elim,
      fun τ => ⟨(u₂ τ).trans (z τ),(v₂ τ).trans (t τ)⟩⟩
  have pick (y : T₈) : ∃ i, ∃ u v p : S₂ (D i), A y (E.symm i).val u v p := by
    obtain ⟨j,u,v,p,l⟩ := cov y
    obtain ⟨i,rfl⟩ := E.symm.surjective j
    exact ⟨i,u,v,p,l⟩
  choose I₁ u v p l using pick
  have aux (i) (y : T₈) : ∃ U V P : S₂ (D i), I₁ y = i → A y (E.symm i).val U V P := by
    by_cases z : I₁ y = i
    · subst i
      exact ⟨u y,v y,p y,fun _ => l y⟩
    exact ⟨V₅ 0,V₅ 0,V₅ 0,fun f₁ => (z f₁).elim⟩
  choose U V P₁ s₁ using aux
  let Q : Plan178 δ ε := ⟨_,D,q,I₁,U,V,P₁,fun i y z => (s₁ i y z).1,
    fun i y z => (s₁ i y z).2.1⟩
  refine ⟨Q,fun i => (E.symm i).property,?_⟩
  intro t _
  have L : slice179 Q Q.left t = fun y => F y t :=
    funext fun y => ((s₁ (I₁ y) y rfl).2.2 t).1
  have R : slice179 Q Q.right t = fun y => G y t :=
    funext fun y => ((s₁ (I₁ y) y rfl).2.2 t).2
  rw [L,R]
  exact ⟨c t,d t⟩

theorem selectedV7201Assemble (B : T₈ → Plan178 δ ε)
    (S : Finset Cell200) (f : ∀ x, uses201 (B x) S) :
    ∃ Q : Plan178 δ ε, uses201 Q S ∧ ∀ x b t, obs181 Q b t x = obs181 (B x) b t x := by
  let C := ↥S
  let E := Fintype.equivFin C
  let c := fun i => (E.symm i).val
  let J := fun x : T₈ => E ⟨cell200 (B x) x, f x ((B x).idx x)⟩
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
    fun i => (E.symm i).property,fun x => (H _ x rfl).2.2⟩

theorem selectedV7201Repair (S : Finset Cell200) (a₀₁ : uses201 P S) :
    ∃ Q : Plan178 δ ε, uses201 Q S ∧ saturated197 Q ∧ inside181 P Set.univ Q ∧
      ∀ x, stable179 P x → stable179 Q x ∧ ∀ b t, obs181 Q b t x = obs181 P b t x := by
  let A := setOf fun r : Rule194 P => ∀ y z, start194 P ∈ safe194 P r y z
  have a : finite194 P A :=
    fun _ _ => ⟨_,selectedV7194Start P,fun r _ y _ z _ => r.property y z⟩
  obtain ⟨M,l,h⟩ := selectedV7197Max P A a
  obtain ⟨p,v,g⟩ := selectedV7194Limit P M h.1
  let Q := build194 P p v
  have u : inside181 P Set.univ Q := by
    intro y
    let i := p.1 y
    let U := (closure (raw181 P Set.univ i))ᶜ
    let r : Rule194 P := ⟨i,i,U,U,isClosed_closure.isOpen_compl,isClosed_closure.isOpen_compl⟩
    have e : r ∈ A := by
      intro z _ b
      exact b.1.2 (subset_closure (show (z,data181 P i z) ∈ raw181 P Set.univ i from
        ⟨Set.mem_univ _,b.1.1,rfl⟩))
    refine ⟨i,p.2 i y,?_,fun _ _ => rfl⟩
    by_contra m
    exact g r (l e) y y ⟨⟨rfl,m⟩,⟨rfl,m⟩⟩
  refine ⟨Q,a₀₁,selectedV7197Saturated P M h p v g,u,?_⟩
  intro x s
  refine ⟨selectedV7181Sufficient P Set.univ u ((selectedV7192Limit P x).mp s),?_⟩
  have k : matches181 P Set.univ P := fun _ _ _ _ _ => rfl
  have e := selectedV7181Unique P Set.univ u k s
  intro b
  have a := e b α₈ (by simp)
  have f := e b β₈ (by simp)
  unfold obs181 value181 at a f ⊢
  exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨a,f⟩


theorem selectedV7201Step (S : Finset Cell200) (a : uses201 P S)
    (L : Set T₈) (c : IsClosed L) (h : ∀ x ∈ L, stable179 P x)
    (x : T₈) (R : Plan178 δ ε) (b : uses201 R S) (k : stable179 R x) :
    ∃ Q : Plan178 δ ε, uses201 Q S ∧ saturated197 Q ∧
      (∀ y ∈ L, ∀ i t, obs181 Q i t y = obs181 P i t y) ∧
      ∀ y, y ∈ L ∨ y = x → stable179 Q y := by
  have aux : ∃ B : Plan178 δ ε, uses201 B S ∧ stable179 B x ∧
      ∀ y ∈ L, germ191 B P y := by
    by_cases m : x ∈ L
    · exact ⟨P,a,h x m,fun _ _ => Eventually.of_forall fun _ _ _ => rfl⟩
    obtain ⟨V,l,z,u⟩ := exists_mem_nhds_isClosed_subset (c.isOpen_compl.mem_nhds m)
    let A := fun y : T₈ => if y ∈ V then R else P
    have f (y) : uses201 (A y) S := by
      unfold A
      split
      · exact b
      exact a
    obtain ⟨B,g,e⟩ := selectedV7201Assemble A S f
    refine ⟨B,g,selectedV7191Germ B R x ?_ k,?_⟩
    · apply eventually_of_mem l
      intro y hy i t
      simpa only [A,if_pos hy] using e y i t
    intro y hy
    have n : y ∉ V := fun q => u q hy
    apply eventually_of_mem (z.isOpen_compl.mem_nhds n)
    intro j hj i t
    have o : j ∉ V := hj
    simpa only [A,if_neg o] using e j i t
  obtain ⟨B,g,p,e⟩ := aux
  obtain ⟨Q,q,z,_,r⟩ := selectedV7201Repair B S g
  have j (y) (m : y ∈ L) := selectedV7191Germ B P y (e y m) (h y m)
  refine ⟨Q,q,z,fun y m i t => ((r y (j y m)).2 i t).trans ((e y m).self_of_nhds i t),?_⟩
  rintro y (m|rfl)
  · exact (r y (j y m)).1
  exact (r _ p).1

theorem selectedV7201Sequence (v w : Γ₈) :
    ∃ S : Finset Cell200, ∀ s : ℕ → T₈,
    ∃ A : ℕ → Plan178 (normalized173 v) (normalized173 w),
      (∀ n, uses201 (A n) S ∧ ready197 v w (sites198 s n) (A n)) ∧
      ∀ n m : ℕ, n ≤ m → ∀ x ∈ region198 v w s n,
        ∀ b t, obs181 (A m) b t x = obs181 (A n) b t x := by
  obtain ⟨U,l⟩ := selectedV7201Point (normalized173 v) (normalized173 w)
  obtain ⟨D,d⟩ := selectedV7197Ready v w ∅
  let S := U ∪ Finset.univ.image (fun i : Fin D.size => (⟨D.dim i,D.cell i⟩ : Cell200))
  refine ⟨S,?_⟩
  intro s
  let Y := fun n => {B // uses201 B S ∧ ready197 v w (sites198 s n) B}
  have step (n) (B : Y n) : ∃ Q : Y (n+1),
      ∀ x ∈ region198 v w s n, ∀ b t, obs181 Q.val b t x = obs181 B.val b t x := by
    obtain ⟨R,b,k⟩ := l (s n)
    obtain ⟨Q,g,z,p,h⟩ := selectedV7201Step B.val S B.property.1 _
      (selectedV7198Closed v w s n) B.property.2.2 (s n) R
      (fun i => Finset.mem_union_left _ (b i)) k
    refine ⟨⟨Q,g,z,?_⟩,p⟩
    intro x m
    apply h
    rcases m with a|a
    · exact Or.inl (Or.inl a)
    rw [sites198,Finset.range_add_one,Finset.image_insert] at a
    exact (Finset.mem_insert.mp a).elim Or.inr (fun e => Or.inl (Or.inr e))
  choose T e using step
  have init : Y 0 := ⟨D,fun i => Finset.mem_union_right _
    (Finset.mem_image_of_mem _ (Finset.mem_univ i)),by simpa [sites198] using d⟩
  let A : ∀ n, Y n := Nat.rec (motive := Y) init T
  refine ⟨fun n => (A n).val,fun n => (A n).property,?_⟩
  intro n m j x a b t
  induction m, j using Nat.le_induction with
  | base => rfl
  | succ i r ih =>
    exact (e i (A i) x (selectedV7198Grow v w s r a) b t).trans ih

theorem selectedV7201Trace (v w : Γ₈) (s : ℕ → T₈) :
    ∃ A : ℕ → Plan178 (normalized173 v) (normalized173 w),
      support200 A s ∧ (∀ n, ready197 v w (sites198 s n) (A n)) ∧
      ∃ Q, trace199 Q (sample199 s) A := by
  obtain ⟨S,g⟩ := selectedV7201Sequence v w
  obtain ⟨A,h,e⟩ := g s
  have f : support200 A s := by
    apply S.finite_toSet.subset
    rintro _ ⟨j,rfl⟩
    exact (h (j+1)).1 _
  refine ⟨A,f,fun n => (h n).2,selectedV7200Template A s f ?_ ?_⟩
  · intro j
    filter_upwards [eventually_ge_atTop (j+1)] with n l
    exact e _ n l (s j) (Or.inr (Finset.mem_image.mpr
      ⟨j,Finset.mem_range.mpr (Nat.lt_succ_self j),rfl⟩))
  intro x l n
  exact e 0 n (Nat.zero_le n) x (Or.inl (Or.inl
    ⟨selectedV7146Rim _ x l,selectedV7146Rim _ x l⟩))


theorem selectedV7201Family (v w : Γ₈) :
    ∃ (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
      ∀ F, uses201 (B F) S ∧ ready197 v w F (B F) := by
  obtain ⟨S,g⟩ := selectedV7201Sequence v w
  have a (F : Finset T₈) : ∃ Q, uses201 Q S ∧ ready197 v w F Q := by
    let s := fun n : ℕ => if h : n < F.toList.length then F.toList[n] else ((0,0) : T₈)
    obtain ⟨A,h,_⟩ := g s
    refine ⟨A F.toList.length,(h _).1,(h _).2.1,?_⟩
    intro x m
    apply (h F.toList.length).2.2 x
    refine m.imp_right ?_
    intro e
    obtain ⟨i,l,t⟩ := List.mem_iff_getElem.mp (Finset.mem_toList.mpr e)
    exact Finset.mem_image.mpr ⟨i,Finset.mem_range.mpr l,by unfold s; rw [dif_pos l]; exact t⟩
  choose B h using a
  exact ⟨S,B,h⟩

def pattern201 : Set T₈ := {x | stable179 P x}

theorem selectedV7201Compress {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ F, ready197 v w F (B F))
    (f : (Set.range (fun F => pattern201 (B F))).Finite) :
    ∃ F, ∀ G, ready197 v w G (B F) := by
  let J := Set.range (fun F => pattern201 (B F))
  letI : Fintype J := f.fintype
  obtain ⟨i,e⟩ := (selectedV7169FiniteTest (fun i : J => fun x => x ∈ i.val)).mpr
    (fun F => ⟨⟨pattern201 (B F),F,rfl⟩,fun x m => (h F).2 x (Or.inr m)⟩)
  obtain ⟨F,a⟩ := i.property
  refine ⟨F,fun _ => ⟨(h F).1,fun x _ => ?_⟩⟩
  change x ∈ pattern201 (B F)
  change pattern201 (B F) = i.val at a
  rw [a]
  exact e x

def finite201 (γ : Γ₈) : Prop :=
  ∃ (v w : Γ₈) (S : Finset Cell200)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
    track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
    (∀ F, uses201 (B F) S ∧ ready197 v w F (B F)) ∧
    (Set.range (fun F => pattern201 (B F))).Finite

theorem selectedV7201Menu (γ : Γ₈) : finite201 γ ↔ menu200 γ := by
  constructor
  · rintro ⟨v,w,S,B,l,r,h,f⟩
    obtain ⟨F,e⟩ := selectedV7201Compress B (fun G => (h G).2) f
    exact ⟨v,w,1,fun _ => B F,l,r,fun G => ⟨0,e G⟩⟩
  intro a
  obtain ⟨v,l,r⟩ := (selectedV7198Cancel γ).mpr ((selectedV7200Menu γ).mp a)
  obtain ⟨B,h,g⟩ := selectedV7198Diagonal v ∅
  let S := Finset.univ.image (fun i : Fin B.size => (⟨B.dim i,B.cell i⟩ : Cell200))
  refine ⟨v,v,S,fun _ => B,l,r,fun _ => ⟨fun i => Finset.mem_image_of_mem _
    (Finset.mem_univ i),h.1,fun x _ => ?_⟩,?_⟩
  · exact not_not.mp (fun n => g x ((selectedV7197Fixed B h.1 x).mpr n))
  exact (Set.finite_singleton (pattern201 B)).subset (by rintro _ ⟨_,rfl⟩; rfl)

theorem selectedV7201Powers {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    (spherical173 (sq172 u) ↔ finite201 (sq172 γ)) ∧
    (spherical173 (cube172 u) ↔ finite201 (cube172 γ)) := by
  exact ⟨(selectedV7200Double k h).trans (selectedV7201Menu _).symm,
    (selectedV7200Triple k h).trans (selectedV7201Menu _).symm⟩

theorem selectedV7201NoGo {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    ∃ (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
      (∀ F, uses201 (B F) S ∧ ready197 v w F (B F)) ∧
      (Set.range (fun F => pattern201 (B F))).Infinite := by
  obtain ⟨S,B,h⟩ := selectedV7201Family v w
  exact ⟨S,B,h,fun f => e ((selectedV7200Menu γ).mp
    ((selectedV7201Menu γ).mp ⟨v,w,S,B,l,r,h,f⟩))⟩

def powers201 := ∀ γ : Γ₈, SelectedV7139Closed γ →
  finite201 (sq172 γ) ∧ finite201 (cube172 γ)

theorem selectedV7201Bounded : powers201 ↔ bounded200 := by
  simp only [powers201,bounded200,selectedV7201Menu,← selectedV7200Joint]

theorem selectedV7201Kernel : powers201 ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7201Bounded.trans selectedV7200Kernel

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7201Milnor :
    powers201 ↔ ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7201Bounded.trans selectedV7200Milnor


theorem selectedV7201Faces (q : D₂ n) (f : ⦋m⦌ ⟶ ⦋n⦌) :
    ∃! r : D₂ m, (N₂).spine m r = (N₂).spine m ((N₂).map f.op q) ∧
      r.val.2 = fun i j k => q.val.2 (f i) (f j) (f k) := by
  refine ⟨(N₂).map f.op q,⟨rfl,rfl⟩,fun r e => ?_⟩
  exact selectedV7199Labels r _ e.1 e.2


theorem selectedV7201Counter :
    ∃ (S : Finset Cell200) (B : Finset T₈ →
      Plan178 (normalized173 (w₀ 0)) (normalized173 (w₀ 1))),
      (∀ F, uses201 (B F) S ∧ ready197 (w₀ 0) (w₀ 1) F (B F)) ∧
      (Set.range (fun F => pattern201 (B F))).Infinite := by
  obtain ⟨S,B,h⟩ := selectedV7201Family (w₀ 0) (w₀ 1)
  refine ⟨S,B,h,fun f => ?_⟩
  obtain ⟨F,k⟩ := selectedV7201Compress B (fun G => (h G).2) f
  have g : good178 (B F) := (selectedV7179Local _).mpr
    fun x => (k {x}).2 x (Or.inr (Finset.mem_singleton_self x))
  refine selectedV7178Conflict (B F) ?_ g
  intro a
  unfold normalized173 at a
  rw [selectedV7159Add,selectedV7159Add] at a
  have t := add_right_cancel a
  rw [selectedV7171Sphere,selectedV7171Sphere] at t
  have q := congrArg d₈ t
  rw [selectedV7138Retract,selectedV7138Retract] at q
  exact zero_ne_one q

def supported201 (γ : Γ₈) : Prop :=
  ∃ (v w : Γ₈) (S : Finset Cell200)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
    track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
    ∀ F, uses201 (B F) S ∧ ready197 v w F (B F)

theorem selectedV7201Supported (γ : Γ₈) : supported201 γ := by
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨S,B,h⟩ := selectedV7201Family v w
  exact ⟨v,w,S,B,l,r,h⟩

theorem selectedV7201Both (γ : Γ₈) :
    supported201 (sq172 γ) ∧ supported201 (cube172 γ) :=
  ⟨selectedV7201Supported _,selectedV7201Supported _⟩

#print axioms selectedV7201Side
#print axioms selectedV7201Point
#print axioms selectedV7201Assemble
#print axioms selectedV7201Repair
#print axioms selectedV7201Step
#print axioms selectedV7201Sequence
#print axioms selectedV7201Trace
#print axioms selectedV7201Family
#print axioms selectedV7201Compress
#print axioms selectedV7201Menu
#print axioms selectedV7201Powers
#print axioms selectedV7201NoGo
#print axioms selectedV7201Bounded
#print axioms selectedV7201Kernel
#print axioms selectedV7201Milnor
#print axioms selectedV7201Faces
#print axioms selectedV7201Counter
#print axioms selectedV7201Supported
#print axioms selectedV7201Both
end
end KUOS.Architecture.QiC60KanV7201
