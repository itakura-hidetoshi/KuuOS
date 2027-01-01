import KUOS.Architecture.KanshoCofinalV4

/-!
Direct sums, integral sheet data and representable tests for stack restriction.
Copyright Hidetoshi Itakura. Apache-2.0.
The top in openai/math a2bbc6fd79ca59f967fa6599169d1e688ca75185
WD/Filtration.lean is a subquotient. A splitting is additional structure.
Here the local finiteness test need only be made on primitive representatives.
-/
namespace KUOS.Architecture.KanshoDirectV5
open KUOS.Architecture.KanshoKernelDepthV2
open KUOS.Architecture.KanshoCenteredV3
open KUOS.Architecture.KanshoCofinalV4
open KUOS.Architecture.QiC60KanV7248
set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 16384

section Direct
variable {A : Type} [AddCommGroup A] (T : A →+ A) (P : ℕ → A →+ A)

/-- Each test reads exactly its own block. -/
def separate := ∀ i k : ℕ, ∀ x : A, P i (P k x) = if i = k then P k x else 0

def finiteBlocks : AddSubgroup A where
  carrier := {x | ∃ n : ℕ, ∀ i ≥ n, P i x = 0}
  zero_mem' := ⟨0,fun i _ => map_zero (P i)⟩
  add_mem' := by
    rintro a b ⟨n,h⟩ ⟨m,g⟩
    exact ⟨max n m,fun i hi => by rw [map_add,h i (le_trans (le_max_left _ _) hi),
      g i (le_trans (le_max_right _ _) hi),add_zero]⟩
  neg_mem' := by
    rintro x ⟨n,h⟩
    exact ⟨n,fun i hi => by rw [map_neg,h i hi,neg_zero]⟩

theorem blockSupport (all : spansAll T) (comm : ∀ i x, P i (T x) = T (P i x))
    (heads : ∀ m x, primitive T m x → x ∈ finiteBlocks P)
    (j : ℤ) (x : A) (hx : x ∈ center T j) : x ∈ finiteBlocks P := by
  rw [all j] at hx
  apply hx
  intro m i w a ha
  clear w
  induction i with
  | zero => exact heads m a ha
  | succ i ih =>
    obtain ⟨n,h⟩ := ih
    refine ⟨n,fun k hk => ?_⟩
    rw [power,comm,h k hk,map_zero]

def decomposition (x : A) (c : ℕ → A) :=
  (∀ i, P i (c i) = c i) ∧ ∃ n : ℕ, (∀ i ≥ n, c i = 0) ∧
    (∑ i ∈ Finset.range n, c i) = x

theorem blockRead (ortho : separate P) (c : ℕ → A) (fixes : ∀ i, P i (c i) = c i)
    (n : ℕ) (tail : ∀ i ≥ n, c i = 0) (k : ℕ) :
    P k (∑ i ∈ Finset.range n, c i) = c k := by
  have off (i : ℕ) (ne : i ≠ k) : P k (c i) = 0 := by
    exact (congrArg (P k) (fixes i).symm).trans
      ((ortho k i _).trans (if_neg (Ne.symm ne)))
  rw [map_sum]
  by_cases h : k < n
  · rw [Finset.sum_eq_single_of_mem k (Finset.mem_range.mpr h) (fun i _ ne => off i ne)]
    exact fixes k
  · rw [tail k (Nat.le_of_not_lt h)]
    exact Finset.sum_eq_zero fun i hi => off i (by
      have lt := Finset.mem_range.mp hi
      omega)

theorem uniqueBlocks (ortho : separate P) (detect : ∀ a b, (∀ i, P i a = P i b) → a = b)
    (x : A) (hx : x ∈ finiteBlocks P) : ∃! c, decomposition P x c := by
  obtain ⟨n,h⟩ := hx
  let c := fun i => P i x
  have fixed : ∀ i, P i (c i) = c i := fun i => (ortho i i x).trans (if_pos rfl)
  refine ⟨c,⟨fixed,n,h,detect _ _ (blockRead P ortho c fixed n h)⟩,?_⟩
  rintro d ⟨f,m,t,e⟩
  funext i
  exact (blockRead P ortho d f m t i).symm.trans (congrArg (P i) e)

