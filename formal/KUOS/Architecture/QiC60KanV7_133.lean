import KUOS.Architecture.QiC60KanV7_132

/-! Continuous simplex paths, parity transport and agreement across presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7133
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


local notation "N₃" => selectedV7120Nerve
local notation "X₃" => SSet.toTop.obj N₃
local notation "o₃" => selectedV7128Base
local notation "g₃" => selectedV7129Loop
local notation "S₃" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₃" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "V₃" => _root_.stdSimplex.vertex
local notation "M₃" => _root_.stdSimplex.map
local notation "P₃" => selectedV7120Pull
local notation "U₃" => (sSetTopAdj.unit.app N₃)
local notation "J₃" => stdSimplexHomeomorphUnitInterval

def selectedV7133Cell {n : ℕ} (q : D₃ n) : C(S₃ n,X₃) :=
  TopCat.toSSetObjEquiv X₃ (op ⦋n⦌) (U₃.app _ q)

local notation "A₃" => selectedV7133Cell
variable {m n : ℕ}

theorem selectedV7133Natural (f : Fin (m+1) →o Fin (n+1)) (q : D₃ n) (x : S₃ m) :
    A₃ (P₃ f q) x = A₃ q (M₃ f x) :=
  congrArg (fun a => TopCat.toSSetObjEquiv X₃ (op ⦋m⦌) a x)
    (ConcreteCategory.congr_hom (U₃.naturality (SimplexCategory.mkHom f).op) q)

theorem selectedV7133Point (q : D₃ 0) : q = selectedV7124Base 0 := by
  apply Subtype.ext
  apply Prod.ext
  · funext x y
    exact q.property.1 x y (by omega)
  · funext x y z
    exact q.property.2.1 x y z (by left; omega)

theorem selectedV7133Vertex (q : D₃ n) (i : Fin (n+1)) : A₃ q (V₃ i) = o₃ := by
  let f : Fin 1 →o Fin (n+1) := ⟨fun _ => i,fun _ _ _ => le_rfl⟩
  have e := selectedV7133Natural f q (V₃ 0)
  rw [_root_.stdSimplex.map_vertex,selectedV7133Point] at e
  have d : (V₃ (0 : Fin 1) : S₃ 0) = default := Subsingleton.elim _ _
  rw [d] at e
  exact e.symm

def selectedV7133Line (x y : S₃ n) : Path x y where
  toFun t := ⟨(1 - t.val) • x.val + t.val • y.val,
    (convex_stdSimplex ℝ (Fin (n+1))) x.property y.property
      (sub_nonneg.mpr t.property.2) t.property.1 (sub_add_cancel _ _)⟩
  continuous_toFun := by apply Continuous.subtype_mk; fun_prop
  source' := by apply Subtype.ext; simp
  target' := by apply Subtype.ext; simp

local notation "L₃" => selectedV7133Line

def selectedV7133Ray (q : D₃ n) (i : Fin (n+1)) (x : S₃ n) : Path o₃ (A₃ q x) :=
  ((L₃ (V₃ i) x).map (A₃ q).continuous).cast (selectedV7133Vertex q i).symm rfl

local notation "R₃" => selectedV7133Ray

theorem selectedV7133Continuous (q : D₃ n) (i : Fin (n+1)) :
    Continuous (fun p : S₃ n × I => R₃ q i p.1 p.2) := by
  refine (A₃ q).continuous.comp (show Continuous (fun p : S₃ n × I =>
    L₃ (V₃ i) p.1 p.2) from ?_)
  unfold selectedV7133Line
  apply Continuous.subtype_mk
  change Continuous (fun p : S₃ n × I =>
    (1 - p.2.val) • (V₃ i : S₃ n).val + p.2.val • p.1.val)
  fun_prop

