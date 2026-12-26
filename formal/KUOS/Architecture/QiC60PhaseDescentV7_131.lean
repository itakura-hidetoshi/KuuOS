import KUOS.Architecture.QiC60PhaseRepairV7_130

/-! Obstructions, adjacent storage and local reconstruction. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7131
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
set_option maxHeartbeats 16000000
noncomputable section

local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

local notation "M₈" => Option P₅


section Detect
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
open scoped Classical

def SelectedV7131Inspect (w : X ⟶ X) : Option Bool :=
  if IsIso w then none else if selectedV761Div u w then some false else some true

def SelectedV7131Out (l : List Bool) :=
  SelectedV7131Inspect u (selectedV7114History u v l)

theorem selectedV7131Noniso (bad : SelectedV7125Apart u v) (x : X ⟶ X) :
    ¬ IsIso (u ≫ x) := by
  intro h
  exact bad ⟨X,v,⟨x ≫ inv (u ≫ x) ≫ v,by
    rw [← Category.assoc,IsIso.hom_inv_id_assoc]⟩,⟨𝟙 _,Category.comp_id _⟩⟩

theorem selectedV7131Detect :
    SelectedV7125Apart u v →
      ∀ l, SelectedV7131Out u v l = l.head? := by
  intro bad l
  cases l with
  | nil =>
    unfold SelectedV7131Out SelectedV7131Inspect
    rw [selectedV7114History,if_pos (by infer_instance)]
    rfl
  | cons b l =>
    let x := selectedV7114History u v l
    cases b
    · change SelectedV7131Inspect u (u ≫ x) = some false
      unfold SelectedV7131Inspect
      rw [if_neg (selectedV7131Noniso u v bad x),if_pos (show selectedV761Div u (u ≫ x) from ⟨x,rfl⟩)]
    · have rev : SelectedV7125Apart v u := by
        rintro ⟨Y,w,h,k⟩
        exact bad ⟨Y,w,k,h⟩
      change SelectedV7131Inspect u (v ≫ x) = some true
      unfold SelectedV7131Inspect
      rw [if_neg (selectedV7131Noniso v u rev x),
        if_neg (show ¬ selectedV761Div u (v ≫ x) from fun h => bad ⟨X,_,h,⟨x,rfl⟩⟩)]

theorem selectedV7131Separator :
    SelectedV7125Apart u v ↔
    ∃ mark : ∀ Y : C, (X ⟶ Y) → Bool,
      (∀ Y (k : X ⟶ Y), mark Y (u ≫ k) = false) ∧
      ∀ Y (k : X ⟶ Y), mark Y (v ≫ k) = true := by
  constructor
  · intro bad
    refine ⟨fun _ w => if selectedV761Div u w then false else true,?_,?_⟩
    · intro Y k
      exact if_pos ⟨k,rfl⟩
    · intro Y k
      exact if_neg fun h => bad ⟨Y,_,h,⟨k,rfl⟩⟩
  · rintro ⟨mark,h,k⟩ ⟨Y,_,⟨i,rfl⟩,⟨j,e⟩⟩
    exact Bool.false_ne_true ((h Y i).symm.trans (e ▸ k Y j : mark Y (u ≫ i) = true))

theorem selectedV7131Minimal (bad : SelectedV7125Apart u v) :
    ∃! e : Option Bool ≃ SelectedV7129Memory (SelectedV7131Out u v),
      ∀ l : List Bool, e l.head? = SelectedV7129Save (SelectedV7131Out u v) l := by
  apply selectedV7126Equiv (fun l : List Bool => l.head?)
  · rintro (_|b)
    · exact ⟨[],rfl⟩
    · exact ⟨[b],rfl⟩
  · rintro ⟨_,l,rfl⟩
    exact ⟨l,rfl⟩
  · intro l r
    constructor
    · intro h
      apply Subtype.ext
      funext z
      change SelectedV7131Out u v (l ++ z) = SelectedV7131Out u v (r ++ z)
      rw [selectedV7131Detect u v bad,selectedV7131Detect u v bad]
      cases l <;> cases r <;> simp_all only [List.head?_nil,List.head?_cons,
        List.nil_append,List.cons_append,reduceCtorEq,Option.some.injEq]
    · intro h
      rw [← selectedV7131Detect u v bad,← selectedV7131Detect u v bad]
      exact (selectedV7129Run _ l false).1.symm.trans
        ((congrArg (fun m : SelectedV7129Memory (SelectedV7131Out u v) => m.val []) h).trans
          (selectedV7129Run _ r false).1)
