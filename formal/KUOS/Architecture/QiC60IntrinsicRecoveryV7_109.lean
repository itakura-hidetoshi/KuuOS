import KUOS.Architecture.QiC60DirectedTowerV7_108
import Mathlib.CategoryTheory.Core
import Mathlib.AlgebraicTopology.SimplicialSet.Nerve

/-! Intrinsic Five fibres, rootwise termination of inverse tests,
total framed cells and space-valued recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV7108
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV7106
open KUOS.Architecture.QiC60SharedEdgeV7105

open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV7104
open KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 5000000
noncomputable section




local notation "D₉" => selectedV7103Omega
local notation "Z₉" => SelectedV7103Cell
variable {a b : Fin 9}

section Bounds
def selectedV7109Roots (x : Z₉) := x.word.map Sigma.fst

theorem selectedV7109Stable (i : Nat) (c : Bool) (x : Z₉) :
    selectedV7109Roots ((D₉).face (i+1) c x) = selectedV7109Roots x :=
  selectedV7102Roots i c x.word

def SelectedV7109Below (n : Nat) (x : Z₉) :=
  ∀ r ∈ selectedV7109Roots x, r.depth < n

theorem selectedV7109Finite (x : Z₉) : ∃ n, SelectedV7109Below n x := by
  unfold SelectedV7109Below
  induction selectedV7109Roots x with
  | nil => exact ⟨0,by simp⟩
  | cons r l ih =>
    obtain ⟨n,h⟩ := ih
    refine ⟨n+r.depth+1,?_⟩
    intro s p
    rcases List.mem_cons.mp p with e|e
    · subst s
      omega
    · have := h s e
      omega

theorem selectedV7109Top (i n : Nat) (x : Z₉) (h : SelectedV7109Below n x) (p : n ≤ i) :
    (D₉).face (i+1) false x = x := by
  refine selectedV7103Ext rfl ?_
  change x.word.map ((selectedV7102Sum selectedV7102Local).face i false) = x.word
  conv => rhs; rw [← List.map_id x.word]
  apply List.map_congr_left
  rintro ⟨r,z⟩ e
  have k : r.depth < n := h r (List.mem_map.mpr ⟨⟨r,z⟩,e,rfl⟩)
  have q : ¬ i < r.depth+1 := by omega
  change (⟨r,(selectedV7102Local r).face i false z⟩ : Σ t, SelectedV7102Fiber t) = ⟨r,z⟩
  simp only [selectedV7102Local,selectedV7102Pad,dif_neg q]

theorem selectedV7109Bounded (n m i : Nat) (x : Z₉)
    (h : SelectedV7109Below n x) (e : n ≤ i+m)
    (v : SelectedV7107Greatest D₉ (i+1) x) : SelectedV7107Least D₉ (i+1) x := by
  induction m generalizing i x with
  | zero =>
    exact (selectedV7107Bounds D₉ _ _).1 (selectedV7105FixedIso D₉ selectedV7103Global
      (i+1) ⟨x,selectedV7109Top i n x h e⟩)
  | succ m ih =>
    obtain ⟨P,t,w⟩ := v
    apply selectedV7107LeastStep
    rcases t _ _ w with u|⟨y,r,s,a,b,c,d,f,g,l,k⟩
    · exact Or.inl u
    · have down (z : Z₉) (j : Bool)
          (q : (D₉).face (i+1+1) true z = (D₉).face (i+1) j x)
          (u : P (i+1+1) z) : SelectedV7107Least D₉ (i+1+1) z := by
        have same : selectedV7109Roots z = selectedV7109Roots x :=
          (selectedV7109Stable (i+1) true z).symm.trans
            ((congrArg selectedV7109Roots q).trans (selectedV7109Stable i j x))
        exact ih (i+1) z (by unfold SelectedV7109Below; rw [same]; exact h)
          (by omega) ⟨P,t,u⟩
      exact Or.inr ⟨y,r,s,a,b,c,d,f,g,down r false d l,down s true g k⟩

theorem selectedV7109Coincide (i : Nat) (x : Z₉) :
    SelectedV7107Greatest D₉ i x ↔ SelectedV7107Least D₉ i x := by
  have pos (j : Nat) (y : Z₉) (v : SelectedV7107Greatest D₉ (j+1) y) :
      SelectedV7107Least D₉ (j+1) y := by
    obtain ⟨n,h⟩ := selectedV7109Finite y
    exact selectedV7109Bounded n n j y h (by omega) v
  refine ⟨?_,(selectedV7107Bounds D₉ i x).2⟩
  cases i with
  | succ j => exact pos j x
  | zero =>
    rintro ⟨P,t,w⟩
    apply selectedV7107LeastStep
    rcases t 0 x w with a|⟨z,r,s,a,b,c,d,e,f,g,h⟩
    · exact Or.inl a
    · exact Or.inr ⟨z,r,s,a,b,c,d,e,f,pos 0 r ⟨P,t,g⟩,pos 0 s ⟨P,t,h⟩⟩

theorem selectedV7109Contrast (i : Nat) :
    (∃ z, SelectedV7107Greatest selectedV7108Omega i z ∧ ¬ SelectedV7107Least selectedV7108Omega i z) ∧
    ¬ ∃ x, SelectedV7107Greatest D₉ i x ∧ ¬ SelectedV7107Least D₉ i x :=
  ⟨selectedV7108Separation i,fun ⟨x,p,q⟩ => q ((selectedV7109Coincide i x).mp p)⟩
end Bounds

section Intrinsic
variable (C : Cat.{0,0})

theorem selectedV7109SingleInj (d : Nat) : Function.Injective (fun x => selectedV7101Single C x d) := by
  induction d with
  | zero => exact fun _ _ h => h
  | succ d ih => exact fun _ _ h => ih (List.cons.inj h).1

theorem selectedV7109SingleFace (d : Nat) (c : Bool) {u v : C} (f : u ⟶ v) :
    (selectedV7101Ops C d).face (Fin.last d) c (selectedV7101Single C ⟨u,v,f⟩ d) =
      selectedV7101Single C (selectedV7101Id C (if c then v else u)) d := by
  induction d with
  | zero => rfl
  | succ d ih => exact congrArg (fun z => [z]) ih

theorem selectedV7109Read (d : Nat) (u v : C) (z : SelectedV7101Cell C d)
    (p : (selectedV7101Ops C d).face (Fin.last d) false z =
      selectedV7101Single C (selectedV7101Id C u) d)
    (q : (selectedV7101Ops C d).face (Fin.last d) true z =
      selectedV7101Single C (selectedV7101Id C v) d) :
    ∃ f : u ⟶ v, z = selectedV7101Single C ⟨u,v,f⟩ d := by
  induction d with
  | zero =>
    change SelectedV7101Arrow C at z
    obtain ⟨s,t,f⟩ := z
    have a : s = u := congrArg (SelectedV7101Arrow.src (C := C)) p
    have b : t = v := congrArg (SelectedV7101Arrow.src (C := C)) q
    subst u
    subst v
    exact ⟨f,rfl⟩
  | succ d ih =>
    change List (SelectedV7101Cell C d) at z
    change List.map ((selectedV7101Ops C d).face (Fin.last d) false) z =
      [selectedV7101Single C (selectedV7101Id C u) d] at p
    change List.map ((selectedV7101Ops C d).face (Fin.last d) true) z =
      [selectedV7101Single C (selectedV7101Id C v) d] at q
    cases z with
    | nil => contradiction
    | cons z zs =>
      have e := (List.cons.inj p).2
      have t : zs = [] := List.map_eq_nil_iff.mp e
      subst zs
      obtain ⟨f,h⟩ := ih z (List.cons.inj p).1 (List.cons.inj q).1
      exact ⟨f,congrArg (fun w => [w]) h⟩

variable (A B : SelectedV688Vertex a b) (d : Nat)
local notation "G₉" => selectedV7101Global A B
local notation "r₉" => SelectedV7102Root.mk a b A B d

def selectedV7109Cell (x : SelectedV7101Arrow G₉) : Z₉ :=
  ⟨(a,b),selectedV7102One r₉ (selectedV7101Single G₉ x d),⟨rfl,rfl⟩⟩

