import KUOS.Architecture.QiC60KanV7_142

/-! Continuous finite lifts, triangle data, based pasting and frame restrictions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7143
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

section General
variable {K : SSet.{0}}

def selectedV7143Simplex (K : SSet.{0}) (q : K _⦋n⦌) : C(S₂ n,SSet.toTop.obj K) :=
  TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌) ((sSetTopAdj.unit.app K).app _ q)

theorem selectedV7143Unit (K : SSet.{0}) (f : ⦋m⦌ ⟶ ⦋n⦌)
    (q : K _⦋n⦌) (x : S₂ m) :
    selectedV7143Simplex K (K.map f.op q) x = selectedV7143Simplex K q (M₂ f x) := by
  let w := sSetTopAdj.unit.app K
  have e : w.app (op ⦋m⦌) (K.map f.op q) =
      (TopCat.toSSet.obj (SSet.toTop.obj K)).map f.op (w.app (op ⦋n⦌) q) :=
    ConcreteCategory.congr_hom (w.naturality f.op) q
  change TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋m⦌) (w.app _ (K.map f.op q)) x = _
  rw [e]
  rfl

theorem selectedV7143Present (x : (SSet.toTop.obj K)) :
    ∃ (k : ℕ) (q : K _⦋k⦌) (u : S₂ k), selectedV7143Simplex K q u = x := by
  let B := ULift.{0} Prop
  letI : TopologicalSpace B := ⊤
  let Y := TopCat.of B
  let p : (SSet.toTop.obj K) → B := fun y => ⟨∃ (k : ℕ) (q : K _⦋k⦌) (u : S₂ k), selectedV7143Simplex K q u = y⟩
  let h : (SSet.toTop.obj K) ⟶ Y := TopCat.ofHom (⟨p,continuous_top⟩ : C((SSet.toTop.obj K),B))
  let c : (SSet.toTop.obj K) ⟶ Y := TopCat.ofHom (⟨fun _ => ⟨True⟩,continuous_top⟩ : C((SSet.toTop.obj K),B))
  have e : h = c := by
    apply (sSetTopAdj.homEquiv K Y).injective
    rw [Adjunction.homEquiv_unit,Adjunction.homEquiv_unit]
    apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv Y i).injective
    apply ContinuousMap.ext
    intro u
    change p (selectedV7143Simplex (n := i.unop.len) K q u) = (⟨True⟩ : B)
    apply congrArg ULift.up
    exact eq_true ⟨i.unop.len,q,u,rfl⟩
  have a := congrArg (fun w : (SSet.toTop.obj K) ⟶ Y => (show B from w x).down) e
  exact a.mpr trivial

