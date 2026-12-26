import KUOS.Architecture.QiC60ZhouyiV7_140

/-! C60 face orientations, pole action, equivariant six-line charts and descent.
Copyright Hidetoshi Itakura. The tables are reference charts, not a privileged sign. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7141
open KUOS.Architecture.QiC60SharedEdgeV7140
open KUOS.Architecture.DependentOriginationEtaV137 (spread)
open KUOS.Architecture.QiC60SharedEdgeV7139
open KUOS.Architecture.DependentOriginationEtaV155
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7137
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 180000000
noncomputable section



local notation "L₆" => Fin 6 → Bool
local notation "P₂" => Polygon × Bool
local notation "B₅" => Bool × Bool × Bool × Bool × Bool

def SelectedV7141Size : Polygon → ℕ
  | .pentagon _ => 5
  | .hexagon _ => 6

-- Around the original triangle each old edge contributes two consecutive darts.
def SelectedV7141Dart : Polygon → Fin 6 → Dart
  | .pentagon v => fun i => incidentDart v (ringSlot
      (match v with
       | .north | .lower _ => ↑i.val
       | .south | .upper _ => -(↑i.val)))
  | .hexagon (.top i) => ![.first (.northSpoke i),.second (.northSpoke i),
      .first (.upperRing i),.second (.upperRing i),
      .second (.northSpoke (i+1)),.first (.northSpoke (i+1))]
  | .hexagon (.bottom i) => ![.second (.southSpoke i),.first (.southSpoke i),
      .first (.southSpoke (i+1)),.second (.southSpoke (i+1)),
      .second (.lowerRing i),.first (.lowerRing i)]
  | .hexagon (.beltUpper i) => ![.second (.upperRing i),.first (.upperRing i),
      .first (.crossAligned i),.second (.crossAligned i),
      .second (.crossShifted i),.first (.crossShifted i)]
  | .hexagon (.beltLower i) => ![.first (.lowerRing i),.second (.lowerRing i),
      .second (.crossAligned (i+1)),.first (.crossAligned (i+1)),
      .first (.crossShifted i),.second (.crossShifted i)]

local notation "D₁" => SelectedV7141Dart
local notation "N₁" => SelectedV7141Size

def SelectedV7141Step (f : Polygon) (i : Fin 6) : Dart × Dart :=
  (D₁ f i,D₁ f (if i.val+1 = N₁ f then 0 else i+1))

def SelectedV7141Dir : Edge → Bool
  | .cross (.northSpoke _) | .cross (.upperRing _) | .cross (.crossAligned _) => true
  | .around ⟨.north,_⟩ | .around ⟨.lower _,_⟩ => true
  | _ => false

def SelectedV7141Ref (e : Edge) : Dart × Dart :=
  if SelectedV7141Dir e then edgeEndpoints e else (edgeEndpoints e).swap

def SelectedV7141Turn (b : Bool) (p : Dart × Dart) := if b then p.swap else p

local notation "Turn₁" => SelectedV7141Turn
local notation "Ref₁" => SelectedV7141Ref
local notation "Step₁" => SelectedV7141Step

theorem selectedV7141Simple :
    ∀ (f : Polygon) (i j : Fin 6), i.val < N₁ f → j.val < N₁ f →
      D₁ f i = D₁ f j → i = j := by decide +kernel

theorem selectedV7141Edges :
    Fintype.card Edge = 90 ∧ Fintype.card Link = 180 ∧
    ∀ (e : Edge) (s : Bool), ∃ i : Fin 6, i.val < N₁ (faceAt e s) ∧
      Step₁ (faceAt e s) i = Turn₁ s (Ref₁ e) := by
  exact ⟨allEdgesCount.1,allEdgesCount.2.1,by decide +kernel⟩

theorem selectedV7141Walk :
    ∀ (f : Polygon) (i : Fin 6), i.val < N₁ f →
      ∃ e : Edge, ∃ s : Bool, f = faceAt e s ∧ Step₁ f i = Turn₁ s (Ref₁ e) := by
  decide +kernel

theorem selectedV7141On (f : Polygon) (i : Fin 6) (h : i.val < N₁ f) :
    dartOnFace (D₁ f i) f := by
  obtain ⟨e,s,rfl,t⟩ := selectedV7141Walk f i h
  have u := edgeFace_endpoints _ _ (each_edge_on_faces e s)
  have v := congrArg Prod.fst t
  change D₁ _ i = _ at v
  rw [v]
  cases s <;> unfold SelectedV7141Turn SelectedV7141Ref <;> split_ifs <;>
    first | exact u.1 | exact u.2