theorem directCriterion (all : spansAll T) (ortho : separate P)
    (detect : ∀ a b, (∀ i, P i a = P i b) → a = b)
    (comm : ∀ i x, P i (T x) = T (P i x)) :
    (∀ m x, primitive T m x → x ∈ finiteBlocks P) ↔
    ∀ j : ℤ, ∀ x ∈ center T j, ∃! c, decomposition P x c ∧ ∀ i, c i ∈ center T j := by
  constructor
  · intro heads j x hx
    obtain ⟨c,h,u⟩ := uniqueBlocks P ortho detect x (blockSupport T P all comm heads j x hx)
    refine ⟨c,⟨h,?_⟩,fun d hd => u d hd.1⟩
    intro i
    obtain ⟨f,n,t,e⟩ := h
    have a : c i = P i x := (blockRead P ortho c f n t i).symm.trans (congrArg (P i) e)
    rw [a]
    exact contextMap T T (P i) (comm i) j x hx
  · intro h m x hx
    have z : x ∈ center T m := centerTerm T m m 0 (by omega) x hx.1
    obtain ⟨c,⟨⟨f,n,t,e⟩,_⟩,_⟩ := h m x z
    exact ⟨n,fun i hi => (congrArg (P i) e.symm).trans
      ((blockRead P ortho c f n t i).trans (t i hi))⟩

theorem unboundedDirect (fin : ∀ x, ∃ k, x ∈ layer T k)
    (long : longChains T) (ortho : separate P)
    (detect : ∀ a b, (∀ i, P i a = P i b) → a = b)
    (comm : ∀ i x, P i (T x) = T (P i x))
    (heads : ∀ m x, primitive T m x → x ∈ finiteBlocks P) (x : A) :
    ∃! c, decomposition P x c := by
  obtain ⟨k,h⟩ := fin x
  have z : x ∈ center T k := centerTerm T k k 0 (by omega) x (layerMono T (Nat.le_succ k) h)
  exact uniqueBlocks P ortho detect x (blockSupport T P (cofinalSpan T long) comm heads k x z)

/-- Orthogonal blocks of exponent i+1 test primitive length by their top power. -/
theorem topTest (comm : ∀ i x, P i (T x) = T (P i x))
    (height : ∀ i x, P i x ∈ layer T (i+1))
    (m : ℕ) (x : A) (fix : P m x = x) :
    primitive T m x ↔ power T m x ≠ 0 := by
  constructor
  · exact fun h => (primitiveDepth T m x h).2
  · intro nz
    refine ⟨by have a := height m x; rwa [fix] at a, ?_⟩
    rintro ⟨u,hu,v,_,e⟩
    have commute (n : ℕ) (a : A) : P m (power T n a) = power T n (P m a) := by
      induction n with
      | zero => rfl
      | succ n ih => rw [power,comm,ih,power]
    have a : x = P m u + T (P m v) := by
      calc
        x = P m x := fix.symm
        _ = _ := by rw [e,map_add,comm]
    apply nz
    rw [a,powerAdd,← commute,(kernelPower T m u).mp hu,map_zero,zero_add,powerMove]
    exact (kernelPower T (m+1) _).mp (height m v)

/-- On Z/4 doubling has square zero. A primitive generator cannot be
selected by an additive projector that kills the lower layer. -/
theorem noHeadSection (q : ZMod 4 →+ ZMod 4)
    (low : q (2 : ZMod 4) = 0) (lift : q 1 + q 1 = 2) : False := by
  have e : (1 : ZMod 4) + 1 = 2 := by decide
  have t := map_add q 1 1
  rw [e,low,lift] at t
  exact (by decide : (0 : ZMod 4) ≠ 2) t

end Direct

