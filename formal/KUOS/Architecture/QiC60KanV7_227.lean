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

def project227 (simplex : C(S₆ n,U)) : Y₇ _⦋n⦌ :=
  (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).symm (p.comp simplex)

def pull227 (simplex : C(S₆ 2,U)) := alpha227 (project227 p simplex) (v.comp simplex)

theorem selectedV7227Pull (h : ∀ u, upProj209 (v u) = proj209 (p u))
    (simplex : C(S₆ 3,U)) :
    pull227 p v (simplex.comp (cut227 (δ₆ (3 : Fin 4)).toOrderHom)) +
    pull227 p v (simplex.comp (cut227 (δ₆ (1 : Fin 4)).toOrderHom)) =
    pull227 p v (simplex.comp (cut227 (δ₆ (0 : Fin 4)).toOrderHom)) +
    pull227 p v (simplex.comp (cut227 (δ₆ (2 : Fin 4)).toOrderHom)) := by
  have a : ∀ q, upProj209 ((v.comp simplex) q) = proj209 (geo213 (project227 p simplex) q) := by
    intro q
    unfold project227 geo213
    rw [Equiv.apply_symm_apply]
    exact h (simplex q)
  have e (i : Fin 4) :
      pull227 p v (simplex.comp (cut227 (δ₆ i).toOrderHom)) =
        facet227 (project227 p simplex) (v.comp simplex) i := by
    have t : (δ₆ i).toOrderHom 0 = (if i = 0 then 1 else 0 : Fin 4) := by
      fin_cases i <;> rfl
    change integral223 (sub209 (project227 p simplex) (δ₆ i).toOrderHom)
      (mark212 ((v.comp simplex).comp (cut227 (δ₆ i).toOrderHom)) 0) = _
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
  apply selectedV7227Map L x z (r • p)
  rw [delta227,map_sub]
  rw [q,map_zsmul,map_zsmul,left,right] at shell
  exact shell

/-- Reduced simplicial spheres above dimension two have no extra data. -/
def zeroMap227 (j : ℕ) : ⦋j⦌ ⟶ ⦋0⦌ := SimplexCategory.Hom.mk (OrderHom.const _ 0)

def point227 (j : ℕ) (o : D₆ 0) : D₆ j :=
  (N₆).map (zeroMap227 j).op o

theorem selectedV7227Constant (j : ℕ) (o : D₆ 0) (i : Fin (j+2)) :
    (N₆).map (δ₆ i).op (point227 (j+1) o) = point227 j o := by
  unfold point227
  rw [← comp_apply,← Functor.map_comp,← op_comp,show δ₆ i ≫ zeroMap227 (j+1) = zeroMap227 j by rfl]

theorem selectedV7227Higher (hn : 2 ≤ n) (o : D₆ 0) (q : D₆ (n+1))
    (h : ∀ i : Fin (n+2), (N₆).map (δ₆ i).op q = point227 n o) :
    q = point227 (n+1) o :=
  selectedV7222Unique hn _ _ (fun i => (h i).trans (selectedV7227Constant n o i).symm)



/-- The eight ordered patches carry their own starting labels. -/
abbrev Decor227 := C(Shell220,X₀) × C(Shell220,Up209)

def entry227 (f : Decor227) (q : Patch226 2) : Chain224 :=
  fun c => c (obs226 f.1 q) (orient212 (f.2 (q (V₆ 0))))

def side227 (f : Decor227) (i : Fin 3) :=
  entry227 f (wall226 i p1_011 p1_001) - entry227 f (wall226 i p1_001 p1_011)

def surface227 (f : Decor227) :=
  entry227 f low226 - entry227 f high226 - side227 f 2 - side227 f 0 + side227 f 1

theorem selectedV7227Edge (f : Decor227)
    (h : ∀ q, upProj209 (f.2 q) = proj209 (f.1 q)) (q : Patch226 1)
    (a : orient212 (f.2 (q (V₆ 0))) = false) :
    orient212 (f.2 (q (V₆ 1))) = bit223 (obs226 f.1 q) := by
  have e : sheet223 (obs226 f.1 q) false (f.2.comp q) := by
    refine ⟨?_,a⟩
    intro t
    unfold geo213 obs226
    rw [Equiv.apply_symm_apply]
    exact h (q t)
  exact (selectedV7223Sheet _ _ _ e 1).trans (Bool.false_xor _)

theorem selectedV7227WallStart (i : Fin 3) (f g : Fin 3 →o Fin 2)
    (a : f 0 = 0) (b : g 0 = 0) :
    wall226 i f g (V₆ 0) = low226 (V₆ ((δ₆ i).toOrderHom 0)) := by
  apply Subtype.ext
  change (D₀ i (M₆ f (V₆ 0)),M₆ g (V₆ 0)) = _
  rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,a,b]
  exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ i).toOrderHom (0 : Fin 2)) rfl

theorem selectedV7227Wall (z : ℤ) (v : C(Shell220,Up209)) (i : Fin 3) :
    side227 (boundary220 L x z,v) i =
      panel224 (rim219 L x i) (orient212 (v (low226 (V₆ ((δ₆ i).toOrderHom 0))))) := by
  funext c
  simp only [side227,Pi.sub_apply,entry227,selectedV7226TraceWall,
    selectedV7227WallStart i p1_011 p1_001 rfl rfl,
    selectedV7227WallStart i p1_001 p1_011 rfl rfl,panel224]

theorem selectedV7227Surface (z : ℤ) (v : C(Shell220,Up209))
    (h : ∀ q, upProj209 (v q) = proj209 (boundary220 L x z q))
    (a : orient212 (v pole220) = false) :
    surface227 (boundary220 L x z,v) = prism224 L x z := by
  have e (f g : Fin 2 →o Fin 2) (u : f 0 = 0) (w : g 0 = 0) :
      orient212 (v (wall226 2 f g (V₆ 1))) =
        bit223 (graph223 (rim219 L x 2) f g) := by
    rw [← selectedV7226TraceWall L x z]
    apply selectedV7227Edge (boundary220 L x z,v) h
    have r : wall226 2 f g (V₆ 0) = low226 (V₆ 0) := by
      apply Subtype.ext
      change (D₀ 2 (M₆ f (V₆ 0)),M₆ g (V₆ 0)) = _
      rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,u,w]
      exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (0 : Fin 2)) rfl
    rw [r]
    exact a
  have l := e p1_01 p1_00 rfl rfl
  have t := e p1_00 p1_01 rfl rfl
  have j : wall226 2 p1_01 p1_00 (V₆ 1) = low226 (V₆ 1) := by
    rw [selectedV7226LowEdge]
    exact congrArg low226 (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (1 : Fin 2))
  have k : wall226 2 p1_00 p1_01 (V₆ 1) = high226 (V₆ 0) := by
    apply Subtype.ext
    change (D₀ 2 (M₆ p1_00 (V₆ 1)),M₆ p1_01 (V₆ 1)) = _
    rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex]
    exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (0 : Fin 2)) rfl
  have ok : valid217 (face219 x 2) (rim219 L x 2) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  have lo : graph223 (rim219 L x 2) p1_01 p1_00 = unit223 (rim219 L x 2).1 :=
    (selectedV7223Ends _ _ ok).1
  rw [j,lo] at l
  have m : bit223 (graph223 (rim219 L x 2) p1_00 p1_01) =
      turn223 (corner219 L x 0) := by
    change _ = turn223 (corner219 L x ((δ₆ (2 : Fin 3)).toOrderHom 0))
    rw [← selectedV7223Corner L x 2 0,turn223,selectedV7223Restrict]
    rfl
  rw [k,m] at t
  have b : orient212 (v (low226 (V₆ 0))) = false := a
  rw [surface227,selectedV7227Wall,selectedV7227Wall,selectedV7227Wall]
  funext c
  simp only [Pi.sub_apply,Pi.add_apply,entry227,selectedV7226TraceLow,
    selectedV7226TraceHigh,show (δ₆ (2 : Fin 3)).toOrderHom 0 = 0 by rfl,
    show (δ₆ (0 : Fin 3)).toOrderHom 0 = 1 by rfl,
    show (δ₆ (1 : Fin 3)).toOrderHom 0 = 0 by rfl,b,l,t,prism224,base223]

def separate227 (g f k o : Decor227) (q : Patch226 2) :=
  (entry227 g q = entry227 f q ∧ entry227 k q = entry227 o q) ∨
  (entry227 g q = entry227 k q ∧ entry227 f q = entry227 o q)

