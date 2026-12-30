import KUOS.Architecture.QiC60KanV7_210

/-! Mapping classes, transport defects and regular lifting.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7211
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


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "R₉" => selectedV7143Simplex
local notation "Y₉" => (SSet.toTop.obj bar207)
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "p₉" => (SSet.toTop.map project207)
local notation "par₀" => selectedV7120Parity
local notation "p₀" => selectedV7128Parity
local notation "s₀" => selectedV7120Section
local notation "d₈" => selectedV7138Winding
local notation "a₀" => selectedV7128Integer
local notation "v₀" => selectedV7120Vector
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "base₀" => selectedV7124Base
open CategoryTheory.MonoidalCategory
variable {A : SSet.{0}} {f : A ⟶ bar207}


/- Only the image of realized maps and the projected pairs need comparison. -/
abbrev sing211 (K : SSet.{0}) := TopCat.toSSet.obj (SSet.toTop.obj K)
abbrev unit211 (K : SSet.{0}) : K ⟶ sing211 K := sSetTopAdj.unit.app K
abbrev adj211 (u : SSet.toTop.obj A ⟶ X₀) : A ⟶ sing211 N₆ :=
  unit211 A ≫ TopCat.toSSet.map u

theorem selectedV7211Square (f : A ⟶ bar207) (u : SSet.toTop.obj A ⟶ X₀)
    (h : u ≫ p₉ = SSet.toTop.map f) :
    adj211 u ≫ TopCat.toSSet.map p₉ = f ≫ unit211 bar207 := by
  unfold adj211
  rw [Category.assoc,← TopCat.toSSet.map_comp,h]
  exact (sSetTopAdj.unit.naturality f).symm

theorem selectedV7211Post {B C : SSet.{0}} {u v : A ⟶ B}
    (e : Relation.EqvGen step206 u v) (p : B ⟶ C) :
    Relation.EqvGen step206 (u ≫ p) (v ≫ p) := by
  induction e with
  | rel _ _ h =>
    obtain ⟨H,rfl,rfl⟩ := h
    exact .rel _ _ ⟨H ≫ p,(Category.assoc _ _ _).symm,(Category.assoc _ _ _).symm⟩
  | refl => exact .refl _
  | symm _ _ _ h => exact .symm _ _ h
  | trans _ _ _ _ _ l r => exact .trans _ _ _ l r

def onto211 (A : SSet.{0}) : Prop :=
  ∀ u : SSet.toTop.obj A ⟶ X₀, ∃ s : A ⟶ N₆,
    Relation.EqvGen step206 (s ≫ unit211 N₆) (adj211 u)

def reflect211 (A : SSet.{0}) : Prop :=
  ∀ (s : A ⟶ N₆) (g : A ⟶ bar207),
    Relation.EqvGen step206 ((s ≫ project207) ≫ unit211 bar207) (g ≫ unit211 bar207) →
      Relation.EqvGen step206 (s ≫ project207) g

theorem selectedV7211Recover (f : A ⟶ bar207) (u : SSet.toTop.obj A ⟶ X₀)
    (h : u ≫ p₉ = SSet.toTop.map f) (o : onto211 A) (r : reflect211 A) :
    ∃ s : A ⟶ N₆, Relation.EqvGen step206 (s ≫ project207) f := by
  obtain ⟨s,e⟩ := o u
  refine ⟨s,r s f ?_⟩
  have t := selectedV7211Post e (TopCat.toSSet.map p₉)
  have w : project207 ≫ unit211 bar207 = unit211 N₆ ≫ TopCat.toSSet.map p₉ :=
    sSetTopAdj.unit.naturality project207
  rw [Category.assoc,w,← Category.assoc,← selectedV7211Square f u h]
  exact t

