import KUOS.Architecture.QiC60KanV7_218

/-! Integral triangle choices over prescribed singular edge films.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7219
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
set_option maxHeartbeats 1000000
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

def interval219 : Path (V₆ 0 : S₆ 1) (V₆ 1) where
  toFun := (J₈).symm
  continuous_toFun := (J₈).symm.continuous
  source' := by rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
  target' := by rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]

def line219 (q : D₆ 1) : Path o₀ o₀ :=
  path218 (R₉ N₆ q) (selectedV7133Vertex q 0) (selectedV7133Vertex q 1)

theorem selectedV7219Line (q : D₆ 1) :
    (line219 q).Homotopic (g₀ (par₆ (q.val.1 0 1))) := by
  let f := selectedV7124Pointed q (selectedV7124Loop q).1
  have e : selectedV7124Read f.map = q :=
    (SSet.yonedaEquiv (X := N₆) (n := ⦋1⦌)).apply_symm_apply _
  have k : selectedV7124Edge f = q.val.1 0 1 := by
    unfold selectedV7124Edge
    rw [e]
  rw [← k]
  refine selectedV7132Replace (R₉ N₆ q) interval219 interval219 _ f (fun _ => rfl) ?_
  intro t
  change R₉ N₆ q ((J₈).symm t) = R₉ N₆ (selectedV7124Read f.map) ((J₈).symm t)
  rw [e]

/-- Read the two broken paths of an arbitrary specified edge film. -/
theorem selectedV7219Square {x y : X₀} (l : Path o₀ x) (r : Path o₀ y)
    (p : Path x y) (q : D₆ 1) (F : C(S₆ 1 × S₆ 1,X₀))
    (bot : ∀ t, F (interval219 t,V₆ 0) = line219 q t)
    (top : ∀ t, F (interval219 t,V₆ 1) = p t)
    (left : ∀ t, F (V₆ 0,interval219 t) = l t)
    (right : ∀ t, F (V₆ 1,interval219 t) = r t) :
    par₆ (q.val.1 0 1) = label218 l p r := by
  letI : ContractibleSpace (S₆ 1) :=
    (convex_stdSimplex ℝ (Fin 2)).contractibleSpace ⟨_,(_root_.stdSimplex.vertex (S := ℝ) (0 : Fin 2)).property⟩
  let a := interval219.prod (Path.refl (V₆ 0 : S₆ 1))
  let b := (Path.refl (V₆ 1 : S₆ 1)).prod interval219
  let c := (Path.refl (V₆ 0 : S₆ 1)).prod interval219
  let d := interval219.prod (Path.refl (V₆ 1 : S₆ 1))
  have e₀ : o₀ = F (V₆ 0,V₆ 0) := by
    have h := (bot 0).trans (line219 q).source
    rw [interval219.source] at h
    exact h.symm
  have e₁ : o₀ = F (V₆ 1,V₆ 0) := by
    have h := (bot 1).trans (line219 q).target
    rw [interval219.target] at h
    exact h.symm
  have e₂ : x = F (V₆ 0,V₆ 1) := by
    have h := (top 0).trans p.source
    rw [interval219.source] at h
    exact h.symm
  have e₃ : y = F (V₆ 1,V₆ 1) := by
    have h := (top 1).trans p.target
    rw [interval219.target] at h
    exact h.symm
  have A : (a.map F.continuous).cast e₀ e₁ = line219 q := Path.ext (funext bot)
  have B : (b.map F.continuous).cast e₁ e₃ = r := Path.ext (funext right)
  have C : (c.map F.continuous).cast e₀ e₂ = l := Path.ext (funext left)
  have D : (d.map F.continuous).cast e₂ e₃ = p := Path.ext (funext top)
  have k := ((SimplyConnectedSpace.paths_homotopic (a.trans b) (c.trans d)).map F).pathCast e₀ e₃
  rw [Path.map_trans,Path.map_trans,Path.cast_trans _ _ e₀ e₁ e₃,
    Path.cast_trans _ _ e₀ e₂ e₃,A,B,C,D] at k
  exact (selectedV7218Choice l p r).unique
    (((selectedV7219Line q).symm.hcomp (Path.Homotopic.refl r)).trans k) (selectedV7218Label l p r)

