import KUOS.Architecture.QiC60KanV7_144

/-! Supported faces, faithfulness of singular realization, and relative comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7145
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



section Faces
open Filter
variable {K : SSet.{0}} {l : ℕ}

theorem selectedV7145LiftIndex (f : ⦋m⦌ ⟶ ⦋n⦌) (g : ⦋l⦌ ⟶ ⦋n⦌)
    (P : Fin (m+1) → Prop) (h : ∀ j, ∃ i, f i = g j ∧ P i) :
    ∃ s : ⦋l⦌ ⟶ ⦋m⦌, s ≫ f = g ∧ ∀ j, P (s j) := by
  classical
  have ex (y : Set.range (fun j => g j)) : ∃ i, f i = y.val ∧ P i := by
    obtain ⟨y,j,rfl⟩ := y
    exact h j
  choose t e p using ex
  let r := fun j => t ⟨g j,j,rfl⟩
  have a (j) : f (r j) = g j := e ⟨g j,j,rfl⟩
  have b : Monotone r := by
    intro i j le
    rcases (g.toOrderHom.monotone le).eq_or_lt with eq|lt
    · exact le_of_eq (congrArg t (Subtype.ext eq))
    · by_contra! bad
      have d := f.toOrderHom.monotone bad.le
      change f (r j) ≤ f (r i) at d
      rw [a,a] at d
      exact (not_le.mpr lt) d
  refine ⟨SimplexCategory.mkHom ⟨r,b⟩,?_,fun j => p ⟨g j,j,rfl⟩⟩
  ext j
  exact congrArg Fin.val (a j)

def SelectedV7145Seen (q : K _⦋n⦌) (x : S₂ n) (p : K _⦋l⦌) : Prop :=
  ∃ g : ⦋l⦌ ⟶ ⦋n⦌, K.map g.op q = p ∧ ∀ i, x.val (g i) ≠ 0

theorem selectedV7145Pull (f : ⦋m⦌ ⟶ ⦋n⦌) (q : K _⦋n⦌) (x : S₂ m) (p : K _⦋l⦌) :
    SelectedV7145Seen (K.map f.op q) x p ↔ SelectedV7145Seen q (M₂ f x) p := by
  constructor
  · rintro ⟨g,rfl,h⟩
    refine ⟨g ≫ f,?_,fun j => (selectedV7144Support f x _).mpr ⟨g j,rfl,h j⟩⟩
    rw [op_comp,K.map_comp]
    rfl
  · rintro ⟨g,rfl,h⟩
    obtain ⟨s,e,a⟩ := selectedV7145LiftIndex f g (fun i => x.val i ≠ 0)
      (fun j => (selectedV7144Support f x _).mp (h j))
    refine ⟨s,?_,a⟩
    rw [← comp_apply,← K.map_comp,← op_comp,e]

