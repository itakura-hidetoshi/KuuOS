import KUOS.Architecture.QiC60KanV7_226

/-! Sheet cocycles, split cycle classes and local divisibility.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7227
open KUOS.Architecture.QiC60KanV7226
open KUOS.Architecture.QiC60KanV7225
open KUOS.Architecture.QiC60KanV7224
open KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7222
open KUOS.Architecture.QiC60KanV7221
open KUOS.Architecture.QiC60KanV7220
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7219
open KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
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
set_option maxHeartbeats 900000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆


local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "J₈" => stdSimplexHomeomorphUnitInterval


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "δ₆" => SimplexCategory.δ
local notation "par₆" => selectedV7120Parity
local notation "vec₆" => selectedV7120Vector
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "d₈" => selectedV7138Winding
local notation "w₀" => selectedV7130Sphere


local notation "D₀" => selectedV7128Face

local notation "T₈" => (I × I)
local notation "b₉" => selectedV7139Boundary

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "K₅" => selectedV7136Face
local notation "T₅" => selectedV7136Phase
local notation "c₇" => selectedV7136Color
local notation "P₆" => selectedV7120Pull



variable {n : ℕ}

def lift227 (y : Y₇ _⦋n⦌) (b : Bool) : C(S₆ n,Up209) :=
  (selectedV7223Lift y b).exists.choose

theorem selectedV7227Lift (y : Y₇ _⦋n⦌) (b : Bool) :
    sheet223 y b (lift227 y b) :=
  (selectedV7223Lift y b).exists.choose_spec

theorem selectedV7227Mark (y : Y₇ _⦋n⦌) (b : Bool) (i : J n) :
    mark212 (lift227 y b) i = xor b ((at209 parity212 y).val 0 i) :=
  selectedV7223Sheet y b _ (selectedV7227Lift y b) i

def alpha227 (y : Y₇ _⦋2⦌) (v : C(S₆ 2,Up209)) := integral223 y (mark212 v 0)

theorem selectedV7227Read (y : Y₇ _⦋2⦌) (b : Bool) :
    alpha227 y (lift227 y b) = integral223 y b := by
  unfold alpha227
  rw [(selectedV7227Lift y b).2]

def facet227 (y : Y₇ _⦋3⦌) (v : C(S₆ 3,Up209)) (i : Fin 4) :=
  let t := sub209 y (δ₆ i).toOrderHom
  alpha227 t (lift227 t (mark212 v (if i = 0 then 1 else 0)))

theorem selectedV7227Cocycle (y : Y₇ _⦋3⦌) (v : C(S₆ 3,Up209))
    (h : ∀ p, upProj209 (v p) = proj209 (geo213 y p)) :
    facet227 y v 3 + facet227 y v 1 = facet227 y v 0 + facet227 y v 2 := by
  have a := selectedV7223Sheet y (mark212 v 0) v ⟨h,rfl⟩ 1
  have read (i : Fin 4) (j : Fin 4) (e : (if i = 0 then 1 else 0 : Fin 4) = j) :
      facet227 y v i = integral223 (sub209 y (δ₆ i).toOrderHom) (mark212 v j) := by
    subst j
    exact selectedV7227Read _ _
  rw [read 3 0 rfl,read 1 0 rfl,read 0 1 rfl,read 2 0 rfl,a]
  exact selectedV7223Cocycle y (mark212 v 0)

/-- Ambient quotient only. No identification of arbitrary functions with finite chains. -/
abbrev Ambient227 := Chain224 ⧸ fillings224
def cl227 : Chain224 →+ Ambient227 := QuotientAddGroup.mk' fillings224
def pair227 : Ambient227 →+ ℤ :=
  QuotientAddGroup.lift fillings224 evaluate224 selectedV7224Closed

theorem selectedV7227Pair (c : Chain224) : pair227 (cl227 c) = evaluate224 c := rfl

theorem selectedV7227Eq (c d : Chain224) :
    cl227 c = cl227 d ↔ c - d ∈ fillings224 := by
  rw [← sub_eq_zero,← map_sub]
  exact QuotientAddGroup.eq_zero_iff _

def finite227 : AddSubgroup Chain224 :=
  AddSubgroup.closure {c | ∃ (y : Y₇ _⦋2⦌) (b : Bool), c = fun w => w y b}

theorem selectedV7227Atom (y : Y₇ _⦋2⦌) (b : Bool) :
    (fun w : Y₇ _⦋2⦌ → Bool → ℤ => w y b) ∈ finite227 := AddSubgroup.subset_closure ⟨y,b,rfl⟩

