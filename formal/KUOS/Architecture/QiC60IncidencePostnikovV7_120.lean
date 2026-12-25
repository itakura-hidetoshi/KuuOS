import KUOS.Architecture.QiC60FiveTwoGroupV7_119

/-! Integral incidence doublets on C60. The even boundary and its action
are a choice of crossed module. No identification of the two face flags.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7120
open KUOS.Architecture.QiC60SharedEdgeV7119
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV7118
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
set_option maxHeartbeats 16000000
noncomputable section

open Simplicial SSet

local notation "P₂" => (ℤ × ℤ)
local notation "E₂" => (Edge → ℤ)
local notation "M₂" => (Edge → P₂)

theorem selectedV7120Sides :
    ∀ e : Edge, faceAt e false ≠ faceAt e true := by decide

theorem selectedV7120Physical (e : Edge) (i : Bool) :
    edgeOnFace e (selectedV623Face (e,i,false)) ∧
    edgeOnFace e (selectedV623Face (e,i,true)) ∧
    selectedV623Face (e,i,false) ≠ selectedV623Face (e,i,true) :=
  ⟨each_edge_on_faces e false,each_edge_on_faces e true,selectedV7120Sides e⟩

def selectedV7120Restrict (a : Polygon → ℤ) : M₂ :=
  fun e => (a (faceAt e false),a (faceAt e true))

