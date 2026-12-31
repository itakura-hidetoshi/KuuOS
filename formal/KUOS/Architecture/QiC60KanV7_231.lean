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
  refine ⟨le_min (div_nonneg z.1.property.1 (by norm_num)) ?_,min_le_left _ _,fun i =>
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


open KUOS.Architecture.QiC60KanV7128
local notation "J₁" => stdSimplexHomeomorphUnitInterval
local notation "V₁" => _root_.stdSimplex.vertex

def first231 (t : I) : I :=
  ⟨min (2*t.val) 1,le_min (by linarith [t.property.1]) zero_le_one,min_le_right _ _⟩
def last231 (t : I) : I :=
  ⟨max (2*t.val-1) 0,le_max_right _ _,max_le (by linarith [t.property.2]) zero_le_one⟩
def trim231 (s t : I) : I :=
  ⟨(1-s.val)*t.val+s.val/2,by
    constructor
    · exact add_nonneg (mul_nonneg (sub_nonneg.mpr s.property.2) t.property.1) (div_nonneg s.property.1 (by norm_num))
    nlinarith [s.property.1,s.property.2,t.property.2]⟩

theorem selectedV7231Trim {a b o : X} (p : Path a o) (q : Path b o) (s : I) :
    (p.trans q.symm) (trim231 s 0) = p s ∧ (p.trans q.symm) (trim231 s 1) = q s := by
  have l : (trim231 s 0).val = s.val/2 := by simp [trim231]
  have r : (trim231 s 1).val = 1-s.val/2 := by simp [trim231]; ring
  constructor
  · rw [Path.trans_apply,dif_pos (by linarith [s.property.2,l])]
    apply congrArg p
    apply Subtype.ext
    change 2*(trim231 s 0).val = s.val
    linarith
  rw [Path.trans_apply]
  split
  · rename_i h
    have e : s = 1 := Subtype.ext (show s.val = 1 by linarith [s.property.2])
    rw [show q s = o by rw [e,q.target]]
    refine (congrArg p ?_).trans p.target
    apply Subtype.ext
    change 2*(trim231 s 1).val = 1
    linarith [s.property.2]
  rw [Path.symm_apply]
  apply congrArg q
  apply Subtype.ext
  change 1-(2*(trim231 s 1).val-1) = s.val
  linarith

section Normalize
variable [SimplyConnectedSpace X] (o : X)

def route231 (x : X) : Path x o := by
  classical
  exact if h : x = o then (Path.refl o).cast h rfl else PathConnectedSpace.somePath x o

theorem selectedV7231Route (t : I) : route231 o o t = o := by
  unfold route231
  rw [dif_pos rfl]
  rfl

def edge231 (s : Sim231 X 1) : Path (s (V₁ 0)) (s (V₁ 1)) where
  toFun t := s (stdSimplexHomeomorphUnitInterval.symm t)
  continuous_toFun := s.continuous.comp stdSimplexHomeomorphUnitInterval.symm.continuous
  source' := by rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
  target' := by rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]

def goodEdge231 (s : Sim231 X 1) (F : C(Cylinder231 1,X)) :=
  (∀ p, F (0,p) = s p) ∧ (∀ p, F (1,p) = o) ∧
  ∀ (t : I) (i : Fin 2), F (t,V₁ i) = route231 o (s (V₁ i)) (last231 t)

