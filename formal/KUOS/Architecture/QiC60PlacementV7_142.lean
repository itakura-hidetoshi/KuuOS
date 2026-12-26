import KUOS.Architecture.QiC60OrientationV7_141

/-! Incidence charts, single-line bounds, physical actions and joint descent.
Copyright Hidetoshi Itakura. Calendar and five-bit labels are relative charts. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7142
open KUOS.Architecture.QiC60SharedEdgeV7141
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


local notation "Ex₂" => SelectedV7141Exchange
local notation "Bk₂" => SelectedV7141Back
local notation "Ch₂" => SelectedV7140Change
local notation "Op₂" => SelectedV7140Opp
local notation "W₂" => SelectedV7134Optimal

def SelectedV7142Orbit (x : P₂) (u : C60FourImage) : P₂ :=
  let a := flagsEquiv.symm u
  let y := if a.1 then Ex₂ x else x
  if a.2 then Bk₂ y else y

def SelectedV7142Toggle (u : C60FourImage) (a : Bool) :=
  let y := flagsEquiv.symm u
  flagsEquiv (if a then (y.1,!y.2) else (!y.1,y.2))

theorem selectedV7142Equivariant (x : P₂) (u : C60FourImage) :
    SelectedV7142Orbit x (SelectedV7142Toggle u false) = Ex₂ (SelectedV7142Orbit x u) ∧
    SelectedV7142Orbit x (SelectedV7142Toggle u true) = Bk₂ (SelectedV7142Orbit x u) := by
  obtain ⟨⟨i,j⟩,rfl⟩ := flagsEquiv.surjective u
  simp only [SelectedV7142Orbit,SelectedV7142Toggle,Equiv.symm_apply_apply]
  obtain ⟨f,b⟩ := x
  cases i <;> cases j <;> simp [SelectedV7141Exchange,SelectedV7141Back,(selectedV7141Pole f).1]

theorem selectedV7142Free (x : P₂) : Function.Injective (SelectedV7142Orbit x) := by
  intro a b h
  obtain ⟨⟨i,j⟩,rfl⟩ := flagsEquiv.surjective a
  obtain ⟨⟨k,l⟩,rfl⟩ := flagsEquiv.surjective b
  obtain ⟨f,s⟩ := x
  have u := (selectedV7141Pole f).2
  cases i <;> cases j <;> cases k <;> cases l <;> cases s <;>
    first | rfl | simp [SelectedV7142Orbit,SelectedV7141Exchange,SelectedV7141Back,u,Ne.symm u] at h

def SelectedV7142Four (x : P₂) : C60FourImage ≃ Set.range (SelectedV7142Orbit x) :=
  Equiv.ofInjective _ (selectedV7142Free x)

def SelectedV7142Real (x : P₂) (e : Edge) :
    Set.range (SelectedV7142Orbit x) ≃ Set.range (c60FourImageActualFlag e) :=
  (SelectedV7142Four x).symm.trans (Equiv.ofInjective _ (c60FourImageActualFlag_injective e))

-- Twenty-four cyclic slots, not astronomical dates. Half a year exchanges sides.
def SelectedV7142Season (i : Fin 24) : Vertex × Bool :=
  (SelectedV7132Branch ⟨i.val%12,by omega⟩,decide (12 ≤ i.val))

theorem selectedV7142Season :
    Function.Bijective SelectedV7142Season ∧
    (∀ i, SelectedV7142Season (i+12) =
      ((SelectedV7142Season i).1,!(SelectedV7142Season i).2)) ∧
    ∀ i : Fin 24, let e := endpoints (SelectedV7132Spine ⟨i.val%12,by omega⟩)
         let a := (SelectedV7142Season i).1
         let b := (SelectedV7142Season (i+1)).1
         (e.1 = a ∧ e.2 = b) ∨ (e.1 = b ∧ e.2 = a) := by
  have h : ∀ i j, SelectedV7142Season i = SelectedV7142Season j → i = j := by decide +kernel
  exact ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun _ _ => h _ _,by decide⟩,
    by decide +kernel,by decide +kernel⟩

-- Pole type × belt type × pentagonal coordinate × side.
def SelectedV7142Hex (z : (Bool × Bool × ZMod 5) × Bool) : Triangle × Bool :=
  ((match z.1 with
    | (false,false,i) => .top i
    | (false,true,i) => .bottom i
    | (true,false,i) => .beltUpper i
    | (true,true,i) => .beltLower i),z.2)

