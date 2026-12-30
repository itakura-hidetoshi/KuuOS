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
    by_cases h : i ≤ j <;> simp only [h,↓reduceIte]
    omega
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



theorem selectedV7211Pair (x : S₆ n) (y : S₆ m) :
    ∃ (d : ℕ) (t : S₆ d) (a : J d →o J n) (b : J d →o J m),
      M₆ a t = x ∧ M₆ b t = y := by
  let G := mesh210 n m
  let z := joint210 G x y
  obtain ⟨p,h,e,_⟩ := selectedV7205Support z
  let u := p.toOrderHom
  have j : M₆ u z = z := h
  let c : J G.d →o J m := ⟨_,selectedV7210Sorted G x y u e⟩
  refine ⟨G.d,z,(row210 G).comp u,c,?_,?_⟩
  · change M₆ (row210 G ∘ u) z = x
    rw [← _root_.stdSimplex.map_comp_apply,j,selectedV7210Rows]
  change M₆ (col210 G ∘ u) z = y
  rw [← _root_.stdSimplex.map_comp_apply,j,selectedV7210Cols]

theorem selectedV7211Common (p : B₆) (y z : Up209) :
    ∃ (d : ℕ) (q : D₆ d) (b : Bool) (w v : J d → Bool) (t : S₆ d),
      p = L₇ q b t ∧ y = simplex209 w t ∧ z = simplex209 v t := by
  obtain ⟨i,q,b,x,rfl⟩ := selectedV7137Present p
  obtain ⟨j,e,a,u,rfl⟩ := selectedV7209UpPresent y
  obtain ⟨k,f,c,v,rfl⟩ := selectedV7209UpPresent z
  obtain ⟨m,t,r,s,hr,hs⟩ := selectedV7211Pair x u
  obtain ⟨d,l,g,h,hg,hh⟩ := selectedV7211Pair t v
  have R : M₆ (r.comp g) l = x := by
    change M₆ (r ∘ g) l = x
    rw [← _root_.stdSimplex.map_comp_apply,hg,hr]
  have S : M₆ (s.comp g) l = u := by
    change M₆ (s ∘ g) l = u
    rw [← _root_.stdSimplex.map_comp_apply,hg,hs]
  refine ⟨d,P₆ (r.comp g) q,c₇ q b (r (g 0)),colors209 e a ∘ (s.comp g),
    colors209 f c ∘ h,l,?_,?_,?_⟩
  · exact ((selectedV7136LiftMap (r.comp g) q b l).trans (congrArg (L₇ q b) R)).symm
  · rw [← selectedV7209Simplex,selectedV7209Recover,S]
  rw [← selectedV7209Simplex,selectedV7209Recover,hh]

theorem selectedV7211Diagonal (q : D₆ n) (b : Bool) (w : J n → Bool) (x : S₆ n) :
    retag210 (L₇ q b x) (simplex209 w x) = paint210 q b w x := by
  rw [simplex209,selectedV7210Compute,show colors209 (label209 w) (w 0) = w from
    funext (selectedV7209Root w)]
  let G := mesh210 n n
  let z := joint210 G x x
  obtain ⟨p,h,e,_⟩ := selectedV7205Support z
  let u := p.toOrderHom
  let r := (row210 G).comp u
  have j : M₆ u z = z := h
  have a : M₆ r z = x := by
    change M₆ (row210 G ∘ u) z = x
    rw [← _root_.stdSimplex.map_comp_apply,j,selectedV7210Rows]
  have d : col210 G ∘ u = ⇑r :=
    funext fun i => (selectedV7210Diagonal x (r i) (col210 G (u i)) (e i)).symm
  change weave210 q b w (row210 G) (col210 G) z = _
  rw [← j,selectedV7210Weave,weave210,d]
  exact (selectedV7210Refine q b w r z).symm.trans (congrArg (paint210 q b w) a)

theorem selectedV7211Transport (p : B₆) (y z : Up209) :
    ∃ (d : ℕ) (q : D₆ d) (b : Bool) (w v : J d → Bool) (t : S₆ d),
      p = L₇ q b t ∧ y = simplex209 w t ∧ z = simplex209 v t ∧
      retag210 p z = paint210 q b v t ∧
      retag210 (retag210 p y) z =
        L₇ (gauge206 (coat210 q b v) (defect211 q b w v)) (v 0) t := by
  obtain ⟨d,q,b,w,v,t,rfl,rfl,rfl⟩ := selectedV7211Common p y z
  refine ⟨d,q,b,w,v,t,rfl,rfl,rfl,selectedV7211Diagonal q b v t,?_⟩
  rw [selectedV7211Diagonal,paint210,selectedV7211Diagonal,paint210,selectedV7211Compose]