theorem selectedV7145Stars (K : SSet.{0}) (l : ℕ) :
    ∃ V : K _⦋l⦌ → Set (SSet.toTop.obj K), (∀ p, IsOpen (V p)) ∧
      (∀ x, ∃ p, x ∈ V p) ∧ ∀ k (q : K _⦋k⦌) (x : S₂ k) p,
        selectedV7143Simplex K q x ∈ V p ↔ SelectedV7145Seen q x p := by
  let d := fun (k : ℕ) (q : K _⦋k⦌) (x : S₂ k) => {p : K _⦋l⦌ | SelectedV7145Seen q x p}
  obtain ⟨D,e⟩ := selectedV7143Descend d (fun f q x => Set.ext (fun p => selectedV7145Pull f q x p))
  refine ⟨fun p => {x | p ∈ D x},?_,?_,?_⟩
  · intro p
    apply selectedV7143Open
    intro k q
    apply isOpen_iff_mem_nhds.mpr
    intro x hx
    change p ∈ D (selectedV7143Simplex K q x) at hx
    rw [e] at hx
    obtain ⟨g,a,h⟩ := hx
    have ev : ∀ᶠ y : S₂ k in 𝓝 x, ∀ i, y.val (g i) ≠ 0 := by
      apply Filter.eventually_all.mpr
      intro i
      have c : Continuous (fun y : S₂ k => y.val (g i)) :=
        (continuous_apply _).comp continuous_subtype_val
      exact (isOpen_ne_fun c continuous_const).mem_nhds (h i)
    filter_upwards [ev] with y hy
    change p ∈ D (selectedV7143Simplex K q y)
    rw [e]
    exact ⟨g,a,hy⟩
  · intro y
    obtain ⟨k,q,x,rfl⟩ := selectedV7143Present y
    obtain ⟨r,_,h⟩ := selectedV7134Support x
    let g : ⦋l⦌ ⟶ ⦋k⦌ := SimplexCategory.mkHom (OrderHom.const (Fin (l+1)) (r 0))
    refine ⟨K.map g.op q,?_⟩
    change _ ∈ D (selectedV7143Simplex K q x)
    rw [e]
    exact ⟨g,rfl,fun _ => h 0⟩
  · intro k q x p
    change p ∈ D (selectedV7143Simplex K q x) ↔ _
    rw [e]
    rfl

theorem selectedV7145Center (n : ℕ) : ∃ x : S₂ n, ∀ i, x.val i ≠ 0 := by
  let c : ℝ := (↑n + 1)⁻¹
  have h : 0 < c := by unfold c; positivity
  refine ⟨⟨fun _ => c,fun _ => h.le,?_⟩,fun _ => h.ne'⟩
  simp only [Finset.sum_const,Finset.card_univ,Fintype.card_fin,nsmul_eq_mul,Nat.cast_add,Nat.cast_one]
  exact mul_inv_cancel₀ (by positivity : (↑n + 1 : ℝ) ≠ 0)

theorem selectedV7145Detect (p q : K _⦋n⦌)
    (e : (sSetTopAdj.unit.app K).app (op ⦋n⦌) p = (sSetTopAdj.unit.app K).app (op ⦋n⦌) q) :
    ∃ g : ⦋n⦌ ⟶ ⦋n⦌, K.map g.op q = p := by
  obtain ⟨V,_,_,a⟩ := selectedV7145Stars K n
  obtain ⟨x,h⟩ := selectedV7145Center n
  have b := (a n p x p).mpr ⟨𝟙 _,by rw [op_id,K.map_id]; rfl,h⟩
  have u : selectedV7143Simplex K p = selectedV7143Simplex K q := by
    unfold selectedV7143Simplex
    rw [e]
  rw [u] at b
  obtain ⟨g,d,_⟩ := (a n q x p).mp b
  exact ⟨g,d⟩


theorem selectedV7145Rigid (p : K.nonDegenerate n) (f : ⦋n⦌ ⟶ ⦋n⦌)
    (e : K.map f.op p.val = p.val) : f = 𝟙 _ := by
  have hf : Epi f := by
    by_contra h
    have z := selectedV7134Boundary f h p.val
    rw [e] at z
    exact (lt_irrefl n) ((K.mem_skeleton_obj_iff_of_nonDegenerate p n).mp z)
  have hi : Function.Injective (fun i => f i) := Finite.injective_iff_surjective.mpr
    (SimplexCategory.epi_iff_surjective.mp hf)
  haveI : Mono f := SimplexCategory.mono_iff_injective.mpr hi
  exact SimplexCategory.eq_id_of_mono f

theorem selectedV7145Restriction (p : K.nonDegenerate n) (q : K _⦋n⦌)
    (e : (sSetTopAdj.unit.app K).app (op ⦋n⦌) p.val = (sSetTopAdj.unit.app K).app (op ⦋n⦌) q) :
    q = p.val := by
  obtain ⟨f,a⟩ := selectedV7145Detect p.val q e
  obtain ⟨g,b⟩ := selectedV7145Detect q p.val e.symm
  have t : f ≫ g = 𝟙 _ := by
    apply selectedV7145Rigid p
    rw [op_comp,K.map_comp,comp_apply,b,a]
  haveI : Mono f := mono_of_mono_fac t
  rw [SimplexCategory.eq_id_of_mono f,op_id,K.map_id] at a
  exact a