theorem selectedV7109Face {u v : G₉} (f : u ⟶ v) (c : Bool) :
    (D₉).face (d+1) c (selectedV7109Cell A B d ⟨u,v,f⟩) =
      selectedV7109Cell A B d (selectedV7101Id G₉ (if c then v else u)) := by
  refine selectedV7103Ext rfl ?_
  exact (selectedV7102OneFace r₉ (selectedV7101Single G₉ ⟨u,v,f⟩ d) c).trans
    (congrArg (selectedV7102One r₉) (selectedV7109SingleFace G₉ d c f))

def selectedV7109Point (u : G₉) : SelectedV7103Object (d+1) :=
  ⟨selectedV7109Cell A B d (selectedV7101Id G₉ u),selectedV7109Face A B d (𝟙 u) false⟩

def selectedV7109Encode (u v : G₉) (f : u ⟶ v) :
    SelectedV7103Hom (selectedV7109Point A B d u) (selectedV7109Point A B d v) :=
  ⟨selectedV7109Cell A B d ⟨u,v,f⟩,selectedV7109Face A B d f false,selectedV7109Face A B d f true⟩

theorem selectedV7109Full (u v : G₉) : Function.Bijective (selectedV7109Encode A B d u v) := by
  constructor
  · intro f g e
    have p := congrArg (fun z : SelectedV7103Hom (selectedV7109Point A B d u)
      (selectedV7109Point A B d v) => z.val.word) e
    have q : selectedV7101Single G₉ ⟨u,v,f⟩ d = selectedV7101Single G₉ ⟨u,v,g⟩ d :=
      selectedV7102Inj (Z := SelectedV7102Fiber) r₉ (List.cons.inj p).1
    have t := selectedV7109SingleInj G₉ d q
    injection t
  · rintro ⟨w,p,q⟩
    obtain ⟨z,e,l,k⟩ := selectedV7102Pull r₉
      (selectedV7101Single G₉ (selectedV7101Id G₉ u) d)
      (selectedV7101Single G₉ (selectedV7101Id G₉ v) d)
      w.word (congrArg SelectedV7103Cell.word p) (congrArg SelectedV7103Cell.word q)
    obtain ⟨f,h⟩ := selectedV7109Read G₉ d u v z l k
    exact ⟨f,Subtype.ext (selectedV7103Ext (congrArg SelectedV7103Cell.ends p).symm
      (e.trans (congrArg (selectedV7102One r₉) h)).symm)⟩

theorem selectedV7109Five (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ SelectedV7105Tile (d+1) x y) := by
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) U V
  let F := selectedV688GlobalSingle A B
  exact ⟨selectedV7109Point A B d (F.obj U),selectedV7109Point A B d (F.obj V),
    ⟨(e.trans (Equiv.ofBijective _ (selectedV7109Full A B d (F.obj U) (F.obj V)))).trans
      (selectedV7105Decode _ _ _).symm⟩⟩

theorem selectedV7109Nonunit {u v : G₉} (f : u ⟶ v) :
    (D₉).face (d+1) false (selectedV7109Cell A B d ⟨u,v,f⟩) =
      selectedV7109Cell A B d ⟨u,v,f⟩ ↔
    (selectedV7101Id G₉ u = (⟨u,v,f⟩ : SelectedV7101Arrow G₉)) := by
  rw [selectedV7109Face]
  refine ⟨fun p => selectedV7109SingleInj G₉ d ?_,fun q => congrArg (selectedV7109Cell A B d) q⟩
  exact selectedV7102Inj (Z := SelectedV7102Fiber) r₉
    (List.cons.inj (congrArg SelectedV7103Cell.word p)).1
end Intrinsic

section Global
variable {P Q R : SelectedV7106Point}
local notation "T₉" => SelectedV7108Extension

structure SelectedV7109Total where
  left : SelectedV7106Point
  right : SelectedV7106Point
  src : left ⟶ right
  tgt : left ⟶ right
  data : T₉ (selectedV7107Block src tgt)

local notation "W₉" => SelectedV7109Total

def selectedV7109Path (f : P ⟶ Q) : W₉ :=
  ⟨P,Q,f,f,selectedV7108Embed (C := selectedV7107Block f f)
    (selectedV7101Id _ ((selectedV7106Each P Q).unit f))⟩

def selectedV7109Object (P : SelectedV7106Point) : W₉ := selectedV7109Path (𝟙 P)

def selectedV7109Boundary : Nat → Bool → W₉ → W₉
  | 0,c,x => selectedV7109Object (if c then x.right else x.left)
  | 1,c,x => selectedV7109Path (if c then x.tgt else x.src)
  | n+2,c,x => ⟨x.left,x.right,x.src,x.tgt,
      (selectedV7108Product (selectedV7107Block x.src x.tgt)).face n c x.data⟩

theorem selectedV7109Lock (x : W₉) :
    x.left.frame = x.right.frame ∧ selectedV7106Roots x.src = selectedV7106Roots x.tgt :=
  ⟨x.src.same,selectedV7106Same x.src x.tgt x.data.base.src⟩

theorem selectedV7109Faithful {f g : P ⟶ Q} :
    Function.Injective (fun x : T₉ (selectedV7107Block f g) =>
      (⟨P,Q,f,g,x⟩ : W₉)) := by
  intro x y h
  exact eq_of_heq (SelectedV7109Total.mk.inj h).2.2.2.2

def selectedV7109Outer (f g : P ⟶ Q) (u v : Q ⟶ R)
    (x : T₉ (selectedV7107Block f g)) (y : T₉ (selectedV7107Block u v)) : W₉ :=
  ⟨P,R,f ≫ u,g ≫ v,selectedV7108Outer f g u v x y⟩

def selectedV7109Inner (f g h : P ⟶ Q)
    (x : T₉ (selectedV7107Block f g)) (y : T₉ (selectedV7107Block g h)) : W₉ :=
  ⟨P,Q,f,h,selectedV7108Inner f g h x y⟩

def selectedV7109Match (i : Nat) (x y : W₉) :=
  selectedV7109Boundary i true x = selectedV7109Boundary i false y

theorem selectedV7109OuterIff (x y : W₉) :
    selectedV7109Match 0 x y ↔ x.right = y.left :=
  ⟨fun h => congrArg SelectedV7109Total.left h,fun h => congrArg selectedV7109Object h⟩

def selectedV7109Join (i : Nat) (x y : W₉) (h : selectedV7109Match i x y) : W₉ := by
  obtain ⟨P,Q,f,g,x⟩ := x
  obtain ⟨U,V,u,v,y⟩ := y
  match i with
  | 0 =>
    have e : Q = U := congrArg SelectedV7109Total.left h
    subst U
    exact selectedV7109Outer f g u v x y
  | 1 =>
    have a : P = U := congrArg SelectedV7109Total.left h
    have b : Q = V := congrArg SelectedV7109Total.right h
    subst U
    subst V
    have c : g = u := eq_of_heq (SelectedV7109Total.mk.inj h).2.2.1
    subst u
    exact selectedV7109Inner f g v x y
  | n+2 =>
    have a : P = U := congrArg SelectedV7109Total.left h
    have b : Q = V := congrArg SelectedV7109Total.right h
    subst U
    subst V
    have c : f = u := eq_of_heq (SelectedV7109Total.mk.inj h).2.2.1
    have d : g = v := eq_of_heq (SelectedV7109Total.mk.inj h).2.2.2.1
    subst u
    subst v
    exact ⟨P,Q,f,g,(selectedV7108Product (selectedV7107Block f g)).mul n x y⟩

def selectedV7109Ops : SelectedV7102Ops W₉ := by
  classical
  exact ⟨selectedV7109Boundary,fun i x y =>
    if h : selectedV7109Match i x y then selectedV7109Join i x y h else x⟩

theorem selectedV7109On (i : Nat) (x y : W₉) (h : selectedV7109Match i x y) :
    selectedV7109Ops.mul i x y = selectedV7109Join i x y h := dif_pos h

theorem selectedV7109OuterOp (f g : P ⟶ Q) (u v : Q ⟶ R)
    (x : T₉ (selectedV7107Block f g)) (y : T₉ (selectedV7107Block u v)) :
    selectedV7109Ops.mul 0 ⟨P,Q,f,g,x⟩ ⟨Q,R,u,v,y⟩ = selectedV7109Outer f g u v x y :=
  selectedV7109On 0 ⟨P,Q,f,g,x⟩ ⟨Q,R,u,v,y⟩ rfl

