import KUOS.Architecture.QiC60KanV7_126

/-! Relative horn lifting for the twisted diagonal. Only coefficient transport
is inverted. No inverse in the history category is required.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7127
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
noncomputable section

local notation "N₇" => selectedV7120Nerve
local notation "T₇" => selectedV7125Transport
local notation "W₇" => selectedV7125Weight
local notation "D₇" => selectedV7126Diagonal
local notation "H₇" => selectedV7126Bi
local notation "P₇" => selectedV7126Project
local notation "I₇" => stdSimplex.asOrderHom

theorem selectedV7127Add (a b : ℤ) {i : SimplexCategoryᵒᵖ} (z : (N₇).obj i) :
    (T₇ b).app i ((T₇ a).app i z) = (T₇ (a+b)).app i z := by
  rw [selectedV7125Comp]
  rfl

variable {C : Type} [Category.{0} C] (F : C ⥤ SingleObj (Multiplicative ℤ))
variable {n : ℕ} (s : ComposableArrows C n)

def selectedV7127Potential (j : Fin (n+1)) : ℤ :=
  W₇ F (s.map (homOfLE (Fin.zero_le j)))

local notation "V₇" => selectedV7127Potential

theorem selectedV7127Path {j k : Fin (n+1)} (f : j ⟶ k) :
    V₇ F s j + W₇ F (s.map f) = V₇ F s k := by
  have e : homOfLE (Fin.zero_le j) ≫ f = homOfLE (Fin.zero_le k) :=
    Subsingleton.elim _ _
  unfold selectedV7127Potential selectedV7125Weight
  rw [← e,s.map_comp,F.map_comp,SingleObj.comp_as_mul]
  exact add_comm _ _

local notation "E₇" => selectedV7125Fibres

def selectedV7127Build {i : SimplexCategoryᵒᵖ} (x : (Δ[n] : SSet.{0}).obj i)
    (z : (N₇).obj i) : ComposableArrows ((E₇ F).obj i).Elements i.unop.len where
  obj j := ⟨s.obj (I₇ x j),(T₇ (V₇ F s (I₇ x j))).app i z⟩
  map {j k} f := ⟨s.map ((I₇ x).monotone.functor.map f),by
    change (T₇ (W₇ F (s.map ((I₇ x).monotone.functor.map f)))).app i
      ((T₇ (V₇ F s (I₇ x j))).app i z) = (T₇ (V₇ F s (I₇ x k))).app i z
    rw [selectedV7127Add]
    have e := selectedV7127Path F s ((I₇ x).monotone.functor.map f)
    exact congrArg (fun a => (T₇ a).app i z) e⟩
  map_id j := Subtype.ext (((I₇ x).monotone.functor ⋙ s).map_id j)
  map_comp f g := Subtype.ext (((I₇ x).monotone.functor ⋙ s).map_comp f g)

local notation "B₇" => selectedV7127Build

def selectedV7127Encode (z : Δ[n] ⟶ N₇) : Δ[n] ⟶ D₇ (H₇ F) where
  app i := TypeCat.ofHom fun x => B₇ F s x (z.app i x)
  naturality {i j} f := by
    apply ConcreteCategory.hom_ext
    intro x
    have h : z.app j ((Δ[n] : SSet.{0}).map f x) = (N₇).map f (z.app i x) :=
      ConcreteCategory.congr_hom (z.naturality f) x
    change B₇ F s ((Δ[n] : SSet.{0}).map f x) (z.app j ((Δ[n] : SSet.{0}).map f x)) = _
    rw [h]
    rfl

local notation "U₇" => selectedV7127Encode

theorem selectedV7127Base (z : Δ[n] ⟶ N₇) :
    U₇ F s z ≫ P₇ F = (SSet.yonedaEquiv (X := CategoryTheory.nerve C)
      (n := ⦋n⦌)).symm s := by rfl

def selectedV7127Read {i : SimplexCategoryᵒᵖ} (x : (Δ[n] : SSet.{0}).obj i)
    (y : ComposableArrows ((E₇ F).obj i).Elements i.unop.len)
    (j : Fin (i.unop.len+1)) : (N₇).obj i :=
  (T₇ (-V₇ F s (I₇ x j))).app i (y.obj j).2

