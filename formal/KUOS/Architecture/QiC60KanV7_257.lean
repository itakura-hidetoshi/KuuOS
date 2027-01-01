import KUOS.Architecture.QiC60KanV7_256

/-! Relative descent, degreewise mixed cohomology, and finite chart geometry.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7257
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

section Geometric
open Atom251
def Geo257 := DirectSum ℕ Block248
instance : AddCommGroup Geo257 := inferInstanceAs (AddCommGroup (DirectSum ℕ Block248))
def place257 (k : ℕ) : Block248 k →+ Geo257 := DirectSum.of Block248 k
def at257 (k : ℕ) (x : Geo257) : Block248 k := (show DirectSum ℕ Block248 from x) k

def pack257 (k : ℕ) : Block248 k →+ Form248 where
  toFun := block251 k
  map_zero' := by simp [block251]
  map_add' := by
    intro x y
    simp only [block251,Prod.fst_add,Prod.snd_add,map_add]
    abel
def norm257 : Geo257 →+ Form248 := DirectSum.toAddMonoid pack257

theorem selectedV7257Place (k : ℕ) (x : Block248 k) :
    norm257 (place257 k x) = block251 k x :=
  DirectSum.toAddMonoid_of pack257 k x

theorem selectedV7257Recover (x : Geo257) (j : ℕ) :
    (blocks250 (norm257 x)).val j = at257 j x := by
  refine DirectSum.induction_on (motive := fun y : DirectSum ℕ Block248 =>
    (blocks250 (norm257 y)).val j = at257 j y) x ?_ ?_ ?_
  · change (blocks250 (norm257 0)).val j = at257 j 0
    rw [map_zero,map_zero]; rfl
  · intro k u
    change (blocks250 (norm257 (place257 k u))).val j = DirectSum.of Block248 k u j
    rw [selectedV7257Place]
    by_cases e : j = k
    · subst j
      rw [DirectSum.of_eq_same]
      exact (selectedV7251Block k u).1
    rw [DirectSum.of_eq_of_ne _ _ _ e]
    exact (selectedV7251Block k u).2 j e
  intro a b ha hb
  change (blocks250 (norm257 ((a : Geo257) + (b : Geo257)))).val j = _
  rw [map_add,map_add]
  exact congrArg₂ (· + ·) ha hb

theorem selectedV7257Faithful : Function.Injective norm257 := by
  intro x y h
  apply DFinsupp.ext
  intro j
  change at257 j x = at257 j y
  rw [← selectedV7257Recover,← selectedV7257Recover,h]

theorem selectedV7257Ord (n : ℕ) (u : H245 n) : ∃ x, norm257 x = ord251 n u := by
  have cases4 : (∃ k, n = 4*k) ∨ (∃ k, n = 4*k+2) ∨ (∃ k, n = 2*k+1) := by
    by_cases a : n%4 = 0
    · exact .inl ⟨n/4,by omega⟩
    by_cases b : n%4 = 2
    · exact .inr (.inl ⟨n/4,by omega⟩)
    exact .inr (.inr ⟨n/2,by omega⟩)
  rcases cases4 with ⟨k,rfl⟩|⟨k,rfl⟩|⟨k,rfl⟩
  · exact ⟨place257 k ((u,0),0,0),by rw [selectedV7257Place]; simp [block251]⟩
  · exact ⟨place257 k ((0,u),0,0),by rw [selectedV7257Place]; simp [block251]⟩
  exact ⟨0,by rw [selectedV7245Odd k u,map_zero,map_zero]⟩

