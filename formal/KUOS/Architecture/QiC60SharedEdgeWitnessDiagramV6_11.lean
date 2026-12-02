import KUOS.Architecture.QiC60SharedEdgeHigherTransportV6_10
import Kuu.F112.PolygonNativeF40FunctorComparison
import Mathlib.CategoryTheory.PathCategory.Basic

/-!
Qi v6.11 R5: genuine shared-edge supported witness diagram.
For every physical edge, endpoint and incident face, realize the SAME
flag-indexed pair of native block histories using actual incidence functors.
Four stages are supported at the actual shared-edge anchor, not a bijection
of all polygon sectors. The common free quiver has the actual long and short
F54 pentagon routes and both directed F55 witnesses as its realizations.
It maps into the P89 and P93 genuine witness-quotient categories, without
assuming cancellation of reverse witnesses, or global cross-face transport.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV611
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV610
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

def selectedV611Flag (e : Edge) (i j : Bool) : Fin 3 ⥤ Site :=
  flagTriangle e i j

theorem selectedV611FlagVertices (e : Edge) (i j : Bool) :
    (selectedV611Flag e i j).obj 0 = Site.vertex (flagVertex e i) ∧
    (selectedV611Flag e i j).obj 1 = Site.edge e ∧
    (selectedV611Flag e i j).obj 2 = Site.face (faceAt e j) := by
  exact ⟨rfl, rfl, rfl⟩

theorem selectedV611CommonEdge (e : Edge) (i : Bool) :
    (selectedV611Flag e i false).obj 1 =
      (selectedV611Flag e i true).obj 1 := rfl

theorem selectedV611CommonEndpoint (e : Edge) (i : Bool) :
    (selectedV611Flag e i false).obj 0 =
      (selectedV611Flag e i true).obj 0 := rfl

def selectedV611CommonFirst : Nat → KuuNativeBlocks (0 : Fin 3) 2
  | 0 => .snoc (.snoc (.empty 0)
      (KuuNativePath.single (homOfLE (show (0 : Fin 3) ≤ 1 by decide))))
      (KuuNativePath.single (homOfLE (show (1 : Fin 3) ≤ 2 by decide)))
  | n + 1 => .snoc (selectedV611CommonFirst n) (.nil 2)

def selectedV611CommonSecond : Nat → KuuNativeBlocks (0 : Fin 3) 2
  | 0 => KuuNativeBlocks.singleton
      (KuuNativePath.single (homOfLE (show (0 : Fin 3) ≤ 2 by decide)))
  | n + 1 => .snoc (selectedV611CommonSecond n) (.nil 2)

def selectedV611First (e : Edge) (i j : Bool) (n : Nat) :
    KuuNativeBlocks (Site.vertex (flagVertex e i)) (Site.face (faceAt e j)) :=
  (selectedV611CommonFirst n).map (selectedV611Flag e i j)

def selectedV611Second (e : Edge) (i j : Bool) (n : Nat) :
    KuuNativeBlocks (Site.vertex (flagVertex e i)) (Site.face (faceAt e j)) :=
  (selectedV611CommonSecond n).map (selectedV611Flag e i j)

