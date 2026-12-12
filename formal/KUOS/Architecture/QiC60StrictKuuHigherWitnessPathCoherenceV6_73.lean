import KUOS.Architecture.QiC60StrictKuuExplicitHorizontalWitnessV6_72

/-! Qi v6.73 R1 bounded authored candidate, not certified.
At the actual physical generator and flag, align the two interchange
naturality paths by the existing middle-four component witnesses.
Keep both parallel five-cell terms, and test syntactic non-collapse.
No new higher relation, geometric filler, or equality of witness terms. -/
namespace KUOS.Architecture.QiC60SharedEdgeV673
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
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uD vD uE vE

section Native
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)

/-- Observe syntax, not a quotient or an equality of geometric cells. -/
def selectedV673IsTrans {r s : Rte} {f g : Tri r s}
    {alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g}
    (w : NativeV621Five alpha beta) : Bool :=
  match w with
  | .trans .. => true
  | _ => false

def selectedV673StartsWithTrans {r s : Rte} {f g : Tri r s}
    {alpha beta : NativeV621Four (p := p) (first := first) (last := last) f g}
    (w : NativeV621Five alpha beta) : Bool :=
  match w with
  | .trans l _ => selectedV673IsTrans l
  | _ => false
end Native

variable {a b c : Fin 9}

/-- Both paths have precisely these raw four-cell endpoints. -/
abbrev SelectedV673Parallel
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :=
  NativeV621Five
    (.trans ((selectedV672Steps A C).step g q)
      ((selectedV672Horizontal (selectedV671Comp W W') (selectedV671Comp V V')).raw g.2.1 q))
    (.trans ((selectedV671Comp (selectedV672Horizontal W V) (selectedV672Horizontal W' V')).raw g.1 q)
      ((selectedV672Steps E J).step g q))

/-- First the horizontal-of-vertical naturality, then source interchange. -/
def selectedV673PathLeft
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :
    SelectedV673Parallel W W' V V' g q :=
  .trans
    ((selectedV672Horizontal (selectedV671Comp W W') (selectedV671Comp V V')).squares g q)
    (.vcomp (selectedV672Interchange W W' V V' g.1 q)
      (.refl ((selectedV672Steps E J).step g q)))

/-- First target interchange, then vertical-of-horizontal naturality. -/
def selectedV673PathRight
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :
    SelectedV673Parallel W W' V V' g q :=
  .trans
    (.vcomp (.refl ((selectedV672Steps A C).step g q))
      (selectedV672Interchange W W' V V' g.2.1 q))
    ((selectedV671Comp (selectedV672Horizontal W V) (selectedV672Horizontal W' V')).squares g q)

/-- The aligned witnesses retain different constructors, even when
the original component data happen to coincide. Not a geometric obstruction. -/
theorem selectedV673PathDistinct
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :
    selectedV673PathLeft W W' V V' g q ≠ selectedV673PathRight W W' V V' g q := by
  intro h
  have k := congrArg (fun w => selectedV673StartsWithTrans w) h
  change true = false at k
  cases k

theorem selectedV673Parallel_not_subsingleton
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :
    ¬ Subsingleton (SelectedV673Parallel W W' V V' g q) := by
  intro h
  exact selectedV673PathDistinct W W' V V' g q
    (h.elim (selectedV673PathLeft W W' V V' g q) (selectedV673PathRight W W' V V' g q))

#print axioms selectedV673IsTrans
#print axioms selectedV673StartsWithTrans
#print axioms SelectedV673Parallel
#print axioms selectedV673PathLeft
#print axioms selectedV673PathRight
#print axioms selectedV673PathDistinct
#print axioms selectedV673Parallel_not_subsingleton
end
end KUOS.Architecture.QiC60SharedEdgeV673