theorem selectedV7145Slice (p : K.nonDegenerate n) (q : K.nonDegenerate l)
    (f : ⦋m⦌ ⟶ ⦋n⦌) (g : ⦋m⦌ ⟶ ⦋l⦌)
    (e : (sSetTopAdj.unit.app K).app (op ⦋m⦌) (K.map f.op p.val) =
      (sSetTopAdj.unit.app K).app (op ⦋m⦌) (K.map g.op q.val))
    (s : ⦋n⦌ ⟶ ⦋m⦌) (hs : s ≫ f = 𝟙 _) :
    K.map (s ≫ g).op q.val = p.val := by
  apply selectedV7145Restriction p
  let u := sSetTopAdj.unit.app K
  have a := ConcreteCategory.congr_hom (u.naturality s.op) (K.map f.op p.val)
  have b := ConcreteCategory.congr_hom (u.naturality s.op) (K.map g.op q.val)
  change u.app _ (K.map s.op (K.map f.op p.val)) = (TopCat.toSSet.obj (SSet.toTop.obj K)).map s.op (u.app _ (K.map f.op p.val)) at a
  change u.app _ (K.map s.op (K.map g.op q.val)) = (TopCat.toSSet.obj (SSet.toTop.obj K)).map s.op (u.app _ (K.map g.op q.val)) at b
  rw [← comp_apply,← K.map_comp,← op_comp,hs,op_id,K.map_id] at a
  rw [← comp_apply,← K.map_comp,← op_comp] at b
  exact a.trans ((congrArg ((TopCat.toSSet.obj (SSet.toTop.obj K)).map s.op) e).trans b.symm)

theorem selectedV7145Degree (p : K.nonDegenerate n) (q : K.nonDegenerate l)
    (f : ⦋m⦌ ⟶ ⦋n⦌) (g : ⦋m⦌ ⟶ ⦋l⦌) [Epi f] [Epi g]
    (e : (sSetTopAdj.unit.app K).app (op ⦋m⦌) (K.map f.op p.val) =
      (sSetTopAdj.unit.app K).app (op ⦋m⦌) (K.map g.op q.val)) : n = l := by
  obtain ⟨⟨s,a⟩⟩ := isSplitEpi_of_epi f
  obtain ⟨⟨t,b⟩⟩ := isSplitEpi_of_epi g
  have x := selectedV7145Slice p q f g e s a
  have y := selectedV7145Slice q p g f e.symm t b
  have r : (s ≫ g) ≫ (t ≫ f) = 𝟙 _ := by
    apply selectedV7145Rigid p
    rw [op_comp,K.map_comp,comp_apply,y,x]
  have u : (t ≫ f) ≫ (s ≫ g) = 𝟙 _ := by
    apply selectedV7145Rigid q
    rw [op_comp,K.map_comp,comp_apply,x,y]
  haveI : Mono (s ≫ g) := mono_of_mono_fac r
  haveI : Mono (t ≫ f) := mono_of_mono_fac u
  exact le_antisymm (SimplexCategory.len_le_of_mono (s ≫ g))
    (SimplexCategory.len_le_of_mono (t ≫ f))

