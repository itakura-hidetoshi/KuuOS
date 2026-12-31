import KUOS.Architecture.QiC60KanV7_230
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Algebra.Homology.ShortComplex.ModuleCat

/-! Integer singular chains and the categorical degree-two comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230 KUOS.Architecture.QiC60KanV7227
open CategoryTheory CategoryTheory.Limits Simplicial Opposite Topology unitInterval
open AlgebraicTopology
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 2400000
noncomputable section

local notation "Δ₀" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "R₀" => ModuleCat.of ℤ ℤ
local notation "δ₀" => SimplexCategory.δ
abbrev Sim231 (X : TopCat.{0}) (n : ℕ) := C(Δ₀ n,X)
abbrev Ch231 (X : TopCat.{0}) (n : ℕ) := Sim231 X n →₀ ℤ
abbrev sing231 (X : TopCat.{0}) := TopCat.toSSet.obj X
abbrev K231 (X : TopCat.{0}) := (sing231 X).chainComplex R₀
abbrev functor231 := (singularHomologyFunctor (ModuleCat.{0} ℤ) 2).obj R₀
variable {X Y : TopCat.{0}} {n : ℕ}

def basis231 (s : Sim231 X n) : Ch231 X n := Finsupp.single s 1

section Free
variable {G : Type} [AddCommGroup G]