section Integral
def ticket (z : ℤ) : ℤ × ℤ := (z / 2,z % 2)
def joinTicket (t : ℤ × ℤ) := 2*t.1 + t.2

theorem ticketLaw (z : ℤ) : joinTicket (ticket z) = z := by
  simp only [joinTicket,ticket]
  omega

theorem ticketUnique (z : ℤ) (t : ℤ × ℤ) (h : 0 ≤ t.2 ∧ t.2 < 2) :
    joinTicket t = z ↔ t = ticket z := by
  constructor
  · intro e
    unfold joinTicket at e
    apply Prod.ext <;> simp only [ticket] <;> omega
  · rintro rfl
    exact ticketLaw _

theorem ticketAdd (x y : ℤ) :
    ticket (x+y) = ((ticket x).1 + (ticket y).1 + ((ticket x).2 + (ticket y).2)/2,
      ((ticket x).2 + (ticket y).2)%2) := by
  apply Prod.ext <;> simp only [ticket] <;> omega

def signedRead (f : Fn248 Bool) (l : List Bool) := ticket (pairSum f l)

theorem signedComplete (f g : Fn248 Bool) :
    signedRead f = signedRead g ↔ faces248 f = faces248 g := by
  rw [← pairComplete]
  constructor
  · intro h
    funext l
    exact (ticketLaw _).symm.trans
      ((congrArg joinTicket (congrFun h l)).trans (ticketLaw _))
  · intro h
    unfold signedRead
    rw [h]

theorem signedNatural (r : Bool → Bool) (e : Function.Bijective r)
    (f : Fn248 Bool) (l : List Bool) :
    signedRead (fun t => f (t.map r)) l = signedRead f (l.map r) :=
  congrArg ticket (pairNatural r e f l)

theorem signedPrimitive (f : Fn248 Bool) :
    primitive (boundary Bool) 1 f ↔ signedRead f ≠ signedRead 0 := by
  simp only [kanPrimitive, Ne, signedComplete,show faces248 (0 : Fn248 Bool) = 0 from
    map_zero (boundary Bool)]

open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open Topology
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "Two" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "Three" => Pi235 (Y := X₀) o₀

theorem sphereSigned (x y : Two) :
    signedRead (sphereCode x) = signedRead (sphereCode y) ↔ x = y :=
  (signedComplete _ _).trans ((pairComplete _ _).symm.trans (sphereDetect x y))

theorem thirdInvisible (read : Three →+ Fn248 Bool) (z : Three) (m : ℕ) :
    ¬ primitive (boundary Bool) m (read z) := by
  rw [selectedV7237BaseZero z,map_zero]
  intro h
  exact (primitiveDepth _ _ _ h).1 (AddSubgroup.zero_mem _)

theorem whiteheadStable (p q : GenLoop (Fin 2) X₀ o₀)
    (read : Three →+ Fn248 Bool) (x : Two) :
    primitive (boundary Bool) 1 (sphereCode x + read (product237 (X := X₀) p q)) ↔ x ≠ 0 := by
  rw [selectedV7237Down,map_zero,add_zero,spherePrimitive]
end Integral

section Image
variable {A I E M : Type} [AddCommGroup A] (π : E → I) (V : E → A →+ A) (n : E → ℕ) (p : E → A)
  (read : M → I → A) (back : (I → A) → M)

omit [AddCommGroup A] in
theorem imageFixed (left : Function.LeftInverse back read) (b : I → A) :
    b ∈ Set.range read ↔ read (back b) = b := by
  constructor
  · rintro ⟨x,rfl⟩
    exact congrArg read (left x)
  · exact fun h => ⟨_,h⟩