theorem selectedV7143Open (W : Set (SSet.toTop.obj K))
    (opn : ∀ k (q : K _⦋k⦌), IsOpen ((selectedV7143Simplex K q) ⁻¹' W)) : IsOpen W := by
  let B := ULift.{0} Prop
  let T : Set B := {b | b.down}
  letI : TopologicalSpace B := TopologicalSpace.generateFrom {T}
  let Y := TopCat.of B
  let d (k : ℕ) (q : K _⦋k⦌) (u : S₂ k) : B := ⟨selectedV7143Simplex K q u ∈ W⟩
  have cd (k : ℕ) (q : K _⦋k⦌) : Continuous (d k q) := by
    apply continuous_generateFrom_iff.mpr
    intro s hs
    obtain rfl : s = T := hs
    exact opn k q
  let a : K ⟶ TopCat.toSSet.obj Y := {
    app := fun i => TypeCat.ofHom fun q =>
      (TopCat.toSSetObjEquiv Y i).symm ⟨d i.unop.len q,cd i.unop.len q⟩
    naturality := by
      intro i j f
      apply ConcreteCategory.hom_ext
      intro q
      apply (TopCat.toSSetObjEquiv Y j).injective
      apply ContinuousMap.ext
      intro u
      exact congrArg (fun y => (⟨y ∈ W⟩ : B)) (selectedV7143Unit K f.unop q u) }
  let h := (sSetTopAdj.homEquiv K Y).symm a
  have he : (sSetTopAdj.unit.app K) ≫ TopCat.toSSet.map h = a := (sSetTopAdj.homEquiv K Y).apply_symm_apply _
  have eq : W = h ⁻¹' T := by
    ext x
    obtain ⟨k,q,u,rfl⟩ := selectedV7143Present x
    have e : h (selectedV7143Simplex K q u) = d k q u := congrArg (fun w : K ⟶ TopCat.toSSet.obj Y =>
      TopCat.toSSetObjEquiv Y (op ⦋k⦌) (w.app _ q) u) he
    rw [Set.mem_preimage,e]
    rfl
  have ot : IsOpen T := TopologicalSpace.GenerateOpen.basic T (Set.mem_singleton _)
  rw [eq]
  exact ot.preimage h.hom.continuous

theorem selectedV7143Descend {B : Type} (d : ∀ k, K _⦋k⦌ → S₂ k → B)
    (coh : ∀ {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a),
      d a (K.map f.op q) x = d b q (M₂ f x)) :
    ∃ h : (SSet.toTop.obj K) → B, ∀ k (q : K _⦋k⦌) (x : S₂ k), h (selectedV7143Simplex K q x) = d k q x := by
  letI : TopologicalSpace B := ⊤
  let Y := TopCat.of B
  let a : K ⟶ TopCat.toSSet.obj Y := {
    app := fun i => TypeCat.ofHom fun q =>
      (TopCat.toSSetObjEquiv Y i).symm ⟨d i.unop.len q,continuous_top⟩
    naturality := by
      intro i j f
      apply ConcreteCategory.hom_ext
      intro q
      apply (TopCat.toSSetObjEquiv Y j).injective
      apply ContinuousMap.ext
      intro x
      exact coh f.unop q x }
  let h := (sSetTopAdj.homEquiv K Y).symm a
  have he : (sSetTopAdj.unit.app K) ≫ TopCat.toSSet.map h = a := (sSetTopAdj.homEquiv K Y).apply_symm_apply _
  exact ⟨fun x => h x,fun k q x => congrArg (fun w : K ⟶ TopCat.toSSet.obj Y =>
    TopCat.toSSetObjEquiv Y (op ⦋k⦌) (w.app _ q) x) he⟩



def selectedV7143Cell (L : K.Subcomplex) (q : L.toSSet _⦋n⦌) : C(S₂ n,(SSet.toTop.obj L.toSSet)) :=
  TopCat.toSSetObjEquiv ((SSet.toTop.obj L.toSSet)) (op ⦋n⦌) ((sSetTopAdj.unit.app L.toSSet).app _ q)

theorem selectedV7143Map (L : K.Subcomplex) (q : L.toSSet _⦋n⦌) (x : S₂ n) :
    (SSet.toTop.map L.ι) (selectedV7143Cell L q x) = selectedV7143Simplex K q.val x := by
  have e := ConcreteCategory.congr_hom
    (NatTrans.congr_app (sSetTopAdj.unit.naturality L.ι) (op ⦋n⦌)) q
  exact congrArg (fun u => TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌) u x) e.symm

theorem selectedV7143Natural (L : K.Subcomplex) (f : ⦋m⦌ ⟶ ⦋n⦌)
    (q : L.toSSet _⦋n⦌) (x : S₂ m) :
    selectedV7143Cell L (L.toSSet.map f.op q) x = selectedV7143Cell L q (M₂ f x) :=
  selectedV7143Unit L.toSSet f q x

def SelectedV7143On (L : K.Subcomplex) (i : ℕ) (q : (K) _⦋i⦌) (v : S₂ i → Option ((SSet.toTop.obj L.toSSet))) : Prop :=
  ∀ h : q ∈ L.obj (op ⦋i⦌), ∀ x, v x = some (selectedV7143Cell L (n := i) ⟨q,h⟩ x)

def SelectedV7143Good (L : K.Subcomplex) (i : ℕ) (q : (K) _⦋i⦌) (v : S₂ i → Option ((SSet.toTop.obj L.toSSet))) : Prop :=
  (SelectedV7143On L i q v ∧ ∀ {j : ℕ} (f : ⦋j⦌ ⟶ ⦋i⦌),
    SelectedV7143On L j ((K).map f.op q) (fun x => v (M₂ f x))) ∧
  ∀ T : Set ((SSet.toTop.obj L.toSSet)), IsClosed T → IsClosed (v ⁻¹' (some '' T))

theorem selectedV7143Attach (L : K.Subcomplex) (n : ℕ) (d : SelectedV7134Data K (Option ((SSet.toTop.obj L.toSSet))))
    (h : SelectedV7134Coherent n d)
    (hd : ∀ i q, SelectedV7134Old K n q → SelectedV7143Good L i q (d i q))
    (p : (K).nonDegenerate n) :
    ∃ v, SelectedV7143Good L n p.val v ∧ SelectedV7134Matches n d p v := by
  classical
  by_cases hp : p.val ∈ L.obj (op ⦋n⦌)
  · let q : L.toSSet _⦋n⦌ := ⟨p.val,hp⟩
    let v := fun x => some (selectedV7143Cell L q x)
    refine ⟨v,⟨⟨fun _ _ => rfl,?_⟩,?_⟩,?_⟩
    · intro j f _ x
      exact congrArg some (selectedV7143Natural L f q x).symm
    · intro T ht
      have e : v ⁻¹' (some '' T) = (selectedV7143Cell L q) ⁻¹' T := by
        ext x
        simp [v]
      rw [e]
      exact ht.preimage (selectedV7143Cell L q).continuous
    · intro j f hf x
      exact ((hd j _ (selectedV7134Boundary f hf p.val)).1.1 (L.map f.op hp) x).trans
        (congrArg some (selectedV7143Natural L f q x))
  obtain ⟨b,hb⟩ := selectedV7134RimValue d h p.val
  let v : S₂ n → Option ((SSet.toTop.obj L.toSSet)) := fun x => if hx : x ∈ R₂ n then b ⟨x,hx⟩ else none
  have rim (x : S₂ n) (hx : x ∈ R₂ n) : v x = b ⟨x,hx⟩ := dif_pos hx
  have mat : SelectedV7134Matches n d p v := by
    intro i f hf x
    exact (selectedV7134RimMap d h p.val b hb f hf x).trans
      (rim _ (selectedV7134Miss f hf x)).symm
  have face (i : Fin (n+1)) (x : S₂ n) (hi : x.val i = 0) :
      ∃ r : ⦋n⦌ ⟶ ⦋n⦌, ¬ Epi r ∧ ∀ y : S₂ n, y.val i = 0 →
        v y = d n ((K).map r.op p.val) y ∧ M₂ r y = y := by
    obtain ⟨r,a,c⟩ := selectedV7134Omit i x hi
    have hr : ¬ Epi r := fun e => by
      obtain ⟨k,hk⟩ := SimplexCategory.epi_iff_surjective.mp e i
      exact a k hk
    refine ⟨r,hr,?_⟩
    intro y hy
    have fix : ∀ k, y.val k ≠ 0 → r k = k :=
      fun k hk => c k (fun e => hk (e.symm ▸ hy))
    exact ⟨(rim y ⟨i,hy⟩).trans (hb ⟨y,⟨i,hy⟩⟩ r hr fix),selectedV7134Fix r _ fix⟩
  refine ⟨v,⟨⟨fun h' => (hp h').elim,?_⟩,?_⟩,mat⟩
  · intro i f hf x
    by_cases ep : Epi f
    · obtain ⟨⟨s,hs⟩⟩ := isSplitEpi_of_epi f
      have back := L.map s.op hf
      have k : (K).map s.op ((K).map f.op p.val) = p.val := by
        rw [← comp_apply,← Functor.map_comp,← op_comp,hs,op_id,K.map_id]
        rfl
      change K.map s.op (K.map f.op p.val) ∈ L.obj (op ⦋n⦌) at back
      rw [k] at back
      exact (hp back).elim
    · exact (mat f ep x).symm.trans ((hd i _ (selectedV7134Boundary f ep p.val)).1.1 hf x)
  · intro T ht
    let B := fun i : Fin (n+1) => setOf (fun x : S₂ n => x.val i = 0) ∩ (v ⁻¹' (some '' T))
    have closed (i : Fin (n+1)) : IsClosed (B i) := by
      by_cases u : ∃ x : S₂ n, x.val i = 0
      · obtain ⟨x,hx⟩ := u
        obtain ⟨r,hr,f⟩ := face i x hx
        have eq : B i = setOf (fun y : S₂ n => y.val i = 0) ∩ (d n ((K).map r.op p.val) ⁻¹' (some '' T)) := by
          ext y
          exact and_congr_right fun hy => by
            simp only [Set.mem_preimage,(f y hy).1]
        rw [eq]
        exact (isClosed_eq ((continuous_apply i).comp continuous_subtype_val) continuous_const).inter
          ((hd n _ (selectedV7134Boundary r hr p.val)).2 T ht)
      · have e : B i = ∅ := Set.eq_empty_iff_forall_notMem.mpr fun x hx => u ⟨x,hx.1⟩
        rw [e]
        exact isClosed_empty
    have decomp : v ⁻¹' (some '' T) = ⋃ i, B i := by
      ext x
      constructor
      · intro hx
        by_cases e : x ∈ R₂ n
        · obtain ⟨i,hi⟩ := e
          exact Set.mem_iUnion.mpr ⟨i,hi,hx⟩
        · obtain ⟨y,_,hy⟩ := hx
          rw [show v x = none from dif_neg e] at hy
          contradiction
      · intro hx
        obtain ⟨i,hi⟩ := Set.mem_iUnion.mp hx
        exact hi.2
    rw [decomp]
    exact isClosed_iUnion_of_finite closed

theorem selectedV7143Extend (L : K.Subcomplex) :
    ∃ c : (SSet.toTop.obj K) → Option ((SSet.toTop.obj L.toSSet)),
      (∀ i (q : L.toSSet _⦋i⦌) (x : S₂ i), c (selectedV7143Simplex K q.val x) = some (selectedV7143Cell L q x)) ∧
      ∀ T : Set ((SSet.toTop.obj L.toSSet)), IsClosed T → IsClosed (c ⁻¹' (some '' T)) := by
  let G := fun (_ : ℕ) => SelectedV7143Good L
  let z : SelectedV7134Data K (Option ((SSet.toTop.obj L.toSSet))) := fun _ _ _ => none
  have pull : ∀ l {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : (K) _⦋j⦌) v,
      G l j q v → G l i ((K).map f.op q) (fun x => v (M₂ f x)) := by
    intro l i j f q v h
    refine ⟨⟨h.1.2 f,?_⟩,fun T ht => (h.2 T ht).preimage (_root_.stdSimplex.continuous_map f)⟩
    intro k g
    rw [← comp_apply,← Functor.map_comp,← op_comp]
    have e : (fun x : S₂ k => v (M₂ f (M₂ g x))) = fun x => v (M₂ (g ≫ f) x) := by
      funext x
      rw [_root_.stdSimplex.map_comp_apply]
      rfl
    rw [e]
    exact h.1.2 (g ≫ f)
  obtain ⟨a,h,g⟩ := selectedV7134Tower G z (fun _ _ _ _ u => u) pull (selectedV7143Attach L)
  have nat : ∀ {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) (x : S₂ i),
      a i (K.map f.op q) x = a j q (M₂ f x) := by
    intro i j f q x
    exact h (j+1) f q ((K).mem_skeleton q (by omega)) x
  obtain ⟨c,eq⟩ := selectedV7143Descend (K := K) a nat
  refine ⟨c,?_,?_⟩
  · intro i q x
    rw [eq]
    exact (g i q.val).1.1 q.property x
  · intro T ht
    apply isOpen_compl_iff.mp
    apply selectedV7143Open
    intro k q
    have e : (selectedV7143Simplex K q) ⁻¹' (c ⁻¹' (some '' T))ᶜ = (a k q ⁻¹' (some '' T))ᶜ := by
      ext x
      simp only [Set.mem_preimage,Set.mem_compl_iff,eq]
    rw [e]
    exact ((g k q).2 T ht).isOpen_compl

theorem selectedV7143Inverse (L : K.Subcomplex) :
    ∃ c : SSet.toTop.obj K → Option ((SSet.toTop.obj L.toSSet)),
      (∀ y : (SSet.toTop.obj L.toSSet), c ((SSet.toTop.map L.ι) y) = some y) ∧
      ∀ T : Set ((SSet.toTop.obj L.toSSet)), IsClosed T → IsClosed (c ⁻¹' (some '' T)) := by
  obtain ⟨c,e,h⟩ := selectedV7143Extend L
  refine ⟨c,?_,h⟩
  intro y
  obtain ⟨i,q,u,rfl⟩ := selectedV7143Present (K := L.toSSet) y
  change c ((SSet.toTop.map L.ι) (selectedV7143Cell L q u)) = _
  rw [selectedV7143Map]
  exact e i q u

theorem selectedV7143Injective (L : K.Subcomplex) :
    Function.Injective (fun x : (SSet.toTop.obj L.toSSet) => (SSet.toTop.map L.ι) x) := by
  obtain ⟨c,e,_⟩ := selectedV7143Inverse L
  intro x y h
  exact Option.some.inj ((e x).symm.trans ((congrArg c h).trans (e y)))

theorem selectedV7143Lift (L : K.Subcomplex) {Y : Type} [TopologicalSpace Y]
    (F : C(Y,SSet.toTop.obj K)) (h : ∀ x, ∃ y : (SSet.toTop.obj L.toSSet), (SSet.toTop.map L.ι) y = F x) :
    ∃! G : C(Y,(SSet.toTop.obj L.toSSet)), ∀ x, (SSet.toTop.map L.ι) (G x) = F x := by
  obtain ⟨c,e,closed⟩ := selectedV7143Inverse L
  choose g p using h
  have cg : Continuous g := by
    rw [continuous_iff_isClosed]
    intro T ht
    have eq : g ⁻¹' T = F ⁻¹' (c ⁻¹' (some '' T)) := by
      ext x
      change g x ∈ T ↔ c (F x) ∈ some '' T
      rw [← p x,e]
      simp
    rw [eq]
    exact (closed T ht).preimage F.continuous
  refine ⟨⟨g,cg⟩,p,?_⟩
  intro G a
  exact ContinuousMap.ext fun x => selectedV7143Injective L ((a x).trans (p x).symm)

def selectedV7143Read (K : SSet.{0}) (c : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1)) : (SSet.toTop.obj K) := selectedV7143Simplex K c.1.2 c.2

def SelectedV7143Coding (K : SSet.{0}) (k : ℕ) (q : K _⦋k⦌) (v : S₂ k → (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1)) : Prop :=
  (∀ x, selectedV7143Read K (v x) = selectedV7143Simplex K q x ∧ (v x).2 ∉ R₂ (v x).1.1) ∧
  ∀ T : Set (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1), Set.InjOn (fun c : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) => c.1) T → IsClosed (v ⁻¹' T)

theorem selectedV7143CodeStep (n : ℕ) (d : SelectedV7134Data K (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1))
    (h : SelectedV7134Coherent n d)
    (hd : ∀ i q, SelectedV7134Old K n q → SelectedV7143Coding K i q (d i q))
    (p : (K).nonDegenerate n) :
    ∃ v, SelectedV7143Coding K n p.val v ∧ SelectedV7134Matches n d p v := by
  classical
  obtain ⟨b,hb⟩ := selectedV7134RimValue d h p.val
  let j : (Σ i : ℕ, K _⦋i⦌) := ⟨n,p.val⟩
  let raw : S₂ n → (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) := fun x => ⟨j,x⟩
  let v : S₂ n → (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) := fun x => if hx : x ∈ R₂ n then b ⟨x,hx⟩ else raw x
  have rim (x : S₂ n) (hx : x ∈ R₂ n) : v x = b ⟨x,hx⟩ := dif_pos hx
  have face (i : Fin (n+1)) (x : S₂ n) (hi : x.val i = 0) :
      ∃ r : ⦋n⦌ ⟶ ⦋n⦌, ¬ Epi r ∧ ∀ y : S₂ n, y.val i = 0 →
        v y = d n ((K).map r.op p.val) y ∧ M₂ r y = y := by
    obtain ⟨r,a,c⟩ := selectedV7134Omit i x hi
    have hr : ¬ Epi r := fun e => by
      obtain ⟨k,hk⟩ := SimplexCategory.epi_iff_surjective.mp e i
      exact a k hk
    refine ⟨r,hr,?_⟩
    intro y hy
    have fix : ∀ k, y.val k ≠ 0 → r k = k :=
      fun k hk => c k (fun e => hk (e.symm ▸ hy))
    exact ⟨(rim y ⟨i,hy⟩).trans (hb ⟨y,⟨i,hy⟩⟩ r hr fix),selectedV7134Fix r _ fix⟩
  refine ⟨v,⟨?_,?_⟩,?_⟩
  · intro x
    by_cases hx : x ∈ R₂ n
    · obtain ⟨i,hi⟩ := hx
      obtain ⟨r,hr,f⟩ := face i x hi
      obtain ⟨a,e⟩ := (hd n _ (selectedV7134Boundary r hr p.val)).1 x
      rw [(f x hi).1]
      exact ⟨a.trans ((selectedV7143Unit K r p.val x).trans
        (congrArg (selectedV7143Simplex K p.val) (f x hi).2)),e⟩
    · rw [show v x = raw x from dif_neg hx]
      exact ⟨rfl,hx⟩
  · intro T inj
    let Z : Set (S₂ n) := {x | x ∉ R₂ n ∧ raw x ∈ T}
    have small : Z.Subsingleton := by
      intro x hx y hy
      have eq : raw x = raw y := inj hx.2 hy.2 rfl
      exact eq_of_heq (Sigma.mk.inj eq).2
    let B := fun i : Fin (n+1) => setOf (fun x : S₂ n => x.val i = 0) ∩ (v ⁻¹' T)
    have closed (i : Fin (n+1)) : IsClosed (B i) := by
      by_cases u : ∃ x : S₂ n, x.val i = 0
      · obtain ⟨x,hx⟩ := u
        obtain ⟨r,hr,f⟩ := face i x hx
        have eq : B i = setOf (fun y : S₂ n => y.val i = 0) ∩ (d n ((K).map r.op p.val) ⁻¹' T) := by
          ext y
          exact and_congr_right fun hy => by
            simp only [Set.mem_preimage,(f y hy).1]
        rw [eq]
        exact (isClosed_eq ((continuous_apply i).comp continuous_subtype_val) continuous_const).inter
          ((hd n _ (selectedV7134Boundary r hr p.val)).2 T inj)
      · have e : B i = ∅ := Set.eq_empty_iff_forall_notMem.mpr fun x hx => u ⟨x,hx.1⟩
        rw [e]
        exact isClosed_empty
    have decomp : v ⁻¹' T = Z ∪ ⋃ i, B i := by
      ext x
      constructor
      · intro hx
        by_cases e : x ∈ R₂ n
        · obtain ⟨i,hi⟩ := e
          exact .inr (Set.mem_iUnion.mpr ⟨i,hi,hx⟩)
        · change v x ∈ T at hx
          rw [show v x = raw x from dif_neg e] at hx
          exact .inl ⟨e,hx⟩
      · rintro (hx|hx)
        · change v x ∈ T
          rw [show v x = raw x from dif_neg hx.1]
          exact hx.2
        · obtain ⟨i,hi⟩ := Set.mem_iUnion.mp hx
          exact hi.2
    rw [decomp]
    exact small.finite.isClosed.union (isClosed_iUnion_of_finite closed)
  · intro i f hf x
    exact (selectedV7134RimMap d h p.val b hb f hf x).trans
      (rim _ (selectedV7134Miss f hf x)).symm

theorem selectedV7143Code (K : SSet.{0}) :
    ∃ c : (SSet.toTop.obj K) → (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1), (∀ x, selectedV7143Read K (c x) = x ∧ (c x).2 ∉ R₂ (c x).1.1) ∧
      ∀ T : Set (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1), Set.InjOn (fun a : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) => a.1) T → IsClosed (c ⁻¹' T) := by
  let G := fun (_ : ℕ) (i : ℕ) (q : (K) _⦋i⦌) (v : S₂ i → (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1)) => SelectedV7143Coding K i q v
  let z : SelectedV7134Data K (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) := fun i q x => ⟨⟨i,q⟩,x⟩
  have pull : ∀ l {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : (K) _⦋j⦌) v,
      G l j q v → G l i ((K).map f.op q) (fun x => v (M₂ f x)) := by
    intro l i j f q v h
    refine ⟨fun x => ⟨((h.1 _).1.trans (selectedV7143Unit K f q x).symm),
      (h.1 _).2⟩,fun T a => (h.2 T a).preimage (_root_.stdSimplex.continuous_map f)⟩
  obtain ⟨a,h,g⟩ := selectedV7134Tower G z (fun _ _ _ _ u => u) pull (selectedV7143CodeStep (K := K))
  have nat : ∀ {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) (x : S₂ i),
      a i (K.map f.op q) x = a j q (M₂ f x) := by
    intro i j f q x
    exact h (j+1) f q ((K).mem_skeleton q (by omega)) x
  obtain ⟨c,eq⟩ := selectedV7143Descend (K := K) a nat
  refine ⟨c,?_,?_⟩
  · intro x
    obtain ⟨i,q,u,rfl⟩ := selectedV7143Present x
    rw [eq]
    exact (g i q).1 u
  · intro T inj
    apply isOpen_compl_iff.mp
    apply selectedV7143Open
    intro k q
    have e : (selectedV7143Simplex K q) ⁻¹' (c ⁻¹' T)ᶜ = (a k q ⁻¹' T)ᶜ := by
      ext x
      simp only [Set.mem_preimage,Set.mem_compl_iff,eq]
    rw [e]
    exact ((g k q).2 T inj).isOpen_compl

theorem selectedV7143Compact (S : Set (SSet.toTop.obj K)) (hK : IsCompact S) :
    ∃ L : (K).Subcomplex, SSet.Finite L ∧ ∀ x ∈ S, ∃ (n : ℕ) (q : K _⦋n⦌) (u : S₂ n),
      q ∈ L.obj (op ⦋n⦌) ∧ u ∉ R₂ n ∧ selectedV7143Simplex K q u = x := by
  classical
  obtain ⟨c,read,closed⟩ := selectedV7143Code K
  let label : (SSet.toTop.obj K) → (Σ i : ℕ, K _⦋i⦌) := fun x => (c x).1
  let H := label '' S
  have witness (i : ↥H) : ∃ x ∈ S, label x = i.val := i.property
  choose f hf e using witness
  let W := fun j : (Σ i : ℕ, K _⦋i⦌) => (c ⁻¹' setOf (fun z : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) => z ∈ Set.range (fun i : ↥H => c (f i)) ∧ z.1 ≠ j))ᶜ
  have o (j : (Σ i : ℕ, K _⦋i⦌)) : IsOpen (W j) := by
    refine (closed (setOf (fun z : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) => z ∈ Set.range (fun i : ↥H => c (f i)) ∧ z.1 ≠ j)) ?_).isOpen_compl
    intro x hx y hy h
    change x ∈ Set.range (fun i : ↥H => c (f i)) ∧ x.1 ≠ j at hx
    change y ∈ Set.range (fun i : ↥H => c (f i)) ∧ y.1 ≠ j at hy
    change x.1 = y.1 at h
    obtain ⟨a,rfl⟩ := hx.1
    obtain ⟨b,rfl⟩ := hy.1
    have eq : a = b := Subtype.ext ((e a).symm.trans (h.trans (e b)))
    rw [eq]
  obtain ⟨s,hs⟩ := hK.elim_finite_subcover W o (fun x _ =>
    Set.mem_iUnion.mpr ⟨label x,fun h => h.2 rfl⟩)
  have cover (x : (SSet.toTop.obj K)) (hx : x ∈ S) : label x ∈ s := by
    let i : ↥H := ⟨label x,⟨x,hx,rfl⟩⟩
    obtain ⟨j,hj⟩ := Set.mem_iUnion.mp (hs (hf i))
    obtain ⟨m,a⟩ := Set.mem_iUnion.mp hj
    have l : label (f i) = j := by
      by_contra ne
      exact a ⟨⟨i,rfl⟩,ne⟩
    have u : label x = j := (e i).symm.trans l
    rwa [u]
  let B : ↥s → (K).Subcomplex := fun i =>
    SSet.Subcomplex.ofSimplex (X := K) (n := i.val.1) i.val.2
  refine ⟨⨆ i, B i,(SSet.finite_iSup_iff B).mpr ?_,?_⟩
  · intro i
    unfold B
    infer_instance
  · intro x hx
    let i : ↥s := ⟨label x,cover x hx⟩
    refine ⟨(c x).1.1,(c x).1.2,(c x).2,?_,(read x).2,(read x).1⟩
    exact (SSet.Subcomplex.ofSimplex_le_iff (X := K) (n := i.val.1) i.val.2 _).mp
      (le_iSup B i)

theorem selectedV7143Factor (K : SSet.{0}) {Y : Type} [TopologicalSpace Y] [CompactSpace Y]
    (F : C(Y,SSet.toTop.obj K)) :
    ∃ L : K.Subcomplex, SSet.Finite L ∧ ∃! G : C(Y,(SSet.toTop.obj L.toSSet)), ∀ x, (SSet.toTop.map L.ι) (G x) = F x := by
  obtain ⟨L,fin,h⟩ := selectedV7143Compact (K := K) (Set.range F) (isCompact_range F.continuous)
  refine ⟨L,fin,selectedV7143Lift L F ?_⟩
  intro x
  obtain ⟨n,q,u,hq,_,e⟩ := h _ ⟨x,rfl⟩
  exact ⟨selectedV7143Cell L (n := n) ⟨q,hq⟩ u,(selectedV7143Map L _ u).trans e⟩

theorem selectedV7143Relative (K : SSet.{0}) {Y : Type} [TopologicalSpace Y] [CompactSpace Y]
    (F : C(I × Y,SSet.toTop.obj K)) (B : Set Y)
    (h : ∀ t y, y ∈ B → F (t,y) = F (0,y)) :
    ∃ L : K.Subcomplex, SSet.Finite L ∧ ∃ G : C(I × Y,(SSet.toTop.obj L.toSSet)),
      (∀ x, (SSet.toTop.map L.ι) (G x) = F x) ∧ ∀ t y, y ∈ B → G (t,y) = G (0,y) := by
  obtain ⟨L,fin,G,e,_⟩ := selectedV7143Factor K F
  exact ⟨L,fin,G,e,fun t y hy => selectedV7143Injective L
    ((e (t,y)).trans ((h t y hy).trans (e (0,y)).symm))⟩

end General

def selectedV7143Half : C(S₂ 2,T₈) := by
  have bounds (x : S₂ 2) : x.val 1 + x.val 2 ∈ I ∧ x.val 2 ∈ I := by
    have h := x.property.2
    rw [Fin.sum_univ_three] at h
    have a := x.property.1 0
    have b := x.property.1 1
    have c := x.property.1 2
    exact ⟨⟨add_nonneg b c,by linarith⟩,⟨c,by linarith⟩⟩
  exact ⟨fun x => (⟨x.val 1 + x.val 2,(bounds x).1⟩,⟨x.val 2,(bounds x).2⟩),
    (Continuous.subtype_mk (((continuous_apply 1).comp continuous_subtype_val).add
      ((continuous_apply 2).comp continuous_subtype_val)) _).prodMk
      (Continuous.subtype_mk ((continuous_apply 2).comp continuous_subtype_val) _)⟩

theorem selectedV7143Bary (s t : I) (h : t ≤ s) :
    ∃ x : S₂ 2, selectedV7143Half x = (s,t) := by
  let x : S₂ 2 := ⟨![1-s.val,s.val-t.val,t.val],by
    constructor
    · intro i
      fin_cases i
      · exact sub_nonneg.mpr s.property.2
      · exact sub_nonneg.mpr (show t.val ≤ s.val from h)
      · exact t.property.1
    · rw [Fin.sum_univ_three]
      change 1-s.val + (s.val-t.val) + t.val = 1
      ring⟩
  refine ⟨x,Prod.ext (Subtype.ext ?_) (Subtype.ext rfl)⟩
  change s.val-t.val+t.val = s.val
  exact sub_add_cancel _ _

def selectedV7143Interval (a b : I) : C(I,I) := by
  let f := fun t : I => (1-t.val)*a.val + t.val*b.val
  have h (t : I) : f t ∈ I := by
    have p := sub_nonneg.mpr t.property.2
    refine ⟨add_nonneg (mul_nonneg p a.property.1) (mul_nonneg t.property.1 b.property.1),?_⟩
    unfold f
    nlinarith [mul_le_mul_of_nonneg_left a.property.2 p,
      mul_le_mul_of_nonneg_left b.property.2 t.property.1]
  exact ⟨fun t => ⟨f t,h t⟩,Continuous.subtype_mk (by unfold f; fun_prop) _⟩

theorem selectedV7143Ends (a b : I) :
    selectedV7143Interval a b 0 = a ∧ selectedV7143Interval a b 1 = b := by
  constructor
  · apply Subtype.ext
    change (1-(0 : ℝ))*a.val + 0*b.val = a.val
    ring
  · apply Subtype.ext
    change (1-(1 : ℝ))*a.val + 1*b.val = b.val
    ring

theorem selectedV7143Span (a b : I) (h : a ≤ b) (x : I) :
    x ∈ Set.Icc a b ↔ ∃ t : I, selectedV7143Interval a b t = x := by
  constructor
  · rintro ⟨u,v⟩
    by_cases eq : a = b
    · exact ⟨0,(selectedV7143Ends a b).1.trans (le_antisymm u (v.trans (le_of_eq eq.symm)))⟩
    have p : 0 < b.val - a.val := sub_pos.mpr (show a < b from lt_of_le_of_ne h eq)
    let t : I := ⟨(x.val-a.val)/(b.val-a.val),div_nonneg (sub_nonneg.mpr u) p.le,
      (div_le_one p).mpr (sub_le_sub (show x.val ≤ b.val from v) (le_refl a.val))⟩
    refine ⟨t,Subtype.ext ?_⟩
    change (1-(x.val-a.val)/(b.val-a.val))*a.val +
      (x.val-a.val)/(b.val-a.val)*b.val = x.val
    field_simp [ne_of_gt p]
    ring
  · rintro ⟨t,rfl⟩
    have ab : 0 ≤ b.val-a.val := sub_nonneg.mpr h
    change a.val ≤ (1-t.val)*a.val + t.val*b.val ∧ (1-t.val)*a.val + t.val*b.val ≤ b.val
    constructor
    · nlinarith [mul_nonneg t.property.1 ab]
    · nlinarith [mul_nonneg (sub_nonneg.mpr t.property.2) ab]

def selectedV7143Rect (a b c d : I) : C(T₈,T₈) :=
  ⟨fun x => (selectedV7143Interval a b x.1,selectedV7143Interval c d x.2),
    ((selectedV7143Interval a b).continuous.comp continuous_fst).prodMk
      ((selectedV7143Interval c d).continuous.comp continuous_snd)⟩

def selectedV7143Tri (a b c d : I) (side : Bool) : C(S₂ 2,T₈) :=
  (selectedV7143Rect a b c d).comp
    (if side then (⟨Prod.swap,continuous_swap⟩ : C(T₈,T₈)).comp selectedV7143Half
      else selectedV7143Half)

theorem selectedV7143Cover (a b c d : I) (h : a ≤ b) (k : c ≤ d) (x : T₈) :
    x.1 ∈ Set.Icc a b ∧ x.2 ∈ Set.Icc c d ↔
      ∃ (side : Bool) (u : S₂ 2), selectedV7143Tri a b c d side u = x := by
  rcases x with ⟨s,t⟩
  constructor
  · rintro ⟨p,q⟩
    obtain ⟨i,hi⟩ := (selectedV7143Span a b h s).mp p
    obtain ⟨j,hj⟩ := (selectedV7143Span c d k t).mp q
    rcases le_total i j with e|e
    · obtain ⟨u,hu⟩ := selectedV7143Bary j i e
      refine ⟨true,u,?_⟩
      change selectedV7143Rect a b c d (selectedV7143Half u).swap = (s,t)
      rw [hu]
      exact Prod.ext hi hj
    · obtain ⟨u,hu⟩ := selectedV7143Bary i j e
      refine ⟨false,u,?_⟩
      change selectedV7143Rect a b c d (selectedV7143Half u) = (s,t)
      rw [hu]
      exact Prod.ext hi hj
  · rintro ⟨side,u,e⟩
    rw [← e]
    let y := if side then (selectedV7143Half u).swap else selectedV7143Half u
    have eq : selectedV7143Tri a b c d side u = selectedV7143Rect a b c d y := by
      cases side <;> rfl
    rw [eq]
    exact ⟨(selectedV7143Span a b h _).mpr ⟨y.1,rfl⟩,
      (selectedV7143Span c d k _).mpr ⟨y.2,rfl⟩⟩

theorem selectedV7143Diagonal (a b c d : I) (t : I) :
    ∃ u : S₂ 2, selectedV7143Tri a b c d false u = selectedV7143Rect a b c d (t,t) ∧
      selectedV7143Tri a b c d true u = selectedV7143Rect a b c d (t,t) := by
  obtain ⟨u,h⟩ := selectedV7143Bary t t le_rfl
  exact ⟨u,congrArg (selectedV7143Rect a b c d) h,
    congrArg (fun x : T₈ => selectedV7143Rect a b c d x.swap) h⟩

theorem selectedV7143Grid {ι : Type} (F : C(T₈,X₀)) (V : ι → Set X₀)
    (o : ∀ i, IsOpen (V i)) (h : ∀ x, ∃ i, F x ∈ V i) :
    ∃ t : ℕ → I, t 0 = 0 ∧ Monotone t ∧ (∃ n, ∀ k ≥ n, t k = 1) ∧
      ∀ k, ∃ r : ℕ → I, r 0 = 0 ∧ Monotone r ∧ (∃ n, ∀ l ≥ n, r l = 1) ∧
        ∀ l, ∃ i, ∀ side u, F (selectedV7143Tri (t k) (t (k+1)) (r l) (r (l+1)) side u) ∈ V i := by
  obtain ⟨t,z,m,d,b⟩ := selectedV7142Grid F V o h
  refine ⟨t,z,m,d,?_⟩
  intro k
  obtain ⟨r,s,a,c,f⟩ := b k
  refine ⟨r,s,a,c,?_⟩
  intro l
  obtain ⟨i,p⟩ := f l
  refine ⟨i,?_⟩
  intro side u
  let x := selectedV7143Tri (t k) (t (k+1)) (r l) (r (l+1)) side u
  have q := (selectedV7143Cover _ _ _ _ (m (Nat.le_succ k)) (a (Nat.le_succ l)) x).mpr
    ⟨side,u,rfl⟩
  exact p x.1 q.1 x.2 q.2

theorem selectedV7143Singular (K : SSet.{0}) (F : C(T₈,SSet.toTop.obj K)) :
    ∃ (L : K.Subcomplex) (_ : SSet.Finite L) (G : C(T₈,SSet.toTop.obj L.toSSet))
      (triData : C(S₂ 2,T₈) → (TopCat.toSSet.obj (SSet.toTop.obj L.toSSet)) _⦋2⦌),
      (∀ x, SSet.toTop.map L.ι (G x) = F x) ∧
      (∀ a u, TopCat.toSSetObjEquiv (SSet.toTop.obj L.toSSet) (op ⦋2⦌) (triData a) u = G (a u)) ∧
      ∀ (a b : C(S₂ 2,T₈)) (u v : S₂ 2), a u = b v →
        TopCat.toSSetObjEquiv (SSet.toTop.obj L.toSSet) (op ⦋2⦌) (triData a) u = TopCat.toSSetObjEquiv (SSet.toTop.obj L.toSSet) (op ⦋2⦌) (triData b) v := by
  obtain ⟨L,fin,G,p,_⟩ := selectedV7143Factor K F
  let E := TopCat.toSSetObjEquiv (SSet.toTop.obj L.toSSet) (op ⦋2⦌)
  let triData := fun a : C(S₂ 2,T₈) => E.symm (G.comp a)
  have e (a : C(S₂ 2,T₈)) (u : S₂ 2) : E (triData a) u = G (a u) := by
    unfold triData
    rw [Equiv.apply_symm_apply]
    rfl
  exact ⟨L,fin,G,triData,p,e,fun a b u v h => (e a u).trans ((congrArg G h).trans (e b v).symm)⟩

local notation "x₂" => (selectedV7124Base 0 : (N₂) _⦋0⦌)
local notation "P₂" => SSet.PtSimplex N₂ 2 x₂
local notation "Sph₃" => selectedV7124Sphere
local notation "dbl₃" => (fun f : P₂ => selectedV7128Double (selectedV7124Unit f))

theorem selectedV7143Product (f g : P₂) :
    ∃! k : P₂, Nonempty (SSet.PtSimplex.MulStruct f g k 1) := by
  obtain ⟨i,rfl⟩ := selectedV7124Bijection.surjective f
  obtain ⟨j,rfl⟩ := selectedV7124Bijection.surjective g
  refine ⟨Sph₃ (i+j),(selectedV7124MulTwo i j _).mpr rfl,?_⟩
  intro k h
  obtain ⟨n,rfl⟩ := selectedV7124Bijection.surjective k
  exact congrArg Sph₃ ((selectedV7124MulTwo i j n).mp h).symm

theorem selectedV7143Paste (f g k : P₂) (h : Nonempty (SSet.PtSimplex.MulStruct f g k 1)) :
    ((dbl₃ f).trans (dbl₃ g)).Homotopic (dbl₃ k) := by
  obtain ⟨i,rfl⟩ := selectedV7124Bijection.surjective f
  obtain ⟨j,rfl⟩ := selectedV7124Bijection.surjective g
  obtain ⟨n,rfl⟩ := selectedV7124Bijection.surjective k
  rw [← (selectedV7124MulTwo i j n).mp h]
  exact selectedV7130Glue i j

def selectedV7143Fold : List P₂ → Γ₈
  | List.nil => w₀ 0
  | List.cons f l => (dbl₃ f).trans (selectedV7143Fold l)

theorem selectedV7143Finite (l : List P₂) :
    ∃ k : P₂, (selectedV7143Fold l).Homotopic (dbl₃ k) := by
  induction l with
  | nil => exact ⟨Sph₃ 0,Path.Homotopic.refl (w₀ 0)⟩
  | cons f l ih =>
    obtain ⟨g,e⟩ := ih
    obtain ⟨k,h,_⟩ := selectedV7143Product f g
    exact ⟨k,((Path.Homotopic.refl (dbl₃ f)).hcomp e).trans (selectedV7143Paste f g k h)⟩

theorem selectedV7143Reduce (γ : Γ₈) (l : List P₂) (h : γ.Homotopic (selectedV7143Fold l)) :
    ∃! n : ℤ, γ.Homotopic (w₀ n) := by
  obtain ⟨k,e⟩ := selectedV7143Finite l
  exact selectedV7142Reduce γ k (h.trans e)

theorem selectedV7143Zero (γ : Γ₈) (closed : SelectedV7139Closed γ)
    (l : List P₂) (h : γ.Homotopic (selectedV7143Fold l)) :
    γ.Homotopic (Path.refl z₀) := by
  obtain ⟨n,r,_⟩ := selectedV7143Reduce γ l h
  have d := (selectedV7139Kernel (a₀ n) γ
    ((selectedV7130Read n).trans ((selectedV7130Eq _ _).mpr r.symm))).mpr closed
  rw [selectedV7138Retract] at d
  subst n
  apply r.trans
  rw [← selectedV7130Eq,← selectedV7130Read,map_zero,toMul_zero,map_one]
  exact (inv_one : (1 : FundamentalGroup L₀ z₀)⁻¹ = 1).symm

def SelectedV7143Approx : Prop :=
  ∀ (γ : Γ₈), SelectedV7139Closed γ →
    ∀ (L : (N₂).Subcomplex), SSet.Finite L → ∀ G : C(T₈,SSet.toTop.obj L.toSSet),
      (∀ x, SSet.toTop.map L.ι (G x) = e₈ γ x) →
      ∃ l : List P₂, γ.Homotopic (selectedV7143Fold l)

theorem selectedV7143Compare : SelectedV7143Approx ↔ Function.Bijective a₀ := by
  rw [selectedV7139Projection]
  constructor
  · intro h γ c
    obtain ⟨L,fin,G,e,_⟩ := selectedV7143Factor N₂ (e₈ γ)
    obtain ⟨l,p⟩ := h γ c L fin G e
    exact selectedV7143Zero γ c l p
  · intro h γ c _ _ _ _
    refine ⟨List.nil,(h γ c).trans ?_⟩
    change (Path.refl z₀).Homotopic (w₀ 0)
    rw [← selectedV7130Eq,← selectedV7130Read,map_zero,toMul_zero,map_one]
    exact inv_one

theorem selectedV7143Kernel : SelectedV7143Approx ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7143Compare.trans (selectedV7139Comparison.trans selectedV7139Trivial)

def selectedV7143Equiv (h : SelectedV7143Approx) : ℤ ≃+ G₀ :=
  selectedV7139Equiv (selectedV7139Comparison.mp (selectedV7143Compare.mp h))

section Frame
variable {A B X Y : SSet.{0}}
local notation "Row₃" => selectedV7125Row
local notation "res₃" => selectedV7125Restrict

theorem selectedV7143Split (i : A ⟶ B) (r : B ⟶ A) (e : i ≫ r = 𝟙 A) :
    res₃ r ≫ res₃ i = 𝟙 (Row₃ A) := by
  apply NatTrans.ext
  funext j
  apply ConcreteCategory.hom_ext
  intro x
  change prod.map (𝟙 (SSet.stdSimplex.{0}.obj j.unop)) i ≫
    prod.map (𝟙 _) r ≫ x = x
  rw [← Category.assoc,prod.map_map,Category.id_comp,e,prod.map_id_id,Category.id_comp]

theorem selectedV7143Nonconstant (i : A ⟶ B) (r : B ⟶ A) (e : i ≫ r = 𝟙 A)
    (j : X ⟶ Y) (f : X ⟶ Row₃ B) (g : Y ⟶ Row₃ A)
    (sq : CommSq f j (res₃ i) g) (h : f ≫ res₃ i ≫ res₃ r = f) :
    sq.HasLift := by
  refine CommSq.HasLift.mk' { l := g ≫ res₃ r, fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,← sq.w,Category.assoc,h]
  · rw [Category.assoc,selectedV7143Split i r e,Category.comp_id]

theorem selectedV7143Frame (i : A ⟶ B) (r : B ⟶ A) (e : i ≫ r = 𝟙 A)
    (j : X ⟶ Y) (f : X ⟶ Row₃ A) (g : Y ⟶ Row₃ A) (h : j ≫ g = f) :
    ∃! u : Y ⟶ Row₃ B, j ≫ u = f ≫ res₃ r ∧ u ≫ res₃ i = g ∧
      u ≫ res₃ i ≫ res₃ r = u := by
  refine ⟨g ≫ res₃ r,?_,?_⟩
  · exact ⟨by rw [← Category.assoc,h],by rw [Category.assoc,selectedV7143Split i r e,Category.comp_id],
      by rw [Category.assoc,← Category.assoc (res₃ r),selectedV7143Split i r e,Category.id_comp]⟩
  · intro u a
    exact a.2.2.symm.trans (by rw [← Category.assoc,a.2.1])

end Frame

#print axioms selectedV7143Simplex
#print axioms selectedV7143Unit
#print axioms selectedV7143Present
#print axioms selectedV7143Open
#print axioms selectedV7143Descend
#print axioms selectedV7143Cell
#print axioms selectedV7143Map
#print axioms selectedV7143Natural
#print axioms SelectedV7143On
#print axioms SelectedV7143Good
#print axioms selectedV7143Attach
#print axioms selectedV7143Extend
#print axioms selectedV7143Inverse
#print axioms selectedV7143Injective
#print axioms selectedV7143Lift
#print axioms selectedV7143Read
#print axioms SelectedV7143Coding
#print axioms selectedV7143CodeStep
#print axioms selectedV7143Code
#print axioms selectedV7143Compact
#print axioms selectedV7143Factor
#print axioms selectedV7143Relative
#print axioms selectedV7143Half
#print axioms selectedV7143Bary
#print axioms selectedV7143Interval
#print axioms selectedV7143Ends
#print axioms selectedV7143Span
#print axioms selectedV7143Rect
#print axioms selectedV7143Tri
#print axioms selectedV7143Cover
#print axioms selectedV7143Diagonal
#print axioms selectedV7143Grid
#print axioms selectedV7143Singular
#print axioms selectedV7143Product
#print axioms selectedV7143Paste
#print axioms selectedV7143Fold
#print axioms selectedV7143Finite
#print axioms selectedV7143Reduce
#print axioms selectedV7143Zero
#print axioms SelectedV7143Approx
#print axioms selectedV7143Compare
#print axioms selectedV7143Kernel
#print axioms selectedV7143Equiv
#print axioms selectedV7143Split
#print axioms selectedV7143Nonconstant
#print axioms selectedV7143Frame
end
end KUOS.Architecture.QiC60KanV7143