theorem selectedV7231Edge (s : Sim231 X 1) : ∃ F, goodEdge231 o s F ∧
    (s = ContinuousMap.const _ o → ∀ z, F z = o) := by
  by_cases e : s = ContinuousMap.const _ o
  · subst s
    exact ⟨ContinuousMap.const _ o,⟨fun _ => rfl,fun _ => rfl,
      fun t _ => (selectedV7231Route o (last231 t)).symm⟩,fun _ _ => rfl⟩
  let p := route231 o (s (V₁ 0))
  let q := route231 o (s (V₁ 1))
  obtain ⟨H⟩ := SimplyConnectedSpace.paths_homotopic (edge231 s) (p.trans q.symm)
  let F : C(Cylinder231 1,X) := ⟨fun z =>
    H (first231 z.1,trim231 (last231 z.1) (J₁ z.2)),by
      apply H.continuous.comp
      apply Continuous.prodMk
      · apply Continuous.subtype_mk
        exact (continuous_const.mul (continuous_subtype_val.comp continuous_fst)).min continuous_const
      have l : Continuous (fun z : Cylinder231 1 => (last231 z.1).val) :=
        ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const).max continuous_const
      apply Continuous.subtype_mk
      exact ((continuous_const.sub l).mul (continuous_subtype_val.comp
        (stdSimplexHomeomorphUnitInterval.continuous.comp continuous_snd))).add (l.div_const _)⟩
  refine ⟨F,⟨?_,?_,?_⟩,fun a => (e a).elim⟩
  · intro x
    have a : first231 0 = 0 := Subtype.ext (by norm_num [first231])
    have b : trim231 (last231 0) (J₁ x) = J₁ x := Subtype.ext (by norm_num [trim231,last231])
    change H (first231 0,trim231 (last231 0) (J₁ x)) = _
    rw [a,b,H.apply_zero]
    exact congrArg s (stdSimplexHomeomorphUnitInterval.symm_apply_apply x)
  · intro x
    have a : first231 1 = 1 := Subtype.ext (by norm_num [first231])
    have b : trim231 (last231 1) (J₁ x) = trim231 1 0 := Subtype.ext (by norm_num [trim231,last231])
    change H (first231 1,trim231 (last231 1) (J₁ x)) = _
    rw [a,b,H.apply_one]
    exact (selectedV7231Trim p q 1).1.trans p.target
  intro t i
  change H (first231 t,trim231 (last231 t) (J₁ (V₁ i))) = _
  by_cases a : 2*t.val ≤ 1
  · have u : last231 t = 0 := Subtype.ext (max_eq_right (sub_nonpos.mpr a))
    have k (r : I) : trim231 0 r = r := Subtype.ext (by simp [trim231])
    rw [u,k,Path.source]
    fin_cases i
    · erw [show J₁ (V₁ 0) = 0 from stdSimplexHomeomorphUnitInterval_zero,H.source]
      rfl
    erw [show J₁ (V₁ 1) = 1 from stdSimplexHomeomorphUnitInterval_one,H.target]
    rfl
  have u : first231 t = 1 := Subtype.ext (min_eq_right (le_of_not_ge a))
  rw [u,H.apply_one]
  fin_cases i
  · erw [show J₁ (V₁ 0) = 0 from stdSimplexHomeomorphUnitInterval_zero]
    exact (selectedV7231Trim p q _).1
  erw [show J₁ (V₁ 1) = 1 from stdSimplexHomeomorphUnitInterval_one]
  exact (selectedV7231Trim p q _).2

def E231 (s : Sim231 X 1) := (selectedV7231Edge o s).choose

theorem selectedV7231FillTriangle (s : Sim231 X 2) :
    ∃ H : C(Cylinder231 2,X), (∀ p, H (0,p) = s p) ∧
      ∀ i t p, H (t,face228 i p) = E231 o (face231 s i) (t,p) := by
  apply selectedV7231Extend s (fun i => E231 o (face231 s i))
  · exact fun i => (selectedV7231Edge o (face231 s i)).choose_spec.1.1
  intro i j h t p
  have e (k : Fin 2) (r : Fin 3) :
      E231 o (face231 s r) (t,face228 k p) =
      route231 o (s (face228 r (face228 k p))) (last231 t) := by
    have a : p = V₁ 0 := Subsingleton.elim _ _
    subst p
    change E231 o (face231 s r) (t,selectedV7128Face k (V₁ 0)) =
      route231 o (face231 s r (selectedV7128Face k (V₁ 0))) (last231 t)
    rw [selectedV7128Vertex]
    exact (selectedV7231Edge o (face231 s r)).choose_spec.1.2.2 _ _
  rw [e,e,selectedV7228Square i j h]