theorem selectedV7142Hex :
    Function.Bijective SelectedV7142Hex ∧ Fintype.card (Triangle × Bool) = 40 ∧
    ∀ a b i c, SelectedV7142Hex ((a,!b,-i-1),c) =
      (flipFace (SelectedV7142Hex ((a,b,i),c)).1,c) := by
  have h : ∀ i j, SelectedV7142Hex i = SelectedV7142Hex j → i = j := by decide +kernel
  exact ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun _ _ => h _ _,by decide⟩,
    by decide,by decide +kernel⟩

def SelectedV7142One (x y : L₆) : ℕ :=
  if ∃ i : Fin 6, ∀ j : Fin 6, Ch₂ i x j = y j then 1 else 0

local notation "One₂" => SelectedV7142One

def SelectedV7142Score (q : Polygon → (L₆)) :=
  ∑ e : Edge, One₂ (q (faceAt e false)) (q (faceAt e true))

def SelectedV7142Number : Polygon → (B₅)
  | .pentagon .north => (false,true,false,false,false)
  | .pentagon .south => (false,false,false,true,true)
  | .pentagon (.upper i) => ![(false,false,true,false,false),(false,false,false,true,false),(false,true,true,true,false),(true,true,false,true,true),(true,true,true,false,false)] ⟨i.val, i.isLt⟩
  | .pentagon (.lower i) => ![(true,false,true,false,true),(true,false,false,true,false),(true,false,true,true,true),(false,true,true,true,true),(false,true,false,false,true)] ⟨i.val, i.isLt⟩
  | .hexagon (.top i) => ![(false,false,false,false,false),(false,true,false,true,false),(true,true,false,true,false),(true,true,false,false,false),(false,true,true,false,false)] ⟨i.val, i.isLt⟩
  | .hexagon (.bottom i) => ![(true,false,false,false,true),(true,false,false,true,true),(false,false,true,true,true),(false,true,false,true,true),(false,false,false,false,true)] ⟨i.val, i.isLt⟩
  | .hexagon (.beltUpper i) => ![(true,false,true,false,false),(false,false,true,true,false),(true,true,true,true,false),(true,true,false,false,true),(false,true,true,false,true)] ⟨i.val, i.isLt⟩
  | .hexagon (.beltLower i) => ![(true,false,false,false,false),(true,false,true,true,false),(true,true,true,true,true),(true,true,true,false,true),(false,false,true,false,true)] ⟨i.val, i.isLt⟩

def SelectedV7142Layout : Polygon ≃ (B₅) :=
  Equiv.ofBijective SelectedV7142Number (by
    have h : ∀ i j, SelectedV7142Number i = SelectedV7142Number j → i = j := by decide +kernel
    exact (Fintype.bijective_iff_injective_and_card _).mpr ⟨fun _ _ => h _ _,by decide⟩)

theorem selectedV7142Witness :
    ∀ b, SelectedV7142Score (fun f => SelectedV7141Chart SelectedV7142Layout (f,b)) = 56 := by
  decide +kernel

-- Double count one-line edges at the sixty corners.
def SelectedV7142Wire (z : AroundEdge × Fin 3) : Link :=
  let v := z.1.center
  let s := slotNext z.1.slot
  let d := incidentDart v s
  match z.2.val with
  | 0 => (.around z.1,false)
  | 1 => (.around ⟨v,s⟩,true)
  | _ => (.cross d.edge,match d with | .first _ => false | .second _ => true)

local notation "Wire₂" => SelectedV7142Wire
def SelectedV7142Wires : (AroundEdge × Fin 3) ≃ Link :=
  Equiv.ofBijective Wire₂ (by
    have t : ∀ a b, Wire₂ a = Wire₂ b → a = b := by decide +kernel
    exact (Fintype.bijective_iff_injective_and_card _).mpr ⟨fun _ _ => t _ _,by decide⟩)

theorem selectedV7142Corners :
    ∀ a, let e := (Wire₂ (a,0)).1
         let f := (Wire₂ (a,1)).1
         let g := (Wire₂ (a,2)).1
         faceAt e false = faceAt f false ∧
         ((faceAt g false = faceAt e true ∧ faceAt g true = faceAt f true) ∨
          (faceAt g true = faceAt e true ∧ faceAt g false = faceAt f true)) := by decide +kernel