theorem selectedV7133Map (f : Fin (m+1) →o Fin (n+1)) (q : D₃ n)
    (i : Fin (m+1)) (x : S₃ m) :
    ((R₃ (P₃ f q) i x).cast rfl (selectedV7133Natural f q x).symm).Homotopic
      (R₃ q (f i) (M₃ f x)) := by
  let p : Path (V₃ (f i) : S₃ n) (M₃ f x) :=
    (((L₃ (V₃ i) x).map (_root_.stdSimplex.continuous_map f))).cast
      (_root_.stdSimplex.map_vertex f i).symm rfl
  have h := (selectedV7132Simplex (A₃ q) p (L₃ _ _)).pathCast
    (selectedV7133Vertex q (f i)).symm rfl
  have e : (p.map (A₃ q).continuous).cast (selectedV7133Vertex q (f i)).symm rfl =
      (R₃ (P₃ f q) i x).cast rfl (selectedV7133Natural f q x).symm :=
    Path.ext (funext fun t => (selectedV7133Natural f q (L₃ (V₃ i) x t)).symm)
  rw [e] at h
  exact h

def selectedV7133Pair (i : Fin (n+1)) : Fin 2 →o Fin (n+1) where
  toFun j := if j = 0 then 0 else i
  monotone' := by
    intro a b h
    split
    · exact Fin.zero_le _
    · split
      · omega
      · exact le_rfl

local notation "F₃" => selectedV7133Pair

def selectedV7133Edge (q : D₃ n) (i : Fin (n+1)) :
    SSet.PtSimplex N₃ 1 (show N₃ _⦋0⦌ from selectedV7124Base 0) :=
  selectedV7124Pointed (P₃ (F₃ i) q) (selectedV7124Loop _).1

local notation "E₃" => selectedV7133Edge
local notation "B₃" => selectedV7129Color

theorem selectedV7133Read (q : D₃ n) (i : Fin (n+1)) :
    selectedV7124Read (E₃ q i).map = P₃ (F₃ i) q :=
  (SSet.yonedaEquiv (X := N₃) (n := ⦋1⦌)).apply_symm_apply _

theorem selectedV7133Side (q : D₃ n) (i : Fin (n+1)) :
    ((R₃ q 0 (V₃ i)).cast rfl (selectedV7133Vertex q i).symm).Homotopic
      (g₃ (B₃ q i)) := by
  let p : Path (V₃ (0 : Fin (n+1)) : S₃ n) (V₃ i) := {
    toFun := fun t => M₃ (F₃ i) ((J₃).symm t)
    continuous_toFun := (_root_.stdSimplex.continuous_map (F₃ i)).comp (J₃).symm.continuous
    source' := by
      rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply,
        _root_.stdSimplex.map_vertex]
      rfl
    target' := by
      rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply,
        _root_.stdSimplex.map_vertex]
      rfl }
  have e : B₃ q i = selectedV7120Parity (selectedV7124Edge (E₃ q i)) := by
    unfold selectedV7124Edge
    rw [selectedV7133Read]
    rfl
  rw [e]
  refine selectedV7132Replace (A₃ q) (L₃ (V₃ 0) (V₃ i)) p _ (E₃ q i)
    (fun _ => rfl) ?_
  intro t
  change A₃ q (M₃ (F₃ i) ((J₃).symm t)) =
    A₃ (selectedV7124Read (E₃ q i).map) ((J₃).symm t)
  rw [selectedV7133Read,selectedV7133Natural]

theorem selectedV7133Change (q : D₃ n) (i : Fin (n+1)) (x : S₃ n) :
    (R₃ q 0 x).Homotopic ((g₃ (B₃ q i)).trans (R₃ q i x)) := by
  let p : Path (V₃ (0 : Fin (n+1)) : S₃ n) (V₃ i) := L₃ _ _
  let r := L₃ (V₃ i) x
  have h := (selectedV7132Simplex (A₃ q) (L₃ _ _) (p.trans r)).pathCast
    (selectedV7133Vertex q 0).symm rfl
  have e := Path.map_trans p r (A₃ q).continuous
  rw [e] at h
  exact h.trans ((selectedV7133Side q i).hcomp (.refl (R₃ q i x)))

theorem selectedV7133Transition (f : Fin (m+1) →o Fin (n+1)) (q : D₃ n) (x : S₃ m) :
    (R₃ q 0 (M₃ f x)).Homotopic ((g₃ (B₃ q (f 0))).trans
      ((R₃ (P₃ f q) 0 x).cast rfl (selectedV7133Natural f q x).symm)) :=
  (selectedV7133Change q (f 0) _).trans
    ((Path.Homotopic.refl _).hcomp (selectedV7133Map f q 0 x).symm)


