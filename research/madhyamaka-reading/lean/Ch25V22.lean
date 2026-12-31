import Lean
namespace Madhyamaka.Ch25V22
#eval Lean.versionString

def Upper {A : Type} (r : A → A → Prop) (S : A → Prop) (b : A) : Prop :=
  ∀ x, S x → r x b
def Bounded {A : Type} (r : A → A → Prop) (S : A → Prop) : Prop :=
  ∃ b, Upper r S b
def Greatest {A : Type} (r : A → A → Prop) (S : A → Prop) (b : A) : Prop :=
  S b ∧ Upper r S b
def HasGreatest {A : Type} (r : A → A → Prop) (S : A → Prop) : Prop :=
  ∃ b, Greatest r S b
def Maximal {A : Type} (r : A → A → Prop) (S : A → Prop) (b : A) : Prop :=
  S b ∧ ∀ x, S x → r b x → r x b
def HasInfiniteSequence {A : Type} (S : A → Prop) : Prop :=
  ∃ f : Nat → A, Function.Injective f ∧ ∀ n, S (f n)
def FiniteCovered {A : Type} (S : A → Prop) : Prop :=
  ∃ xs : List A, ∀ x, S x → x ∈ xs

theorem greatest_bounded {A : Type} {r : A → A → Prop} {S : A → Prop}
    (h : HasGreatest r S) : Bounded r S := by
  obtain ⟨b,hb⟩ := h
  exact ⟨b,hb.2⟩
theorem greatest_maximal {A : Type} {r : A → A → Prop} {S : A → Prop} {b : A}
    (h : Greatest r S b) : Maximal r S b := ⟨h.1,fun x hx _ => h.2 x hx⟩
theorem greatest_unique {A : Type} {r : A → A → Prop} {S : A → Prop}
    (anti : ∀ x y, r x y → r y x → x = y) {a b : A}
    (h : Greatest r S a) (k : Greatest r S b) : a = b :=
  anti a b (k.2 a h.1) (h.2 b k.1)
theorem upper_mono {A : Type} {r : A → A → Prop} {S T : A → Prop} {b : A}
    (incl : ∀ x, S x → T x) (h : Upper r T b) : Upper r S b :=
  fun x hx => h x (incl x hx)
theorem bounded_mono {A : Type} {r : A → A → Prop} {S T : A → Prop}
    (incl : ∀ x, S x → T x) (h : Bounded r T) : Bounded r S := by
  obtain ⟨b,hb⟩ := h
  exact ⟨b,upper_mono incl hb⟩
theorem maximal_is_greatest_if_total {A : Type} {r : A → A → Prop} {S : A → Prop}
    (total : ∀ x y, r x y ∨ r y x) {b : A}
    (h : Maximal r S b) : Greatest r S b := by
  refine ⟨h.1,?_⟩
  intro x hx
  exact (total x b).elim id (h.2 x hx)
theorem upper_extends {A : Type} {r : A → A → Prop} {S : A → Prop}
    (trans : ∀ x y z, r x y → r y z → r x z) {a b : A}
    (h : Upper r S a) (k : r a b) : Upper r S b := fun x hx => trans x a b (h x hx) k

def Full {A : Type} : A → Prop := fun _ => True
def EmptySet {A : Type} : A → Prop := fun _ => False
theorem empty_bounded {A : Type} (r : A → A → Prop) (b : A) : Bounded r EmptySet :=
  ⟨b,fun _ h => False.elim h⟩
theorem empty_no_greatest {A : Type} (r : A → A → Prop) : ¬ HasGreatest r EmptySet :=
  fun ⟨_,h⟩ => h.1
theorem empty_finite {A : Type} : FiniteCovered (EmptySet : A → Prop) :=
  ⟨[],fun _ h => False.elim h⟩
theorem no_bound_if_no_objects : ¬ Bounded (fun _ _ : Empty => True) EmptySet :=
  fun ⟨b,_⟩ => nomatch b
theorem singleton_greatest {A : Type} (r : A → A → Prop) (a : A) (h : r a a) :
    Greatest r (fun x => x = a) a :=
  ⟨rfl,fun _ e => e.symm ▸ h⟩
def NatLE (a b : Nat) : Prop := a ≤ b
def ReverseNatLE (a b : Nat) : Prop := b ≤ a

theorem nat_no_bound : ¬ Bounded NatLE Full := by
  intro ⟨b,h⟩
  have e := h (b+1) True.intro
  unfold NatLE at e
  omega
