import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V09

def Retains {X Y V : Type} (f : X → Y) (k : X → V) : Prop :=
  ∀ x y, f x = f y → k x = k y

def Decoder {X Y V : Type} (f : X → Y) (k : X → V) : Prop :=
  ∃ d : Y → V, ∀ x, d (f x) = k x

def Image {X Y : Type} (f : X → Y) := { y : Y // ∃ x, f x = y }

def liftImage {X Y : Type} (f : X → Y) (x : X) : Image f :=
  ⟨f x, ⟨x, rfl⟩⟩

def Separates {X Y V : Type} (f : X → Y) (k : X → V) (x y : X) : Prop :=
  f x = f y ∧ k x ≠ k y

theorem decoder_retains {X Y V : Type} (f : X → Y) (k : X → V) :
    Decoder f k → Retains f k := by
  rintro ⟨d, h⟩ x y e
  exact (h x).symm.trans ((congrArg d e).trans (h y))

theorem image_decoder {X Y V : Type} (f : X → Y) (k : X → V)
    (h : Retains f k) : Decoder (liftImage f) k := by
  let d (y : Image f) : V := k (Classical.choose y.property)
  refine ⟨d, ?_⟩
  intro x
  exact h _ x (Classical.choose_spec (liftImage f x).property)

theorem image_retains {X Y V : Type} (f : X → Y) (k : X → V) :
    Retains f k ↔ Retains (liftImage f) k := by
  constructor
  · intro h x y e
    exact h x y (congrArg Subtype.val e)
  · intro h x y e
    exact h x y (Subtype.ext e)

theorem image_decoder_iff {X Y V : Type} (f : X → Y) (k : X → V) :
    Decoder (liftImage f) k ↔ Retains f k := by
  exact ⟨fun h => (image_retains f k).mpr (decoder_retains _ _ h), image_decoder f k⟩

theorem decoder_unique_on_image {X Y V : Type} (f : X → Y) (k : X → V)
    (d e : Y → V) (hd : ∀ x, d (f x) = k x) (he : ∀ x, e (f x) = k x)
    (x : X) : d (f x) = e (f x) := (hd x).trans (he x).symm

theorem decoder_surjective {X Y V : Type} (f : X → Y) (k : X → V)
    (hs : ∀ y, ∃ x, f x = y) (h : Retains f k) : Decoder f k := by
  refine ⟨fun y => k (Classical.choose (hs y)), ?_⟩
  intro x
  exact h _ x (Classical.choose_spec (hs (f x)))

theorem decoder_surjective_iff {X Y V : Type} (f : X → Y) (k : X → V)
    (hs : ∀ y, ∃ x, f x = y) : Decoder f k ↔ Retains f k :=
  ⟨decoder_retains f k, decoder_surjective f k hs⟩

theorem decoder_with_default {X Y V : Type} (f : X → Y) (k : X → V)
    (v : V) (h : Retains f k) : Decoder f k := by
  classical
  let d (y : Y) : V := if hy : ∃ x, f x = y then k (Classical.choose hy) else v
  refine ⟨d, ?_⟩
  intro x
  have hy : ∃ u, f u = f x := ⟨x, rfl⟩
  unfold d
  rw [dif_pos hy]
  exact h _ x (Classical.choose_spec hy)

theorem retains_identity {X V : Type} (k : X → V) : Retains id k :=
  fun _ _ e => congrArg k e

theorem retain_self_iff_injective {X Y : Type} (f : X → Y) :
    Retains f id ↔ ∀ x y, f x = f y → x = y := Iff.rfl

theorem retains_of_injective {X Y V : Type} (f : X → Y) (k : X → V)
    (h : ∀ x y, f x = f y → x = y) : Retains f k :=
  fun x y e => congrArg k (h x y e)

theorem retains_postcompose_key {X Y V W : Type} (f : X → Y) (k : X → V)
    (g : V → W) (h : Retains f k) : Retains f (fun x => g (k x)) :=
  fun x y e => congrArg g (h x y e)

theorem retains_pair {X Y V W : Type} (f : X → Y) (k : X → V) (l : X → W) :
    Retains f (fun x => (k x, l x)) ↔ Retains f k ∧ Retains f l := by
  constructor
  · intro h
    exact ⟨fun x y e => congrArg Prod.fst (h x y e), fun x y e => congrArg Prod.snd (h x y e)⟩
  · rintro ⟨h, g⟩ x y e
    exact Prod.ext (h x y e) (g x y e)

theorem retains_composite_implies_first {X Y Z V : Type} (f : X → Y)
    (g : Y → Z) (k : X → V) : Retains (fun x => g (f x)) k → Retains f k :=
  fun h x y e => h x y (congrArg g e)

theorem retains_composite_if_second_injective {X Y Z V : Type} (f : X → Y)
    (g : Y → Z) (k : X → V) (hi : ∀ a b, g a = g b → a = b) :
    Retains f k → Retains (fun x => g (f x)) k :=
  fun h x y e => h x y (hi _ _ e)

theorem retains_composite_on_image {X Y Z V : Type} (f : X → Y)
    (g : Y → Z) (k : X → V)
    (hi : ∀ x y, g (f x) = g (f y) → f x = f y) :
    Retains f k ↔ Retains (fun x => g (f x)) k :=
  ⟨fun h x y e => h x y (hi x y e), retains_composite_implies_first f g k⟩

theorem decoder_composite_split {X Y Z V : Type} (f : X → Y)
    (g : Y → Z) (k : X → V) :
    Decoder (fun x => g (f x)) k → Decoder f k := by
  rintro ⟨d, h⟩
  exact ⟨fun y => d (g y), h⟩

theorem decoder_chain {X Y Z V : Type} (f : X → Y) (g : Y → Z)
    (k : X → V) (l : Y → V)
    (h : ∀ x, l (f x) = k x) (hg : Decoder g l) :
    Decoder (fun x => g (f x)) k := by
  obtain ⟨d, hd⟩ := hg
  exact ⟨d, fun x => (hd (f x)).trans (h x)⟩

theorem separation_persists {X Y Z V : Type} (f : X → Y) (g : Y → Z)
    (k : X → V) (x y : X) :
    Separates f k x y → Separates (fun u => g (f u)) k x y :=
  fun h => ⟨congrArg g h.1, h.2⟩

theorem separation_blocks_decoder {X Y V : Type} (f : X → Y) (k : X → V)
    (x y : X) (h : Separates f k x y) : ¬ Decoder f k :=
  fun hd => h.2 (decoder_retains f k hd x y h.1)

theorem separation_blocks_later {X Y Z V : Type} (f : X → Y) (g : Y → Z)
    (k : X → V) (x y : X) (h : Separates f k x y) :
    ¬ Decoder (fun u => g (f u)) k :=
  separation_blocks_decoder _ k x y (separation_persists f g k x y h)

theorem retain_with_side_information {X Y V W : Type} (f : X → Y) (k : X → V)
    (s : X → W) (h : ∀ x y, f x = f y → s x = s y → k x = k y) :
    Retains (fun x => (f x, s x)) k :=
  fun x y e => h x y (congrArg Prod.fst e) (congrArg Prod.snd e)

theorem retain_side_iff {X Y V W : Type} (f : X → Y) (k : X → V) (s : X → W) :
    Retains (fun x => (f x, s x)) k ↔
      ∀ x y, f x = f y → s x = s y → k x = k y :=
  ⟨fun h x y e q => h x y (Prod.ext e q), retain_with_side_information f k s⟩

theorem retain_side_iff_resolves {X Y V W : Type} (f : X → Y) (k : X → V) (s : X → W) :
    Retains (fun x => (f x, s x)) k ↔
      ∀ x y, Separates f k x y → s x ≠ s y := by
  constructor
  · intro h x y q e
    exact q.2 (h x y (Prod.ext q.1 e))
  · intro h
    apply retain_with_side_information
    intro x y e q
    exact Classical.byContradiction (fun hn => h x y ⟨e, hn⟩ q)

theorem no_new_information_from_endpoint {X Y V W : Type} (f : X → Y)
    (k : X → V) (s : Y → W) :
    Retains (fun x => (f x, s (f x))) k ↔ Retains f k := by
  constructor
  · intro h x y e
    exact h x y (Prod.ext e (congrArg s e))
  · intro h x y e
    exact h x y (congrArg Prod.fst e)

theorem no_decoder_from_endpoint_relabel {X Y V W : Type} (f : X → Y)
    (k : X → V) (s : Y → W) :
    Decoder (fun x => (f x, s (f x))) k → Decoder f k :=
  decoder_composite_split f (fun y => (y, s y)) k

theorem protected_prestate {X Y V : Type} (f : X → Y) (k : X → V) :
    Decoder (fun x => (f x, k x)) k := ⟨Prod.snd, fun _ => rfl⟩

def eraseBit (x : Bool × Bool) : Bool := x.1
def memoryBit (x : Bool × Bool) : Bool := x.2
theorem erase_retains_first : Decoder eraseBit Prod.fst := ⟨id, fun _ => rfl⟩
theorem erase_loses_second : Separates eraseBit memoryBit (true, true) (true, false) :=
  ⟨rfl, by decide⟩
theorem no_reconstruct_second : ¬ Decoder eraseBit memoryBit :=
  separation_blocks_decoder _ _ _ _ erase_loses_second
theorem retained_side_restores_second : Decoder (fun x => (eraseBit x, memoryBit x)) memoryBit :=
  protected_prestate eraseBit memoryBit
theorem noninjective_retention : Retains eraseBit Prod.fst ∧
    ¬ (∀ x y, eraseBit x = eraseBit y → x = y) := by
  refine ⟨decoder_retains _ _ erase_retains_first, ?_⟩
  intro h
  have he : (true : Bool) = false := congrArg Prod.snd (h (true,true) (true,false) rfl)
  contradiction

def erased (_ : Bool) : Unit := ()
theorem nonempty_equal_endpoint_no_history :
    Separates erased id true false := ⟨rfl, by decide⟩
theorem no_left_inverse_erased : ¬ Decoder erased id :=
  separation_blocks_decoder _ _ _ _ nonempty_equal_endpoint_no_history
theorem no_later_injective_recovery : ¬ Decoder (fun x => (id : Unit → Unit) (erased x)) id :=
  separation_blocks_later erased id id true false nonempty_equal_endpoint_no_history

theorem image_not_full_decoder :
    Retains (fun (x : Empty) => x) (fun (x : Empty) => x) ∧
    ¬ Decoder (fun (_x : Empty) => ()) (fun (x : Empty) => x) := by
  refine ⟨retains_identity id, ?_⟩
  rintro ⟨d, _⟩
  exact (d ()).elim

def Changes {X Y : Type} (f : X → Y) : Prop := ∃ x y, f x ≠ f y
theorem changes_iff_nonconstant {X Y : Type} (f : X → Y) :
    Changes f ↔ ¬ (∀ x y, f x = f y) := by
  constructor
  · rintro ⟨x, y, h⟩ hn
    exact h (hn x y)
  · intro h
    apply Classical.byContradiction
    intro hn
    apply h
    intro x y
    exact Classical.byContradiction (fun ne => hn ⟨x,y,ne⟩)

theorem nonidentity_continuation : Changes (fun b : Bool => Bool.not b) ∧
    (∀ b : Bool, Bool.not b ≠ b) := by
  refine ⟨⟨false,true,by decide⟩, ?_⟩
  intro b
  cases b <;> decide

theorem loss_and_variation : Changes eraseBit ∧ ¬ Decoder eraseBit memoryBit :=
  ⟨⟨(false,false),(true,false),by decide⟩, no_reconstruct_second⟩

def Carries {X Y V : Type} (R : X → Y → Prop) (k : X → V) (l : Y → V) : Prop :=
  ∀ x y, R x y → k x = l y

def RelComp {X Y Z : Type} (R : X → Y → Prop) (S : Y → Z → Prop)
    (x : X) (z : Z) : Prop := ∃ y, R x y ∧ S y z

theorem carries_merger {X Y V : Type} (R : X → Y → Prop) (k : X → V) (l : Y → V)
    (h : Carries R k l) (x x' : X) (y : Y) (hx : R x y) (hx' : R x' y) :
    k x = k x' := (h x y hx).trans (h x' y hx').symm

theorem carries_branch {X Y V : Type} (R : X → Y → Prop) (k : X → V) (l : Y → V)
    (h : Carries R k l) (x : X) (y y' : Y) (hy : R x y) (hy' : R x y') :
    l y = l y' := (h x y hy).symm.trans (h x y' hy')

theorem carries_comp {X Y Z V : Type} (R : X → Y → Prop) (S : Y → Z → Prop)
    (k : X → V) (l : Y → V) (m : Z → V)
    (h : Carries R k l) (g : Carries S l m) : Carries (RelComp R S) k m := by
  rintro x z ⟨y, hr, hs⟩
  exact (h x y hr).trans (g y z hs)

theorem carries_graph_iff {X Y V : Type} (f : X → Y) (k : X → V) (l : Y → V) :
    Carries (fun x y => f x = y) k l ↔ ∀ x, l (f x) = k x := by
  constructor
  · intro h x
    exact (h x (f x) rfl).symm
  · intro h x y e
    exact e ▸ (h x).symm

theorem carries_empty_vacuous {X Y V : Type} (k : X → V) (l : Y → V) :
    Carries (fun _ _ => False) k l := fun _ _ h => False.elim h

theorem preserves_nonidentity_relation :
    Carries (fun (x y : Bool × Bool) => x.1 = y.1) Prod.fst Prod.fst ∧
    (∃ x y : Bool × Bool, x.1 = y.1 ∧ x ≠ y) := by
  refine ⟨fun _ _ h => h, ⟨(true,true),(true,false), rfl, ?_⟩⟩
  intro e
  have he : (true : Bool) = false := congrArg Prod.snd e
  contradiction

end Madhyamaka.Ch27V09
#print axioms Madhyamaka.Ch27V09.decoder_retains
#print axioms Madhyamaka.Ch27V09.image_decoder
#print axioms Madhyamaka.Ch27V09.image_retains
#print axioms Madhyamaka.Ch27V09.image_decoder_iff
#print axioms Madhyamaka.Ch27V09.decoder_unique_on_image
#print axioms Madhyamaka.Ch27V09.decoder_surjective
#print axioms Madhyamaka.Ch27V09.decoder_surjective_iff
#print axioms Madhyamaka.Ch27V09.decoder_with_default
#print axioms Madhyamaka.Ch27V09.retains_identity
#print axioms Madhyamaka.Ch27V09.retain_self_iff_injective
#print axioms Madhyamaka.Ch27V09.retains_of_injective
#print axioms Madhyamaka.Ch27V09.retains_postcompose_key
#print axioms Madhyamaka.Ch27V09.retains_pair
#print axioms Madhyamaka.Ch27V09.retains_composite_implies_first
#print axioms Madhyamaka.Ch27V09.retains_composite_if_second_injective
#print axioms Madhyamaka.Ch27V09.retains_composite_on_image
#print axioms Madhyamaka.Ch27V09.decoder_composite_split
#print axioms Madhyamaka.Ch27V09.decoder_chain
#print axioms Madhyamaka.Ch27V09.separation_persists
#print axioms Madhyamaka.Ch27V09.separation_blocks_decoder
#print axioms Madhyamaka.Ch27V09.separation_blocks_later
#print axioms Madhyamaka.Ch27V09.retain_with_side_information
#print axioms Madhyamaka.Ch27V09.retain_side_iff
#print axioms Madhyamaka.Ch27V09.retain_side_iff_resolves
#print axioms Madhyamaka.Ch27V09.no_new_information_from_endpoint
#print axioms Madhyamaka.Ch27V09.no_decoder_from_endpoint_relabel
#print axioms Madhyamaka.Ch27V09.protected_prestate
#print axioms Madhyamaka.Ch27V09.erase_retains_first
#print axioms Madhyamaka.Ch27V09.erase_loses_second
#print axioms Madhyamaka.Ch27V09.no_reconstruct_second
#print axioms Madhyamaka.Ch27V09.retained_side_restores_second
#print axioms Madhyamaka.Ch27V09.noninjective_retention
#print axioms Madhyamaka.Ch27V09.nonempty_equal_endpoint_no_history
#print axioms Madhyamaka.Ch27V09.no_left_inverse_erased
#print axioms Madhyamaka.Ch27V09.no_later_injective_recovery
#print axioms Madhyamaka.Ch27V09.image_not_full_decoder
#print axioms Madhyamaka.Ch27V09.changes_iff_nonconstant
#print axioms Madhyamaka.Ch27V09.nonidentity_continuation
#print axioms Madhyamaka.Ch27V09.loss_and_variation
#print axioms Madhyamaka.Ch27V09.carries_merger
#print axioms Madhyamaka.Ch27V09.carries_branch
#print axioms Madhyamaka.Ch27V09.carries_comp
#print axioms Madhyamaka.Ch27V09.carries_graph_iff
#print axioms Madhyamaka.Ch27V09.carries_empty_vacuous
#print axioms Madhyamaka.Ch27V09.preserves_nonidentity_relation