abbrev Layer219 := Layer217 scheme217 2
abbrev face219 (x : Y₇ _⦋2⦌) (i : Fin 3) := (Y₇).map (δ₆ i).op x
def at219 (j : Fin 3) : ⦋0⦌ ⟶ ⦋2⦌ := SimplexCategory.Hom.mk (OrderHom.const _ j)
def corner219 (L : Layer219) (x : Y₇ _⦋2⦌) (j : Fin 3) : Data217 0 :=
  L.val ((Y₇).map (at219 j).op x) (by have h := selectedV7217Rank ((Y₇).map (at219 j).op x); omega)
def rim219 (L : Layer219) (x : Y₇ _⦋2⦌) (i : Fin 3) : Data217 1 :=
  L.val (face219 x i) (Nat.lt_succ_of_le (selectedV7217Rank _))

variable (L : Layer219) (x : Y₇ _⦋2⦌)

theorem selectedV7219Corner (j : Fin 3) :
    valid217 ((Y₇).map (at219 j).op x) (corner219 L x j) :=
  L.ok _ (by have h := selectedV7217Rank ((Y₇).map (at219 j).op x); omega)

def track219 (j : Fin 3) : Path o₀ (geo213 x (V₆ j)) :=
  path218 (⟨fun t => (corner219 L x j).2 (V₆ 0,t),(corner219 L x j).2.continuous.comp
    (continuous_const.prodMk continuous_id)⟩ : C(S₆ 1,X₀))
    (((selectedV7219Corner L x j).1 (V₆ 0)).trans (selectedV7133Vertex _ 0))
    (by
      refine ((selectedV7219Corner L x j).2 (V₆ 0)).trans ?_
      change geo213 x (M₆ (at219 j).toOrderHom (V₆ 0)) = _
      rw [_root_.stdSimplex.map_vertex]
      rfl)

theorem selectedV7219Rim (i : Fin 3) (j : Fin 2) (t : I) :
    (rim219 L x i).2 (V₆ j,interval219 t) =
      track219 L x ((δ₆ i).toOrderHom j) t := by
  let f : ⦋0⦌ ⟶ ⦋1⦌ := SimplexCategory.Hom.mk (OrderHom.const _ j)
  have e : f ≫ δ₆ i = at219 ((δ₆ i).toOrderHom j) := by rfl
  have h := L.nat f (face219 x i) (Nat.lt_succ_of_le (selectedV7217Rank _))
  have w : (Y₇).map f.op (face219 x i) = (Y₇).map (at219 ((δ₆ i).toOrderHom j)).op x := by
    unfold face219
    rw [← comp_apply,← Functor.map_comp,← op_comp,e]
  have k : corner219 L x ((δ₆ i).toOrderHom j) = res217 f (rim219 L x i) := by
    refine Eq.trans ?_ h
    unfold corner219
    simp only [w]
  have a := congrArg (fun z : Data217 0 => z.2 (V₆ 0,interval219 t)) k
  change _ = (rim219 L x i).2 (M₆ f.toOrderHom (V₆ 0),interval219 t) at a
  rw [_root_.stdSimplex.map_vertex] at a
  exact a.symm

def edgeInt219 (q : D₆ 1) : ℤ := q.val.1 0 1
def bit219 (i : Fin 3) := par₆ (edgeInt219 (rim219 L x i).1)

theorem selectedV7219Bit (i : Fin 3) :
    bit219 L x i = label218 (track219 L x ((δ₆ i).toOrderHom 0))
      ((selectedV7128Side i).map (geo213 x).continuous) (track219 L x ((δ₆ i).toOrderHom 1)) := by
  have h : valid217 (face219 x i) (rim219 L x i) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  exact selectedV7219Square _ _ _ (rim219 L x i).1 (rim219 L x i).2
    (fun t => h.1 (interval219 t)) (fun t => h.2 (interval219 t))
    (selectedV7219Rim L x i 0) (selectedV7219Rim L x i 1)

theorem selectedV7219Parity : bit219 L x 1 = xor (bit219 L x 2) (bit219 L x 0) := by
  rw [selectedV7219Bit,selectedV7219Bit,selectedV7219Bit]
  exact selectedV7218Triangle (geo213 x) (track219 L x 0) (track219 L x 1) (track219 L x 2)