theorem selectedV7133Xor (i j : Bool) :
    ((g₃ i).trans (g₃ j)).Homotopic (g₃ (xor i j)) := by
  rw [← selectedV7130Eq,selectedV7130Product,← selectedV7130Edge,← selectedV7130Edge,
    ← selectedV7130Edge,selectedV7128Xor,map_mul]

def SelectedV7133Related {x : X₃} (p q : Path o₃ x) : Prop :=
  ∃ i, p.Homotopic ((g₃ i).trans q)

local notation "T₃" => SelectedV7133Related

theorem selectedV7133Refl {x : X₃} (p : Path o₃ x) : T₃ p p := by
  have u : selectedV7128Parity false = 1 := by
    have e : selectedV7128Parity false =
        selectedV7128Parity false * selectedV7128Parity false := selectedV7128Xor false false
    exact (mul_left_cancel ((mul_one _).trans e)).symm
  have h : (Path.refl o₃).Homotopic (g₃ false) := by
    rw [← selectedV7130Eq,← selectedV7130Edge,u,map_one]
    change (1 : FundamentalGroup X₃ o₃)⁻¹ = 1
    exact inv_one
  exact ⟨false,(Path.Homotopic.refl_trans p).symm.trans (h.hcomp (.refl p))⟩

theorem selectedV7133Trans {x : X₃} {p q r : Path o₃ x}
    (h : T₃ p q) (k : T₃ q r) : T₃ p r := by
  obtain ⟨i,a⟩ := h
  obtain ⟨j,b⟩ := k
  exact ⟨xor i j,a.trans (((Path.Homotopic.refl _).hcomp b).trans
    ((Path.Homotopic.trans_assoc _ _ _).symm.trans ((selectedV7133Xor i j).hcomp (.refl r))))⟩

theorem selectedV7133Symm {x : X₃} {p q : Path o₃ x} (h : T₃ p q) : T₃ q p := by
  obtain ⟨i,a⟩ := h
  have e := ((Path.Homotopic.refl (g₃ i)).hcomp a).trans
    ((Path.Homotopic.trans_assoc _ _ _).symm.trans ((selectedV7133Xor i i).hcomp (.refl q)))
  rw [show xor i i = false by cases i <;> rfl] at e
  have u : selectedV7128Parity false = 1 := by
    have z : selectedV7128Parity false =
        selectedV7128Parity false * selectedV7128Parity false := selectedV7128Xor false false
    exact (mul_left_cancel ((mul_one _).trans z)).symm
  have b : (Path.refl o₃).Homotopic (g₃ false) := by
    rw [← selectedV7130Eq,← selectedV7130Edge,u,map_one]
    change (1 : FundamentalGroup X₃ o₃)⁻¹ = 1
    exact inv_one
  exact ⟨i,((Path.Homotopic.refl_trans q).symm.trans (b.hcomp (.refl q))).trans e.symm⟩

/-- Set-valued descent only. No continuity of the resulting choice is asserted. -/
theorem selectedV7133Descend {B : Type} (d : ∀ k, D₃ k → S₃ k → B)
    (coh : ∀ {a b : ℕ} (f : Fin (a+1) →o Fin (b+1)) (q : D₃ b) (x : S₃ a),
      d a (P₃ f q) x = d b q (M₃ f x)) :
    ∃ h : X₃ → B, ∀ k (q : D₃ k) (x : S₃ k), h (A₃ q x) = d k q x := by
  letI : TopologicalSpace B := ⊤
  let Y := TopCat.of B
  let a : N₃ ⟶ TopCat.toSSet.obj Y := {
    app := fun i => TypeCat.ofHom fun q =>
      (TopCat.toSSetObjEquiv Y i).symm ⟨d i.unop.len q,continuous_top⟩
    naturality := by
      intro i j f
      apply ConcreteCategory.hom_ext
      intro q
      apply (TopCat.toSSetObjEquiv Y j).injective
      apply ContinuousMap.ext
      intro x
      exact coh f.unop.toOrderHom q x }
  let h := (sSetTopAdj.homEquiv N₃ Y).symm a
  have he : U₃ ≫ TopCat.toSSet.map h = a := (sSetTopAdj.homEquiv N₃ Y).apply_symm_apply _
  exact ⟨fun x => h x,fun k q x => congrArg (fun w : N₃ ⟶ TopCat.toSSet.obj Y =>
    TopCat.toSSetObjEquiv Y (op ⦋k⦌) (w.app _ q) x) he⟩