def extend231 (f : Sim231 X n → G) : Ch231 X n →+ G :=
  Finsupp.liftAddHom (fun s => {
    toFun := fun k : ℤ => k • f s
    map_zero' := zero_zsmul _
    map_add' := fun _ _ => by rw [add_zsmul] })

theorem selectedV7231Basis (f : Sim231 X n → G) (s : Sim231 X n) :
    extend231 f (basis231 s) = f s := by
  rw [extend231,basis231,Finsupp.liftAddHom_apply_single]
  exact one_zsmul _

theorem selectedV7231Ext (f g : Ch231 X n →+ G)
    (h : ∀ s, f (basis231 s) = g (basis231 s)) : f = g := by
  apply Finsupp.liftAddHom.symm.injective
  funext s
  apply AddMonoidHom.ext
  intro k
  rw [Finsupp.liftAddHom_symm_apply_apply,Finsupp.liftAddHom_symm_apply_apply]
  have e : Finsupp.single s k = k • basis231 s := by
    change Finsupp.single s k = k • (Finsupp.singleAddHom s : ℤ →+ Ch231 X n) 1
    rw [← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one]
    rfl
  rw [e,map_zsmul,map_zsmul,h]

end Free

def face231 (s : Sim231 X (n+1)) (i : Fin (n+2)) : Sim231 X n :=
  s.comp (cut227 (δ₀ i).toOrderHom)

def dTwo231 (X : TopCat.{0}) : Ch231 X 2 →+ Ch231 X 1 := extend231 fun s =>
  basis231 (face231 s 2) + basis231 (face231 s 0) - basis231 (face231 s 1)

def dThree231 (X : TopCat.{0}) : Ch231 X 3 →+ Ch231 X 2 := extend231 fun s =>
  basis231 (face231 s 0) + basis231 (face231 s 2) -
    (basis231 (face231 s 3) + basis231 (face231 s 1))

def index231 (X : TopCat.{0}) (n : ℕ) : (sing231 X) _⦋n⦌ ≃ Sim231 X n :=
  TopCat.toSSetObjEquiv X (op ⦋n⦌)

def inc231 (s : Sim231 X n) : R₀ ⟶ (K231 X).X n :=
  (sing231 X).ιChainComplex ((index231 X n).symm s)

def send231 (X : TopCat.{0}) (n : ℕ) : Ch231 X n →+ (K231 X).X n :=
  extend231 (fun s => inc231 s (1 : ℤ))

def take231 (X : TopCat.{0}) (n : ℕ) : (K231 X).X n ⟶ ModuleCat.of ℤ (Ch231 X n) :=
  Sigma.desc (fun t : (sing231 X) _⦋n⦌ =>
    ModuleCat.ofHom (LinearMap.toSpanSingleton ℤ (Ch231 X n) (basis231 (index231 X n t))))

theorem selectedV7231Take (s : Sim231 X n) :
    take231 X n (inc231 s (1 : ℤ)) = basis231 s := by
  have e : inc231 s ≫ take231 X n = ModuleCat.ofHom (LinearMap.toSpanSingleton ℤ (Ch231 X n) (basis231 s)) := by
    unfold inc231 take231 SSet.ιChainComplex
    rw [Sigma.ι_desc,Equiv.apply_symm_apply]
  rw [← ModuleCat.comp_apply,e]
  change (1 : ℤ) • basis231 s = _
  exact one_smul _ _

theorem selectedV7231Left (X : TopCat.{0}) (n : ℕ) :
    Function.LeftInverse (take231 X n) (send231 X n) := by
  have e : (take231 X n).hom.toAddMonoidHom.comp (send231 X n) = AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,send231,selectedV7231Basis]
    exact selectedV7231Take s
  exact fun x => DFunLike.congr_fun e x

theorem selectedV7231Right (X : TopCat.{0}) (n : ℕ) :
    Function.RightInverse (take231 X n) (send231 X n) := by
  let f : ModuleCat.of ℤ (Ch231 X n) ⟶ (K231 X).X n :=
    ModuleCat.ofHom {
      toFun := send231 X n
      map_add' := map_add _
      map_smul' := by
        intro k x
        change send231 X n (k • x) = k • (send231 X n x)
        exact (map_zsmul (send231 X n) k x).trans
          (by simpa only [Int.cast_id] using (Int.cast_smul_eq_zsmul ℤ k (send231 X n x)).symm) }
  have e : take231 X n ≫ f = 𝟙 _ := by
    apply SSet.chainComplex_hom_ext (X := sing231 X) (R := R₀) (n := n)
    intro t
    obtain ⟨s,rfl⟩ := (index231 X n).symm.surjective t
    rw [Category.comp_id]
    change inc231 s ≫ take231 X n ≫ f = inc231 s
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    intro k
    have r : (inc231 s ≫ take231 X n ≫ f).hom (1 : ℤ) = (inc231 s).hom (1 : ℤ) := by
      change send231 X n (take231 X n (inc231 s (1 : ℤ))) = inc231 s (1 : ℤ)
      rw [selectedV7231Take,send231,selectedV7231Basis]
    change (inc231 s ≫ take231 X n ≫ f).hom (k : ℤ) = (inc231 s).hom (k : ℤ)
    calc
      _ = k • (inc231 s ≫ take231 X n ≫ f).hom (1 : ℤ) := by rw [← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one]
      _ = _ := by rw [r,← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one]
  intro x
  exact ConcreteCategory.congr_hom e x

def chainsIso231 (X : TopCat.{0}) (n : ℕ) : Ch231 X n ≃+ (K231 X).X n :=
  AddEquiv.ofBijective (send231 X n) ⟨(selectedV7231Left X n).injective,
    (selectedV7231Right X n).surjective⟩

theorem selectedV7231Face (s : Sim231 X (n+1)) (i : Fin (n+2)) :
    (sing231 X).δ i ((index231 X (n+1)).symm s) = (index231 X n).symm (face231 s i) := rfl

theorem selectedV7231Alternating (s : Sim231 X (n+1)) :
    inc231 s ≫ (K231 X).d (n+1) n =
      ∑ i : Fin (n+2), (-1 : ℤ) ^ i.val • inc231 (face231 s i) := by
  unfold inc231 K231
  rw [SSet.ιChainComplex_d]
  simp only [selectedV7231Face]

theorem selectedV7231Two (c : Ch231 X 2) :
    (K231 X).d 2 1 (send231 X 2 c) = send231 X 1 (dTwo231 X c) := by
  have e : ((K231 X).d 2 1).hom.toAddMonoidHom.comp (send231 X 2) =
      (send231 X 1).comp (dTwo231 X) := by
    apply selectedV7231Ext
    intro s
    have r := selectedV7231Alternating (n := 1) s
    norm_num [Fin.sum_univ_succ] at r
    simp only [AddMonoidHom.comp_apply,dTwo231,send231,selectedV7231Basis,map_sub,map_add]
    change (K231 X).d 2 1 (inc231 s (1 : ℤ)) = _
    rw [← ModuleCat.comp_apply,r]
    change inc231 (face231 s 0) (1 : ℤ) + (-inc231 (face231 s 1) (1 : ℤ) +
      inc231 (face231 s 2) (1 : ℤ)) = _
    abel
  exact DFunLike.congr_fun e c

theorem selectedV7231Three (c : Ch231 X 3) :
    (K231 X).d 3 2 (send231 X 3 c) = send231 X 2 (dThree231 X c) := by
  have e : ((K231 X).d 3 2).hom.toAddMonoidHom.comp (send231 X 3) =
      (send231 X 2).comp (dThree231 X) := by
    apply selectedV7231Ext
    intro s
    have r := selectedV7231Alternating (n := 2) s
    norm_num [Fin.sum_univ_succ] at r
    simp only [AddMonoidHom.comp_apply,dThree231,send231,selectedV7231Basis,map_sub,map_add]
    change (K231 X).d 3 2 (inc231 s (1 : ℤ)) = _
    rw [← ModuleCat.comp_apply,r]
    change inc231 (face231 s 0) (1 : ℤ) + (-inc231 (face231 s 1) (1 : ℤ) +
      (inc231 (face231 s 2) (1 : ℤ) + -inc231 (face231 s 3) (1 : ℤ))) = _
    abel
  exact DFunLike.congr_fun e c


abbrev short231 (X : TopCat.{0}) := (K231 X).sc' 3 2 1
abbrev Z231 (X : TopCat.{0}) := (dTwo231 X).ker
abbrev B231 (X : TopCat.{0}) := (dThree231 X).range.comap (Z231 X).subtype
abbrev H231 (X : TopCat.{0}) := (Z231 X) ⧸ B231 X

theorem selectedV7231Complex (c : Ch231 X 3) : dTwo231 X (dThree231 X c) = 0 := by
  apply (selectedV7231Left X 1).injective
  rw [← selectedV7231Two,← selectedV7231Three,map_zero]
  exact (short231 X).moduleCat_zero_apply _

def cycles231 (X : TopCat.{0}) : Z231 X →+ LinearMap.ker (short231 X).g.hom :=
  ((send231 X 2).comp (Z231 X).subtype).codRestrict _ (by
    intro x
    change (K231 X).d 2 1 (send231 X 2 x.val) = 0
    rw [selectedV7231Two,show dTwo231 X x.val = 0 from x.property,map_zero])

theorem selectedV7231Cycles (X : TopCat.{0}) : Function.Surjective (cycles231 X) := by
  rintro ⟨y,h⟩
  change (K231 X).d 2 1 y = 0 at h
  obtain ⟨c,rfl⟩ := (selectedV7231Right X 2).surjective y
  rw [selectedV7231Two] at h
  have k : dTwo231 X c = 0 := (selectedV7231Left X 1).injective (h.trans (map_zero _).symm)
  exact ⟨⟨c,k⟩,rfl⟩

abbrev boundaries231 {R : Type} [Ring R] (S : ShortComplex (ModuleCat.{0} R)) :=
  LinearMap.range S.moduleCatToCycles

abbrev image231 (X : TopCat.{0}) := boundaries231 (short231 X)

def class231 (X : TopCat.{0}) :
    Z231 X →+ (LinearMap.ker (short231 X).g.hom ⧸ image231 X) :=
  (image231 X).mkQ.toAddMonoidHom.comp (cycles231 X)

theorem selectedV7231Onto (X : TopCat.{0}) : Function.Surjective (class231 X) :=
  (image231 X).mkQ_surjective.comp (selectedV7231Cycles X)

theorem selectedV7231Kernel (X : TopCat.{0}) : (class231 X).ker = B231 X := by
  ext c
  change (image231 X).mkQ (cycles231 X c) = 0 ↔ c.val ∈ (dThree231 X).range
  rw [← LinearMap.mem_ker,Submodule.ker_mkQ]
  constructor
  · rintro ⟨y,h⟩
    obtain ⟨a,rfl⟩ := (selectedV7231Right X 3).surjective y
    refine ⟨a,(selectedV7231Left X 2).injective ?_⟩
    rw [← selectedV7231Three]
    exact congrArg Subtype.val h
  rintro ⟨a,h⟩
  refine ⟨send231 X 3 a,Subtype.ext ?_⟩
  change (K231 X).d 3 2 (send231 X 3 a) = send231 X 2 c.val
  rw [selectedV7231Three,h]

def quotient231 (X : TopCat.{0}) (B : AddSubgroup (Z231 X)) (h : (class231 X).ker = B) :
    (Z231 X ⧸ B) ≃+ (LinearMap.ker (short231 X).g.hom ⧸ image231 X) := by
  subst B
  exact QuotientAddGroup.quotientKerEquivOfSurjective _ (selectedV7231Onto X)

def out231 (X : TopCat.{0}) : functor231.obj X ≅ (short231 X).moduleCatLeftHomologyData.H :=
  (K231 X).homologyIsoSc' 3 2 1 ((ComplexShape.down ℕ).prev_eq' (by rfl))
    ((ComplexShape.down ℕ).next_eq' (by rfl)) ≪≫ (short231 X).moduleCatHomologyIso

def comparison231 (X : TopCat.{0}) : H231 X ≃+ functor231.obj X :=
  (quotient231 X _ (selectedV7231Kernel X)).trans
    (out231 X).symm.toLinearEquiv.toAddEquiv

theorem selectedV7231Class (c : Z231 X) :
    (out231 X).hom (comparison231 X (QuotientAddGroup.mk c)) =
      class231 X c := by
  have e (B : AddSubgroup (Z231 X)) (h : (class231 X).ker = B) :
      quotient231 X B h (QuotientAddGroup.mk c) = class231 X c := by
    subst B
    rfl
  exact (ModuleCat.hom_inv_apply (out231 X) _).trans
    (e _ (selectedV7231Kernel X))

abbrev target231 := TopCat.of Cover230
def categorical231 : Htwo230 ≃+ functor231.obj target231 := comparison231 target231

def hurewicz231 : Additive (HomotopyGroup.Pi 2 Cover230 base230) ≃+
    functor231.obj target231 := singularHurewicz230.trans categorical231

theorem selectedV7231Integral (u : Additive (HomotopyGroup.Pi 2 Cover230 base230)) :
    ∃ z : dTwo230.ker, (∃ f : C(KUOS.Architecture.QiC60KanV7220.Shell220,Cover230),
      f KUOS.Architecture.QiC60KanV7220.pole220 = base230 ∧ z.val = surface230 f) ∧
      hurewicz231 u = categorical231 (QuotientAddGroup.mk z) := by
  obtain ⟨f,a,e,_⟩ := selectedV7230Realized u
  obtain ⟨z,k,r⟩ := selectedV7230Push u f a _ (KUOS.Architecture.QiC60KanV7207.selectedV7207Chosen _) e
  exact ⟨z,⟨f,a,k⟩,congrArg categorical231 r⟩

#print axioms selectedV7231Basis
#print axioms selectedV7231Ext
#print axioms selectedV7231Take
#print axioms selectedV7231Left
#print axioms selectedV7231Right
#print axioms selectedV7231Face
#print axioms selectedV7231Alternating
#print axioms selectedV7231Two
#print axioms selectedV7231Three
#print axioms selectedV7231Complex
#print axioms selectedV7231Cycles
#print axioms selectedV7231Onto
#print axioms selectedV7231Kernel
#print axioms selectedV7231Class
#print axioms selectedV7231Integral
end
end KUOS.Architecture.QiC60KanV7231