theorem selectedV7257Twist (n : ℕ) (u : Twist247 n) : ∃ x, norm257 x = tw251 n u := by
  have cases4 : (∃ k, n = 4*k) ∨ (∃ k, n = 4*k+1) ∨ (∃ k, n = 4*k+2) ∨ (∃ k, n = 4*k+3) := by
    by_cases a : n%4 = 0
    · exact .inl ⟨n/4,by omega⟩
    by_cases b : n%4 = 1
    · exact .inr (.inl ⟨n/4,by omega⟩)
    by_cases c : n%4 = 2
    · exact .inr (.inr (.inl ⟨n/4,by omega⟩))
    exact .inr (.inr (.inr ⟨n/4,by omega⟩))
  rcases cases4 with ⟨k,rfl⟩|⟨k,rfl⟩|⟨k,rfl⟩|⟨k,rfl⟩
  · exact ⟨place257 k ((0,0),u,0),by rw [selectedV7257Place]; simp [block251]⟩
  · exact ⟨place257 k ((0,0),0,u),by rw [selectedV7257Place]; simp [block251]⟩
  · exact ⟨0,by rw [(selectedV7247Groups k).2.2.1.elim u 0,map_zero,map_zero]⟩
  exact ⟨0,by rw [(selectedV7247Groups k).2.2.2.elim u 0,map_zero,map_zero]⟩

theorem selectedV7257Realize (z : Atom251) : ∃ x, norm257 x = code251 z := by
  cases z with
  | base F => exact selectedV7257Ord _ (class245 _ F)
  | @twist m W =>
    cases m with
    | zero => exact ⟨0,map_zero _⟩
    | succ n => exact selectedV7257Twist n (cls247 n W)

def read257 (z : Atom251) := (selectedV7257Realize z).choose
theorem selectedV7257Read (z : Atom251) : norm257 (read257 z) = code251 z :=
  (selectedV7257Realize z).choose_spec

def value257 (l : List Atom251) : Geo257 := (l.map read257).sum

theorem selectedV7257Sum (l : List Atom251) : norm257 (value257 l) = sum251 l := by
  induction l with
  | nil => exact map_zero _
  | cons a l ih =>
    change norm257 (read257 a + value257 l) = code251 a + sum251 l
    rw [map_add,selectedV7257Read,ih]

theorem selectedV7257Block (k : ℕ) (x : Block248 k) :
    ∃ a b c d : Atom251, value257 [a,b,c,d] = place257 k x := by
  obtain ⟨p,r⟩ := QuotientAddGroup.mk'_surjective (cobound245 (4*k)) x.1.1
  obtain ⟨q,s⟩ := QuotientAddGroup.mk'_surjective (cobound245 (4*k+2)) x.1.2
  obtain ⟨u,t⟩ := QuotientAddGroup.mk'_surjective (bd247 (4*k)) x.2.1
  obtain ⟨v,w⟩ := QuotientAddGroup.mk'_surjective (bd247 (4*k+1)) x.2.2
  refine ⟨base p,base q,twist u,twist v,selectedV7257Faithful ?_⟩
  rw [selectedV7257Sum,selectedV7257Place,block251,← r,← s,← t,← w]
  change ord251 _ (class245 _ p) + (ord251 _ (class245 _ q) +
    (tw251 _ (cls247 _ u) + (tw251 _ (cls247 _ v) + 0))) =
    ord251 _ (class245 _ p) + ord251 _ (class245 _ q) +
      tw251 _ (cls247 _ u) + tw251 _ (cls247 _ v)
  abel

theorem selectedV7257Span : Function.Surjective value257 := by
  intro x
  refine DirectSum.induction_on (motive := fun y : DirectSum ℕ Block248 =>
    ∃ l, value257 l = y) x ⟨[],rfl⟩ ?_ ?_
  · intro k y
    obtain ⟨a,b,c,d,e⟩ := selectedV7257Block k y
    exact ⟨[a,b,c,d],e⟩
  rintro a b ⟨u,rfl⟩ ⟨v,rfl⟩
  exact ⟨u++v,by simp [value257]⟩

theorem selectedV7257NoExtra (l : List Atom251) : value257 l = 0 ↔ sum251 l = 0 := by
  rw [← selectedV7257Sum,← map_zero norm257,selectedV7257Faithful.eq_iff]

def reps257 (x : Geo257) := (selectedV7257Span x).choose
def cup257 (x y : Geo257) := value257 (cross251 (reps257 x) (reps257 y))
theorem selectedV7257Product (x y : Geo257) :
    norm257 (cup257 x y) = norm257 x * norm257 y := by
  rw [cup257,selectedV7257Sum,selectedV7251Cross,← selectedV7257Sum,← selectedV7257Sum]
  exact congrArg₂ (fun a b => norm257 a * norm257 b)
    (selectedV7257Span x).choose_spec (selectedV7257Span y).choose_spec