theorem selectedV7227Boundary : fillings224 ≤ finite227 := by
  rw [fillings224,AddSubgroup.closure_le]
  rintro _ ⟨y,b,rfl⟩
  exact finite227.sub_mem
    (finite227.add_mem (selectedV7227Atom (sub209 y (δ₆ (3 : Fin 4)).toOrderHom) b)
      (selectedV7227Atom (sub209 y (δ₆ (1 : Fin 4)).toOrderHom) b))
    (finite227.add_mem (selectedV7227Atom (sub209 y (δ₆ (0 : Fin 4)).toOrderHom)
      (xor b ((at209 parity212 y).val 0 1)))
      (selectedV7227Atom (sub209 y (δ₆ (2 : Fin 4)).toOrderHom) b))

def homology227 := (finite227 ⊓ cycles226).map cl227

theorem selectedV7227Reduced (t : ℤ) : cl227 (reduced226 t) ∈ homology227 :=
  ⟨_,⟨finite227.sub_mem (selectedV7227Atom (unit223 (selectedV7120Sphere t)) false)
    (selectedV7227Atom (unit223 (selectedV7120Sphere 0)) false),
    selectedV7226Representative t⟩,rfl⟩

def section227 : ℤ →+ Ambient227 where
  toFun t := cl227 (reduced226 t)
  map_zero' := by rw [reduced226,sub_self,map_zero]
  map_add' a b := by
    rw [← map_add]
    exact ((selectedV7227Eq _ _).mpr (selectedV7226Sum a b)).symm

theorem selectedV7227Split (t : ℤ) : pair227 (section227 t) = t :=
  selectedV7226Evaluate t

theorem selectedV7227Primitive {k : ℤ} {c : Ambient227}
    (h : section227 1 = k • c) : k = 1 ∨ k = -1 := by
  have a := congrArg pair227 h
  rw [selectedV7227Split,map_zsmul,zsmul_eq_mul,Int.cast_id] at a
  exact Int.isUnit_iff.mp (isUnit_of_dvd_one (show k ∣ (1 : ℤ) from ⟨_,a⟩))

variable (L : Layer219) (x : Y₇ _⦋2⦌)

theorem selectedV7227Panel (d : Data217 1) (b : Bool) : panel224 d b ∈ finite227 :=
  finite227.sub_mem (selectedV7227Atom (graph223 d p1_011 p1_001) b)
    (selectedV7227Atom (graph223 d p1_001 p1_011) b)

theorem selectedV7227Prism (z : ℤ) : cl227 (prism224 L x z) ∈ homology227 :=
  ⟨_,⟨finite227.add_mem (finite227.sub_mem (finite227.sub_mem
    (finite227.sub_mem (selectedV7227Atom (unit223 (tile219 L x z)) false)
      (selectedV7227Atom x (turn223 (corner219 L x 0))))
    (selectedV7227Panel (rim219 L x 2) false))
    (selectedV7227Panel (rim219 L x 0) (base223 (rim219 L x 2))))
    (selectedV7227Panel (rim219 L x 1) false),selectedV7226Cycle L x z⟩,rfl⟩

def delta227 (z : ℤ) := defect221 L x (z+1) - defect221 L x z
def shell227 (z : ℤ) := cl227 (prism224 L x (z+1)) - cl227 (prism224 L x z)

theorem selectedV7227Shell (z : ℤ) : shell227 L x z = section227 1 := by
  unfold shell227
  rw [← map_sub]
  exact (selectedV7227Eq _ _).mpr (selectedV7226Difference L x z 1)

theorem selectedV7227Degree (z : ℤ) : pair227 (shell227 L x z) = 1 := by
  rw [selectedV7227Shell,selectedV7227Split]

/-- Only preservation of divisibility for this difference is used. -/
def local227 (z : ℤ) := ∀ (k : ℤ) (u : M₂), delta227 L x z = k • u →
  ∃ c : Ambient227, shell227 L x z = k • c

theorem selectedV7227Bound (h : ∀ z, local227 L x z) : bounded226 L x := by
  intro z
  obtain ⟨u,hu⟩ := selectedV7205Winding.2 1
  let k := wind221 L x (z+1) - wind221 L x z
  have e : delta227 L x z = k • u := by
    apply selectedV7205Winding.1
    rw [delta227,map_sub,map_zsmul,hu,zsmul_eq_mul,Int.cast_id,mul_one]
    rfl
  obtain ⟨c,hc⟩ := h z k u e
  rw [selectedV7227Shell] at hc
  have a := selectedV7227Primitive hc
  change -1 ≤ k ∧ k ≤ 1
  omega