theorem selectedV7109InnerOp (f g h : P ⟶ Q)
    (x : T₉ (selectedV7107Block f g)) (y : T₉ (selectedV7107Block g h)) :
    selectedV7109Ops.mul 1 ⟨P,Q,f,g,x⟩ ⟨P,Q,g,h,y⟩ = selectedV7109Inner f g h x y :=
  selectedV7109On 1 ⟨P,Q,f,g,x⟩ ⟨P,Q,g,h,y⟩ rfl

theorem selectedV7109HigherOp (i : Nat) (f g : P ⟶ Q)
    (x y : T₉ (selectedV7107Block f g)) :
    selectedV7109Ops.mul (i+2) ⟨P,Q,f,g,x⟩ ⟨P,Q,f,g,y⟩ =
      ⟨P,Q,f,g,(selectedV7108Product (selectedV7107Block f g)).mul i x y⟩ := by
  classical
  let H := selectedV7108Product (selectedV7107Block f g)
  by_cases h : H.face i true x = H.face i false y
  · exact selectedV7109On (i+2) ⟨P,Q,f,g,x⟩ ⟨P,Q,f,g,y⟩ (congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉)) h)
  · have m : ¬ selectedV7109Match (i+2) ⟨P,Q,f,g,x⟩ ⟨P,Q,f,g,y⟩ :=
      fun p => h (selectedV7109Faithful (f := f) (g := g) p)
    have e : H.mul i x y = x := ((selectedV7108ProductStrict _).laws (i+1)).off (Fin.last i) x y h
    exact (dif_neg m).trans (congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉)) e.symm)

theorem selectedV7109Exhaust (x : W₉) :
    ∃ n, ∀ i ≥ n, ∀ b, selectedV7109Ops.face i b x = x := by
  obtain ⟨n,h⟩ := (selectedV7108ProductStrict (selectedV7107Block x.src x.tgt)).finite x.data
  refine ⟨n+2,?_⟩
  rintro (_|(_|i)) e b
  · omega
  · omega
  · exact congrArg (fun z => (⟨x.left,x.right,x.src,x.tgt,z⟩ : W₉)) (h i (by omega) b)
end Global

set_option maxHeartbeats 1600000

section Nerve
open Simplicial SSet MonoidalCategory
variable {X Y : Type}

def selectedV7109Pi (X : Type) : X ≃ SSet.π₀ (selectedV7108Space X) :=
  (selectedV7107Components X).trans (Equiv.ofBijective _ (selectedV7108Pi X))

theorem selectedV7109PiNatural (f : X → Y) (x : X) :
    SSet.mapπ₀ (selectedV7108Map f) (selectedV7109Pi X x) = selectedV7109Pi Y (f x) := rfl

theorem selectedV7109Detect (f : X → Y) :
    Function.Bijective (SSet.mapπ₀ (selectedV7108Map f)) ↔ Function.Bijective f := by
  have a : SSet.mapπ₀ (selectedV7108Map f) ∘ selectedV7109Pi X = selectedV7109Pi Y ∘ f :=
    funext (selectedV7109PiNatural f)
  constructor
  · intro h
    have b := h.comp (selectedV7109Pi X).bijective
    rw [a] at b
    simpa only [← Function.comp_assoc,Equiv.symm_comp_self,Function.id_comp] using
      (selectedV7109Pi Y).symm.bijective.comp b
  · intro h
    have b := (selectedV7109Pi Y).bijective.comp h
    rw [← a] at b
    simpa only [Function.comp_assoc,Equiv.self_comp_symm,Function.comp_id] using
      b.comp (selectedV7109Pi X).symm.bijective

variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable {m : Nat → Nat}

def selectedV7109Grid (m : Nat → Nat) := selectedV7108Space (SelectedV7105Infinite D m)

include h in
theorem selectedV7109Segal (j k : Nat) (u : k ≤ m j) (n : SimplexCategoryᵒᵖ)
    (x y : (selectedV7109Grid D m).obj n) :
    (SelectedV7105Seam D j k x.1 y.1 ∧ x.2 = y.2) ↔
      ∃! z : (selectedV7109Grid D m).obj n, (z.2 = x.2 ∧ z.2 = y.2) ∧
        ∀ l, SelectedV7105Pieces D j k (x.1.val.level l) (y.1.val.level l) (z.1.val.level l) := by
  constructor
  · rintro ⟨p,q⟩
    obtain ⟨z,e,t⟩ := (selectedV7105Segal D h j k x.1 y.1 u).mp p
    exact ⟨(z,x.2),⟨⟨rfl,q⟩,e⟩,fun w l => _root_.Prod.ext (t w.1 l.2) l.1.1⟩
  · rintro ⟨z,⟨⟨p,q⟩,e⟩,t⟩
    refine ⟨(selectedV7105Segal D h j k x.1 y.1 u).mpr ⟨z.1,e,?_⟩,p.symm.trans q⟩
    exact fun w l => congrArg _root_.Prod.fst (t (w,z.2) ⟨⟨p,q⟩,l⟩)

theorem selectedV7109Complete (i : Nat) :
    Function.Bijective (SSet.mapπ₀ (selectedV7108Map (selectedV7105Degenerate D h i))) ↔
      ∀ x, SelectedV7105Iso D i x → D.face i false x = x :=
  (selectedV7109Detect _).trans (selectedV7105Complete D h i)

theorem selectedV7109Base :
    Function.Bijective (SSet.mapπ₀ (selectedV7108Map
      (selectedV7105Degenerate D₉ selectedV7103Global 0))) :=
  (selectedV7109Detect _).mpr selectedV7105BaseComplete

theorem selectedV7109SpaceFive (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps) (d : Nat) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ SSet.π₀ (selectedV7108Space (SelectedV7105Tile (d+1) x y))) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7109Five A B d U V
  exact ⟨x,y,⟨e.trans (selectedV7109Pi _)⟩⟩

def selectedV7109Contract {K : SSet.{0}} (g : selectedV7108Space X ⟶ K) :
    SSet.Homotopy (selectedV7108Out X ≫ selectedV7108In X ≫ g) g where
  h := selectedV7108Cylinder X ≫ g
  h₀ := by
    change SSet.ι₀ ≫ selectedV7108Cylinder X ≫ g = selectedV7108Out X ≫ selectedV7108In X ≫ g
    rw [← Category.assoc,(selectedV7108Ends X).1,Category.assoc]
  h₁ := by
    change SSet.ι₁ ≫ selectedV7108Cylinder X ≫ g = g
    rw [← Category.assoc,(selectedV7108Ends X).2,Category.id_comp]
  rel := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro x
    exact False.elim x.1.2

theorem selectedV7109Universal {K : SSet.{0}} (f : selectedV7107Space X ⟶ K) :
    ∃ g : selectedV7108Space X ⟶ K, selectedV7108In X ≫ g = f ∧
      ∀ u : selectedV7108Space X ⟶ K, selectedV7108In X ≫ u = f → Nonempty (SSet.Homotopy g u) := by
  refine ⟨selectedV7108Out X ≫ f,?_,?_⟩
  · rw [← Category.assoc,selectedV7108Retract,Category.id_comp]
  · rintro u rfl
    exact ⟨selectedV7109Contract u⟩
end Nerve

section Classifying
open Simplicial
variable (C : Type) [Category.{0} C]

-- Directionwise Rezk classifying diagram of the ordinary category.
def selectedV7109Rezk : SimplexCategoryᵒᵖ ⥤ SSet.{0} where
  obj n := CategoryTheory.nerve (Core (ComposableArrows C n.unop.len))
  map f := CategoryTheory.nerveMap (ComposableArrows.whiskerLeftFunctor (C := C)
    (SimplexCategory.toCat.map f.unop).toFunctor).core
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7109Direction (i : Nat) := selectedV7109Rezk (SelectedV7103Object i)

variable {C}
open ComposableArrows