theorem selectedV7257AW (l r : List Atom251) :
    cup257 (value257 l) (value257 r) = value257 (cross251 l r) := by
  apply selectedV7257Faithful
  rw [selectedV7257Product,selectedV7257Sum,selectedV7257Sum,selectedV7257Sum,selectedV7251Cross]

instance : CommRing Geo257 where
  one := read257 u251
  mul := cup257
  one_mul x := selectedV7257Faithful (by rw [selectedV7257Product,selectedV7257Read,selectedV7251U,one_mul])
  mul_one x := selectedV7257Faithful (by rw [selectedV7257Product,selectedV7257Read,selectedV7251U,mul_one])
  mul_assoc x y z := selectedV7257Faithful (by simp only [selectedV7257Product,mul_assoc])
  mul_comm x y := selectedV7257Faithful (by rw [selectedV7257Product,selectedV7257Product,mul_comm])
  zero_mul x := selectedV7257Faithful (by rw [selectedV7257Product,map_zero,zero_mul])
  mul_zero x := selectedV7257Faithful (by rw [selectedV7257Product,map_zero,mul_zero])
  left_distrib x y z := selectedV7257Faithful (by simp only [selectedV7257Product,map_add,mul_add])
  right_distrib x y z := selectedV7257Faithful (by simp only [selectedV7257Product,map_add,add_mul])

def geometric257 : Read256 Geo257 where
  val := read257
  unit := rfl
  respect := fun _ _ e => selectedV7257Faithful (by
    rw [selectedV7257Read,selectedV7257Read,selectedV7251Same e])
  scale := fun m x => selectedV7257Faithful (by
    rw [selectedV7257Read,selectedV7251Z,map_zsmul,selectedV7257Read])
  prod := by
    intro x y
    apply selectedV7257Faithful
    change norm257 (read257 _) = norm257 (cup257 _ _)
    rw [selectedV7257Product,selectedV7257Read,selectedV7257Read,selectedV7257Read]
    exact selectedV7251Product x y

theorem selectedV7257Generated (P : Subring Geo257) (h : ∀ z, geometric257.val z ∈ P)
    (x : Geo257) : x ∈ P := by
  obtain ⟨l,rfl⟩ := selectedV7257Span x
  induction l with
  | nil => exact P.zero_mem
  | cons z l ih => exact P.add_mem (h z) ih

theorem selectedV7257Ring :
    ∃ φ : Geo257 ≃+* Ring252, ∀ z, φ (read257 z) = normal252 (code251 z) :=
  selectedV7256NoExtra geometric257 selectedV7257Generated (fun l => (selectedV7257NoExtra l).mp)
end Geometric

variable {X : TopCat.{0}} {n : ℕ}
section Excision
variable (A B : Set X)
def mask257 (B : Set X) (n : ℕ) : Ch231 X n →+ Ch231 X n := by
  classical
  exact extend231 fun s : Sim231 X n => if Set.range s ⊆ B then basis231 s else 0

theorem selectedV7257Mask (x : Ch231 X n) (h : x ∈ support256 X B n) :
    mask257 B n x = x := by
  have e : support256 X B n ≤ (mask257 B n - AddMonoidHom.id _).ker := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,a,rfl⟩
    change mask257 B n (basis231 s) - basis231 s = 0
    rw [mask257,selectedV7231Basis,if_pos a,sub_self]
  exact sub_eq_zero.mp (AddMonoidHom.mem_ker.mp (e h))

theorem selectedV7257Inside (x : Ch231 X n) (h : x ∈ support256 X A n) :
    mask257 B n x ∈ support256 X (A ∩ B) n := by
  have e : support256 X A n ≤ (support256 X (A ∩ B) n).comap (mask257 B n) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,a,rfl⟩
    change mask257 B n (basis231 s) ∈ support256 X (A ∩ B) n
    rw [mask257,selectedV7231Basis]
    split
    · rename_i b
      exact AddSubgroup.subset_closure ⟨s,Set.subset_inter a b,rfl⟩
    exact AddSubgroup.zero_mem _
  exact e h

