import KUOS.Architecture.QiC60KanV7_257

/-! Small labelled singular charts and sign coinvariants.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7258
open KUOS.Architecture.QiC60KanV7257
open KUOS.Architecture.QiC60KanV7256
open KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7227
open CategoryTheory
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

open KUOS.Architecture.QiC60KanV7243 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7238 KUOS.Architecture.QiC60KanV7230
local notation "U" => target231
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}

section Charts
variable {J : Type} (V : J → Set U) (k : ℤ)
abbrev Fits258 (m : ℕ) := {s : Sim231 U m // fits256 V s}
abbrev Tables258 := ∀ m, Fits258 V m → Test248 Bool (Index249 m)
def cut258 : charts250 k →+ Tables258 V where
  toFun f m s := f.val m s.val
  map_zero' := rfl
  map_add' _ _ := rfl
abbrev Small258 := (cut258 V k).range
def res258 := (cut258 V k).rangeRestrict
def rep258 (f : Small258 V k) := f.property.choose
theorem selectedV7258Rep (f : Small258 V k) : res258 V k (rep258 V k f) = f :=
  Subtype.ext f.property.choose_spec

def level258 (i : ℤ) : AddSubgroup (Small258 V k) where
  carrier := {f | ∀ m (s : Fits258 V m) (p : ℕ), (p : ℤ) < i →
    inside248 (skeleton248 p) (f.val m s)}
  zero_mem' := by intro m s p h l a; rfl
  add_mem' := by
    intro f g a b m s p h l t
    change f.val m s l + g.val m s l = 0
    rw [a m s p h l t,b m s p h l t,add_zero]
  neg_mem' := by
    intro f a m s p h l t
    change -f.val m s l = 0
    rw [a m s p h l t,neg_zero]

def delta258 : Small258 V k →+ Small258 V k where
  toFun f := ⟨fun m s => faces248 (f.val m s),by
    obtain ⟨g,e⟩ := f.property
    exact ⟨(tower250 k).delta g,by rw [← e]; rfl⟩⟩
  map_zero' := congrArg (res258 V k) (map_zero (tower250 k).delta)
  map_add' := by
    intro f g
    rw [← selectedV7258Rep V k f,← selectedV7258Rep V k g,← map_add]
    exact congrArg (res258 V k) (map_add (tower250 k).delta _ _)

def tower258 : Tower245 (Small258 V k) where
  level := level258 V k
  lower := by intro i j e f h m s p a; exact h m s p (lt_of_lt_of_le a e)
  delta := delta258 V k
  square := by
    intro f
    rw [← selectedV7258Rep V k f]
    exact congrArg (res258 V k) ((tower250 k).square _)
  preserves := by
    intro i x a m s p h
    exact selectedV7248FaceSupport _ (selectedV7248Skeleton p) _ (a m s p h)

def restrict258 : FilterMap245 (tower250 k) (tower258 V k) where
  f := res258 V k
  levels := fun _ _ h m s => h m s.val
  chain _ := rfl

def normalize258 : FilterMap245 (tower258 V k) (tower258 V k) where
  f := {
    toFun := fun f => ⟨fun m s => round248 (norm248 (f.val m s)),by
      obtain ⟨g,e⟩ := f.property
      exact ⟨(double250 k).f g,by rw [← e]; rfl⟩⟩
    map_zero' := congrArg (res258 V k) (map_zero (double250 k).f)
    map_add' := by
      intro f g
      rw [← selectedV7258Rep V k f,← selectedV7258Rep V k g,← map_add]
      exact congrArg (res258 V k) (map_add (double250 k).f _ _) }
  levels := by
    intro i f a m s p h
    exact selectedV7248Cut _ (selectedV7248Skeleton p) _
      (selectedV7248Grid _ (selectedV7248Skeleton p) _
        (selectedV7248NormSupport _ (selectedV7248Skeleton p) _ (a m s p h)))
  chain := by
    intro f
    rw [← selectedV7258Rep V k f]
    exact congrArg (res258 V k) ((double250 k).chain _)

theorem selectedV7258Commute (f : charts250 k) :
    (normalize258 V k).f (res258 V k f) = res258 V k ((double250 k).f f) := rfl

def hom258 (f : Small258 V k) : Small258 V k :=
  ⟨fun m s l => hom248 (f.val m s) l +
    prism248 round248 (l.length-1) (norm248 (f.val m s)) l,by
    obtain ⟨g,e⟩ := f.property
    exact ⟨contract250 k g,by rw [← e]; rfl⟩⟩

theorem selectedV7258Contract (f : Small258 V k) :
    hom258 V k ((tower258 V k).delta f) + (tower258 V k).delta (hom258 V k f) =
      f - (normalize258 V k).f f := by
  rw [← selectedV7258Rep V k f]
  exact congrArg (res258 V k) (selectedV7250Contract k (rep258 V k f))

theorem selectedV7258Keep (i : ℤ) (f : Small258 V k) (a : f ∈ (tower258 V k).level i) :
    -hom258 V k f ∈ (tower258 V k).level i := by
  apply AddSubgroup.neg_mem
  intro m s p h l t
  change hom248 (f.val m s) l + prism248 round248 (l.length-1) (norm248 (f.val m s)) l = 0
  rw [hom248,selectedV7248NormPrism _ _ (selectedV7248Skeleton p) _ (a m s p h) l t,
      selectedV7248PrismSupport _ _ (selectedV7248Skeleton p) _
        (selectedV7248NormSupport _ (selectedV7248Skeleton p) _ (a m s p h)) l t,zero_add]

abbrev compare258 := project250 (normalize258 V k)
abbrev back258 := include250 (normalize258 V k)
theorem selectedV7258Lift (x : (normalize258 V k).f.range) :
    (compare258 V k).f ((back258 V k).f x) = x := by
  obtain ⟨y,e⟩ := x.property
  apply Subtype.ext
  change (normalize258 V k).f x.val = x.val
  rw [← e,← selectedV7258Rep V k y]
  exact congrArg (res258 V k) (selectedV7250DoubleIdem k (rep258 V k y))

theorem selectedV7258Layer (i : ℤ) : layer249 (compare258 V k) (back258 V k) i := by
  refine ⟨fun f => -hom258 V k f,selectedV7258Keep V k i,selectedV7258Keep V k (i+1),?_⟩
  intro f _
  change (normalize258 V k).f f - f - (tower258 V k).delta (-hom258 V k f) -
    -hom258 V k ((tower258 V k).delta f) ∈ _
  rw [map_neg,eq_sub_iff_add_eq.mpr (selectedV7258Contract V k f)]
  convert ((tower258 V k).level (i+1)).zero_mem using 1
  abel

theorem selectedV7258Kernel (i : ℤ) : fill253 (compare258 V k) i :=
  selectedV7253Kernel _ _ i (selectedV7258Lift V k) (selectedV7258Layer V k i)

theorem selectedV7258Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower258 V k) r i ≃+ Page245 (image250 (normalize258 V k)) r i,
      (∀ i x, e i x = pageMap245 (compare258 V k) r i x) ∧
      ∀ i x, pageD245 (image250 (normalize258 V k)) r i (e i x) =
        e (i+r+1) (pageD245 (tower258 V k) r i x) := by
  apply selectedV7253Pages
  intro i
  apply selectedV7253Local
  · intro y hy
    refine ⟨_,(back258 V k).levels _ _ hy,?_⟩
    rw [selectedV7258Lift,sub_self]
    exact AddSubgroup.zero_mem _
  exact selectedV7258Kernel V k i