-- Evaluation on the source is fully faithful on the groupoid of invertible edges.
theorem selectedV7109Source (F G : ComposableArrows C 1) [IsIso F.hom] [IsIso G.hom] :
    Function.Bijective (fun e : F ≅ G => e.app 0) := by
  constructor
  · intro e d p
    have q : app' e.hom 0 = app' d.hom 0 := congrArg Iso.hom p
    apply Iso.ext
    refine hom_ext₁ q ?_
    apply (cancel_epi F.hom).mp
    exact (naturality' e.hom 0 1).trans ((congrArg (fun u => u ≫ G.hom) q).trans
      (naturality' d.hom 0 1).symm)
  · intro u
    let v := (asIso F.hom).symm ≪≫ u ≪≫ asIso G.hom
    have h : F.map' 0 1 ≫ v.hom = u.hom ≫ G.map' 0 1 := by
      change F.hom ≫ inv F.hom ≫ u.hom ≫ G.hom = u.hom ≫ G.hom
      rw [IsIso.hom_inv_id_assoc]
    exact ⟨isoMk₁ (F := F) (G := G) u v h, Iso.ext rfl⟩

theorem selectedV7109Essential (F : ComposableArrows C 1) [IsIso F.hom] :
    Nonempty (mk₁ (𝟙 F.left) ≅ F) := by
  refine ⟨isoMk₁ (Iso.refl F.left) (asIso F.hom) ?_⟩
  change 𝟙 F.left ≫ F.hom = 𝟙 F.left ≫ F.hom
  rfl

structure SelectedV7109Fibre (x y : C) where
  arrow : ComposableArrows C 1
  source : x ≅ arrow.left
  target : y ≅ arrow.right

variable {x y : C}
def selectedV7109Value (u : SelectedV7109Fibre x y) :=
  u.source.hom ≫ u.arrow.hom ≫ u.target.inv

def selectedV7109Section (f : x ⟶ y) : SelectedV7109Fibre x y :=
  ⟨mk₁ f,Iso.refl x,Iso.refl y⟩

theorem selectedV7109ValueSection (f : x ⟶ y) :
    selectedV7109Value (selectedV7109Section f) = f := by
  change 𝟙 x ≫ f ≫ 𝟙 y = f
  rw [Category.id_comp,Category.comp_id]

def SelectedV7109Over (u v : SelectedV7109Fibre x y) (e : u.arrow ≅ v.arrow) :=
  app' e.hom 0 = u.source.inv ≫ v.source.hom ∧
  app' e.hom 1 = u.target.inv ≫ v.target.hom

theorem selectedV7109FibreIff (u v : SelectedV7109Fibre x y) :
    selectedV7109Value u = selectedV7109Value v ↔ ∃! e, SelectedV7109Over u v e := by
  have sq : selectedV7109Value u = selectedV7109Value v ↔
      u.arrow.hom ≫ u.target.inv ≫ v.target.hom =
      (u.source.inv ≫ v.source.hom) ≫ v.arrow.hom := by
    rw [← cancel_epi u.source.hom,← cancel_mono v.target.inv]
    simp only [selectedV7109Value,Category.assoc,Iso.hom_inv_id_assoc,Iso.hom_inv_id,Category.comp_id]
  rw [sq]
  constructor
  · intro h
    let e := isoMk₁ (F := u.arrow) (G := v.arrow)
      (u.source.symm ≪≫ v.source) (u.target.symm ≪≫ v.target) h
    refine ⟨e,⟨rfl,rfl⟩,?_⟩
    intro d p
    exact Iso.ext (hom_ext₁ p.1 p.2)
  · rintro ⟨e,⟨p,q⟩,_⟩
    rw [← p,← q]
    exact naturality' e.hom 0 1

theorem selectedV7109Restore (u : SelectedV7109Fibre x y) :
    ∃! e, SelectedV7109Over (selectedV7109Section (selectedV7109Value u)) u e :=
  (selectedV7109FibreIff _ _).mp (selectedV7109ValueSection _)

theorem selectedV7109Factor {Y : Type} (F : SelectedV7109Fibre x y → Y)
    (h : ∀ u v e, SelectedV7109Over u v e → F u = F v) :
    ∃! G : (x ⟶ y) → Y, ∀ u, G (selectedV7109Value u) = F u := by
  refine ⟨fun f => F (selectedV7109Section f),?_,?_⟩
  · intro u
    obtain ⟨e,p,_⟩ := selectedV7109Restore u
    exact h _ _ e p
  · intro G p
    funext f
    exact (congrArg G (selectedV7109ValueSection f).symm).trans (p _)
end Classifying

section Mapping
open ComposableArrows
variable {C : Type} [Category.{0} C] {x y : C}
local notation "M₉" => SelectedV7109Fibre

def SelectedV7109Lift (u v : M₉ x y) := {e : u.arrow ≅ v.arrow // SelectedV7109Over u v e}

theorem selectedV7109Unique {u v : M₉ x y} (p q : SelectedV7109Lift u v) : p = q :=
  Subtype.ext (Iso.ext (hom_ext₁ (p.property.1.trans q.property.1.symm)
    (p.property.2.trans q.property.2.symm)))

theorem selectedV7109Equal {u v : M₉ x y} (p : SelectedV7109Lift u v) :
    selectedV7109Value u = selectedV7109Value v :=
  (selectedV7109FibreIff u v).mpr ⟨p.val,p.property,fun e h =>
    congrArg Subtype.val (selectedV7109Unique (u := u) (v := v) ⟨e,h⟩ p)⟩

def selectedV7109Lift {u v : M₉ x y} (p : selectedV7109Value u = selectedV7109Value v) :
    SelectedV7109Lift u v :=
  let a := ((selectedV7109FibreIff u v).mp p).exists
  ⟨a.choose,a.choose_spec⟩

@[reducible]
def selectedV7109Group (x y : C) : Groupoid.{0} (M₉ x y) where
  Hom := SelectedV7109Lift
  id u := selectedV7109Lift (u := u) (v := u) rfl
  comp f g := selectedV7109Lift ((selectedV7109Equal f).trans (selectedV7109Equal g))
  inv f := selectedV7109Lift (selectedV7109Equal f).symm
  id_comp _ := selectedV7109Unique _ _
  comp_id _ := selectedV7109Unique _ _
  assoc _ _ _ := selectedV7109Unique _ _
  inv_comp _ := selectedV7109Unique _ _
  comp_inv _ := selectedV7109Unique _ _

attribute [local instance] selectedV7109Group

def selectedV7109Mapping (x y : C) := CategoryTheory.nerve (M₉ x y)

def selectedV7109MappingRead (x y : C) :
    SSet.π₀ (selectedV7109Mapping x y) → (x ⟶ y) :=
  SSet.π₀.lift (X := CategoryTheory.nerve (M₉ x y))
    (fun z => selectedV7109Value (nerveEquiv z))
    (fun _ _ e => selectedV7109Equal (CategoryTheory.nerve.homEquiv e))

def selectedV7109MappingEquiv (x y : C) :
    (x ⟶ y) ≃ SSet.π₀ (selectedV7109Mapping x y) where
  toFun f := SSet.π₀.mk (X := CategoryTheory.nerve (M₉ x y)) (mk₀ (selectedV7109Section f))
  invFun := selectedV7109MappingRead x y
  left_inv f := selectedV7109ValueSection f
  right_inv z := by
    obtain ⟨u,rfl⟩ := SSet.π₀.mk_surjective z
    apply SSet.π₀.sound
    refine (CategoryTheory.nerve.homEquiv (C := M₉ x y) (x := mk₀ (selectedV7109Section (selectedV7109Value (nerveEquiv (C := M₉ x y) u)))) (y := u)).symm ?_
    exact selectedV7109Lift (u := selectedV7109Section (selectedV7109Value (nerveEquiv u)))
      (v := nerveEquiv u) (selectedV7109ValueSection _)

theorem selectedV7109RezkFive (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps) (d : Nat) :
    ∃ x y : SelectedV7103Object (d+1),
      Nonempty ((U ⟶ V) ≃ SSet.π₀ (selectedV7109Mapping x y)) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7109Five A B d U V
  let k : (x ⟶ y) ≃ SSet.π₀ (selectedV7109Mapping x y) := selectedV7109MappingEquiv x y
  exact ⟨x,y,⟨(e.trans (selectedV7105Decode (d+1) x y)).trans k⟩⟩

theorem selectedV7109RezkReflect (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y : SelectedV7103Object (d+1), Nonempty (SSet.π₀ (selectedV7109Mapping x y)) ∧
      ¬ Nonempty (SSet.π₀ (selectedV7109Mapping y x)) := by
  obtain ⟨x,y,⟨f⟩,p⟩ := selectedV7103Directed A d
  exact ⟨x,y,⟨selectedV7109MappingEquiv x y f⟩,fun ⟨g⟩ => p ⟨(selectedV7109MappingEquiv y x).symm g⟩⟩

theorem selectedV7109NoFill (A : SelectedV688Vertex a b) :
    ∃ x y : SelectedV7103Object 2, (¬ Nonempty (SSet.π₀ (selectedV7109Mapping x y))) ∧
      ¬ Nonempty (SSet.π₀ (selectedV7109Mapping y x)) := by
  obtain ⟨x,y,p,q⟩ := selectedV7105NoFill A
  exact ⟨x,y,fun ⟨f⟩ => p ⟨(selectedV7105Decode 2 x y).symm
    ((selectedV7109MappingEquiv x y).symm f)⟩,fun ⟨g⟩ => q ⟨(selectedV7105Decode 2 y x).symm
    ((selectedV7109MappingEquiv y x).symm g)⟩⟩

variable {n : Nat}
theorem selectedV7109Spine (F : ComposableArrows C n) :
    mkOfObjOfMapSucc F.obj (fun i : Fin n => F.map' i.val (i.val+1)) = F := by
  refine ComposableArrows.ext (fun _ => rfl) ?_
  intro i h
  simpa only [eqToHom_refl,Category.comp_id,Category.id_comp] using
    mkOfObjOfMapSucc_map_succ F.obj (fun j : Fin n => F.map' j.val (j.val+1)) i h

theorem selectedV7109SpineIso (F G : ComposableArrows C n) (e : ∀ i, F.obj i ≅ G.obj i)
    (p : ∀ (i : Nat) (hi : i < n), F.map' i (i+1) ≫ (e _).hom = (e _).hom ≫ G.map' i (i+1)) :
    ∃! k : F ≅ G, ∀ i, k.app i = e i := by
  refine ⟨ComposableArrows.isoMk e p,fun _ => Iso.ext rfl,?_⟩
  intro k h
  apply Iso.ext
  apply NatTrans.ext
  funext i
  exact congrArg Iso.hom (h i)
end Mapping

set_option maxHeartbeats 3500000

section GlobalLaws
local notation "W₉" => SelectedV7109Total
local notation "T₉" => SelectedV7108Extension
local notation "B₉" => selectedV7107Block
local notation "L₉" => selectedV7108Product
local notation "F₉" => selectedV7109Boundary
local notation "M₉" => selectedV7109Ops.mul
local notation "E₉" => selectedV7109Match
local notation "R₉" => selectedV7106Each
local notation "O₉" => selectedV7106Outer
local notation "A₉" => selectedV7107Pair
variable {P Q R S : SelectedV7106Point}

theorem selectedV7109Compare {f g u v : P ⟶ Q} (x : T₉ (B₉ f g)) (y : T₉ (B₉ u v))
    (p : f = u) (q : g = v) (e : HEq x.base y.base) (h : x.high = y.high) :
    (⟨P,Q,f,g,x⟩ : W₉) = ⟨P,Q,u,v,y⟩ := by
  subst u
  subst v
  rw [selectedV7108Joint (eq_of_heq e) h]

theorem selectedV7109Via {C U V : Cat.{0,0}} {F : C ⥤ U} {G : C ⥤ V}
    (h : U = V) (e : HEq F G) (x : SelectedV7101Arrow C) :
    HEq (selectedV7101Map F x) (selectedV7101Map G x) := by
  subst V
  rw [eq_of_heq e]

theorem selectedV7109Unit (i : Nat) (x : W₉) :
    M₉ i (F₉ i false x) x = x ∧ M₉ i x (F₉ i true x) = x := by
  obtain ⟨P,Q,f,g,x⟩ := x
  match i with
  | 0 =>
    obtain ⟨_,l,r,_,_⟩ := selectedV7106Strict
    constructor
    · change M₉ 0 (selectedV7109Object P) ⟨P,Q,f,g,x⟩ = _
      unfold selectedV7109Object selectedV7109Path
      rw [selectedV7109OuterOp]
      unfold selectedV7109Outer
      refine selectedV7109Compare _ _ (Category.id_comp f) (Category.id_comp g) ?_ ?_
      · exact selectedV7109Via (C := B₉ f g) (U := B₉ (𝟙 P ≫ f) (𝟙 P ≫ g)) (V := B₉ f g)
          (F := CategoryTheory.Prod.sectR ((R₉ P P).unit (𝟙 P)) (B₉ f g) ⋙ O₉ (𝟙 P) (𝟙 P) f g)
          (G := 𝟭 _) (by rw [Category.id_comp,Category.id_comp]) (l P Q f g) x.base
      · exact ((selectedV7108Monoid selectedV7108Zero x.high x.high).2.1).trans
          (selectedV7108Monoid x.high x.high x.high).1
    · change M₉ 0 ⟨P,Q,f,g,x⟩ (selectedV7109Object Q) = _
      unfold selectedV7109Object selectedV7109Path
      rw [selectedV7109OuterOp]
      unfold selectedV7109Outer
      refine selectedV7109Compare _ _ (Category.comp_id f) (Category.comp_id g) ?_ ?_
      · exact selectedV7109Via (C := B₉ f g) (U := B₉ (f ≫ 𝟙 Q) (g ≫ 𝟙 Q)) (V := B₉ f g)
          (F := CategoryTheory.Prod.sectL (B₉ f g) ((R₉ Q Q).unit (𝟙 Q)) ⋙ O₉ f g (𝟙 Q) (𝟙 Q))
          (G := 𝟭 _) (by rw [Category.comp_id,Category.comp_id]) (r P Q f g) x.base
      · exact (selectedV7108Monoid x.high x.high x.high).1
  | 1 =>
    constructor
    · change M₉ 1 (selectedV7109Path f) ⟨P,Q,f,g,x⟩ = _
      unfold selectedV7109Path
      rw [selectedV7109InnerOp]
      unfold selectedV7109Inner
      refine selectedV7109Compare _ _ rfl rfl ?_ ?_
      · exact selectedV7109Via (C := B₉ f g) (U := B₉ f g) (V := B₉ f g)
          (F := CategoryTheory.Prod.sectR ((R₉ P Q).unit f) (B₉ f g) ⋙ (R₉ P Q).comp f f g)
          (G := 𝟭 _) rfl (heq_of_eq ((R₉ P Q).leftUnit f g)) x.base
      · exact ((selectedV7108Monoid selectedV7108Zero x.high x.high).2.1).trans
          (selectedV7108Monoid x.high x.high x.high).1
    · change M₉ 1 ⟨P,Q,f,g,x⟩ (selectedV7109Path g) = _
      unfold selectedV7109Path
      rw [selectedV7109InnerOp]
      unfold selectedV7109Inner
      refine selectedV7109Compare _ _ rfl rfl ?_ ?_
      · exact selectedV7109Via (C := B₉ f g) (U := B₉ f g) (V := B₉ f g)
          (F := CategoryTheory.Prod.sectL (B₉ f g) ((R₉ P Q).unit g) ⋙ (R₉ P Q).comp f g g)
          (G := 𝟭 _) rfl (heq_of_eq ((R₉ P Q).rightUnit f g)) x.base
      · exact (selectedV7108Monoid x.high x.high x.high).1
  | j+2 =>
    have l := (selectedV7108ProductStrict (B₉ f g)).laws (j+1)
    simp only [selectedV7109Boundary,selectedV7109HigherOp]
    exact ⟨congrArg (fun a => (⟨P,Q,f,g,a⟩ : W₉)) (l.left (Fin.last j) x),
      congrArg (fun a => (⟨P,Q,f,g,a⟩ : W₉)) (l.right (Fin.last j) x)⟩

theorem selectedV7109ViaExact {C U V : Cat.{0,0}} {F : C ⥤ U} {G : C ⥤ V}
    {p : U = V} (e : selectedV794Exact C U V p F G) (x : SelectedV7101Arrow C) :
    HEq (selectedV7101Map F x) (selectedV7101Map G x) := selectedV7109Via p e x

theorem selectedV7109Assoc (i : Nat) (x y z : W₉) (a : E₉ i x y) (b : E₉ i y z) :
    M₉ i (M₉ i x y) z = M₉ i x (M₉ i y z) := by
  obtain ⟨P,Q,f,g,x⟩ := x
  obtain ⟨U,V,u,v,y⟩ := y
  obtain ⟨R,S,r,s,z⟩ := z
  match i with
  | 0 =>
    have eU : Q = U := congrArg SelectedV7109Total.left a
    subst U
    have eR : V = R := congrArg SelectedV7109Total.left b
    subst R
    simp only [selectedV7109OuterOp,selectedV7109Outer]
    refine selectedV7109Compare _ _ (Category.assoc f u r) (Category.assoc g v s) ?_
      (selectedV7108Monoid x.high y.high z.high).2.2
    exact selectedV7109ViaExact (selectedV7106Strict.2.2.2.1 P Q V S f g u v r s)
      (A₉ (A₉ x.base y.base) z.base)
  | 1 =>
    have eU : P = U := congrArg SelectedV7109Total.left a
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right a
    subst V
    have eu : g = u := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.1
    subst u
    have eR : P = R := congrArg SelectedV7109Total.left b
    subst R
    have eS : Q = S := congrArg SelectedV7109Total.right b
    subst S
    have er : v = r := eq_of_heq (SelectedV7109Total.mk.inj b).2.2.1
    subst r
    simp only [selectedV7109InnerOp,selectedV7109Inner]
    refine selectedV7109Compare _ _ rfl rfl ?_ (selectedV7108Monoid x.high y.high z.high).2.2
    have h := (R₉ P Q).assoc f g v s
    exact heq_of_eq (congrArg (fun F : ((B₉ f g × B₉ g v) × B₉ v s) ⥤ B₉ f s =>
      selectedV7101Map (C := Cat.of ((B₉ f g × B₉ g v) × B₉ v s)) (E := B₉ f s)
        F (A₉ (A₉ x.base y.base) z.base)) h)
  | k+2 =>
    have eU : P = U := congrArg SelectedV7109Total.left a
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right a
    subst V
    have eu : f = u := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.1
    subst u
    have ev : g = v := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.2.1
    subst v
    have eR : P = R := congrArg SelectedV7109Total.left b
    subst R
    have eS : Q = S := congrArg SelectedV7109Total.right b
    subst S
    have er : f = r := eq_of_heq (SelectedV7109Total.mk.inj b).2.2.1
    subst r
    have es : g = s := eq_of_heq (SelectedV7109Total.mk.inj b).2.2.2.1
    subst s
    simp only [selectedV7109HigherOp]
    exact congrArg (fun w => (⟨P,Q,f,g,w⟩ : W₉))
      (((selectedV7108ProductStrict (B₉ f g)).laws (k+1)).assoc (Fin.last k) x y z
        (selectedV7109Faithful (f := f) (g := g) a) (selectedV7109Faithful (f := f) (g := g) b))

theorem selectedV7109Ends (i : Nat) (x y : W₉) (a : E₉ i x y) :
    F₉ i false (M₉ i x y) = F₉ i false x ∧ F₉ i true (M₉ i x y) = F₉ i true y := by
  obtain ⟨P,Q,f,g,x⟩ := x
  obtain ⟨U,V,u,v,y⟩ := y
  match i with
  | 0 =>
    have eU : Q = U := congrArg SelectedV7109Total.left a
    subst U
    rw [selectedV7109OuterOp]
    exact ⟨rfl,rfl⟩
  | 1 =>
    have eU : P = U := congrArg SelectedV7109Total.left a
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right a
    subst V
    have eu : g = u := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.1
    subst u
    rw [selectedV7109InnerOp]
    exact ⟨rfl,rfl⟩
  | k+2 =>
    have eU : P = U := congrArg SelectedV7109Total.left a
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right a
    subst V
    have eu : f = u := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.1
    subst u
    have ev : g = v := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.2.1
    subst v
    rw [selectedV7109HigherOp]
    have t := (selectedV7108ProductStrict (B₉ f g)).laws (k+1)
    have p : (L₉ (B₉ f g)).face k true x = (L₉ (B₉ f g)).face k false y :=
      selectedV7109Faithful (f := f) (g := g) a
    exact ⟨congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉)) (t.src (Fin.last k) x y p),
      congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉)) (t.tgt (Fin.last k) x y p)⟩

theorem selectedV7109Parallel (i : Nat) (a b : Bool) (x : W₉) :
    F₉ i a (F₉ i b x) = F₉ i b x := by
  match i with
  | 0 => cases a <;> rfl
  | 1 => cases a <;> rfl
  | k+2 =>
    exact congrArg (fun z => (⟨x.left,x.right,x.src,x.tgt,z⟩ : W₉))
      (((selectedV7108ProductStrict (B₉ x.src x.tgt)).laws (k+1)).parallel (Fin.last k) a b x.data)

theorem selectedV7109Globular (i j : Nat) (h : i < j) (a b : Bool) (x : W₉) :
    F₉ i a (F₉ j b x) = F₉ i a x ∧ F₉ j a (F₉ i b x) = F₉ i b x := by
  have unit (k : Nat) {A B : SelectedV7106Point} (f : A ⟶ B) :
      F₉ (k+2) a (selectedV7109Path f) = selectedV7109Path f := by
    refine congrArg (fun z => (⟨A,B,f,f,z⟩ : W₉)) (selectedV7108Joint ?_ (selectedV7108Ext ?_))
    · cases k with
      | zero => cases a <;> rfl
      | succ k => exact (selectedV7107Tail k a _ (selectedV7101Id (B₉ f f) ((R₉ A B).unit f))).1
    · funext l c
      change selectedV7108Face k a selectedV7108Zero.val l c = 0
      simp [selectedV7108Face,selectedV7108Zero]
  match i,j with
  | _,0 => omega
  | 0,1 => cases a <;> cases b <;> exact ⟨rfl,rfl⟩
  | _+1,1 => omega
  | 0,k+2 => exact ⟨rfl,unit k (𝟙 (if b then x.right else x.left))⟩
  | 1,k+2 => exact ⟨rfl,unit k (if b then x.tgt else x.src)⟩
  | k+2,l+2 =>
    have p : (⟨k,by omega⟩ : Fin (l+1)) < Fin.last l := by
      change k < l
      omega
    have t := (selectedV7108ProductStrict (B₉ x.src x.tgt)).laws (l+1)
    exact ⟨congrArg (fun z => (⟨x.left,x.right,x.src,x.tgt,z⟩ : W₉)) (t.lower _ _ p a b x.data),
      congrArg (fun z => (⟨x.left,x.right,x.src,x.tgt,z⟩ : W₉)) (t.upper _ _ p a b x.data)⟩

theorem selectedV7109Compat (i j : Nat) (h : i < j) (a : Bool) (x y : W₉) (p : E₉ i x y) :
    F₉ j a (M₉ i x y) = M₉ i (F₉ j a x) (F₉ j a y) := by
  obtain ⟨P,Q,f,g,x⟩ := x
  obtain ⟨U,V,u,v,y⟩ := y
  match i,j with
  | _,0 => omega
  | _+1,1 => omega
  | 0,1 =>
    have eU : Q = U := congrArg SelectedV7109Total.left p
    subst U
    rw [selectedV7109OuterOp]
    have one (l : P ⟶ Q) (r : Q ⟶ V) :
        selectedV7109Path (l ≫ r) = M₉ 0 (selectedV7109Path l) (selectedV7109Path r) := by
      unfold selectedV7109Path
      rw [selectedV7109OuterOp]
      unfold selectedV7109Outer
      refine selectedV7109Compare _ _ rfl rfl ?_ rfl
      have t := selectedV7106Strict.1 P Q V l r
      have z := (O₉ l l r r).map_id ((R₉ P Q).unit l,(R₉ Q V).unit r)
      exact heq_of_eq ((congrArg (selectedV7101Id (B₉ (l ≫ r) (l ≫ r))) t.symm).trans
        (congrArg (fun m => (⟨_,_,m⟩ : SelectedV7101Arrow (B₉ (l ≫ r) (l ≫ r)))) z.symm))
    cases a
    · exact one f u
    · exact one g v
  | 0,k+2 =>
    have eU : Q = U := congrArg SelectedV7109Total.left p
    subst U
    rw [selectedV7109OuterOp]
    simp only [selectedV7109OuterOp,selectedV7109Boundary,selectedV7109Outer]
    exact congrArg (fun z => (⟨P,V,f ≫ u,g ≫ v,z⟩ : W₉))
      (selectedV7108TensorFace (C := B₉ f g) (E := B₉ u v) (H := B₉ (f ≫ u) (g ≫ v))
        (O₉ f g u v) x y k a).symm
  | 1,k+2 =>
    have eU : P = U := congrArg SelectedV7109Total.left p
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right p
    subst V
    have eu : g = u := eq_of_heq (SelectedV7109Total.mk.inj p).2.2.1
    subst u
    rw [selectedV7109InnerOp]
    simp only [selectedV7109InnerOp,selectedV7109Boundary,selectedV7109Inner]
    exact congrArg (fun z => (⟨P,Q,f,v,z⟩ : W₉))
      (selectedV7108TensorFace (C := B₉ f g) (E := B₉ g v) (H := B₉ f v)
        ((R₉ P Q).comp f g v) x y k a).symm
  | k+2,l+2 =>
    have eU : P = U := congrArg SelectedV7109Total.left p
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right p
    subst V
    have eu : f = u := eq_of_heq (SelectedV7109Total.mk.inj p).2.2.1
    subst u
    have ev : g = v := eq_of_heq (SelectedV7109Total.mk.inj p).2.2.2.1
    subst v
    rw [selectedV7109HigherOp]
    simp only [selectedV7109Boundary,selectedV7109HigherOp]
    have lt : (⟨k,by omega⟩ : Fin (l+1)) < Fin.last l := by
      change k < l
      omega
    exact congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉))
      (((selectedV7108ProductStrict (B₉ f g)).laws (l+1)).boundary _ _ lt a x y
        (selectedV7109Faithful (f := f) (g := g) p))

