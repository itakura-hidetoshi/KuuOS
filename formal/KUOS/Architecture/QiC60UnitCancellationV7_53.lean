import KUOS.Architecture.QiC60SimultaneousFactorizationV7_52

/-! Weight-one localization of genuine cancellation failures.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV679
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 64000000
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

/-- Elimination principle inside the existing hom type. -/
def selectedV753Span {r s : Rte} (f g : Tri r s) {X Y : S f g} (w : X ⟶ Y) : Prop :=
  ∀ (P : ∀ {U V : S f g}, (U ⟶ V) → Prop),
    (∀ U : S f g, P (𝟙 U)) →
    (∀ {U V W : S f g} (a : U ⟶ V) (b : V ⟶ W), P a → P b → P (a ≫ b)) →
    (∀ {U V : S f g} (a : U ⟶ V), selectedV677Weight f g a = 1 → P a) → P w

theorem selectedV753Comp {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (a : X ⟶ Y) (b : Y ⟶ Z)
    (ha : selectedV753Span f g a) (hb : selectedV753Span f g b) :
    selectedV753Span f g (a ≫ b) := by
  intro P i c e
  exact c a b (ha P i c e) (hb P i c e)

theorem selectedV753Map {r s t u : Rte} (f g : Tri r s) (k l : Tri t u)
    (F : S f g ⥤ S k l)
    (wt : ∀ {X Y : S f g} (a : X ⟶ Y),
      selectedV677Weight k l (F.map a) = selectedV677Weight f g a)
    {X Y : S f g} (a : X ⟶ Y) (ha : selectedV753Span f g a) :
    selectedV753Span k l (F.map a) := by
  intro P i c e
  refine ha (fun {_ _} b => P (F.map b)) ?_ ?_ ?_
  · intro U
    rw [F.map_id]
    exact i _
  · intro U V W b d hb hd
    rw [F.map_comp]
    exact c _ _ hb hd
  · intro U V b h
    exact e _ ((wt b).trans h)

/-- Split the bifunctor step before transporting the two induction hypotheses. -/
theorem selectedV753Native {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    selectedV753Span f g (step w) := by
  induction w
  case refl a =>
    rw [selectedV675Refl]
    intro P i _ _
    exact i _
  case trans u v hu hv =>
    rw [selectedV675Comp]
    exact selectedV753Comp _ _ _ _ hu hv
  case vcomp f₁ f₂ f₃ a a' b b' u v hu hv =>
    rw [selectedV675SplitLR]
    apply selectedV753Comp
    · rw [← selectedV675LeftStep]
      exact selectedV753Map _ _ _ _ (selectedV675Left _ _ b)
        (selectedV677LeftWeight _ _ b) _ hu
    · rw [← selectedV675RightStep]
      exact selectedV753Map _ _ _ _ (selectedV675Right a' _)
        (selectedV677RightWeight a' _) _ hv
  case pre k kf kg a b u hu =>
    rw [← selectedV675PreStep]
    exact selectedV753Map _ _ _ _ (selectedV675Pre k _ _)
      (selectedV677PreWeight k _ _) _ hu
  case post u k hu =>
    rw [← selectedV675PostStep]
    exact selectedV753Map _ _ _ _ (selectedV675Post _ _ k)
      (selectedV677PostWeight _ _ k) _ hu
  all_goals
    intro P _ _ e
    apply e
    rw [selectedV677WeightStep]
    rfl

theorem selectedV753Induction {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (a : X ⟶ Y) : selectedV753Span f g a := by
  obtain ⟨w,hw⟩ := selectedV748Realize f g a
  rw [← hw]
  exact selectedV753Native w

/-- The original tails are retained, with a common suffix d before them. -/
def selectedV753Cut {r s : Rte} (f g : Tri r s) {X Y T : S f g}
    (a : X ⟶ Y) (u v : Y ⟶ T) : Prop :=
  ∃ (M N : S f g) (b : X ⟶ M) (c : M ⟶ N) (d : N ⟶ Y),
    a = b ≫ c ≫ d ∧ selectedV677Weight f g c = 1 ∧
    d ≫ u ≠ d ≫ v ∧ c ≫ d ≫ u = c ≫ d ≫ v

theorem selectedV753Locate {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (a : X ⟶ Y) :
    ∀ {T : S f g} (u v : Y ⟶ T), u ≠ v → a ≫ u = a ≫ v → selectedV753Cut f g a u v := by
  refine selectedV753Induction f g a (fun {_ V} h =>
    ∀ {T : S f g} (u v : V ⟶ T), u ≠ v → h ≫ u = h ≫ v → selectedV753Cut f g h u v) ?_ ?_ ?_
  · intro U T u v ne eq
    exact (ne ((cancel_epi (𝟙 U)).mp eq)).elim
  · intro U V W h k ih ik T u v ne eq
    by_cases hk : k ≫ u = k ≫ v
    · obtain ⟨M,N,b,c,d,p,w,n,e⟩ := ik u v ne hk
      refine ⟨M,N,h ≫ b,c,d,?_,w,n,e⟩
      rw [p,Category.assoc]
    · rw [Category.assoc,Category.assoc] at eq
      obtain ⟨M,N,b,c,d,p,w,n,e⟩ := ih (k ≫ u) (k ≫ v) hk eq
      refine ⟨M,N,b,c,d ≫ k,?_,w,?_,?_⟩
      · rw [p,Category.assoc,Category.assoc]
      · simpa only [Category.assoc] using n
      · simpa only [Category.assoc] using e
  · intro U V h w T u v ne eq
    refine ⟨U,V,𝟙 U,h,𝟙 V,?_,w,?_,?_⟩
    · rw [Category.id_comp,Category.comp_id]
    · simpa only [Category.id_comp] using ne
    · simpa only [Category.id_comp] using eq

theorem selectedV753Exact {r s : Rte} (f g : Tri r s)
    {X Y T : S f g} (a : X ⟶ Y) (u v : Y ⟶ T) :
    selectedV753Cut f g a u v ↔ u ≠ v ∧ a ≫ u = a ≫ v := by
  constructor
  · rintro ⟨M,N,b,c,d,p,_,n,e⟩
    refine ⟨fun h => n (congrArg (fun t => d ≫ t) h),?_⟩
    simp only [p,Category.assoc,e]
  · exact fun h => selectedV753Locate f g a u v h.1 h.2

theorem selectedV753UnitKernel {r s : Rte} (f g : Tri r s)
    {X Y T : S f g} (a : X ⟶ Y) (u v : Y ⟶ T) (cut : selectedV753Cut f g a u v) :
    ∃ (M N : S f g) (b : X ⟶ M) (w : Five M.as.val N.as.val) (d : N ⟶ Y),
      a = b ≫ step w ≫ d ∧ selectedV676Weight w = 1 ∧ selectedV750Kernel w ∧
      d ≫ u ≠ d ≫ v ∧ step w ≫ d ≫ u = step w ≫ d ≫ v := by
  obtain ⟨M,N,b,c,d,p,wt,n,e⟩ := cut
  obtain ⟨w,hw⟩ := selectedV748Realize f g c
  subst c
  refine ⟨M,N,b,w,d,p,(selectedV677WeightStep w).symm.trans wt,?_,n,e⟩
  by_contra bad
  have he := (selectedV750Epi w).mpr bad
  exact n ((cancel_epi (step w)).mp e)

/-- Existence is tested in the same fixed boundary f,g. -/
theorem selectedV753Reduction {r s : Rte} (f g : Tri r s) :
    (∃ (alpha beta : Four f g) (w : Five alpha beta), selectedV750Kernel w) ↔
    ∃ (alpha beta : Four f g) (w : Five alpha beta),
      selectedV676Weight w = 1 ∧ selectedV750Kernel w := by
  constructor
  · rintro ⟨alpha,beta,w,gamma,u,v,_,_,eq,ne⟩
    have k := (selectedV675Exact (.trans w u) (.trans w v)).mpr eq
    rw [selectedV675Comp,selectedV675Comp] at k
    have n : step u ≠ step v := fun h => ne ((selectedV675Exact u v).mp h)
    obtain ⟨M,N,_,t,_,_,ht,kt,_⟩ := selectedV753UnitKernel f g _ _ _
      (selectedV753Locate f g (step w) (step u) (step v) n k)
    exact ⟨M.as.val,N.as.val,t,ht,kt⟩
  · rintro ⟨alpha,beta,w,_,k⟩
    exact ⟨alpha,beta,w,k⟩

theorem selectedV753AllEpi {r s : Rte} (f g : Tri r s) :
    (∀ (X Y : S f g) (a : X ⟶ Y), Epi a) ↔
    ∀ (alpha beta : Four f g) (w : Five alpha beta),
      selectedV676Weight w = 1 → ¬ selectedV750Kernel w := by
  constructor
  · intro all alpha beta w _
    exact (selectedV750Epi w).mp (all _ _ _)
  · intro test X Y a
    apply (selectedV750Classify f g a).mpr
    intro w _ kw
    obtain ⟨alpha,beta,t,h,k⟩ := (selectedV753Reduction f g).mp ⟨_,_,w,kw⟩
    exact test alpha beta t h k

theorem selectedV753First {r s : Rte} (f g : Tri r s) {X Y : S f g} (a : X ⟶ Y) :
    IsIso a ∨ ∃ (M : S f g) (b : X ⟶ M) (c : M ⟶ Y),
      b ≫ c = a ∧ selectedV677Weight f g b = 1 := by
  refine selectedV753Induction f g a (fun {U V} h =>
    IsIso h ∨ ∃ (M : S f g) (b : U ⟶ M) (c : M ⟶ V),
      b ≫ c = h ∧ selectedV677Weight f g b = 1) ?_ ?_ ?_
  · intro U
    exact Or.inl inferInstance
  · intro U V W h k ih ik
    rcases ih with hi | ⟨M,b,c,p,w⟩
    · rcases ik with ki | ⟨M,b,c,p,w⟩
      · exact Or.inl inferInstance
      · refine Or.inr ⟨M,h ≫ b,c,by rw [Category.assoc,p],?_⟩
        rw [selectedV677WeightComp,(selectedV679IsIso_iff_weight_zero f g h).mp hi,w]
    · exact Or.inr ⟨M,b,c ≫ k,by rw [← Category.assoc,p],w⟩
  · intro U V h w
    exact Or.inr ⟨V,h,𝟙 V,Category.comp_id h,w⟩

/-- Universe-polymorphic version of the v7.45 atom criterion. -/
theorem selectedV753Atomic {r s : Rte} (f g : Tri r s) {X Y : S f g} (a : X ⟶ Y) :
    (¬ IsIso a ∧ ∀ (M : S f g) (b : X ⟶ M) (c : M ⟶ Y),
      b ≫ c = a → IsIso b ∨ IsIso c) ↔ selectedV677Weight f g a = 1 := by
  constructor
  · rintro ⟨ne,h⟩
    obtain ⟨M,b,c,p,w⟩ := (selectedV753First f g a).resolve_left ne
    have nb : ¬ IsIso b := fun e => Nat.one_ne_zero
      (w.symm.trans ((selectedV679IsIso_iff_weight_zero f g b).mp e))
    have z := (selectedV679IsIso_iff_weight_zero f g c).mp ((h M b c p).resolve_left nb)
    rw [← p,selectedV677WeightComp,w,z]
  · intro w
    refine ⟨fun e => Nat.one_ne_zero
      (w.symm.trans ((selectedV679IsIso_iff_weight_zero f g a).mp e)),?_⟩
    intro M b c p
    rw [selectedV679IsIso_iff_weight_zero,selectedV679IsIso_iff_weight_zero]
    rw [← p,selectedV677WeightComp] at w
    omega

#print axioms selectedV753Span
#print axioms selectedV753Comp
#print axioms selectedV753Map
#print axioms selectedV753Native
#print axioms selectedV753Induction
#print axioms selectedV753Cut
#print axioms selectedV753Locate
#print axioms selectedV753Exact
#print axioms selectedV753UnitKernel
#print axioms selectedV753Reduction
#print axioms selectedV753AllEpi
#print axioms selectedV753First
#print axioms selectedV753Atomic
end
end KUOS.Architecture.QiC60SharedEdgeV753