theorem selectedV7227Pinch (g f k o : Decor227)
    (l : separate227 g f k o low226) (t : separate227 g f k o high226)
    (a : ∀ i, separate227 g f k o (wall226 i p1_011 p1_001))
    (b : ∀ i, separate227 g f k o (wall226 i p1_001 p1_011)) :
    surface227 g - surface227 o =
      (surface227 f - surface227 o) + (surface227 k - surface227 o) := by
  have e (q) (h : separate227 g f k o q) :
      entry227 g q = entry227 f q + entry227 k q - entry227 o q := by
    rcases h with ⟨u,w⟩|⟨u,w⟩ <;> rw [u,w] <;> abel
  have s (i) : side227 g i = side227 f i + side227 k i - side227 o i := by
    unfold side227
    rw [e _ (a i),e _ (b i)]
    abel
  unfold surface227
  rw [e _ l,e _ t,s,s,s]
  abel


theorem selectedV7227Run (H : Motion226) (p : Patch226 2) (b : Bool) (c : Test226) :
    run226 H p b c = c (obs226 (start226 H) p) b - c (obs226 (stop226 H) p) (xor b (vbit226 H (p (V₆ 0)))) -
      trail226 H p b c := by
  let d := movie226 H p (selectedV7120Sphere 0)
  have a : graph223 d p2_012 p1_000 = obs226 (start226 H) p := selectedV7226Start _ _ _
  have e : graph223 d p2_012 p1_111 = obs226 (stop226 H) p := selectedV7226Stop _ _ _
  have v : bit223 (graph223 d p2_00 p1_01) = vbit226 H (p (V₆ 0)) :=
    selectedV7226Track H p (selectedV7120Sphere 0) 0
  have u : graph223 d p2_01 p1_00 = obs226 (start226 H) (cut226 p (line223 0 1 (by decide))) := by
    rw [selectedV7226Obs,← a,selectedV7223Sub,
      show p2_012.comp (line223 0 1 (by decide)) = p2_01 by ext i; fin_cases i <;> rfl,
      show p1_000.comp (line223 0 1 (by decide)) = p1_00 by ext i; fin_cases i <;> rfl]
  have k (i : Fin 3) (j : Bool) : panel224 (res217 (δ₆ i) d) j =
      stripe226 H (cut226 p (δ₆ i).toOrderHom) j := rfl
  change sweep226 d b c = _
  rw [selectedV7226Stokes,a,e,v,u,k,k,k,trail226,
    show line223 (0 : Fin 3) 1 (by decide) = (δ₆ (2 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (1 : Fin 3) 2 (by decide) = (δ₆ (0 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl,
    show line223 (0 : Fin 3) 2 (by decide) = (δ₆ (1 : Fin 3)).toOrderHom by ext j; fin_cases j <;> rfl]
  abel


def border227 (w : Patch226 1 → Chain224) (q : Patch226 2) :=
  w (cut226 q (line223 0 1 (by decide))) +
  w (cut226 q (line223 1 2 (by decide))) -
  w (cut226 q (line223 0 2 (by decide)))

theorem selectedV7227Side (w : Patch226 1 → Chain224) (i : Fin 3) :
    border227 w (wall226 i p1_011 p1_001) - border227 w (wall226 i p1_001 p1_011) =
    w (cut226 low226 (δ₆ i).toOrderHom) + w (stem226 ((δ₆ i).toOrderHom 1)) -
    w (stem226 ((δ₆ i).toOrderHom 0)) - w (cut226 high226 (δ₆ i).toOrderHom) := by
  simp only [border227,selectedV7226Cut,
    show p1_001.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_00 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (0 : Fin 3) 1 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_001.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_01 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (line223 (1 : Fin 3) 2 (by decide)) = p1_11 by ext j; fin_cases j <;> rfl]
  have a : wall226 i p1_00 p1_01 = stem226 ((δ₆ i).toOrderHom 0) := selectedV7226Stem i 0
  have b : wall226 i p1_11 p1_01 = stem226 ((δ₆ i).toOrderHom 1) := selectedV7226Stem i 1
  rw [a,b,selectedV7226LowEdge,selectedV7226HighEdge]
  abel

theorem selectedV7227Cancellation (w : Patch226 1 → Chain224) :
    let u := fun i => border227 w (wall226 i p1_011 p1_001) -
      border227 w (wall226 i p1_001 p1_011)
    border227 w low226 - border227 w high226 - u 2 - u 0 + u 1 = 0 := by
  dsimp only
  rw [selectedV7227Side,selectedV7227Side,selectedV7227Side]
  simp only [border227,
    show line223 (0 : Fin 3) 1 (by decide) = (δ₆ (2 : Fin 3)).toOrderHom by ext i; fin_cases i <;> rfl,
    show line223 (1 : Fin 3) 2 (by decide) = (δ₆ (0 : Fin 3)).toOrderHom by ext i; fin_cases i <;> rfl,
    show line223 (0 : Fin 3) 2 (by decide) = (δ₆ (1 : Fin 3)).toOrderHom by ext i; fin_cases i <;> rfl,
    show (δ₆ (2 : Fin 3)).toOrderHom 1 = 1 by rfl,
    show (δ₆ (2 : Fin 3)).toOrderHom 0 = 0 by rfl,
    show (δ₆ (0 : Fin 3)).toOrderHom 1 = 2 by rfl,
    show (δ₆ (0 : Fin 3)).toOrderHom 0 = 1 by rfl,
    show (δ₆ (1 : Fin 3)).toOrderHom 1 = 2 by rfl,
    show (δ₆ (1 : Fin 3)).toOrderHom 0 = 0 by rfl]
  abel

abbrev Flow227 := C(I × Shell220,Up209)
def begin227 (V : Flow227) : C(Shell220,Up209) := ⟨fun q => V (0,q),by fun_prop⟩
def finish227 (V : Flow227) : C(Shell220,Up209) := ⟨fun q => V (1,q),by fun_prop⟩
def follows227 (H : Motion226) (V : Flow227) :=
  ∀ q, upProj209 (V q) = proj209 (H q)

theorem selectedV7227Along (H : Motion226) (V : Flow227) (h : follows227 H V)
    (q : Shell220) : xor (orient212 (V (0,q))) (vbit226 H q) = orient212 (V (1,q)) := by
  let y : Y₇ _⦋1⦌ := (TopCat.toSSetObjEquiv X₀ (op ⦋1⦌)).symm
    ⟨fun t => H (J₈ t,q),H.continuous.comp (stdSimplexHomeomorphUnitInterval.continuous.prodMk continuous_const)⟩
  let v : C(S₆ 1,Up209) :=
    ⟨fun t => V (J₈ t,q),V.continuous.comp (stdSimplexHomeomorphUnitInterval.continuous.prodMk continuous_const)⟩
  have a : sheet223 y (orient212 (V (0,q))) v := by
    constructor
    · intro t
      unfold geo213 y
      rw [Equiv.apply_symm_apply]
      exact h (J₈ t,q)
    change orient212 (V (J₈ (V₆ 0),q)) = _
    rw [stdSimplexHomeomorphUnitInterval_zero]
  have b := selectedV7223Sheet _ _ _ a 1
  change orient212 (V (J₈ (V₆ 1),q)) = xor (orient212 (V (0,q))) (vbit226 H q) at b
  rw [stdSimplexHomeomorphUnitInterval_one] at b
  exact b.symm

def ribbon227 (H : Motion226) (V : Flow227) (q : Patch226 1) :=
  stripe226 H q (orient212 (V (0,q (V₆ 0))))

theorem selectedV7227Across (H : Motion226) (V : Flow227) (h : follows227 H V)
    (p : Patch226 2) :
    trail226 H p (orient212 (V (0,p (V₆ 0)))) =
      border227 (ribbon227 H V) p := by
  let q := cut226 p (line223 0 1 (by decide))
  have a : sheet223 (obs226 (start226 H) q) (orient212 (V (0,q (V₆ 0)))) ((begin227 V).comp q) := by
    refine ⟨?_,rfl⟩
    intro t
    unfold geo213 obs226
    rw [Equiv.apply_symm_apply]
    exact h (0,q t)
  have u := selectedV7223Sheet _ _ _ a 1
  change orient212 (V (0,q (V₆ 1))) =
    xor (orient212 (V (0,q (V₆ 0)))) (bit223 (obs226 (start226 H) q)) at u
  have r (i j : Fin 3) (b : i ≤ j) :
      cut226 p (line223 i j b) (V₆ 0) = p (V₆ i) := by
    change p (M₆ (line223 i j b) (V₆ 0)) = _
    rw [_root_.stdSimplex.map_vertex]
    rfl
  have s : q (V₆ 1) = p (V₆ 1) := by
    change p (M₆ (line223 (0 : Fin 3) 1 (by decide)) (V₆ 1)) = _
    rw [_root_.stdSimplex.map_vertex]
    rfl
  rw [s,show q (V₆ 0) = p (V₆ 0) from r 0 1 (by decide)] at u
  funext c
  simp only [border227,ribbon227,r,Pi.add_apply,Pi.sub_apply,trail226]
  rw [u]

theorem selectedV7227Strip (H : Motion226) (V : Flow227) (h : follows227 H V)
    (p : Patch226 2) :
    cl227 (entry227 (start226 H,begin227 V) p) =
      cl227 (entry227 (stop226 H,finish227 V) p) +
      cl227 (border227 (ribbon227 H V) p) := by
  rw [← map_add,selectedV7227Eq]
  have e : entry227 (start226 H,begin227 V) p -
      (entry227 (stop226 H,finish227 V) p + border227 (ribbon227 H V) p) =
      run226 H p (orient212 (V (0,p (V₆ 0)))) := by
    funext c
    rw [selectedV7227Run,selectedV7227Across H V h,selectedV7227Along H V h]
    simp only [Pi.sub_apply,Pi.add_apply,entry227,begin227,finish227,ContinuousMap.coe_mk]
    abel
  rw [e]
  exact selectedV7226Sweep _ _

set_option maxHeartbeats 3200000 in
theorem selectedV7227Invariant (H : Motion226) (V : Flow227) (h : follows227 H V) :
    cl227 (surface227 (start226 H,begin227 V)) =
      cl227 (surface227 (stop226 H,finish227 V)) := by
  have e := congrArg cl227 (selectedV7227Cancellation (ribbon227 H V))
  simp only [map_add,map_sub,map_zero] at e
  simp only [surface227,side227,map_add,map_sub,selectedV7227Strip H V h]
  rw [← sub_eq_zero]
  refine Eq.trans ?_ e
  abel

theorem selectedV7227Jump (h : ∀ z, local227 L x z) :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ z,
      (eval207 (jump221 L x z)).HomotopicRel (eval207 (w₀ s)) b₉ :=
  selectedV7226Jump L x (selectedV7227Bound L x h)


def connected227 (f g : Decor227) :=
  ∃ (H : Motion226) (V : Flow227), follows227 H V ∧
    (start226 H,begin227 V) = f ∧ (stop226 H,finish227 V) = g

theorem selectedV7227Connect {f g : Decor227} (h : connected227 f g) :
    cl227 (surface227 f) = cl227 (surface227 g) := by
  obtain ⟨H,V,a,rfl,rfl⟩ := h
  exact selectedV7227Invariant H V a

def pinch227 (g f k o : Decor227) :=
  separate227 g f k o low226 ∧ separate227 g f k o high226 ∧
  (∀ i, separate227 g f k o (wall226 i p1_011 p1_001)) ∧
  (∀ i, separate227 g f k o (wall226 i p1_001 p1_011))

def canSplit227 (r : M₂ → Decor227) := ∀ a b : M₂,
  ∃ g f k o, connected227 (r (a+b)) g ∧ connected227 (r a) f ∧
    connected227 (r b) k ∧ connected227 (r 0) o ∧ pinch227 g f k o

def reducedSurface227 (r : M₂ → Decor227) (u : M₂) :=
  cl227 (surface227 (r u)) - cl227 (surface227 (r 0))

theorem selectedV7227Add (r : M₂ → Decor227) (h : canSplit227 r) (a b : M₂) :
    reducedSurface227 r (a+b) = reducedSurface227 r a + reducedSurface227 r b := by
  obtain ⟨g,f,k,o,u,v,w,h0,l,t,i,j⟩ := h a b
  unfold reducedSurface227
  rw [selectedV7227Connect u,selectedV7227Connect v,selectedV7227Connect w,selectedV7227Connect h0]
  have e := congrArg cl227 (selectedV7227Pinch g f k o l t i j)
  simp only [map_sub,map_add] at e
  exact e

def shellMap227 (r : M₂ → Decor227) (h : canSplit227 r) : M₂ →+ Ambient227 where
  toFun := reducedSurface227 r
  map_zero' := sub_self _
  map_add' := selectedV7227Add r h

def matches227 (r : M₂ → Decor227) := ∀ z : ℤ,
  ∃ v : C(Shell220,Up209), (∀ q, upProj209 (v q) = proj209 (boundary220 L x z q)) ∧
    orient212 (v pole220) = false ∧ connected227 (r (defect221 L x z)) (boundary220 L x z,v)

theorem selectedV7227Match (r : M₂ → Decor227) (h : matches227 L x r) (z : ℤ) :
    cl227 (surface227 (r (defect221 L x z))) = cl227 (prism224 L x z) := by
  obtain ⟨v,a,b,e⟩ := h z
  rw [selectedV7227Connect e,selectedV7227Surface L x z v a b]

theorem selectedV7227Assembly (r : M₂ → Decor227) (h : canSplit227 r)
    (k : matches227 L x r) (z : ℤ) : local227 L x z := by
  apply selectedV7227Map L x z (shellMap227 r h)
  rw [delta227,map_sub]
  change reducedSurface227 r _ - reducedSurface227 r _ = _
  unfold reducedSurface227 shell227
  rw [selectedV7227Match L x r k,selectedV7227Match L x r k]
  abel

theorem selectedV7227Skeletal (r : M₂ → Decor227) (h : canSplit227 r)
    (k : ∀ (P : Layer219) (y : (Y₇).nonDegenerate 2), matches227 P y.val r) :
    faces217 scheme217 1 :=
  selectedV7227Faces (fun P y => selectedV7227Assembly P y.val r h (k P y))


theorem selectedV7227Descend {A B : Type} [TopologicalSpace A] [TopologicalSpace B]
    [CompactSpace A] [T2Space B] (f : C(A,B)) (hf : Function.Surjective f)
    (g : C(A,Up209)) (hg : ∀ a b, f a = f b → g a = g b) :
    ∃ F : C(B,Up209), ∀ a, F (f a) = g a := by
  have surj := hf
  choose r hr using surj
  have e (a : A) : g (r (f a)) = g a := hg _ _ (hr _)
  have c : Continuous (fun b => g (r b)) := by
    apply (f.continuous.isClosedMap.isQuotientMap f.continuous hf).continuous_iff.mpr
    rw [show (fun b => g (r b)) ∘ f = ⇑g from funext e]
    exact g.continuous
  exact ⟨⟨_,c⟩,e⟩


def based227 (f : C(Shell220,X₀)) (v : C(Shell220,Up209)) :=
  (∀ q, upProj209 (v q) = proj209 (f q)) ∧ orient212 (v pole220) = false

theorem selectedV7227Global (f : C(Shell220,X₀)) :
    ∃ v, based227 f v := by
  let g := proj209.comp (f.comp chart221)
  let C₀ : C(I × T₈,T₈) := ⟨fun p => (p.1 * p.2.1,p.1 * p.2.2),by fun_prop⟩
  let q := (selectedV7209UpDouble (g (0,0))).fiberHomeomorph false
  let d := ContinuousMap.const T₈ q.val
  have l (p : T₈) : (g.comp C₀) (0,p) = upProj209 (d p) := by
    change g ((0 : I) * p.1,(0 : I) * p.2) = upProj209 q.val
    rw [zero_mul,zero_mul]
    exact q.property.symm
  let W := selectedV7209UpCover.liftHomotopy (g.comp C₀) d l
  let w₁ : C(T₈,Up209) := ⟨fun p => W (1,p),W.continuous.comp (continuous_const.prodMk continuous_id)⟩
  have e (p : T₈) : upProj209 (w₁ p) = g p := by
    have t := congrFun (selectedV7209UpCover.liftHomotopy_lifts (g.comp C₀) d l) (1,p)
    change upProj209 (w₁ p) = g ((1 : I) * p.1,(1 : I) * p.2) at t
    rwa [one_mul,one_mul] at t
  have ex : ∃ w : C(T₈,Up209), orient212 (w (0,0)) = false ∧
      ∀ p, upProj209 (w p) = proj209 ((f.comp chart221) p) := by
    cases b : orient212 (w₁ (0,0)) with
    | false => exact ⟨w₁,b,e⟩
    | true =>
      refine ⟨flip210.comp w₁,?_,e⟩
      change orient212 (flip210 (w₁ (0,0))) = false
      simp only [selectedV7212Flip,b,Bool.not_true]
  obtain ⟨w,b,a⟩ := ex
  have c (p : T₈) (h : p ∈ b₉) : w p = w (0,0) := by
    have d (u : C(I,T₈)) (k : ∀ t, u t ∈ b₉) (t s : I) : w (u t) = w (u s) := by
      apply selectedV7209UpCover.const_of_comp (w.comp u).continuous _ t s
      intro i j
      change upProj209 (w (u i)) = upProj209 (w (u j))
      rw [a,a,ContinuousMap.comp_apply,ContinuousMap.comp_apply,
        selectedV7221Pole (k i),selectedV7221Pole (k j)]
    have left (t : I) : w (0,t) = w (0,0) :=
      d ⟨fun s => (0,s),by fun_prop⟩ (fun _ => .inl (.inl rfl)) t 0
    have down (t : I) : w (t,0) = w (0,0) :=
      d ⟨fun s => (s,0),by fun_prop⟩ (fun _ => .inr (.inl rfl)) t 0
    obtain ⟨x,y⟩ := p
    rcases h with (rfl|rfl)|(rfl|rfl)
    · exact left y
    · exact (d ⟨fun s => (1,s),by fun_prop⟩ (fun _ => .inl (.inr rfl)) y 0).trans (down 1)
    · exact down x
    · exact (d ⟨fun s => (s,1),by fun_prop⟩ (fun _ => .inr (.inr rfl)) x 0).trans (left 1)
  have k (p q) (h : chart221 p = chart221 q) : w p = w q := by
    rcases selectedV7221Kernel h with rfl|⟨i,j⟩
    · rfl
    exact (c p i).trans (c q j).symm
  obtain ⟨v,t⟩ := selectedV7227Descend chart221 selectedV7221Surj w k
  refine ⟨v,?_,?_⟩
  · intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    rw [t]
    exact a p
  have h : ((0,0) : T₈) ∈ b₉ := .inl (.inl rfl)
  rw [← selectedV7221Pole h,t,b]

theorem selectedV7227Motion (f g : C(Shell220,X₀)) (hf : f pole220 = o₀)
    (h : (f.comp chart221).HomotopicRel (g.comp chart221) b₉) :
    ∃ H : Motion226, start226 H = f ∧ stop226 H = g ∧ ∀ s, H (s,pole220) = o₀ := by
  obtain ⟨H⟩ := h
  let U : C(I × T₈,X₀) := ⟨H,H.continuous⟩
  have wall (t : I) (p : T₈) (h : p ∈ b₉) : U (t,p) = o₀ := by
    have r := H.eq_fst t h
    change U (t,p) = f.comp chart221 p at r
    rw [ContinuousMap.comp_apply,selectedV7221Pole h,hf] at r
    exact r
  have k (a b : I × T₈) (h : cylinder221 a = cylinder221 b) : U a = U b := by
    obtain ⟨t,p⟩ := a
    obtain ⟨s,q⟩ := b
    change (t,chart221 p) = (s,chart221 q) at h
    obtain ⟨rfl,w⟩ := Prod.mk.inj h
    rcases selectedV7221Kernel w with rfl|⟨l,r⟩
    · rfl
    exact (wall t p l).trans (wall t q r).symm
  obtain ⟨F,f⟩ := selectedV7220Descend cylinder221 selectedV7221Cylinder U k
  refine ⟨F,?_,?_,?_⟩
  · apply ContinuousMap.ext
    intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    exact (f (0,p)).trans (H.apply_zero p)
  · apply ContinuousMap.ext
    intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    exact (f (1,p)).trans (H.apply_one p)
  intro t
  have h : ((0,0) : T₈) ∈ b₉ := .inl (.inl rfl)
  rw [← selectedV7221Pole h]
  exact (f (t,(0,0))).trans (wall t _ h)




theorem selectedV7227Join {f g : C(Shell220,X₀)} {v w : C(Shell220,Up209)}
    (a : based227 f v) (b : based227 g w) (hf : f pole220 = o₀)
    (r : (f.comp chart221).HomotopicRel (g.comp chart221) b₉) :
    connected227 (f,v) (g,w) := by
  obtain ⟨H,i,j,k⟩ := selectedV7227Motion f g hf r
  subst f
  subst g
  let cov := selectedV7209UpCover
  have e (q) : (proj209.comp H) (0,q) = upProj209 (v q) := (a.1 q).symm
  let V := cov.liftHomotopy (proj209.comp H) v e
  have d : follows227 H V := fun q => congrFun (cov.liftHomotopy_lifts _ _ e) q
  have u : begin227 V = v := ContinuousMap.ext (cov.liftHomotopy_zero _ _ e)
  have l (q) : upProj209 (finish227 V q) = upProj209 (w q) :=
    (d (1,q)).trans (b.1 q).symm
  have m : finish227 V pole220 = v pole220 := by
    have c : Continuous (fun t : I => V (t,pole220)) := by fun_prop
    have t := cov.const_of_comp c (by
      intro s t
      rw [d,d,k,k]) 1 0
    exact t.trans (cov.liftHomotopy_zero _ _ e pole220)
  have s : finish227 V pole220 = w pole220 := by
    rcases selectedV7212Sheets _ _ (l pole220) with t|t
    · exact t
    have y := congrArg orient212 t
    rw [m,a.2,selectedV7212Flip,b.2] at y
    contradiction
  have eq : (finish227 V).comp chart221 = w.comp chart221 := by
    apply DFunLike.coe_injective
    refine cov.eq_of_comp_eq ((finish227 V).comp chart221).continuous
      (w.comp chart221).continuous (funext fun x => l (chart221 x)) (0,0) ?_
    have t : ((0,0) : T₈) ∈ b₉ := .inl (.inl rfl)
    change finish227 V (chart221 (0,0)) = w (chart221 (0,0))
    rw [selectedV7221Pole t,s]
  refine ⟨H,V,d,Prod.ext rfl u,Prod.ext rfl ?_⟩
  apply ContinuousMap.ext
  intro q
  obtain ⟨p,rfl⟩ := selectedV7221Surj q
  exact DFunLike.congr_fun eq p

theorem selectedV7227Represent (a : Loop207 o₀) :
    ∃ f : Decor227, based227 f.1 f.2 ∧ f.1 pole220 = o₀ ∧ f.1.comp chart221 = eval207 a := by
  have k (p q) (h : chart221 p = chart221 q) : eval207 a p = eval207 a q := by
    rcases selectedV7221Kernel h with rfl|⟨i,j⟩
    · rfl
    exact (selectedV7207Wall a p i).trans (selectedV7207Wall a q j).symm
  obtain ⟨f,t⟩ := selectedV7220Descend chart221 selectedV7221Surj (eval207 a) k
  obtain ⟨v,b⟩ := selectedV7227Global f
  refine ⟨(f,v),b,?_,ContinuousMap.ext t⟩
  have h : ((0,0) : T₈) ∈ b₉ := .inl (.inl rfl)
  rw [← selectedV7221Pole h]
  exact (t (0,0)).trans (selectedV7207Wall a _ h)

def rep227 (u : M₂) : Decor227 := (selectedV7227Represent (rep207 u)).choose

theorem selectedV7227Matches : matches227 L x rep227 := by
  intro z
  obtain ⟨v,a⟩ := selectedV7227Global (boundary220 L x z)
  have b : based227 (rep227 (defect221 L x z)).1 (rep227 (defect221 L x z)).2 ∧
      (rep227 (defect221 L x z)).1 pole220 = o₀ ∧
      (rep227 (defect221 L x z)).1.comp chart221 = eval207 (rep207 (defect221 L x z)) :=
    (selectedV7227Represent _).choose_spec
  have c : ((rep227 (defect221 L x z)).1.comp chart221).HomotopicRel
      ((boundary220 L x z).comp chart221) b₉ := by
    rw [b.2.2]
    exact ((selectedV7221Class L x z (rep207 (defect221 L x z))).mp
      (selectedV7207Chosen _).symm).symm
  exact ⟨v,a.1,a.2,selectedV7227Join b.1 a b.2.1 c⟩

theorem selectedV7227Reduction (h : canSplit227 rep227) : bounds226 :=
  selectedV7227Exact.mp (fun P y => selectedV7227Assembly P y.val rep227 h
    (selectedV7227Matches P y.val))


def shrink227 (s : I) (x : T₈) : T₈ :=
  (Set.projIcc 0 1 zero_le_one (x.1.val + s.val * (19*x.1.val-15)),
   Set.projIcc 0 1 zero_le_one (x.2.val + s.val * (9*x.2.val-6)))

theorem selectedV7227Rim (s : I) (x : T₈) (h : x ∈ b₉) : shrink227 s x ∈ b₉ := by
  have t := s.property.1
  rcases h with (a|a)|(a|a)
  · left; left
    apply Subtype.ext
    change max 0 (min 1 (x.1.val + s.val * (19*x.1.val-15))) = (0 : ℝ)
    rw [a]
    exact max_eq_left (min_le_of_right_le (by change (0:ℝ) + s.val * (19*0-15) ≤ 0; linarith))
  · left; right
    apply Subtype.ext
    change max 0 (min 1 (x.1.val + s.val * (19*x.1.val-15))) = (1 : ℝ)
    rw [a,min_eq_left (by change (1:ℝ) ≤ 1 + s.val * (19*1-15); linarith),max_eq_right zero_le_one]
  · right; left
    apply Subtype.ext
    change max 0 (min 1 (x.2.val + s.val * (9*x.2.val-6))) = (0 : ℝ)
    rw [a]
    exact max_eq_left (min_le_of_right_le (by change (0:ℝ) + s.val * (9*0-6) ≤ 0; linarith))
  · right; right
    apply Subtype.ext
    change max 0 (min 1 (x.2.val + s.val * (9*x.2.val-6))) = (1 : ℝ)
    rw [a,min_eq_left (by change (1:ℝ) ≤ 1 + s.val * (9*1-6); linarith),max_eq_right zero_le_one]

theorem selectedV7227Shrink (a : Loop207 o₀) :
    ∃ b : Loop207 o₀, class207 b = class207 a ∧
      ∀ x, eval207 b x = eval207 a (shrink227 1 x) := by
  have c : Continuous (fun u : I × T₈ => shrink227 u.1 u.2) := by unfold shrink227; fun_prop
  let f : C(T₈,T₈) := ⟨shrink227 1,c.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨b,e⟩ := selectedV7207Represent ((eval207 a).comp f)
    (fun x h => selectedV7207Wall a _ (selectedV7227Rim 1 x h))
  refine ⟨b,?_,fun x => DFunLike.congr_fun e x⟩
  symm
  rw [selectedV7207Class,e]
  refine ⟨{ toFun := fun u => eval207 a (shrink227 u.1 u.2)
            continuous_toFun := (eval207 a).continuous.comp c
            map_zero_left := ?_
            map_one_left := fun _ => rfl
            prop' := ?_ }⟩
  · intro x
    have q : shrink227 0 x = x := by
      apply Prod.ext <;> apply Subtype.ext
      · change max 0 (min 1 (x.1.val + (0:ℝ) * (19*x.1.val-15))) = x.1.val
        rw [zero_mul,add_zero,min_eq_right x.1.property.2,max_eq_right x.1.property.1]
      change max 0 (min 1 (x.2.val + (0:ℝ) * (9*x.2.val-6))) = x.2.val
      rw [zero_mul,add_zero,min_eq_right x.2.property.2,max_eq_right x.2.property.1]
    exact congrArg (eval207 a) q
  intro s x h
  exact (selectedV7207Wall a _ (selectedV7227Rim s x h)).trans (selectedV7207Wall a x h).symm

theorem selectedV7227Box (x : T₈) (h : 1/2 < x.1.val)
    (e : shrink227 1 (last207 x) ∉ b₉) :
    (∀ i, 0 < weight220 (chart221 x).val (.inl i)) ∧
    0 < weight220 (chart221 x).val (.inr 0) := by
  have k (y : ℝ) (a : Set.projIcc 0 1 zero_le_one y ≠ (0 : I))
      (b : Set.projIcc 0 1 zero_le_one y ≠ (1 : I)) : 0 < y ∧ y < 1 := by
    constructor
    · by_contra! j
      exact a (Subtype.ext (max_eq_left (min_le_of_right_le j)))
    by_contra! j
    apply b
    apply Subtype.ext
    change max 0 (min 1 y) = (1 : ℝ)
    rw [min_eq_left j,max_eq_right zero_le_one]
  have u := k ((last207 x).1.val + 1 * (19*(last207 x).1.val-15))
    (fun a => e (.inl (.inl a))) (fun b => e (.inl (.inr b)))
  have v := k (x.2.val + 1 * (9*x.2.val-6))
    (fun a => e (.inr (.inl a))) (fun b => e (.inr (.inr b)))
  have j : (last207 x).1.val = 2*x.1.val-1 := by
    change max 0 (min 1 (2*x.1.val-1)) = _
    rw [min_eq_right (by linarith [x.1.property.2]),max_eq_right (by linarith)]
  rw [j] at u
  have a : 3/4 < line221 x.1 ∧ line221 x.1 < 4/5 := by unfold line221; constructor <;> linarith
  have b : 1/5 < line221 x.2 ∧ line221 x.2 < 2/5 := by unfold line221; constructor <;> linarith
  have r : radius221 x = line221 x.1 := by
    unfold radius221
    rw [abs_of_pos (by linarith : 0 < line221 x.1),abs_of_pos (by linarith : 0 < line221 x.2),
      max_eq_left (by linarith)]
  have t : 0 < factor221 (radius221 x) ∧ factor221 (radius221 x) < 1 := by
    unfold factor221
    rw [r,max_eq_left (by linarith)]
    exact ⟨div_pos (by linarith) (by linarith),(div_lt_one (by linarith)).mpr (by linarith)⟩
  have d : 0 < (dir221 x).1 ∧ (dir221 x).1 < 4/5 ∧ 0 < (dir221 x).2.1 ∧
      (dir221 x).2.1 < 2/5 ∧ (dir221 x).2.2 < -(1/2) := by
    change 0 < factor221 (radius221 x) * line221 x.1 ∧
      factor221 (radius221 x) * line221 x.1 < 4/5 ∧ 0 < factor221 (radius221 x) * line221 x.2 ∧
      factor221 (radius221 x) * line221 x.2 < 2/5 ∧ 1-2*radius221 x < -(1/2)
    have d1 := mul_pos t.1 (show 0 < line221 x.1 by linarith)
    have d2 := mul_pos t.1 (show 0 < line221 x.2 by linarith)
    refine ⟨d1,?_,d2,?_,by linarith⟩ <;> nlinarith
  have g : -(dir221 x).2.2 ≤ gain221 (dir221 x) := (selectedV7221Max _).1 (.inr 1)
  have pos (i : Index220) (w : (dir221 x).2.2 < raw221 (dir221 x) i) :
      0 < weight220 (chart221 x).val i := by
    change 0 < weight220 (point221 x) i
    rw [selectedV7221Weight,mass221]
    have z : -1 < raw221 (dir221 x) i / gain221 (dir221 x) :=
      (lt_div_iff₀ (selectedV7221Pos _ (selectedV7221Unit x))).mpr (by linarith)
    linarith
  constructor
  · intro i
    apply pos
    fin_cases i
    · change _ < -((dir221 x).1+(dir221 x).2.2)-((dir221 x).2.1+(dir221 x).2.2)
      linarith
    · change _ < (dir221 x).1+(dir221 x).2.2
      linarith
    change _ < (dir221 x).2.1+(dir221 x).2.2
    linarith
  apply pos
  change _ < -(dir221 x).2.2
  linarith


def outside227 (q : Shell220) :=
  weight220 q.val (.inr 0) = 0 ∨ ∃ i, weight220 q.val (.inl i) = 0

theorem selectedV7227Outside (i : Fin 3) (f g : J n →o J 1) (y : S₆ n) :
    outside227 (wall226 i f g y) :=
  Or.inr ⟨i,mul_eq_zero_of_right _ (selectedV7220Face i (M₆ f y)).1⟩

theorem selectedV7227Top (y : S₆ 2) : outside227 (high226 y) := by
  left
  change 2 * (V₆ 1 : S₆ 1).val 0 = 0
  exact mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (0 : Fin 2) ≠ 1) (1 : ℝ))

theorem selectedV7227Bottom (x : T₈) (y : S₆ 2) (a : chart221 x = low226 y)
    (h : x.1.val ≤ 1/2) : first207 x ∈ b₉ := by
  by_cases w : x ∈ b₉
  · rcases w with (r|r)|r
    · exact .inl (.inl (by norm_num [first207,r]))
    · rw [r] at h
      norm_num at h
    exact .inr r
  have t := (selectedV7221Radius x).1.lt_of_ne (mt (selectedV7221Radius x).2.mp w)
  have f : 0 < factor221 (radius221 x) :=
    div_pos (by linarith) (lt_of_lt_of_le (by linarith : 0 < 1-radius221 x) (le_max_right _ _))
  have k := congrArg Prod.fst (selectedV7221Recover x)
  rw [a] at k
  have b : weight220 (low226 y).val (.inr 1) = 0 :=
    mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ))
  change gain221 (dir221 x) * (weight220 (low226 y).val (.inl 1) -
    weight220 (low226 y).val (.inr 1)) = factor221 (radius221 x) * line221 x.1 at k
  rw [b,sub_zero] at k
  have p : 0 ≤ factor221 (radius221 x) * line221 x.1 :=
    by rw [← k]; exact mul_nonneg (selectedV7221Pos _ (selectedV7221Unit x)).le (selectedV7220Positive _ _)
  have u : 0 ≤ line221 x.1 := by nlinarith
  unfold line221 at u
  have j : x.1.val = 1/2 := by linarith
  exact .inl (.inr (by norm_num [first207,j]))


def agrees227 (f k : Decor227) := ∀ q, outside227 q → f.1 q = k.1 q

theorem selectedV7227Label (f k : Decor227)
    (a : based227 f.1 f.2) (b : based227 k.1 k.2) (h : agrees227 f k)
    (u v : Fin 2 →o Fin 2) (s : u 0 = 0) (t : v 0 = 0) :
    orient212 (f.2 (wall226 2 u v (V₆ 1))) = orient212 (k.2 (wall226 2 u v (V₆ 1))) := by
  have r : wall226 2 u v (V₆ 0) = low226 (V₆ 0) := by
    apply Subtype.ext
    change (D₀ 2 (M₆ u (V₆ 0)),M₆ v (V₆ 0)) = _
    rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,s,t]
    exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (0 : Fin 2)) rfl
  rw [selectedV7227Edge f a.1 _ (by rw [r]; exact a.2),
    selectedV7227Edge k b.1 _ (by rw [r]; exact b.2)]
  have e : f.1.comp (wall226 2 u v) = k.1.comp (wall226 2 u v) :=
    ContinuousMap.ext fun y => h _ (selectedV7227Outside 2 u v y)
  rw [obs226,obs226,e]