end Detect

def SelectedV7131Tour (i : Fin 20) : Triangle :=
  match i.val with
  | 0 => .top 0
  | 1 => .top 4
  | 2 => .top 3
  | 3 => .top 2
  | 4 => .top 1
  | 5 => .beltUpper 1
  | 6 => .beltLower 0
  | 7 => .bottom 0
  | 8 => .bottom 4
  | 9 => .bottom 3
  | 10 => .bottom 2
  | 11 => .bottom 1
  | 12 => .beltLower 1
  | 13 => .beltUpper 2
  | 14 => .beltLower 2
  | 15 => .beltUpper 3
  | 16 => .beltLower 3
  | 17 => .beltUpper 4
  | 18 => .beltLower 4
  | _ => .beltUpper 0

def SelectedV7131Bridge (i : Fin 20) : Link :=
  match i.val with
  | 0 => (.cross (.northSpoke 0),false)
  | 1 => (.cross (.northSpoke 4),false)
  | 2 => (.cross (.northSpoke 3),false)
  | 3 => (.cross (.northSpoke 2),false)
  | 4 => (.cross (.upperRing 1),false)
  | 5 => (.cross (.crossAligned 1),false)
  | 6 => (.cross (.lowerRing 0),true)
  | 7 => (.cross (.southSpoke 0),false)
  | 8 => (.cross (.southSpoke 4),false)
  | 9 => (.cross (.southSpoke 3),false)
  | 10 => (.cross (.southSpoke 2),false)
  | 11 => (.cross (.lowerRing 1),false)
  | 12 => (.cross (.crossAligned 2),true)
  | 13 => (.cross (.crossShifted 2),false)
  | 14 => (.cross (.crossAligned 3),true)
  | 15 => (.cross (.crossShifted 3),false)
  | 16 => (.cross (.crossAligned 4),true)
  | 17 => (.cross (.crossShifted 4),false)
  | 18 => (.cross (.crossAligned 0),true)
  | _ => (.cross (.upperRing 0),true)

theorem selectedV7131Circuit :
    (∀ i j, SelectedV7131Tour i = SelectedV7131Tour j → i = j) ∧
    ∀ i, tailFace (SelectedV7131Bridge i) = .hexagon (SelectedV7131Tour i) ∧
      headFace (SelectedV7131Bridge i) = .hexagon (SelectedV7131Tour (i+1)) := by decide

def SelectedV7131Chain (k : ℕ) :=
  ∃ s : Fin k ↪ Triangle, ∀ i j : Fin k, j.val = i.val + 1 →
    ∃ c : Link, tailFace c = .hexagon (s i) ∧ headFace c = .hexagon (s j)

theorem selectedV7131Chain (k : ℕ) : SelectedV7131Chain k ↔ k ≤ 20 := by
  constructor
  · rintro ⟨s,_⟩
    have h := Fintype.card_le_of_injective s s.injective
    rw [Fintype.card_fin,show Fintype.card Triangle = 20 by decide] at h
    exact h
  · intro h
    let f : Fin k → Fin 20 := fun i => ⟨i.val,lt_of_lt_of_le i.isLt h⟩
    refine ⟨⟨fun i => SelectedV7131Tour (f i),fun i j e =>
      Fin.ext (congrArg (fun t : Fin 20 => t.val) (selectedV7131Circuit.1 _ _ e))⟩,?_⟩
    intro i j e
    have t : f j = f i + 1 := by
      apply Fin.ext
      change j.val = (i.val + 1) % 20
      rw [← e,Nat.mod_eq_of_lt (f j).isLt]
    refine ⟨SelectedV7131Bridge (f i),(selectedV7131Circuit.2 _).1,?_⟩
    change _ = Polygon.hexagon (SelectedV7131Tour (f j))
    rw [t]
    exact (selectedV7131Circuit.2 _).2

theorem selectedV7131Placement {B : Type} (out : List Bool → B)
    [Fintype (SelectedV7129Memory out)] (k : ℕ) :
    (SelectedV7131Chain k ∧ Nonempty (SelectedV7129Memory out ↪ (Fin k → H₆))) ↔
      k ≤ 20 ∧ Fintype.card (SelectedV7129Memory out) ≤ 6^k := by
  rw [selectedV7131Chain,selectedV7130Capacity]