omit [AddCommGroup A] in
/-- Binary signatures in a frozen finite catalogue. A split decoder is
not needed: an empty catalogue simply has no accepting row. -/
theorem imageCount [Fintype M] [DecidableEq A] [Fintype I]
    (inj : Function.Injective read) (b : I → A) :
    b ∈ Set.range read ↔ (Finset.univ.filter (fun x => read x = b)).card = 1 := by
  rw [Finset.card_eq_one]
  constructor
  · rintro ⟨x,rfl⟩
    refine ⟨x,?_⟩
    ext y
    simp only [Finset.mem_filter,Finset.mem_univ,true_and,Finset.mem_singleton]
    exact inj.eq_iff
  · rintro ⟨x,h⟩
    have hz : x ∈ Finset.univ.filter (fun y => read y = b) := by rw [h]; exact Finset.mem_singleton_self _
    exact ⟨x,(Finset.mem_filter.mp hz).2⟩

theorem replayCriterion (cover : Function.Surjective π)
    (bound : ∀ e, p e ∈ layer (V e) (n e)) (left : Function.LeftInverse back read)
    (s : I → E) (sectionLaw : ∀ i, π (s i) = i) :
    (∃! m, fits π V n p (read m)) ↔
      ∀ e, read (back (fun i => localRead V n p (s i))) (π e) = localRead V n p e := by
  constructor
  · rintro ⟨m,hm,_⟩
    have h := (fitsIff π V n p bound _).mp hm
    have a : (fun i => localRead V n p (s i)) = read m := by
      funext i
      exact (h (s i)).symm.trans (congrArg (read m) (sectionLaw i))
    rw [a,left m]
    exact h
  · intro h
    let m := back (fun i => localRead V n p (s i))
    refine ⟨m,(fitsIff π V n p bound _).mpr h,?_⟩
    intro y hy
    apply left.injective
    funext i
    obtain ⟨e,rfl⟩ := cover i
    exact ((fitsIff π V n p bound _).mp hy e).trans (h e).symm

end Image

section Eta


open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV135 (uniqueLift)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV125 (universalHom constructed)
open KUOS.Architecture.DependentOriginationEtaV126 (observe stackEta)
open KUOS.Architecture.DependentOriginationEtaV127 (localReturn)
universe u
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Z : StackObjects J)


variable (U W Y : ((constructed J).out F).val ⟶ Z.val)



/-- Tests by every incoming modification. Their naturality is intrinsic. -/
abbrev Probe := ∀ X : F ⟶ Z.val, (X ⟶ (universalHom J F Z).functor.obj U) → (X ⟶ (universalHom J F Z).functor.obj W)

def coherent (r : Probe J F Z U W) : Prop :=
  ∀ (X B : F ⟶ Z.val) (a : X ⟶ B) (b : B ⟶ (universalHom J F Z).functor.obj U),
    r X (a ≫ b) = a ≫ r B b

noncomputable def probeOf (m : U ⟶ W) : Probe J F Z U W :=
  fun _ a => a ≫ (universalHom J F Z).functor.map m

theorem coherentOf (m : U ⟶ W) : coherent J F Z U W (probeOf J F Z U W m) := by
  intro X B a b
  exact Category.assoc a b _

theorem probeAtId (m : U ⟶ W) :
    probeOf J F Z U W m ((universalHom J F Z).functor.obj U) (𝟙 _) = (universalHom J F Z).functor.map m :=
  Category.id_comp _

theorem probeInjective : Function.Injective (probeOf J F Z U W) := by
  intro a b e
  apply (universalHom J F Z).functor.map_injective
  exact (probeAtId J F Z U W a).symm.trans
    ((congrArg (fun r : Probe J F Z U W => r ((universalHom J F Z).functor.obj U) (𝟙 _)) e).trans
      (probeAtId J F Z U W b))

theorem probeImage (r : Probe J F Z U W) :
    coherent J F Z U W r ↔ ∃! m : U ⟶ W, probeOf J F Z U W m = r := by
  constructor
  · intro h
    obtain ⟨m,e,_⟩ := uniqueLift J F Z U W (r ((universalHom J F Z).functor.obj U) (𝟙 _))
    have eq : probeOf J F Z U W m = r := by
      funext X a
      have t := h X ((universalHom J F Z).functor.obj U) a (𝟙 _)
      rw [Category.comp_id] at t
      exact (congrArg (fun g : (universalHom J F Z).functor.obj U ⟶ (universalHom J F Z).functor.obj W => a ≫ g) e).trans t.symm
    exact ⟨m,eq,fun b hb => probeInjective J F Z U W (hb.trans eq.symm)⟩
  · rintro ⟨m,rfl,_⟩
    exact coherentOf J F Z U W m