theorem selectedV611AxesDistinct (e : Edge) (i j : Bool) :
    selectedV611First e i j 0 ≠ selectedV611Second e i j 0 := by
  intro h
  have h' := congrArg (fun b => b.blockCount) h
  have hFirst : (selectedV611First e i j 0).blockCount =
      (selectedV611CommonFirst 0).blockCount :=
    KuuNativeBlocks.blockCount_map (selectedV611Flag e i j) (selectedV611CommonFirst 0)
  have hSecond : (selectedV611Second e i j 0).blockCount =
      (selectedV611CommonSecond 0).blockCount :=
    KuuNativeBlocks.blockCount_map (selectedV611Flag e i j) (selectedV611CommonSecond 0)
  have hc := hFirst.symm.trans (h'.trans hSecond)
  exact (by decide : (2 : Nat) ≠ 1) hc

theorem selectedV611AxesComposite (e : Edge) (i j : Bool) (n : Nat) :
    (selectedV611First e i j n).composite =
      (selectedV611Second e i j n).composite :=
  Subsingleton.elim _ _

def selectedV611Stage (e : Edge) (i j : Bool) (k : Fin 4) :
    KuuNativeF45Tree (faceAt e j) 1 1
      (selectedV611First e i j k.val) (selectedV611Second e i j k.val)
      (selectedV611First e i j (k.val + 1)) (selectedV611Second e i j (k.val + 1)) :=
  .leaf (selectedV610Anchor e j)
    (if k.val % 2 = 0 then .firstAxisFirst else .secondAxisFirst)
    ((KuuNativeAxisTrace.insertNilOnce (selectedV611CommonFirst k.val)).map
      (selectedV611Flag e i j))
    ((KuuNativeAxisTrace.insertNilOnce (selectedV611CommonSecond k.val)).map
      (selectedV611Flag e i j))

def selectedV611Start (e : Edge) (i j : Bool) :=
  KuuNativeF45Tree.pentagon0 (selectedV611Stage e i j 0)
    (selectedV611Stage e i j 1) (selectedV611Stage e i j 2)
    (selectedV611Stage e i j 3)

def selectedV611Finish (e : Edge) (i j : Bool) :=
  KuuNativeF45Tree.pentagon3 (selectedV611Stage e i j 0)
    (selectedV611Stage e i j 1) (selectedV611Stage e i j 2)
    (selectedV611Stage e i j 3)

theorem selectedV611Support (e : Edge) (i j : Bool) :
    (selectedV611Start e i j).sectors =
      List.replicate 4 (selectedV610Anchor e j) := rfl

theorem selectedV611PhysicalSupport (e : Edge) (i j : Bool) :
    ∀ k ∈ (selectedV611Start e i j).sectors,
      cyclicBoundaryEdge (faceAt e j) k.1.val = e := by
  rw [selectedV611Support]
  intro k hk
  have h : k = selectedV610Anchor e j := (List.mem_replicate.mp hk).2
  rw [h]
  exact selectedV610Anchor_edge e j

def selectedV611Long (e : Edge) (i j : Bool) :=
  KuuNativeF45Tree.DepthRotationRoute.pentagonLong (selectedV611Stage e i j 0)
    (selectedV611Stage e i j 1) (selectedV611Stage e i j 2)
    (selectedV611Stage e i j 3)

def selectedV611Short (e : Edge) (i j : Bool) :=
  KuuNativeF45Tree.DepthRotationRoute.pentagonShort (selectedV611Stage e i j 0)
    (selectedV611Stage e i j 1) (selectedV611Stage e i j 2)
    (selectedV611Stage e i j 3)

theorem selectedV611Routes_ne (e : Edge) (i j : Bool) :
    selectedV611Long e i j ≠ selectedV611Short e i j :=
  KuuNativeF45Tree.DepthRotationRoute.pentagonLong_ne_short
    (selectedV611Stage e i j 0) (selectedV611Stage e i j 1)
    (selectedV611Stage e i j 2) (selectedV611Stage e i j 3)

def selectedV611Pentagon (e : Edge) (i j : Bool) :
    KuuNativeF45Tree.DepthRotationRoute.PresentedCell (faceAt e j)
      (selectedV611Long e i j) (selectedV611Short e i j) :=
  .pentagon (selectedV611Stage e i j 0) (selectedV611Stage e i j 1)
    (selectedV611Stage e i j 2) (selectedV611Stage e i j 3)

abbrev selectedV611Routes (e : Edge) (i j : Bool) :=
  KuuNativeF45Tree.DepthRotationRoute (faceAt e j)
    (selectedV611Start e i j) (selectedV611Finish e i j)

inductive SelectedV611Route : Type
  | long
  | short

inductive SelectedV611Step : SelectedV611Route → SelectedV611Route → Type
  | forward : SelectedV611Step .long .short
  | reverse : SelectedV611Step .short .long

instance selectedV611Quiver : Quiver SelectedV611Route where
  Hom := SelectedV611Step

def selectedV611RouteObj (e : Edge) (i j : Bool) :
    SelectedV611Route → selectedV611Routes e i j
  | .long => selectedV611Long e i j
  | .short => selectedV611Short e i j

theorem selectedV611RouteObj_injective (e : Edge) (i j : Bool) :
    Function.Injective (selectedV611RouteObj e i j) := by
  intro a b h
  cases a <;> cases b
  · rfl
  · exact False.elim (selectedV611Routes_ne e i j h)
  · exact False.elim (selectedV611Routes_ne e i j h.symm)
  · rfl

def selectedV611StepRaw (e : Edge) (i j : Bool)
    {a b : SelectedV611Route} (w : SelectedV611Step a b) :
    KuuNativeF45Tree.DepthRotationRoute.PresentedCell (faceAt e j)
      (selectedV611RouteObj e i j a) (selectedV611RouteObj e i j b) :=
  match w with
  | .forward => selectedV611Pentagon e i j
  | .reverse => .symm (selectedV611Pentagon e i j)

def selectedV611PathRaw (e : Edge) (i j : Bool)
    {a b : SelectedV611Route} (w : Quiver.Path a b) :
    KuuNativeF45Tree.DepthRotationRoute.PresentedCell (faceAt e j)
      (selectedV611RouteObj e i j a) (selectedV611RouteObj e i j b) := by
  induction w with
  | nil => exact .ident _
  | cons p s ih => exact .trans ih (selectedV611StepRaw e i j s)

def selectedV611PathRaw93 (e : Edge) (i j : Bool)
    {a b : SelectedV611Route} (w : Quiver.Path a b) :
    NativeF55P92AssocComparison (faceAt e j)
      (selectedV611RouteObj e i j a) (selectedV611RouteObj e i j b) := by
  induction w with
  | nil => exact .refl _
  | cons p s ih => exact .trans ih (.original (selectedV611StepRaw e i j s))

def selectedV611P89Cat (e : Edge) (i j : Bool) : Cat :=
  letI := nativeF55P89VerticalCategory (selectedV611Start e i j) (selectedV611Finish e i j)
  Cat.of (selectedV611Routes e i j)

def selectedV611P93Cat (e : Edge) (i j : Bool) : Cat :=
  letI := nativeF55P93VerticalCategory (selectedV611Start e i j) (selectedV611Finish e i j)
  Cat.of (selectedV611Routes e i j)

def selectedV611P89Prefunctor (e : Edge) (i j : Bool) :
    SelectedV611Route ⥤q selectedV611P89Cat e i j where
  obj := selectedV611RouteObj e i j
  map w := nativeF55P89FourClass _ _ (selectedV611StepRaw e i j w)

def selectedV611P93Prefunctor (e : Edge) (i j : Bool) :
    SelectedV611Route ⥤q selectedV611P93Cat e i j where
  obj := selectedV611RouteObj e i j
  map w := nativeF55P93AssocFourClass _ _ (.original (selectedV611StepRaw e i j w))

def selectedV611P89 (e : Edge) (i j : Bool) :
    Paths SelectedV611Route ⥤ selectedV611P89Cat e i j :=
  Paths.lift (selectedV611P89Prefunctor e i j)

def selectedV611P93 (e : Edge) (i j : Bool) :
    Paths SelectedV611Route ⥤ selectedV611P93Cat e i j :=
  Paths.lift (selectedV611P93Prefunctor e i j)

theorem selectedV611P89Raw_map (e : Edge) (i j : Bool)
    {a b : SelectedV611Route} (w : Quiver.Path a b) :
    (selectedV611P89 e i j).map w =
      nativeF55P89FourClass _ _ (selectedV611PathRaw e i j w) := by
  induction w with
  | nil => rfl
  | cons p s ih =>
      change nativeF55P89VerticalComp _ _ ((selectedV611P89 e i j).map p)
        (nativeF55P89FourClass _ _ (selectedV611StepRaw e i j s)) = _
      rw [ih]
      rfl

theorem selectedV611P93Raw_map (e : Edge) (i j : Bool)
    {a b : SelectedV611Route} (w : Quiver.Path a b) :
    (selectedV611P93 e i j).map w =
      nativeF55P93AssocFourClass _ _ (selectedV611PathRaw93 e i j w) := by
  induction w with
  | nil => rfl
  | cons p s ih =>
      change nativeF55P93VerticalComp _ _ ((selectedV611P93 e i j).map p)
        (nativeF55P93AssocFourClass _ _ (.original (selectedV611StepRaw e i j s))) = _
      rw [ih]
      rfl

theorem selectedV611P89CompWitness (e : Edge) (i j : Bool)
    {a b c : Paths SelectedV611Route} (w : a ⟶ b) (z : b ⟶ c) :
    Nonempty (NativeF55P89InterchangeFourCell
      (selectedV611PathRaw e i j (w ≫ z))
      (.trans (selectedV611PathRaw e i j w) (selectedV611PathRaw e i j z))) := by
  apply (nativeF55P89FourClass_eq_iff _ _ _ _).mp
  simpa only [selectedV611P89Raw_map] using (selectedV611P89 e i j).map_comp w z

theorem selectedV611P93CompWitness (e : Edge) (i j : Bool)
    {a b c : Paths SelectedV611Route} (w : a ⟶ b) (z : b ⟶ c) :
    Nonempty (NativeF55P93AssocFourCell
      (selectedV611PathRaw93 e i j (w ≫ z))
      (.trans (selectedV611PathRaw93 e i j w) (selectedV611PathRaw93 e i j z))) := by
  apply (nativeF55P93AssocFourClass_eq_iff _ _ _ _).mp
  simpa only [selectedV611P93Raw_map] using (selectedV611P93 e i j).map_comp w z

/-- Both realizations act on the same arbitrary typed word.
Each composition comparison has its own genuine four-cell witness. -/
theorem selectedV611BothP89 (e : Edge) (i : Bool)
    {a b c : Paths SelectedV611Route} (w : a ⟶ b) (z : b ⟶ c) :
    ∀ j : Bool, Nonempty (NativeF55P89InterchangeFourCell
      (selectedV611PathRaw e i j (w ≫ z))
      (.trans (selectedV611PathRaw e i j w) (selectedV611PathRaw e i j z))) :=
  fun j => selectedV611P89CompWitness e i j w z

theorem selectedV611BothP93 (e : Edge) (i : Bool)
    {a b c : Paths SelectedV611Route} (w : a ⟶ b) (z : b ⟶ c) :
    ∀ j : Bool, Nonempty (NativeF55P93AssocFourCell
      (selectedV611PathRaw93 e i j (w ≫ z))
      (.trans (selectedV611PathRaw93 e i j w) (selectedV611PathRaw93 e i j z))) :=
  fun j => selectedV611P93CompWitness e i j w z

#print axioms selectedV611Flag
#print axioms selectedV611FlagVertices
#print axioms selectedV611CommonEdge
#print axioms selectedV611CommonEndpoint
#print axioms selectedV611CommonFirst
#print axioms selectedV611CommonSecond
#print axioms selectedV611First
#print axioms selectedV611Second
#print axioms selectedV611AxesDistinct
#print axioms selectedV611AxesComposite
#print axioms selectedV611Stage
#print axioms selectedV611Start
#print axioms selectedV611Finish
#print axioms selectedV611Support
#print axioms selectedV611PhysicalSupport
#print axioms selectedV611Long
#print axioms selectedV611Short
#print axioms selectedV611Routes_ne
#print axioms selectedV611Pentagon
#print axioms selectedV611Routes
#print axioms SelectedV611Route
#print axioms SelectedV611Step
#print axioms selectedV611Quiver
#print axioms selectedV611RouteObj
#print axioms selectedV611RouteObj_injective
#print axioms selectedV611StepRaw
#print axioms selectedV611PathRaw
#print axioms selectedV611PathRaw93
#print axioms selectedV611P89Cat
#print axioms selectedV611P93Cat
#print axioms selectedV611P89Prefunctor
#print axioms selectedV611P93Prefunctor
#print axioms selectedV611P89
#print axioms selectedV611P93
#print axioms selectedV611P89Raw_map
#print axioms selectedV611P93Raw_map
#print axioms selectedV611P89CompWitness
#print axioms selectedV611P93CompWitness
#print axioms selectedV611BothP89
#print axioms selectedV611BothP93

end
end KUOS.Architecture.QiC60SharedEdgeV611
