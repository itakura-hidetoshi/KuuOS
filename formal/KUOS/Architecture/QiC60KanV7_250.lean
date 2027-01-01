import KUOS.Architecture.QiC60KanV7_249

/-! Signed singular charts, filtered splitting and integral cup descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)

local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ






section Charts
abbrev Family250 := ∀ m : ℕ, Sim231 U m → Test248 Bool (Index249 m)

inductive arrow250 (k : ℤ) : ∀ {m n : ℕ}, Sim231 U m → Sim231 U n →
    (Bool → Bool) → (Index249 m → Index249 n) → ℤ → Prop
  | restrict {m n} (s : Sim231 U n) (θ : Index249 m → Index249 n) :
      arrow250 k (pack242 s θ) s id θ 1
  | deck {n} (s : Sim231 U n) :
      arrow250 k s (deck233.hom.comp s) Bool.not id k

def glue250 (k : ℤ) (f : Family250) :=
  ∀ {m n : ℕ} {s : Sim231 U m} {t : Sim231 U n} {u v j}, arrow250 k s t u v j →
    intertwine249 (Prod.map u v) j (f m s) (f n t)

variable (k : ℤ)
def charts250 : AddSubgroup Family250 where
  carrier := {f | glue250 k f}
  zero_mem' := by intro m n s t u v j a l; change (0:ℤ) = j * 0; rw [mul_zero]
  add_mem' := by
    intro f g h b m n s t u v j a l
    change f n t _ + g n t _ = j * (f m s l + g m s l)
    rw [h a l,b a l,mul_add]
  neg_mem' := by
    intro f h m n s t u v j a l
    change -f n t _ = j * (-f m s l)
    rw [h a l,mul_neg]

theorem selectedV7250Restriction (f : charts250 k) (s : Sim231 U n)
    (θ : Index249 p → Index249 n) (l : List (Bool × Index249 p)) :
    f.val n s (l.map (Prod.map id θ)) = f.val p (pack242 s θ) l := by
  simpa only [one_mul] using f.property (.restrict s θ) l

theorem selectedV7250Deck (f : charts250 k) (s : Sim231 U n) :
    intertwine249 (Prod.map Bool.not id) k (f.val n s) (f.val n (deck233.hom.comp s)) :=
  f.property (.deck s)