theorem selectedV7109Swap (i j : Nat) (h : i < j) (x y z w : W₉)
    (a : E₉ i x y) (b : E₉ i z w) (c : E₉ j x z) (d : E₉ j y w) :
    M₉ j (M₉ i x y) (M₉ i z w) = M₉ i (M₉ j x z) (M₉ j y w) := by
  obtain ⟨P,Q,f,g,x⟩ := x
  obtain ⟨U,V,u,v,y⟩ := y
  obtain ⟨R,S,r,s,z⟩ := z
  obtain ⟨K,N,l,t,w⟩ := w
  match i,j with
  | _,0 => omega
  | _+1,1 => omega
  | 0,1 =>
    have eU : Q = U := congrArg SelectedV7109Total.left a
    subst U
    have eR : P = R := congrArg SelectedV7109Total.left c
    subst R
    have eS : Q = S := congrArg SelectedV7109Total.right c
    subst S
    have er : g = r := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.1
    subst r
    have eK : Q = K := congrArg SelectedV7109Total.left d
    subst K
    have eN : V = N := congrArg SelectedV7109Total.right d
    subst N
    have el : v = l := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.1
    subst l
    simp only [selectedV7109OuterOp,selectedV7109Outer,selectedV7109InnerOp,selectedV7109Inner]
    refine selectedV7109Compare _ _ rfl rfl ?_ (selectedV7108Exchange x.high y.high z.high w.high)
    exact selectedV7109ViaExact (selectedV7106Strict.2.2.2.2 P Q V f g s u v t)
      (A₉ (A₉ x.base y.base) (A₉ z.base w.base))
  | 0,k+2 =>
    have eU : Q = U := congrArg SelectedV7109Total.left a
    subst U
    have eR : P = R := congrArg SelectedV7109Total.left c
    subst R
    have eS : Q = S := congrArg SelectedV7109Total.right c
    subst S
    have er : f = r := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.1
    subst r
    have es : g = s := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.2.1
    subst s
    have eK : Q = K := congrArg SelectedV7109Total.left d
    subst K
    have eN : V = N := congrArg SelectedV7109Total.right d
    subst N
    have el : u = l := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.1
    subst l
    have et : v = t := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.2.1
    subst t
    simp only [selectedV7109OuterOp,selectedV7109Outer,selectedV7109HigherOp]
    exact congrArg (fun m => (⟨P,V,f ≫ u,g ≫ v,m⟩ : W₉))
      (selectedV7108TensorMul (C := B₉ f g) (E := B₉ u v) (H := B₉ (f ≫ u) (g ≫ v))
        (O₉ f g u v) x z y w k (selectedV7109Faithful (f := f) (g := g) c)
        (selectedV7109Faithful (f := u) (g := v) d)).symm
  | 1,k+2 =>
    have eU : P = U := congrArg SelectedV7109Total.left a
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right a
    subst V
    have eu : g = u := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.1
    subst u
    have eR : P = R := congrArg SelectedV7109Total.left c
    subst R
    have eS : Q = S := congrArg SelectedV7109Total.right c
    subst S
    have er : f = r := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.1
    subst r
    have es : g = s := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.2.1
    subst s
    have eK : P = K := congrArg SelectedV7109Total.left d
    subst K
    have eN : Q = N := congrArg SelectedV7109Total.right d
    subst N
    have el : g = l := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.1
    subst l
    have et : v = t := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.2.1
    subst t
    simp only [selectedV7109InnerOp,selectedV7109Inner,selectedV7109HigherOp]
    exact congrArg (fun m => (⟨P,Q,f,v,m⟩ : W₉))
      (selectedV7108TensorMul (C := B₉ f g) (E := B₉ g v) (H := B₉ f v)
        ((R₉ P Q).comp f g v) x z y w k (selectedV7109Faithful (f := f) (g := g) c)
        (selectedV7109Faithful (f := g) (g := v) d)).symm
  | k+2,m+2 =>
    have eU : P = U := congrArg SelectedV7109Total.left a
    subst U
    have eV : Q = V := congrArg SelectedV7109Total.right a
    subst V
    have eu : f = u := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.1
    subst u
    have ev : g = v := eq_of_heq (SelectedV7109Total.mk.inj a).2.2.2.1
    subst v
    have eR : P = R := congrArg SelectedV7109Total.left c
    subst R
    have eS : Q = S := congrArg SelectedV7109Total.right c
    subst S
    have er : f = r := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.1
    subst r
    have es : g = s := eq_of_heq (SelectedV7109Total.mk.inj c).2.2.2.1
    subst s
    have eK : P = K := congrArg SelectedV7109Total.left d
    subst K
    have eN : Q = N := congrArg SelectedV7109Total.right d
    subst N
    have el : f = l := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.1
    subst l
    have et : g = t := eq_of_heq (SelectedV7109Total.mk.inj d).2.2.2.1
    subst t
    simp only [selectedV7109HigherOp]
    have lt : (⟨k,by omega⟩ : Fin (m+1)) < Fin.last m := by
      change k < m
      omega
    exact congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉))
      (((selectedV7108ProductStrict (B₉ f g)).laws (m+1)).exchange _ _ lt x y z w
        (selectedV7109Faithful (f := f) (g := g) a) (selectedV7109Faithful (f := f) (g := g) b)
        (selectedV7109Faithful (f := f) (g := g) c) (selectedV7109Faithful (f := f) (g := g) d))