theorem selectedV7211Exact (f : A ⟶ bar207) (o : onto211 A) (r : reflect211 A) :
    (∃ u : SSet.toTop.obj A ⟶ X₀, u ≫ p₉ = SSet.toTop.map f) ↔
      ∃ s : A ⟶ N₆, s ≫ project207 = f := by
  constructor
  · rintro ⟨u,h⟩
    exact (selectedV7209Exact f).mp ((selectedV7209HomotopyLift f).mpr
      (selectedV7211Recover f u h o r))
  exact fun e => selectedV7210Realize f ((selectedV7210BocksteinLift f).mpr e)

/- Integer carry, the signed coboundary and the actual half-turn. -/
def carry211 (x y : Bool) : ℤ := s₀ x + s₀ y - s₀ (xor x y)

theorem selectedV7211Carry (x y : Bool) :
    carry211 x y = if x && y then 2 else 0 := by
  cases x <;> cases y <;> rfl

theorem selectedV7211Triple (x y z : Bool) :
    carry211 x y + carry211 (xor x y) z = carry211 y z + carry211 x (xor y z) := by
  cases x <;> cases y <;> cases z <;> rfl

theorem selectedV7211Quarter (x y : Bool) :
    -(carry211 x y : ℝ) / 4 = real210 x y := by
  rw [selectedV7211Carry]
  cases x <;> cases y <;> norm_num [real210]

theorem selectedV7211Rotation (x y : Bool) :
    π₃ (-(carry211 x y : ℝ) / 4) = rot210 x y := by
  rw [selectedV7211Quarter]
  rfl

theorem selectedV7211Third (x y z : Bool) :
    deltaR210 (fun i j => -(carry211 i j : ℝ) / 4) x y z =
      (read207 standard207 x y z : ℝ) := by
  rw [show (fun i j => -(carry211 i j : ℝ) / 4) = real210 from
    funext fun i => funext fun j => selectedV7211Quarter i j]
  exact selectedV7210Transgression x y z

theorem selectedV7211Gauge (q : D₆ n) (u v : J n → ℤ) :
    gauge206 (gauge206 q u) v = gauge206 q (fun i => v i + u i) := by
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    change (if i ≤ j then v i + (if i ≤ j then u i + q.val.1 i j - u j else 0) - v j else 0) =
      (if i ≤ j then v i + u i + q.val.1 i j - (v j + u j) else 0)
    by_cases h : i ≤ j <;> simp only [h,↓reduceIte] <;> omega
  funext i j k
  exact (selectedV7120Action (v i) (u i) (q.val.2 i j k) 0).2.1.symm

theorem selectedV7211Undo (q : D₆ n) (u : J n → ℤ) :
    gauge206 (gauge206 q u) (fun i => -u i) = q := by
  rw [selectedV7211Gauge]
  simp only [neg_add_cancel]
  exact selectedV7209Zero q

def defect211 (q : D₆ n) (b : Bool) (w z : J n → Bool) (i : J n) :=
  carry211 (xor (c₇ q b i) (w i)) (xor (w i) (z i))

theorem selectedV7211Compose (q : D₆ n) (b : Bool) (w z : J n → Bool) :
    coat210 (coat210 q b w) (w 0) z =
      gauge206 (coat210 q b z) (defect211 q b w z) := by
  unfold coat210
  rw [selectedV7211Gauge,selectedV7211Gauge]
  apply congrArg (gauge206 q)
  funext i
  have t := congrFun (selectedV7210Colour q b w) i
  unfold coat210 at t
  rw [t]
  unfold defect211 carry211
  cases c₇ q b i <;> cases w i <;> cases z i <;> rfl

theorem selectedV7211Correct (q : D₆ n) (b : Bool) (w z : J n → Bool) :
    gauge206 (coat210 (coat210 q b w) (w 0) z) (fun i => -defect211 q b w z i) =
      coat210 q b z := by
  rw [selectedV7211Compose,selectedV7211Undo]