def rimInt219 (i : Fin 3) := edgeInt219 (rim219 L x i).1
def fits219 (q : D₆ 2) : Prop := ∀ i : Fin 3, (N₆).map (δ₆ i).op q = (rim219 L x i).1
def val219 (q : D₆ 2) : ℤ × ℤ := q.val.2 0 1 2
def coord219 (q : D₆ 2) : ℤ := (val219 q).2

theorem selectedV7219Faces (q : D₆ 2) : fits219 L x q ↔
    q.val.1 0 1 = rimInt219 L x 2 ∧ q.val.1 1 2 = rimInt219 L x 0 ∧
    q.val.1 0 2 = rimInt219 L x 1 := by
  constructor
  · intro h
    exact ⟨congrArg edgeInt219 (h 2),congrArg edgeInt219 (h 0),congrArg edgeInt219 (h 1)⟩
  rintro ⟨a,b,c⟩ i
  apply selectedV7124EdgeExt
  fin_cases i
  · exact b
  · exact c
  · exact a

theorem selectedV7219Exists : ∃ q : D₆ 2, fits219 L x q := by
  obtain ⟨q,h⟩ := (selectedV7124Triangle (rimInt219 L x 2) (rimInt219 L x 0)
    (rimInt219 L x 1)).mpr (selectedV7219Parity L x)
  exact ⟨q,(selectedV7219Faces L x q).mpr h⟩

theorem selectedV7219Law {q : D₆ 2} (h : fits219 L x q) :
    SelectedV7120Triangle (rimInt219 L x 2) (rimInt219 L x 0) (rimInt219 L x 1)
      (val219 q) := by
  obtain ⟨a,b,c⟩ := (selectedV7219Faces L x q).mp h
  rw [← a,← b,← c]
  exact q.property.2.2.1 0 1 2 (by decide) (by decide)

theorem selectedV7219Difference {q r : D₆ 2} (a : fits219 L x q) (b : fits219 L x r) :
    val219 r - val219 q = vec₆ (coord219 r - coord219 q) := by
  have h := selectedV7219Law L x a
  have k := selectedV7219Law L x b
  unfold SelectedV7120Triangle at h k
  have e : selectedV7120D (val219 r - val219 q) = 0 := by
    rw [map_sub]
    omega
  exact (selectedV7120Kernel _).mp e

theorem selectedV7219Unique {q r : D₆ 2} (a : fits219 L x q) (b : fits219 L x r)
    (c : coord219 q = coord219 r) : q = r := by
  have e := selectedV7219Difference L x a b
  rw [c,sub_self,show vec₆ 0 = 0 by simp [selectedV7120Vector]] at e
  have w := (sub_eq_zero.mp e).symm
  obtain ⟨a₁,a₂,a₃⟩ := (selectedV7219Faces L x q).mp a
  obtain ⟨b₁,b₂,b₃⟩ := (selectedV7219Faces L x r).mp b
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    by_cases h : j ≤ i
    · exact (q.property.1 i j h).trans (r.property.1 i j h).symm
    have t := (show ∀ i j : Fin 3, ¬ j ≤ i → (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 2) ∨ (i = 0 ∧ j = 2) by decide) i j h
    rcases t with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact a₁.trans b₁.symm
    · exact a₂.trans b₂.symm
    exact a₃.trans b₃.symm
  funext i j k
  by_cases h : j ≤ i ∨ k ≤ j
  · exact (q.property.2.1 i j k h).trans (r.property.2.1 i j k h).symm
  obtain ⟨rfl,rfl,rfl⟩ := (show ∀ i j k : Fin 3, ¬ (j ≤ i ∨ k ≤ j) → i = 0 ∧ j = 1 ∧ k = 2 by decide) i j k h
  exact w