local notation "R₇" => selectedV7127Read

theorem selectedV7127Constant {i : SimplexCategoryᵒᵖ} (x : (Δ[n] : SSet.{0}).obj i)
    (y : ComposableArrows ((E₇ F).obj i).Elements i.unop.len)
    (h : (P₇ F).app i y =
      ((SSet.yonedaEquiv (X := CategoryTheory.nerve C) (n := ⦋n⦌)).symm s).app i x)
    (j : Fin (i.unop.len+1)) : R₇ F s x y j = R₇ F s x y 0 := by
  let f := homOfLE (Fin.zero_le j)
  have w := congrArg (fun q : ComposableArrows C i.unop.len => W₇ F (q.map f)) h
  change W₇ F (y.map f).val = W₇ F (s.map ((I₇ x).monotone.functor.map f)) at w
  have a := (y.map f).property
  change (T₇ (W₇ F (y.map f).val)).app i (y.obj 0).2 = (y.obj j).2 at a
  rw [w] at a
  have b := selectedV7127Path F s ((I₇ x).monotone.functor.map f)
  change V₇ F s (I₇ x 0) + W₇ F (s.map ((I₇ x).monotone.functor.map f)) =
    V₇ F s (I₇ x j) at b
  unfold selectedV7127Read
  rw [← a,selectedV7127Add,show W₇ F (s.map ((I₇ x).monotone.functor.map f)) +
    -V₇ F s (I₇ x j) = -V₇ F s (I₇ x 0) by omega]


variable {A : SSet.{0}} (p : A ⟶ Δ[n]) (u : A ⟶ D₇ (H₇ F))
    (h : u ≫ P₇ F = p ≫ (SSet.yonedaEquiv (X := CategoryTheory.nerve C) (n := ⦋n⦌)).symm s)

include h in
theorem selectedV7127At {i : SimplexCategoryᵒᵖ} (x : A.obj i)
    (j : Fin (i.unop.len+1)) :
    R₇ F s (p.app i x) (u.app i x) j = R₇ F s (p.app i x) (u.app i x) 0 :=
  by
    refine selectedV7127Constant F s (i := i) (p.app i x) (u.app i x) ?_ j
    exact congrArg (fun t : A ⟶ CategoryTheory.nerve C => t.app i x) h

def selectedV7127Decode (e : u ≫ P₇ F = p ≫ (SSet.yonedaEquiv (X := CategoryTheory.nerve C) (n := ⦋n⦌)).symm s) : A ⟶ N₇ where
  app i := TypeCat.ofHom fun x => R₇ F s (p.app i x) (u.app i x) 0
  naturality {i j} f := by
    apply ConcreteCategory.hom_ext
    intro x
    change R₇ F s (p.app j (A.map f x)) (u.app j (A.map f x)) 0 =
      (N₇).map f (R₇ F s (p.app i x) (u.app i x) 0)
    have a : p.app j (A.map f x) = (Δ[n] : SSet.{0}).map f (p.app i x) :=
      ConcreteCategory.congr_hom (p.naturality f) x
    have b : u.app j (A.map f x) = (D₇ (H₇ F)).map f (u.app i x) :=
      ConcreteCategory.congr_hom (u.naturality f) x
    rw [a,b,← selectedV7127At F s p u e x (f.unop.toOrderHom 0)]
    rfl

theorem selectedV7127Ext {i : SimplexCategoryᵒᵖ}
    (y z : ComposableArrows ((E₇ F).obj i).Elements i.unop.len)
    (b : (P₇ F).app i y = (P₇ F).app i z)
    (a : ∀ j, ((y.obj j).2 : (N₇).obj i) = (z.obj j).2) : y = z := by
  let L := CategoryOfElements.π ((E₇ F).obj i)
  change y ⋙ L = z ⋙ L at b
  have r (j : Fin (i.unop.len+1)) : y.obj j = z.obj j := by
    refine Sigma.ext (congrArg (fun q : ComposableArrows C i.unop.len => q.obj j) b) ?_
    exact heq_of_eq (a j)
  refine CategoryTheory.Functor.ext r ?_
  intro j k f
  apply Subtype.ext
  change L.map (y.map f) = L.map (eqToHom (r j) ≫ z.map f ≫ eqToHom (r k).symm)
  rw [L.map_comp,L.map_comp,eqToHom_map,eqToHom_map]
  exact CategoryTheory.Functor.congr_hom b f