theorem nat_no_greatest : ¬ HasGreatest NatLE Full := fun h => nat_no_bound (greatest_bounded h)
theorem nat_infinite : HasInfiniteSequence (Full : Nat → Prop) :=
  ⟨id,fun _ _ e => e,fun _ => True.intro⟩
theorem reverse_nat_greatest : Greatest ReverseNatLE Full 0 :=
  ⟨True.intro,fun x _ => Nat.zero_le x⟩
theorem same_carrier_different_bound :
    ¬ Bounded NatLE Full ∧ Bounded ReverseNatLE Full :=
  ⟨nat_no_bound,⟨0,reverse_nat_greatest.2⟩⟩
theorem identity_bijection_not_order_preserving :
    (Function.Injective (id : Nat → Nat) ∧ Function.Surjective (id : Nat → Nat)) ∧
    ¬ (∀ x y, NatLE x y → ReverseNatLE (id x) (id y)) := by
  refine ⟨⟨fun _ _ h => h,fun x => ⟨x,rfl⟩⟩,?_⟩
  intro h
  have bad := h 0 1 (by change 0 ≤ 1; decide)
  change 1 ≤ 0 at bad
  omega

def TopLE : Option Nat → Option Nat → Prop
  | _, none => True
  | none, some _ => False
  | some a, some b => a ≤ b

theorem top_refl (x : Option Nat) : TopLE x x := by cases x <;> simp [TopLE]
theorem top_trans (x y z : Option Nat) (h : TopLE x y) (k : TopLE y z) : TopLE x z := by
  cases x <;> cases y <;> cases z <;> simp_all [TopLE]
  omega
theorem top_anti (x y : Option Nat) (h : TopLE x y) (k : TopLE y x) : x = y := by
  cases x <;> cases y <;> simp_all [TopLE]
  omega
theorem top_greatest : Greatest TopLE Full none := ⟨True.intro,fun _ _ => True.intro⟩
def NatPart : Option Nat → Prop := fun x => ∃ n, x = some n
theorem nat_part_bounded : Bounded TopLE NatPart := ⟨none,fun _ _ => True.intro⟩
theorem nat_part_no_greatest : ¬ HasGreatest TopLE NatPart := by
  intro ⟨b,⟨⟨n,e⟩,h⟩⟩
  subst b
  have bad := h (some (n+1)) ⟨n+1,rfl⟩
  change n+1 ≤ n at bad
  omega
theorem nat_part_infinite : HasInfiniteSequence NatPart :=
  ⟨some,fun _ _ e => Option.some.inj e,fun n => ⟨n,rfl⟩⟩
theorem top_full_infinite : HasInfiniteSequence (Full : Option Nat → Prop) :=
  ⟨some,fun _ _ e => Option.some.inj e,fun _ => True.intro⟩
theorem infinite_bounded_no_greatest :
    HasInfiniteSequence NatPart ∧ Bounded TopLE NatPart ∧ ¬ HasGreatest TopLE NatPart :=
  ⟨nat_part_infinite,nat_part_bounded,nat_part_no_greatest⟩
theorem infinite_with_greatest : HasInfiniteSequence (Full : Option Nat → Prop) ∧
    HasGreatest TopLE Full := ⟨top_full_infinite,⟨none,top_greatest⟩⟩

def EqOrder (a b : Bool) : Prop := a = b
theorem eq_order_refl (b : Bool) : EqOrder b b := rfl
theorem eq_order_trans {a b c : Bool} (h : EqOrder a b) (k : EqOrder b c) : EqOrder a c := h.trans k
theorem eq_order_anti {a b : Bool} (h : EqOrder a b) (_k : EqOrder b a) : a = b := h
theorem bool_finite : FiniteCovered (Full : Bool → Prop) := by
  refine ⟨[false,true],?_⟩
  intro x _
  cases x <;> simp
theorem eq_order_all_maximal (b : Bool) : Maximal EqOrder Full b :=
  ⟨True.intro,fun _ _ h => h.symm⟩
theorem eq_order_unbounded : ¬ Bounded EqOrder Full := by
  intro ⟨b,h⟩
  have e : false = true := (h false True.intro).trans (h true True.intro).symm
  cases e
theorem finite_not_bounded : FiniteCovered (Full : Bool → Prop) ∧
    ¬ Bounded EqOrder Full := ⟨bool_finite,eq_order_unbounded⟩
theorem maximal_not_greatest : Maximal EqOrder Full false ∧
    ¬ Greatest EqOrder Full false :=
  ⟨eq_order_all_maximal false,fun h => eq_order_unbounded ⟨false,h.2⟩⟩

def Image {A B : Type} (f : A → B) (S : A → Prop) (y : B) : Prop :=
  ∃ x, S x ∧ f x = y
