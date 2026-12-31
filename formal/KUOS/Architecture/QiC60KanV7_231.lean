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
    have a := Sigma.ι_desc (f := fun _ : (sing231 X) _⦋n⦌ => R₀)
      (P := ModuleCat.of ℤ (Ch231 X n))
      (fun t => ModuleCat.ofHom (LinearMap.toSpanSingleton ℤ (Ch231 X n) (basis231 (index231 X n t))))
      ((index231 X n).symm s)
    rw [Equiv.apply_symm_apply] at a
    exact a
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
        letI : Module ℤ ((K231 X).X n) := ((K231 X).X n).isModule
        refine (map_zsmul (send231 X n) k x).trans ?_
        have a := Int.cast_smul_eq_zsmul ℤ k (send231 X n x)
        rw [Int.cast_id] at a
        exact a.symm }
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

def proj231 {R : Type} [Ring R] (S : ShortComplex (ModuleCat.{0} R)) :
    LinearMap.ker S.g.hom →+ (LinearMap.ker S.g.hom ⧸ boundaries231 S) :=
  (boundaries231 S).mkQ.toAddMonoidHom

theorem selectedV7231Proj {R : Type} [Ring R] (S : ShortComplex (ModuleCat.{0} R)) :
    Function.Surjective (proj231 S) := (boundaries231 S).mkQ_surjective

theorem selectedV7231Zero {R : Type} [Ring R] (S : ShortComplex (ModuleCat.{0} R))
    (c : LinearMap.ker S.g.hom) : proj231 S c = 0 ↔ ∃ a : S.X₁, S.moduleCatToCycles a = c := by
  change (boundaries231 S).mkQ c = 0 ↔ c ∈ boundaries231 S
  rw [← LinearMap.mem_ker,Submodule.ker_mkQ]

def class231 (X : TopCat.{0}) :
    Z231 X →+ (LinearMap.ker (short231 X).g.hom ⧸ image231 X) :=
  (proj231 (short231 X)).comp (cycles231 X)

theorem selectedV7231Onto (X : TopCat.{0}) : Function.Surjective (class231 X) :=
  (selectedV7231Proj (short231 X)).comp (selectedV7231Cycles X)

theorem selectedV7231Kernel (X : TopCat.{0}) : (class231 X).ker = B231 X := by
  ext c
  change proj231 (short231 X) (cycles231 X c) = 0 ↔ c.val ∈ (dThree231 X).range
  rw [selectedV7231Zero]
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


/- Relative homotopy extension on a simplex. The time coordinate and all
   face restrictions are preserved on the prescribed subspace. -/
