import KUOS.Architecture.QiC60KanV7_215

/-! Two comparison arguments: relative extension and stationary transport.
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

def ends216 (K : SSet.{0}) : K ⨿ K ⟶ K ⊗ T₁ := coprod.desc SSet.ι₀ SSet.ι₁

theorem selectedV7216Ends (i : A ⟶ B) :
    ends216 A ≫ (i ▷ T₁) = coprod.map i i ≫ ends216 B := by
  apply coprod.hom_ext
  · simp only [ends216, coprod.inl_desc_assoc, coprod.inl_map_assoc, coprod.inl_desc]
    apply NatTrans.ext
    funext j
    apply ConcreteCategory.hom_ext
    intro x
    rfl
  · simp only [ends216, coprod.inr_desc_assoc, coprod.inr_map_assoc, coprod.inr_desc]
    apply NatTrans.ext
    funext j
    apply ConcreteCategory.hom_ext
    intro x
    rfl

abbrev rim216 (i : A ⟶ B) := pushout (ends216 A) (coprod.map i i)

def attach216 (i : A ⟶ B) : rim216 i ⟶ B ⊗ T₁ :=
  pushout.desc (i ▷ T₁) (ends216 B) (selectedV7216Ends i)

theorem selectedV7216Glue (i : A ⟶ B) {X : SSet.{0}}
    (a b : B ⟶ X) (H : A ⊗ T₁ ⟶ X)
    (l : SSet.ι₀ ≫ H = i ≫ a) (r : SSet.ι₁ ≫ H = i ≫ b) :
    ends216 A ≫ H = coprod.map i i ≫ coprod.desc a b := by
  apply coprod.hom_ext
  · simp only [ends216, coprod.inl_desc_assoc, coprod.inl_map_assoc, coprod.inl_desc,l]
  · simp only [ends216, coprod.inr_desc_assoc, coprod.inr_map_assoc, coprod.inr_desc,r]

theorem selectedV7216Extend (i : A ⟶ B) {X Y : SSet.{0}} (p : X ⟶ Y)
    (lift : HasLiftingProperty (attach216 i) p)
    (a b : B ⟶ X) (F : B ⊗ T₁ ⟶ Y)
    (ha : a ≫ p = SSet.ι₀ ≫ F) (hb : b ≫ p = SSet.ι₁ ≫ F)
    (H : A ⊗ T₁ ⟶ X) (l : SSet.ι₀ ≫ H = i ≫ a) (r : SSet.ι₁ ≫ H = i ≫ b)
    (k : H ≫ p = (i ▷ T₁) ≫ F) :
    ∃ G : B ⊗ T₁ ⟶ X, SSet.ι₀ ≫ G = a ∧ SSet.ι₁ ≫ G = b ∧ G ≫ p = F ∧
      (i ▷ T₁) ≫ G = H := by
  let d := pushout.desc H (coprod.desc a b) (selectedV7216Glue i a b H l r)
  have sq : CommSq d (attach216 i) p F := by
    constructor
    apply pushout.hom_ext
    · simp only [d,attach216,pushout.inl_desc_assoc,k]
    simp only [d,attach216,pushout.inr_desc_assoc]
    apply coprod.hom_ext
    · simp only [ends216,coprod.inl_desc_assoc,ha]
    · simp only [ends216,coprod.inr_desc_assoc,hb]
  have e := congrArg (fun t => pushout.inr (ends216 A) (coprod.map i i) ≫ t) sq.fac_left
  change pushout.inr _ _ ≫ attach216 i ≫ sq.lift = pushout.inr _ _ ≫ d at e
  simp only [attach216,d,pushout.inr_desc_assoc,pushout.inr_desc] at e
  refine ⟨sq.lift,?_,?_,sq.fac_right,?_⟩
  · have w := congrArg (fun t => (coprod.inl : B ⟶ B ⨿ B) ≫ t) e
    simpa only [ends216,coprod.inl_desc_assoc,coprod.inl_desc] using w
  · have w := congrArg (fun t => (coprod.inr : B ⟶ B ⨿ B) ≫ t) e
    simpa only [ends216,coprod.inr_desc_assoc,coprod.inr_desc] using w
  have w := congrArg (fun t => pushout.inl (ends216 A) (coprod.map i i) ≫ t) sq.fac_left
  simpa only [attach216,d,pushout.inl_desc_assoc,pushout.inl_desc] using w