theorem selectedV7145Unit (K : SSet.{0}) (m : ℕ) :
    Function.Injective ((sSetTopAdj.unit.app K).app (op ⦋m⦌)) := by
  intro a b e
  obtain ⟨n,f,hf,p,rfl⟩ := K.exists_nonDegenerate a
  obtain ⟨l,g,hg,q,rfl⟩ := K.exists_nonDegenerate b
  have h := selectedV7145Degree p q f g e
  subst l
  obtain ⟨⟨s,hs⟩⟩ := isSplitEpi_of_epi f
  obtain ⟨⟨t,ht⟩⟩ := isSplitEpi_of_epi g
  have y := selectedV7145Slice q p g f e.symm t ht
  have fix (u : ⦋n⦌ ⟶ ⦋m⦌) (hu : u ≫ f = 𝟙 _) : u ≫ g = 𝟙 _ := by
    have x := selectedV7145Slice p q f g e u hu
    have r : (u ≫ g) ≫ (t ≫ f) = 𝟙 _ := by
      apply selectedV7145Rigid p
      rw [op_comp,K.map_comp,comp_apply,y,x]
    haveI : Mono (u ≫ g) := mono_of_mono_fac r
    exact SimplexCategory.eq_id_of_mono _
  have a := selectedV7145Slice p q f g e s hs
  rw [fix s hs,op_id,K.map_id] at a
  have eq : f = g := by
    ext i
    have ex (j : Fin (n+1)) : ∃ k, f k = (𝟙 ⦋n⦌) j ∧ (f k = f i → k = i) := by
      by_cases d : j = f i
      · exact ⟨i,d.symm,fun _ => rfl⟩
      obtain ⟨k,hk⟩ := SimplexCategory.epi_iff_surjective.mp hf j
      exact ⟨k,hk,fun z => (d (hk.symm.trans z)).elim⟩
    obtain ⟨u,hu,v⟩ := selectedV7145LiftIndex f (𝟙 _) (fun k => f k = f i → k = i) ex
    have a₁ : f (u (f i)) = f i := congrArg (fun w : ⦋n⦌ ⟶ ⦋n⦌ => w (f i)) hu
    have a₂ : g (u (f i)) = f i := congrArg (fun w : ⦋n⦌ ⟶ ⦋n⦌ => w (f i)) (fix u hu)
    rw [v _ a₁] at a₂
    exact congrArg Fin.val a₂.symm
  rw [eq]
  exact congrArg (K.map g.op) (show q.val = p.val from a).symm

end Faces


section Comparison
variable {K A : SSet.{0}}

theorem selectedV7145Faithful (K : SSet.{0}) (f g : A ⟶ K)
    (h : f ≫ sSetTopAdj.unit.app K = g ≫ sSetTopAdj.unit.app K) : f = g := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  exact selectedV7145Unit K i.unop.len (ConcreteCategory.congr_hom (NatTrans.congr_app h i) x)

theorem selectedV7145Descent (K : SSet.{0}) (F : A ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) :
    (∃! G : A ⟶ K, G ≫ sSetTopAdj.unit.app K = F) ↔
      ∀ i (x : A.obj i), ∃ q : K.obj i, (sSetTopAdj.unit.app K).app i q = F.app i x := by
  constructor
  · rintro ⟨G,e,_⟩ i x
    exact ⟨G.app i x,ConcreteCategory.congr_hom (NatTrans.congr_app e i) x⟩
  · intro h
    choose Q p using h
    let u := sSetTopAdj.unit.app K
    let G : A ⟶ K := {
      app := fun i => TypeCat.ofHom (Q i)
      naturality := by
        intro i j f
        apply ConcreteCategory.hom_ext
        intro x
        apply selectedV7145Unit K j.unop.len
        change u.app j (Q j (A.map f x)) = u.app j (K.map f (Q i x))
        have e := ConcreteCategory.congr_hom (u.naturality f) (Q i x)
        change u.app j (K.map f (Q i x)) = (TopCat.toSSet.obj (SSet.toTop.obj K)).map f (u.app i (Q i x)) at e
        rw [e]
        exact (p j _).trans ((ConcreteCategory.congr_hom (F.naturality f) x).trans
          (congrArg ((TopCat.toSSet.obj (SSet.toTop.obj K)).map f) (p i x).symm)) }
    have eq : G ≫ u = F := by
      apply NatTrans.ext
      funext i
      apply ConcreteCategory.hom_ext
      exact p i
    exact ⟨G,eq,fun f a => selectedV7145Faithful K f G (a.trans eq.symm)⟩