end Charts

section Local
abbrev Co258 (m : ℕ) := Tw233 m →+ ℤ
def d258 (m : ℕ) : Tw233 (m+1) →+ Tw233 m :=
  descend233 (boundary236 U m) (AddMonoidHom.ext fun x => selectedV7243Swap x)

theorem selectedV7258D (x : C233 (n+1)) :
    d258 n (proj233 (n+1) x) = proj233 n (boundary236 U n x) := rfl

theorem selectedV7258Complex (x : Tw233 (n+2)) : d258 n (d258 (n+1) x) = 0 := by
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 (n+2)) x
  change d258 n (d258 (n+1) (proj233 (n+2) c)) = 0
  rw [selectedV7258D,selectedV7258D,selectedV7236Complex,map_zero]

def descend258 (F : minus247 n) : Co258 n :=
  QuotientAddGroup.lift (rel233 n) F.val (by
    rintro _ ⟨x,rfl⟩
    exact F.property x)

def dual258 (m : ℕ) : Co258 m ≃+ minus247 m where
  toFun F := ⟨F.comp (proj233 m),by
    intro x
    change F (proj233 m (x + swap233 m x)) = 0
    rw [map_add,selectedV7233Relation,add_neg_cancel,map_zero]⟩
  invFun := descend258
  left_inv F := by
    apply AddMonoidHom.ext
    intro y
    obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 m) y
    rfl
  right_inv _ := rfl
  map_add' _ _ := rfl

theorem selectedV7258Dual (F : Co258 n) :
    (dual258 (n+1) (F.comp (d258 n))).val = del242 (dual258 n F).val := rfl

def cycles258 (m : ℕ) : AddSubgroup (Co258 m) where
  carrier := {F | ∀ y, F (d258 m y) = 0}
  zero_mem' := fun _ => rfl
  add_mem' := by intro F G a b y; rw [AddMonoidHom.add_apply,a,b,add_zero]
  neg_mem' := by intro F a y; rw [AddMonoidHom.neg_apply,a,neg_zero]

def coc258 (m : ℕ) : cycles258 m ≃+ signed247 m where
  toFun F := ⟨(dual258 m F.val).val,fun x => F.property (proj233 (m+1) x),
    (dual258 m F.val).property⟩
  invFun W := ⟨descend258 ⟨W.val,W.property.2⟩,by
    intro y
    obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 (m+1)) y
    exact W.property.1 x⟩
  left_inv F := Subtype.ext ((dual258 m).symm_apply_apply F.val)
  right_inv _ := rfl
  map_add' _ _ := rfl

def cob258 (m : ℕ) : Co258 m →+ cycles258 (m+1) where
  toFun F := ⟨F.comp (d258 m),fun y => by
    rw [AddMonoidHom.comp_apply,selectedV7258Complex,map_zero]⟩
  map_zero' := rfl
  map_add' _ _ := rfl

abbrev Sign258 (m : ℕ) := cycles258 (m+1) ⧸ (cob258 m).range
def forward258 (m : ℕ) := (cls247 m).comp (coc258 (m+1)).toAddMonoidHom