/- Reverse the integer gauge on each common simplex before descent. -/
theorem selectedV7211Parity (a : ℤ) (b d : Bool) :
    par₀ (-s₀ b + a - -s₀ d) = xor (xor b (par₀ a)) d := by
  cases v : par₀ a <;> cases b <;> cases d <;>
    simp [selectedV7120Section,selectedV7120Parity] at v ⊢ <;> omega

def coat211 (q : D₆ n) (b : Bool) (w : J n → Bool) :=
  gauge206 q (fun i => -s₀ (xor (c₇ q b i) (w i)))

theorem selectedV7211Colour (q : D₆ n) (b : Bool) (w : J n → Bool) :
    c₇ (coat211 q b w) (w 0) = w := by
  funext i
  change xor (w 0) (par₀ (if 0 ≤ i then -s₀ (xor (c₇ q b 0) (w 0)) + q.val.1 0 i - -s₀ (xor (c₇ q b i) (w i)) else 0)) = w i
  rw [if_pos (Fin.zero_le _),selectedV7211Parity,selectedV7136Step q b 0 i (Fin.zero_le _)]
  cases w 0 <;> cases w i <;> cases c₇ q b 0 <;> cases par₀ (q.val.1 0 i) <;> rfl

def paint211 (q : D₆ n) (b : Bool) (w : J n → Bool) := L₇ (coat211 q b w) (w 0)

theorem selectedV7211Refine (q : D₆ n) (b : Bool) (w : J n → Bool)
    (f : J m →o J n) (x : S₆ m) :
    paint211 q b w (M₆ f x) = paint211 (P₆ f q) (c₇ q b (f 0)) (w ∘ f) x := by
  rw [paint211,← selectedV7136LiftMap,selectedV7211Colour,paint211,coat211,coat211,
    selectedV7206Gauge,selectedV7136Change]
  rfl

def weave211 {d : ℕ} (q : D₆ n) (b : Bool) (w : J m → Bool)
    (r : J d →o J n) (c : J d → J m) :=
  paint211 (P₆ r q) (c₇ q b (r 0)) (w ∘ c)

theorem selectedV7211Weave {d e : ℕ} (q : D₆ n) (b : Bool) (w : J m → Bool)
    (r : J d →o J n) (c : J d → J m) (p : J e →o J d) (x : S₆ e) :
    weave211 q b w r c (M₆ p x) = weave211 q b w (r.comp p) (c ∘ p) x := by
  rw [weave211,selectedV7211Refine,selectedV7136Change]
  rfl

def send211 (q : D₆ n) (b : Bool) (w : J m → Bool) (x : S₆ n) (y : S₆ m) :=
  let G := mesh210 n m
  weave211 q b w (row210 G) (col210 G) (joint210 G x y)

theorem selectedV7211Send {a d : ℕ} (q : D₆ a) (b : Bool) (w : J d → Bool)
    (f : J n →o J a) (g : J m →o J d) (x : S₆ n) (y : S₆ m) :
    send211 (P₆ f q) (c₇ q b (f 0)) (w ∘ g) x y = send211 q b w (M₆ f x) (M₆ g y) := by
  let G := mesh210 n m
  let D := mesh210 a d
  obtain ⟨u,v,l,r,e,h⟩ := selectedV7210Merge G D f g x y
  have p : (row210 D).comp v = f.comp ((row210 G).comp u) := DFunLike.ext _ _ e
  have s : col210 D ∘ v = g ∘ (col210 G ∘ u) := funext h
  dsimp only [send211]
  rw [← l,← r,selectedV7211Weave,selectedV7211Weave,p,s,weave211,selectedV7136Change]
  rfl

