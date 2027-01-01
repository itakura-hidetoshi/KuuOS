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
  | restrict {m n : ℕ} (s : Sim231 U n) (θ : Index249 m → Index249 n) :
      arrow250 k (pack242 s θ) s id θ 1
  | deck {n : ℕ} (s : Sim231 U n) :
      arrow250 k s (deck233.hom.comp s) Bool.not id k

def glue250 (k : ℤ) (f : Family250) :=
  ∀ {m n : ℕ} {s : Sim231 U m} {t : Sim231 U n} {u v j}, arrow250 k s t u v j →
    intertwine249 (Prod.map u v) j (f m s) (f n t)

variable (k : ℤ)
def charts250 : AddSubgroup Family250 where
  carrier := {f | glue250 k f ∧ ∀ m s, f m s [] = 0}
  zero_mem' := by refine ⟨?_,fun _ _ => rfl⟩; intro m n s t u v j a l; change (0:ℤ) = j * 0; rw [mul_zero]
  add_mem' := by
    rintro f g ⟨h,r⟩ ⟨b,t0⟩
    refine ⟨?_,fun m s => show f m s [] + g m s [] = 0 by rw [r,t0,add_zero]⟩
    intro m n s t u v j a l
    change f n t _ + g n t _ = j * (f m s l + g m s l)
    rw [h a l,b a l,mul_add]
  neg_mem' := by
    rintro f ⟨h,r⟩
    refine ⟨?_,fun m s => show -f m s [] = 0 by rw [r,neg_zero]⟩
    intro m n s t u v j a l
    change -f n t _ = j * (-f m s l)
    rw [h a l,mul_neg]

theorem selectedV7250Restriction (f : charts250 k) (s : Sim231 U n)
    (θ : Index249 p → Index249 n) (l : List (Bool × Index249 p)) :
    f.val n s (l.map (Prod.map id θ)) = f.val p (pack242 s θ) l := by
  simpa only [one_mul] using f.property.1 (.restrict s θ) l

theorem selectedV7250Deck (f : charts250 k) (s : Sim231 U n) :
    intertwine249 (Prod.map Bool.not id) k (f.val n s) (f.val n (deck233.hom.comp s)) :=
  f.property.1 (.deck s)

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
      refine ⟨?_,fun m s => rfl⟩
      intro m n s t u v j a
      exact selectedV7249Faces _ _ _ _ (f.property.1 a)⟩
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
      refine ⟨?_,fun m s => f.property.2 m s⟩
      intro m n s t u v j a
      exact selectedV7249Norm _ _ _ _ (f.property.1 a)⟩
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
    refine ⟨?_,fun _ _ => rfl⟩
    intro m n s t u v j a l
    simp only [hom248,List.length_map]
    exact selectedV7249Prism _ _ _ _ (selectedV7249Norm _ _) _ _ _ (f.property.1 a) l⟩

theorem selectedV7250Filtered (i : ℤ) (f : charts250 k) (a : f ∈ (tower250 k).level i) :
    hom250 k f ∈ (tower250 k).level i := by
  intro m s p h l t
  exact selectedV7248NormPrism _ _ (selectedV7248Skeleton p) _ (a m s p h) l t

def round250 (f : charts250 k) : charts250 k :=
  ⟨fun m s => round248 (f.val m s),by
    refine ⟨?_,fun _ _ => rfl⟩
    intro m n s t u v j a
    exact selectedV7249Round u v j _ _ (f.property.1 a)⟩

def prism250 (f : charts250 k) : charts250 k :=
  ⟨fun m s l => prism248 round248 (l.length-1) (f.val m s) l,by
    refine ⟨?_,fun _ _ => rfl⟩
    intro m n s t u v j a l
    simp only [List.length_map]
    exact selectedV7249Prism _ _ _ _ (selectedV7249Round u v j) _ _ _ (f.property.1 a) l⟩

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
        simp only [b,List.map_id])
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

section Mixed
local notation "bd" => boundary236 U

theorem selectedV7250Invariant (F : Co242 n) (h : turn243 F = F) :
    ∃! W : Co245 n, W.comp (dn n) = F := by
  refine ⟨F.comp (lift238 n),?_,?_⟩
  · apply AddMonoidHom.ext
    intro c
    have e := congrArg F (selectedV7243Norm (lift238 n (dn n c)) c (selectedV7238Lift _))
    have t (z : C233 n) : F (τ n z) = F z := DFunLike.congr_fun h z
    rw [map_add,map_add,t,t] at e
    change F (lift238 n (dn n c)) = F c
    omega
  intro W a
  apply AddMonoidHom.ext
  intro c
  rw [← a,AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,selectedV7238Lift]

theorem selectedV7250Exact (P : coc244 (n+1)) (L : Co242 n)
    (h : turn243 L = L) (e : del242 L = (pull246 P).val) :
    class245 _ P = 0 := by
  obtain ⟨W,t,_⟩ := selectedV7250Invariant L h
  rw [selectedV7245Succ,selectedV7244Exact]
  refine ⟨W,?_⟩
  intro c
  have a := DFunLike.congr_fun e (lift238 (n+1) c)
  change L (bd n (lift238 (n+1) c)) = P.val (dn (n+1) (lift238 (n+1) c)) at a
  rw [← t,AddMonoidHom.comp_apply,← selectedV7240Push,selectedV7238Lift] at a
  exact a.symm

def co250 (A : signed247 n) : closed242 n := ⟨A.val,A.property.1⟩

theorem selectedV7250Sign (A : signed247 n) : signed249 (-1) A.val := by
  unfold signed249
  simpa using (selectedV7247Minus _).mp A.property.2