theorem selectedV7227Entry (f k : Decor227) (p : Patch226 2)
    (h : ∀ y, f.1 (p y) = k.1 (p y))
    (a : orient212 (f.2 (p (V₆ 0))) = orient212 (k.2 (p (V₆ 0)))) :
    entry227 f p = entry227 k p := by
  have e : f.1.comp p = k.1.comp p := ContinuousMap.ext h
  unfold entry227 obs226
  rw [e,a]

theorem selectedV7227Away (f k : Decor227)
    (a : based227 f.1 f.2) (b : based227 k.1 k.2) (h : agrees227 f k) :
    entry227 f high226 = entry227 k high226 ∧
    ∀ (i : Fin 3) (u v : Fin 3 →o Fin 2), u 0 = 0 → v 0 = 0 →
      entry227 f (wall226 i u v) = entry227 k (wall226 i u v) := by
  have j : wall226 2 p1_01 p1_00 (V₆ 1) = low226 (V₆ 1) := by
    rw [selectedV7226LowEdge]
    exact congrArg low226 (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (1 : Fin 2))
  have m : wall226 2 p1_00 p1_01 (V₆ 1) = high226 (V₆ 0) := by
    apply Subtype.ext
    change (D₀ 2 (M₆ p1_00 (V₆ 1)),M₆ p1_01 (V₆ 1)) = _
    rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex]
    exact Prod.ext (_root_.stdSimplex.map_vertex (δ₆ (2 : Fin 3)).toOrderHom (0 : Fin 2)) rfl
  constructor
  · apply selectedV7227Entry f k high226 (fun y => h _ (selectedV7227Top y))
    rw [← m]
    exact selectedV7227Label f k a b h _ _ rfl rfl
  intro i u v s t
  apply selectedV7227Entry f k _ (fun y => h _ (selectedV7227Outside i u v y))
  rw [selectedV7227WallStart i u v s t]
  have l := selectedV7227Label f k a b h p1_01 p1_00 rfl rfl
  rw [j] at l
  fin_cases i
  · exact l
  · exact a.2.trans b.2.symm
  exact a.2.trans b.2.symm