theorem selectedV7109Strict : SelectedV7102Strict selectedV7109Ops := by
  refine ⟨fun n => ?_,selectedV7109Exhaust⟩
  exact ⟨fun i => selectedV7109Parallel i.val,
    fun i j h a b x => (selectedV7109Globular i.val j.val h a b x).1,
    fun i j h a b x => (selectedV7109Globular i.val j.val h a b x).2,
    fun i x y p => dif_neg (show ¬ E₉ i.val x y from p),
    fun i x y p => (selectedV7109Ends i.val x y p).1,
    fun i x y p => (selectedV7109Ends i.val x y p).2,
    fun i x => (selectedV7109Unit i.val x).1,
    fun i x => (selectedV7109Unit i.val x).2,
    fun i => selectedV7109Assoc i.val,
    fun i j => selectedV7109Compat i.val j.val,
    fun i j => selectedV7109Swap i.val j.val⟩
end GlobalLaws


section Weak
variable {X Y : Type} (D : SelectedV7102Ops X) (h : SelectedV7102Strict D) (E : SelectedV7102Ops Y)
local notation "S₉" => selectedV7108Space

structure SelectedV7109Natural where
  app : ∀ n, S₉ (SelectedV7104Grid D n) ⟶ S₉ (SelectedV7104Grid E n)
  order : ∀ n (f : SelectedV7104Order n),
    selectedV7108Map (selectedV7104Restrict D f) ≫ app n =
      app n ≫ selectedV7108Map (selectedV7104Restrict E f)
  cut : ∀ n, app (n+1) ≫ selectedV7108Map (selectedV7105Cut E (n := n)) =
    selectedV7108Map (selectedV7105Cut D (n := n)) ≫ app n