def OrderPreserving {A B : Type} (r : A → A → Prop) (s : B → B → Prop) (f : A → B) : Prop :=
  ∀ x y, r x y → s (f x) (f y)
def OrderReflecting {A B : Type} (r : A → A → Prop) (s : B → B → Prop) (f : A → B) : Prop :=
  ∀ x y, s (f x) (f y) → r x y

theorem map_upper {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} {a : A}
    (mono : OrderPreserving r s f) (h : Upper r S a) : Upper s (Image f S) (f a) := by
  intro y ⟨x,hx,e⟩
  exact e ▸ mono x a (h x hx)
theorem reflect_upper {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} {a : A}
    (reflect : OrderReflecting r s f) (h : Upper s (Image f S) (f a)) : Upper r S a :=
  fun x hx => reflect x a (h (f x) ⟨x,hx,rfl⟩)
theorem map_bounded {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} (mono : OrderPreserving r s f) (h : Bounded r S) :
    Bounded s (Image f S) := by
  obtain ⟨a,ha⟩ := h
  exact ⟨f a,map_upper mono ha⟩
theorem reflect_bounded_surj {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} (reflect : OrderReflecting r s f) (surj : Function.Surjective f)
    (h : Bounded s (Image f S)) : Bounded r S := by
  obtain ⟨b,hb⟩ := h
  obtain ⟨a,e⟩ := surj b
  exact ⟨a,reflect_upper reflect (e.symm ▸ hb)⟩
theorem bounded_iff_order_equiv {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} (mono : OrderPreserving r s f)
    (reflect : OrderReflecting r s f) (surj : Function.Surjective f) :
    Bounded r S ↔ Bounded s (Image f S) :=
  ⟨map_bounded mono,reflect_bounded_surj reflect surj⟩
theorem map_greatest {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} {a : A} (mono : OrderPreserving r s f)
    (h : Greatest r S a) : Greatest s (Image f S) (f a) :=
  ⟨⟨a,h.1,rfl⟩,map_upper mono h.2⟩
theorem greatest_iff_order_reflection {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} (mono : OrderPreserving r s f)
    (reflect : OrderReflecting r s f) : HasGreatest r S ↔ HasGreatest s (Image f S) := by
  constructor
  · intro ⟨a,ha⟩
    exact ⟨f a,map_greatest mono ha⟩
  · intro ⟨b,⟨⟨a,ha,e⟩,hb⟩⟩
    exact ⟨a,ha,reflect_upper reflect (e.symm ▸ hb)⟩
theorem some_preserves_nat : OrderPreserving NatLE TopLE some := fun _ _ h => h
theorem some_reflects_nat : OrderReflecting NatLE TopLE some := fun _ _ h => h
theorem image_some_full (x : Option Nat) : Image some Full x ↔ NatPart x :=
  ⟨fun ⟨n,_,e⟩ => ⟨n,e.symm⟩,fun ⟨n,e⟩ => ⟨n,True.intro,e.symm⟩⟩
theorem embedding_not_reflecting_boundedness :
    OrderPreserving NatLE TopLE some ∧ OrderReflecting NatLE TopLE some ∧
      ¬ Bounded NatLE Full ∧ Bounded TopLE (Image some Full) :=
  ⟨some_preserves_nat,some_reflects_nat,nat_no_bound,⟨none,fun _ _ => True.intro⟩⟩

def Claims {A : Type} (applicable : Prop) (r : A → A → Prop) (S : A → Prop) : Prop × Prop :=
  (applicable ∧ Bounded r S, applicable ∧ ¬ Bounded r S)
theorem not_applicable_neither {A : Type} (r : A → A → Prop) (S : A → Prop) (h : ¬ False) :
    ¬ (Claims False r S).1 ∧ ¬ (Claims False r S).2 :=
  ⟨fun p => h p.1,fun p => h p.1⟩
theorem applicable_not_conflict {A : Type} (r : A → A → Prop) (S : A → Prop) :
    ¬ ((Claims True r S).1 ∧ (Claims True r S).2) := fun h => h.2.2 h.1.2
theorem applicable_exhaustive {A : Type} (r : A → A → Prop) (S : A → Prop) :
    (Claims True r S).1 ∨ (Claims True r S).2 := by
  classical
  by_cases h : Bounded r S
  · exact Or.inl ⟨True.intro,h⟩
  · exact Or.inr ⟨True.intro,h⟩