theorem selectedV7227Map (z : ℤ) (p : M₂ →+ Ambient227)
    (h : p (delta227 L x z) = shell227 L x z) : local227 L x z := by
  intro k u e
  exact ⟨p u,by rw [← h,e,map_zsmul]⟩

theorem selectedV7227Converse (h : bounded226 L x) (z : ℤ) : local227 L x z := by
  obtain ⟨s,a,b⟩ := selectedV7223Unit L x (selectedV7226Bound L x h)
  intro k u e
  have d := congrArg d₈ e
  rw [delta227,map_sub,map_zsmul,zsmul_eq_mul,Int.cast_id] at d
  change wind221 L x (z+1) - wind221 L x z = _ at d
  rw [b z] at d
  have t : s = k * d₈ u := by omega
  have m : s * s = 1 := by rcases a with rfl|rfl <;> norm_num
  refine ⟨(d₈ u * s) • shell227 L x z,?_⟩
  rw [← mul_smul,← mul_assoc,← t,m,one_smul]

def all227 := ∀ (P : Layer219) (y : (Y₇).nonDegenerate 2) (z : ℤ), local227 P y.val z

theorem selectedV7227Exact : all227 ↔ bounds226 :=
  ⟨fun h P y => selectedV7227Bound P y.val (h P y),
    fun h P y => selectedV7227Converse P y.val (h P y)⟩

theorem selectedV7227Faces (h : all227) : faces217 scheme217 1 :=
  selectedV7226Skeletal (selectedV7227Exact.mp h)

theorem selectedV7227Full (h : all227) (t : extend223) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  selectedV7226Full (selectedV7227Exact.mp h) (selectedV7226Tail.mp t)


section Pullback

variable {m : ℕ}
def cut227 (f : J m →o J n) : C(S₆ m,S₆ n) :=
  ⟨M₆ f,_root_.stdSimplex.continuous_map f⟩

theorem selectedV7227Vertex (v : C(S₆ n,Up209)) (f : J m →o J n) (i : J m) :
    mark212 (v.comp (cut227 f)) i = mark212 v (f i) := by
  change orient212 (v (M₆ f (V₆ i))) = orient212 (v (V₆ (f i)))
  rw [_root_.stdSimplex.map_vertex]

theorem selectedV7227Restrict (y : Y₇ _⦋n⦌) (b : Bool) (f : J m →o J n) :
    (lift227 y b).comp (cut227 f) =
      lift227 (sub209 y f) (xor b ((at209 parity212 y).val 0 (f 0))) := by
  refine (selectedV7223Lift (sub209 y f) _).unique ?_ (selectedV7227Lift _ _)
  exact ⟨fun p => (selectedV7227Lift y b).1 (M₆ f p),
    (selectedV7227Vertex _ _ _).trans (selectedV7227Mark _ _ _)⟩

variable {U : Type} [TopologicalSpace U] (p : C(U,X₀)) (v : C(U,Up209))

theorem selectedV7227Universal [SimplyConnectedSpace U] [LocPathConnectedSpace U]
    (u : U) : ∃ w : C(U,Up209), orient212 (w u) = false ∧
      ∀ t, upProj209 (w t) = proj209 (p t) := by
  let q := (selectedV7209UpDouble (proj209 (p u))).fiberHomeomorph false
  obtain ⟨w,⟨_,a⟩,_⟩ := selectedV7209UpCover.existsUnique_continuousMap_lifts
    (proj209.comp p) u q.val q.property
  have e (t) : upProj209 (w t) = proj209 (p t) := congrFun a t
  cases b : orient212 (w u) with
  | false => exact ⟨w,b,e⟩
  | true =>
    refine ⟨flip210.comp w,?_,e⟩
    change orient212 (flip210 (w u)) = false
    simp only [selectedV7212Flip,b,Bool.not_true]

def project227 (σ : C(S₆ n,U)) : Y₇ _⦋n⦌ :=
  (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).symm (p.comp σ)

def pull227 (σ : C(S₆ 2,U)) := alpha227 (project227 p σ) (v.comp σ)

