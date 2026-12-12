import KUOS.Architecture.QiC60StrictKuuHigherBifunctorObstructionV6_76

/-! Qi v6.77 R2 bounded repair candidate. The v6.75 quotient and v6.76 bifunctor
are retained. Transport only distinctions certified by the descended
weight observer; equality of observations is not an equality of arrows.
No additional relations or global faithfulness are assumed. -/
namespace KUOS.Architecture.QiC60SharedEdgeV677
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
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

/-- Observe an arbitrary quotient arrow, without choosing a representative. -/
def selectedV677Weight {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (w : X ⟶ Y) : Nat :=
  Multiplicative.toAdd (MulOpposite.unop ((selectedV676Observer f g).map w))

theorem selectedV677WeightId {r s : Rte} (f g : Tri r s) (X : S f g) :
    selectedV677Weight f g (𝟙 X) = 0 := by
  unfold selectedV677Weight
  rw [(selectedV676Observer f g).map_id]; rfl

theorem selectedV677WeightComp {r s : Rte} (f g : Tri r s)
    {X Y Z : S f g} (u : X ⟶ Y) (v : Y ⟶ Z) :
    selectedV677Weight f g (u ≫ v) =
      selectedV677Weight f g u + selectedV677Weight f g v := by
  unfold selectedV677Weight
  rw [(selectedV676Observer f g).map_comp]; rfl

theorem selectedV677WeightStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    selectedV677Weight f g (step w) = selectedV676Weight w := by
  unfold selectedV677Weight
  rw [selectedV676ObserverStep]; rfl

/-- Generator compatibility is sufficient for this particular descended
observation, not for arbitrary identifications of quotient arrows. -/
theorem selectedV677Transport {r s t u : Rte} (f g : Tri r s) (k l : Tri t u)
    (F : S f g ⥤ S k l)
    (hs : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      selectedV677Weight k l (F.map (step w)) = selectedV677Weight f g (step w)) :
    ∀ {X Y : S f g} (w : X ⟶ Y),
      selectedV677Weight k l (F.map w) = selectedV677Weight f g w := by
  refine selectedV676Induction f g
    (fun {_ _} w => selectedV677Weight k l (F.map w) = selectedV677Weight f g w) ?_ ?_ ?_
  · intro X
    rw [F.map_id, selectedV677WeightId, selectedV677WeightId]
  · intro X Y Z w v hw hv
    rw [F.map_comp, selectedV677WeightComp, selectedV677WeightComp, hw, hv]
  · intro alpha beta w
    exact hs w

theorem selectedV677PreWeight {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y : S f g} (w : X ⟶ Y) :
    selectedV677Weight (.trans k f) (.trans k g) ((selectedV675Pre k f g).map w) =
      selectedV677Weight f g w := by
  apply selectedV677Transport f g (.trans k f) (.trans k g) (selectedV675Pre k f g)
  intro alpha beta v
  rw [selectedV675PreStep k f g v]
  have hl := selectedV677WeightStep (f := .trans k f) (g := .trans k g) (.pre k v)
  have hr := selectedV677WeightStep (f := f) (g := g) v
  have heq : selectedV676Weight (.pre k v) = selectedV676Weight v := rfl
  exact hl.trans (heq.trans hr.symm)

theorem selectedV677PostWeight {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y : S f g} (w : X ⟶ Y) :
    selectedV677Weight (.trans f k) (.trans g k) ((selectedV675Post f g k).map w) =
      selectedV677Weight f g w := by
  apply selectedV677Transport f g (.trans f k) (.trans g k) (selectedV675Post f g k)
  intro alpha beta v
  rw [selectedV675PostStep f g k v]
  have hl := selectedV677WeightStep (f := .trans f k) (g := .trans g k) (.post v k)
  have hr := selectedV677WeightStep (f := f) (g := g) v
  have heq : selectedV676Weight (.post v k) = selectedV676Weight v := rfl
  exact hl.trans (heq.trans hr.symm)

theorem selectedV677LeftWeight {r s : Rte} (f g : Tri r s) {h : Tri r s}
    (beta0 : Four g h) {X Y : S f g} (w : X ⟶ Y) :
    selectedV677Weight f h ((selectedV675Left f g beta0).map w) =
      selectedV677Weight f g w := by
  apply selectedV677Transport f g f h (selectedV675Left f g beta0)
  intro alpha beta v
  rw [selectedV675LeftStep f g beta0 v]
  have hl := selectedV677WeightStep (f := f) (g := h) (.vcomp v (.refl beta0))
  have hr := selectedV677WeightStep (f := f) (g := g) v
  have heq : selectedV676Weight (.vcomp v (.refl beta0)) = selectedV676Weight v := by
    simp only [selectedV676Weight, Nat.add_zero]
  exact hl.trans (heq.trans hr.symm)

theorem selectedV677RightWeight {r s : Rte} {f g : Tri r s}
    (alpha0 : Four f g) (h : Tri r s) {X Y : S g h} (w : X ⟶ Y) :
    selectedV677Weight f h ((selectedV675Right alpha0 h).map w) =
      selectedV677Weight g h w := by
  apply selectedV677Transport g h f h (selectedV675Right alpha0 h)
  intro alpha beta v
  rw [selectedV675RightStep (f := f) (g := g) alpha0 h v]
  have hl := selectedV677WeightStep (f := f) (g := h) (.vcomp (.refl alpha0) v)
  have hr := selectedV677WeightStep (f := g) (g := h) v
  have heq : selectedV676Weight (.vcomp (.refl alpha0) v) = selectedV676Weight v := by
    simp only [selectedV676Weight, Nat.zero_add]
  exact hl.trans (heq.trans hr.symm)

/-- Additivity for the actual v6.76 functor on all product arrows. -/
theorem selectedV677BifunctorWeight {r s : Rte} (f g h : Tri r s)
    {A A' : S f g} {B B' : S g h} (u : A ⟶ A') (v : B ⟶ B') :
    selectedV677Weight f h ((selectedV676Bifunctor f g h).map
      (⟨u,v⟩ : (A,B) ⟶ (A',B'))) =
      selectedV677Weight f g u + selectedV677Weight g h v := by
  change selectedV677Weight f h
    ((selectedV675Left f g B.as.val).map u ≫ (selectedV675Right A'.as.val h).map v) = _
  exact (selectedV677WeightComp f h
    ((selectedV675Left f g B.as.val).map u)
    ((selectedV675Right A'.as.val h).map v)).trans
      (congrArg₂ Nat.add
        (selectedV677LeftWeight f g (h := h) B.as.val u)
        (selectedV677RightWeight (f := f) (g := g) A'.as.val h v))

/-- Only observer-separated pairs are certified to remain separated. -/
theorem selectedV677ContextSeparated {r s t u : Rte} (f g : Tri r s) (k l : Tri t u)
    (F : S f g ⥤ S k l)
    (hF : ∀ {X Y : S f g} (w : X ⟶ Y),
      selectedV677Weight k l (F.map w) = selectedV677Weight f g w)
    {X Y : S f g} (v w : X ⟶ Y)
    (hne : selectedV677Weight f g v ≠ selectedV677Weight f g w) :
    F.map v ≠ F.map w := by
  intro e
  apply hne
  exact (hF v).symm.trans ((congrArg (selectedV677Weight k l) e).trans (hF w))

theorem selectedV677BifunctorSeparated {r s : Rte} (f g h : Tri r s)
    {A A' : S f g} {B B' : S g h}
    (u u' : A ⟶ A') (v v' : B ⟶ B')
    (hne : selectedV677Weight f g u + selectedV677Weight g h v ≠
      selectedV677Weight f g u' + selectedV677Weight g h v') :
    (selectedV676Bifunctor f g h).map (⟨u,v⟩ : (A,B) ⟶ (A',B')) ≠
      (selectedV676Bifunctor f g h).map (⟨u',v'⟩ : (A,B) ⟶ (A',B')) := by
  intro e
  apply hne
  have q := congrArg (selectedV677Weight f h) e
  rw [selectedV677BifunctorWeight, selectedV677BifunctorWeight] at q
  exact q

#print axioms selectedV677Weight
#print axioms selectedV677WeightId
#print axioms selectedV677WeightComp
#print axioms selectedV677WeightStep
#print axioms selectedV677Transport
#print axioms selectedV677PreWeight
#print axioms selectedV677PostWeight
#print axioms selectedV677LeftWeight
#print axioms selectedV677RightWeight
#print axioms selectedV677BifunctorWeight
#print axioms selectedV677ContextSeparated
#print axioms selectedV677BifunctorSeparated
end
end KUOS.Architecture.QiC60SharedEdgeV677