theorem selectedV7145Common {Z : SSet.{0}} (u : K ⟶ Z) (inj : Function.Injective (u.app (op ⦋1⦌))) {J : Type} (F : J → Z _⦋2⦌)
    (rep : ∀ j, ∃ q : K _⦋2⦌, u.app (op ⦋2⦌) q = F j) :
    ∃ Q : J → K _⦋2⦌, (∀ j, u.app (op ⦋2⦌) (Q j) = F j) ∧
      ∀ i j (a b : ⦋1⦌ ⟶ ⦋2⦌), Z.map a.op (F i) =
        Z.map b.op (F j) → K.map a.op (Q i) = K.map b.op (Q j) := by
  choose Q p using rep
  refine ⟨Q,p,?_⟩
  intro i j a b h
  rw [← p i,← p j] at h
  apply inj
  exact (ConcreteCategory.congr_hom (u.naturality a.op) (Q i)).trans
    (h.trans (ConcreteCategory.congr_hom (u.naturality b.op) (Q j)).symm)

theorem selectedV7145Shared {J : Type} (F : J → (TopCat.toSSet.obj (SSet.toTop.obj K)) _⦋2⦌)
    (rep : ∀ j, ∃ q : K _⦋2⦌, (sSetTopAdj.unit.app K).app (op ⦋2⦌) q = F j) :
    ∃ Q : J → K _⦋2⦌, (∀ j, (sSetTopAdj.unit.app K).app (op ⦋2⦌) (Q j) = F j) ∧
      ∀ i j (a b : ⦋1⦌ ⟶ ⦋2⦌), (TopCat.toSSet.obj (SSet.toTop.obj K)).map a.op (F i) =
        (TopCat.toSSet.obj (SSet.toTop.obj K)).map b.op (F j) → K.map a.op (Q i) = K.map b.op (Q j) := by
  exact selectedV7145Common (sSetTopAdj.unit.app K) (selectedV7145Unit K 1) F rep

end Comparison

theorem selectedV7145Mesh {J E : Type} (a b c : J → E) (w : E → ℤ) :
    (∃ Q : J → SelectedV7120Data (Fin 3), ∀ j, (Q j).val.1 0 1 = w (a j) ∧
      (Q j).val.1 1 2 = w (b j) ∧ (Q j).val.1 0 2 = w (c j)) ↔
      ∀ j, selectedV7120Parity (w (c j)) =
        xor (selectedV7120Parity (w (a j))) (selectedV7120Parity (w (b j))) := by
  constructor
  · rintro ⟨Q,h⟩ j
    exact (selectedV7124Triangle _ _ _).mp ⟨Q j,h j⟩
  · intro h
    choose Q p using fun j => (selectedV7124Triangle _ _ _).mpr (h j)
    exact ⟨Q,p⟩

theorem selectedV7145Boundary {J E : Type} [Fintype J] [Fintype E]
    (inc : J → E → ℤ) (w : E → ℤ) (bd : Finset E)
    (cancel : ∀ e, e ∉ bd → ∑ j, inc j e = 0) :
    (∑ j, ∑ e, inc j e * w e) = ∑ e ∈ bd, (∑ j, inc j e) * w e := by
  classical
  rw [Finset.sum_comm]
  simp only [← Finset.sum_mul]
  exact (Finset.sum_subset (Finset.subset_univ bd)
    (fun e _ h => by rw [cancel e h,zero_mul])).symm