def selectedV7109Forget (F : SelectedV7109Natural D E) : SelectedV7105Natural D E where
  app n x := (selectedV7109Pi _).symm (SSet.mapπ₀ (F.app n) (selectedV7109Pi _ x))
  order n f x := by
    apply (selectedV7109Pi _).injective
    rw [Equiv.apply_symm_apply,← selectedV7109PiNatural,← selectedV7109PiNatural,
      Equiv.apply_symm_apply,← SSet.mapπ₀_comp_apply,F.order,SSet.mapπ₀_comp_apply]
  cut n x := by
    apply (selectedV7109Pi _).injective
    rw [← selectedV7109PiNatural,Equiv.apply_symm_apply,Equiv.apply_symm_apply,
      ← selectedV7109PiNatural,← SSet.mapπ₀_comp_apply,F.cut,SSet.mapπ₀_comp_apply]

def selectedV7109Promote (T : SelectedV7105Natural D E) : SelectedV7109Natural D E where
  app n := selectedV7108Map (T.app n)
  order n f := by
    apply SSet.hom_ext
    intro m
    apply ConcreteCategory.hom_ext
    intro x
    exact _root_.Prod.ext (T.order n f x.1) rfl
  cut n := by
    apply SSet.hom_ext
    intro m
    apply ConcreteCategory.hom_ext
    intro x
    exact _root_.Prod.ext (T.cut n x.1) rfl