theorem selectedV7257Mono {U W : Set X} (a : U ⊆ W) :
    support256 X U n ≤ support256 X W n := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  exact AddSubgroup.subset_closure ⟨s,h.trans a,rfl⟩

theorem selectedV7257Intersect (n : ℕ) :
    support256 X A n ⊓ support256 X B n = support256 X (A ∩ B) n := by
  apply le_antisymm
  · intro x h
    have e := selectedV7257Inside A B x h.1
    rwa [selectedV7257Mask B x h.2] at e
  exact le_inf (selectedV7257Mono Set.inter_subset_left) (selectedV7257Mono Set.inter_subset_right)

def pair257 (A B : Set X) : Bool → Set X := fun b => if b then B else A

theorem selectedV7257Small (n : ℕ) :
    smallCh256 (pair257 A B) n = support256 X A n ⊔ support256 X B n := by
  apply le_antisymm
  · apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,⟨j,h⟩,rfl⟩
    cases j with
    | false => exact (le_sup_left : support256 X A n ≤ support256 X A n ⊔ support256 X B n)
        (AddSubgroup.subset_closure ⟨s,h,rfl⟩)
    | true => exact (le_sup_right : support256 X B n ≤ support256 X A n ⊔ support256 X B n)
        (AddSubgroup.subset_closure ⟨s,h,rfl⟩)
  apply sup_le
  · apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,h,rfl⟩
    exact AddSubgroup.subset_closure ⟨s,⟨false,h⟩,rfl⟩
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  exact AddSubgroup.subset_closure ⟨s,⟨true,h⟩,rfl⟩

theorem selectedV7257Split (x : Ch231 X n) (h : x ∈ smallCh256 (pair257 A B) n) :
    x - mask257 B n x ∈ support256 X A n ∧ mask257 B n x ∈ support256 X B n := by
  rw [selectedV7257Small] at h
  obtain ⟨a,ha,b,hb,rfl⟩ := AddSubgroup.mem_sup.mp h
  have e := selectedV7257Inside A B a ha
  rw [map_add,selectedV7257Mask B b hb,add_sub_add_right_eq_sub]
  exact ⟨(support256 X A n).sub_mem ha (selectedV7257Mono Set.inter_subset_left e),
    (support256 X B n).add_mem (selectedV7257Mono Set.inter_subset_right e) hb⟩

abbrev rel257 (T U : AddSubgroup (Ch231 X n)) := T ⧸ U.comap T.subtype
theorem selectedV7257Excision (n : ℕ) :
    Nonempty (rel257 (support256 X B n) (support256 X (A ∩ B) n) ≃+
      rel257 (smallCh256 (pair257 A B) n) (support256 X A n)) := by
  let S := smallCh256 (pair257 A B) n
  let U := support256 X A n
  let W := support256 X B n
  have i : W ≤ S := by unfold S; rw [selectedV7257Small]; exact le_sup_right
  let p := QuotientAddGroup.mk' (U.comap S.subtype)
  let f := p.comp (AddSubgroup.inclusion i)
  have ker : f.ker = (support256 X (A ∩ B) n).comap W.subtype := by
    ext x
    rw [AddMonoidHom.mem_ker]
    change p (AddSubgroup.inclusion i x) = 0 ↔ x.val ∈ support256 X (A ∩ B) n
    rw [← selectedV7257Intersect]
    change QuotientAddGroup.mk (AddSubgroup.inclusion i x) = (0 : rel257 S U) ↔ _
    rw [QuotientAddGroup.eq_zero_iff]
    exact ⟨fun a => ⟨a,x.property⟩,fun a => a.1⟩
  have onto : Function.Surjective f := by
    intro y
    obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (U.comap S.subtype) y
    obtain ⟨a,b⟩ := selectedV7257Split A B x.val x.property
    let z : W := ⟨_,b⟩
    refine ⟨z,?_⟩
    change p (AddSubgroup.inclusion i z) = p x
    symm
    rw [← sub_eq_zero,← map_sub]
    exact (QuotientAddGroup.eq_zero_iff _).mpr a
  change Nonempty ((W ⧸ (support256 X (A ∩ B) n).comap W.subtype) ≃+ rel257 S U)
  rw [← ker]
  exact ⟨QuotientAddGroup.quotientKerEquivOfSurjective f onto⟩

