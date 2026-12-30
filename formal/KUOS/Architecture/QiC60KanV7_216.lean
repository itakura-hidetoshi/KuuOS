import KUOS.Architecture.QiC60KanV7_215

/-! Relative cylinder extension and comparison over the parity base.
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

theorem selectedV7216Kernel (h : extension216) : Subsingleton zeroFibre215 :=
  selectedV7215Kernel.mp (selectedV7216Right h)

theorem selectedV7216Comparison (h : extension216) (f : A ⟶ bar207) :
    Function.Bijective (compare214 f) :=
  selectedV7215Right.mp (selectedV7216Right h) A f

theorem selectedV7216Classification (h : extension216) {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7214Classification decoder215 selectedV7215Left (selectedV7216Right h) s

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
#print axioms selectedV7216Kernel
#print axioms selectedV7216Comparison
#print axioms selectedV7216Classification
end
end KUOS.Architecture.QiC60KanV7216