theorem selectedV7227Pull (h : ∀ u, upProj209 (v u) = proj209 (p u))
    (σ : C(S₆ 3,U)) :
    pull227 p v (σ.comp (cut227 (δ₆ (3 : Fin 4)).toOrderHom)) +
    pull227 p v (σ.comp (cut227 (δ₆ (1 : Fin 4)).toOrderHom)) =
    pull227 p v (σ.comp (cut227 (δ₆ (0 : Fin 4)).toOrderHom)) +
    pull227 p v (σ.comp (cut227 (δ₆ (2 : Fin 4)).toOrderHom)) := by
  have a : ∀ q, upProj209 ((v.comp σ) q) = proj209 (geo213 (project227 p σ) q) := by
    intro q
    unfold project227 geo213
    rw [Equiv.apply_symm_apply]
    exact h (σ q)
  have e (i : Fin 4) :
      pull227 p v (σ.comp (cut227 (δ₆ i).toOrderHom)) =
        facet227 (project227 p σ) (v.comp σ) i := by
    have t : (δ₆ i).toOrderHom 0 = (if i = 0 then 1 else 0 : Fin 4) := by
      fin_cases i <;> rfl
    change integral223 (sub209 (project227 p σ) (δ₆ i).toOrderHom)
      (mark212 ((v.comp σ).comp (cut227 (δ₆ i).toOrderHom)) 0) = _
    rw [selectedV7227Vertex,t]
    exact (selectedV7227Read _ _).symm
  rw [e 3,e 1,e 0,e 2]
  exact selectedV7227Cocycle _ _ a

end Pullback

/-- Naturality on the shell suffices. Neither a chosen orientation nor an
    isomorphism for the target Hurewicz map is needed. -/
theorem selectedV7227Naturality {G : Type} [AddCommGroup G] (z : ℤ)
    (base : G) (gen : ℤ →+ G) (sur : Function.Surjective gen)
    (a b : G →+ Ambient227) (p : M₂ →+ Ambient227)
    (left : a (gen 1) = p (defect221 L x (z+1)))
    (right : b (gen 1) = p (defect221 L x z))
    (shell : a base - b base = shell227 L x z) : local227 L x z := by
  obtain ⟨r,hr⟩ := sur base
  have q : base = r • gen 1 := by rw [← hr,← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one]
  intro k u e
  rw [q,map_zsmul,map_zsmul,left,right,← smul_sub,← map_sub] at shell
  change r • p (delta227 L x z) = _ at shell
  rw [e,map_zsmul,smul_comm r k] at shell
  exact ⟨r • p u,shell.symm⟩

/-- Reduced simplicial spheres above dimension two have no extra data. -/
def point227 (j : ℕ) (o : D₆ 0) : D₆ j :=
  (N₆).map ((SimplexCategory.Hom.mk (OrderHom.const (J j) (0 : Fin 1)) : ⦋j⦌ ⟶ ⦋0⦌)).op o

theorem selectedV7227Constant (j : ℕ) (o : D₆ 0) (i : Fin (j+2)) :
    (N₆).map (δ₆ i).op (point227 (j+1) o) = point227 j o := by
  unfold point227
  rw [← comp_apply,← Functor.map_comp,← op_comp]
  rfl

theorem selectedV7227Higher (hn : 2 ≤ n) (o : D₆ 0) (q : D₆ (n+1))
    (h : ∀ i : Fin (n+2), (N₆).map (δ₆ i).op q = point227 n o) :
    q = point227 (n+1) o :=
  selectedV7222Unique hn _ _ (fun i => (h i).trans (selectedV7227Constant n o i).symm)

#print axioms selectedV7227Lift
#print axioms selectedV7227Mark
#print axioms selectedV7227Read
#print axioms selectedV7227Cocycle
#print axioms selectedV7227Pair
#print axioms selectedV7227Eq
#print axioms selectedV7227Atom
#print axioms selectedV7227Boundary
#print axioms selectedV7227Reduced
#print axioms selectedV7227Split
#print axioms selectedV7227Primitive
#print axioms selectedV7227Panel
#print axioms selectedV7227Prism
#print axioms selectedV7227Shell
#print axioms selectedV7227Degree
#print axioms selectedV7227Bound
#print axioms selectedV7227Map
#print axioms selectedV7227Converse
#print axioms selectedV7227Exact
#print axioms selectedV7227Faces
#print axioms selectedV7227Full
#print axioms selectedV7227Vertex
#print axioms selectedV7227Restrict
#print axioms selectedV7227Universal
#print axioms selectedV7227Pull
#print axioms selectedV7227Naturality
#print axioms selectedV7227Constant
#print axioms selectedV7227Higher
end
end KUOS.Architecture.QiC60KanV7227