theorem nat_bounded_nonempty_greatest_aux (S : Nat → Prop) (n : Nat)
    (h : ∀ x, S x → x ≤ n) (ex : ∃ x, S x) : HasGreatest NatLE S := by
  classical
  induction n with
  | zero =>
    obtain ⟨x,hx⟩ := ex
    have e : x = 0 := by have := h x hx; omega
    exact ⟨0,e ▸ hx,h⟩
  | succ n ih =>
    by_cases e : S (n+1)
    · exact ⟨n+1,e,h⟩
    · apply ih
      intro x hx
      have hx' := h x hx
      have ne : x ≠ n+1 := fun k => e (k ▸ hx)
      omega
theorem nat_bounded_nonempty_greatest (S : Nat → Prop) (h : Bounded NatLE S)
    (ex : ∃ x, S x) : HasGreatest NatLE S := by
  obtain ⟨n,h⟩ := h
  exact nat_bounded_nonempty_greatest_aux S n h ex
theorem finite_list_nat_bound (xs : List Nat) : ∃ b, ∀ x, x ∈ xs → x ≤ b := by
  induction xs with
  | nil => exact ⟨0,fun _ h => False.elim (by simp at h)⟩
  | cons a xs ih =>
    obtain ⟨b,hb⟩ := ih
    refine ⟨max a b,?_⟩
    intro x hx
    simp only [List.mem_cons] at hx
    rcases hx with e|hm
    · omega
    · have := hb x hm
      omega
theorem finite_nat_bounded {S : Nat → Prop} (h : FiniteCovered S) : Bounded NatLE S := by
  obtain ⟨xs,hxs⟩ := h
  obtain ⟨b,hb⟩ := finite_list_nat_bound xs
  exact ⟨b,fun x hx => hb x (hxs x hx)⟩
theorem finite_nat_nonempty_greatest {S : Nat → Prop} (h : FiniteCovered S) (ex : ∃ x, S x) :
    HasGreatest NatLE S := nat_bounded_nonempty_greatest S (finite_nat_bounded h) ex
theorem no_uniform_carrier_only_classifier (j : Prop) :
    ¬ ((j ↔ HasGreatest NatLE Full) ∧ (j ↔ HasGreatest ReverseNatLE Full)) := by
  intro h
  exact nat_no_greatest (h.1.mp (h.2.mpr ⟨0,reverse_nat_greatest⟩))

def Cofinal {A B : Type} (s : B → B → Prop) (f : A → B) : Prop :=
  ∀ b, ∃ a, s b (f a)
theorem reflect_bounded_cofinal {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} (reflect : OrderReflecting r s f)
    (trans : ∀ x y z, s x y → s y z → s x z) (cof : Cofinal s f)
    (h : Bounded s (Image f S)) : Bounded r S := by
  obtain ⟨b,hb⟩ := h
  obtain ⟨a,ha⟩ := cof b
  exact ⟨a,reflect_upper reflect (upper_extends trans hb ha)⟩
theorem some_not_cofinal : ¬ Cofinal TopLE some := by
  intro h
  obtain ⟨a,e⟩ := h none
  exact e
theorem bounded_iff_cofinal_embedding {A B : Type} {r : A → A → Prop} {s : B → B → Prop}
    {f : A → B} {S : A → Prop} (mono : OrderPreserving r s f) (reflect : OrderReflecting r s f)
    (trans : ∀ x y z, s x y → s y z → s x z) (cof : Cofinal s f) :
    Bounded r S ↔ Bounded s (Image f S) :=
  ⟨map_bounded mono,reflect_bounded_cofinal reflect trans cof⟩
def Double (n : Nat) : Nat := 2*n
theorem double_cofinal : Cofinal NatLE Double := by
  intro b
  exact ⟨b,by unfold NatLE Double; omega⟩
theorem double_not_surjective : ¬ Function.Surjective Double := by
  intro h
  obtain ⟨a,e⟩ := h 1
  unfold Double at e
  omega
theorem double_preserves : OrderPreserving NatLE NatLE Double := by
  intro a b h
  unfold NatLE Double at *
  omega
theorem double_reflects : OrderReflecting NatLE NatLE Double := by
  intro a b h
  unfold NatLE Double at *
  omega
theorem double_reflects_bounds (S : Nat → Prop) : Bounded NatLE S ↔
    Bounded NatLE (Image Double S) :=
  bounded_iff_cofinal_embedding double_preserves double_reflects
    (fun _ _ _ h k => Nat.le_trans h k) double_cofinal