theorem selectedV7219Shift {q : D₆ 2} (a : fits219 L x q) (z : ℤ) :
    ∃ r : D₆ 2, fits219 L x r ∧ val219 r = val219 q + vec₆ z := by
  have k := q.property.2.2.1 0 1 2 (by decide) (by decide)
  have v : selectedV7120D (vec₆ z) = 0 := (selectedV7120Kernel _).mpr rfl
  obtain ⟨r,h,t⟩ := selectedV7123Normalize (n := 2) q.val.1
    (fun _ _ _ => val219 q + vec₆ z) (by
      intro i j l u w
      obtain ⟨rfl,rfl,rfl⟩ := (show ∀ i j l : Fin 3, i < j → j < l → i = 0 ∧ j = 1 ∧ l = 2 by decide) i j l u w
      unfold SelectedV7120Triangle
      rw [map_add,v,add_zero]
      exact k) (by intros; omega)
  obtain ⟨d,e,f⟩ := (selectedV7219Faces L x q).mp a
  exact ⟨r,(selectedV7219Faces L x r).mpr ⟨(h 0 1 (by decide)).trans d,
    (h 1 2 (by decide)).trans e,(h 0 2 (by decide)).trans f⟩,
    t 0 1 2 (by decide) (by decide)⟩

abbrev Tile219 := {q : D₆ 2 // fits219 L x q}

theorem selectedV7219Bijection :
    Function.Bijective (fun q : Tile219 L x => coord219 q.val) := by
  refine ⟨fun q r h => Subtype.ext (selectedV7219Unique L x q.property r.property h),?_⟩
  intro z
  obtain ⟨q,h⟩ := selectedV7219Exists L x
  obtain ⟨r,k,w⟩ := selectedV7219Shift L x h (z - coord219 q)
  refine ⟨⟨r,k⟩,?_⟩
  change (val219 r).2 = z
  rw [w]
  change coord219 q + (z - coord219 q) = z
  omega

def tiles219 : Tile219 L x ≃ ℤ := Equiv.ofBijective _ (selectedV7219Bijection L x)
def tile219 (z : ℤ) : D₆ 2 := ((tiles219 L x).symm z).val

theorem selectedV7219Coordinate (z : ℤ) : coord219 (tile219 L x z) = z :=
  (tiles219 L x).apply_symm_apply z

theorem selectedV7219Delta (z t : ℤ) :
    val219 (tile219 L x (z+t)) = val219 (tile219 L x z) + vec₆ t := by
  have e := selectedV7219Difference L x (q := tile219 L x z) (r := tile219 L x (z+t))
    ((tiles219 L x).symm z).property ((tiles219 L x).symm (z+t)).property
  rw [selectedV7219Coordinate,selectedV7219Coordinate,add_sub_cancel_left] at e
  exact (sub_eq_iff_eq_add'.mp e)

theorem selectedV7219Sign (g t : ℤ) :
    selectedV7120Act g (vec₆ t) = vec₆ (selectedV7120Sign (par₆ g) t) := by
  by_cases h : g % 2 = 0 <;>
    simp [selectedV7120Act,selectedV7120Parity,selectedV7120Sign,selectedV7120Vector,h]

def film219 (z : ℤ) : Prop :=
  ∃ F : C(S₆ 2 × S₆ 1,X₀), valid217 x (tile219 L x z,F) ∧
    ∀ i : Fin 3, (rim219 L x i).2 = (res217 (δ₆ i) (tile219 L x z,F)).2

theorem selectedV7219Film :
    (∃ d : Data217 2, valid217 x d ∧ ∀ i : Fin 3, rim219 L x i = res217 (δ₆ i) d) ↔
    ∃ z, film219 L x z := by
  constructor
  · rintro ⟨⟨q,F⟩,h,e⟩
    have k : fits219 L x q := fun i => congrArg Prod.fst (e i).symm
    let u : Tile219 L x := ⟨q,k⟩
    have w : tile219 L x (tiles219 L x u) = q :=
      congrArg Subtype.val ((tiles219 L x).symm_apply_apply u)
    refine ⟨tiles219 L x u,F,?_⟩
    rw [w]
    exact ⟨h,fun i => congrArg Prod.snd (e i)⟩
  rintro ⟨z,F,h,e⟩
  have k : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  exact ⟨(tile219 L x z,F),h,fun i => Prod.ext (k i).symm (e i)⟩

theorem selectedV7219Criterion : faces217 scheme217 1 ↔
    ∀ (M : Layer219) (q : (Y₇).nonDegenerate 2), ∃ z, film219 M q.val z := by
  constructor
  · exact fun h M q => (selectedV7219Film M q.val).mp (h M q)
  exact fun h M q => (selectedV7219Film M q.val).mpr (h M q)

/-- This compares the algebraic translation parameter with the based sphere group.
    Realizing the translation by a relative film requires a separate geometric argument. -/
def winding219 : M₂ ≃ ℤ := Equiv.ofBijective _ selectedV7205Winding

def adjust219 (q : Tile219 L x) (a : M₂) : Tile219 L x :=
  (tiles219 L x).symm (tiles219 L x q + d₈ a)

theorem selectedV7219Adjust (q : Tile219 L x) (a : M₂) :
    val219 (adjust219 L x q a).val = val219 q.val + vec₆ (d₈ a) := by
  have w : tile219 L x (tiles219 L x q) = q.val :=
    congrArg Subtype.val ((tiles219 L x).symm_apply_apply q)
  have k := selectedV7219Delta L x (tiles219 L x q) (d₈ a)
  rw [w] at k
  exact k

theorem selectedV7219Action (q : Tile219 L x) (a b : M₂) :
    adjust219 L x (adjust219 L x q a) b = adjust219 L x q (a+b) := by
  unfold adjust219
  rw [Equiv.apply_symm_apply,map_add d₈ a b,add_assoc]

theorem selectedV7219Regular (q r : Tile219 L x) :
    ∃! a : M₂, adjust219 L x q a = r := by
  let e := tiles219 L x
  obtain ⟨a,h⟩ := selectedV7205Winding.2 (e r - e q)
  refine ⟨a,?_,?_⟩
  · apply e.injective
    change e (e.symm (e q + d₈ a)) = e r
    rw [Equiv.apply_symm_apply,h]
    abel
  intro b k
  have w := congrArg e k
  change e (e.symm (e q + d₈ b)) = e r at w
  rw [Equiv.apply_symm_apply] at w
  apply selectedV7205Winding.1
  rw [h,← w]
  abel

theorem selectedV7219Sphere (q r : Tile219 L x) :
    ∃ z : ℤ, adjust219 L x q (class207 (w₀ z)) = r := by
  obtain ⟨a,h,_⟩ := selectedV7219Regular L x q r
  exact ⟨d₈ a,by rw [selectedV7207Value,h]⟩

/-- A one-step law suffices on the whole integer line, including negative indices. -/
theorem selectedV7219Affine (D : ℤ → M₂) (step : ∀ z, d₈ (D (z+1)) = d₈ (D z) + 1)
    (z : ℤ) : d₈ (D z) = d₈ (D 0) + z := by
  induction z using Int.induction_on with
  | zero => simp
  | succ n ih => rw [step,ih]; ring
  | pred n ih =>
    have h := step (-(n : ℤ) - 1)
    rw [sub_add_cancel] at h
    omega

theorem selectedV7219Correction (D : ℤ → M₂)
    (step : ∀ z, d₈ (D (z+1)) = d₈ (D z) + 1)
    (detect : ∀ z, D z = 0 → film219 L x z) :
    film219 L x (-(d₈ (D 0))) := by
  apply detect
  apply selectedV7205Winding.1
  rw [selectedV7219Affine D step, map_zero,add_neg_cancel]

#print axioms selectedV7219Line
#print axioms selectedV7219Square
#print axioms selectedV7219Corner
#print axioms selectedV7219Rim
#print axioms selectedV7219Bit
#print axioms selectedV7219Parity
#print axioms selectedV7219Faces
#print axioms selectedV7219Exists
#print axioms selectedV7219Law
#print axioms selectedV7219Difference
#print axioms selectedV7219Unique
#print axioms selectedV7219Shift
#print axioms selectedV7219Bijection
#print axioms selectedV7219Coordinate
#print axioms selectedV7219Delta
#print axioms selectedV7219Sign
#print axioms selectedV7219Film
#print axioms selectedV7219Criterion
#print axioms selectedV7219Adjust
#print axioms selectedV7219Action
#print axioms selectedV7219Regular
#print axioms selectedV7219Sphere
#print axioms selectedV7219Affine
#print axioms selectedV7219Correction
end
end KUOS.Architecture.QiC60KanV7219