def SelectedV7120Incident :=
  {q : Edge × Polygon // q.2 = faceAt q.1 false ∨ q.2 = faceAt q.1 true}

def selectedV7120Incidence : (SelectedV7120Incident → ℤ) ≃ M₂ where
  toFun a e := (a ⟨(e,faceAt e false),Or.inl rfl⟩,a ⟨(e,faceAt e true),Or.inr rfl⟩)
  invFun b q := if q.val.2 = faceAt q.val.1 false then (b q.val.1).1 else (b q.val.1).2
  left_inv a := by
    funext q
    rcases q with ⟨⟨e,p⟩,h⟩
    change p = faceAt e false ∨ p = faceAt e true at h
    rcases h with rfl | rfl
    · exact if_pos rfl
    · exact if_neg (selectedV7120Sides e).symm
  right_inv b := by
    funext e
    exact _root_.Prod.ext (if_pos rfl) (if_neg (selectedV7120Sides e).symm)

def selectedV7120D : P₂ →+ ℤ where
  toFun a := 2 * (a.1 + a.2)
  map_zero' := by change 2 * ((0 : ℤ) + 0) = 0; omega
  map_add' a b := by change 2 * (a.1+b.1+(a.2+b.2)) = 2*(a.1+a.2)+2*(b.1+b.2); omega

def selectedV7120Vector (n : ℤ) : P₂ := (-n,n)
def selectedV7120Act (g : ℤ) (a : P₂) : P₂ :=
  if g % 2 = 0 then a else a.swap
local notation "d₂" => selectedV7120D
local notation "v₂" => selectedV7120Vector
local notation "s₂" => selectedV7120Act

theorem selectedV7120Action (g h : ℤ) (a b : P₂) :
    s₂ 0 a = a ∧ s₂ (g+h) a = s₂ g (s₂ h a) ∧ s₂ g (a+b) = s₂ g a + s₂ g b := by
  refine ⟨if_pos rfl,?_,?_⟩
  · unfold selectedV7120Act
    split_ifs <;> first | rfl | omega
  · unfold selectedV7120Act
    split_ifs <;> rfl

theorem selectedV7120Crossed (g : ℤ) (a b : P₂) :
    d₂ (s₂ g a) = g + d₂ a - g ∧ s₂ (d₂ a) b = a + b - a := by
  have t : d₂ a % 2 = 0 := by change 2 * (a.1 + a.2) % 2 = 0; omega
  constructor
  · change 2 * ((s₂ g a).1 + (s₂ g a).2) = g + 2 * (a.1 + a.2) - g
    unfold selectedV7120Act
    split
    · omega
    · change 2 * (a.2 + a.1) = _
      omega
  · rw [selectedV7120Act,if_pos t]
    abel

theorem selectedV7120Image (g : ℤ) :
    (∃ a, d₂ a = g) ↔ g % 2 = 0 := by
  constructor
  · rintro ⟨a,rfl⟩
    change 2 * (a.1 + a.2) % 2 = 0
    omega
  · intro h
    exact ⟨(g / 2,0),by change 2 * (g / 2 + 0) = g; omega⟩

theorem selectedV7120Kernel (a : P₂) : d₂ a = 0 ↔ a = v₂ a.2 := by
  change 2 * (a.1 + a.2) = 0 ↔ a = (-a.2,a.2)
  constructor
  · intro e
    exact _root_.Prod.ext (by dsimp; omega) rfl
  · intro e
    have t : a.1 = -a.2 := congrArg Prod.fst e
    omega

theorem selectedV7120BoundaryNonzero : d₂ (1,0) = 2 := rfl

def selectedV7120Boundary : M₂ →+ E₂ where
  toFun a e := d₂ (a e)
  map_zero' := funext (fun _ => selectedV7120D.map_zero)
  map_add' a b := funext (fun e => selectedV7120D.map_add (a e) (b e))

def selectedV7120KernelEquiv : selectedV7120Boundary.ker ≃+ E₂ where
  toFun a e := (a.val e).2
  invFun f := ⟨fun e => v₂ (f e),by
    change selectedV7120Boundary _ = 0
    funext e
    exact (selectedV7120Kernel (v₂ (f e))).mpr rfl⟩
  left_inv a := by
    apply Subtype.ext
    funext e
    have t : selectedV7120Boundary a.val = 0 := a.property
    exact ((selectedV7120Kernel (a.val e)).mp (congrFun t e)).symm
  right_inv _ := rfl
  map_add' _ _ := rfl

def selectedV7120Delta (g : ℤ) : P₂ := s₂ g (1,0) - (1,0)

theorem selectedV7120Span (g : ℤ) (a : P₂) :
    (∃ n : ℤ, n • selectedV7120Delta g = a) ↔
      if g % 2 = 0 then a = 0 else d₂ a = 0 := by
  by_cases h : g % 2 = 0
  · simp [selectedV7120Delta,selectedV7120Act,h,eq_comm]
  · rw [if_neg h]
    have t : selectedV7120Delta g = v₂ 1 := by
      rw [selectedV7120Delta,selectedV7120Act,if_neg h]
      rfl
    have z (n : ℤ) : n • selectedV7120Delta g = v₂ n := by
      rw [t]
      apply _root_.Prod.ext
      · change n • (-1 : ℤ) = -n
        simp
      · change n • (1 : ℤ) = n
        simp
    constructor
    · rintro ⟨n,rfl⟩
      rw [z]
      exact (selectedV7120Kernel (v₂ n)).mpr rfl
    · intro k
      exact ⟨a.2,(z _).trans ((selectedV7120Kernel a).mp k).symm⟩

def selectedV7120Inject (e : Edge) (a : P₂) : M₂ := fun f => if f = e then a else 0

theorem selectedV7120Basis (m : M₂) :
    m ∈ selectedV7120Boundary.ker ↔
      ∃ n : E₂, (∑ e : Edge, selectedV7120Inject e (n e • selectedV7120Delta 1)) = m := by
  have t (e : Edge) (n : E₂) :
      (∑ f : Edge, selectedV7120Inject f (n f • selectedV7120Delta 1)) e =
        n e • selectedV7120Delta 1 := by
    simp [Finset.sum_apply,selectedV7120Inject]
  constructor
  · intro h
    have k : selectedV7120Boundary m = 0 := h
    have z (e : Edge) : ∃ n : ℤ, n • selectedV7120Delta 1 = m e :=
      (selectedV7120Span 1 _).mpr (by rw [if_neg (by decide : ¬ (1 : ℤ) % 2 = 0)]; exact congrFun k e)
    choose n hn using z
    exact ⟨n,funext (fun e => (t e n).trans (hn e))⟩
  · rintro ⟨n,rfl⟩
    change selectedV7120Boundary _ = 0
    funext e
    have h := (selectedV7120Span 1 _).mp ⟨n e,(t e n).symm⟩
    rw [if_neg (by decide : ¬ (1 : ℤ) % 2 = 0)] at h
    exact h

section Postnikov
def selectedV7120Parity (g : ℤ) : Bool := decide (g % 2 ≠ 0)
def selectedV7120Section (x : Bool) : ℤ := if x then 1 else 0
def selectedV7120Carry (x y : Bool) : P₂ := if x && y then (1,0) else 0
def selectedV7120Sign (x : Bool) (n : ℤ) : ℤ := if x then -n else n
def selectedV7120Class (n : ℤ) (x y z : Bool) : ℤ := if x && y && z then n else 0
local notation "p₂" => selectedV7120Parity
local notation "r₂" => selectedV7120Section
local notation "t₂" => selectedV7120Carry
local notation "k₂" => selectedV7120Class
local notation "a₂" => selectedV7120Sign

theorem selectedV7120SectionLaw (x y : Bool) :
    p₂ (r₂ x) = x ∧ r₂ x + r₂ y = r₂ (xor x y) + d₂ (t₂ x y) := by
  cases x <;> cases y <;> decide

theorem selectedV7120SignLaw (x : Bool) (n : ℤ) :
    s₂ (r₂ x) (v₂ n) = v₂ (a₂ x n) := by
  cases x
  · rfl
  · change (n,-n) = (-(-n),-n)
    rw [neg_neg]

/-- Defect of the chosen lift of the parity section. -/
theorem selectedV7120Transgression (x y z : Bool) :
    s₂ (r₂ x) (t₂ y z) - t₂ (xor x y) z + t₂ x (xor y z) - t₂ x y =
      v₂ (k₂ 1 x y z) := by
  cases x <;> cases y <;> cases z <;> decide

def SelectedV7120Cocycle (k : Bool → Bool → Bool → ℤ) : Prop :=
  ∀ x y z w, a₂ x (k y z w) + k x (xor y z) w + k x y z =
    k (xor x y) z w + k x y (xor z w)

theorem selectedV7120Pentagon (n : ℤ) : SelectedV7120Cocycle (k₂ n) := by
  intro x y z w
  cases x <;> cases y <;> cases z <;> cases w <;>
    simp [selectedV7120Sign,selectedV7120Class]

def selectedV7120Diff (b : Bool → Bool → ℤ) (x y z : Bool) :=
  a₂ x (b y z) - b (xor x y) z + b x (xor y z) - b x y

theorem selectedV7120Exact (n : ℤ) :
    (∃ b, selectedV7120Diff b = k₂ n) ↔ n % 2 = 0 := by
  constructor
  · rintro ⟨b,h⟩
    have e (x y z : Bool) := congrFun (congrFun (congrFun h x) y) z
    have i := e false false true
    have j := e true false false
    have l := e true true true
    simp [selectedV7120Diff,selectedV7120Class,selectedV7120Sign] at i j l
    omega
  · intro h
    refine ⟨fun x y => if x && y then -(n / 2) else 0,?_⟩
    funext x y z
    cases x <;> cases y <;> cases z <;>
      simp [selectedV7120Diff,selectedV7120Class,selectedV7120Sign]
    omega

theorem selectedV7120Odd :
    SelectedV7120Cocycle (k₂ 1) ∧ (¬ ∃ b, selectedV7120Diff b = k₂ 1) ∧
      ∃ b, selectedV7120Diff b = k₂ 2 :=
  ⟨selectedV7120Pentagon 1,fun h => (by decide : ¬ (1 : ℤ) % 2 = 0)
    ((selectedV7120Exact 1).mp h),(selectedV7120Exact 2).mpr rfl⟩

def selectedV7120GlobalClass (x y z : Edge → Bool) : E₂ :=
  fun e => k₂ 1 (x e) (y e) (z e)

theorem selectedV7120GlobalOdd (e : Edge) :
    ¬ ∃ b : (Edge → Bool) → (Edge → Bool) → E₂, ∀ x y z : Edge → Bool,
      (fun f => a₂ (x f) (b y z f)) - b (fun f => xor (x f) (y f)) z +
        b x (fun f => xor (y f) (z f)) - b x y = selectedV7120GlobalClass x y z := by
  rintro ⟨b,h⟩
  apply selectedV7120Odd.2.1
  refine ⟨fun x y => b (fun _ => x) (fun _ => y) e,?_⟩
  funext x y z
  exact congrFun (h (fun _ => x) (fun _ => y) (fun _ => z)) e

/-- Low-dimensional labels of the crossed module nerve. -/
def SelectedV7120Triangle (g h i : ℤ) (a : P₂) : Prop := g+h = i+d₂ a
def SelectedV7120Tetra (g : ℤ) (a b c d : P₂) : Prop := a+b = s₂ g c + d

theorem selectedV7120Paths (g h : ℤ) :
    (∃ a, SelectedV7120Triangle g 0 h a) ↔ p₂ g = p₂ h := by
  have t : (∃ a, SelectedV7120Triangle g 0 h a) ↔ ∃ a, d₂ a = g-h := by
    apply exists_congr
    intro a
    unfold SelectedV7120Triangle
    omega
  rw [t,selectedV7120Image]
  simp only [selectedV7120Parity,decide_eq_decide]
  omega

theorem selectedV7120Spheres (a : P₂) :
    SelectedV7120Triangle 0 0 0 a ↔ ∃! n, v₂ n = a := by
  constructor
  · intro h
    have t : d₂ a = 0 := by unfold SelectedV7120Triangle at h; omega
    exact ⟨a.2,((selectedV7120Kernel a).mp t).symm,fun _ e => congrArg Prod.snd e⟩
  · rintro ⟨n,rfl,_⟩
    have k := (selectedV7120Kernel (v₂ n)).mpr rfl
    unfold SelectedV7120Triangle
    rw [k]

theorem selectedV7120Based (n m : ℤ) :
    SelectedV7120Tetra 0 (v₂ n) 0 (v₂ m) 0 ↔ n = m := by
  unfold SelectedV7120Tetra
  rw [(selectedV7120Action 0 0 (v₂ m) 0).1,add_zero,add_zero]
  exact ⟨fun e => congrArg Prod.snd e,fun e => congrArg v₂ e⟩

end Postnikov

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project

theorem selectedV7120Five {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      Function.Injective (selectedV7119Record u v) ∧
      ∀ w : E₂, ∃ F : S f f ⥤ SingleObj (Multiplicative E₂),
        (CategoryTheory.FreeGroupoid.lift F).map (selectedV7118Cycle u v) =
          Multiplicative.ofAdd w ∧
        ∀ e : Edge, selectedV7120Delta (w e) ≠ 0 ↔ w e % 2 ≠ 0 := by
  obtain ⟨X,u,v,hu,hv,bad,h,_,inj,_⟩ := selectedV7119Five f
  refine ⟨X,u,v,hu,hv,bad,inj,?_⟩
  intro w
  obtain ⟨F,t⟩ := h (Multiplicative E₂) (Multiplicative.ofAdd w)
  refine ⟨F,t,?_⟩
  intro e
  by_cases k : w e % 2 = 0
  · simp [selectedV7120Delta,selectedV7120Act,k]
  · rw [selectedV7120Delta,selectedV7120Act,if_neg k]
    exact iff_of_true (by decide : ((1,0) : P₂).swap - (1,0) ≠ 0) k

end Native

section Nerve
/-- Normal labels on a linearly ordered set, including degenerate faces. -/
def SelectedV7120Data (I : Type) [LinearOrder I] :=
  {q : (I → I → ℤ) × (I → I → I → P₂) //
    (∀ i j, j ≤ i → q.1 i j = 0) ∧
    (∀ i j k, j ≤ i ∨ k ≤ j → q.2 i j k = 0) ∧
    (∀ i j k, i ≤ j → j ≤ k →
      SelectedV7120Triangle (q.1 i j) (q.1 j k) (q.1 i k) (q.2 i j k)) ∧
    ∀ i j k l, i ≤ j → j ≤ k → k ≤ l →
      SelectedV7120Tetra (q.1 i j) (q.2 i j k) (q.2 i k l) (q.2 j k l) (q.2 i j l)}

def selectedV7120Pull {I J : Type} [LinearOrder I] [LinearOrder J]
    (f : I →o J) (q : SelectedV7120Data J) : SelectedV7120Data I :=
  ⟨(fun i j => q.val.1 (f i) (f j),fun i j k => q.val.2 (f i) (f j) (f k)),
    fun _ _ h => q.property.1 _ _ (f.monotone h),
    fun _ _ _ h => q.property.2.1 _ _ _ (h.imp (fun t => f.monotone t) (fun t => f.monotone t)),
    fun _ _ _ h t => q.property.2.2.1 _ _ _ (f.monotone h) (f.monotone t),
    fun _ _ _ _ h t r => q.property.2.2.2 _ _ _ _ (f.monotone h) (f.monotone t) (f.monotone r)⟩

def selectedV7120Nerve : SSet.{0} where
  obj n := SelectedV7120Data (Fin (n.unop.len + 1))
  map f := TypeCat.ofHom (selectedV7120Pull f.unop.toOrderHom)
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7120Sphere (n : ℤ) : SelectedV7120Data (Fin 3) := by
  refine ⟨(fun _ _ => 0,fun i j k => if i < j ∧ j < k then v₂ n else 0),
    fun _ _ _ => rfl,?_,?_,?_⟩
  · intro i j k h
    exact if_neg (by omega)
  · intro i j k _ _
    change SelectedV7120Triangle 0 0 0 (if i < j ∧ j < k then v₂ n else 0)
    split
    · exact (selectedV7120Spheres _).mpr ⟨n,rfl,fun _ e => congrArg Prod.snd e⟩
    · exact (selectedV7120Spheres _).mpr ⟨0,rfl,fun _ e => congrArg Prod.snd e⟩
  · intro i j k l h t r
    change SelectedV7120Tetra 0 (if i < j ∧ j < k then v₂ n else 0)
      (if i < k ∧ k < l then v₂ n else 0) (if j < k ∧ k < l then v₂ n else 0)
      (if i < j ∧ j < l then v₂ n else 0)
    unfold SelectedV7120Tetra
    rw [(selectedV7120Action 0 0 _ 0).1]
    have e : i = j ∨ j = k ∨ k = l := by omega
    rcases e with rfl | rfl | rfl <;> simp

theorem selectedV7120SphereInj : Function.Injective selectedV7120Sphere := by
  intro n m h
  have e := congrArg (fun q : SelectedV7120Data (Fin 3) => q.val.2 0 1 2) h
  exact congrArg Prod.snd (show v₂ n = v₂ m from e)

theorem selectedV7120SphereRigidity (q : SelectedV7120Data (Fin 4))
    (a b : ℤ) (g : q.val.1 0 1 = 0) (p : q.val.2 0 1 2 = v₂ a)
    (r : q.val.2 0 2 3 = 0) (s : q.val.2 1 2 3 = v₂ b)
    (t : q.val.2 0 1 3 = 0) : a = b := by
  have h := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  rw [g,p,r,s,t] at h
  exact (selectedV7120Based a b).mp h

end Nerve

section Reflection
open Opposite ComposableArrows
local notation "R₃" => selectedV7109Rezk
local notation "N₃" => CategoryTheory.nerve
local notation "o₃" => op ⦋0⦌
variable {K L : SSet.{0}} {D : Type} [Category.{0} D]

def selectedV7120Bare (K : SSet.{0}) : SimplexCategoryᵒᵖ ⥤ SSet.{0} where
  obj a := selectedV7107Space (K.obj a)
  map f := selectedV7110Discrete (K.map f)
  map_id a := by
    rw [K.map_id]
    rfl
  map_comp f g := by
    rw [K.map_comp]
    rfl

local notation "B₃" => selectedV7120Bare
def selectedV7120Map (f : K ⟶ L) : B₃ K ⟶ B₃ L where
  app a := selectedV7110Discrete (f.app a)
  naturality i j t := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro x
    exact ConcreteCategory.congr_hom (f.naturality t) (show K.obj i from x)

def selectedV7120Row (f : B₃ K ⟶ R₃ D) : K ⟶ N₃ D where
  app a := TypeCat.ofHom (fun x => (nerveEquiv (C := Core (ComposableArrows D a.unop.len))
    ((f.app a).app o₃ x)).of)
  naturality a b t := by
    apply ConcreteCategory.hom_ext
    intro x
    exact congrArg (fun z => (nerveEquiv (C := Core (ComposableArrows D b.unop.len)) z).of)
      (ConcreteCategory.congr_hom (NatTrans.congr_app (f.naturality t) o₃) x)

theorem selectedV7120Ext (f g : B₃ K ⟶ R₃ D)
    (p : selectedV7120Row f = selectedV7120Row g) : f = g := by
  apply NatTrans.ext
  funext a
  apply SSet.hom_ext
  intro n
  apply ConcreteCategory.hom_ext
  intro x
  have h : (f.app a).app o₃ x = (g.app a).app o₃ x := by
    apply (nerveEquiv (C := Core (ComposableArrows D a.unop.len))).injective
    have k := ConcreteCategory.congr_hom (NatTrans.congr_app p a) (show K.obj a from x)
    exact congrArg (fun v : ComposableArrows D a.unop.len => Core.mk v) k
  exact (ConcreteCategory.congr_hom ((f.app a).naturality (selectedV7113Forget n)) x).trans
    ((congrArg (fun z => ((R₃ D).obj a).map (selectedV7113Forget n) z) h).trans
    (ConcreteCategory.congr_hom ((g.app a).naturality (selectedV7113Forget n)) x).symm)

def selectedV7120Eta (K : SSet.{0}) : K ⟶ N₃ (hoFunctor.obj K) :=
  (selectedV7112Weak K (hoFunctor.obj K)).symm (𝟭 _)

def selectedV7120Unit (K : SSet.{0}) : B₃ K ⟶ R₃ (hoFunctor.obj K) :=
  selectedV7120Map (selectedV7120Eta K) ≫ selectedV7113Unit (hoFunctor.obj K)

theorem selectedV7120RowMap (g : hoFunctor.obj K ⥤ D) :
    selectedV7120Row (selectedV7120Unit K ≫ selectedV7110RezkMap g) =
      selectedV7120Eta K ≫ CategoryTheory.nerveMap g := rfl

theorem selectedV7120Read (g : hoFunctor.obj K ⥤ D) :
    selectedV7112Weak K D
      (selectedV7120Row (selectedV7120Unit K ≫ selectedV7110RezkMap g)) = g := by
  rw [selectedV7120RowMap,selectedV7112WeakPost,selectedV7120Eta,Equiv.apply_symm_apply]
  rfl

theorem selectedV7120Tests (K : SSet.{0}) : SelectedV7118Tests (selectedV7120Unit K) := by
  intro A _
  constructor
  · intro f g h
    obtain ⟨a,rfl,_⟩ := selectedV7112Full f
    obtain ⟨b,rfl,_⟩ := selectedV7112Full g
    have k := congrArg (fun z : B₃ K ⟶ R₃ A =>
      selectedV7112Weak K A (selectedV7120Row z)) h
    change selectedV7112Weak K A (selectedV7120Row (selectedV7120Unit K ≫ selectedV7110RezkMap a)) =
      selectedV7112Weak K A (selectedV7120Row (selectedV7120Unit K ≫ selectedV7110RezkMap b)) at k
    rw [selectedV7120Read,selectedV7120Read] at k
    exact congrArg selectedV7110RezkMap k
  · intro f
    let a := selectedV7112Weak K A (selectedV7120Row f)
    refine ⟨selectedV7110RezkMap a,?_⟩
    apply selectedV7120Ext
    apply (selectedV7112Weak K A).injective
    exact selectedV7120Read a

theorem selectedV7120Reflection (K : SSet.{0})
    {W : SimplexCategoryᵒᵖ ⥤ SSet.{0}} (i : B₃ K ⟶ W)
    (h : SelectedV7118Tests i) (p : SelectedV7119Complete W) :
    ∃! e : R₃ (hoFunctor.obj K) ≅ W, selectedV7120Unit K ≫ e.hom = i :=
  selectedV7119Universal _ _ (selectedV7120Tests K) h
    (selectedV7119Classifying _) p

end Reflection

#print axioms selectedV7120Sides
#print axioms selectedV7120Physical
#print axioms selectedV7120Restrict
#print axioms SelectedV7120Incident
#print axioms selectedV7120Incidence
#print axioms selectedV7120D
#print axioms selectedV7120Vector
#print axioms selectedV7120Act
#print axioms selectedV7120Action
#print axioms selectedV7120Crossed
#print axioms selectedV7120Image
#print axioms selectedV7120Kernel
#print axioms selectedV7120BoundaryNonzero
#print axioms selectedV7120Boundary
#print axioms selectedV7120KernelEquiv
#print axioms selectedV7120Delta
#print axioms selectedV7120Span
#print axioms selectedV7120Inject
#print axioms selectedV7120Basis
#print axioms selectedV7120Parity
#print axioms selectedV7120Section
#print axioms selectedV7120Carry
#print axioms selectedV7120Sign
#print axioms selectedV7120Class
#print axioms selectedV7120SectionLaw
#print axioms selectedV7120SignLaw
#print axioms selectedV7120Transgression
#print axioms SelectedV7120Cocycle
#print axioms selectedV7120Pentagon
#print axioms selectedV7120Diff
#print axioms selectedV7120Exact
#print axioms selectedV7120Odd
#print axioms selectedV7120GlobalClass
#print axioms selectedV7120GlobalOdd
#print axioms SelectedV7120Triangle
#print axioms SelectedV7120Tetra
#print axioms selectedV7120Paths
#print axioms selectedV7120Spheres
#print axioms selectedV7120Based
#print axioms selectedV7120Five
#print axioms SelectedV7120Data
#print axioms selectedV7120Pull
#print axioms selectedV7120Nerve
#print axioms selectedV7120Sphere
#print axioms selectedV7120SphereInj
#print axioms selectedV7120SphereRigidity
#print axioms selectedV7120Bare
#print axioms selectedV7120Map
#print axioms selectedV7120Row
#print axioms selectedV7120Ext
#print axioms selectedV7120Eta
#print axioms selectedV7120Unit
#print axioms selectedV7120RowMap
#print axioms selectedV7120Read
#print axioms selectedV7120Tests
#print axioms selectedV7120Reflection
end
end KUOS.Architecture.QiC60SharedEdgeV7120