theorem selectedV7258Exact (m : ℕ) :
    (forward258 m).ker = (cob258 m).range := by
  ext F
  rw [AddMonoidHom.mem_ker]
  change cls247 m (coc258 (m+1) F) = 0 ↔ _
  rw [selectedV7247Exact]
  constructor
  · rintro ⟨Q,h⟩
    refine ⟨descend258 Q,?_⟩
    apply (coc258 (m+1)).injective
    apply Subtype.ext
    exact AddMonoidHom.ext fun x => (h x).symm
  rintro ⟨Q,rfl⟩
  exact ⟨dual258 m Q,fun _ => rfl⟩

def localIso258 (m : ℕ) : Sign258 m ≃+ Twist247 m :=
  AddEquiv.ofBijective (QuotientAddGroup.lift (cob258 m).range (forward258 m)
    (selectedV7258Exact m).ge) (by
      constructor
      · intro x y h
        obtain ⟨a,rfl⟩ := QuotientAddGroup.mk'_surjective (cob258 m).range x
        obtain ⟨b,rfl⟩ := QuotientAddGroup.mk'_surjective (cob258 m).range y
        change forward258 m a = forward258 m b at h
        rw [← sub_eq_zero,← map_sub]
        apply (QuotientAddGroup.eq_zero_iff _).mpr
        rw [← selectedV7258Exact,AddMonoidHom.mem_ker,map_sub,h,sub_self]
      intro y
      obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 m) y
      exact ⟨QuotientAddGroup.mk' (cob258 m).range ((coc258 (m+1)).symm W),rfl⟩)