theorem selectedV7131Pick (ready : Triangle → Bool) (l : List Triangle) (i : Triangle) :
    (∃ r, r.Perm l ∧ SelectedV7130Pick ready r = some i) ↔ i ∈ l ∧ ready i = true := by
  constructor
  · rintro ⟨r,p,h⟩
    obtain ⟨m,e⟩ := (selectedV7130PickLaw ready r).1 i h
    exact ⟨p.mem_iff.mp m,e⟩
  · rintro ⟨m,e⟩
    exact ⟨i :: l.erase i,(List.perm_cons_erase m).symm,by simp [SelectedV7130Pick,e]⟩

theorem selectedV7131Symmetry (ready : Triangle → Bool) (l : List Triangle)
    (g : Equiv.Perm Triangle) (moving : ∀ i ∈ l, ready i = true → g i ≠ i)
    (pick : List Triangle → Option Triangle)
    (stable : pick (l.map g) = pick l)
    (natural : pick (l.map g) = (pick l).map g)
    (valid : ∀ i, pick l = some i → i ∈ l ∧ ready i = true) : pick l = none := by
  cases e : pick l with
  | none => rfl
  | some i =>
    obtain ⟨m,h⟩ := valid i e
    rw [stable,e] at natural
    exact False.elim (moving i m h (Option.some.inj natural.symm))

-- Two physical moves: traverse the edge, or switch edges at its common dart.
def SelectedV7131Incidence (p : Vertex) (x y : P₅ × Bool) : Prop :=
  let a := edgeEndpoints (.around ⟨p,ringSlot x.1⟩)
  let b := edgeEndpoints (.around ⟨p,ringSlot y.1⟩)
  (x.2 = false ∧ SelectedV7130End p y = a.2 ∧ a = b) ∨
  (x.2 = true ∧ SelectedV7130End p y = a.2 ∧ a ≠ b)

theorem selectedV7131Geometry : ∀ p x y, SelectedV7131Incidence p x y ↔
    SelectedV7130Walk p x y := by
  unfold SelectedV7131Incidence
  decide

theorem selectedV7131Stem (p : Vertex) (f : P₅ × Bool → P₅ × Bool) :
    (∀ x, SelectedV7131Incidence p x (f x)) ↔
      (∀ x, (f x).2 = !x.2) ∧ (∀ i, (f (i,false)).1 = i) ∧
      ∀ x, (f (f x)).1 = x.1+1 := by
  rw [← selectedV7130Stem p f]
  exact forall_congr' fun x => selectedV7131Geometry p x (f x)

section Tracking
variable (stamp live : ℕ → Triangle → ℕ) (a b c s target : ℕ → SelectedV7129Bank)

def SelectedV7131Window (D n : ℕ) (i : Triangle) :=
  ∃ r, r < n ∧ n ≤ r + D ∧ stamp r i = live r i ∧
    SelectedV7130Good (a r i) (b r i) (c r i) (target r i) ∧
    ∀ m, r < m → m < n → stamp m i ≠ live m i

theorem selectedV7131Track (D n : ℕ)
    (run : ∀ m, s (m+1) = SelectedV7130Commit stamp live a b c m (s m))
    (window : ∀ i, SelectedV7131Window stamp live a b c target D n i) :
    ∀ i, ∃ r, r < n ∧ n ≤ r + D ∧ s n i = target r i := by
  intro i
  obtain ⟨r,hr,hd,ok,good,late⟩ := window i
  refine ⟨r,hr,hd,?_⟩
  clear window hd
  change r + 1 ≤ n at hr
  induction n, hr using Nat.le_induction with
  | base =>
    rw [run]
    unfold SelectedV7130Commit
    rw [if_pos ok]
    exact selectedV7130Majority _ _ _ _ good
  | succ m h ih =>
    rw [run]
    unfold SelectedV7130Commit
    rw [if_neg (late m h (Nat.lt_succ_self _))]
    exact ih fun j e k => late j e (Nat.lt_succ_of_lt k)

theorem selectedV7131Recover (D N : ℕ)
    (run : ∀ m, s (m+1) = SelectedV7130Commit stamp live a b c m (s m))
    (stable : ∀ m ≥ N, target m = target N)
    (fresh : ∀ n ≥ N + D, ∀ i, SelectedV7131Window stamp live a b c target D n i) :
    ∀ n ≥ N + D, s n = target n := by
  intro n hn
  funext i
  obtain ⟨r,_,e,h⟩ := selectedV7131Track stamp live a b c s target D n run (fresh n hn) i
  rw [h,stable r (by omega),stable n (by omega)]

theorem selectedV7131Fault : ∀ d : H₆, ∃ a b c : H₆,
    c = d ∧ SelectedV7130Vote a b c ≠ d := by decide