-- The local fibre consists of the two directed traversals of this boundary.
def SelectedV7141Cycle (f : Polygon) (b : Bool) (i : Fin 6) :=
  Turn₁ b (Step₁ f i)

theorem selectedV7141Free (f : Polygon) :
    Function.Injective (SelectedV7141Cycle f) := by
  have u : ∀ (g : Polygon) (a b : Bool),
      SelectedV7141Cycle g a 0 = SelectedV7141Cycle g b 0 → a = b := by decide +kernel
  exact fun _ _ e => u f _ _ (congrFun e 0)

theorem selectedV7141Torsor (f : Polygon) (a b : Bool) :
    ∃! s : Bool, ∀ i, Turn₁ s (SelectedV7141Cycle f a i) = SelectedV7141Cycle f b i := by
  refine ⟨a != b,?_,?_⟩
  · cases a <;> cases b <;> intro i <;> rfl
  · intro s h
    have k : (s != a) = b := by
      apply selectedV7141Free f
      funext i
      rw [← h i]
      cases a <;> cases s <;> rfl
    cases a <;> cases b <;> cases s <;> first | rfl | contradiction

def SelectedV7141Compatible (x : Polygon → Bool) :=
  ∀ e : Edge, Turn₁ (x (faceAt e false)) (Ref₁ e) =
    (Turn₁ (x (faceAt e true)) (Ref₁ e).swap).swap

local notation "Ok₁" => SelectedV7141Compatible

theorem selectedV7141Across :
    ∀ (e : Edge) (a b : Bool), Turn₁ a (Ref₁ e) =
      (Turn₁ b (Ref₁ e).swap).swap ↔ a = b := by decide +kernel

theorem selectedV7141Global (x : Polygon → Bool) :
    Ok₁ x ↔ ∀ f g, x f = x g := by
  constructor
  · intro h f
    apply spread (fun g => x f = x g) f rfl
    rintro ⟨e,b⟩ t
    have u := (selectedV7141Across e _ _).mp (h e)
    cases b
    · exact t.trans u
    · exact t.trans u.symm
  · exact fun h e => (selectedV7141Across e _ _).mpr (h _ _)