theorem selectedV7258Local (F : cycles258 (n+1)) :
    localIso258 n (QuotientAddGroup.mk' (cob258 n).range F) =
      cls247 n (coc258 (n+1) F) := rfl

theorem selectedV7258Zero (F : cycles258 0) : F = 0 := by
  apply (coc258 0).injective
  rw [map_zero,selectedV7247Zero (coc258 0 F)]

def signedAtom258 (F : cycles258 n) := Atom251.twist (coc258 n F)
theorem selectedV7258Value (F : cycles258 n) (x : Sim231 U n) :
    eval251 x (ix242 n) (signedAtom258 F) = F.val (proj233 n (basis231 x)) :=
  selectedV7242Id (coc258 n F).val x

theorem selectedV7258Transport (F : cycles258 n) (x y : Sim231 U n)
    (e : down230.comp x = down230.comp y) :
    F.val (proj233 n (basis231 x)) = F.val (proj233 n (basis231 y)) ∨
    F.val (proj233 n (basis231 x)) = -F.val (proj233 n (basis231 y)) := by
  rcases selectedV7238Sheet x y e with h|h
  · exact Or.inl (by rw [h])
  right
  have t := congrArg F.val (selectedV7233Relation n (basis231 y))
  rw [swap233,selectedV7231Basis,map_neg] at t
  rw [h]
  exact t

theorem selectedV7258Cup {p q : ℕ} (F : cycles258 p) (G : cycles258 q)
    (s : Sim231 U n) (x : ℕ → Index249 n) :
    eval251 s x (mul251 (signedAtom258 F) (signedAtom258 G)) =
      F.val (proj233 p (basis231 (pack242 s (fun i : Fin (p+1) => x i.val)))) *
      G.val (proj233 q (basis231 (pack242 s (fun i : Fin (q+1) => x (p+i.val))))) :=
  selectedV7251AW _ _ _ _
end Local

section Direct
variable {J : Type} (V : J → Set U) (k : ℤ)
def sample258 (f : Small258 V k) (b : Labels252) : Small257 V :=
  fun m => (extend231 (X := U) (fun s : Sim231 U m =>
    singular251 k (rep258 V k f) m s b)).comp (smallCh256 V m).subtype

def basis258 (s : Fits258 V n) : smallCh256 V n :=
  ⟨basis231 s.val,AddSubgroup.subset_closure ⟨s.val,s.property,rfl⟩⟩

theorem selectedV7258Sample (f : Small258 V k) (s : Fits258 V n) (b : Labels252) :
    sample258 V k f b n (basis258 V s) = f.val n s (sample250 n b) := by
  change extend231 (X := U) (fun t : Sim231 U n =>
    singular251 k (rep258 V k f) n t b) (basis231 s.val) = _
  rw [selectedV7231Basis]
  exact congrArg (fun g : Small258 V k => g.val n s (sample250 n b)) (selectedV7258Rep V k f)

theorem selectedV7258Pack {m : ℕ} (s : Fits258 V n) (θ : Index249 m → Index249 n) :
    fits256 V (pack242 s.val θ) := by
  obtain ⟨j,h⟩ := s.property
  refine ⟨j,?_⟩
  rintro _ ⟨t,rfl⟩
  exact h ⟨_root_.stdSimplex.map θ t,rfl⟩

theorem selectedV7258Recover (f : Small258 V k) (s : Fits258 V n)
    (x : ℕ → Bool × Index249 n) (m : ℕ) :
    f.val n s (trace249 (m+1) x) =
      sample258 V k f (fun i => (x i).1) m (basis258 V
        ⟨pack242 s.val (fun j => (x j.val).2),selectedV7258Pack V s _⟩) := by
  rw [selectedV7258Sample]
  obtain ⟨g,e⟩ := f.property
  rw [← e]
  exact selectedV7251Pullback k g s.val x m

theorem selectedV7258Inject : Function.Injective (sample258 V k) := by
  intro f g h
  apply Subtype.ext
  funext n s l
  cases l with
  | nil =>
    obtain ⟨u,e⟩ := f.property
    obtain ⟨v,d⟩ := g.property
    rw [← e,← d]
    exact (u.property.2 _ _).trans (v.property.2 _ _).symm
  | cons a l =>
    have e : trace249 (l.length+1) (read249 a (a::l)) = a::l := selectedV7251List a (a::l)
    rw [← e,selectedV7258Recover,selectedV7258Recover,h]

theorem selectedV7258Boundary (f : Small258 V k) (s : Fits258 V (n+1)) (b : Labels252) :
    sample258 V k ((tower258 V k).delta f) b (n+1) (basis258 V s) =
      alt242 (n+2) (fun i => sample258 V k f (b ∘ skip242 i) n (basis258 V
        ⟨pack242 s.val (fun j : Index249 n => ix242 (n+1) (skip242 i j.val)),
          selectedV7258Pack V s _⟩)) := by
  simp only [selectedV7258Sample]
  rw [← selectedV7258Rep V k f]
  let g := rep258 V k f
  have h := selectedV7251Boundary k (compare251 k g) s.val b
  change (compare251 k ((tower250 k).delta ((compare251 k).symm (compare251 k g)))).val _ _ _ = _ at h
  rw [AddEquiv.symm_apply_apply] at h
  exact h
end Direct

section Mixed
abbrev Block258 (k : ℕ) :=
  (H245 (4*k) × H245 (4*k+2)) × Sign258 (4*k) × Sign258 (4*k+1)
def block258 (k : ℕ) : Block258 k ≃+ Block248 k :=
  (AddEquiv.refl _).prodCongr ((localIso258 (4*k)).prodCongr (localIso258 (4*k+1)))
def Mixed258 := DirectSum ℕ Block258
instance : AddCommGroup Mixed258 := inferInstanceAs (AddCommGroup (DirectSum ℕ Block258))
def at258 (k : ℕ) : Block258 k →+ Mixed258 := DirectSum.of Block258 k
def total258 : Mixed258 →+ Geo257 :=
  DirectSum.toAddMonoid fun k => (place257 k).comp (block258 k).toAddMonoidHom
def backTotal258 : Geo257 →+ Mixed258 :=
  DirectSum.toAddMonoid fun k => (at258 k).comp (block258 k).symm.toAddMonoidHom
theorem selectedV7258Block (k : ℕ) (z : Block258 k) :
    total258 (at258 k z) = place257 k (block258 k z) :=
  DirectSum.toAddMonoid_of (fun i => (place257 i).comp (block258 i).toAddMonoidHom) k z
theorem selectedV7258Back (k : ℕ) (z : Block248 k) :
    backTotal258 (place257 k z) = at258 k ((block258 k).symm z) :=
  DirectSum.toAddMonoid_of (fun i => (at258 i).comp (block258 i).symm.toAddMonoidHom) k z

def sumIso258 : Mixed258 ≃+ Geo257 where
  toFun := total258
  invFun := backTotal258
  map_add' := map_add total258
  left_inv := by
    intro x
    refine DirectSum.induction_on (motive := fun y : DirectSum ℕ Block258 =>
      backTotal258 (total258 y) = y) x ?_ ?_ ?_
    · change backTotal258 (total258 0) = 0
      rw [map_zero,map_zero]
    · intro k z
      change backTotal258 (total258 (at258 k z)) = at258 k z
      rw [selectedV7258Block,selectedV7258Back,AddEquiv.symm_apply_apply]
    have add (u v : Mixed258) (a : backTotal258 (total258 u) = u)
        (b : backTotal258 (total258 v) = v) : backTotal258 (total258 (u+v)) = u+v := by
      rw [map_add,map_add,a,b]
    exact add
  right_inv := by
    intro x
    refine DirectSum.induction_on (motive := fun y : DirectSum ℕ Block248 =>
      total258 (backTotal258 y) = y) x ?_ ?_ ?_
    · change total258 (backTotal258 0) = 0
      rw [map_zero,map_zero]
    · intro k z
      change total258 (backTotal258 (place257 k z)) = place257 k z
      rw [selectedV7258Back,selectedV7258Block,AddEquiv.apply_symm_apply]
    have add (u v : Geo257) (a : total258 (backTotal258 u) = u)
        (b : total258 (backTotal258 v) = v) : total258 (backTotal258 (u+v)) = u+v := by
      rw [map_add,map_add,a,b]
    exact add

def unit258 := sumIso258.symm 1
def cup258 (x y : Mixed258) := sumIso258.symm (sumIso258 x * sumIso258 y)
theorem selectedV7258Unit : sumIso258 unit258 = 1 := sumIso258.apply_symm_apply _
theorem selectedV7258Product (x y : Mixed258) :
    sumIso258 (cup258 x y) = sumIso258 x * sumIso258 y := sumIso258.apply_symm_apply _

instance : CommRing Mixed258 where
  one := unit258
  mul := cup258
  one_mul x := by
    change cup258 (unit258) x = x
    apply sumIso258.injective
    rw [selectedV7258Product,selectedV7258Unit,one_mul]
  mul_one x := by
    change cup258 x (unit258) = x
    apply sumIso258.injective
    rw [selectedV7258Product,selectedV7258Unit,mul_one]
  mul_assoc x y z := by
    change cup258 (cup258 x y) z = cup258 x (cup258 y z)
    apply sumIso258.injective
    simp only [selectedV7258Product,mul_assoc]
  mul_comm x y := by
    change cup258 x y = cup258 y x
    apply sumIso258.injective
    rw [selectedV7258Product,selectedV7258Product,mul_comm]
  zero_mul x := by
    change cup258 0 x = 0
    apply sumIso258.injective
    rw [selectedV7258Product,map_zero,zero_mul]
  mul_zero x := by
    change cup258 x 0 = 0
    apply sumIso258.injective
    rw [selectedV7258Product,map_zero,mul_zero]
  left_distrib x y z := by
    change cup258 x (y+z) = cup258 x y + cup258 x z
    apply sumIso258.injective
    simp only [selectedV7258Product,map_add,mul_add]
  right_distrib x y z := by
    change cup258 (x+y) z = cup258 x z + cup258 y z
    apply sumIso258.injective
    simp only [selectedV7258Product,map_add,add_mul]


def ring258 : Mixed258 ≃+* Geo257 where
  toFun := sumIso258
  invFun := sumIso258.symm
  left_inv := sumIso258.symm_apply_apply
  right_inv := sumIso258.apply_symm_apply
  map_add' := map_add sumIso258
  map_mul' := selectedV7258Product

def read258 (a : Atom251) := ring258.symm (read257 a)
theorem selectedV7258AW (x y : Atom251) :
    read258 (mul251 x y) = read258 x * read258 y := by
  apply ring258.injective
  rw [map_mul,read258,read258,read258,RingEquiv.apply_symm_apply,
    RingEquiv.apply_symm_apply,RingEquiv.apply_symm_apply]
  exact geometric257.prod x y

set_option synthInstance.maxHeartbeats 160000 in
theorem selectedV7258Coordinates (k : ℕ) (A : cycles258 (4*k+1)) (B' : cycles258 (4*k+2)) :
    read258 (signedAtom258 A) =
      at258 k ((0,0),QuotientAddGroup.mk' (cob258 (4*k)).range A,0) ∧
    read258 (signedAtom258 B') =
      at258 k ((0,0),0,QuotientAddGroup.mk' (cob258 (4*k+1)).range B') := by
  have e := (selectedV7257Coordinates k 0 0 (coc258 _ A) (coc258 _ B')).2.2
  constructor
  · apply ring258.injective
    rw [read258,RingEquiv.apply_symm_apply]
    change read257 _ = total258 (at258 k _)
    rw [selectedV7258Block]
    change read257 _ = place257 k ((0,0),localIso258 (4*k) _,localIso258 (4*k+1) 0)
    rw [map_zero]
    exact e.1
  apply ring258.injective
  rw [read258,RingEquiv.apply_symm_apply]
  change read257 _ = total258 (at258 k _)
  rw [selectedV7258Block]
  change read257 _ = place257 k ((0,0),localIso258 (4*k) 0,localIso258 (4*k+1) _)
  rw [map_zero]
  exact e.2

theorem selectedV7258Ring :
    ∃ φ : Mixed258 ≃+* Ring252, ∀ a, φ (read258 a) = normal252 (code251 a) := by
  obtain ⟨ψ,h⟩ := selectedV7257Ring
  refine ⟨ring258.trans ψ,fun a => ?_⟩
  change ψ (ring258 (ring258.symm (read257 a))) = _
  rw [RingEquiv.apply_symm_apply,h]
end Mixed

section Skeletal
theorem selectedV7258Face (l : List Bool) (u v : ℕ → ℝ)
    (h : ∀ i < l.length, 0 < u i → 0 < v i) :
    below248 (visible251 l u) (visible251 l v) := by
  induction l generalizing u v with
  | nil => exact .same _
  | cons a l ih =>
    have t := ih (fun i => u (i+1)) (fun i => v (i+1)) (fun i e => h (i+1) (by simpa using e))
    rw [visible251,visible251]
    by_cases e : 0 < u 0
    · rw [if_pos e,if_pos (h 0 (by simp) e)]
      exact .keep a t
    rw [if_neg e]
    split
    · exact .trans t (.drop _ _)
    exact t

def core258 (p m : ℕ) (b : Labels252) : Set (D m) := chart252 m b ⁻¹' layer252 p
theorem selectedV7258Core (p m : ℕ) (b : Labels252) (t : D m) :
    t ∈ core258 p m b ↔ skeleton248 p (visible251 (trace249 (m+1) b)
      (fun i => t.val (ix242 m i))) := by
  change skeleton248 p ((weighted251 (trace249 (m+1) b)
    (fun i => t.val (ix242 m i))).map Prod.fst) ↔ _
  rw [selectedV7251Support]

def star258 (t : D n) : Set (D n) :=
  ⋂ i : Fin (n+1), {u | 0 < t.val i → 0 < u.val i}

theorem selectedV7258Star (t : D n) : IsOpen (star258 t) ∧ t ∈ star258 t := by
  constructor
  · apply isOpen_iInter_of_finite
    intro i
    by_cases e : 0 < t.val i
    · simp only [e,true_implies]
      exact isOpen_lt continuous_const ((continuous_apply i).comp continuous_subtype_val)
    simp [e]
  exact Set.mem_iInter.mpr fun _ h => h

theorem selectedV7258Closed (p m : ℕ) (b : Labels252) : IsClosed (core258 p m b) := by
  apply isOpen_compl_iff.mp
  exact isOpen_iff_forall_mem_open.mpr (by
    intro t h
    refine ⟨star258 t,?_,(selectedV7258Star t).1,(selectedV7258Star t).2⟩
    intro u hu e
    apply h
    rw [selectedV7258Core] at e ⊢
    exact selectedV7248Skeleton p (selectedV7258Face _ _ _
      (fun i _ => Set.mem_iInter.mp hu (ix242 m i))) e)

theorem selectedV7258Skeleton (p : ℕ) : IsClosed (layer252 p) := by
  apply isOpen_compl_iff.mp
  intro m b
  exact (selectedV7258Closed p m b).isOpen_compl

def tube258 (p m : ℕ) (b : Labels252) (ε : ℝ) : Set (D m) :=
  ⋃ t ∈ core258 p m b, Metric.ball t ε

theorem selectedV7258Tube (p m : ℕ) (b : Labels252) {ε : ℝ} (h : 0 < ε) :
    IsOpen (tube258 p m b ε) ∧ core258 p m b ⊆ tube258 p m b ε := by
  exact ⟨isOpen_iUnion fun _ => isOpen_iUnion fun _ => Metric.isOpen_ball,
    fun t ht => Set.mem_iUnion.mpr ⟨t,Set.mem_iUnion.mpr ⟨ht,Metric.mem_ball_self h⟩⟩⟩

theorem selectedV7258Limit (p m : ℕ) (b : Labels252) (t : D m) :
    t ∈ core258 p m b ↔ ∀ ε : ℝ, 0 < ε → t ∈ tube258 p m b ε := by
  constructor
  · exact fun e _ h => (selectedV7258Tube p m b h).2 e
  intro e
  rw [← (selectedV7258Closed p m b).closure_eq,Metric.mem_closure_iff]
  intro ε h
  obtain ⟨u,a⟩ := Set.mem_iUnion.mp (e ε h)
  obtain ⟨g,v⟩ := Set.mem_iUnion.mp a
  exact ⟨u,g,v⟩

theorem selectedV7258Excision (p m : ℕ) (b : Labels252) {ε : ℝ} (h : 0 < ε)
    (x : Ch231 (TopCat.of (D m)) n)
    (hx : x ∈ support256 (TopCat.of (D m)) (tube258 p m b ε) n)
    (w : Ch231 (TopCat.of (D m)) (n+1))
    (hw : x - boundary236 _ n w ∈ support256 (TopCat.of (D m)) (core258 p m b)ᶜ n) :
    ∃ z ∈ support256 (TopCat.of (D m)) (tube258 p m b ε) (n+1),
      x - boundary236 _ n z ∈ support256 (TopCat.of (D m))
        ((core258 p m b)ᶜ ∩ tube258 p m b ε) n := by
  refine selectedV7257Reflect (X := TopCat.of (D m)) _ _
    (selectedV7258Closed p m b).isOpen_compl (selectedV7258Tube p m b h).1 ?_ x hx w hw
  intro t
  by_cases e : t ∈ core258 p m b
  · exact Or.inr ((selectedV7258Tube p m b h).2 e)
  exact Or.inl e
end Skeletal

section Nerve
variable {Y : Type} [TopologicalSpace Y]
theorem selectedV7258Descent (g : Cell256 → Y)
    (same : ∀ x y, path257 (word256 x) (word256 y) → g x = g y)
    (cont : ∀ m (e : Fin m → Bool), Continuous (fun t : D m => g ⟨m,e,t⟩)) :
    ∃! f : C(Real252,Y), ∀ x, f (read256 x) = g x := by
  let h : bar256 → Y := Quot.lift g (fun x y e =>
    same x y ((selectedV7257Nerve x y).mpr ((selectedV7256Identify x y).mpr e)))
  have c : Continuous h := by
    apply continuous_def.mpr
    intro s hs m e
    exact (cont m e).isOpen_preimage s hs
  let f : C(Real252,Y) := ⟨h ∘ homeo256.symm,c.comp homeo256.symm.continuous⟩
  have d (x : Cell256) : f (read256 x) = g x := by
    change h (homeo256.symm (homeo256 (Quot.mk rel256 x))) = g x
    rw [Homeomorph.symm_apply_apply]
  refine ⟨f,d,?_⟩
  intro u a
  apply ContinuousMap.ext
  intro z
  obtain ⟨w,rfl⟩ := selectedV7256Bijective.surjective z
  refine Quot.inductionOn w ?_
  intro x
  exact (a x).trans (d x).symm
end Nerve

section Grid
variable {Z : Type} [TopologicalSpace Z] {p q : ℕ}
def grid258 (a : Fin (q+1)) (x : ℕ → Tree254 Z p) (y : ℕ → Tree254 Z q)
    (i j : ℕ) := Tree254.insertAt a (x i) (y j)
variable (a : Fin (q+1)) (x : ℕ → Tree254 Z p) (y : ℕ → Tree254 Z q)
    (r s : ℕ) (h : ∀ i < r, Step255 (x i) (x (i+1)))
    (g : ∀ j < s, Step255 (y j) (y (j+1)))
include h g in
theorem selectedV7258Grid (i j : ℕ) (u : i < r) (v : j < s) :
    ∃ t : Square257 Z (p+q), t.source = grid258 a x y i j ∧
      t.left = grid258 a x y (i+1) j ∧ t.right = grid258 a x y i (j+1) ∧
      t.target = grid258 a x y (i+1) (j+1) :=
  ⟨swap257 a (h i u) (g j v),rfl,rfl,rfl,rfl⟩

include h g in
theorem selectedV7258Coherence (i j : ℕ) (u : i ≤ r) (v : j ≤ s) :
    eval254 (grid258 a x y i j) = eval254 (grid258 a x y 0 0) := by
  have left : Relation.ReflTransGen Step255 (x 0) (x i) := by
    induction i with
    | zero => exact .refl
    | succ i ih => exact .tail (ih (by omega)) (h i u)
  have right : Relation.ReflTransGen Step255 (y 0) (y j) := by
    induction j with
    | zero => exact .refl
    | succ j ih => exact .tail (ih (by omega)) (g j v)
  exact (selectedV7255Path ((selectedV7255Left a (y 0) left).trans
    (selectedV7255Right a (x i) right))).symm
end Grid

section SmallDescent
variable {J : Type} (V : J → Set U) (k : ℤ)

theorem selectedV7258Ext (F G : smallCh256 V n →+ ℤ)
    (h : ∀ s : Fits258 V n, F (basis258 V s) = G (basis258 V s)) : F = G := by
  apply AddMonoidHom.ext
  intro x
  let L := ((F-G).ker.map (smallCh256 V n).subtype)
  have e : smallCh256 V n ≤ L := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,a,rfl⟩
    refine ⟨basis258 V ⟨s,a⟩,?_,rfl⟩
    rw [AddMonoidHom.mem_ker,AddMonoidHom.sub_apply,h,sub_self]
  obtain ⟨y,hy,d⟩ := e x.property
  have t : y = x := Subtype.ext d
  subst y
  exact sub_eq_zero.mp (AddMonoidHom.mem_ker.mp hy)

theorem selectedV7258Assemble (L : Labels252 → Small257 V)
    (stable : ∀ m (s : Sim231 U m), fits256 V (deck233.hom.comp s) ↔ fits256 V s)
    (trace : ∀ m (s : Fits258 V m) b c, trace249 (m+1) b = trace249 (m+1) c →
      L b m (basis258 V s) = L c m (basis258 V s))
    (deck : ∀ m (s : Fits258 V m) b, L (Bool.not ∘ b) m
      (basis258 V ⟨deck233.hom.comp s.val,(stable m s.val).mpr s.property⟩) =
        k * L b m (basis258 V s)) :
    ∃! f : Small258 V k, sample258 V k f = L := by
  classical
  let F : sections251 k := ⟨fun m s b => if h : fits256 V s then
      L b m (basis258 V ⟨s,h⟩) else 0,by
    constructor
    · intro m s b c e
      by_cases a : fits256 V s
      · simp only [dif_pos a]
        exact trace m ⟨s,a⟩ b c e
      simp only [dif_neg a]
    intro m s b
    by_cases a : fits256 V s
    · simp only [dif_pos a,dif_pos ((stable m s).mpr a)]
      exact deck m ⟨s,a⟩ b
    simp only [dif_neg a,dif_neg (mt (stable m s).mp a),mul_zero]⟩
  refine ⟨res258 V k ((compare251 k).symm F),?_,?_⟩
  · funext b m
    apply selectedV7258Ext
    intro s
    rw [selectedV7258Sample]
    change (compare251 k ((compare251 k).symm F)).val m s.val b = _
    rw [AddEquiv.apply_symm_apply]
    simp only [F,dif_pos s.property]
  intro g hg
  apply selectedV7258Inject
  rw [hg]
  funext b m
  apply selectedV7258Ext
  intro s
  rw [selectedV7258Sample]
  change _ = (compare251 k ((compare251 k).symm F)).val m s.val b
  rw [AddEquiv.apply_symm_apply]
  simp only [F,dif_pos s.property]

theorem selectedV7258Filtration (i : ℤ) (f : Small258 V k) :
    f ∈ (tower258 V k).level i ↔
      ∀ m (s : Fits258 V m) b (p : ℕ), (p : ℤ) < i →
        Set.range (chart252 m b) ⊆ layer252 p → sample258 V k f b m (basis258 V s) = 0 := by
  constructor
  · intro h m s b p a e
    rw [selectedV7258Sample]
    apply h m s p a
    rw [sample250,selectedV7250MapTrace]
    exact (selectedV7252Level _ _ _).mp e
  intro h m s p a l t
  cases l with
  | nil =>
    obtain ⟨u,e⟩ := f.property
    rw [← e]
    exact u.property.2 _ _
  | cons z l =>
    have e : trace249 (l.length+1) (read249 z (z::l)) = z::l := selectedV7251List z (z::l)
    rw [← e,selectedV7258Recover]
    apply h _ _ _ p a
    rw [selectedV7252Level]
    rw [← e,selectedV7250MapTrace] at t
    exact t
end SmallDescent

theorem selectedV7258Cofinal (p m : ℕ) (b : Labels252) (W : Set (D m))
    (o : IsOpen W) (h : core258 p m b ⊆ W) :
    ∃ ε : ℝ, 0 < ε ∧ tube258 p m b ε ⊆ W := by
  let V : Bool → Set (D m) := pair257 (X := TopCat.of (D m)) (core258 p m b)ᶜ W
  have c : (Set.univ : Set (D m)) ⊆ ⋃ j, V j := by
    intro t _
    apply Set.mem_iUnion.mpr
    by_cases e : t ∈ core258 p m b
    · exact ⟨true,h e⟩
    exact ⟨false,e⟩
  have a : ∀ j, IsOpen (V j) :=
    selectedV7257Open (X := TopCat.of (D m)) _ _ (selectedV7258Closed p m b).isOpen_compl o
  obtain ⟨d,hd,g⟩ := lebesgue_number_lemma_of_metric isCompact_univ a c
  refine ⟨d,hd,?_⟩
  intro x hx
  obtain ⟨t,r⟩ := Set.mem_iUnion.mp hx
  obtain ⟨e,v⟩ := Set.mem_iUnion.mp r
  obtain ⟨j,s⟩ := g t (Set.mem_univ _)
  cases j with
  | false => exact False.elim ((show t ∉ core258 p m b from s (Metric.mem_ball_self hd)) e)
  | true => exact s v

section Naturality
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

theorem selectedV7258Stable {J : Type} (V : J → Set X₀) (m : ℕ) (s : Sim231 U m) :
    fits256 (X := U) (fun j => down230 ⁻¹' V j) (deck233.hom.comp s) ↔
      fits256 (X := U) (fun j => down230 ⁻¹' V j) s := by
  constructor
  · rintro ⟨j,h⟩
    refine ⟨j,?_⟩
    rintro _ ⟨t,rfl⟩
    exact h (show deck233.hom (s t) ∈ Set.range (deck233.hom.comp s) from ⟨t,rfl⟩)
  rintro ⟨j,h⟩
  refine ⟨j,?_⟩
  rintro _ ⟨t,rfl⟩
  exact h (show s t ∈ Set.range s from ⟨t,rfl⟩)

theorem selectedV7258Choice (F G : Co258 n)
    (h : ∀ s : Sim231 X₀ n, F (proj233 n (basis231 (pick238 s))) =
      G (proj233 n (basis231 (pick238 s)))) : F = G := by
  apply (dual258 n).injective
  apply Subtype.ext
  apply selectedV7231Ext
  intro t
  have e := h (down230.comp t)
  change F (proj233 n (basis231 t)) = G (proj233 n (basis231 t))
  rcases selectedV7238Sheet (pick238 (down230.comp t)) t (selectedV7238Pick _) with a|a
  · rwa [a] at e
  have r : proj233 n (basis231 (deck233.hom.comp t)) = -proj233 n (basis231 t) := by
    have d := selectedV7233Relation n (basis231 t)
    rwa [swap233,selectedV7231Basis] at d
  rwa [a,r,map_neg,map_neg,neg_inj] at e

theorem selectedV7258Pull (m : ℕ) (f : C(U,U))
    (e : ∀ t, f (deck233.hom t) = deck233.hom (f t)) :
    ∃! P : Tw233 m →+ Tw233 m, ∀ x, P (proj233 m x) =
      proj233 m (push236 (X := U) (Y := U) f m x) := by
  have a : (push236 (X := U) (Y := U) f m).comp (swap233 m) =
      (swap233 m).comp (push236 (X := U) (Y := U) f m) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,push236,swap233,selectedV7231Basis]
    exact congrArg (basis231 (X := U)) (ContinuousMap.ext fun t => e (s t))
  refine ⟨descend233 _ a,fun _ => rfl,?_⟩
  intro Q h
  apply AddMonoidHom.ext
  intro y
  obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 m) y
  exact h x
end Naturality

#print axioms selectedV7258Rep
#print axioms selectedV7258Commute
#print axioms selectedV7258Contract
#print axioms selectedV7258Keep
#print axioms selectedV7258Lift
#print axioms selectedV7258Layer
#print axioms selectedV7258Kernel
#print axioms selectedV7258Pages
#print axioms selectedV7258D
#print axioms selectedV7258Complex
#print axioms selectedV7258Dual
#print axioms selectedV7258Exact
#print axioms selectedV7258Local
#print axioms selectedV7258Zero
#print axioms selectedV7258Value
#print axioms selectedV7258Transport
#print axioms selectedV7258Cup
#print axioms selectedV7258Sample
#print axioms selectedV7258Pack
#print axioms selectedV7258Recover
#print axioms selectedV7258Inject
#print axioms selectedV7258Boundary
#print axioms selectedV7258Block
#print axioms selectedV7258Back
#print axioms selectedV7258Unit
#print axioms selectedV7258Product
#print axioms selectedV7258AW
#print axioms selectedV7258Coordinates
#print axioms selectedV7258Ring
#print axioms selectedV7258Face
#print axioms selectedV7258Core
#print axioms selectedV7258Star
#print axioms selectedV7258Closed
#print axioms selectedV7258Skeleton
#print axioms selectedV7258Tube
#print axioms selectedV7258Limit
#print axioms selectedV7258Excision
#print axioms selectedV7258Descent
#print axioms selectedV7258Grid
#print axioms selectedV7258Coherence
#print axioms selectedV7258Ext
#print axioms selectedV7258Assemble
#print axioms selectedV7258Filtration
#print axioms selectedV7258Cofinal
#print axioms selectedV7258Stable
#print axioms selectedV7258Choice
#print axioms selectedV7258Pull
end
end KUOS.Architecture.QiC60KanV7258