def models227 (f : Decor227) (a : Loop207 o₀) :=
  based227 f.1 f.2 ∧ f.1 pole220 = o₀ ∧ f.1.comp chart221 = eval207 a

theorem selectedV7227Related {f : Decor227} {a : Loop207 o₀} (h : models227 f a)
    {u : M₂} (e : class207 a = u) : connected227 (rep227 u) f := by
  have b : models227 (rep227 u) (rep207 u) := (selectedV7227Represent (rep207 u)).choose_spec
  have c : ((rep227 u).1.comp chart221).HomotopicRel (f.1.comp chart221) b₉ := by
    rw [b.2.2,h.2.2,← selectedV7207Class,selectedV7207Chosen,e]
  exact selectedV7227Join b.1 h.1 b.2.1 c

theorem selectedV7227Left {f k : Decor227} {a b c : Loop207 o₀}
    (u : models227 f (a.trans c)) (v : models227 k (b.trans c)) :
    entry227 f low226 = entry227 k low226 := by
  apply selectedV7227Entry f k low226 _ (u.1.2.trans v.1.2.symm)
  intro y
  obtain ⟨p,r⟩ := selectedV7221Surj (low226 y)
  rw [← r]
  change (f.1.comp chart221) p = (k.1.comp chart221) p
  rw [u.2.2,v.2.2,
    selectedV7207Join,selectedV7207Join]
  split
  · rename_i t
    have h := selectedV7227Bottom p y r t
    rw [selectedV7207Wall _ _ h,selectedV7207Wall _ _ h]
  rfl