/-- No assumed image membership, separator or inverse decoder. -/
noncomputable def probeEquiv : (U ⟶ W) ≃ {r : Probe J F Z U W // coherent J F Z U W r} :=
  Equiv.ofBijective (fun m : U ⟶ W => ( ⟨probeOf J F Z U W m,coherentOf J F Z U W m⟩ : {r : Probe J F Z U W // coherent J F Z U W r})) (by
    constructor
    · intro a b e
      exact probeInjective J F Z U W (congrArg Subtype.val e)
    · rintro ⟨r,h⟩
      obtain ⟨m,e,_⟩ := (probeImage J F Z U W r).mp h
      exact ⟨m,Subtype.ext e⟩)

theorem probeComp (m : U ⟶ W) (l : W ⟶ Y) (X : F ⟶ Z.val) (a : X ⟶ (universalHom J F Z).functor.obj U) :
    probeOf J F Z U Y (m ≫ l) X a =
      probeOf J F Z W Y l X (probeOf J F Z U W m X a) := by
  unfold probeOf
  exact (congrArg (fun t : (universalHom J F Z).functor.obj U ⟶ (universalHom J F Z).functor.obj Y => a ≫ t)
    ((universalHom J F Z).functor.map_comp m l)).trans (Category.assoc a _ _).symm

theorem probeIdentity (X : F ⟶ Z.val) (a : X ⟶ (universalHom J F Z).functor.obj U) :
    probeOf J F Z U U (𝟙 U) X a = a := by
  unfold probeOf
  exact (congrArg (fun t : (universalHom J F Z).functor.obj U ⟶ (universalHom J F Z).functor.obj U => a ≫ t)
    ((universalHom J F Z).functor.map_id U)).trans (Category.comp_id a)

theorem probeSquare (B : ((constructed J).out F).val ⟶ Z.val)
    (f : U ⟶ W) (g : W ⟶ Y) (h : U ⟶ B) (k : B ⟶ Y) :
    (∀ (X : F ⟶ Z.val) (a : X ⟶ (universalHom J F Z).functor.obj U),
      probeOf J F Z W Y g X (probeOf J F Z U W f X a) =
      probeOf J F Z B Y k X (probeOf J F Z U B h X a)) ↔ f ≫ g = h ≫ k := by
  constructor
  · intro t
    apply probeInjective J F Z U Y
    funext X a
    exact (probeComp J F Z U W Y f g X a).trans
      ((t X a).trans (probeComp J F Z U B Y h k X a).symm)
  · intro t X a
    exact (probeComp J F Z U W Y f g X a).symm.trans
      ((congrArg (fun m : U ⟶ Y => probeOf J F Z U Y m X a) t).trans
        (probeComp J F Z U B Y h k X a))
end Eta
#print axioms blockSupport
#print axioms blockRead
#print axioms uniqueBlocks
#print axioms directCriterion
#print axioms unboundedDirect
#print axioms topTest
#print axioms noHeadSection
#print axioms ticketLaw
#print axioms ticketUnique
#print axioms ticketAdd
#print axioms signedComplete
#print axioms signedNatural
#print axioms signedPrimitive
#print axioms sphereSigned
#print axioms thirdInvisible
#print axioms whiteheadStable
#print axioms imageFixed
#print axioms imageCount
#print axioms replayCriterion
#print axioms coherentOf
#print axioms probeAtId
#print axioms probeInjective
#print axioms probeImage
#print axioms probeComp
#print axioms probeIdentity
#print axioms probeSquare
end KUOS.Architecture.KanshoDirectV5