def SelectedV7141Sections : Bool ≃ {x : Polygon → Bool // Ok₁ x} where
  toFun b := ⟨fun _ => b,(selectedV7141Global _).mpr (fun _ _ => rfl)⟩
  invFun x := x.val (.pentagon .north)
  left_inv _ := rfl
  right_inv x := Subtype.ext (funext fun f =>
    (selectedV7141Global _).mp x.property (.pentagon .north) f)

theorem selectedV7141Count :
    Fintype.card (P₂) = 64 ∧ Nonempty (Fin 2 ≃ {x : Polygon → Bool // Ok₁ x}) := by
  refine ⟨by rw [Fintype.card_prod,face_card]; decide,?_⟩
  exact ⟨(Fintype.equivOfCardEq (show Fintype.card (Fin 2) = Fintype.card Bool by decide)).trans
    SelectedV7141Sections⟩

def SelectedV7141Pole : Polygon → Polygon
  | .pentagon v => .pentagon (pole v)
  | .hexagon t => .hexagon (flipFace t)

local notation "P₁" => SelectedV7141Pole

theorem selectedV7141Pole (f : Polygon) : P₁ (P₁ f) = f ∧ P₁ f ≠ f := by
  constructor
  · cases f with
    | pentagon v => exact congrArg Polygon.pentagon (poleTwice v)
    | hexagon t => exact congrArg Polygon.hexagon (faceTwice t)
  · exact (show ∀ g, P₁ g ≠ g by decide) f

-- The physical half-turn preserves the chosen cyclic directions up to a shift.
theorem selectedV7141Rotation :
    ∀ (f : Polygon) (i : Fin 6), i.val < N₁ f →
      ∃ j : Fin 6, j.val < N₁ (P₁ f) ∧
        Step₁ (P₁ f) j = (flipDart (Step₁ f i).1,flipDart (Step₁ f i).2) := by
  decide +kernel

def SelectedV7141Exchange (x : P₂) : P₂ := (P₁ x.1,x.2)
def SelectedV7141Back (x : P₂) : P₂ := (x.1,!x.2)

local notation "E₁" => SelectedV7141Exchange
local notation "B₁" => SelectedV7141Back
local notation "O₁" => SelectedV7140Opp
local notation "V₁" => SelectedV7140Rev

theorem selectedV7141Independent (x : P₂) :
    E₁ (E₁ x) = x ∧ B₁ (B₁ x) = x ∧ E₁ (B₁ x) = B₁ (E₁ x) ∧
      E₁ x ≠ x ∧ B₁ x ≠ x ∧ E₁ (B₁ x) ≠ x := by
  obtain ⟨f,b⟩ := x
  simp [SelectedV7141Exchange,SelectedV7141Back,(selectedV7141Pole f).1,
    (selectedV7141Pole f).2]

-- A five-bit numbering is arbitrary. The first line records the orientation.
def SelectedV7141Number : Polygon ≃ (B₅) :=
  Fintype.equivOfCardEq (by rw [face_card]; decide)

def SelectedV7141Pack : ((B₅) × Bool) ≃ (L₆) where
  toFun z := ![z.2,z.2 != z.1.1,z.2 != z.1.2.1,z.2 != z.1.2.2.1,
    z.2 != z.1.2.2.2.1,z.2 != z.1.2.2.2.2]
  invFun x := ((x 0 != x 1,x 0 != x 2,x 0 != x 3,x 0 != x 4,x 0 != x 5),x 0)
  left_inv := by decide +kernel
  right_inv x := by
    have t : ∀ a b : Bool, (a != (a != b)) = b := by decide
    funext i
    fin_cases i
    · rfl
    · exact t (x 0) (x 1)
    · exact t (x 0) (x 2)
    · exact t (x 0) (x 3)
    · exact t (x 0) (x 4)
    · exact t (x 0) (x 5)

def SelectedV7141Chart (n : Polygon ≃ (B₅)) : (P₂) ≃ (L₆) :=
  (Equiv.prodCongr n (Equiv.refl Bool)).trans SelectedV7141Pack

local notation "Chart₁" => SelectedV7141Chart

theorem selectedV7141Opp (n : Polygon ≃ (B₅)) (x : P₂) :
    Chart₁ n (B₁ x) = O₁ (Chart₁ n x) := by
  have t : ∀ z : (B₅) × Bool, ∀ i : Fin 6,
      SelectedV7141Pack (z.1,!z.2) i = !(SelectedV7141Pack z i) := by decide +kernel
  exact funext (t (n x.1,x.2))

def SelectedV7141View : (Polygon × C60PolarEnd) ≃ (P₂) where
  toFun z := (z.1,match z.2 with | .north => false | .south => true)
  invFun z := (z.1,if z.2 then .south else .north)
  left_inv := by rintro ⟨f,p⟩; cases p <;> rfl
  right_inv := by rintro ⟨f,b⟩; cases b <;> rfl

theorem selectedV7141View (f : Polygon) (p : C60PolarEnd) :
    SelectedV7141View (f,c60PolarOpposite p) = B₁ (SelectedV7141View (f,p)) ∧
    SelectedV7141View (P₁ f,p) = E₁ (SelectedV7141View (f,p)) := by
  cases p <;> exact ⟨rfl,rfl⟩

def SelectedV7141Compare (n : Polygon ≃ (B₅)) (e f : Edge) :
    (Polygon × C60PolarEnd) ≃
      ({p : C60FourImage × C60FourImage // SelectedV7140Common e p} ×
       {p : C60FourImage × C60FourImage // SelectedV7140Common f p}) :=
  ((SelectedV7141View.trans (Chart₁ n)).trans SelectedV7140Lines.symm).trans
    (SelectedV7140TwoEdges e f)

theorem selectedV7141NoRev (q : (P₂) ≃ (L₆)) (r : (P₂) → (P₂))
    (free : ∀ x, r x ≠ x) : ¬ ∀ x, q (r x) = V₁ (q x) := by
  intro h
  obtain ⟨x,e⟩ := q.surjective (fun _ => false)
  apply free x
  apply q.injective
  rw [h,e]
  rfl

-- A face symmetry transports to a permutation commuting with complement.
def SelectedV7141Transport (n : Polygon ≃ (B₅)) (g : Polygon ≃ Polygon) :
    (L₆) ≃ (L₆) :=
  ((Chart₁ n).symm.trans (Equiv.prodCongr g (Equiv.refl Bool))).trans (Chart₁ n)

theorem selectedV7141Transport (n : Polygon ≃ (B₅)) (g : Polygon ≃ Polygon)
    (x : P₂) :
    SelectedV7141Transport n g (Chart₁ n x) = Chart₁ n (g x.1,x.2) := by
  obtain ⟨f,b⟩ := x
  simp [SelectedV7141Transport]

theorem selectedV7141Central (n : Polygon ≃ (B₅)) (g : Polygon ≃ Polygon) (x : L₆) :
    SelectedV7141Transport n g (O₁ x) = O₁ (SelectedV7141Transport n g x) := by
  obtain ⟨p,rfl⟩ := (Chart₁ n).surjective x
  rw [← selectedV7141Opp,selectedV7141Transport,selectedV7141Transport,← selectedV7141Opp]
  rfl

local notation "Ch₁" => SelectedV7140Change

theorem selectedV7141Triangle (x : L₆) (i j k : Fin 6) :
    Ch₁ j (Ch₁ i x) ≠ Ch₁ k x := by
  intro h
  by_cases e : j = i
  · subst j
    rw [(selectedV7140Change x i i).2.2.1] at h
    have t := congrFun h k
    rw [(selectedV7140Change x k k).1] at t
    cases b : x k <;> simp [b] at t
  · by_cases w : j = k
    · subst k
      have t := congrFun h i
      cases z : x i <;> simp [SelectedV7140Change,Ne.symm e,z] at t
    · have t := congrFun h j
      cases z : x j <;> simp [SelectedV7140Change,e,w,z] at t

-- A real dual triangle prevents even a non-injective universal one-line rule.
theorem selectedV7141NoGo (q : Polygon → (L₆)) :
    ¬ ∀ e : Edge, ∃ i : Fin 6, q (faceAt e true) = Ch₁ i (q (faceAt e false)) := by
  intro h
  obtain ⟨i,a⟩ := h (.around ⟨.north,.s0⟩)
  obtain ⟨j,b⟩ := h (.cross (.northSpoke 0))
  obtain ⟨k,c⟩ := h (.around ⟨.north,.s4⟩)
  change q (.hexagon (.top 0)) = Ch₁ i (q (.pentagon .north)) at a
  change q (.hexagon (.top 4)) = Ch₁ j (q (.hexagon (.top 0))) at b
  change q (.hexagon (.top 4)) = Ch₁ k (q (.pentagon .north)) at c
  rw [a] at b
  exact selectedV7141Triangle _ i j k (b.symm.trans c)

-- Relative readings change covariantly when a local pole convention changes.
def SelectedV7141Gauge (p x : Polygon → Bool) : Polygon → Bool := fun f => p f != x f
local notation "Ga₁" => SelectedV7141Gauge

theorem selectedV7141Gauge (p q x : Polygon → Bool) :
    Ga₁ p (Ga₁ p x) = x ∧ Ga₁ (Ga₁ p q) (Ga₁ p x) = Ga₁ q x := by
  have a : ∀ i j : Bool, (i != (i != j)) = j := by decide
  have b : ∀ i j k : Bool, ((i != j) != (i != k)) = (j != k) := by decide
  exact ⟨funext fun f => a (p f) (x f),funext fun f => b (p f) (q f) (x f)⟩

set_option backward.isDefEq.respectTransparency false
section Descent
variable {I : Type} (U : I → Set Polygon) (cover : ∀ f, ∃ i, f ∈ U i)
  (p y : I → Polygon → Bool)

include cover in
theorem selectedV7141Glue :
    (∀ i j f, f ∈ U i → f ∈ U j → Ga₁ (p i) (y i) f = Ga₁ (p j) (y j) f) ↔
    ∃! x : Polygon → Bool, ∀ i,
      SelectedV7140Eta (U i) (Ga₁ (p i) x) = SelectedV7140Eta (U i) (y i) := by
  have e (x : Polygon → Bool) (i : I) :
      SelectedV7140Eta (U i) x = SelectedV7140Eta (U i) (Ga₁ (p i) (y i)) ↔
      SelectedV7140Eta (U i) (Ga₁ (p i) x) = SelectedV7140Eta (U i) (y i) := by
    rw [selectedV7140Eta,selectedV7140Eta]
    have b : ∀ a u v : Bool, u = (a != v) ↔ (a != u) = v := by decide
    exact forall_congr' fun f => forall_congr' fun _ => b _ _ _
  refine (selectedV7140Glue U cover (fun i => Ga₁ (p i) (y i))).trans ?_
  have t : (fun x => ∀ i, SelectedV7140Eta (U i) x =
      SelectedV7140Eta (U i) (Ga₁ (p i) (y i))) =
      (fun x => ∀ i, SelectedV7140Eta (U i) (Ga₁ (p i) x) = SelectedV7140Eta (U i) (y i)) :=
    funext fun x => propext (forall_congr' (e x))
  exact iff_of_eq (congrArg ExistsUnique t)

include cover in
theorem selectedV7141Eta (edge : ∀ e : Edge, ∃ i, faceAt e false ∈ U i ∧ faceAt e true ∈ U i)
    (same : ∀ i j f, f ∈ U i → f ∈ U j → Ga₁ (p i) (y i) f = Ga₁ (p j) (y j) f)
    (localOk : ∀ i (e : Edge), faceAt e false ∈ U i → faceAt e true ∈ U i →
      Ga₁ (p i) (y i) (faceAt e false) = Ga₁ (p i) (y i) (faceAt e true)) :
    ∃! x : Polygon → Bool, Ok₁ x ∧ ∀ i,
      SelectedV7140Eta (U i) (Ga₁ (p i) x) = SelectedV7140Eta (U i) (y i) := by
  obtain ⟨x,h,u⟩ := (selectedV7141Glue U cover p y).mp same
  refine ⟨x,⟨?_,h⟩,fun z hz => u z hz.2⟩
  intro e
  obtain ⟨i,a,b⟩ := edge e
  have eq (f : Polygon) (hf : f ∈ U i) : x f = Ga₁ (p i) (y i) f := by
    have t := (selectedV7140Eta _ _ _).mp (h i) f hf
    exact (congrFun (selectedV7141Gauge (p i) (p i) x).1 f).symm.trans
      (congrArg (fun v => p i f != v) t)
  exact (selectedV7141Across e _ _).mpr ((eq _ a).trans ((localOk i e a b).trans (eq _ b).symm))
end Descent

-- With the reverse sign the edge slots are read in reverse order as well.
def SelectedV7141Trace (f : Polygon) (b : Bool) (i : Fin 6) :=
  SelectedV7141Cycle f b (if b then ⟨(N₁ f - 1 - i.val) % 6,by omega⟩ else i)

theorem selectedV7141Closed :
    ∀ (f : Polygon) (b : Bool) (i : Fin 6), i.val < N₁ f →
      (SelectedV7141Trace f b i).2 =
        (SelectedV7141Trace f b (if i.val+1 = N₁ f then 0 else i+1)).1 := by
  decide +kernel

-- Incidence symmetries with locally recorded traversal signs cannot choose
-- to reverse only some faces. The target edge may interchange its two sides.
def SelectedV7141Map (d : Dart ≃ Dart) (z : Dart × Dart) := (d z.1,d z.2)

def SelectedV7141Lift (g : Polygon ≃ Polygon) (d : Dart ≃ Dart) (s : Polygon → Bool) :=
  ∀ e : Edge, ∃ h : Edge, ∃ b : Bool, ∀ i : Bool,
    g (faceAt e i) = faceAt h (i != b) ∧
    SelectedV7141Map d (Turn₁ i (Ref₁ e)) =
      Turn₁ (s (faceAt e i)) (Turn₁ (i != b) (Ref₁ h))

theorem selectedV7141Uniform (g : Polygon ≃ Polygon) (d : Dart ≃ Dart) (s : Polygon → Bool)
    (h : SelectedV7141Lift g d s) : ∃! b, ∀ f, s f = b := by
  have u : Ok₁ s := by
    intro e
    obtain ⟨k,b,t⟩ := h e
    have a := (t false).2
    have c := (t true).2
    have w : Turn₁ (s (faceAt e false)) (Turn₁ (false != b) (Ref₁ k)) =
        (Turn₁ (s (faceAt e true)) (Turn₁ (true != b) (Ref₁ k))).swap := by
      rw [← a,← c]
      rfl
    have z : ∀ (r : Edge) (i j m : Bool), Turn₁ i (Turn₁ (false != m) (Ref₁ r)) =
        (Turn₁ j (Turn₁ (true != m) (Ref₁ r))).swap → i = j := by decide +kernel
    exact (selectedV7141Across e _ _).mpr (z k _ _ b w)
  exact ⟨s (.pentagon .north),fun f => (selectedV7141Global s).mp u f _,
    fun _ t => (t (.pentagon .north)).symm⟩

def SelectedV7141PoleEquiv : Polygon ≃ Polygon where
  toFun := P₁
  invFun := P₁
  left_inv f := (selectedV7141Pole f).1
  right_inv f := (selectedV7141Pole f).1

def SelectedV7141DartEquiv : Dart ≃ Dart where
  toFun := flipDart
  invFun := flipDart
  left_inv := dartTwice
  right_inv := dartTwice

def SelectedV7141EdgeMap : Edge → Edge
  | .cross e => .cross (flipEdge e)
  | .around a => .around ⟨pole a.center,ringSlot (-slotIndex (slotNext a.slot))⟩

theorem selectedV7141HalfTurn :
    SelectedV7141Lift SelectedV7141PoleEquiv SelectedV7141DartEquiv (fun _ => false) := by
  have t : ∀ e : Edge, ∃ b : Bool, ∀ i : Bool,
      P₁ (faceAt e i) = faceAt (SelectedV7141EdgeMap e) (i != b) ∧
      SelectedV7141Map SelectedV7141DartEquiv (Turn₁ i (Ref₁ e)) =
        Turn₁ (i != b) (Ref₁ (SelectedV7141EdgeMap e)) := by decide +kernel
  exact fun e => ⟨SelectedV7141EdgeMap e,t e⟩

-- No relabeling makes the actual pole half-turn a mere permutation of six positions.
theorem selectedV7141NoPermutation (q : (P₂) ≃ (L₆)) (σ : Fin 6 ≃ Fin 6) :
    ¬ ∀ x i, q (E₁ x) i = q x (σ i) := by
  intro h
  obtain ⟨x,e⟩ := q.surjective (fun _ => false)
  apply (selectedV7141Independent x).2.2.2.1
  apply q.injective
  funext i
  rw [h,e]

theorem selectedV7141Action (n : Polygon ≃ (B₅)) (g h : Polygon ≃ Polygon) (x : L₆) :
    SelectedV7141Transport n (g.trans h) x =
      SelectedV7141Transport n h (SelectedV7141Transport n g x) := by
  obtain ⟨p,rfl⟩ := (Chart₁ n).surjective x
  rw [selectedV7141Transport,selectedV7141Transport,selectedV7141Transport]
  rfl

#print axioms SelectedV7141Size
#print axioms SelectedV7141Dart
#print axioms SelectedV7141Step
#print axioms SelectedV7141Dir
#print axioms SelectedV7141Ref
#print axioms SelectedV7141Turn
#print axioms selectedV7141Simple
#print axioms selectedV7141Edges
#print axioms selectedV7141Walk
#print axioms selectedV7141On
#print axioms SelectedV7141Cycle
#print axioms selectedV7141Free
#print axioms selectedV7141Torsor
#print axioms SelectedV7141Compatible
#print axioms selectedV7141Across
#print axioms selectedV7141Global
#print axioms SelectedV7141Sections
#print axioms selectedV7141Count
#print axioms SelectedV7141Pole
#print axioms selectedV7141Pole
#print axioms selectedV7141Rotation
#print axioms SelectedV7141Exchange
#print axioms SelectedV7141Back
#print axioms selectedV7141Independent
#print axioms SelectedV7141Number
#print axioms SelectedV7141Pack
#print axioms SelectedV7141Chart
#print axioms selectedV7141Opp
#print axioms SelectedV7141View
#print axioms selectedV7141View
#print axioms SelectedV7141Compare
#print axioms selectedV7141NoRev
#print axioms SelectedV7141Transport
#print axioms selectedV7141Transport
#print axioms selectedV7141Central
#print axioms selectedV7141Triangle
#print axioms selectedV7141NoGo
#print axioms SelectedV7141Gauge
#print axioms selectedV7141Gauge
#print axioms selectedV7141Glue
#print axioms selectedV7141Eta
#print axioms SelectedV7141Trace
#print axioms selectedV7141Closed
#print axioms SelectedV7141Map
#print axioms SelectedV7141Lift
#print axioms selectedV7141Uniform
#print axioms SelectedV7141PoleEquiv
#print axioms SelectedV7141DartEquiv
#print axioms SelectedV7141EdgeMap
#print axioms selectedV7141HalfTurn
#print axioms selectedV7141NoPermutation
#print axioms selectedV7141Action

end
end KUOS.Architecture.QiC60SharedEdgeV7141
