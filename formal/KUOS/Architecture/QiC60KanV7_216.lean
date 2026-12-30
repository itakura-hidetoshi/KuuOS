import KUOS.Architecture.QiC60KanV7_215

/-! Stationary transport and cancellation by homotopy domination.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "p₉" => (SSet.toTop.map project207)
local notation "P₉" => (TopCat.toSSet.map p₉)
variable {A B : SSet.{0}}


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "Y₉" => SSet.toTop.obj bar207
local notation "Z₁₆" => SSet.toTop.obj

/-- Transport from each intermediate time to the same final fibre. -/
abbrev Track216 {E : Type} [TopologicalSpace E] (b : C(I × E,Y₉)) :=
  {z : (I × E) × X₀ // proj209 z.2 = b z.1}

theorem selectedV7216Transport {E : Type} [TopologicalSpace E] (b : C(I × E,Y₉)) :
    ∃ T : C(Track216 b,X₀), (∀ z, proj209 (T z) = b (1,z.val.1.2)) ∧
      ∀ z, z.val.1.1 = 1 → T z = z.val.2 := by
  let a : C(Track216 b,X₀) := ⟨fun z => z.val.2,by fun_prop⟩
  let F : C(I × Track216 b,Y₉) :=
    ⟨fun z => b (max z.1 z.2.val.1.1,z.2.val.1.2),by fun_prop⟩
  have h (z : Track216 b) : F (0,z) = proj209 (a z) := by
    change b (max (0 : I) z.val.1.1,z.val.1.2) = proj209 z.val.2
    rw [max_eq_right (show (0 : I) ≤ z.val.1.1 from z.val.1.1.property.1)]
    exact z.property.symm
  obtain ⟨L,_,k,s⟩ := selectedV7212Hurewicz a F h
  refine ⟨⟨fun z => L (1,z),by fun_prop⟩,fun z => ?_,fun z e => ?_⟩
  · change proj209 (L (1,z)) = _
    rw [k]
    change b (max (1 : I) z.val.1.1,z.val.1.2) = _
    rw [max_eq_left (show z.val.1.1 ≤ (1 : I) from z.val.1.1.property.2)]
  refine s z (fun t => ?_) 1
  change b (max t z.val.1.1,z.val.1.2) = b (max (0 : I) z.val.1.1,z.val.1.2)
  rw [e,max_eq_right (show t ≤ (1 : I) from t.property.2),
    max_eq_right (show (0 : I) ≤ 1 from unitInterval.le_one')]

/-- Only a right inverse up to ordinary homotopy is needed on realizations. -/
def dominates216 (i : A ⟶ B) : Prop :=
  ∃ (r : C(Z₁₆ B,Z₁₆ A)) (H : C(I × Z₁₆ B,Z₁₆ B)),
    (∀ x, H (0,x) = SSet.toTop.map i (r x)) ∧ ∀ x, H (1,x) = x

theorem selectedV7216Cancel (i : A ⟶ B) (dom : dominates216 i)
    {f : B ⟶ bar207} {g : A ⟶ bar207} (e : i ≫ f = g) (s t : TopLift214 f)
    (h : hom214 (pullTop214 i e s) (pullTop214 i e t)) : hom214 s t := by
  obtain ⟨r,H,l,u⟩ := dom
  obtain ⟨K⟩ := h
  let b : C(I × Z₁₆ B,Y₉) := (SSet.toTop.map f).hom.comp H
  obtain ⟨T,p,q⟩ := selectedV7216Transport b
  have last (x : Z₁₆ B) : b (1,x) = SSet.toTop.map f x := by
    change SSet.toTop.map f (H (1,x)) = _
    rw [u]
  let track (v : TopLift214 f) : C(I × Z₁₆ B,Track216 b) :=
    ⟨fun z => ⟨(z,v.val (H z)),ConcreteCategory.congr_hom v.property (H z)⟩,by
      exact (continuous_id.prodMk (v.val.hom.continuous.comp H.continuous)).subtype_mk _⟩
  let start (v : TopLift214 f) : C(Z₁₆ B,X₀) :=
    ⟨fun x => T (track v (0,x)),by fun_prop⟩
  have side (v : TopLift214 f) : ContinuousMap.HomotopicWith (start v) v.val.hom (fixed214 f) := by
    refine ⟨{ toFun := fun z => T (track v z)
              continuous_toFun := T.continuous.comp (track v).continuous
              map_zero_left := fun _ => rfl
              map_one_left := fun x => (q (track v (1,x)) rfl).trans
                (congrArg (fun y => v.val y) (u x))
              prop' := fun y x => (p (track v (y,x))).trans (last x) }⟩
  have base (z : I × Z₁₆ B) : proj209 (K (z.1,r z.2)) = b (0,z.2) := by
    refine (K.prop' z.1 (r z.2)).trans ?_
    change SSet.toTop.map g (r z.2) = SSet.toTop.map f (H (0,z.2))
    rw [l,← e,SSet.toTop.map_comp]
    rfl
  let bridge : C(I × Z₁₆ B,Track216 b) :=
    ⟨fun z => ⟨((0,z.2),K (z.1,r z.2)),base z⟩,by
      exact ((continuous_const.prodMk continuous_snd).prodMk (K.continuous.comp
        (continuous_fst.prodMk (r.continuous.comp continuous_snd)))).subtype_mk _⟩
  have mid : ContinuousMap.HomotopicWith (start s) (start t) (fixed214 f) := by
    refine ⟨{ toFun := fun z => T (bridge z)
              continuous_toFun := T.continuous.comp bridge.continuous
              map_zero_left := ?_
              map_one_left := ?_
              prop' := fun y x => (p (bridge (y,x))).trans (last x) }⟩
    · intro x
      change T (bridge (0,x)) = T (track s (0,x))
      apply congrArg T
      apply Subtype.ext
      refine Prod.ext rfl ?_
      change K (0,r x) = s.val (H (0,x))
      rw [l]
      exact K.map_zero_left (r x)
    intro x
    change T (bridge (1,x)) = T (track t (0,x))
    apply congrArg T
    apply Subtype.ext
    refine Prod.ext rfl ?_
    change K (1,r x) = t.val (H (0,x))
    rw [l]
    exact K.map_one_left (r x)
  exact (side s).symm.trans (mid.trans (side t))

def inclusion216 : N₆ ⟶ U211 :=
  pullback.lift project207 (unit211 N₆) (show project207 ≫ unit211 bar207 =
    unit211 N₆ ≫ P₉ from sSetTopAdj.unit.naturality project207)

theorem selectedV7216Universal : inclusion216 ≫ u211 = unit211 N₆ :=
  pullback.lift_snd ..

theorem selectedV7216Retract : unit211 N₆ ≫ restrict212 = inclusion216 := by
  rw [← selectedV7216Universal,Category.assoc,selectedV7212Retract,Category.comp_id]

theorem selectedV7216Domination (d : dominates216 (unit211 N₆)) :
    dominates216 inclusion216 := by
  obtain ⟨r,H,l,u⟩ := d
  refine ⟨r.comp (SSet.toTop.map u211).hom,
    ⟨fun z => SSet.toTop.map restrict212 (H (z.1,SSet.toTop.map u211 z.2)),by
      exact (SSet.toTop.map restrict212).hom.continuous.comp (H.continuous.comp
        (continuous_fst.prodMk ((SSet.toTop.map u211).hom.continuous.comp continuous_snd)))⟩,?_,?_⟩
  · intro x
    change SSet.toTop.map restrict212 (H (0,SSet.toTop.map u211 x)) =
      SSet.toTop.map inclusion216 (r (SSet.toTop.map u211 x))
    rw [l,← selectedV7216Retract,SSet.toTop.map_comp]
    rfl
  intro x
  change SSet.toTop.map restrict212 (H (1,SSet.toTop.map u211 x)) = x
  rw [u]
  have h : SSet.toTop.map u211 ≫ SSet.toTop.map restrict212 = 𝟙 _ := by
    rw [← SSet.toTop.map_comp,selectedV7212Retract,SSet.toTop.map_id]
  exact ConcreteCategory.congr_hom h x


theorem selectedV7216Section :
    SSet.toTop.map inclusion216 ≫ univ214.val = 𝟙 _ := by
  have w : adj211 univ214.val = u211 := (sSetTopAdj.homEquiv U211 X₀).apply_symm_apply _
  apply (sSetTopAdj.homEquiv N₆ X₀).injective
  change adj211 (SSet.toTop.map inclusion216 ≫ univ214.val) = adj211 (𝟙 X₀)
  rw [selectedV7215Adj,w,selectedV7216Universal,adj211,TopCat.toSSet.map_id,Category.comp_id]

theorem selectedV7216Geometric (d : dominates216 (unit211 N₆)) : right214 decoder215 := by
  have e : inclusion216 ≫ f211 = project207 := pullback.lift_fst ..
  have w : pullTop214 inclusion216 e univ214 = realize214 id214 := by
    apply Subtype.ext
    change SSet.toTop.map inclusion216 ≫ univ214.val = SSet.toTop.map (𝟙 N₆)
    rw [selectedV7216Section,SSet.toTop.map_id]
  apply (selectedV7214Actual _ _).mpr
  apply selectedV7216Cancel inclusion216 (selectedV7216Domination d) e
  change hom214 (pullTop214 inclusion216 e (realize214 (restore214 decoder215 univ214)))
    (pullTop214 inclusion216 e univ214)
  rw [selectedV7214PullReal,← selectedV7214PullRestore,w]
  exact (selectedV7214Actual _ _).mp (selectedV7215Fix (Quot.mk rel210 id214))

theorem selectedV7216Cylinder (d : dominates216 (unit211 N₆)) :
    cylinder215 parity212 (rect212 ≫ decoder215.val ≫ unit211 N₆) rect212 :=
  selectedV7215Singular.mp (selectedV7216Geometric d)

theorem selectedV7216Kernel (h : dominates216 (unit211 N₆)) : Subsingleton zeroFibre215 :=
  selectedV7215Kernel.mp (selectedV7216Geometric h)

theorem selectedV7216Comparison (h : dominates216 (unit211 N₆)) (f : A ⟶ bar207) :
    Function.Bijective (compare214 f) :=
  selectedV7215Right.mp (selectedV7216Geometric h) A f

theorem selectedV7216Classification (h : dominates216 (unit211 N₆)) {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7214Classification decoder215 selectedV7215Left (selectedV7216Geometric h) s

#print axioms selectedV7216Transport
#print axioms selectedV7216Cancel
#print axioms selectedV7216Universal
#print axioms selectedV7216Retract
#print axioms selectedV7216Domination
#print axioms selectedV7216Section
#print axioms selectedV7216Geometric
#print axioms selectedV7216Cylinder
#print axioms selectedV7216Kernel
#print axioms selectedV7216Comparison
#print axioms selectedV7216Classification
end
end KUOS.Architecture.QiC60KanV7216