theorem selectedV7145Flip (a b c d : ℤ) :
    (∃ e : ℤ, (∃ q : SelectedV7120Data (Fin 3), q.val.1 0 1 = a ∧ q.val.1 1 2 = b ∧ q.val.1 0 2 = e) ∧
      (∃ q : SelectedV7120Data (Fin 3), q.val.1 0 1 = e ∧ q.val.1 1 2 = c ∧ q.val.1 0 2 = d)) ↔
    (∃ e : ℤ, (∃ q : SelectedV7120Data (Fin 3), q.val.1 0 1 = b ∧ q.val.1 1 2 = c ∧ q.val.1 0 2 = e) ∧
      (∃ q : SelectedV7120Data (Fin 3), q.val.1 0 1 = a ∧ q.val.1 1 2 = e ∧ q.val.1 0 2 = d)) := by
  have assoc (x y z : Bool) : xor (xor x y) z = xor x (xor y z) := by
    cases x <;> cases y <;> cases z <;> rfl
  constructor
  · rintro ⟨e,h₀,k₀⟩
    have h := (selectedV7124Triangle _ _ _).mp h₀
    have k := (selectedV7124Triangle _ _ _).mp k₀
    rw [h,assoc] at k
    exact ⟨b+c,(selectedV7124Triangle _ _ _).mpr (by rw [selectedV7121Parity]),
      (selectedV7124Triangle _ _ _).mpr (by rw [selectedV7121Parity]; exact k)⟩
  · rintro ⟨e,h₀,k₀⟩
    have h := (selectedV7124Triangle _ _ _).mp h₀
    have k := (selectedV7124Triangle _ _ _).mp k₀
    rw [h,← assoc] at k
    exact ⟨a+b,(selectedV7124Triangle _ _ _).mpr (by rw [selectedV7121Parity]),
      (selectedV7124Triangle _ _ _).mpr (by rw [selectedV7121Parity]; exact k)⟩


def SelectedV7145FiniteNull : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ L : (N₂).Subcomplex, SSet.Finite L ∧ ∃ f : C(T₈,SSet.toTop.obj L.toSSet),
      ∃ z : SSet.toTop.obj L.toSSet, (∀ x, SSet.toTop.map L.ι (f x) = e₈ γ x) ∧
        SSet.toTop.map L.ι z = o₀ ∧ f.HomotopicRel (ContinuousMap.const _ z) b₉

theorem selectedV7145Finite : SelectedV7145FiniteNull ↔ Function.Bijective a₀ := by
  rw [selectedV7139Projection]
  constructor
  · intro h γ c
    obtain ⟨L,t,f,z,p,q,r⟩ := h γ c
    exact (selectedV7139Null γ).mpr ((selectedV7144Relative N₂ _ _ b₉).mpr
      ⟨L,t,f,ContinuousMap.const _ z,p,fun _ => q,r⟩)
  · intro h γ c
    obtain ⟨L,t,f,g,p,q,r⟩ := (selectedV7144Relative N₂ _ _ b₉).mp
      ((selectedV7139Null γ).mp (h γ c))
    let z := g (0,0)
    have eq : g = ContinuousMap.const _ z := by
      apply ContinuousMap.ext
      intro x
      exact selectedV7143Injective L ((q x).trans (q (0,0)).symm)
    exact ⟨L,t,f,z,p,q (0,0),eq ▸ r⟩

theorem selectedV7145Approx : SelectedV7145FiniteNull ↔
    ∀ γ : Γ₈, ∃ l : List ℤ, γ.Homotopic (selectedV7143Fold (l.map selectedV7124Sphere)) :=
  selectedV7145Finite.trans (selectedV7138Complete.trans selectedV7144Approx.symm)

def selectedV7145Equiv (h : SelectedV7145FiniteNull) : ℤ ≃+ G₀ :=
  selectedV7139Equiv (selectedV7139Comparison.mp (selectedV7145Finite.mp h))

section Extension
variable {A B K X Y : SSet.{0}}

