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
  rw [selectedV7248NormPrism _ _ (selectedV7248Skeleton p) _ (a m s p h) l t,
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
  rw [map_zero,selectedV7247Zero]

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
end
end KUOS.Architecture.QiC60KanV7258