end Tracking

section Reconstruction
open Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV126 (localAgreement observedKernel)
set_option backward.isDefEq.respectTransparency false
variable {A : Type} {U : Set A}

theorem selectedV7131Restrict (V : Set A) (f : V ⟶ U)
    (Q : Sieve (Over.mk (𝟙 U))) (h : Sieve.overEquiv _ Q f) :
    Q (Over.homMk f (by simp) : Over.mk f ⟶ Over.mk (𝟙 U)) := by
  let Y := Over.mk (𝟙 U)
  have t : ((Sieve.overEquiv Y).symm (Sieve.overEquiv Y Q))
      (Over.homMk f (by simp [Y]) : Over.mk f ⟶ Y) := h
  rw [Equiv.symm_apply_apply] at t
  exact t

theorem selectedV7131Equalizer {D : Type} [Category.{0} D] {P : Dᵒᵖ ⥤ Type}
    {Y Z : D} {x y : P.obj (op Y)} {f : Z ⟶ Y}
    (h : Presheaf.equalizerSieve (F := P) x y f) : P.map f.op x = P.map f.op y := h

open CategoryTheory.Pseudofunctor.LocallyDiscreteOpToCat

theorem selectedV7131Transport {D : Type} [Category.{0} D]
    (F : Pseudofunctor (LocallyDiscrete Dᵒᵖ) Cat.{0,0}) {Y Z : D}
    (a : F.obj ⟨op Y⟩) (f : Z ⟶ Y) (m n : a ⟶ a)
    (h : (F.presheafHom a a).map
      (Over.homMk f (Category.comp_id f) : Over.mk f ⟶ Over.mk (𝟙 Y)).op
      (show (F.presheafHom a a).obj (op (Over.mk (𝟙 Y))) from
        (F.map (𝟙 Y).op.toLoc).toFunctor.map m) =
      (F.presheafHom a a).map
      (Over.homMk f (Category.comp_id f) : Over.mk f ⟶ Over.mk (𝟙 Y)).op
      ((F.map (𝟙 Y).op.toLoc).toFunctor.map n)) :
    (F.map f.op.toLoc).toFunctor.map ((F.map (𝟙 Y).op.toLoc).toFunctor.map m) =
    (F.map f.op.toLoc).toFunctor.map ((F.map (𝟙 Y).op.toLoc).toFunctor.map n) := by
  let p := (F.map (𝟙 Y).op.toLoc).toFunctor.map m
  let q := (F.map (𝟙 Y).op.toLoc).toFunctor.map n
  have k : pullHom (F := F) (M₁ := a) (M₂ := a) (f₁ := 𝟙 Y) (f₂ := 𝟙 Y)
      p f f f (Category.comp_id f) (Category.comp_id f) =
    pullHom (F := F) (M₁ := a) (M₂ := a) (f₁ := 𝟙 Y) (f₂ := 𝟙 Y)
      q f f f (Category.comp_id f) (Category.comp_id f) := h
  rw [map_eq_pullHom (F := F) (M₁ := a) (M₂ := a) (f₁ := 𝟙 Y) (f₂ := 𝟙 Y)
        p f f f (Category.comp_id f) (Category.comp_id f),
      map_eq_pullHom (F := F) (M₁ := a) (M₂ := a) (f₁ := 𝟙 Y) (f₂ := 𝟙 Y)
        q f f f (Category.comp_id f) (Category.comp_id f),k]

local notation "W₀" => (FreeMonoid Bool)ᵐᵒᵖ
def SelectedV7131Family (l : U → List Bool) : SelectedV7130Star U ⟶ SelectedV7130Star U :=
  (fun x : U => (SelectedV7128Arrow (l x) : W₀))

theorem selectedV7131Eta (l r : U → List Bool) :
    (SelectedV7130Eta U).map (SelectedV7131Family l) =
      (SelectedV7130Eta U).map (SelectedV7131Family r) ↔ l = r := by
  constructor
  · intro h
    have eq := (observedKernel (SelectedV7129Site A) (SelectedV7130System A)
      U (SelectedV7131Family l) (SelectedV7131Family r)).mp h
    unfold localAgreement at eq
    funext w
    let f : ({w.val} : Set A) ⟶ U := homOfLE (Set.singleton_subset_iff.mpr w.property)
    rw [GrothendieckTopology.mem_over_iff] at eq
    have k := selectedV7131Transport (SelectedV7130System A) (SelectedV7130Star U) f
      (SelectedV7131Family l) (SelectedV7131Family r) <|
      selectedV7131Equalizer (selectedV7131Restrict _ f _ (eq w.val f))
    change (fun x : ({w.val} : Set A) =>
      (SelectedV7128Arrow (l ⟨x.val,leOfHom f x.property⟩) : W₀)) =
      (fun x => (SelectedV7128Arrow (r ⟨x.val,leOfHom f x.property⟩) : W₀)) at k
    exact congrArg (fun a : W₀ => FreeMonoid.toList (MulOpposite.unop a))
      (congrFun k ⟨w.val,rfl⟩)
  · rintro rfl
    rfl