theorem selectedV7216Base (i : A ⟶ B) (f : B ⟶ bar207) :
    (i ▷ T₁) ≫ wide210 f = wide210 (i ≫ f) := by
  apply NatTrans.ext
  funext j
  apply ConcreteCategory.hom_ext
  intro x
  rfl

theorem selectedV7216Restriction (i : A ⟶ B)
    (lift : HasLiftingProperty (attach216 i) P₉)
    (f : B ⟶ bar207) (a b : B ⟶ sing211 N₆)
    (ha : a ≫ P₉ = f ≫ unit211 bar207) (hb : b ≫ P₉ = f ≫ unit211 bar207) :
    cylinder215 f a b ↔ cylinder215 (i ≫ f) (i ≫ a) (i ≫ b) := by
  refine ⟨fun w => selectedV7215PullCylinder f a b w i,?_⟩
  rintro ⟨H,l,r,k⟩
  have e : (SSet.ι₀ : B ⟶ B ⊗ T₁) ≫ wide210 f = f := by
    apply NatTrans.ext
    funext j
    apply ConcreteCategory.hom_ext
    intro x
    rfl
  have g : (SSet.ι₁ : B ⟶ B ⊗ T₁) ≫ wide210 f = f := by
    apply NatTrans.ext
    funext j
    apply ConcreteCategory.hom_ext
    intro x
    rfl
  obtain ⟨G,x,y,z,_⟩ := selectedV7216Extend i P₉ lift a b (wide210 f ≫ unit211 bar207)
    (by rw [← Category.assoc,e,ha]) (by rw [← Category.assoc,g,hb]) H l r
    (by rw [← Category.assoc,selectedV7216Base,k])
  exact ⟨G,x,y,z⟩

theorem selectedV7216Unit : unit211 N₆ ≫ parity212 = project207 := by
  rw [parity212,← selectedV7212Square,selectedV7212Back,Category.comp_id]

theorem selectedV7216Fixed : unit211 N₆ ≫ rect212 = unit211 N₆ := by
  have h : project207 ≫ unit211 bar207 = unit211 N₆ ≫ P₉ :=
    sSetTopAdj.unit.naturality project207
  let j := pullback.lift project207 (unit211 N₆) h
  have w : j ≫ u211 = unit211 N₆ := pullback.lift_snd ..
  rw [← w,Category.assoc,selectedV7212Fix]

abbrev first216 := rect212 ≫ decoder215.val ≫ unit211 N₆

theorem selectedV7216Projection : first216 ≫ P₉ = parity212 ≫ unit211 bar207 := by
  have h : project207 ≫ unit211 bar207 = unit211 N₆ ≫ P₉ :=
    sSetTopAdj.unit.naturality project207
  have a : rect212 ≫ parity212 = parity212 := by
    rw [parity212,← Category.assoc,← selectedV7212Projection,Category.assoc,
      selectedV7212Back,Category.comp_id]
  unfold first216
  rw [Category.assoc,Category.assoc,← h,← Category.assoc decoder215.val,
    decoder215.property,← Category.assoc,a]

theorem selectedV7216Boundary :
    cylinder215 (unit211 N₆ ≫ parity212) (unit211 N₆ ≫ first216) (unit211 N₆ ≫ rect212) := by
  rw [selectedV7216Unit,first216,← Category.assoc,selectedV7216Fixed,
    ← Category.assoc,← selectedV7215Unit]
  have h := selectedV7215OnImage id214
  change cylinder215 project207 (end215.val ≫ unit211 N₆) (𝟙 N₆ ≫ unit211 N₆) at h
  rwa [Category.id_comp] at h

abbrev extension216 := HasLiftingProperty (attach216 (unit211 N₆)) P₉