theorem selectedV7227Right {f k : Decor227} {a b c : Loop207 o₀}
    (u : models227 f (a.trans b)) (v : models227 k (a.trans (Path.refl GenLoop.const)))
    (e : ∀ x, eval207 b x = eval207 c (shrink227 1 x)) : agrees227 f k := by
  intro q h
  obtain ⟨p,rfl⟩ := selectedV7221Surj q
  change (f.1.comp chart221) p = (k.1.comp chart221) p
  rw [u.2.2,v.2.2,selectedV7207Join,selectedV7207Join]
  split
  · rfl
  rename_i t
  have w : shrink227 1 (last207 p) ∈ b₉ := by
    by_contra d
    obtain ⟨m,n⟩ := selectedV7227Box p (lt_of_not_ge t) d
    rcases h with l|⟨i,l⟩
    · exact n.ne' l
    exact (m i).ne' l
  rw [e,selectedV7207Wall c _ w]
  rfl

set_option maxHeartbeats 3200000 in
theorem selectedV7227SplitMaps : canSplit227 rep227 := by
  intro α β
  let a := rep207 α
  let o : Loop207 o₀ := Path.refl GenLoop.const
  obtain ⟨b,hb,e⟩ := selectedV7227Shrink (rep207 β)
  have x : class207 a = α := selectedV7207Chosen _
  have y : class207 b = β := hb.trans (selectedV7207Chosen _)
  have z : class207 o = 0 := selectedV7221Constant
  obtain ⟨G,g⟩ : ∃ f, models227 f (a.trans b) := selectedV7227Represent _
  obtain ⟨F,f⟩ : ∃ f, models227 f (a.trans o) := selectedV7227Represent _
  obtain ⟨K,k⟩ : ∃ f, models227 f (o.trans b) := selectedV7227Represent _
  obtain ⟨O,t⟩ : ∃ f, models227 f (o.trans o) := selectedV7227Represent _
  refine ⟨G,F,K,O,selectedV7227Related g (by rw [selectedV7207Sum,x,y]),
    selectedV7227Related f (by rw [selectedV7207Sum,x,z,add_zero]),
    selectedV7227Related k (by rw [selectedV7207Sum,z,y,zero_add]),
    selectedV7227Related t (by rw [selectedV7207Sum,z,zero_add]),?_⟩
  have l := selectedV7227Away G F g.1 f.1 (selectedV7227Right g f e)
  have r := selectedV7227Away K O k.1 t.1 (selectedV7227Right k t e)
  exact ⟨Or.inr ⟨selectedV7227Left g k,selectedV7227Left f t⟩,Or.inl ⟨l.1,r.1⟩,
    fun i => Or.inl ⟨l.2 i _ _ rfl rfl,r.2 i _ _ rfl rfl⟩,
    fun i => Or.inl ⟨l.2 i _ _ rfl rfl,r.2 i _ _ rfl rfl⟩⟩