def level250 (i : ℤ) : AddSubgroup (charts250 k) where
  carrier := {f | ∀ (m : ℕ) (s : Sim231 U m) (p : ℕ), (p : ℤ) < i →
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

def tower250 : Tower245 (charts250 k) where
  level := level250 k
  lower := by
    intro i j e f h m s p a
    exact h m s p (lt_of_lt_of_le a e)
  delta := {
    toFun := fun f => ⟨fun m s => faces248 (f.val m s),by
      intro m n s t u v j a
      exact selectedV7249Faces _ _ _ _ (f.property a)⟩
    map_zero' := by
      apply Subtype.ext
      funext m s
      change faces248 (0 : Test248 Bool (Index249 m)) = 0
      simpa using selectedV7248Minus (0 : Test248 Bool (Index249 m)) 0
    map_add' := by
      intro f g
      apply Subtype.ext
      funext m s
      change faces248 (f.val m s + g.val m s) = faces248 (f.val m s) + faces248 (g.val m s)
      have e := selectedV7248Minus (f.val m s + g.val m s) (g.val m s)
      rw [add_sub_cancel_right] at e
      exact (eq_sub_iff_add_eq.mp e).symm }
  square := fun x => Subtype.ext (funext fun m => funext fun s => selectedV7248D2 (x.val m s))
  preserves := by
    intro i x a m s p h
    exact selectedV7248FaceSupport _ (selectedV7248Skeleton p) _ (a m s p h)

def norm250 : FilterMap245 (tower250 k) (tower250 k) where
  f := {
    toFun := fun f => ⟨fun m s => norm248 (f.val m s),by
      intro m n s t u v j a
      exact selectedV7249Norm _ _ _ _ (f.property a)⟩
    map_zero' := by
      apply Subtype.ext
      funext m s
      change norm248 (0 : Test248 Bool (Index249 m)) = 0
      simpa using selectedV7248NormSub (0 : Test248 Bool (Index249 m)) 0
    map_add' := by
      intro f g
      apply Subtype.ext
      funext m s
      change norm248 (f.val m s + g.val m s) = norm248 (f.val m s) + norm248 (g.val m s)
      have e := selectedV7248NormSub (f.val m s + g.val m s) (g.val m s)
      rw [add_sub_cancel_right] at e
      exact (eq_sub_iff_add_eq.mp e).symm }
  levels := by
    intro i x a m s p h
    exact selectedV7248NormSupport _ (selectedV7248Skeleton p) _ (a m s p h)
  chain := by
    intro f
    apply Subtype.ext
    funext m s
    change norm248 (faces248 (f.val m s)) = faces248 (norm248 (f.val m s))
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      cases l with
      | nil => simp [norm248,diff248,faces248]
      | cons b l => exact selectedV7248NormChain _ _ (by simp)

def hom250 (f : charts250 k) : charts250 k :=
  ⟨fun m s => hom248 (f.val m s),by
    intro m n s t u v j a l
    rw [hom248,hom248,List.length_map]
    exact selectedV7249Prism _ _ _ _ (selectedV7249Norm _ _) _ _ _ (f.property a) l⟩

theorem selectedV7250Filtered (i : ℤ) (f : charts250 k) (a : f ∈ (tower250 k).level i) :
    hom250 k f ∈ (tower250 k).level i := by
  intro m s p h l t
  exact selectedV7248NormPrism _ _ (selectedV7248Skeleton p) _ (a m s p h) l t

def round250 (f : charts250 k) : charts250 k :=
  ⟨fun m s => round248 (f.val m s),by
    intro m n s t u v j a
    exact selectedV7249Round u v j _ _ (f.property a)⟩

def prism250 (f : charts250 k) : charts250 k :=
  ⟨fun m s l => prism248 round248 (l.length-1) (f.val m s) l,by
    intro m n s t u v j a l
    simp only [List.length_map]
    exact selectedV7249Prism _ _ _ _ (selectedV7249Round u v j) _ _ _ (f.property a) l⟩

theorem selectedV7250PrismLevel (i : ℤ) (f : charts250 k) (a : f ∈ (tower250 k).level i) :
    prism250 k f ∈ (tower250 k).level i := by
  intro m s p h l t
  exact selectedV7248PrismSupport _ _ (selectedV7248Skeleton p) _ (a m s p h) l t

theorem selectedV7250Shuffle (f : charts250 k) (z : ∀ m s, f.val m s [] = 0) :
    prism250 k ((tower250 k).delta f) + (tower250 k).delta (prism250 k f) =
      f - round250 k f := by
  apply Subtype.ext
  funext m s l
  change prism248 round248 (l.length-1) (faces248 (f.val m s)) l +
    faces248 (fun x => prism248 round248 (x.length-1) (f.val m s) x) l =
      f.val m s l - round248 (f.val m s) l
  cases l with
  | nil => simp [round248,cut248,prism248,faces248,z]
  | cons a l =>
    have e := selectedV7248Map id (a::l) (prism248 round248 (l.length-1) (f.val m s))
      (fun x => prism248 round248 (x.length-1) (f.val m s) x) (by
        intro x h
        have b : x.length = l.length := by simpa using h
        rw [b,List.map_id])
    rw [List.map_id] at e
    rw [← e]
    exact selectedV7248DiagonalHomotopy l.length _ _ rfl
end Charts

section Split
variable {M : Type} [AddCommGroup M] {S : Tower245 M}
variable (P : FilterMap245 S S)
def image250 : Tower245 P.f.range where
  level := fun i => (S.level i).comap P.f.range.subtype
  lower := fun _ _ h _ e => S.lower h e
  delta := (S.delta.comp P.f.range.subtype).codRestrict P.f.range (by
    rintro ⟨_,x,rfl⟩
    exact ⟨S.delta x,P.chain x⟩)
  square := fun x => Subtype.ext (S.square x.val)
  preserves := fun i x h => S.preserves i x.val h

def project250 : FilterMap245 S (image250 P) where
  f := P.f.rangeRestrict
  levels := fun i x h => P.levels i x h
  chain := fun x => Subtype.ext (P.chain x)

def include250 : FilterMap245 (image250 P) S where
  f := P.f.range.subtype
  levels := fun _ _ h => h
  chain := fun _ => rfl

theorem selectedV7250Reverse (e : ∀ x, P.f (P.f x) = P.f x) (i : ℤ) :
    layer249 (include250 P) (project250 P) i := by
  refine ⟨fun _ => 0,fun _ _ => ((image250 P).level i).zero_mem,
    fun _ _ => ((image250 P).level (i+1)).zero_mem,?_⟩
  intro x _
  have b : (project250 P).f ((include250 P).f x) = x := by
    obtain ⟨y,h⟩ := x.property
    apply Subtype.ext
    change P.f x.val = x.val
    rw [← h,e]
  rw [b,sub_self,map_zero,sub_zero,sub_zero]
  exact AddSubgroup.zero_mem _

variable (k : ℤ)
theorem selectedV7250Idempotent (x : charts250 k) :
    (norm250 k).f ((norm250 k).f x) = (norm250 k).f x :=
  Subtype.ext (funext fun m => funext fun s => selectedV7248Idempotent (x.val m s))

theorem selectedV7250Forward (i : ℤ) :
    layer249 (project250 (norm250 k)) (include250 (norm250 k)) i := by
  refine ⟨fun x => -hom250 k x,
    fun x h => ((tower250 k).level i).neg_mem (selectedV7250Filtered k i x h),
    fun x h => ((tower250 k).level (i+1)).neg_mem (selectedV7250Filtered k _ x h),?_⟩
  intro x _
  have e : hom250 k ((tower250 k).delta x) =
      x - (norm250 k).f x - (tower250 k).delta (hom250 k x) :=
    Subtype.ext (funext fun m => funext fun s => selectedV7248Global (x.val m s))
  change (norm250 k).f x - x - (tower250 k).delta (-hom250 k x) -
    -hom250 k ((tower250 k).delta x) ∈ _
  rw [map_neg,e]
  convert ((tower250 k).level (i+1)).zero_mem using 1
  abel

theorem selectedV7250Initial (i : ℤ) :
    Function.Bijective (pageMap245 (project250 (norm250 k)) 0 i) :=
  selectedV7249Initial _ _ i (selectedV7250Forward k i)
    (selectedV7250Reverse _ (selectedV7250Idempotent k) i)

theorem selectedV7250Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower250 k) r i ≃+ Page245 (image250 (norm250 k)) r i,
      (∀ i x, e i x = pageMap245 (project250 (norm250 k)) r i x) ∧
      ∀ i x, pageD245 (image250 (norm250 k)) r i (e i x) =
        e (i+r+1) (pageD245 (tower250 k) r i x) :=
  selectedV7246Comparison _ 0 (selectedV7250Initial k) r (Nat.zero_le _)
end Split

#print axioms selectedV7250Restriction
#print axioms selectedV7250Deck
#print axioms selectedV7250Filtered
#print axioms selectedV7250PrismLevel
#print axioms selectedV7250Shuffle
#print axioms selectedV7250Reverse
#print axioms selectedV7250Idempotent
#print axioms selectedV7250Forward
#print axioms selectedV7250Initial
#print axioms selectedV7250Pages
end
end KUOS.Architecture.QiC60KanV7250