theorem selectedV7109ForgetPromote (T : SelectedV7105Natural D E) :
    selectedV7109Forget D E (selectedV7109Promote D E T) = T := by
  have extn (U V : SelectedV7105Natural D E) (p : U.app = V.app) : U = V := by
    rcases U with ⟨u,_,_⟩
    rcases V with ⟨v,_,_⟩
    change u = v at p
    subst v
    rfl
  apply extn
  funext n x
  exact (selectedV7109Pi _).symm_apply_apply (T.app n x)

include h in
theorem selectedV7109UniversalMap (F : SelectedV7109Natural D E) :
    ∃! f : {f : X → Y // SelectedV7102Map D E f},
      ∀ n, SSet.mapπ₀ (F.app n) = SSet.mapπ₀
        ((selectedV7109Promote D E (selectedV7105Act D E f.val f.property)).app n) := by
  let e := selectedV7105FullyFaithful D h E
  let T := selectedV7109Forget D E F
  refine ⟨e.symm T,?_,?_⟩
  · intro n
    change _ = SSet.mapπ₀ ((selectedV7109Promote D E (e (e.symm T))).app n)
    rw [e.apply_symm_apply]
    funext c
    obtain ⟨x,rfl⟩ := (selectedV7109Pi (SelectedV7104Grid D n)).surjective c
    exact ((selectedV7109Pi _).apply_symm_apply (SSet.mapπ₀ (F.app n) (selectedV7109Pi _ x))).symm
  · intro f p
    apply e.injective
    rw [e.apply_symm_apply,← selectedV7109ForgetPromote D E (e f)]
    have q : ∀ n, SSet.mapπ₀ (F.app n) = SSet.mapπ₀ ((selectedV7109Promote D E (e f)).app n) := p
    have extn (U V : SelectedV7105Natural D E) (a : U.app = V.app) : U = V := by
      rcases U with ⟨u,_,_⟩
      rcases V with ⟨v,_,_⟩
      change u = v at a
      subst v
      rfl
    apply extn
    funext n x
    exact congrArg (fun r => (selectedV7109Pi (SelectedV7104Grid E n)).symm
      (r (selectedV7109Pi (SelectedV7104Grid D n) x))) (q n).symm
end Weak

#print axioms selectedV7109Roots
#print axioms selectedV7109Stable
#print axioms SelectedV7109Below
#print axioms selectedV7109Finite
#print axioms selectedV7109Top
#print axioms selectedV7109Bounded
#print axioms selectedV7109Coincide
#print axioms selectedV7109Contrast
#print axioms selectedV7109SingleInj
#print axioms selectedV7109SingleFace
#print axioms selectedV7109Read
#print axioms selectedV7109Cell
#print axioms selectedV7109Face
#print axioms selectedV7109Point
#print axioms selectedV7109Encode
#print axioms selectedV7109Full
#print axioms selectedV7109Five
#print axioms selectedV7109Nonunit
#print axioms SelectedV7109Total
#print axioms selectedV7109Path
#print axioms selectedV7109Object
#print axioms selectedV7109Boundary
#print axioms selectedV7109Lock
#print axioms selectedV7109Faithful
#print axioms selectedV7109Outer
#print axioms selectedV7109Inner
#print axioms selectedV7109Match
#print axioms selectedV7109OuterIff
#print axioms selectedV7109Join
#print axioms selectedV7109Ops
#print axioms selectedV7109On
#print axioms selectedV7109OuterOp
#print axioms selectedV7109InnerOp
#print axioms selectedV7109HigherOp
#print axioms selectedV7109Exhaust
#print axioms selectedV7109Pi
#print axioms selectedV7109PiNatural
#print axioms selectedV7109Detect
#print axioms selectedV7109Grid
#print axioms selectedV7109Segal
#print axioms selectedV7109Complete
#print axioms selectedV7109Base
#print axioms selectedV7109SpaceFive
#print axioms selectedV7109Contract
#print axioms selectedV7109Universal
#print axioms selectedV7109Rezk
#print axioms selectedV7109Direction
#print axioms selectedV7109Source
#print axioms selectedV7109Essential
#print axioms SelectedV7109Fibre
#print axioms selectedV7109Value
#print axioms selectedV7109Section
#print axioms selectedV7109ValueSection
#print axioms SelectedV7109Over
#print axioms selectedV7109FibreIff
#print axioms selectedV7109Restore
#print axioms selectedV7109Factor
#print axioms SelectedV7109Lift
#print axioms selectedV7109Unique
#print axioms selectedV7109Equal
#print axioms selectedV7109Lift
#print axioms selectedV7109Group
#print axioms selectedV7109Mapping
#print axioms selectedV7109MappingRead
#print axioms selectedV7109MappingEquiv
#print axioms selectedV7109RezkFive
#print axioms selectedV7109RezkReflect
#print axioms selectedV7109NoFill
#print axioms selectedV7109Spine
#print axioms selectedV7109SpineIso
#print axioms selectedV7109Compare
#print axioms selectedV7109Via
#print axioms selectedV7109Unit
#print axioms selectedV7109ViaExact
#print axioms selectedV7109Assoc
#print axioms selectedV7109Ends
#print axioms selectedV7109Parallel
#print axioms selectedV7109Globular
#print axioms selectedV7109Compat
#print axioms selectedV7109Swap
#print axioms selectedV7109Strict
#print axioms SelectedV7109Natural
#print axioms selectedV7109Forget
#print axioms selectedV7109Promote
#print axioms selectedV7109ForgetPromote
#print axioms selectedV7109UniversalMap
end
end KUOS.Architecture.QiC60SharedEdgeV7109