theorem selectedV7227Unconditional : bounded226 L x :=
  selectedV7227Bound L x (selectedV7227Assembly L x rep227 selectedV7227SplitMaps
    (selectedV7227Matches L x))

theorem selectedV7227Step :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ z, wind221 L x (z+1) = wind221 L x z + s :=
  selectedV7223Unit L x (selectedV7226Bound L x (selectedV7227Unconditional L x))

theorem selectedV7227Sphere :
    ∃ s : ℤ, (s = 1 ∨ s = -1) ∧ ∀ z,
      (eval207 (jump221 L x z)).HomotopicRel (eval207 (w₀ s)) b₉ :=
  selectedV7226Jump L x (selectedV7227Unconditional L x)

theorem selectedV7227Two : faces217 scheme217 1 :=
  selectedV7226Skeletal (selectedV7227Reduction selectedV7227SplitMaps)

theorem selectedV7227Classification (t : tail221) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  selectedV7226Full (selectedV7227Reduction selectedV7227SplitMaps) t

section Radial227
variable (d : ℕ)
def width227 (j : ℕ) : ℝ := (j : ℝ) + 1
theorem selectedV7227Width (j : ℕ) : 0 < width227 j := by unfold width227; positivity
theorem selectedV7227Total (j : ℕ) (c : ℝ) : (∑ _i : Fin (j+1), c) = width227 j * c := by
  simp [width227]
abbrev PrismRadial227 := S₆ d × S₆ 1
abbrev IndexRadial227 := Fin (d+1) ⊕ Fin 2
def weightRadial227 (p : (PrismRadial227 d)) : (IndexRadial227 d) → ℝ :=
  Sum.elim (fun i => width227 d * p.1.val i) (fun j => 2 * p.2.val j)
def shellRadial227 : Set (PrismRadial227 d) := {p | ∃ i, (weightRadial227 d) p i = 0}
abbrev ShellRadial227 := ↥(shellRadial227 d)