variable {I : Type} (V : I → Set A) (sub : ∀ i, V i ⊆ U)
    (cover : ∀ x : U, ∃ i, x.val ∈ V i)

include sub cover in
theorem selectedV7131Glue (l : ∀ i, V i → List Bool)
    (agree : ∀ i j (x : A) (hi : x ∈ V i) (hj : x ∈ V j), l i ⟨x,hi⟩ = l j ⟨x,hj⟩) :
    ∃! w : U → List Bool, ∀ i,
      (SelectedV7130Eta (V i)).map
        (SelectedV7131Family (U := V i) (fun x => w ⟨x.val,sub i x.property⟩)) =
        (SelectedV7130Eta (V i)).map (SelectedV7131Family (U := V i) (l i)) := by
  choose idx hit using cover
  refine ⟨fun x => l (idx x) ⟨x.val,hit x⟩,?_,?_⟩
  · intro i
    apply (selectedV7131Eta _ _).mpr
    funext x
    exact agree _ _ _ _ _
  · intro w hw
    funext x
    exact congrFun ((selectedV7131Eta _ _).mp (hw (idx x))) ⟨x.val,hit x⟩

include sub cover in
theorem selectedV7131Descent (l r : U → List Bool) :
    (SelectedV7130Eta U).map (SelectedV7131Family l) =
      (SelectedV7130Eta U).map (SelectedV7131Family r) ↔
    ∀ i, (SelectedV7130Eta (V i)).map
        (SelectedV7131Family (U := V i) (fun x => l ⟨x.val,sub i x.property⟩)) =
      (SelectedV7130Eta (V i)).map
        (SelectedV7131Family (U := V i) (fun x => r ⟨x.val,sub i x.property⟩)) := by
  rw [selectedV7131Eta l r]
  constructor
  · rintro rfl i
    rfl
  · intro h
    funext x
    obtain ⟨i,hi⟩ := cover x
    exact congrFun ((selectedV7131Eta _ _).mp (h i)) ⟨x.val,hi⟩
end Reconstruction

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical

theorem selectedV7131Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X), selectedV763Genuine f f u ∧
      selectedV763Genuine f f v ∧ SelectedV7125Apart u v ∧
      (¬ Finite (SelectedV7129Memory (selectedV7114History u v))) ∧
      Nonempty (Option Bool ≃ SelectedV7129Memory (SelectedV7131Out u v)) := by
  obtain ⟨X,u,v,hu,hv,bad,inf,_⟩ := selectedV7130Native f
  obtain ⟨e,_,_⟩ := selectedV7131Minimal u v bad
  exact ⟨X,u,v,hu,hv,bad,inf,⟨e⟩⟩
end Native

#print axioms SelectedV7131Inspect
#print axioms SelectedV7131Out
#print axioms selectedV7131Noniso
#print axioms selectedV7131Detect
#print axioms selectedV7131Separator
#print axioms selectedV7131Minimal
#print axioms SelectedV7131Tour
#print axioms SelectedV7131Bridge
#print axioms selectedV7131Circuit
#print axioms SelectedV7131Chain
#print axioms selectedV7131Chain
#print axioms selectedV7131Placement
#print axioms selectedV7131Pick
#print axioms selectedV7131Symmetry
#print axioms SelectedV7131Incidence
#print axioms selectedV7131Geometry
#print axioms selectedV7131Stem
#print axioms SelectedV7131Window
#print axioms selectedV7131Track
#print axioms selectedV7131Recover
#print axioms selectedV7131Fault
#print axioms selectedV7131Restrict
#print axioms selectedV7131Equalizer
#print axioms selectedV7131Transport
#print axioms SelectedV7131Family
#print axioms selectedV7131Eta
#print axioms selectedV7131Glue
#print axioms selectedV7131Descent
#print axioms selectedV7131Native

end
end KUOS.Architecture.QiC60SharedEdgeV7131