theorem selectedV7142Tri (x y z : L₆) : One₂ x y + One₂ x z + One₂ y z ≤ 2 := by
  unfold SelectedV7142One
  split_ifs with a b c
  · obtain ⟨i,hi⟩ := a
    obtain ⟨k,hk⟩ := b
    obtain ⟨j,hj⟩ := c
    exact False.elim (selectedV7141Triangle x i j k (by
      rw [funext hi,funext hj,funext hk]))
  all_goals decide

theorem selectedV7142Upper (q : Polygon → (L₆)) : SelectedV7142Score q ≤ 60 := by
  let s := fun e : Edge => One₂ (q (faceAt e false)) (q (faceAt e true))
  have localBound (a : AroundEdge) : (∑ j : Fin 3, s (Wire₂ (a,j)).1) ≤ 2 := by
    rw [Fin.sum_univ_three]
    unfold s
    obtain ⟨p,h⟩ := selectedV7142Corners a
    rw [← p]
    rcases h with ⟨u,v⟩|⟨u,v⟩
    · rw [u,v]
      exact selectedV7142Tri _ _ _
    · rw [u,v,add_comm (One₂ _ _) (One₂ _ _)]
      exact selectedV7142Tri _ _ _
  have t : (∑ z : Link, s z.1) ≤ 120 := by
    rw [← Equiv.sum_comp SelectedV7142Wires (fun z : Link => s z.1),Fintype.sum_prod_type]
    have m := Finset.sum_le_sum (s := Finset.univ) (fun i _ => localBound i)
    rw [Finset.sum_const,Finset.card_univ,show Fintype.card AroundEdge = 60 by decide] at m
    exact m
  rw [Fintype.sum_prod_type] at t
  simp only [Finset.sum_const,Finset.card_univ,Fintype.card_bool,smul_eq_mul,
    ← Finset.mul_sum] at t
  change (∑ e, s e) ≤ 60
  omega

-- A known edge-difference field is integrated up to a single global XOR.
def SelectedV7142Delta (q : Polygon → (L₆)) (e : Edge) (i : Fin 6) :=
  q (faceAt e false) i != q (faceAt e true) i

theorem selectedV7142Rigid (q r : Polygon → (L₆)) :
    SelectedV7142Delta q = SelectedV7142Delta r ↔
      ∃! b : L₆, ∀ f i, r f i = (b i != q f i) := by
  have law : ∀ a b c d : Bool, (a != b) = (c != d) ↔ (c != a) = (d != b) := by decide
  have undo : ∀ a b c : Bool, a = (b != c) ↔ (a != c) = b := by decide
  constructor
  · intro h
    let root : Polygon := .pentagon .north
    let s := fun (i : Fin 6) (f : Polygon) => r f i != q f i
    have t (i : Fin 6) : SelectedV7141Compatible (s i) :=
      fun e => (selectedV7141Across _ _ _).mpr ((law _ _ _ _).mp (congrFun (congrFun h e) i))
    refine ⟨fun i => s i root,fun f i => (undo _ _ _).mpr
      ((selectedV7141Global _).mp (t i) f root),?_⟩
    intro b hb
    exact funext fun i => ((undo _ _ _).mp (hb root i)).symm
  · rintro ⟨b,h,_⟩
    funext e i
    exact (law _ _ _ _).mpr (((undo _ _ _).mp (h (faceAt e false) i)).trans
      ((undo _ _ _).mp (h (faceAt e true) i)).symm)

-- Test whether a transported symmetry is a signed coordinate permutation.
def SelectedV7142Signed (σ : Equiv.Perm (Fin 6)) (b x : L₆) : L₆ :=
  fun i => b i != x (σ i)