theorem selectedV7211Mesh {k : ℕ} (x : S₆ n) (y : S₆ m) (z : S₆ k) :
    ∃ (d : ℕ) (t : S₆ d) (a : J d → J n) (b : J d → J m) (c : J d → J k),
      M₆ a t = x ∧ M₆ b t = y ∧ M₆ c t = z := by
  let G := mesh210 n m
  let D := mesh210 G.d k
  let u := joint210 G x y
  refine ⟨D.d,joint210 D u z,row210 G ∘ row210 D,col210 G ∘ row210 D,col210 D,?_,?_,
    selectedV7210Cols D u z⟩
  · rw [← _root_.stdSimplex.map_comp_apply,selectedV7210Rows]
    exact selectedV7210Rows G x y
  rw [← _root_.stdSimplex.map_comp_apply,selectedV7210Rows]
  exact selectedV7210Cols G x y


/- A single product test independent of the parameter space. -/
def joint211 : Prop := Continuous (fun x : B₆ × Up209 => retag210 x.1 x.2)

theorem selectedV7211Product [CompactlyGeneratedSpace (B₆ × Up209)] : joint211 := by
  unfold joint211
  apply continuous_from_compactlyGeneratedSpace
  intro K _ _ _ v hv
  exact selectedV7210Continuous (P := K) ⟨_,continuous_fst.comp hv⟩ ⟨_,continuous_snd.comp hv⟩

variable {P : Type} [TopologicalSpace P]

theorem selectedV7211Family (j : joint211)
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x))
    (a : P → B₆) (l : ∀ x, p₇ (a x) = g x) :
    Continuous (fun x => run210 (path210 H x) (a x)
      ((h x).trans (congrArg proj209 (l x).symm))) := by
  apply continuous_iff_continuousAt.mpr
  intro x
  obtain ⟨U,hx,o,b,e⟩ := selectedV7210Local g x
  refine ContinuousOn.continuousAt (s := U) ?_ (o.mem_nhds hx)
  apply continuousOn_iff_continuous_restrict.mpr
  let F : C(I × ↥U,Y₉) := ⟨fun z => H (z.1,z.2.val),
    H.continuous.comp (continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd))⟩
  have k (z : ↥U) : F (0,z) = upProj209 (over209.comp b z) :=
    (h z.val).trans (congrArg proj209 (e z).symm)
  let W := selectedV7209UpCover.liftHomotopy F (over209.comp b) k
  let d : C(I × ↥U,B₆) := ⟨fun z => b z.2,b.continuous.comp continuous_snd⟩
  have cj : Continuous (fun z : I × ↥U => retag210 (d z) (W z)) := by
    unfold joint211 at j
    exact j.comp (d.continuous.prodMk W.continuous)
  have r : Continuous (fun z : ↥U => run210 (path210 H z.val) (b z) (k z)) := by
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact (selectedV7131Cover.continuous.comp cj).comp continuous_swap
  refine r.congr ?_
  intro z
  exact selectedV7210Independent (path210 H z.val) (a z.val) (b z)
    ((e z).trans (l z.val).symm) _ _

theorem selectedV7211Hurewicz (j : joint211)
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x)) : lifts210 g H := by
  let a := fun x => ((selectedV7131Double (g x)).fiberHomeomorph false).val
  have l (x) : p₇ (a x) = g x := ((selectedV7131Double (g x)).fiberHomeomorph false).property
  exact selectedV7210Regular g H h a l (selectedV7211Family j g H h a l)


#print axioms selectedV7211Square
#print axioms selectedV7211Post
#print axioms selectedV7211Recover
#print axioms selectedV7211Exact
#print axioms selectedV7211Carry
#print axioms selectedV7211Triple
#print axioms selectedV7211Quarter
#print axioms selectedV7211Rotation
#print axioms selectedV7211Third
#print axioms selectedV7211Gauge
#print axioms selectedV7211Undo
#print axioms selectedV7211Compose
#print axioms selectedV7211Correct
#print axioms selectedV7211Mesh
#print axioms selectedV7211Product
#print axioms selectedV7211Family
#print axioms selectedV7211Hurewicz
end
end KUOS.Architecture.QiC60KanV7211