theorem selectedV7227RadialPoint (p q : (PrismRadial227 d)) (h : ∀ i, (weightRadial227 d) p i = (weightRadial227 d) q i) :
    p = q := by
  apply Prod.ext
  · apply Subtype.ext
    funext i
    have e := h (.inl i)
    change width227 d * p.1.val i = width227 d * q.1.val i at e
    exact mul_left_cancel₀ (selectedV7227Width d).ne' e
  apply Subtype.ext
  funext i
  have e := h (.inr i)
  change 2 * p.2.val i = 2 * q.2.val i at e
  linarith

theorem selectedV7227RadialPositive (p : (PrismRadial227 d)) (i : (IndexRadial227 d)) : 0 ≤ (weightRadial227 d) p i := by
  cases i with
  | inl i => exact mul_nonneg (selectedV7227Width d).le (p.1.property.1 i)
  | inr i => exact mul_nonneg (by norm_num) (p.2.property.1 i)

theorem selectedV7227RadialClosed : IsClosed (shellRadial227 d) := by
  have c (i : (IndexRadial227 d)) : Continuous (fun p : (PrismRadial227 d) => (weightRadial227 d) p i) := by
    cases i with
    | inl i => exact continuous_const.mul ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_fst))
    | inr i => exact continuous_const.mul ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_snd))
  rw [show (shellRadial227 d) = ⋃ i : (IndexRadial227 d), setOf (fun p : (PrismRadial227 d) => (weightRadial227 d) p i = 0) by
    ext p; simp [shellRadial227]]
  exact isClosed_iUnion_of_finite (fun i => isClosed_eq (c i) continuous_const)

local instance : CompactSpace (ShellRadial227 d) := isCompact_iff_compactSpace.mp
  (selectedV7227RadialClosed d).isCompact

def rayRadial227 (p : (PrismRadial227 d)) (t : I) : (PrismRadial227 d) :=
  (⟨fun i => (1-t.val)/width227 d + t.val*p.1.val i,by
      constructor
      · intro i
        exact add_nonneg (div_nonneg (sub_nonneg.mpr t.property.2) (selectedV7227Width d).le)
          (mul_nonneg t.property.1 (p.1.property.1 i))
      have h := p.1.property.2
      rw [Finset.sum_add_distrib,← Finset.mul_sum,h,selectedV7227Total d,mul_div_cancel₀ _ (selectedV7227Width d).ne']
      ring⟩,
   ⟨fun i => (1-t.val)/2 + t.val*p.2.val i,by
      constructor
      · intro i
        exact add_nonneg (div_nonneg (sub_nonneg.mpr t.property.2) (by norm_num))
          (mul_nonneg t.property.1 (p.2.property.1 i))
      have h := p.2.property.2
      rw [Fin.sum_univ_two] at h ⊢
      linarith [congrArg (fun a : ℝ => t.val*a) h]⟩)

def coneRadial227 : C(I × (ShellRadial227 d),(PrismRadial227 d)) :=
  ⟨fun u => (rayRadial227 d) u.2.val u.1,by
    unfold rayRadial227
    apply Continuous.prodMk
    · apply Continuous.subtype_mk
      apply continuous_pi
      intro i
      exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).div_const _).add
        ((continuous_subtype_val.comp continuous_fst).mul ((continuous_apply i).comp
          (continuous_subtype_val.comp (continuous_fst.comp (continuous_subtype_val.comp continuous_snd)))))
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).div_const _).add
      ((continuous_subtype_val.comp continuous_fst).mul ((continuous_apply i).comp
        (continuous_subtype_val.comp (continuous_snd.comp (continuous_subtype_val.comp continuous_snd)))))⟩

theorem selectedV7227RadialRay (p : (ShellRadial227 d)) (t : I) (i : (IndexRadial227 d)) :
    (weightRadial227 d) ((coneRadial227 d) (t,p)) i = 1-t.val+t.val*(weightRadial227 d) p.val i := by
  cases i <;> simp only [weightRadial227,coneRadial227,ContinuousMap.coe_mk,rayRadial227,Sum.elim_inl,Sum.elim_inr]
  · rw [mul_add,mul_div_cancel₀ _ (selectedV7227Width d).ne']
    ring
  ring

theorem selectedV7227RadialEnd (p : (ShellRadial227 d)) : (coneRadial227 d) (1,p) = p.val := by
  apply (selectedV7227RadialPoint d)
  intro i
  rw [(selectedV7227RadialRay d)]
  simp

theorem selectedV7227RadialStart (p q : (ShellRadial227 d)) : (coneRadial227 d) (0,p) = (coneRadial227 d) (0,q) := by
  apply (selectedV7227RadialPoint d)
  intro i
  rw [(selectedV7227RadialRay d),(selectedV7227RadialRay d)]
  simp

theorem selectedV7227RadialOrder {p q : (ShellRadial227 d)} {t s : I} (h : (coneRadial227 d) (t,p) = (coneRadial227 d) (s,q)) :
    t ≤ s := by
  obtain ⟨i,e⟩ := p.property
  have a := congrArg (fun u => (weightRadial227 d) u i) h
  change (weightRadial227 d) ((coneRadial227 d) (t,p)) i = (weightRadial227 d) ((coneRadial227 d) (s,q)) i at a
  rw [(selectedV7227RadialRay d),(selectedV7227RadialRay d),e] at a
  change t.val ≤ s.val
  linarith [mul_nonneg s.property.1 ((selectedV7227RadialPositive d) q.val i)]

theorem selectedV7227RadialFibres {a b : I × (ShellRadial227 d)} (h : (coneRadial227 d) a = (coneRadial227 d) b) :
    a = b ∨ (a.1 = 0 ∧ b.1 = 0) := by
  obtain ⟨t,p⟩ := a
  obtain ⟨s,q⟩ := b
  have e := le_antisymm ((selectedV7227RadialOrder d) h) ((selectedV7227RadialOrder d) h.symm)
  subst s
  by_cases ht : t = 0
  · exact .inr ⟨ht,ht⟩
  left
  refine Prod.ext rfl (Subtype.ext ((selectedV7227RadialPoint d) p.val q.val ?_))
  intro i
  have k := congrArg (fun u => (weightRadial227 d) u i) h
  change (weightRadial227 d) ((coneRadial227 d) (t,p)) i = (weightRadial227 d) ((coneRadial227 d) (t,q)) i at k
  rw [(selectedV7227RadialRay d),(selectedV7227RadialRay d)] at k
  exact mul_left_cancel₀ (show t.val ≠ 0 from fun w => ht (Subtype.ext w)) (add_left_cancel k)


theorem selectedV7227RadialTip : Nonempty (ShellRadial227 d) :=
  ⟨⟨(V₆ 0,V₆ 0),Sum.inr 1,by
    change 2 * (V₆ 0 : S₆ 1).val 1 = 0
    rw [show (V₆ 0 : S₆ 1).val 1 = 0 from Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ),mul_zero]⟩⟩