variable (a : IsOpen A) (b : IsOpen B) (c : ∀ x, x ∈ A ∨ x ∈ B)
include a b in
theorem selectedV7257Open (j : Bool) : IsOpen (pair257 A B j) := by
  cases j
  · exact a
  exact b
include c in
theorem selectedV7257Cover (x : X) : ∃ j, x ∈ pair257 A B j := by
  rcases c x with h|h
  · exact ⟨false,h⟩
  exact ⟨true,h⟩

def small257 (n : ℕ) := projection256 (pair257 A B) (selectedV7257Open A B a b)
  (selectedV7257Cover A B c) n
def excise257 (n : ℕ) := (mask257 B n).comp (small257 A B a b c n)

theorem selectedV7257Excise (x : Ch231 X n) :
    small257 A B a b c n x - excise257 A B a b c n x ∈ support256 X A n ∧
    excise257 A B a b c n x ∈ support256 X B n :=
  selectedV7257Split A B _ (selectedV7256Projection _ _ _ x)

theorem selectedV7257Chain (x : Ch231 X (n+1)) :
    boundary236 X n (excise257 A B a b c (n+1) x) -
      excise257 A B a b c n (boundary236 X n x) ∈ support256 X (A ∩ B) n := by
  obtain ⟨p,q⟩ := selectedV7257Excise A B a b c x
  obtain ⟨u,v⟩ := selectedV7257Excise A B a b c (boundary236 X n x)
  have d : boundary236 X n (small257 A B a b c (n+1) x -
      excise257 A B a b c (n+1) x) ∈ support256 X A n :=
    selectedV7256BoundarySupport A p
  have e : boundary236 X n (small257 A B a b c (n+1) x) =
      small257 A B a b c n (boundary236 X n x) := selectedV7256ProjectionD _ _ _ _
  rw [map_sub,e] at d
  rw [← selectedV7257Intersect]
  refine ⟨?_,(support256 X B n).sub_mem (selectedV7256BoundarySupport B q) v⟩
  have r := (support256 X A n).sub_mem u d
  rwa [sub_sub_sub_cancel_left] at r