theorem selectedV7142Signed (g : Equiv.Perm Polygon) (q : Polygon → (L₆))
    (σ : Equiv.Perm (Fin 6)) :
    SelectedV7142Delta (fun f i => q f (σ i)) = SelectedV7142Delta (q ∘ g) ↔
      ∃! b : L₆, ∀ f, q (g f) = SelectedV7142Signed σ b (q f) := by
  rw [selectedV7142Rigid]
  have eq : (fun b : L₆ => ∀ f i, q (g f) i = (b i != q f (σ i))) =
      (fun b => ∀ f, q (g f) = SelectedV7142Signed σ b (q f)) := by
    funext b
    exact propext (forall_congr' fun _ => ⟨fun a => funext a,fun a => congrFun a⟩)
  exact iff_of_eq (congrArg ExistsUnique eq)

local notation "Q₂" => SelectedV7141Chart SelectedV7142Layout
theorem selectedV7142Broken :
    ¬ ∃ (σ : Equiv.Perm (Fin 6)) (b : L₆), ∀ f,
      Q₂ (SelectedV7141Pole f,false) = SelectedV7142Signed σ b (Q₂ (f,false)) := by
  rintro ⟨σ,b,h⟩
  let q := fun f => Q₂ (f,false)
  have e := (selectedV7142Signed SelectedV7141PoleEquiv q σ).mpr
    ⟨b,h,fun c hc => by
      funext i
      have u := congrFun ((hc (.pentagon .north)).symm.trans (h (.pentagon .north))) i
      exact (show ∀ a d t : Bool, (a != t) = (d != t) → a = d by decide) _ _ _ u⟩
  let a : Edge := .around ⟨.north,.s4⟩
  have single : ∀ i : Fin 6, SelectedV7142Delta q a i = true → i = 3 := by
    unfold q a
    decide +kernel
  have t : ∀ j : Fin 6, j = 1 ∨ j = 4 → σ j = 3 := by
    intro j hj
    apply single
    change SelectedV7142Delta (fun f i => q f (σ i)) a j = true
    rw [e]
    rcases hj with rfl|rfl <;> unfold q a <;> decide +kernel
  exact (by decide : (1 : Fin 6) ≠ 4) (σ.injective ((t 1 (Or.inl rfl)).trans (t 4 (Or.inr rfl)).symm))

def SelectedV7142At (d : Dart) (i : Fin 3) : Polygon :=
  match i.val with
  | 0 => .pentagon d.endpoint
  | 1 => .hexagon (incidentFaces d.edge).1
  | _ => .hexagon (incidentFaces d.edge).2

def SelectedV7142Port (t : Fin 60) (i : Fin 3 × Bool) :=
  Q₂ (SelectedV7142At (W₂ t) i.1,i.2)

theorem selectedV7142Incidence (t : Fin 60) :
    Function.Injective (SelectedV7142Port t) ∧
    ∀ z : P₂, dartOnFace (W₂ t) z.1 ↔ ∃ i, SelectedV7142Port t i = Q₂ z := by
  have inj : ∀ d i j, SelectedV7142At d i = SelectedV7142At d j → i = j := by decide +kernel
  have mem (d : Dart) (p : Polygon) : dartOnFace d p ↔ ∃ i, SelectedV7142At d i = p := by
    cases p with
    | pentagon v =>
      exact (show ∀ a : Dart, ∀ b : Vertex, a.endpoint = b ↔
        ∃ i, SelectedV7142At a i = .pentagon b by decide +kernel) d v
    | hexagon v =>
      exact (show ∀ a : Dart, ∀ b : Triangle, a.edge ∈ triangleEdges b ↔
        ∃ i, SelectedV7142At a i = .hexagon b by decide +kernel) d v
  constructor
  · intro i j h
    have u := (SelectedV7141Chart SelectedV7142Layout).injective h
    have k := congrArg Prod.fst u
    have j₂ := congrArg Prod.snd u
    exact Prod.ext (inj (W₂ t) i.1 j.1 k) j₂
  · rintro ⟨p,b⟩
    rw [mem]
    constructor
    · rintro ⟨i,rfl⟩
      exact ⟨(i,b),rfl⟩
    · rintro ⟨i,e⟩
      have k := congrArg Prod.fst ((SelectedV7141Chart SelectedV7142Layout).injective e)
      exact ⟨i.1,k⟩

def SelectedV7142Step (t : Fin 60) (x y : Fin 3 × Bool) (j : Fin 6) :=
  SelectedV7135Walk (SelectedV7135Road t) (W₂ t) = some (W₂ (t+1)) ∧
  Ch₂ j (SelectedV7142Port t x) = SelectedV7142Port (t+1) y

theorem selectedV7142Example :
    SelectedV7142Step 6 (0,false) (1,false) 4 := by
  refine ⟨(selectedV7135Roads _).1,?_⟩
  funext i
  fin_cases i <;> decide +kernel

theorem selectedV7142Joint (i : Fin 60) (x y : Fin 3 × Bool) (j : Fin 6)
    (h : SelectedV7142Step i x y j) (hit : i ∈ SelectedV7134Hits W₂) :
    Ch₂ j (SelectedV7142Port (i+1) y) = SelectedV7142Port i x ∧
    5 ≤ (SelectedV7135Road (i+24)).length ∧ 5 ≤ (SelectedV7135Road (i+36)).length ∧
    ∃ v k, W₂ i = selectedV7123Pent v k ∧
      ((W₂ (i+24) = selectedV7123Pent v (controlPhase k) ∧ W₂ (i+36) = selectedV7123Pent v (k-2)) ∨
       (W₂ (i+36) = selectedV7123Pent v (controlPhase k) ∧ W₂ (i+24) = selectedV7123Pent v (k-2))) ∧
      rotation 2 k = rotation 1 (rotation 1 k) ∧
      directControlPath k ≠ twoGenerationPath k ∧
      pathShift (directControlPath k) ≠ pathShift (twoGenerationPath k) := by
  refine ⟨by rw [← h.2]; exact (selectedV7140Change _ _ j).2.2.1,?_⟩
  exact selectedV7139Phase W₂ ⟨SelectedV7132Branch,fun _ _ => selectedV7132Twelve.2.1 _ _⟩
    selectedV7134Sharp.1 selectedV7134Sharp.2.1 selectedV7136Frames.1
    SelectedV7135Road (fun i => (selectedV7135Roads i).1) i hit

-- With a measured change of reference, two observations determine the physical change.
local notation "Ga₂" => SelectedV7141Gauge
local notation "Eta₂" => SelectedV7140Eta
set_option backward.isDefEq.respectTransparency false

theorem selectedV7142Recover {I : Type} (U : I → Set Polygon)
    (cover : ∀ f, ∃ i, f ∈ U i) (p x y : Polygon → Bool)
    (q z : I → Polygon → Bool)
    (cal : ∀ i, Eta₂ (U i) (Ga₂ p (q i)) = Eta₂ (U i) x)
    (obs : ∀ i, Eta₂ (U i) (Ga₂ (q i) y) = Eta₂ (U i) (z i)) :
    ∃! r : (Polygon → Bool) × (Polygon → Bool),
      (∀ i, Eta₂ (U i) r.1 = Eta₂ (U i) (q i)) ∧
      (∀ i, Eta₂ (U i) (Ga₂ r.1 r.2) = Eta₂ (U i) (z i)) := by
  have align (i : I) (f : Polygon) (a : f ∈ U i) : Ga₂ p x f = q i f := by
    have t := (selectedV7140Eta _ _ _).mp (cal i) f a
    exact (congrArg (fun b => p f != b) t.symm).trans
      (congrFun (selectedV7141Gauge p p (q i)).1 f)
  have m : ∀ i, Eta₂ (U i) (Ga₂ p x) = Eta₂ (U i) (q i) :=
    fun i => (selectedV7140Eta _ _ _).mpr (align i)
  have k : ∀ i, Eta₂ (U i) (Ga₂ (Ga₂ p x) y) = Eta₂ (U i) (z i) := by
    intro i
    apply Eq.trans _ (obs i)
    apply (selectedV7140Eta _ _ _).mpr
    intro f a
    exact congrArg (fun b => b != y f) (align i f a)
  refine ⟨(Ga₂ p x,y),⟨m,k⟩,?_⟩
  rintro ⟨a,b⟩ ⟨s,t⟩
  have ha : a = Ga₂ p x := (selectedV7140Cover U).mpr cover _ _ (fun i => (s i).trans (m i).symm)
  subst a
  have hb : Ga₂ (Ga₂ p x) b = Ga₂ (Ga₂ p x) y :=
    (selectedV7140Cover U).mpr cover _ _ (fun i => (t i).trans (k i).symm)
  have u := congrArg (Ga₂ (Ga₂ p x)) hb
  rw [(selectedV7141Gauge _ p b).1,(selectedV7141Gauge _ p y).1] at u
  exact Prod.ext rfl u

-- Integrate differences along every finite path from a single anchored face.
def SelectedV7142Reach (d : Edge → (L₆)) (root : Polygon) (a : L₆)
    (f : Polygon) (x : L₆) :=
  ∀ P : Polygon → (L₆) → Prop, P root a →
    (∀ (c : Link) (u : L₆), P (tailFace c) u →
      P (headFace c) (fun i => u i != d c.1 i)) → P f x

local notation "Reach₂" => SelectedV7142Reach

theorem selectedV7142Exist (d : Edge → (L₆)) (root : Polygon) (a : L₆) :
    ∀ f, ∃ x, Reach₂ d root a f x := by
  apply spread (fun f => ∃ x, Reach₂ d root a f x) root
  · exact ⟨a,fun _ h _ => h⟩
  · rintro c ⟨u,h⟩
    exact ⟨fun i => u i != d c.1 i,fun P v t => t c u (h P v t)⟩

theorem selectedV7142Follow {d : Edge → (L₆)} {root : Polygon} {a : L₆} (q : Polygon → (L₆)) (h : q root = a) (t : SelectedV7142Delta q = d)
      (f : Polygon) (x : L₆) (u : Reach₂ d root a f x) : q f = x := by
    apply u (fun g y => q g = y) h
    rintro ⟨e,b⟩ z hz
    change q (tailFace (e,b)) = z at hz
    subst z
    funext i
    rw [← t]
    have v : ∀ l r : Bool, r = (l != (l != r)) ∧ l = (r != (l != r)) := by decide
    cases b
    · exact (v (q (faceAt e false) i) (q (faceAt e true) i)).1
    · exact (v (q (faceAt e false) i) (q (faceAt e true) i)).2

theorem selectedV7142Integrate (d : Edge → (L₆)) (root : Polygon) (a : L₆) :
    (∀ f x y, Reach₂ d root a f x → Reach₂ d root a f y → x = y) ↔
    ∃! q : Polygon → (L₆), q root = a ∧ SelectedV7142Delta q = d := by
  constructor
  · intro h
    choose q u using selectedV7142Exist d root a
    refine ⟨q,⟨h root _ _ (u root) (fun _ k _ => k),?_⟩,?_⟩
    · funext e i
      have w : Reach₂ d root a (faceAt e true) (fun j => q (faceAt e false) j != d e j) :=
        fun P v t => t (e,false) _ (u (faceAt e false) P v t)
      have k := congrFun (h _ _ _ (u _) w) i
      unfold SelectedV7142Delta
      rw [k]
      exact (show ∀ l r : Bool, (l != (l != r)) = r by decide) _ _
    · rintro r ⟨p,t⟩
      exact funext fun f => selectedV7142Follow r p t f _ (u f)
  · rintro ⟨q,⟨h,t⟩,_⟩ f x y u v
    exact (selectedV7142Follow q h t f x u).symm.trans (selectedV7142Follow q h t f y v)

def SelectedV7142Extend (q : Polygon → (L₆)) (x : P₂) : L₆ :=
  if x.2 then Op₂ (q x.1) else q x.1

theorem selectedV7142Complete (q : Polygon → (L₆)) :
    Function.Bijective (SelectedV7142Extend q) ↔
      Function.Injective q ∧ ∀ f g, q f ≠ Op₂ (q g) := by
  rw [Fintype.bijective_iff_injective_and_card]
  constructor
  · rintro ⟨h,_⟩
    refine ⟨fun f g e => ?_,fun f g e => ?_⟩
    · have k : (f,false) = (g,false) := h (show SelectedV7142Extend q (f,false) =
        SelectedV7142Extend q (g,false) from e)
      exact congrArg Prod.fst k
    · have k : (f,false) = (g,true) := h (show SelectedV7142Extend q (f,false) =
        SelectedV7142Extend q (g,true) from e)
      exact Bool.false_ne_true (congrArg Prod.snd k)
  · rintro ⟨inj,ne⟩
    refine ⟨?_,selectedV7141Count.1.trans
      (selectedV7140SixtyFour.1.symm.trans (Fintype.card_congr SelectedV7140Lines))⟩
    rintro ⟨f,b⟩ ⟨g,c⟩ e
    cases b <;> cases c
    · exact Prod.ext (inj e) rfl
    · exact False.elim (ne f g e)
    · exact False.elim (ne g f e.symm)
    · have t : Op₂ (q f) = Op₂ (q g) := e
      have u := congrArg Op₂ t
      rw [(selectedV7140Actions _ 0).1,(selectedV7140Actions _ 0).1] at u
      exact Prod.ext (inj u) rfl

theorem selectedV7142Dual (d : Edge → (L₆)) (root : Polygon) (a : L₆) :
    (∀ f x y, Reach₂ d root a f x → Reach₂ d root a f y → x = y) ∧
    (∀ f g x y, Reach₂ d root a f x → Reach₂ d root a g y →
      (x = y → f = g) ∧ x ≠ Op₂ y) ↔
    ∃! q : Polygon → (L₆), (q root = a ∧ SelectedV7142Delta q = d) ∧
      Function.Bijective (SelectedV7142Extend q) := by
  constructor
  · rintro ⟨h,k⟩
    obtain ⟨q,p,u⟩ := (selectedV7142Integrate d root a).mp h
    have r (f) : Reach₂ d root a f (q f) := by
      obtain ⟨x,v⟩ := selectedV7142Exist d root a f
      rw [selectedV7142Follow q p.1 p.2 f x v]
      exact v
    refine ⟨q,⟨p,(selectedV7142Complete q).mpr ⟨?_,?_⟩⟩,fun _ t => u _ t.1⟩
    · exact fun f g => (k f g _ _ (r f) (r g)).1
    · exact fun f g => (k f g _ _ (r f) (r g)).2
  · rintro ⟨q,⟨⟨h,t⟩,b⟩,_⟩
    obtain ⟨inj,ne⟩ := (selectedV7142Complete q).mp b
    refine ⟨fun f x y u v => (selectedV7142Follow q h t f x u).symm.trans (selectedV7142Follow q h t f y v),?_⟩
    intro f g x y u v
    rw [← selectedV7142Follow q h t f x u,← selectedV7142Follow q h t g y v]
    exact ⟨fun e => inj e,ne f g⟩

-- A new local frame and a local reading in that frame are both observed.
theorem selectedV7142Simultaneous {I : Type} (U : I → Set Polygon)
    (cover : ∀ f, ∃ i, f ∈ U i) (p y : I → Polygon → Bool) :
    ((∀ i j f, f ∈ U i → f ∈ U j → p i f = p j f) ∧
     (∀ i j f, f ∈ U i → f ∈ U j → Ga₂ (p i) (y i) f = Ga₂ (p j) (y j) f)) ↔
    ∃! r : (Polygon → Bool) × (Polygon → Bool),
      (∀ i, Eta₂ (U i) r.1 = Eta₂ (U i) (p i)) ∧
      (∀ i, Eta₂ (U i) (Ga₂ (p i) r.2) = Eta₂ (U i) (y i)) := by
  rw [selectedV7140Glue U cover p,selectedV7141Glue U cover p y]
  constructor
  · rintro ⟨⟨a,h,u⟩,⟨b,k,v⟩⟩
    exact ⟨(a,b),⟨h,k⟩,fun _ z => Prod.ext (u _ z.1) (v _ z.2)⟩
  · rintro ⟨⟨a,b⟩,⟨h,k⟩,u⟩
    exact ⟨⟨a,h,fun x t => congrArg Prod.fst (u (x,b) ⟨t,k⟩)⟩,
      ⟨b,k,fun x t => congrArg Prod.snd (u (a,x) ⟨h,t⟩)⟩⟩

theorem selectedV7142Blind (p x : Polygon → Bool) :
    ∃ q y : Polygon → Bool, q ≠ p ∧ y ≠ x ∧ Ga₂ q y = Ga₂ p x := by
  have ne (z : Polygon → Bool) : (fun f => !(z f)) ≠ z := by
    intro h
    have k := congrFun h (.pentagon .north)
    cases a : z (.pentagon .north) <;> simp [a] at k
  exact ⟨_,_,ne p,ne x,funext fun f =>
    (show ∀ a b : Bool, ((!a) != (!b)) = (a != b) by decide) (p f) (x f)⟩

-- The upper bound is attained if collisions are allowed.
def SelectedV7142Coarse : Polygon → (L₆)
  | .pentagon _ => fun _ => false
  | .hexagon _ => Ch₂ 0 (fun _ => false)

theorem selectedV7142Relaxed :
    IsGreatest (Set.range SelectedV7142Score) 60 := by
  refine ⟨⟨SelectedV7142Coarse,by decide +kernel⟩,?_⟩
  rintro _ ⟨q,rfl⟩
  exact selectedV7142Upper q

theorem selectedV7142Belts :
    ∀ a b i c, let t := (SelectedV7142Hex ((a,b,i),c)).1
               (a = false ↔ ∃ p : C60PolarEnd, ∃ r : Slot, cornerTriangle (center p) r = t) := by
  decide +kernel

theorem selectedV7142Period (i : Fin 24) (n : ℕ) :
    SelectedV7142Season ⟨(i.val+n)%24,by omega⟩ = SelectedV7142Season i ↔ 24 ∣ n := by
  rw [selectedV7142Season.1.1.eq_iff,Fin.ext_iff]
  constructor
  · intro h
    change (i.val+n)%24 = i.val at h
    exact ⟨(i.val+n)/24,by omega⟩
  · rintro ⟨m,rfl⟩
    change (i.val+24*m)%24 = i.val
    omega

-- The obstruction above is layout-dependent. Pair each actual pole mate
-- and reserve one coordinate for that exchange.
def SelectedV7142PairCode (b : Bool) (m : ℕ) : B₅ :=
  (b,m.testBit 0,m.testBit 1,m.testBit 2,m.testBit 3)

def SelectedV7142Symmetric : Polygon → (B₅)
  | .pentagon .north => SelectedV7142PairCode false 0
  | .pentagon .south => SelectedV7142PairCode true 0
  | .pentagon (.upper i) => SelectedV7142PairCode false (1+i.val)
  | .pentagon (.lower i) => SelectedV7142PairCode true (1+(-i).val)
  | .hexagon (.top i) => SelectedV7142PairCode false (6+i.val)
  | .hexagon (.bottom i) => SelectedV7142PairCode true (6+(-i-1).val)
  | .hexagon (.beltUpper i) => SelectedV7142PairCode false (11+i.val)
  | .hexagon (.beltLower i) => SelectedV7142PairCode true (11+(-i-1).val)

def SelectedV7142Polar : Polygon ≃ (B₅) :=
  Equiv.ofBijective SelectedV7142Symmetric (by
    have h : ∀ i j, SelectedV7142Symmetric i = SelectedV7142Symmetric j → i = j := by
      decide +kernel
    exact (Fintype.bijective_iff_injective_and_card _).mpr ⟨fun _ _ => h _ _,by decide⟩)

theorem selectedV7142Polar (x : P₂) :
    SelectedV7141Chart SelectedV7142Polar (Ex₂ x) =
      Ch₂ 1 (SelectedV7141Chart SelectedV7142Polar x) := by
  have h : ∀ (p : P₂) (i : Fin 6), SelectedV7141Chart SelectedV7142Polar (Ex₂ p) i =
      Ch₂ 1 (SelectedV7141Chart SelectedV7142Polar p) i := by decide +kernel
  exact funext (h x)

theorem selectedV7142Active :
    6 ∈ SelectedV7134Hits W₂ ∧ SelectedV7142Step 6 (0,false) (1,false) 4 :=
  ⟨by decide +kernel,selectedV7142Example⟩

#print axioms SelectedV7142Orbit
#print axioms SelectedV7142Toggle
#print axioms selectedV7142Equivariant
#print axioms selectedV7142Free
#print axioms SelectedV7142Four
#print axioms SelectedV7142Real
#print axioms SelectedV7142Season
#print axioms selectedV7142Season
#print axioms SelectedV7142Hex
#print axioms selectedV7142Hex
#print axioms SelectedV7142One
#print axioms SelectedV7142Score
#print axioms SelectedV7142Number
#print axioms SelectedV7142Layout
#print axioms selectedV7142Witness
#print axioms SelectedV7142Wire
#print axioms SelectedV7142Wires
#print axioms selectedV7142Corners
#print axioms selectedV7142Tri
#print axioms selectedV7142Upper
#print axioms SelectedV7142Delta
#print axioms selectedV7142Rigid
#print axioms SelectedV7142Signed
#print axioms selectedV7142Signed
#print axioms selectedV7142Broken
#print axioms SelectedV7142At
#print axioms SelectedV7142Port
#print axioms selectedV7142Incidence
#print axioms SelectedV7142Step
#print axioms selectedV7142Example
#print axioms selectedV7142Joint
#print axioms selectedV7142Recover
#print axioms SelectedV7142Reach
#print axioms selectedV7142Exist
#print axioms selectedV7142Follow
#print axioms selectedV7142Integrate
#print axioms SelectedV7142Extend
#print axioms selectedV7142Complete
#print axioms selectedV7142Dual
#print axioms selectedV7142Simultaneous
#print axioms selectedV7142Blind
#print axioms SelectedV7142Coarse
#print axioms selectedV7142Relaxed
#print axioms selectedV7142Belts
#print axioms selectedV7142Period
#print axioms SelectedV7142PairCode
#print axioms SelectedV7142Symmetric
#print axioms SelectedV7142Polar
#print axioms selectedV7142Polar
#print axioms selectedV7142Active

end
end KUOS.Architecture.QiC60SharedEdgeV7142