theorem selectedV7216Right (h : extension216) : right214 decoder215 :=
  selectedV7215Singular.mpr ((selectedV7216Restriction (unit211 N₆) h parity212 first216
    rect212 selectedV7216Projection selectedV7212Projection.symm).mpr selectedV7216Boundary)

theorem selectedV7216ExtensionKernel (h : extension216) : Subsingleton zeroFibre215 :=
  selectedV7215Kernel.mp (selectedV7216Right h)

theorem selectedV7216ExtensionComparison (h : extension216) (f : A ⟶ bar207) :
    Function.Bijective (compare214 f) :=
  selectedV7215Right.mp (selectedV7216Right h) A f

theorem selectedV7216ExtensionClassification (h : extension216) {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7214Classification decoder215 selectedV7215Left (selectedV7216Right h) s

/- The second route needs only ordinary homotopy domination. It does not assume
   a relative lifting property for the boundary inclusion above. -/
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

/- For K a simplicial set, the classical input is the counit comparison for
   the CW space |K| (Kerodon, Proposition 3.6.5.3). We prove the implication
   here, keeping that input explicit. The triangle identity alone is insufficient. -/

/-- Evaluation splits the realized unit strictly, for every simplicial set. -/
abbrev eval216 (K : SSet.{0}) : Z₁₆ (sing211 K) ⟶ Z₁₆ K :=
  sSetTopAdj.counit.app (Z₁₆ K)

theorem selectedV7216Triangle (K : SSet.{0}) :
    SSet.toTop.map (unit211 K) ≫ eval216 K = 𝟙 _ :=
  sSetTopAdj.left_triangle_components K

/-- Only the ordinary comparison for the counit remains in this route. -/
theorem selectedV7216Milnor (K : SSet.{0})
    (e : ContinuousMap.HomotopyEquiv (Z₁₆ (sing211 K)) (Z₁₆ K))
    (he : e.toFun = (eval216 K).hom) : dominates216 (unit211 K) := by
  let i := (SSet.toTop.map (unit211 K)).hom
  let p := (eval216 K).hom
  have a (x : Z₁₆ K) : p (i x) = x :=
    ConcreteCategory.congr_hom (selectedV7216Triangle K) x
  have h : ContinuousMap.Homotopic (e.invFun.comp p) (ContinuousMap.id _) := by
    change ContinuousMap.Homotopic (e.invFun.comp (eval216 K).hom) _
    rw [← he]
    exact e.left_inv
  have w := h.comp (ContinuousMap.Homotopic.refl (i.comp p))
  have q : (e.invFun.comp p).comp (i.comp p) = e.invFun.comp p := by
    apply ContinuousMap.ext
    intro x
    exact congrArg (fun y => e.invFun y) (a (p x))
  rw [q] at w
  obtain ⟨H⟩ := w.symm.trans h
  exact ⟨p,⟨fun z => H z,H.continuous⟩,fun x => H.map_zero_left x,fun x => H.map_one_left x⟩

theorem selectedV7216FromCounit
    (e : ContinuousMap.HomotopyEquiv (Z₁₆ (sing211 N₆)) X₀)
    (he : e.toFun = (eval216 N₆).hom) : right214 decoder215 :=
  selectedV7216Geometric (selectedV7216Milnor N₆ e he)

#print axioms selectedV7216Ends
#print axioms selectedV7216Glue
#print axioms selectedV7216Extend
#print axioms selectedV7216Base
#print axioms selectedV7216Restriction
#print axioms selectedV7216Unit
#print axioms selectedV7216Fixed
#print axioms selectedV7216Projection
#print axioms selectedV7216Boundary
#print axioms selectedV7216Right
#print axioms selectedV7216ExtensionKernel
#print axioms selectedV7216ExtensionComparison
#print axioms selectedV7216ExtensionClassification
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
#print axioms selectedV7216Triangle
#print axioms selectedV7216Milnor
#print axioms selectedV7216FromCounit
end
end KUOS.Architecture.QiC60KanV7216
