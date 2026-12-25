import KUOS.Architecture.QiC60DirectedTowerV7_108
import Mathlib.CategoryTheory.Core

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
  apply selectedV7103Ext rfl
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
  apply selectedV7103Ext rfl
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
end
end KUOS.Architecture.QiC60SharedEdgeV7109