theorem selectedV7145Extension (i : A ⟶ B) (f : A ⟶ K)
    (F : B ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) (eq : i ≫ F = f ≫ sSetTopAdj.unit.app K)
    (h : ∀ j (x : B.obj j), (¬ ∃ a, i.app j a = x) →
      ∃ q : K.obj j, (sSetTopAdj.unit.app K).app j q = F.app j x) :
    ∃! G : B ⟶ K, i ≫ G = f ∧ G ≫ sSetTopAdj.unit.app K = F := by
  have allCells (j) (x : B.obj j) : ∃ q : K.obj j, (sSetTopAdj.unit.app K).app j q = F.app j x := by
    by_cases e : ∃ a, i.app j a = x
    · obtain ⟨a,rfl⟩ := e
      exact ⟨f.app j a,(ConcreteCategory.congr_hom (NatTrans.congr_app eq j) a).symm⟩
    exact h j x e
  obtain ⟨G,p,u⟩ := (selectedV7145Descent K F).mpr allCells
  exact ⟨G,⟨selectedV7145Faithful K _ _ (by rw [Category.assoc,p]; exact eq),p⟩,fun g e => u g e.2⟩

local notation "Row₃" => selectedV7125Row
local notation "res₃" => selectedV7125Restrict

theorem selectedV7145Frame (i : A ⟶ B) (j : X ⟶ Y) (f : X ⟶ Row₃ B) (g : Y ⟶ Row₃ A)
    (sq : CommSq f j (res₃ i) g)
    (F : Y ⟶ TopCat.toSSet.obj (SSet.toTop.obj (Row₃ B)))
    (left : j ≫ F = f ≫ sSetTopAdj.unit.app (Row₃ B))
    (right : F ≫ TopCat.toSSet.map (SSet.toTop.map (res₃ i)) = g ≫ sSetTopAdj.unit.app (Row₃ A))
    (h : ∀ k (x : Y.obj k), (¬ ∃ a, j.app k a = x) →
      ∃ q : (Row₃ B).obj k, (sSetTopAdj.unit.app (Row₃ B)).app k q = F.app k x) :
    sq.HasLift := by
  obtain ⟨G,⟨p,u⟩,_⟩ := selectedV7145Extension j f F left h
  refine CommSq.HasLift.mk' { l := G, fac_left := p, fac_right := ?_ }
  apply selectedV7145Faithful (Row₃ A)
  have a : res₃ i ≫ sSetTopAdj.unit.app (Row₃ A) =
      sSetTopAdj.unit.app (Row₃ B) ≫ TopCat.toSSet.map (SSet.toTop.map (res₃ i)) :=
    sSetTopAdj.unit.naturality (res₃ i)
  rw [Category.assoc,a]
  let v := TopCat.toSSet.map (SSet.toTop.map (res₃ i))
  exact (Category.assoc G (sSetTopAdj.unit.app (Row₃ B)) v).symm.trans
    ((congrArg (fun w : Y ⟶ TopCat.toSSet.obj (SSet.toTop.obj (Row₃ B)) => w ≫ v) u).trans right)

end Extension

#print axioms selectedV7145LiftIndex
#print axioms SelectedV7145Seen
#print axioms selectedV7145Pull
#print axioms selectedV7145Stars
#print axioms selectedV7145Center
#print axioms selectedV7145Detect
#print axioms selectedV7145Rigid
#print axioms selectedV7145Restriction
#print axioms selectedV7145Slice
#print axioms selectedV7145Degree
#print axioms selectedV7145Unit
#print axioms selectedV7145Faithful
#print axioms selectedV7145Descent
#print axioms selectedV7145Common
#print axioms selectedV7145Shared
#print axioms selectedV7145Mesh
#print axioms selectedV7145Boundary
#print axioms selectedV7145Flip
#print axioms SelectedV7145FiniteNull
#print axioms selectedV7145Finite
#print axioms selectedV7145Approx
#print axioms selectedV7145Equiv
#print axioms selectedV7145Extension
#print axioms selectedV7145Frame
end
end KUOS.Architecture.QiC60KanV7145