theorem selectedV7257Glue (F G : Ch231 X n →+ ℤ)
    (same : ∀ x ∈ support256 X (A ∩ B) n, F x = G x) :
    ∃ L : Ch231 X n →+ ℤ, (∀ x ∈ support256 X A n, L x = F x) ∧
      (∀ x ∈ support256 X B n, L x = G x) ∧
      ∀ L' : Ch231 X n →+ ℤ, (∀ x ∈ support256 X A n, L' x = F x) →
      (∀ x ∈ support256 X B n, L' x = G x) →
      ∀ x ∈ smallCh256 (pair257 A B) n, L' x = L x := by
  let L := F + (G-F).comp (mask257 B n)
  have u (x) (hx : x ∈ support256 X A n) : L x = F x := by
    simp only [L,AddMonoidHom.add_apply,AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,
      same _ (selectedV7257Inside A B x hx),sub_self,add_zero]
  have v (x) (hx : x ∈ support256 X B n) : L x = G x := by
    simp only [L,AddMonoidHom.add_apply,AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,
      selectedV7257Mask B x hx]
    abel
  refine ⟨L,u,v,?_⟩
  intro L' i j x hx
  rw [selectedV7257Small] at hx
  obtain ⟨y,hy,z,hz,rfl⟩ := AddSubgroup.mem_sup.mp hx
  rw [map_add,map_add,i _ hy,j _ hz,u _ hy,v _ hz]
end Excision

section Tower
abbrev All257 (X : TopCat.{0}) := ∀ n, Ch231 X n →+ ℤ
def diff257 (X : TopCat.{0}) : All257 X →+ All257 X where
  toFun F := fun n => match n with
    | 0 => 0
    | k+1 => (F k).comp (boundary236 X k)
  map_zero' := by funext n; cases n <;> rfl
  map_add' := by intro F G; funext n; cases n <;> rfl

def van257 (A : Set X) : AddSubgroup (All257 X) where
  carrier := {F | ∀ n, support256 X A n ≤ (F n).ker}
  zero_mem' := fun _ _ _ => rfl
  add_mem' := by
    intro F G f g n x hx
    change F n x + G n x = 0
    rw [AddMonoidHom.mem_ker.mp (f n hx),AddMonoidHom.mem_ker.mp (g n hx),add_zero]
  neg_mem' := by
    intro F f n x hx
    change -(F n x) = 0
    rw [AddMonoidHom.mem_ker.mp (f n hx),neg_zero]

variable (A : ℤ → Set X) (ha : Monotone A)
def tower257 : Tower245 (All257 X) where
  level i := van257 (A i)
  lower := fun _ _ e _ h n _ hx => h n (selectedV7257Mono (ha e) hx)
  delta := diff257 X
  square := by
    intro F
    funext n
    match n with
    | 0 => rfl
    | 1 => rfl
    | k+2 =>
      apply AddMonoidHom.ext
      intro x
      change F k (boundary236 X k (boundary236 X (k+1) x)) = 0
      rw [selectedV7236Complex,map_zero]
  preserves := by
    intro i F h n x hx
    cases n with
    | zero => rfl
    | succ n => exact h n (selectedV7256BoundarySupport (A i) hx)

variable {J : Type} (V : J → Set X) (a : ∀ j, IsOpen (V j)) (c : ∀ x, ∃ j, x ∈ V j)
def project257 : FilterMap245 (tower257 A ha) (tower257 A ha) where
  f := {
    toFun := fun F n => (F n).comp (projection256 V a c n)
    map_zero' := rfl
    map_add' := fun _ _ => rfl }
  levels := fun i _ h n _ hx => h n (selectedV7256ProjectionPair V a c (A i) _ hx)
  chain := by
    intro F
    funext n
    cases n with
    | zero => rfl
    | succ n =>
      apply AddMonoidHom.ext
      intro x
      exact congrArg (F n) (selectedV7256ProjectionD V a c x)

def H257 : All257 X →+ All257 X where
  toFun F n := -((F (n+1)).comp (K256 V a c n))
  map_zero' := by funext n; apply AddMonoidHom.ext; intro x; exact neg_zero
  map_add' := by
    intro F G
    funext n
    apply AddMonoidHom.ext
    intro x
    exact neg_add _ _

theorem selectedV7257Idem (F : All257 X) :
    (project257 A ha V a c).f ((project257 A ha V a c).f F) =
      (project257 A ha V a c).f F := by
  funext n
  apply AddMonoidHom.ext
  intro x
  exact congrArg (F n) (selectedV7256Fixed V a c _ (selectedV7256Projection V a c x))

theorem selectedV7257Hom (F : All257 X) :
    (project257 A ha V a c).f F - F =
      diff257 X (H257 V a c F) + H257 V a c (diff257 X F) := by
  funext n
  apply AddMonoidHom.ext
  intro x
  cases n with
  | zero =>
    change F 0 (projection256 V a c 0 x) - F 0 x =
      0 + -(F 0 (boundary236 X 0 (K256 V a c 0 x)))
    have k : K256 V a c 0 x = 0 := AddMonoidHom.mem_ker.mp
      (selectedV7256FixedK V a c (selectedV7256Points V c x))
    rw [selectedV7256Fixed V a c _ (selectedV7256Points V c x),k,map_zero,map_zero]
    abel
  | succ n =>
    change F (n+1) (projection256 V a c (n+1) x) - F (n+1) x =
      -(F (n+1) (K256 V a c n (boundary236 X n x))) +
      -(F (n+1) (boundary236 X (n+1) (K256 V a c (n+1) x)))
    have e := congrArg (F (n+1)) (selectedV7256RelativeHom V a c x)
    rw [map_sub,map_add] at e
    omega

theorem selectedV7257Keep (i : ℤ) (F : All257 X) (h : F ∈ van257 (A i)) :
    H257 V a c F ∈ van257 (A i) := by
  intro n x hx
  change -(F (n+1) (K256 V a c n x)) = 0
  rw [AddMonoidHom.mem_ker.mp (h (n+1) (selectedV7256KSupport V a c (A i) hx)),neg_zero]

theorem selectedV7257SplitMap (x : (project257 A ha V a c).f.range) :
    (project250 (project257 A ha V a c)).f ((include250 (project257 A ha V a c)).f x) = x := by
  obtain ⟨y,h⟩ := x.property
  apply Subtype.ext
  change (project257 A ha V a c).f x.val = x.val
  rw [← h]
  exact selectedV7257Idem A ha V a c y

theorem selectedV7257Layer (i : ℤ) :
    layer249 (project250 (project257 A ha V a c)) (include250 (project257 A ha V a c)) i := by
  refine ⟨H257 V a c,selectedV7257Keep A V a c i,selectedV7257Keep A V a c (i+1),?_⟩
  intro F _
  change (project257 A ha V a c).f F - F - diff257 X (H257 V a c F) -
    H257 V a c (diff257 X F) ∈ van257 (A (i+1))
  rw [selectedV7257Hom,add_sub_cancel_left,sub_self]
  exact AddSubgroup.zero_mem _

theorem selectedV7257Fill (i : ℤ) :
    fill253 (project250 (project257 A ha V a c)) i :=
  selectedV7253Kernel _ _ i (selectedV7257SplitMap A ha V a c)
    (selectedV7257Layer A ha V a c i)

theorem selectedV7257Exact (i : ℤ) :
    coneExact253 (project250 (project257 A ha V a c)) i := by
  apply selectedV7253Local
  · intro y h
    refine ⟨_,(include250 (project257 A ha V a c)).levels _ _ h,?_⟩
    rw [selectedV7257SplitMap,sub_self]
    exact AddSubgroup.zero_mem _
  exact selectedV7257Fill A ha V a c i

theorem selectedV7257Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower257 A ha) r i ≃+ Page245 (image250 (project257 A ha V a c)) r i,
      (∀ i x, e i x = pageMap245 (project250 (project257 A ha V a c)) r i x) ∧
      ∀ i x, pageD245 _ r i (e i x) = e (i+r+1) (pageD245 _ r i x) :=
  selectedV7253Pages _ (selectedV7257Exact A ha V a c) r

def skeletal257 (p : X → Real252) (i : ℤ) : Set X := p ⁻¹' layer252 i.toNat
theorem selectedV7257Skeletal (p : X → Real252) : Monotone (skeletal257 p) := by
  intro i j e x hx
  obtain ⟨w,r,t⟩ := (selectedV7251Short _ _).mp hx
  exact (selectedV7251Short _ _).mpr ⟨w,by omega,t⟩
end Tower

#print axioms selectedV7257Place
#print axioms selectedV7257Recover
#print axioms selectedV7257Faithful
#print axioms selectedV7257Ord
#print axioms selectedV7257Twist
#print axioms selectedV7257Realize
#print axioms selectedV7257Read
#print axioms selectedV7257Sum
#print axioms selectedV7257Block
#print axioms selectedV7257Span
#print axioms selectedV7257NoExtra
#print axioms selectedV7257Product
#print axioms selectedV7257AW
#print axioms selectedV7257Generated
#print axioms selectedV7257Ring
#print axioms selectedV7257Mask
#print axioms selectedV7257Inside
#print axioms selectedV7257Mono
#print axioms selectedV7257Intersect
#print axioms selectedV7257Small
#print axioms selectedV7257Split
#print axioms selectedV7257Excision
#print axioms selectedV7257Open
#print axioms selectedV7257Cover
#print axioms selectedV7257Excise
#print axioms selectedV7257Chain
#print axioms selectedV7257Glue
#print axioms selectedV7257Idem
#print axioms selectedV7257Hom
#print axioms selectedV7257Keep
#print axioms selectedV7257SplitMap
#print axioms selectedV7257Layer
#print axioms selectedV7257Fill
#print axioms selectedV7257Exact
#print axioms selectedV7257Pages
#print axioms selectedV7257Skeletal
end
end KUOS.Architecture.QiC60KanV7257
