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
  selectedV7109On _ _ _ rfl

theorem selectedV7109InnerOp (f g h : P ⟶ Q)
    (x : T₉ (selectedV7107Block f g)) (y : T₉ (selectedV7107Block g h)) :
    selectedV7109Ops.mul 1 ⟨P,Q,f,g,x⟩ ⟨P,Q,g,h,y⟩ = selectedV7109Inner f g h x y :=
  selectedV7109On _ _ _ rfl

theorem selectedV7109HigherOp (i : Nat) (f g : P ⟶ Q)
    (x y : T₉ (selectedV7107Block f g)) :
    selectedV7109Ops.mul (i+2) ⟨P,Q,f,g,x⟩ ⟨P,Q,f,g,y⟩ =
      ⟨P,Q,f,g,(selectedV7108Product (selectedV7107Block f g)).mul i x y⟩ := by
  classical
  let H := selectedV7108Product (selectedV7107Block f g)
  by_cases h : H.face i true x = H.face i false y
  · exact selectedV7109On _ _ _ (congrArg (fun z => (⟨P,Q,f,g,z⟩ : W₉)) h)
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
    simpa only [Function.comp_assoc,Equiv.symm_comp_self,Function.id_comp] using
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
end
end KUOS.Architecture.QiC60SharedEdgeV7109