theorem selectedV7250Pair (A : signed247 p) (B' : signed247 q) :
    ∃! P : coc244 (p+q), (pull246 P).val = aw242 A.val B'.val := by
  have h := selectedV7246Fixed (co250 A) (co250 B')
    ((selectedV7247Minus _).mp A.property.2) ((selectedV7247Minus _).mp B'.property.2)
  obtain ⟨P,a,b⟩ := selectedV7243Descend _ h
  exact ⟨⟨P,a⟩,b,fun Q e => Subtype.ext ((selectedV7250Invariant _ h).unique e b)⟩

def pair250 (A : signed247 p) (B' : signed247 q) :=
  (selectedV7250Pair A B').exists.choose

theorem selectedV7250Pull (A : signed247 p) (B' : signed247 q) :
    (pull246 (pair250 A B')).val = aw242 A.val B'.val :=
  (selectedV7250Pair A B').exists.choose_spec

theorem selectedV7250Primitive (A F : signed247 (n+1)) (e : cls247 n A = cls247 n F) :
    ∃ L : Co242 n, signed249 (-1) L ∧ del242 L = A.val - F.val := by
  rw [← sub_eq_zero,← map_sub,selectedV7247Exact] at e
  obtain ⟨Q,t⟩ := e
  refine ⟨Q.val,?_,AddMonoidHom.ext fun c => (t c).symm⟩
  unfold signed249
  simpa using (selectedV7247Minus _).mp Q.property

theorem selectedV7250Compare (L : Co242 n) (h : signed249 ((-1)*(-1)) L)
    (m : ℕ) (a : m = n+1) (A F : coc244 m)
    (e : ∀ s : Sim231 U m, win242 (del242 L) s (ix242 m) =
      win242 (pull246 A).val s (ix242 m) - win242 (pull246 F).val s (ix242 m)) :
    class245 m A = class245 m F := by
  subst m
  rw [← sub_eq_zero,← map_sub]
  apply selectedV7250Exact _ L
  · simpa [signed249] using h
  apply selectedV7231Ext
  intro s
  have b := e s
  rw [selectedV7242Id,selectedV7242Id,selectedV7242Id] at b
  exact b

theorem selectedV7250Left (A F : signed247 (p+1)) (H : signed247 q)
    (e : cls247 p A = cls247 p F) :
    class245 _ (pair250 A H) = class245 _ (pair250 F H) := by
  obtain ⟨L,h,b⟩ := selectedV7250Primitive A F e
  obtain ⟨W,c,t⟩ := selectedV7249Left (-1) (-1) L (co250 H) A.val F.val h
    (selectedV7250Sign H) b
  apply selectedV7250Compare W c _ (by omega)
  intro s
  rw [selectedV7250Pull,selectedV7250Pull]
  exact t _ s _

theorem selectedV7250Right (F : signed247 p) (A H : signed247 (q+1))
    (e : cls247 q A = cls247 q H) :
    class245 _ (pair250 F A) = class245 _ (pair250 F H) := by
  obtain ⟨L,h,b⟩ := selectedV7250Primitive A H e
  obtain ⟨W,c,t⟩ := selectedV7249Right (-1) (-1) (co250 F) L A.val H.val
    (selectedV7250Sign F) h b
  have z : signed249 ((-1)*(-1)) ((-1:ℤ)^p • W) := by
    have g : turn243 W = W := by simpa [signed249] using c
    unfold signed249
    rw [neg_mul_neg,one_mul,one_smul]
    apply AddMonoidHom.ext
    intro x
    change (-1:ℤ)^p • turn243 W x = (-1:ℤ)^p • W x
    rw [g]
  apply selectedV7250Compare _ z _ (by omega)
  intro s
  rw [selectedV7250Pull,selectedV7250Pull]
  change (-1:ℤ)^p • win242 (del242 W) s _ = _
  rw [t,zsmul_eq_mul,Int.cast_id,← mul_assoc,← mul_pow,neg_one_mul,neg_neg,one_pow,one_mul]
  rfl

def rep250 (x : Twist247 n) : signed247 (n+1) :=
  (QuotientAddGroup.mk'_surjective (bd247 n) x).choose

theorem selectedV7250Rep (x : Twist247 n) : cls247 n (rep250 x) = x :=
  (QuotientAddGroup.mk'_surjective (bd247 n) x).choose_spec

def cup250 (x : Twist247 p) (y : Twist247 q) : H245 (p+1+(q+1)) :=
  class245 _ (pair250 (rep250 x) (rep250 y))

theorem selectedV7250Cup (A : signed247 (p+1)) (H : signed247 (q+1)) :
    cup250 (cls247 p A) (cls247 q H) = class245 _ (pair250 A H) :=
  (selectedV7250Left _ A _ (selectedV7250Rep _)).trans
    (selectedV7250Right A _ H (selectedV7250Rep _))

theorem selectedV7250B :
    cup250 (cls247 0 b247) (cls247 0 b247) = (decode248 (b248^2) 0).1.2 := by
  obtain ⟨P,e,h⟩ := selectedV7248BSquare
  rw [selectedV7250Cup,← h]
  exact congrArg _ ((selectedV7250Pair b247 b247).unique (selectedV7250Pull _ _) (congrArg Subtype.val e))

theorem selectedV7250C :
    cup250 (cls247 1 c247) (cls247 1 c247) = (decode248 (c248^2) 1).1.1 := by
  obtain ⟨P,e,h⟩ := selectedV7248CSquare
  rw [selectedV7250Cup,← h]
  exact congrArg _ ((selectedV7250Pair c247 c247).unique (selectedV7250Pull _ _) (congrArg Subtype.val e))

theorem selectedV7250BC :
    cup250 (cls247 0 b247) (cls247 1 c247) = 0 ∧
    cup250 (cls247 1 c247) (cls247 0 b247) = 0 :=
  ⟨selectedV7245Odd 1 _,selectedV7245Odd 1 _⟩
end Mixed

section Total
open Polynomial
def total250 : AddSubgroup (∀ i, Block248 i) where
  carrier := {x | ∃ s : Finset ℕ, ∀ i, i ∉ s → x i = 0}
  zero_mem' := ⟨∅,fun _ _ => rfl⟩
  add_mem' := by
    rintro x y ⟨s,a⟩ ⟨t,b⟩
    refine ⟨s ∪ t,?_⟩
    intro i h
    simp only [Finset.mem_union,not_or] at h
    rw [Pi.add_apply,a _ h.1,b _ h.2,add_zero]
  neg_mem' := by
    rintro x ⟨s,a⟩
    exact ⟨s,fun i h => by rw [Pi.neg_apply,a i h,neg_zero]⟩

def blocks250 : Form248 ≃+ total250 where
  toFun := fun f => ⟨decode248 f,selectedV7248Finite f⟩
  invFun := fun x => (selectedV7248Encode x.val x.property.choose x.property.choose_spec).exists.choose
  left_inv := by
    intro f
    exact selectedV7248Unique _ _ (selectedV7248Encode (decode248 f)
      (selectedV7248Finite f).choose (selectedV7248Finite f).choose_spec).exists.choose_spec
  right_inv := fun x => Subtype.ext (funext
    (selectedV7248Encode x.val x.property.choose x.property.choose_spec).exists.choose_spec)
  map_add' := fun f g => Subtype.ext (funext (selectedV7248Read f g))

variable {R : Type} [CommRing R]
theorem selectedV7250Monomial (e : Form248 ≃+ R) (φ : Form248 →+* R)
    (v : ∀ x, e (x*v248) = e x * φ v248) (t : Form248) (h : e t = φ t) (f : P248) :
    e (scal248 f * t) = φ (scal248 f * t) := by
  induction f using Polynomial.induction_on' with
  | add f g a b => rw [map_add,add_mul,map_add,map_add,a,b]
  | monomial n m =>
    rw [← C_mul_X_pow_eq_monomial,show C m = (m:P248) from map_intCast C m,
      map_mul scal248,map_intCast scal248,map_pow scal248,show scal248 Polynomial.X = v248 from rfl]
    have a (i : ℕ) : e (v248^i * t) = φ (v248^i * t) := by
      induction i with
      | zero => simpa using h
      | succ i ih =>
        rw [pow_succ,mul_right_comm,v,ih,← map_mul]
    rw [mul_assoc,← zsmul_eq_mul,map_zsmul,map_zsmul,a]

theorem selectedV7250Ring (e : Form248 ≃+ R) (E : P248 →+* R)
    (unit : e 1 = 1) (v : ∀ x, e (x*v248) = e x * E Polynomial.X)
    (b : e (b248^2) = (e b248)^2) (h : (e b248)^3 = 0)
    (t : e b248 * e c248 = 0) (c : (e c248)^2 = 4 * E Polynomial.X) :
    ∃! ψ : Form248 ≃+* R, ∀ x, ψ x = e x := by
  have a : e b248 + e b248 = 0 := by rw [← map_add,selectedV7248Relations.1,map_zero]
  obtain ⟨φ,⟨hb,hc,hv⟩,_⟩ := selectedV7248Universal E _ _ a h t c
  have r := selectedV7250Monomial e φ (fun x => by rw [hv,v])
  have u (f : P248) : e (scal248 f) = φ (scal248 f) := by
    simpa only [mul_one] using r 1 (by rw [unit,map_one]) f
  have eq (x : Form248) : e x = φ x := by
    obtain ⟨f,g,j,l,rfl⟩ := selectedV7248Normal x
    unfold word248
    simp only [map_add,u,r b248 hb.symm,r c248 hc.symm,r (b248^2) (by rw [b,map_pow,hb])]
  have bij : Function.Bijective φ := by
    rw [show (φ : Form248 → R) = e from funext fun x => (eq x).symm]
    exact e.bijective
  exact ⟨RingEquiv.ofBijective φ bij,fun x => (eq x).symm,
    fun ψ a' => RingEquiv.ext fun x => (a' x).trans (eq x)⟩
end Total

section Cut
def inner250 (i j : Chord248 n) : Bool := decide (i.1 ≤ j.1 ∧ j.2 ≤ i.2)

theorem selectedV7250Separate (i j l : Chord248 n) (a : inner250 i j = true)
    (b : inner250 i l = false) (c : ¬ interlace248 i l) (e : ¬ interlace248 l i) :
    ¬ interlace248 j l ∧ ¬ interlace248 l j := by
  simp only [inner250,decide_eq_true_eq,decide_eq_false_iff_not] at a b
  unfold interlace248 at *
  omega

variable (i : Chord248 n)
abbrev piece250 (b : Bool) :=
  {w : link249 i // ∀ j, inner250 i j ≠ b → w.val.val j = 0}

def restrict250 (b : Bool) (w : link249 i) : piece250 i b := by
  let f := fun j => if inner250 i j = b then w.val.val j else 0
  have h (j) (a : f j ≠ 0) : w.val.val j ≠ 0 := by
    intro e
    simp [f,e] at a
  have t : compatible248 f :=
    ⟨fun j a => w.val.property.1 j (h _ a),
      fun j l a c => w.val.property.2 j l (h _ a) (h _ c)⟩
  exact ⟨⟨⟨f,t⟩,⟨w.property.1.1,fun j a => w.property.1.2 j (h _ a)⟩,
    by change f i = 0; simp [f,w.property.2]⟩,fun j a => if_neg a⟩

def join250 (x : piece250 i true) (y : piece250 i false) : link249 i := by
  let f := fun j => if inner250 i j then x.val.val.val j else y.val.val.val j
  have a (j) (h : f j ≠ 0) : proper248 j ∧ ¬ interlace248 i j ∧ ¬ interlace248 j i := by
    cases e : inner250 i j with
    | true =>
      have t : x.val.val.val j ≠ 0 := by simpa [f,e] using h
      exact ⟨x.val.val.property.1 j t,x.val.property.1.2 j t⟩
    | false =>
      have t : y.val.val.val j ≠ 0 := by simpa [f,e] using h
      exact ⟨y.val.val.property.1 j t,y.val.property.1.2 j t⟩
  have c : compatible248 f := by
    refine ⟨fun j h => (a j h).1,?_⟩
    intro j l h g
    cases r : inner250 i j <;> cases s : inner250 i l
    · exact y.val.val.property.2 j l (by simpa [f,r] using h) (by simpa [f,s] using g)
    · exact (selectedV7250Separate i l j s r (a j h).2.1 (a j h).2.2).2
    · exact (selectedV7250Separate i j l r s (a l g).2.1 (a l g).2.2).1
    · exact x.val.val.property.2 j l (by simpa [f,r] using h) (by simpa [f,s] using g)
  exact ⟨⟨f,c⟩,⟨x.val.property.1.1,fun j h => (a j h).2⟩,
    by change f i = 0; simp [f,x.val.property.2,y.val.property.2]⟩

theorem selectedV7250Reassemble (w : link249 i) :
    join250 i (restrict250 i true w) (restrict250 i false w) = w := by
  apply Subtype.ext
  apply Subtype.ext
  funext j
  cases e : inner250 i j <;> simp [join250,restrict250,e]

theorem selectedV7250Pieces (x : piece250 i true) (y : piece250 i false) :
    (restrict250 i true (join250 i x y),restrict250 i false (join250 i x y)) = (x,y) := by
  apply Prod.ext
  · apply Subtype.ext
    apply Subtype.ext
    apply Subtype.ext
    funext j
    cases e : inner250 i j with
    | true => simp [restrict250,join250,e]
    | false => simp [restrict250,e,x.property j (by simp [e])]
  · apply Subtype.ext
    apply Subtype.ext
    apply Subtype.ext
    funext j
    cases e : inner250 i j with
    | false => simp [restrict250,join250,e]
    | true => simp [restrict250,e,y.property j (by simp [e])]

def cutEquiv250 : facet249 i ≃ piece250 i true × piece250 i false :=
  (faceEquiv249 i).symm.toEquiv.trans {
    toFun := fun w => (restrict250 i true w,restrict250 i false w)
    invFun := fun z => join250 i z.1 z.2
    left_inv := selectedV7250Reassemble i
    right_inv := fun z => selectedV7250Pieces i z.1 z.2 }
end Cut

section Realize
theorem selectedV7250ReadMap {A E : Type} (u : A → E) (a : A) (b : E) (l : List A)
    (i : ℕ) (h : i < l.length) : read249 b (l.map u) i = u (read249 a l i) := by
  induction l generalizing i with
  | nil => simp at h
  | cons x l ih =>
    cases i with
    | zero => rfl
    | succ i => exact ih i (by simpa using h)

theorem selectedV7250ChartMap (F : List Bool → Co242 p) (s : Sim231 U n)
    (θ : Index249 q → Index249 n) (l : List (Bool × Index249 q)) (h : l.length = p+1) :
    chart249 F s (l.map (Prod.map id θ)) = chart249 F (pack242 s θ) l := by
  have a : (l.map (Prod.map id θ)).map Prod.fst = l.map Prod.fst := by
    simp only [List.map_map]; rfl
  have b : (l.map (Prod.map id θ)).map Prod.snd = (l.map Prod.snd).map θ := by
    simp only [List.map_map]; rfl
  unfold chart249 local249
  rw [a,b]
  let x := read249 (0 : Index249 q) (l.map Prod.snd)
  have e := selectedV7249Natural (F (l.map Prod.fst)) s θ x
  rw [selectedV7249Eval,selectedV7249Eval] at e
  refine Eq.trans ?_ e.symm
  apply selectedV7242Win
  intro i t
  exact selectedV7250ReadMap θ 0 0 _ i (by rw [List.length_map,h]; omega)

def realize250 (k : ℤ) (F : List Bool → Co242 p)
    (a : ∀ l, turn243 (F (l.map Bool.not)) = k • F l) : charts250 k :=
  ⟨fun _ s l => if l.length = p+1 then chart249 F s l else 0,by
    refine ⟨?_,fun _ _ => by simp⟩
    intro m n s t u v j e
    cases e with
    | restrict s θ =>
      intro l
      simp only [List.length_map,one_mul]
      split
      · exact selectedV7250ChartMap F _ _ l (by assumption)
      · rfl
    | deck s =>
      intro l
      simp only [List.length_map]
      split
      · exact selectedV7249Chart k F a s l
      · rw [mul_zero]⟩

theorem selectedV7250Trace {A : Type} (m : ℕ) (x : ℕ → A) :
    (trace249 m x).length = m := by
  induction m generalizing x with
  | zero => rfl
  | succ m ih => simp [trace249,ih]

theorem selectedV7250MapTrace {A E : Type} (u : A → E) (m : ℕ) (x : ℕ → A) :
    (trace249 m x).map u = trace249 m (u ∘ x) := by
  induction m generalizing x with
  | zero => rfl
  | succ m ih =>
    simp only [trace249,List.map_cons,ih,Function.comp_apply]; rfl

def sample250 (p : ℕ) (b : ℕ → Bool) :=
  trace249 (p+1) (fun i => (b i,ix242 p i))

theorem selectedV7250Evaluate (k : ℤ) (F : List Bool → Co242 p)
    (a : ∀ l, turn243 (F (l.map Bool.not)) = k • F l)
    (s : Sim231 U p) (b : ℕ → Bool) :
    (realize250 k F a).val p s (sample250 p b) = F (trace249 (p+1) b) (B s) := by
  change (if (sample250 p b).length = p+1 then chart249 F s (sample250 p b) else 0) = _
  rw [sample250,if_pos (selectedV7250Trace _ _),chart249,selectedV7250MapTrace,
    selectedV7250MapTrace,selectedV7249Eval]
  exact selectedV7242Id _ _

theorem selectedV7250Recover (k : ℤ) (F G : List Bool → Co242 p)
    (a : ∀ l, turn243 (F (l.map Bool.not)) = k • F l)
    (b : ∀ l, turn243 (G (l.map Bool.not)) = k • G l)
    (e : realize250 k F a = realize250 k G b) (t : ℕ → Bool) :
    F (trace249 (p+1) t) = G (trace249 (p+1) t) := by
  apply selectedV7231Ext
  intro s
  rw [← selectedV7250Evaluate k F a,← selectedV7250Evaluate k G b,e]
end Realize

section NormalShuffle
variable {A E : Type}
theorem selectedV7250Prefix (f : Test248 A E) (h : reduced248 f) (z : A × E) :
    reduced248 (fun l => f (z::l)) := fun l a y => h (z::l) a y

theorem selectedV7250Corner (f : Test248 A E) (h : reduced248 f)
    (a : A) (x : List A) (b : E) (y : List E) :
    grid248 (a::x) (b::y) (fun l => f ((a,b)::l)) = 0 := by
  rw [grid248]
  apply selectedV7247Support
  intro t _ _
  cases t with
  | nil => exact h [] (a,b) []
  | cons i t => cases i <;> rw [route248] <;> exact h [] (a,b) _

theorem selectedV7250Horizontal (f : Test248 A E) (h : reduced248 f)
    (l : List A) (a : A) (x : List A) (y : List E) :
    grid248 (l ++ a::a::x) y f = 0 := by
  induction l generalizing y f with
  | nil =>
    simp only [List.nil_append]
    induction y generalizing f with
    | nil => rfl
    | cons b y ih =>
      rw [selectedV7248Step _ _ _ _ _ (by simp),
        selectedV7250Corner _ h,ih _ (selectedV7250Prefix _ h _),mul_zero,add_zero]
  | cons c l ih =>
    rw [List.cons_append]
    induction y generalizing f with
    | nil => rfl
    | cons b y j =>
      rw [selectedV7248Step _ _ _ _ _ (by simp),
        ih _ (selectedV7250Prefix _ h _) _,j _ (selectedV7250Prefix _ h _),mul_zero,add_zero]

theorem selectedV7250Vertical (f : Test248 A E) (h : reduced248 f)
    (l : List E) (b : E) (y : List E) (x : List A) :
    grid248 x (l ++ b::b::y) f = 0 := by
  induction l generalizing x f with
  | nil =>
    simp only [List.nil_append]
    induction x generalizing f with
    | nil => rfl
    | cons a x ih =>
      rw [selectedV7248Step _ _ _ _ _ (by simp),
        selectedV7250Corner _ h,ih _ (selectedV7250Prefix _ h _),mul_zero,add_zero]
  | cons c l ih =>
    rw [List.cons_append]
    induction x generalizing f with
    | nil => rfl
    | cons a x j =>
      rw [selectedV7248Step _ _ _ _ _ (by simp),
        ih _ (selectedV7250Prefix _ h _) _,j _ (selectedV7250Prefix _ h _),mul_zero,add_zero]

theorem selectedV7250Clean (f : Test248 A E) (h : reduced248 f) :
    clean248 (fun x y => grid248 x y f) :=
  ⟨selectedV7250Horizontal f h,fun l b x y => selectedV7250Vertical f h l b y x⟩

theorem selectedV7250Reduced (F : Bi248 A E) (h : clean248 F) : reduced248 (cut248 F) := by
  intro l z y
  induction l generalizing F with
  | nil =>
    have a : F [z.1] (z.2::z.2::y.map Prod.snd) = 0 := h.2 [] _ _ _
    have b : F [z.1,z.1] (z.2::y.map Prod.snd) = 0 := h.1 [] _ _ _
    rw [List.nil_append,cut248,List.map_cons,a,cut248]
    simp only [b,zero_add]
    exact selectedV7248CutZero _ (fun x t => h.1 [] z.1 x t) _
  | cons a l ih =>
    rw [List.cons_append,cut248,List.map_append,List.map_cons,List.map_cons,
      ih _ (selectedV7248Clean _ h a.1),add_zero]
    exact h.2 (a.2::l.map Prod.snd) z.2 [a.1] _

theorem selectedV7250Projector (f : Test248 A E) :
    round248 (norm248 (round248 (norm248 f))) = round248 (norm248 f) := by
  have h := selectedV7250Clean (norm248 f) (selectedV7248Degenerate f)
  have e : reduced248 (round248 (norm248 f)) := selectedV7250Reduced _ h
  rw [selectedV7248Reduced _ e]
  funext l
  unfold round248
  apply selectedV7248CutEq
  intro a x b y _
  exact selectedV7248Reverse _ h a x b y
end NormalShuffle

section Double
variable (k : ℤ)
def shuffle250 : FilterMap245 (tower250 k) (tower250 k) where
  f := {
    toFun := round250 k
    map_zero' := by
      apply Subtype.ext
      funext m s
      change round248 (0 : Test248 Bool (Index249 m)) = 0
      simpa using selectedV7248Linear (0 : Test248 Bool (Index249 m)) 0
    map_add' := by
      intro f g
      apply Subtype.ext
      funext m s
      change round248 (f.val m s + g.val m s) = round248 (f.val m s) + round248 (g.val m s)
      have e := selectedV7248Linear (f.val m s + g.val m s) (g.val m s)
      rw [add_sub_cancel_right] at e
      exact (eq_sub_iff_add_eq.mp e).symm }
  levels := by
    intro i f a m s p h
    exact selectedV7248Cut _ (selectedV7248Skeleton p) _
      (selectedV7248Grid _ (selectedV7248Skeleton p) _ (a m s p h))
  chain := by
    intro f
    apply Subtype.ext
    funext m s
    change round248 (faces248 (f.val m s)) = faces248 (round248 (f.val m s))
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      cases l with
      | nil => simp [round248,cut248,selectedV7248Row,faces248,f.property.2]
      | cons b l => exact selectedV7248Round _ _ (by simp)

def double250 : FilterMap245 (tower250 k) (tower250 k) where
  f := (shuffle250 k).f.comp (norm250 k).f
  levels := fun i x a => (shuffle250 k).levels i _ ((norm250 k).levels i x a)
  chain := by
    intro x
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,(norm250 k).chain,(shuffle250 k).chain]

theorem selectedV7250DoubleIdem (x : charts250 k) :
    (double250 k).f ((double250 k).f x) = (double250 k).f x :=
  Subtype.ext (funext fun m => funext fun s => selectedV7250Projector (x.val m s))

def contract250 (x : charts250 k) := hom250 k x + prism250 k ((norm250 k).f x)

theorem selectedV7250Contract (x : charts250 k) :
    contract250 k ((tower250 k).delta x) + (tower250 k).delta (contract250 k x) =
      x - (double250 k).f x := by
  have e : hom250 k ((tower250 k).delta x) =
      x - (norm250 k).f x - (tower250 k).delta (hom250 k x) :=
    Subtype.ext (funext fun m => funext fun s => selectedV7248Global (x.val m s))
  have t := selectedV7250Shuffle k ((norm250 k).f x) (((norm250 k).f x).property.2)
  unfold contract250
  rw [map_add,e,(norm250 k).chain,eq_sub_iff_add_eq.mpr (show
    prism250 k ((tower250 k).delta ((norm250 k).f x)) +
      (tower250 k).delta (prism250 k ((norm250 k).f x)) = _ from t)]
  change _ = x - round250 k ((norm250 k).f x)
  abel

theorem selectedV7250DoubleLayer (i : ℤ) :
    layer249 (project250 (double250 k)) (include250 (double250 k)) i := by
  have e (j : ℤ) (x : charts250 k) (h : x ∈ (tower250 k).level j) :
      -contract250 k x ∈ (tower250 k).level j :=
    ((tower250 k).level j).neg_mem (((tower250 k).level j).add_mem
      (selectedV7250Filtered k j x h)
      (selectedV7250PrismLevel k j _ ((norm250 k).levels j _ h)))
  refine ⟨fun x => -contract250 k x,e i,e (i+1),?_⟩
  intro x _
  change (double250 k).f x - x - (tower250 k).delta (-contract250 k x) -
    -contract250 k ((tower250 k).delta x) ∈ _
  rw [map_neg,eq_sub_iff_add_eq.mpr (selectedV7250Contract k x)]
  convert ((tower250 k).level (i+1)).zero_mem using 1
  abel

theorem selectedV7250DoubleInitial (i : ℤ) :
    Function.Bijective (pageMap245 (project250 (double250 k)) 0 i) :=
  selectedV7249Initial _ _ i (selectedV7250DoubleLayer k i)
    (selectedV7250Reverse _ (selectedV7250DoubleIdem k) i)

theorem selectedV7250DoublePages (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower250 k) r i ≃+ Page245 (image250 (double250 k)) r i,
      (∀ i x, e i x = pageMap245 (project250 (double250 k)) r i x) ∧
      ∀ i x, pageD245 (image250 (double250 k)) r i (e i x) =
        e (i+r+1) (pageD245 (tower250 k) r i x) :=
  selectedV7246Comparison _ 0 (selectedV7250DoubleInitial k) r (Nat.zero_le _)
end Double

section Actions
def pull250 (F : Co245 n) := F.comp (dn n)

theorem selectedV7250Positive (F : Co245 n) : signed249 1 (pull250 F) := by
  unfold signed249
  rw [one_smul]
  apply AddMonoidHom.ext
  intro x
  change F (dn n (τ n x)) = F (dn n x)
  rw [selectedV7243Down]

def right250 (A : signed247 p) (F : coc244 q) : signed247 (p+q) :=
  ⟨aw242 A.val (pull246 F).val,(prod242 (co250 A) (pull246 F)).property,
    (selectedV7247Minus _).mpr (by
      have h := selectedV7249Product (-1) 1 A.val (pull246 F).val
        (selectedV7250Sign A) (selectedV7250Positive F.val)
      simpa [signed249] using h)⟩

def left250 (F : coc244 p) (A : signed247 q) : signed247 (p+q) :=
  ⟨aw242 (pull246 F).val A.val,(prod242 (pull246 F) (co250 A)).property,
    (selectedV7247Minus _).mpr (by
      have h := selectedV7249Product 1 (-1) (pull246 F).val A.val
        (selectedV7250Positive F.val) (selectedV7250Sign A)
      simpa [signed249] using h)⟩

theorem selectedV7250Cube :
    cls247 2 (right250 (p := 1) (q := 2) b247 (pair250 b247 b247)) = 0 ∧
    cls247 2 (left250 (p := 2) (q := 1) (pair250 b247 b247) b247) = 0 :=
  ⟨selectedV7247Third _,selectedV7247Third _⟩

theorem selectedV7250Periodic (A : signed247 (n+1)) :
    cls247 (n+4) (right250 (p := n+1) (q := 4) A v245) = period247 n (cls247 n A) := by
  rw [selectedV7247Period]
  apply congrArg (cls247 (n+4))
  apply Subtype.ext
  change aw242 A.val (pull246 v245).val = (times247 _ A).val
  rw [selectedV7247Cup,show (pull246 v245).val = F244.val from AddMonoidHom.ext selectedV7245V]

def class250 : (m : ℕ) → signed247 m → Twist247 (m-1)
  | 0,_ => 0
  | m+1,A => cls247 m A

theorem selectedV7250SignedExact (L : Co242 n) (h : signed249 (-1) L)
    (m : ℕ) (a : m = n+1) (A F : signed247 m)
    (e : ∀ s : Sim231 U m, win242 (del242 L) s (ix242 m) =
      win242 A.val s (ix242 m) - win242 F.val s (ix242 m)) :
    class250 m A = class250 m F := by
  subst m
  change cls247 n A = cls247 n F
  rw [← sub_eq_zero,← map_sub (cls247 n),selectedV7247Exact]
  have t : del242 L = A.val - F.val := by
    apply selectedV7231Ext
    intro s
    have b := e s
    rw [selectedV7242Id,selectedV7242Id,selectedV7242Id] at b
    exact b
  exact ⟨⟨L,(selectedV7247Minus _).mpr (by simpa [signed249] using h)⟩,
    fun x => (DFunLike.congr_fun t x).symm⟩

theorem selectedV7250Ordinary (A F : coc244 (n+1)) (e : class245 _ A = class245 _ F) :
    ∃ L : Co242 n, signed249 1 L ∧ del242 L = (pull246 A).val - (pull246 F).val := by
  rw [← sub_eq_zero,← map_sub,selectedV7245Succ,selectedV7244Exact] at e
  obtain ⟨P,t⟩ := e
  refine ⟨pull250 P,selectedV7250Positive _,?_⟩
  apply AddMonoidHom.ext
  intro x
  change P (dn n (boundary236 U n x)) = (A-F).val (dn (n+1) x)
  rw [← selectedV7240Push,t]

theorem selectedV7250MoveL (F G : closed242 (p+1)) (H : closed242 q)
    (A B' : signed247 (p+1+q)) (a : A.val = aw242 F.val H.val)
    (b : B'.val = aw242 G.val H.val)
    (k j : ℤ) (r : k*j = -1) (g : signed249 j H.val)
    (e : ∃ L : Co242 p, signed249 k L ∧ del242 L = F.val - G.val) :
    class250 _ A = class250 _ B' := by
  obtain ⟨L,h,w⟩ := e
  obtain ⟨W,c,t⟩ := selectedV7249Left k j L H F.val G.val h g w
  rw [r] at c
  apply selectedV7250SignedExact W c _ (by omega)
  intro s
  rw [a,b]
  exact t _ _ _

theorem selectedV7250MoveR (F : closed242 p) (A H : closed242 (q+1))
    (V W : signed247 (p+(q+1))) (a : V.val = aw242 F.val A.val)
    (b : W.val = aw242 F.val H.val)
    (k j : ℤ) (r : k*j = -1) (g : signed249 k F.val)
    (e : ∃ L : Co242 q, signed249 j L ∧ del242 L = A.val - H.val) :
    class250 _ V = class250 _ W := by
  obtain ⟨L,h,w⟩ := e
  obtain ⟨P,c,t⟩ := selectedV7249Right k j F L A.val H.val g h w
  rw [r] at c
  have z : signed249 (-1) ((-1:ℤ)^p • P) := by
    have u : turn243 P = -P := by simpa [signed249] using c
    unfold signed249
    rw [neg_one_smul]
    apply AddMonoidHom.ext
    intro x
    change (-1:ℤ)^p • turn243 P x = -((-1:ℤ)^p • P x)
    rw [u,AddMonoidHom.neg_apply,smul_neg]
  apply selectedV7250SignedExact _ z _ (by omega)
  intro s
  rw [a,b]
  change (-1:ℤ)^p • win242 (del242 P) s _ = _
  rw [t,zsmul_eq_mul,Int.cast_id,← mul_assoc,← mul_pow,neg_one_mul,neg_neg,one_pow,one_mul]

theorem selectedV7250Actions (A B' : signed247 (p+1)) (F G : coc244 q)
    (a : cls247 p A = cls247 p B') (b : class245 q F = class245 q G) :
    class250 _ (right250 A F) = class250 _ (right250 B' G) ∧
    class250 _ (left250 F A) = class250 _ (left250 G B') := by
  have r := selectedV7250MoveL (co250 A) (co250 B') (pull246 F)
    (right250 A F) (right250 B' F) rfl rfl (-1) 1 (by decide)
    (selectedV7250Positive F.val) (selectedV7250Primitive A B' a)
  have l := selectedV7250MoveR (pull246 F) (co250 A) (co250 B')
    (left250 F A) (left250 F B') rfl rfl 1 (-1) (by decide)
    (selectedV7250Positive F.val) (selectedV7250Primitive A B' a)
  cases q with
  | zero =>
    rw [← sub_eq_zero,← map_sub,selectedV7245Bottom,sub_eq_zero] at b
    subst G
    exact ⟨r,l⟩
  | succ q =>
    exact ⟨r.trans (selectedV7250MoveR (co250 B') (pull246 F) (pull246 G)
      _ _ rfl rfl (-1) 1 (by decide) (selectedV7250Sign B') (selectedV7250Ordinary F G b)),
      l.trans (selectedV7250MoveL (pull246 F) (pull246 G) (co250 B')
      _ _ rfl rfl 1 (-1) (by decide) (selectedV7250Sign B') (selectedV7250Ordinary F G b))⟩
end Actions

section TopologicalCut
variable (i : Chord248 n)
theorem selectedV7250RestrictContinuous (b : Bool) : Continuous (restrict250 i b) := by
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  by_cases e : inner250 i j = b
  · simp only [if_pos e]
    exact (continuous_apply j).comp (continuous_subtype_val.comp continuous_subtype_val)
  · simp only [if_neg e]
    exact continuous_const

theorem selectedV7250JoinContinuous :
    Continuous (fun z : piece250 i true × piece250 i false => join250 i z.1 z.2) := by
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  by_cases e : inner250 i j = true
  · simp only [if_pos e]
    exact (continuous_apply j).comp (continuous_subtype_val.comp
      (continuous_subtype_val.comp (continuous_subtype_val.comp continuous_fst)))
  · simp only [if_neg e]
    exact (continuous_apply j).comp (continuous_subtype_val.comp
      (continuous_subtype_val.comp (continuous_subtype_val.comp continuous_snd)))

def facetHomeo250 : facet249 i ≃ₜ piece250 i true × piece250 i false where
  toEquiv := cutEquiv250 i
  continuous_toFun := ((selectedV7250RestrictContinuous i true).prodMk
    (selectedV7250RestrictContinuous i false)).comp (faceEquiv249 i).symm.continuous
  continuous_invFun := (faceEquiv249 i).continuous.comp (selectedV7250JoinContinuous i)

theorem selectedV7250Nested (j : Chord248 n) (w : link249 i) (x : Chord248 n)
    (a : inner250 i j = true) (b : inner250 j x = true) :
    (restrict250 i true w).val.val.val x = w.val.val x := by
  have t : inner250 i x = true := by
    simp only [inner250,decide_eq_true_eq] at a b ⊢
    exact ⟨a.1.trans b.1,b.2.trans a.2⟩
  exact if_pos t
end TopologicalCut

section Characterization
variable {A E : Type}
theorem selectedV7250Fix (F : Bi248 A E) (h : clean248 F) :
    round248 (norm248 (cut248 F)) = cut248 F := by
  rw [selectedV7248Reduced _ (selectedV7250Reduced _ h)]
  funext l
  apply selectedV7248CutEq
  intro a x b y _
  exact selectedV7248Reverse _ h a x b y

theorem selectedV7250Bidegree (k : ℤ) (f : charts250 k) :
    f ∈ (double250 k).f.range ↔
      ∀ m s, ∃ F : Bi248 Bool (Index249 m), clean248 F ∧ f.val m s = cut248 F := by
  constructor
  · rintro ⟨x,rfl⟩ m s
    exact ⟨_,selectedV7250Clean _ (selectedV7248Degenerate (x.val m s)),rfl⟩
  intro h
  refine ⟨f,?_⟩
  apply Subtype.ext
  funext m s
  change round248 (norm248 (f.val m s)) = f.val m s
  obtain ⟨F,a,b⟩ := h m s
  rw [b,selectedV7250Fix F a]

theorem selectedV7250CleanLevel (F : Bi248 Bool E) (h : clean248 F) (p : ℕ) :
    inside248 (skeleton248 p) (cut248 F) ↔
      ∀ a x b y, skeleton248 p (a::x) → F (a::x) (b::y) = 0 := by
  constructor
  · intro e a x b y t
    rw [← selectedV7248Reverse _ h a x b y]
    exact selectedV7248Grid _ (selectedV7248Skeleton p) _ e _ _ t
  intro e
  let G : Bi248 Bool E := fun x y => grid248 x y (cut248 F)
  have a : cut248 G = cut248 F := by
    funext l
    apply selectedV7248CutEq
    intro i x j y _
    exact selectedV7248Reverse _ h i x j y
  rw [← a]
  apply selectedV7248Cut _ (selectedV7248Skeleton p)
  intro x y b
  cases x with
  | nil => rfl
  | cons i x =>
    cases y with
    | nil => rfl
    | cons j y => exact (selectedV7248Reverse _ h i x j y).trans (e i x j y b)
end Characterization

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
#print axioms selectedV7250Invariant
#print axioms selectedV7250Exact
#print axioms selectedV7250Sign
#print axioms selectedV7250Pair
#print axioms selectedV7250Pull
#print axioms selectedV7250Primitive
#print axioms selectedV7250Compare
#print axioms selectedV7250Left
#print axioms selectedV7250Right
#print axioms selectedV7250Rep
#print axioms selectedV7250Cup
#print axioms selectedV7250B
#print axioms selectedV7250C
#print axioms selectedV7250BC
#print axioms selectedV7250Monomial
#print axioms selectedV7250Ring
#print axioms selectedV7250Separate
#print axioms selectedV7250Reassemble
#print axioms selectedV7250Pieces
#print axioms selectedV7250ReadMap
#print axioms selectedV7250ChartMap
#print axioms selectedV7250Trace
#print axioms selectedV7250MapTrace
#print axioms selectedV7250Evaluate
#print axioms selectedV7250Recover
#print axioms selectedV7250Prefix
#print axioms selectedV7250Corner
#print axioms selectedV7250Horizontal
#print axioms selectedV7250Vertical
#print axioms selectedV7250Clean
#print axioms selectedV7250Reduced
#print axioms selectedV7250Projector
#print axioms selectedV7250DoubleIdem
#print axioms selectedV7250Contract
#print axioms selectedV7250DoubleLayer
#print axioms selectedV7250DoubleInitial
#print axioms selectedV7250DoublePages
#print axioms selectedV7250Positive
#print axioms selectedV7250Cube
#print axioms selectedV7250Periodic
#print axioms selectedV7250SignedExact
#print axioms selectedV7250Ordinary
#print axioms selectedV7250MoveL
#print axioms selectedV7250MoveR
#print axioms selectedV7250Actions
#print axioms selectedV7250RestrictContinuous
#print axioms selectedV7250JoinContinuous
#print axioms selectedV7250Nested
#print axioms selectedV7250Fix
#print axioms selectedV7250Bidegree
#print axioms selectedV7250CleanLevel
end
end KUOS.Architecture.QiC60KanV7250