include h in
theorem selectedV7127Rebuild (z : Δ[n] ⟶ N₇)
    (hz : p ≫ z = selectedV7127Decode F s p u h) : p ≫ U₇ F s z = u := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  apply selectedV7127Ext F
  · exact ConcreteCategory.congr_hom (congrArg
      (fun t : A ⟶ CategoryTheory.nerve C => t.app i) h.symm) x
  · intro j
    have e : z.app i (p.app i x) = R₇ F s (p.app i x) (u.app i x) 0 :=
      ConcreteCategory.congr_hom (congrArg (fun t : A ⟶ N₇ => t.app i) hz) x
    change (T₇ (V₇ F s (I₇ (p.app i x) j))).app i (z.app i (p.app i x)) = _
    rw [e,← selectedV7127At F s p u h x j,selectedV7127Read,selectedV7127Add,
      neg_add_cancel,selectedV7125Zero]
    rfl

theorem selectedV7127Lift {m : Fin (n+1)} (v : (Λ[n,m] : SSet.{0}) ⟶ D₇ (H₇ F))
    (b : Δ[n] ⟶ CategoryTheory.nerve C) (e : v ≫ P₇ F = Λ[n,m].ι ≫ b) :
    ∃ g : Δ[n] ⟶ D₇ (H₇ F), Λ[n,m].ι ≫ g = v ∧ g ≫ P₇ F = b := by
  obtain ⟨q,rfl⟩ := ((SSet.yonedaEquiv (X := CategoryTheory.nerve C) (n := ⦋n⦌)).symm).surjective b
  obtain ⟨z,hz⟩ := selectedV7123Fill (m := m) (selectedV7127Decode F q _ v e)
  exact ⟨U₇ F q z,selectedV7127Rebuild F q _ v e z hz,selectedV7127Base F q z⟩

theorem selectedV7127Inner : SSet.Quasicategory (D₇ (H₇ F)) := by
  constructor
  intro d m v a b
  obtain ⟨q,e⟩ := SSet.Quasicategory.hornFilling (S := CategoryTheory.nerve C) a b
    (v ≫ P₇ F)
  obtain ⟨g,hg,_⟩ := selectedV7127Lift F v q e
  exact ⟨g,hg.symm⟩

open SSet.modelCategoryQuillen

theorem selectedV7127Fibration : HomotopicalAlgebra.Fibration (P₇ F) := by
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨d,⟨j⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨t,a,b⟩ := selectedV7127Lift F f g sq.w
  exact CommSq.HasLift.mk' { l := t, fac_left := a, fac_right := b }

theorem selectedV7127Reflect {m : Fin (n+1)} (v : (Λ[n,m] : SSet.{0}) ⟶ D₇ (H₇ F)) :
    (∃ t : Δ[n] ⟶ D₇ (H₇ F), Λ[n,m].ι ≫ t = v) ↔
    ∃ b : Δ[n] ⟶ CategoryTheory.nerve C, Λ[n,m].ι ≫ b = v ≫ P₇ F := by
  constructor
  · rintro ⟨t,rfl⟩
    exact ⟨t ≫ P₇ F,(Category.assoc _ _ _).symm⟩
  · rintro ⟨b,e⟩
    obtain ⟨t,a,_⟩ := selectedV7127Lift F v b e.symm
    exact ⟨t,a⟩

#print axioms selectedV7127Add
#print axioms selectedV7127Potential
#print axioms selectedV7127Path
#print axioms selectedV7127Build
#print axioms selectedV7127Encode
#print axioms selectedV7127Base
#print axioms selectedV7127Read
#print axioms selectedV7127Constant
#print axioms selectedV7127At
#print axioms selectedV7127Decode
#print axioms selectedV7127Ext
#print axioms selectedV7127Rebuild
#print axioms selectedV7127Lift
#print axioms selectedV7127Inner
#print axioms selectedV7127Fibration
#print axioms selectedV7127Reflect
end
end KUOS.Architecture.QiC60KanV7127