def selectedV7133Profile {x : X₃} (p : Path o₃ x) :
    (Σ y : X₃, Path o₃ y → Prop) := ⟨x,T₃ p⟩

local notation "H₃" => selectedV7133Profile

theorem selectedV7133ProfileEq {x y : X₃} (p : Path o₃ x) (q : Path o₃ y) (e : x = y) :
    H₃ p = H₃ q ↔ T₃ q (p.cast rfl e.symm) := by
  subst y
  change (Sigma.mk x (T₃ p) : Σ z : X₃, Path o₃ z → Prop) = Sigma.mk x (T₃ q) ↔ T₃ q p
  constructor
  · intro h
    have k : T₃ p = T₃ q := eq_of_heq (Sigma.mk.inj h).2
    rw [← k]
    exact selectedV7133Refl p
  · intro h
    have k : T₃ p = T₃ q := by
      funext r
      exact propext ⟨selectedV7133Trans h,selectedV7133Trans (selectedV7133Symm h)⟩
    rw [k]

theorem selectedV7133Overlap (p : D₃ m) (q : D₃ n) (x : S₃ m) (y : S₃ n)
    (e : A₃ p x = A₃ q y) :
    T₃ (R₃ q 0 y) ((R₃ p 0 x).cast rfl e.symm) := by
  obtain ⟨h,hh⟩ := selectedV7133Descend
    (fun _ a t => H₃ (R₃ a 0 t))
    (fun f a t => (selectedV7133ProfileEq _ _ (selectedV7133Natural f a t)).mpr
      ⟨_,selectedV7133Transition f a t⟩)
  apply (selectedV7133ProfileEq _ _ e).mp
  exact (hh m p x).symm.trans ((congrArg h e).trans (hh n q y))

theorem selectedV7133Present (x : X₃) :
    ∃ k (q : D₃ k) (u : S₃ k), A₃ q u = x := by
  let B := ULift.{0} Prop
  letI : TopologicalSpace B := ⊤
  let Y := TopCat.of B
  let p : X₃ → B := fun y => ⟨∃ k (q : D₃ k) (u : S₃ k), A₃ q u = y⟩
  let h : X₃ ⟶ Y := TopCat.ofHom (⟨p,continuous_top⟩ : C(X₃,B))
  let c : X₃ ⟶ Y := TopCat.ofHom (⟨fun _ => ⟨True⟩,continuous_top⟩ : C(X₃,B))
  have e : h = c := by
    apply (sSetTopAdj.homEquiv N₃ Y).injective
    rw [Adjunction.homEquiv_unit,Adjunction.homEquiv_unit]
    apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv Y i).injective
    apply ContinuousMap.ext
    intro u
    change p (A₃ (n := i.unop.len) q u) = (⟨True⟩ : B)
    exact congrArg ULift.up (eq_true ⟨i.unop.len,q,u,rfl⟩)
  have a := congrArg (fun w : X₃ ⟶ Y => (show B from w x).down) e
  exact a.mpr trivial

theorem selectedV7133Path (x : X₃) : Nonempty (Path o₃ x) := by
  obtain ⟨k,q,u,rfl⟩ := selectedV7133Present x
  exact ⟨R₃ q 0 u⟩

def SelectedV7133Admissible {x : X₃} (p : Path o₃ x) : Prop :=
  ∃ k (q : D₃ k) (u : S₃ k) (e : A₃ q u = x),
    T₃ p ((R₃ q 0 u).cast rfl e.symm)

local notation "W₃" => SelectedV7133Admissible

theorem selectedV7133Exists (x : X₃) : ∃ p : Path o₃ x, W₃ p := by
  obtain ⟨k,q,u,rfl⟩ := selectedV7133Present x
  exact ⟨R₃ q 0 u,k,q,u,rfl,selectedV7133Refl _⟩