theorem selectedV7211Right (q : D₆ n) (b : Bool) (x : S₆ n) :
    ∃ R : Up209 → B₆, ∀ k (e : Bar207 k) (a : Bool) (y : S₆ k),
      R (chart209 e a y) = send211 q b (colors209 e a) x y := by
  apply selectedV7209UpDescend (fun _ e a => send211 q b (colors209 e a) x)
  intro i j f e a y
  have z : c₇ q b 0 = b := by
    change xor b (par₀ (q.val.1 0 0)) = b
    rw [q.property.1 0 0 le_rfl]
    cases b <;> rfl
  have l := selectedV7211Send q b (colors209 e a) (OrderHom.id : J n →o J n) f x y
  have id' : M₆ (OrderHom.id : J n →o J n) x = x := _root_.stdSimplex.map_id_apply x
  change send211 q (c₇ q b 0) _ _ _ = _ at l
  rw [z,id'] at l
  rw [selectedV7209Colors]
  exact l

def right211 (q : D₆ n) (b : Bool) (x : S₆ n) := Classical.choose (selectedV7211Right q b x)

theorem selectedV7211Left :
    ∃ R : B₆ → Up209 → B₆, ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      R (L₇ q b x) = right211 q b x := by
  apply selectedV7137Descend (fun _ => right211)
  intro i j f q b x
  funext z
  obtain ⟨k,e,a,y,rfl⟩ := selectedV7209UpPresent z
  simp only [right211,Classical.choose_spec (selectedV7211Right _ _ _)]
  have l := selectedV7211Send q b (colors209 e a) f (OrderHom.id : J k →o J k) x y
  have id' : M₆ (OrderHom.id : J k →o J k) y = y := _root_.stdSimplex.map_id_apply y
  rw [id'] at l
  exact l

def retag211 := Classical.choose selectedV7211Left

theorem selectedV7211Compute (q : D₆ n) (b : Bool) (e : Bar207 m) (a : Bool)
    (x : S₆ n) (y : S₆ m) :
    retag211 (L₇ q b x) (chart209 e a y) = send211 q b (colors209 e a) x y := by
  rw [retag211,Classical.choose_spec selectedV7211Left n q b x,right211,
    Classical.choose_spec (selectedV7211Right q b x) m e a y]

theorem selectedV7211Cell (e : Bar207 n) (a : Bool) :
    Continuous (fun z : B₆ × S₆ n => retag211 z.1 (chart209 e a z.2)) := by
  have c (p : B₆) : Continuous (fun y => retag211 p (chart209 e a y)) := by
    obtain ⟨m,q,b,x,rfl⟩ := selectedV7137Present p
    simp only [selectedV7211Compute]
    exact (weave211 q b (colors209 e a) _ _).continuous.comp
      ((selectedV7210Joint (mesh210 m n)).comp (continuous_const.prodMk continuous_id))
  let D := fun p : B₆ => (⟨_,c p⟩ : C(S₆ n,B₆))
  have h : Continuous D := by
    apply selectedV7137Cont
    intro m q b
    apply ContinuousMap.continuous_of_continuous_uncurry
    change Continuous (fun z : S₆ m × S₆ n => retag211 (L₇ q b z.1) (chart209 e a z.2))
    simp only [selectedV7211Compute]
    exact (weave211 q b (colors209 e a) _ _).continuous.comp (selectedV7210Joint (mesh210 m n))
  exact continuous_eval.comp ((h.comp continuous_fst).prodMk continuous_snd)

theorem selectedV7211Reverse (q : D₆ n) (b : Bool) (w : J n → Bool) (x : S₆ n) :
    retag211 (L₇ q b x) (simplex209 w x) = paint211 q b w x := by
  rw [simplex209,selectedV7211Compute,show colors209 (label209 w) (w 0) = w from
    funext (selectedV7209Root w)]
  let G := mesh210 n n
  let z := joint210 G x x
  obtain ⟨p,h,e,_⟩ := selectedV7205Support z
  let u := p.toOrderHom
  let r := (row210 G).comp u
  have j : M₆ u z = z := h
  have a : M₆ r z = x := by
    change M₆ (row210 G ∘ u) z = x
    rw [← _root_.stdSimplex.map_comp_apply,j,selectedV7210Rows]
  have d : col210 G ∘ u = ⇑r :=
    funext fun i => (selectedV7210Diagonal x (r i) (col210 G (u i)) (e i)).symm
  change weave211 q b w (row210 G) (col210 G) z = _
  rw [← j,selectedV7211Weave,weave211,d]
  exact (selectedV7211Refine q b w r z).symm.trans (congrArg (paint211 q b w) a)



theorem selectedV7211Over (p : B₆) (z : Up209) : over209 (retag211 p z) = z := by
  obtain ⟨d,q,b,w,v,t,rfl,rfl,_⟩ := selectedV7211Common p z z
  rw [selectedV7211Reverse,paint211,selectedV7210Chart,selectedV7211Colour]

theorem selectedV7211Root (q : D₆ n) (b : Bool) : c₇ q b 0 = b := by
  change xor b (par₀ (q.val.1 0 0)) = b
  rw [q.property.1 0 0 le_rfl]
  cases b <;> rfl

theorem selectedV7211LeftInv (p : B₆) (z : Up209) :
    retag211 (retag210 p z) (over209 p) = p := by
  obtain ⟨d,q,b,w,v,t,rfl,rfl,_⟩ := selectedV7211Common p z z
  have e : coat211 (coat210 q b w) (w 0) (c₇ q b) = q := by
    rw [coat211,selectedV7210Colour]
    simp only [show ∀ i, xor (w i) (c₇ q b i) = xor (c₇ q b i) (w i) from
      fun i => by cases w i <;> cases c₇ q b i <;> rfl]
    exact selectedV7211Undo q (fun i => s₀ (xor (c₇ q b i) (w i)))
  rw [selectedV7210Chart,selectedV7211Diagonal,paint210,selectedV7211Reverse,
    paint211,e,selectedV7211Root]

theorem selectedV7211RightInv (p : B₆) (z : Up209) :
    retag210 (retag211 p z) (over209 p) = p := by
  obtain ⟨d,q,b,w,v,t,rfl,rfl,_⟩ := selectedV7211Common p z z
  have e : coat210 (coat211 q b w) (w 0) (c₇ q b) = q := by
    rw [coat210,selectedV7211Colour,coat211,selectedV7211Gauge]
    simp only [show ∀ i, xor (w i) (c₇ q b i) = xor (c₇ q b i) (w i) from
      fun i => by cases w i <;> cases c₇ q b i <;> rfl,add_neg_cancel]
    exact selectedV7209Zero q
  rw [selectedV7210Chart,selectedV7211Reverse,paint211,selectedV7211Diagonal,
    paint210,e,selectedV7211Root]

def replace211 (z : Up209) : C(B₆,B₆) := by
  refine ⟨fun p => retag211 p z,?_⟩
  obtain ⟨n,e,b,t,rfl⟩ := selectedV7209UpPresent z
  exact (selectedV7211Cell e b).comp (continuous_id.prodMk continuous_const)

def below211 (z : Up209) : C(B₆,Fibre210 (upProj209 z)) :=
  ⟨fun p => ⟨(replace211 z p).val.1,congrArg upProj209 (selectedV7211Over p z)⟩,
    Continuous.subtype_mk (continuous_fst.comp (continuous_subtype_val.comp
      (replace211 z).continuous)) _⟩

theorem selectedV7211Forward (z : Up209) (p : B₆) :
    above210 z (below211 z p) = retag211 p z :=
  Subtype.ext (Prod.ext rfl (congrArg (fun v : Up209 => v.val.2) (selectedV7211Over p z).symm))

def fibre211 (y z : Up209) : Fibre210 (upProj209 y) ≃ₜ Fibre210 (upProj209 z) where
  toFun := (below210 z).comp (above210 y)
  invFun := (below211 y).comp (above210 z)
  continuous_toFun := ((below210 z).comp (above210 y)).continuous
  continuous_invFun := ((below211 y).comp (above210 z)).continuous
  left_inv := by
    intro x
    have h : over209 (above210 y x) = y := Subtype.ext (Prod.ext x.property rfl)
    have k : above210 z (below210 z (above210 y x)) = retag210 (above210 y x) z :=
      DFunLike.congr_fun (selectedV7210Forward z) _
    have e := selectedV7211LeftInv (above210 y x) z
    rw [h,← k] at e
    exact Subtype.ext (congrArg (fun p : B₆ => p.val.1) e)
  right_inv := by
    intro x
    have h : over209 (above210 z x) = z := Subtype.ext (Prod.ext x.property rfl)
    have e := selectedV7211RightInv (above210 z x) y
    rw [h,← selectedV7211Forward] at e
    exact Subtype.ext (congrArg (fun p : B₆ => p.val.1) e)

theorem selectedV7211Fibres (y z : Y₉) : Nonempty (Fibre210 y ≃ₜ Fibre210 z) := by
  obtain ⟨a,h⟩ := (selectedV7209UpDouble y).fiberHomeomorph false
  obtain ⟨b,k⟩ := (selectedV7209UpDouble z).fiberHomeomorph false
  change upProj209 a = y at h
  change upProj209 b = z at k
  rw [← h,← k]
  exact ⟨fibre211 a b⟩


/- Pullback over a chosen sheet. Only the forward transport varies its target. -/
abbrev pull211 (s : C(P,Up209)) :=
  {x : P × X₀ // proj209 x.2 = upProj209 (s x.1)}

def chart211 (j : joint211) (s : C(P,Up209)) (z : Up209) :
    (P × Fibre210 (upProj209 z)) ≃ₜ pull211 s where
  toFun x := ⟨(x.1,(fibre211 z (s x.1) x.2).val),(fibre211 z (s x.1) x.2).property⟩
  invFun x := (x.val.1,(fibre211 z (s x.val.1)).symm ⟨x.val.2,x.property⟩)
  left_inv := by
    intro x
    exact Prod.ext rfl ((fibre211 z (s x.1)).symm_apply_apply x.2)
  right_inv := by
    intro x
    exact Subtype.ext (Prod.ext rfl (congrArg Subtype.val
      ((fibre211 z (s x.val.1)).apply_symm_apply ⟨x.val.2,x.property⟩)))
  continuous_toFun := by
    unfold joint211 at j
    have c : Continuous (fun x : P × Fibre210 (upProj209 z) =>
        retag210 (above210 z x.2) (s x.1)) :=
      j.comp (((above210 z).continuous.comp continuous_snd).prodMk
        (s.continuous.comp continuous_fst))
    exact Continuous.subtype_mk (continuous_fst.prodMk (continuous_fst.comp
      (continuous_subtype_val.comp c))) _
  continuous_invFun := by
    have c : Continuous (fun x : pull211 s => above210 (s x.val.1) ⟨x.val.2,x.property⟩) := by
      exact Continuous.subtype_mk ((continuous_snd.comp continuous_subtype_val).prodMk
        (continuous_snd.comp (continuous_subtype_val.comp
          (s.continuous.comp (continuous_fst.comp continuous_subtype_val))))) _
    exact (continuous_fst.comp continuous_subtype_val).prodMk ((below211 z).continuous.comp c)

theorem selectedV7211Local (j : joint211) (y : Y₉) (z : Up209) :
    ∃ U : Set Y₉, y ∈ U ∧ IsOpen U ∧ ∃ s : C(↥U,Up209),
      (∀ x, upProj209 (s x) = x.val) ∧
      ∃ e : (↥U × Fibre210 (upProj209 z)) ≃ₜ pull211 s, ∀ x, (e x).val.1 = x.1 := by
  obtain ⟨_,U,h,o,_,D,w⟩ := selectedV7209UpDouble y
  let s : C(↥U,Up209) := ⟨fun x => (D.symm (x,false)).val,
    continuous_subtype_val.comp (D.symm.continuous.comp
      (continuous_id.prodMk continuous_const))⟩
  refine ⟨U,h,o,s,?_,chart211 j s z,fun _ => rfl⟩
  intro x
  have l := w (D.symm (x,false))
  rw [D.apply_symm_apply] at l
  exact l.symm

/- The universal source of strict continuous lifts. This tests existence,
not recovery of a specified map on the nose. -/
open CategoryTheory.Limits
abbrev U211 := pullback (unit211 bar207) (TopCat.toSSet.map p₉)
abbrev f211 : U211 ⟶ bar207 := pullback.fst (unit211 bar207) (TopCat.toSSet.map p₉)
abbrev u211 : U211 ⟶ sing211 N₆ := pullback.snd (unit211 bar207) (TopCat.toSSet.map p₉)

theorem selectedV7211Universal :
    ∃ u : SSet.toTop.obj U211 ⟶ X₀, u ≫ p₉ = SSet.toTop.map f211 := by
  let u := (sSetTopAdj.homEquiv U211 X₀).symm u211
  have h : unit211 U211 ≫ TopCat.toSSet.map u = u211 :=
    (sSetTopAdj.homEquiv U211 X₀).apply_symm_apply _
  refine ⟨u,?_⟩
  apply (sSetTopAdj.homEquiv U211 Y₉).injective
  change unit211 U211 ≫ TopCat.toSSet.map (u ≫ p₉) =
    unit211 U211 ≫ TopCat.toSSet.map (SSet.toTop.map f211)
  rw [TopCat.toSSet.map_comp,← Category.assoc,h]
  have a : f211 ≫ unit211 bar207 = u211 ≫ TopCat.toSSet.map p₉ := pullback.condition
  exact a.symm.trans (sSetTopAdj.unit.naturality f211)

theorem selectedV7211Factor (f : A ⟶ bar207) :
    (∃ u : SSet.toTop.obj A ⟶ X₀, u ≫ p₉ = SSet.toTop.map f) ↔
    ∃ a : A ⟶ U211, a ≫ f211 = f := by
  constructor
  · rintro ⟨u,h⟩
    exact ⟨pullback.lift f (adj211 u) (selectedV7211Square f u h).symm,pullback.lift_fst ..⟩
  rintro ⟨a,rfl⟩
  obtain ⟨u,e⟩ := selectedV7211Universal
  exact ⟨SSet.toTop.map a ≫ u,by rw [Category.assoc,e,SSet.toTop.map_comp]⟩

theorem selectedV7211Criterion :
    (∀ (K : SSet.{0}) (g : K ⟶ bar207),
      (∃ u : SSet.toTop.obj K ⟶ X₀, u ≫ p₉ = SSet.toTop.map g) →
        ∃ s : K ⟶ N₆, s ≫ project207 = g) ↔ ∃ c, test209 f211 c := by
  rw [selectedV7209Exact]
  constructor
  · exact fun h => h U211 f211 selectedV7211Universal
  rintro ⟨s,e⟩ K g h
  obtain ⟨a,rfl⟩ := (selectedV7211Factor g).mp h
  exact ⟨a ≫ s,by rw [Category.assoc,e]⟩

theorem selectedV7211Single (o : onto211 U211) (r : reflect211 U211) :
    ∃ c, test209 f211 c :=
  (selectedV7209Exact _).mpr ((selectedV7211Exact f211 o r).mp selectedV7211Universal)

theorem selectedV7211Retract (b : sing211 bar207 ⟶ bar207) (h : unit211 bar207 ≫ b = 𝟙 bar207)
    (t : sing211 N₆ ⟶ N₆) (e : t ≫ project207 = TopCat.toSSet.map p₉ ≫ b) :
    ∃ c, test209 f211 c := by
  apply (selectedV7209Exact _).mpr
  have a : f211 ≫ unit211 bar207 = u211 ≫ TopCat.toSSet.map p₉ := pullback.condition
  exact ⟨u211 ≫ t,by rw [Category.assoc,e,← Category.assoc,← a,Category.assoc,h,Category.comp_id]⟩

theorem selectedV7211Obstruction :
    (¬ ∃ c, test209 f211 c) ↔
      ∃ (K : SSet.{0}) (g : K ⟶ bar207),
        (∃ u : SSet.toTop.obj K ⟶ X₀, u ≫ p₉ = SSet.toTop.map g) ∧
        ¬ ∃ s : K ⟶ N₆, s ≫ project207 = g := by
  constructor
  · exact fun h => ⟨U211,f211,selectedV7211Universal,fun e =>
      h ((selectedV7209Exact f211).mpr e)⟩
  rintro ⟨K,g,l,h⟩ e
  exact h (selectedV7211Criterion.mpr e K g l)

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
#print axioms selectedV7211Pair
#print axioms selectedV7211Common
#print axioms selectedV7211Diagonal
#print axioms selectedV7211Transport
#print axioms selectedV7211Parity
#print axioms selectedV7211Colour
#print axioms selectedV7211Refine
#print axioms selectedV7211Weave
#print axioms selectedV7211Send
#print axioms selectedV7211Right
#print axioms selectedV7211Left
#print axioms selectedV7211Compute
#print axioms selectedV7211Cell
#print axioms selectedV7211Reverse
#print axioms selectedV7211Over
#print axioms selectedV7211Root
#print axioms selectedV7211LeftInv
#print axioms selectedV7211RightInv
#print axioms selectedV7211Forward
#print axioms selectedV7211Fibres
#print axioms selectedV7211Local
#print axioms selectedV7211Universal
#print axioms selectedV7211Factor
#print axioms selectedV7211Criterion
#print axioms selectedV7211Single
#print axioms selectedV7211Retract
#print axioms selectedV7211Obstruction
end
end KUOS.Architecture.QiC60KanV7211