theorem selectedV7231Triangle (s : Sim231 X 2) :
    ∃ H : C(Cylinder231 2,X), (∀ p, H (0,p) = s p) ∧
      (∀ i t p, H (t,face228 i p) = E231 o (face231 s i) (t,p)) ∧
      ((∀ i, face231 s i = ContinuousMap.const _ o) → ∀ p, H (1,p) = s p) := by
  by_cases a : ∀ i, face231 s i = ContinuousMap.const _ o
  · refine ⟨⟨fun z => s z.2,s.continuous.comp continuous_snd⟩,fun _ => rfl,?_,fun _ _ => rfl⟩
    intro i t p
    exact (DFunLike.congr_fun (a i) p).trans
      ((selectedV7231Edge o (face231 s i)).choose_spec.2 (a i) (t,p)).symm
  obtain ⟨H,b,k⟩ := selectedV7231FillTriangle o s
  exact ⟨H,b,k,fun h => (a h).elim⟩

def F231 (s : Sim231 X 2) := (selectedV7231Triangle o s).choose
def normal231 (s : Sim231 X 2) : Sim231 X 2 :=
  ⟨fun p => F231 o s (1,p),(F231 o s).continuous.comp (continuous_const.prodMk continuous_id)⟩

def reduced231 (s : Sim231 X 2) := ∀ i, face231 s i = ContinuousMap.const _ o

theorem selectedV7231Reduced (s : Sim231 X 2) : reduced231 o (normal231 o s) := by
  intro i
  apply ContinuousMap.ext
  intro p
  exact ((selectedV7231Triangle o s).choose_spec.2.1 i 1 p).trans
    ((selectedV7231Edge o (face231 s i)).choose_spec.1.2.1 p)

theorem selectedV7231Tetra (s : Sim231 X 3) :
    ∃ q : Sim231 X 3, ∀ i, face231 q i = normal231 o (face231 s i) := by
  have e (i j : Fin 3) (h : i ≤ j) :
      face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  obtain ⟨H,_,r⟩ := selectedV7231Extend s (fun i => F231 o (face231 s i))
    (fun i => (selectedV7231Triangle o (face231 s i)).choose_spec.1) (by
      intro i j h t p
      unfold F231
      rw [(selectedV7231Triangle o _).choose_spec.2.1,(selectedV7231Triangle o _).choose_spec.2.1,e i j h])
  exact ⟨⟨fun p => H (1,p),H.continuous.comp (continuous_const.prodMk continuous_id)⟩,
    fun i => ContinuousMap.ext (fun p => r i 1 p)⟩

end Normalize


open KUOS.Architecture.QiC60KanV7223
local notation "J₀" => (fun k : ℕ => Fin (k+1))
local notation "M₀" => _root_.stdSimplex.map
variable {m : ℕ}

def graph231 (H : C(Cylinder231 n,X)) (f : J₀ m →o J₀ n) (g : J₀ m →o J₀ 1) :
    Sim231 X m :=
  ⟨fun z => H (J₁ (M₀ g z),M₀ f z),H.continuous.comp
    ((stdSimplexHomeomorphUnitInterval.continuous.comp (_root_.stdSimplex.continuous_map g)).prodMk
      (_root_.stdSimplex.continuous_map f))⟩

theorem selectedV7231Graph (H : C(Cylinder231 2,X)) (f : Fin 4 →o Fin 3)
    (g : Fin 4 →o Fin 2) (i : Fin 4) :
    face231 (graph231 H f g) i =
      graph231 H (f.comp (δ₀ i).toOrderHom) (g.comp (δ₀ i).toOrderHom) := by
  apply ContinuousMap.ext
  intro z
  change H (J₁ (M₀ g (M₀ (δ₀ i).toOrderHom z)),M₀ f (M₀ (δ₀ i).toOrderHom z)) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

def wall231 (H : C(Cylinder231 2,X)) (i : Fin 3) : C(Cylinder231 1,X) :=
  ⟨fun z => H (z.1,face228 i z.2),H.continuous.comp
    (continuous_fst.prodMk ((face228 i).continuous.comp continuous_snd))⟩

theorem selectedV7231Wall (H : C(Cylinder231 2,X)) (i : Fin 3)
    (f g : Fin 3 →o Fin 2) :
    graph231 (wall231 H i) f g = graph231 H ((δ₀ i).toOrderHom.comp f) g := by
  apply ContinuousMap.ext
  intro z
  change H (J₁ (M₀ g z),M₀ (δ₀ i).toOrderHom (M₀ f z)) = _
  rw [_root_.stdSimplex.map_comp_apply]
  rfl