end Madhyamaka.Ch25V22
#print axioms Madhyamaka.Ch25V22.greatest_bounded
#print axioms Madhyamaka.Ch25V22.greatest_maximal
#print axioms Madhyamaka.Ch25V22.greatest_unique
#print axioms Madhyamaka.Ch25V22.upper_mono
#print axioms Madhyamaka.Ch25V22.bounded_mono
#print axioms Madhyamaka.Ch25V22.maximal_is_greatest_if_total
#print axioms Madhyamaka.Ch25V22.upper_extends
#print axioms Madhyamaka.Ch25V22.empty_bounded
#print axioms Madhyamaka.Ch25V22.empty_no_greatest
#print axioms Madhyamaka.Ch25V22.empty_finite
#print axioms Madhyamaka.Ch25V22.no_bound_if_no_objects
#print axioms Madhyamaka.Ch25V22.singleton_greatest
#print axioms Madhyamaka.Ch25V22.nat_no_bound
#print axioms Madhyamaka.Ch25V22.nat_no_greatest
#print axioms Madhyamaka.Ch25V22.nat_infinite
#print axioms Madhyamaka.Ch25V22.reverse_nat_greatest
#print axioms Madhyamaka.Ch25V22.same_carrier_different_bound
#print axioms Madhyamaka.Ch25V22.identity_bijection_not_order_preserving
#print axioms Madhyamaka.Ch25V22.top_refl
#print axioms Madhyamaka.Ch25V22.top_trans
#print axioms Madhyamaka.Ch25V22.top_anti
#print axioms Madhyamaka.Ch25V22.top_greatest
#print axioms Madhyamaka.Ch25V22.nat_part_bounded
#print axioms Madhyamaka.Ch25V22.nat_part_no_greatest
#print axioms Madhyamaka.Ch25V22.nat_part_infinite
#print axioms Madhyamaka.Ch25V22.top_full_infinite
#print axioms Madhyamaka.Ch25V22.infinite_bounded_no_greatest
#print axioms Madhyamaka.Ch25V22.infinite_with_greatest
#print axioms Madhyamaka.Ch25V22.eq_order_refl
#print axioms Madhyamaka.Ch25V22.eq_order_trans
#print axioms Madhyamaka.Ch25V22.eq_order_anti
#print axioms Madhyamaka.Ch25V22.bool_finite
#print axioms Madhyamaka.Ch25V22.eq_order_all_maximal
#print axioms Madhyamaka.Ch25V22.eq_order_unbounded
#print axioms Madhyamaka.Ch25V22.finite_not_bounded
#print axioms Madhyamaka.Ch25V22.maximal_not_greatest
#print axioms Madhyamaka.Ch25V22.map_upper
#print axioms Madhyamaka.Ch25V22.reflect_upper
#print axioms Madhyamaka.Ch25V22.map_bounded
#print axioms Madhyamaka.Ch25V22.reflect_bounded_surj
#print axioms Madhyamaka.Ch25V22.bounded_iff_order_equiv
#print axioms Madhyamaka.Ch25V22.map_greatest
#print axioms Madhyamaka.Ch25V22.greatest_iff_order_reflection
#print axioms Madhyamaka.Ch25V22.some_preserves_nat
#print axioms Madhyamaka.Ch25V22.some_reflects_nat
#print axioms Madhyamaka.Ch25V22.image_some_full
#print axioms Madhyamaka.Ch25V22.embedding_not_reflecting_boundedness
#print axioms Madhyamaka.Ch25V22.not_applicable_neither
#print axioms Madhyamaka.Ch25V22.applicable_not_conflict
#print axioms Madhyamaka.Ch25V22.applicable_exhaustive
#print axioms Madhyamaka.Ch25V22.nat_bounded_nonempty_greatest_aux
#print axioms Madhyamaka.Ch25V22.nat_bounded_nonempty_greatest
#print axioms Madhyamaka.Ch25V22.finite_list_nat_bound
#print axioms Madhyamaka.Ch25V22.finite_nat_bounded
#print axioms Madhyamaka.Ch25V22.finite_nat_nonempty_greatest
#print axioms Madhyamaka.Ch25V22.no_uniform_carrier_only_classifier
#print axioms Madhyamaka.Ch25V22.reflect_bounded_cofinal
#print axioms Madhyamaka.Ch25V22.some_not_cofinal
#print axioms Madhyamaka.Ch25V22.bounded_iff_cofinal_embedding
#print axioms Madhyamaka.Ch25V22.double_cofinal
#print axioms Madhyamaka.Ch25V22.double_not_surjective
#print axioms Madhyamaka.Ch25V22.double_preserves
#print axioms Madhyamaka.Ch25V22.double_reflects
#print axioms Madhyamaka.Ch25V22.double_reflects_bounds