theorem selectedV7227RadialOnto : Function.Surjective (coneRadial227 d) := by
  intro p
  obtain ⟨i,_,hi⟩ := Finset.exists_min_image Finset.univ ((weightRadial227 d) p) Finset.univ_nonempty
  let m := (weightRadial227 d) p i
  have low (j : Fin (d+1)) : m ≤ width227 d * p.1.val j := hi (.inl j) (Finset.mem_univ _)
  have up (j : Fin 2) : m ≤ 2 * p.2.val j := hi (.inr j) (Finset.mem_univ _)
  have a := p.1.property.2
  have b := p.2.property.2
  have wd := selectedV7227Width d
  rw [Fin.sum_univ_two] at b
  have hm : m ≤ 1 := by linarith [up 0,up 1]
  rcases hm.eq_or_lt with e|e
  · obtain ⟨q⟩ := (selectedV7227RadialTip d)
    refine ⟨(0,q),(selectedV7227RadialPoint d) _ _ ?_⟩
    intro j
    rw [(selectedV7227RadialRay d)]
    simp only [show (0 : I).val = 0 from rfl,sub_zero,zero_mul,add_zero]
    cases j with
    | inl j =>
      change 1 = width227 d * p.1.val j
      have zero : ∑ k, (width227 d * p.1.val k - 1) = 0 := by
        rw [Finset.sum_sub_distrib,← Finset.mul_sum,a,selectedV7227Total d]
        ring
      have z := (Finset.sum_eq_zero_iff_of_nonneg (s := Finset.univ) (fun k _ =>
        sub_nonneg.mpr (show (1:ℝ) ≤ width227 d * p.1.val k by rw [← e]; exact low k))).mp zero j
        (Finset.mem_univ j)
      exact (sub_eq_zero.mp z).symm
    | inr j =>
      change 1 = 2 * p.2.val j
      fin_cases j <;> norm_num <;> linarith [up 0,up 1]
  have gap : 0 < 1-m := sub_pos.mpr e
  let t : I := ⟨1-m,gap.le,sub_le_self _ ((selectedV7227RadialPositive d) p i)⟩
  let q : (PrismRadial227 d) :=
    (⟨fun j => (p.1.val j - m/width227 d)/(1-m),by
        constructor
        · exact fun j => div_nonneg (sub_nonneg.mpr ((div_le_iff₀' wd).mpr (low j))) gap.le
        rw [← Finset.sum_div,Finset.sum_sub_distrib,a,selectedV7227Total d,mul_div_cancel₀ _ wd.ne',div_self gap.ne']⟩,
     ⟨fun j => (p.2.val j - m/2)/(1-m),by
        constructor
        · exact fun j => div_nonneg (by linarith [up j]) gap.le
        rw [Fin.sum_univ_two,← add_div,div_eq_iff gap.ne']
        linarith⟩)
  have eqn (j : (IndexRadial227 d)) : t.val * (weightRadial227 d) q j = (weightRadial227 d) p j - m := by
    cases j with
    | inl j =>
      change (1-m)*(width227 d*((p.1.val j - m/width227 d)/(1-m))) = width227 d*p.1.val j - m
      rw [mul_left_comm,mul_div_cancel₀ _ gap.ne',mul_sub,mul_div_cancel₀ _ wd.ne']
    | inr j =>
      change (1-m)*(2*((p.2.val j - m/2)/(1-m))) = 2*p.2.val j - m
      rw [mul_left_comm,mul_div_cancel₀ _ gap.ne']
      ring
  have w : (weightRadial227 d) q i = 0 :=
    (mul_eq_zero.mp ((eqn i).trans (sub_self m))).resolve_left gap.ne'
  refine ⟨(t,⟨q,i,w⟩),(selectedV7227RadialPoint d) _ _ ?_⟩
  intro j
  rw [(selectedV7227RadialRay d)]
  change 1-(1-m)+t.val*(weightRadial227 d) q j = _
  rw [eqn]
  ring

def nullRadial227 (g : C((ShellRadial227 d),X₀)) : Prop :=
  ∃ H : C(I × (ShellRadial227 d),X₀), (∀ p q, H (0,p) = H (0,q)) ∧ ∀ p, H (1,p) = g p

theorem selectedV7227RadialCone (g : C((ShellRadial227 d),X₀)) :
    (nullRadial227 d) g ↔ ∃ F : C((PrismRadial227 d),X₀), ∀ p : (ShellRadial227 d), F p.val = g p := by
  constructor
  · rintro ⟨H,a,b⟩
    obtain ⟨F,h⟩ := selectedV7220Descend (coneRadial227 d) (selectedV7227RadialOnto d) H (by
      rintro ⟨t,p⟩ ⟨s,q⟩ e
      rcases (selectedV7227RadialFibres d) e with k|⟨u,v⟩
      · exact congrArg H k
      change t = 0 at u
      change s = 0 at v
      subst t
      subst s
      exact a p q)
    refine ⟨F,fun p => ?_⟩
    exact (congrArg F ((selectedV7227RadialEnd d) p).symm).trans ((h (1,p)).trans (b p))
  rintro ⟨F,h⟩
  exact ⟨F.comp (coneRadial227 d),fun p q => congrArg F ((selectedV7227RadialStart d) p q),
    fun p => (congrArg F ((selectedV7227RadialEnd d) p)).trans (h p)⟩


end Radial227

theorem selectedV7227Next (M : Layer219) :
    ∃ P : Layer217 scheme217 3, ∀ {m} (u : Y₇ _⦋m⦌) (a : rank217 u < 2),
      P.val u (Nat.lt_succ_of_lt a) = M.val u a :=
  selectedV7217Step scheme217 M (selectedV7217Faces scheme217 selectedV7227Two)

def bottom227 (p : S₆ n) : ShellRadial227 n :=
  ⟨(p,V₆ 0),.inr 1,mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ))⟩
def top227 (p : S₆ n) : ShellRadial227 n :=
  ⟨(p,V₆ 1),.inr 0,mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (0 : Fin 2) ≠ 1) (1 : ℝ))⟩

def lateral227 (r : Fin (n+2)) (p : S₆ n × S₆ 1) : ShellRadial227 (n+1) :=
  ⟨(M₆ (δ₆ r).toOrderHom p.1,p.2),.inl r,by
    apply mul_eq_zero_of_right
    change FunOnFinite.linearMap ℝ ℝ (δ₆ r).toOrderHom p.1.val r = 0
    rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
    apply Finset.sum_eq_zero
    intro j _
    exact if_neg (Fin.succAbove_ne r j)⟩

def nullFaces227 := ∀ (m : ℕ) (_hm : 2 ≤ m) (P : Layer217 scheme217 (m+1))
    (y : (Y₇).nonDegenerate (m+1)) (q : D₆ (m+1)),
    (∀ r : Fin (m+2), (N₆).map (δ₆ r).op q = side222 P y.val r) →
    ∃ g : C(ShellRadial227 (m+1),X₀), nullRadial227 (m+1) g ∧
      (∀ p, g (bottom227 p) = R₉ N₆ q p) ∧
      (∀ p, g (top227 p) = geo213 y.val p) ∧
      ∀ (r : Fin (m+2)) (p : S₆ m × S₆ 1), g (lateral227 r p) =
        (show Data217 m from P.val ((Y₇).map (δ₆ r).op y.val)
          (Nat.lt_succ_of_le (selectedV7217Rank _))).2 p

theorem selectedV7227Null : nullFaces227 ↔ extend223 := by
  constructor
  · intro h m a P y q e
    obtain ⟨g,k,l,t,s⟩ := h m a P y q e
    obtain ⟨F,b⟩ := (selectedV7227RadialCone _ g).mp k
    exact ⟨F,⟨fun p => (b (bottom227 p)).trans (l p),fun p => (b (top227 p)).trans (t p)⟩,
      fun r => ContinuousMap.ext fun p => (b (lateral227 r p)).trans (s r p)⟩
  intro h m a P y q e
  obtain ⟨F,b,c⟩ := h m a P y q e
  let g : C(ShellRadial227 (m+1),X₀) := ⟨fun p => F p.val,F.continuous.comp continuous_subtype_val⟩
  exact ⟨g,(selectedV7227RadialCone _ g).mpr ⟨F,fun _ => rfl⟩,
    b.1,b.2,fun r p => DFunLike.congr_fun (c r) p⟩

theorem selectedV7227Remaining : nullFaces227 ↔ tail221 :=
  selectedV7227Null.trans selectedV7226Tail

theorem selectedV7227Complete (h : nullFaces227) :
    right214 decoder215 ∧ ∀ {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f),
      Function.Bijective (invariant214 decoder215 s) :=
  selectedV7227Classification (selectedV7227Remaining.mp h)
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
#print axioms selectedV7227Edge
#print axioms selectedV7227WallStart
#print axioms selectedV7227Wall
#print axioms selectedV7227Surface
#print axioms selectedV7227Pinch
#print axioms selectedV7227Run
#print axioms selectedV7227Side
#print axioms selectedV7227Cancellation
#print axioms selectedV7227Along
#print axioms selectedV7227Across
#print axioms selectedV7227Strip
#print axioms selectedV7227Invariant
#print axioms selectedV7227Jump
#print axioms selectedV7227Connect
#print axioms selectedV7227Add
#print axioms selectedV7227Match
#print axioms selectedV7227Assembly
#print axioms selectedV7227Skeletal
#print axioms selectedV7227Descend
#print axioms selectedV7227Global
#print axioms selectedV7227Motion
#print axioms selectedV7227Join
#print axioms selectedV7227Represent
#print axioms selectedV7227Matches
#print axioms selectedV7227Reduction
#print axioms selectedV7227Rim
#print axioms selectedV7227Shrink
#print axioms selectedV7227Box
#print axioms selectedV7227Outside
#print axioms selectedV7227Top
#print axioms selectedV7227Bottom
#print axioms selectedV7227Label
#print axioms selectedV7227Entry
#print axioms selectedV7227Away
#print axioms selectedV7227Related
#print axioms selectedV7227Left
#print axioms selectedV7227Right
#print axioms selectedV7227SplitMaps
#print axioms selectedV7227Unconditional
#print axioms selectedV7227Step
#print axioms selectedV7227Sphere
#print axioms selectedV7227Two
#print axioms selectedV7227Classification
#print axioms selectedV7227Width
#print axioms selectedV7227Total
#print axioms selectedV7227RadialPoint
#print axioms selectedV7227RadialPositive
#print axioms selectedV7227RadialClosed
#print axioms selectedV7227RadialRay
#print axioms selectedV7227RadialEnd
#print axioms selectedV7227RadialStart
#print axioms selectedV7227RadialOrder
#print axioms selectedV7227RadialFibres
#print axioms selectedV7227RadialTip
#print axioms selectedV7227RadialOnto
#print axioms selectedV7227RadialCone
#print axioms selectedV7227Next
#print axioms selectedV7227Null
#print axioms selectedV7227Remaining
#print axioms selectedV7227Complete
end
end KUOS.Architecture.QiC60KanV7227