def panel231 (H : C(Cylinder231 1,X)) :=
  basis231 (graph231 H p1_011 p1_001) - basis231 (graph231 H p1_001 p1_011)

def prism231 (H : C(Cylinder231 2,X)) :=
  basis231 (graph231 H p2_0122 p1_0001) - basis231 (graph231 H p2_0112 p1_0011) +
    basis231 (graph231 H p2_0012 p1_0111)

theorem selectedV7231Prism (H : C(Cylinder231 2,X)) :
    dThree231 X (prism231 H) =
      basis231 (graph231 H p2_012 p1_111) - basis231 (graph231 H p2_012 p1_000) +
      panel231 (wall231 H 2) + panel231 (wall231 H 0) - panel231 (wall231 H 1) := by
  simp only [prism231,dThree231,map_add,map_sub,selectedV7231Basis,selectedV7231Graph,
    panel231,selectedV7231Wall,
    show p2_0122.comp (δ₀ (3 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₀ (3 : Fin 4)).toOrderHom = p1_000 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (δ₀ (1 : Fin 4)).toOrderHom = p2_022 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₀ (1 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (δ₀ (0 : Fin 4)).toOrderHom = p2_122 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₀ (0 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0122.comp (δ₀ (2 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0001.comp (δ₀ (2 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₀ (3 : Fin 4)).toOrderHom = p2_011 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₀ (3 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₀ (1 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₀ (1 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₀ (0 : Fin 4)).toOrderHom = p2_112 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₀ (0 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0112.comp (δ₀ (2 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0011.comp (δ₀ (2 : Fin 4)).toOrderHom = p1_001 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₀ (3 : Fin 4)).toOrderHom = p2_001 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₀ (3 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₀ (1 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₀ (1 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₀ (0 : Fin 4)).toOrderHom = p2_012 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₀ (0 : Fin 4)).toOrderHom = p1_111 by ext j; fin_cases j <;> rfl,
    show p2_0012.comp (δ₀ (2 : Fin 4)).toOrderHom = p2_002 by ext j; fin_cases j <;> rfl,
    show p1_0111.comp (δ₀ (2 : Fin 4)).toOrderHom = p1_011 by ext j; fin_cases j <;> rfl,
    show (δ₀ (0 : Fin 3)).toOrderHom.comp p1_011 = p2_122 by ext j; fin_cases j <;> rfl,
    show (δ₀ (0 : Fin 3)).toOrderHom.comp p1_001 = p2_112 by ext j; fin_cases j <;> rfl,
    show (δ₀ (1 : Fin 3)).toOrderHom.comp p1_011 = p2_022 by ext j; fin_cases j <;> rfl,
    show (δ₀ (1 : Fin 3)).toOrderHom.comp p1_001 = p2_002 by ext j; fin_cases j <;> rfl,
    show (δ₀ (2 : Fin 3)).toOrderHom.comp p1_011 = p2_011 by ext j; fin_cases j <;> rfl,
    show (δ₀ (2 : Fin 3)).toOrderHom.comp p1_001 = p2_001 by ext j; fin_cases j <;> rfl]
  abel

theorem selectedV7231Ends (H : C(Cylinder231 2,X)) (s t : Sim231 X 2)
    (a : ∀ p, H (0,p) = s p) (b : ∀ p, H (1,p) = t p) :
    graph231 H p2_012 p1_000 = s ∧ graph231 H p2_012 p1_111 = t := by
  constructor
  · apply ContinuousMap.ext
    intro z
    change H (J₁ (M₀ (OrderHom.const (Fin 3) (0 : Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero,a]
  apply ContinuousMap.ext
  intro z
  change H (J₁ (M₀ (OrderHom.const (Fin 3) (1 : Fin 2)) z),M₀ id z) = _
  rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one,b]

section NormalChains
variable [SimplyConnectedSpace X] (o : X)
def normChain231 : Ch231 X 2 →+ Ch231 X 2 := extend231 (fun s => basis231 (normal231 o s))
def sweep231 : Ch231 X 2 →+ Ch231 X 3 := extend231 (fun s => prism231 (F231 o s))
def sides231 : Ch231 X 1 →+ Ch231 X 2 := extend231 (fun s => panel231 (E231 o s))

theorem selectedV7231Chain (c : Ch231 X 2) :
    dThree231 X (sweep231 o c) = normChain231 o c - c + sides231 o (dTwo231 X c) := by
  have e : (dThree231 X).comp (sweep231 o) =
      normChain231 o - AddMonoidHom.id _ + (sides231 o).comp (dTwo231 X) := by
    apply selectedV7231Ext
    intro s
    obtain ⟨a,b⟩ := selectedV7231Ends (F231 o s) s (normal231 o s)
      (selectedV7231Triangle o s).choose_spec.1 (fun _ => rfl)
    have w (i : Fin 3) : wall231 (F231 o s) i = E231 o (face231 s i) :=
      ContinuousMap.ext (fun p => (selectedV7231Triangle o s).choose_spec.2.1 i p.1 p.2)
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.add_apply,AddMonoidHom.sub_apply,
      AddMonoidHom.id_apply,sweep231,normChain231,dTwo231,sides231,selectedV7231Basis,
      selectedV7231Prism,a,b,w,map_add,map_sub]
    abel
  exact DFunLike.congr_fun e c

theorem selectedV7231Normalize (c : Z231 X) :
    normChain231 o c.val - c.val ∈ (dThree231 X).range :=
  ⟨sweep231 o c.val,by rw [selectedV7231Chain,show dTwo231 X c.val = 0 from c.property,map_zero,add_zero]⟩

end NormalChains


section Presentation
variable (o : X)
abbrev Red231 := {s : Sim231 X 2 // reduced231 o s}
def zeroRed231 : Red231 o := ⟨ContinuousMap.const _ o,fun _ => rfl⟩

def cell231 (s : Red231 o) : Z231 X :=
  ⟨basis231 s.val - basis231 (zeroRed231 o).val,by
    change dTwo231 X _ = 0
    rw [map_sub,dTwo231,selectedV7231Basis,selectedV7231Basis,
      s.property 2,s.property 0,s.property 1]
    exact sub_self _⟩

def sphere231 (s : Red231 o) : H231 X := QuotientAddGroup.mk (cell231 o s)

variable {G : Type} [AddCommGroup G]
def relations231 (w : Red231 o → G) : Prop :=
  w (zeroRed231 o) = 0 ∧ ∀ (q : Sim231 X 3) (a : ∀ i, reduced231 o (face231 q i)),
    w ⟨face231 q 0,a 0⟩ + w ⟨face231 q 2,a 2⟩ = w ⟨face231 q 3,a 3⟩ + w ⟨face231 q 1,a 1⟩

theorem selectedV7231Relations : relations231 o (sphere231 o) := by
  constructor
  · have e : cell231 o (zeroRed231 o) = 0 := Subtype.ext (sub_self _)
    rw [sphere231,e]
    rfl
  intro q a
  let r (i : Fin 4) : Red231 o := ⟨face231 q i,a i⟩
  change QuotientAddGroup.mk (cell231 o (r 0) + cell231 o (r 2)) =
    (QuotientAddGroup.mk (cell231 o (r 3) + cell231 o (r 1)) : H231 X)
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨basis231 q,?_⟩
  change dThree231 X (basis231 q) =
    ((cell231 o (r 0)).val + (cell231 o (r 2)).val) -
      ((cell231 o (r 3)).val + (cell231 o (r 1)).val)
  rw [dThree231,selectedV7231Basis]
  dsimp only [cell231,r]
  abel

variable [SimplyConnectedSpace X]
def red231 (s : Sim231 X 2) : Red231 o := ⟨normal231 o s,selectedV7231Reduced o s⟩

theorem selectedV7231Fix (s : Red231 o) : red231 o s.val = s :=
  Subtype.ext (ContinuousMap.ext ((selectedV7231Triangle o s.val).choose_spec.2.2 s.property))

def eval231 (w : Red231 o → G) : Ch231 X 2 →+ G := extend231 fun s => w (red231 o s)

theorem selectedV7231Closed (w : Red231 o → G) (h : relations231 o w) :
    (eval231 o w).comp (dThree231 X) = 0 := by
  apply selectedV7231Ext
  intro s
  obtain ⟨q,e⟩ := selectedV7231Tetra o s
  have a (i : Fin 4) : reduced231 o (face231 q i) := by
    rw [e]
    exact selectedV7231Reduced o _
  have f (i : Fin 4) : red231 o (face231 s i) = ⟨face231 q i,a i⟩ :=
    Subtype.ext (e i).symm
  simp only [AddMonoidHom.comp_apply,dThree231,selectedV7231Basis,eval231,
    map_sub,map_add,f,AddMonoidHom.zero_apply]
  exact sub_eq_zero.mpr (h.2 q a)

def descend231 (w : Red231 o → G) (h : relations231 o w) : H231 X →+ G :=
  QuotientAddGroup.lift (B231 X) ((eval231 o w).comp (Z231 X).subtype) (by
    intro c hc
    obtain ⟨u,hu⟩ := hc
    change dThree231 X u = c.val at hu
    change eval231 o w c.val = 0
    rw [← hu]
    exact DFunLike.congr_fun (selectedV7231Closed o w h) u)

theorem selectedV7231Read (w : Red231 o → G) (h : relations231 o w) (s : Red231 o) :
    descend231 o w h (sphere231 o s) = w s := by
  change eval231 o w (basis231 s.val - basis231 (zeroRed231 o).val) = _
  rw [map_sub,eval231,selectedV7231Basis,selectedV7231Basis,
    selectedV7231Fix,selectedV7231Fix,h.1,sub_zero]

def total231 (X : TopCat.{0}) (n : ℕ) : Ch231 X n →+ ℤ := extend231 fun _ => 1

omit [SimplyConnectedSpace X] in
theorem selectedV7231Total (c : Z231 X) : total231 X 2 c.val = 0 := by
  have e : total231 X 2 = (total231 X 1).comp (dTwo231 X) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,dTwo231,total231,selectedV7231Basis,map_sub,map_add]
    abel
  rw [e,AddMonoidHom.comp_apply,show dTwo231 X c.val = 0 from c.property,map_zero]

def word231 : Ch231 X 2 →+ Z231 X := eval231 o (cell231 o)

theorem selectedV7231Word (c : Z231 X) :
    (QuotientAddGroup.mk (word231 o c.val) : H231 X) = QuotientAddGroup.mk c := by
  let b := basis231 (zeroRed231 o).val
  let k : ℤ →+ Ch231 X 2 := {
    toFun := fun n => n • b
    map_zero' := zero_zsmul _
    map_add' := fun _ _ => by rw [add_zsmul] }
  have e : (Z231 X).subtype.comp (word231 o) =
      normChain231 o - k.comp (total231 X 2) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,word231,eval231,
      normChain231,total231,selectedV7231Basis]
    rw [show k 1 = b from one_zsmul _]
    rfl
  have a : (word231 o c.val).val = normChain231 o c.val := by
    have r := DFunLike.congr_fun e c.val
    rw [AddMonoidHom.sub_apply,AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,
      selectedV7231Total,map_zero,sub_zero] at r
    exact r
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  change (word231 o c.val).val - c.val ∈ (dThree231 X).range
  rw [a]
  exact selectedV7231Normalize o c

theorem selectedV7231Unique (f g : H231 X →+ G)
    (a : ∀ s, f (sphere231 o s) = g (sphere231 o s)) : f = g := by
  let k := (QuotientAddGroup.mk' (B231 X)).comp (word231 o)
  have e : f.comp k = g.comp k := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,k,word231,eval231,selectedV7231Basis]
    exact a _
  apply AddMonoidHom.ext
  intro z
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (B231 X) z
  change f (QuotientAddGroup.mk c) = g (QuotientAddGroup.mk c)
  rw [← selectedV7231Word o c]
  exact DFunLike.congr_fun e c.val

def presentation231 (G : Type) [AddCommGroup G] :
    (H231 X →+ G) ≃ {w : Red231 o → G // relations231 o w} where
  toFun f := ⟨fun s => f (sphere231 o s),by
    constructor
    · change f (sphere231 o (zeroRed231 o)) = 0
      rw [(selectedV7231Relations o).1,map_zero]
    intro q a
    exact (map_add f _ _).symm.trans ((congrArg f ((selectedV7231Relations o).2 q a)).trans (map_add f _ _))⟩
  invFun w := descend231 o w.val w.property
  left_inv f := selectedV7231Unique o _ _ (fun s => selectedV7231Read o _ _ s)
  right_inv w := Subtype.ext (funext (selectedV7231Read o w.val w.property))

end Presentation

section Based
variable {x : (TopCat.toSSet.obj X) _⦋0⦌}
local notation "pt₁" => TopCat.toSSetObj₀Equiv


def based231 (f : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x) : Red231 (pt₁ x) :=
  ⟨selectedV7128Eval f.map,fun i => ContinuousMap.ext (selectedV7128Boundary f i)⟩

def paired231 (f : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x) : Additive (HomotopyGroup.Pi 2 X (pt₁ x)) × functor231.obj X :=
  (selectedV7128Two f, comparison231 X (sphere231 (pt₁ x) (based231 f)))

theorem selectedV7231Product (f g k : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x)
    (h : Nonempty (SSet.PtSimplex.MulStruct f g k 1)) :
    paired231 k = paired231 f + paired231 g := by
  refine Prod.ext (selectedV7128MulTwo f g k h) ?_
  change comparison231 X (sphere231 (pt₁ x) (based231 k)) =
    comparison231 X (sphere231 (pt₁ x) (based231 f)) +
    comparison231 X (sphere231 (pt₁ x) (based231 g))
  rw [← map_add]
  apply congrArg (comparison231 X)
  obtain ⟨w⟩ := h
  let t := selectedV7128Eval w.map
  let r : Fin 4 → Red231 (pt₁ x) :=
    ![zeroRed231 (pt₁ x),based231 g,based231 k,based231 f]
  have e (i : Fin 4) : face231 t i = (r i).val := by
    apply ContinuousMap.ext
    intro y
    change selectedV7128Eval w.map (selectedV7128Face i y) = _
    rw [selectedV7128Restrict]
    fin_cases i
    · erw [show SSet.stdSimplex.δ 0 ≫ w.map = SSet.const x from w.δ_map_of_lt 0 (by decide)]
      exact selectedV7128Const _
    · erw [show SSet.stdSimplex.δ 1 ≫ w.map = g.map from w.δ_castSucc_castSucc_map]
      rfl
    · erw [show SSet.stdSimplex.δ 2 ≫ w.map = k.map from w.δ_succ_castSucc_map]
      rfl
    erw [show SSet.stdSimplex.δ 3 ≫ w.map = f.map from w.δ_succ_succ_map]
    rfl
  have a (i : Fin 4) : reduced231 (pt₁ x) (face231 t i) := by
    rw [e]
    exact (r i).property
  have b (i : Fin 4) : (⟨face231 t i,a i⟩ : Red231 (pt₁ x)) = r i := Subtype.ext (e i)
  have d := (selectedV7231Relations (pt₁ x)).2 t a
  rw [b,b,b,b,show r 0 = zeroRed231 (pt₁ x) from rfl,
    (selectedV7231Relations (pt₁ x)).1,zero_add] at d
  exact d

end Based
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
#print axioms selectedV7231Trim
#print axioms selectedV7231Route
#print axioms selectedV7231Edge
#print axioms selectedV7231FillTriangle
#print axioms selectedV7231Triangle
#print axioms selectedV7231Reduced
#print axioms selectedV7231Tetra
#print axioms selectedV7231Graph
#print axioms selectedV7231Wall
#print axioms selectedV7231Prism
#print axioms selectedV7231Ends
#print axioms selectedV7231Chain
#print axioms selectedV7231Normalize
#print axioms selectedV7231Relations
#print axioms selectedV7231Fix
#print axioms selectedV7231Closed
#print axioms selectedV7231Read
#print axioms selectedV7231Total
#print axioms selectedV7231Word
#print axioms selectedV7231Unique
#print axioms selectedV7231Product
end
end KUOS.Architecture.QiC60KanV7231