open KUOS.Architecture.QiC60KanV7228
abbrev Cylinder231 (k : ℕ) := I × Δ₀ k
def side231 (z : Cylinder231 n) : Prop := z.1 = 0 ∨ ∃ i, z.2.val i = 0
def depth231 (z : Cylinder231 n) : ℝ :=
  min (z.1.val/2) (Finset.univ.inf' Finset.univ_nonempty (fun i => width227 n * z.2.val i))

theorem selectedV7231Depth (z : Cylinder231 n) :
    0 ≤ depth231 z ∧ depth231 z ≤ z.1.val/2 ∧
    ∀ i, depth231 z ≤ width227 n * z.2.val i := by
  refine ⟨le_min (half_nonneg z.1.property.1) ?_,min_le_left _ _,fun i =>
    le_trans (min_le_right _ _) (Finset.inf'_le _ (Finset.mem_univ i))⟩
  exact Finset.le_inf' _ _ (fun i _ => mul_nonneg (selectedV7227Width n).le (z.2.property.1 i))

theorem selectedV7231Pos (z : Cylinder231 n) : 0 < 1-depth231 z := by
  linarith [(selectedV7231Depth z).2.1,z.1.property.2]

def retract231 (z : Cylinder231 n) : Cylinder231 n :=
  (⟨z.1.val-2*depth231 z,by
     obtain ⟨a,b,_⟩ := selectedV7231Depth z
     constructor <;> linarith [z.1.property.2]⟩,
    ⟨fun i => (z.2.val i-depth231 z/width227 n)/(1-depth231 z),by
      have w := selectedV7227Width n
      constructor
      · intro i
        apply div_nonneg _ (selectedV7231Pos z).le
        exact sub_nonneg.mpr ((div_le_iff₀ w).mpr (by rw [mul_comm]; exact (selectedV7231Depth z).2.2 i))
      rw [← Finset.sum_div,Finset.sum_sub_distrib,z.2.property.2,selectedV7227Total,
        mul_div_cancel₀ _ w.ne',div_self (selectedV7231Pos z).ne']⟩)

theorem selectedV7231Side (z : Cylinder231 n) : side231 (retract231 z) := by
  by_cases h : depth231 z = z.1.val / 2
  · left
    apply Subtype.ext
    change z.1.val - 2*depth231 z = 0
    linarith
  right
  obtain ⟨i,_,hi⟩ := Finset.exists_min_image Finset.univ
    (fun j => width227 n * z.2.val j) Finset.univ_nonempty
  have a : depth231 z = width227 n * z.2.val i := by
    apply le_antisymm ((selectedV7231Depth z).2.2 i)
    unfold depth231 at h ⊢
    rw [min_eq_right (le_of_not_ge (fun e => h (min_eq_left e)))]
    exact Finset.le_inf' _ _ hi
  refine ⟨i,?_⟩
  change (z.2.val i-depth231 z/width227 n)/(1-depth231 z) = 0
  rw [a,mul_div_cancel_left₀ _ (selectedV7227Width n).ne',sub_self,zero_div]

theorem selectedV7231Fixed (z : Cylinder231 n) (h : side231 z) : retract231 z = z := by
  have e : depth231 z = 0 := by
    apply le_antisymm _ (selectedV7231Depth z).1
    rcases h with a|⟨i,a⟩
    · have r := (selectedV7231Depth z).2.1
      rw [a] at r
      simpa using r
    have r := (selectedV7231Depth z).2.2 i
    rwa [a,mul_zero] at r
  apply Prod.ext
  · apply Subtype.ext
    simp [retract231,e]
  apply Subtype.ext
  funext i
  simp [retract231,e]

theorem selectedV7231Continuous : Continuous (retract231 (n := n)) := by
  have t : Continuous (fun z : Cylinder231 n => z.1.val) := continuous_subtype_val.comp continuous_fst
  have a (i : Fin (n+1)) : Continuous (fun z : Cylinder231 n => z.2.val i) :=
    (continuous_apply i).comp (continuous_subtype_val.comp continuous_snd)
  have c : Continuous (depth231 (n := n)) :=
    (t.div_const 2).min (Continuous.finset_inf'_apply
      (f := fun i (z : Cylinder231 n) => width227 n * z.2.val i)
      Finset.univ_nonempty (fun i _ => continuous_const.mul (a i)))
  apply Continuous.prodMk
  · exact (t.sub (continuous_const.mul c)).subtype_mk _
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  exact ((a i).sub (c.div_const _)).div (continuous_const.sub c) (fun z => (selectedV7231Pos z).ne')

abbrev Walls231 (k : ℕ) := Δ₀ (k+2) ⊕ (Fin (k+3) × Cylinder231 (k+1))
def attach231 : C(Walls231 n,{z : Cylinder231 (n+2) // side231 z}) :=
  ⟨Sum.elim (fun p => ⟨(0,p),Or.inl rfl⟩) (fun p =>
    ⟨(p.2.1,face228 p.1 p.2.2),Or.inr ⟨p.1,selectedV7228Zero _ _⟩⟩),by
    apply continuous_sum_dom.mpr
    constructor
    · exact (continuous_const.prodMk continuous_id).subtype_mk _
    apply continuous_prod_of_discrete_left.mpr
    intro i
    exact (continuous_fst.prodMk ((face228 i).continuous.comp continuous_snd)).subtype_mk _⟩

theorem selectedV7231Attach : Function.Surjective (attach231 (n := n)) := by
  rintro ⟨⟨t,x⟩,h⟩
  change t = 0 ∨ ∃ i, x.val i = 0 at h
  rcases h with rfl|⟨i,e⟩
  · exact ⟨.inl x,rfl⟩
  obtain ⟨p,rfl,_⟩ := selectedV7228Cover x i e
  exact ⟨.inr (i,t,p),rfl⟩

theorem selectedV7231Descend {A B : Type} [TopologicalSpace A] [TopologicalSpace B]
    [CompactSpace A] [T2Space B] (f : C(A,B)) (hf : Function.Surjective f)
    (g : C(A,X)) (hg : ∀ a b, f a = f b → g a = g b) :
    ∃ F : C(B,X), ∀ a, F (f a) = g a := by
  have surj := hf
  choose r hr using surj
  have e (a : A) : g (r (f a)) = g a := hg _ _ (hr _)
  have c : Continuous (fun b => g (r b)) := by
    apply (f.continuous.isClosedMap.isQuotientMap f.continuous hf).continuous_iff.mpr
    rw [show (fun b => g (r b)) ∘ f = ⇑g from funext e]
    exact g.continuous
  exact ⟨⟨_,c⟩,e⟩

theorem selectedV7231Extend (s : Sim231 X (n+2)) (F : Fin (n+3) → C(Cylinder231 (n+1),X))
    (start : ∀ i p, F i (0,p) = s (face228 i p))
    (seam : ∀ i j : Fin (n+2), i ≤ j → ∀ t p,
      F j.succ (t,face228 i p) = F i.castSucc (t,face228 j p)) :
    ∃ H : C(Cylinder231 (n+2),X), (∀ p, H (0,p) = s p) ∧
      ∀ i t p, H (t,face228 i p) = F i (t,p) := by
  let g : C(Walls231 n,X) := ⟨Sum.elim s (fun p => F p.1 p.2),
    continuous_sum_dom.mpr ⟨s.continuous,continuous_prod_of_discrete_left.mpr
      (fun i => (F i).continuous)⟩⟩
  have ordered {i j : Fin (n+3)} (h : i < j) {p q : Δ₀ (n+1)}
      (e : face228 j p = face228 i q) (t : I) : F j (t,p) = F i (t,q) := by
    obtain ⟨u,rfl⟩ : ∃ u : Fin (n+2), u.castSucc = i := ⟨⟨i.val,by omega⟩,Fin.ext rfl⟩
    obtain ⟨v,rfl⟩ : ∃ v : Fin (n+2), v.succ = j :=
      ⟨⟨j.val-1,by omega⟩,Fin.ext (by simp only [Fin.val_succ]; omega)⟩
    have le := Fin.castSucc_lt_succ_iff.mp h
    obtain ⟨w,⟨rfl,rfl⟩,_⟩ := selectedV7228Cross u v le p q e
    exact seam u v le t w
  have eq (a b : Walls231 n) (e : attach231 a = attach231 b) : g a = g b := by
    have r := congrArg Subtype.val e
    rcases a with p|⟨i,t,p⟩ <;> rcases b with q|⟨j,u,q⟩
    · exact congrArg s (congrArg Prod.snd r)
    · change ((0 : I),p) = (u,face228 j q) at r
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj r
      exact (start _ _).symm
    · change (t,face228 i p) = ((0 : I),q) at r
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj r
      exact start _ _
    change (t,face228 i p) = (u,face228 j q) at r
    obtain ⟨rfl,w⟩ := Prod.mk.inj r
    rcases lt_trichotomy i j with h|rfl|h
    · exact (ordered h w.symm t).symm
    · rw [selectedV7228Inject i w]
    exact ordered h w t
  obtain ⟨k,a⟩ := selectedV7231Descend attach231 selectedV7231Attach g eq
  let r : C(Cylinder231 (n+2),{z : Cylinder231 (n+2) // side231 z}) :=
    ⟨fun z => ⟨retract231 z,selectedV7231Side z⟩,selectedV7231Continuous.subtype_mk _⟩
  have fix (u : Walls231 n) : r (attach231 u).val = attach231 u :=
    Subtype.ext (selectedV7231Fixed _ (attach231 u).property)
  exact ⟨k.comp r,fun p => (congrArg k (fix (.inl p))).trans (a _),
    fun i t p => (congrArg k (fix (.inr (i,t,p)))).trans (a _)⟩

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
#print axioms selectedV7231Proj
#print axioms selectedV7231Zero
#print axioms selectedV7231Onto
#print axioms selectedV7231Kernel
#print axioms selectedV7231Class
#print axioms selectedV7231Integral
#print axioms selectedV7231Depth
#print axioms selectedV7231Pos
#print axioms selectedV7231Side
#print axioms selectedV7231Fixed
#print axioms selectedV7231Continuous
#print axioms selectedV7231Attach
#print axioms selectedV7231Descend
#print axioms selectedV7231Extend
end
end KUOS.Architecture.QiC60KanV7231