theorem selectedV7133Agree {x : X₃} {p q : Path o₃ x} (hp : W₃ p) (hq : W₃ q) :
    T₃ p q := by
  obtain ⟨k,a,u,rfl,ha⟩ := hp
  obtain ⟨j,b,v,e,hb⟩ := hq
  exact selectedV7133Trans ha
    (selectedV7133Trans (selectedV7133Overlap b a v u e) (selectedV7133Symm hb))

theorem selectedV7133Base : W₃ (Path.refl o₃) := by
  let q := selectedV7124Base 0
  let x : S₃ 0 := V₃ 0
  refine ⟨0,q,x,selectedV7133Vertex q 0,?_⟩
  have e : (R₃ q 0 x).cast rfl (selectedV7133Vertex q 0).symm = Path.refl o₃ := by
    apply Path.ext
    funext t
    change A₃ q (L₃ (V₃ 0) x t) = o₃
    rw [Subsingleton.elim (L₃ (V₃ 0) x t) x]
    exact selectedV7133Vertex q 0
  rw [e]
  exact selectedV7133Refl _

def SelectedV7133Local : Prop :=
  ∀ x : X₃, ∃ (U : Set X₃) (b : ∀ y : X₃, Path o₃ y),
    IsOpen U ∧ x ∈ U ∧ Continuous (fun p : U × I => b p.1.val p.2) ∧
      ∀ y ∈ U, W₃ (b y)

theorem selectedV7133Atlas (h : SelectedV7133Local) : SelectedV7132Atlas g₃ := by
  classical
  choose d hd using selectedV7133Exists
  let a : ∀ y : X₃, Path o₃ y := fun y => if e : y = o₃ then (Path.refl o₃).cast rfl e else d y
  have ha (y : X₃) : W₃ (a y) := by
    by_cases e : y = o₃
    · subst y
      dsimp only [a]
      rw [dif_pos rfl]
      exact selectedV7133Base
    · dsimp only [a]
      rw [dif_neg e]
      exact hd y
  refine ⟨fun y => a y.val,?_,?_⟩
  · change a o₃ = _
    dsimp only [a]
    rw [dif_pos rfl]
    rfl
  intro x
  obtain ⟨U,b,o,m,c,r⟩ := h x.val
  let V := (Subtype.val : {y : X₃ // Nonempty (Path o₃ y)} → X₃) ⁻¹' U
  refine ⟨V,fun y => b y.val,o.preimage continuous_subtype_val,m,?_,?_⟩
  · let f : V → U := fun y => ⟨y.val.val,y.property⟩
    have cf : Continuous f := (continuous_subtype_val.comp continuous_subtype_val).subtype_mk
      (fun y : V => y.property)
    exact c.comp ((cf.comp continuous_fst).prodMk continuous_snd)
  · intro y hy
    have e := selectedV7133Agree (ha y.val) (r y.val hy)
    exact ⟨e,selectedV7133Symm e⟩

theorem selectedV7133PiOne (h : SelectedV7133Local) :
    Function.Bijective selectedV7128Parity ∧ SelectedV7131Null selectedV7131Origin.val :=
  selectedV7132PiOne (selectedV7133Atlas h)

#print axioms selectedV7133Cell
#print axioms selectedV7133Natural
#print axioms selectedV7133Point
#print axioms selectedV7133Vertex
#print axioms selectedV7133Line
#print axioms selectedV7133Ray
#print axioms selectedV7133Continuous
#print axioms selectedV7133Map
#print axioms selectedV7133Pair
#print axioms selectedV7133Edge
#print axioms selectedV7133Read
#print axioms selectedV7133Side
#print axioms selectedV7133Change
#print axioms selectedV7133Transition
#print axioms selectedV7133Xor
#print axioms SelectedV7133Related
#print axioms selectedV7133Refl
#print axioms selectedV7133Trans
#print axioms selectedV7133Symm
#print axioms selectedV7133Descend
#print axioms selectedV7133Profile
#print axioms selectedV7133ProfileEq
#print axioms selectedV7133Overlap
#print axioms selectedV7133Present
#print axioms selectedV7133Path
#print axioms SelectedV7133Admissible
#print axioms selectedV7133Exists
#print axioms selectedV7133Agree
#print axioms selectedV7133Base
#print axioms SelectedV7133Local
#print axioms selectedV7133Atlas
#print axioms selectedV7133PiOne
end
end KUOS.Architecture.QiC60KanV7133
