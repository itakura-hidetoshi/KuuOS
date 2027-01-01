import KUOS.Architecture.KanshoCenteredV3

/-!
Primitive generation without a common exponent, and descent of tested maps.
Copyright Hidetoshi Itakura. Apache-2.0.
Continuation of KanshoCenteredV3 using the coinvariant filtration of
openai/math a2bbc6fd79ca59f967fa6599169d1e688ca75185 WD/Sub and WD/Filtration.
Generation uses all nonzero representatives. It does not assert a free basis.
-/
namespace KUOS.Architecture.KanshoCofinalV4
open KUOS.Architecture.KanshoKernelDepthV2
open KUOS.Architecture.KanshoCenteredV3
open KUOS.Architecture.QiC60KanV7248
set_option autoImplicit false
set_option maxHeartbeats 3000000
set_option maxRecDepth 16384

variable {A : Type} [AddCommGroup A] (T : A →+ A)

def longChains := ∀ n : ℕ, ∃ l : ℕ, n ≤ l ∧ ∃ p, primitive T l p
def spansAll := ∀ j : ℤ, center T j = generated T (primitive T) j

theorem debrisSub (n : ℕ) (x y : A) (hx : debris T n x) (hy : debris T n y) :
    debris T n (x-y) := by
  obtain ⟨u,hu,v,hv,rfl⟩ := hx
  obtain ⟨s,hs,t,ht,rfl⟩ := hy
  exact ⟨u-s,(layer T n).sub_mem hu hs,v-t,(layer T (n+2)).sub_mem hv ht,
    by rw [map_sub]; abel⟩

/-- A single primitive class at this length generates the whole layer
when all its representatives and all other nonzero classes are available. -/
theorem terminalStep (m i : ℕ) (p : A) (hp : primitive T m p)
    (j : ℤ) (w : (m : ℤ) - 2*i ≤ j) (x : A) (hx : x ∈ layer T (m+1)) :
    power T i x ∈ generated T (primitive T) j := by
  by_cases e : debris T m x
  · have h : primitive T m (p+x) := by
      refine ⟨(layer T (m+1)).add_mem hp.1 hx, fun bad => hp.2 ?_⟩
      have a := debrisSub T m _ _ bad e
      rwa [add_sub_cancel_right] at a
    have a : power T i (p+x) ∈ generated T (primitive T) j := fun _ g => g m i w _ h
    have b : power T i p ∈ generated T (primitive T) j := fun _ g => g m i w _ hp
    have t := (generated T (primitive T) j).sub_mem a b
    rwa [powerAdd,add_sub_cancel_left] at t
  · exact fun _ g => g m i w _ ⟨hx,e⟩

theorem cofinalSpan (h : longChains T) : spansAll T := by
  intro j
  apply le_antisymm
  · intro x hx
    apply hx
    intro m i w a ha
    obtain ⟨d,md,p,hp⟩ := h m
    suffices aux : ∀ k r : ℕ, d < r+k → ∀ l : ℕ, l ≤ d → (l : ℤ) - 2*r ≤ j →
        ∀ z ∈ layer T (l+1), power T r z ∈ generated T (primitive T) j from
      aux (d+1) i (by omega) m md w a ha
    intro k
    induction k with
    | zero =>
      intro r b l ld _ z hz
      rw [killed T r (l+1) (by omega) z hz]
      exact (generated T (primitive T) j).zero_mem
    | succ k outer =>
      intro r b l
      induction l using Nat.strong_induction_on with
      | h l inner =>
        intro ld e z hz
        by_cases eq : l = d
        · subst l
          exact terminalStep T d r p hp j e z hz
        by_cases s : debris T l z
        · obtain ⟨u,hu,v,hv,eh⟩ := s
          rw [eh,powerAdd,powerMove]
          apply (generated T (primitive T) j).add_mem
          · cases l with
            | zero =>
              rw [killed T r 0 (Nat.zero_le _) u hu]
              exact (generated T (primitive T) j).zero_mem
            | succ l => exact inner l (by omega) (by omega) (by omega) u hu
          · exact outer (r+1) (by omega) (l+1) (by omega) (by omega) v hv
        · exact fun _ g => g l r e z ⟨hz,s⟩
  · intro x hx
    exact hx _ (fun m i w a ha => centerTerm T j m i w a ha.1)

theorem shortFloor (n : ℕ) (short : ∀ l : ℕ, n ≤ l → ¬ ∃ p, primitive T l p)
    (all : spansAll T) : center T (-(n : ℤ)) = ⊥ := by
  rw [all (-(n : ℤ))]
  apply le_bot_iff.mp
  intro x hx
  apply hx
  intro m i w a ha
  have lt : m < n := Nat.lt_of_not_ge (fun e => short m e ⟨a,ha⟩)
  exact AddSubgroup.mem_bot.mpr (killed T i (m+1) (by omega) a ha.1)

theorem floorBound (n : ℕ) (low : center T (-(n : ℤ)) = ⊥)
    (x : A) (fin : ∃ k, x ∈ layer T k) : x ∈ layer T n := by
  obtain ⟨k,hk⟩ := fin
  induction k with
  | zero => exact layerMono T (Nat.zero_le _) hk
  | succ k ih =>
    by_cases h : n ≤ k
    · apply ih
      have z := centerTerm T (-(n : ℤ)) k k (by omega) x hk
      rw [low] at z
      exact (kernelPower T k x).mpr (AddSubgroup.mem_bot.mp z)
    · exact layerMono T (by omega : k+1 ≤ n) hk

theorem spanCriterion (fin : ∀ x, ∃ k, x ∈ layer T k) :
    spansAll T ↔ (∃ d, ∀ x, x ∈ layer T d) ∨ longChains T := by
  constructor
  · intro all
    by_cases h : longChains T
    · exact Or.inr h
    · unfold longChains at h
      obtain ⟨n,hn⟩ := not_forall.mp h
      have low := shortFloor T n (fun l hl p => hn ⟨l,hl,p⟩) all
      exact Or.inl ⟨n,fun x => floorBound T n low x (fin x)⟩
  · rintro (⟨d,hd⟩|h)
    · exact primitiveSpan T d hd
    · exact cofinalSpan T h

theorem divisibleObstruction (onto : Function.Surjective T)
    (x : A) (nx : x ≠ 0) (hx : ∃ k, x ∈ layer T k) : ¬ spansAll T := by
  intro all
  have low := shortFloor T 0 (by
    rintro m _ ⟨p,hp⟩
    obtain ⟨v,hv⟩ := onto p
    exact hp.2 ((coinvariant T m p hp.1).mpr
      ⟨0,(layer T m).zero_mem,v,by rw [hv,zero_add]⟩)) all
  exact nx (bottomZero T x (floorBound T 0 low x hx))

section Vertex

def piece (f : Fn248 Bool) (a : Bool) : Fn248 Bool := fun l => faces248 f (a::l)
def pairSum (f : Fn248 Bool) := piece f false + piece f true

theorem pieceClass (f : Fn248 Bool) (a : Bool) :
    faces248 (piece f a) = faces248 f := by
  have e : f = piece f a + faces248 (fun l => f (a::l)) := kanSplit a f
  calc
    faces248 (piece f a) = boundary Bool (piece f a + faces248 (fun l => f (a::l))) := by
      rw [map_add,show boundary Bool (faces248 (fun l => f (a::l))) = 0 from
        selectedV7248D2 (fun l => f (a::l)),add_zero]
      rfl
    _ = faces248 f := congrArg (boundary Bool) e.symm

theorem pairClass (f : Fn248 Bool) :
    faces248 (pairSum f) = faces248 f + faces248 f := by
  change boundary Bool (piece f false + piece f true) = _
  rw [map_add]
  exact congrArg₂ (· + ·) (pieceClass f false) (pieceClass f true)

theorem doubleInj (f g : Fn248 Bool) (e : f+f = g+g) : f = g := by
  funext l
  have t : f l + f l = g l + g l := congrFun e l
  omega

theorem pairComplete (f g : Fn248 Bool) :
    pairSum f = pairSum g ↔ faces248 f = faces248 g := by
  constructor
  · intro h
    apply doubleInj
    rw [← pairClass,← pairClass,h]
  · intro h
    unfold pairSum piece
    rw [h]

theorem pairNatural (r : Bool → Bool) (bij : Function.Bijective r)
    (f : Fn248 Bool) (l : List Bool) :
    pairSum (fun t => f (t.map r)) l = pairSum f (l.map r) := by
  have h (b : Bool) : piece (fun t => f (t.map r)) b l = piece f (r b) (l.map r) :=
    (selectedV7248Map r (b::l) f (fun t => f (t.map r)) (fun _ _ => rfl)).symm
  have ne : r false ≠ r true := fun e => Bool.false_ne_true (bij.1 e)
  simp only [pairSum,Pi.add_apply,h]
  cases a : r false <;> cases b : r true
  · exact (ne (a.trans b.symm)).elim
  · rfl
  · exact add_comm _ _
  · exact (ne (a.trans b.symm)).elim

def evenPair (f : Fn248 Bool) := ∀ l, ∃ z : ℤ, pairSum f l = z+z

theorem balancedIff (f : Fn248 Bool) :
    evenPair f ↔ ∃! p : Fn248 Bool, p+p = pairSum f ∧ faces248 p = faces248 f := by
  constructor
  · intro e
    unfold evenPair at e
    choose p hp using e
    have h : p+p = pairSum f := funext fun l => (hp l).symm
    refine ⟨p,⟨h,?_⟩,fun q hq => doubleInj q p (hq.1.trans h.symm)⟩
    apply doubleInj
    have q := congrArg (boundary Bool) h
    rw [map_add] at q
    exact q.trans (pairClass f)
  · rintro ⟨p,⟨e,_⟩,_⟩ l
    exact ⟨p l,(congrFun e l).symm⟩

theorem balancedPrimitive (f p : Fn248 Bool) (e : p+p = pairSum f)
    (h : faces248 f ≠ 0) : primitive (boundary Bool) 1 p := by
  apply (kanPrimitive p).mpr
  intro z
  have t := congrArg (boundary Bool) e
  rw [map_add] at t
  apply h
  apply doubleInj
  rw [← pairClass]
  change boundary Bool (pairSum f) = _
  rw [← t]
  change faces248 p + faces248 p = _
  rw [z]

/-- On integral singleton values no additive choice of origins is simultaneously
constant-shift invariant, swap equivariant and difference preserving. -/
theorem noIntegralOrigin (s : (ℤ × ℤ) →+ (ℤ × ℤ))
    (diag : s (1,1) = 0) (flip : s (1,0) = (s (0,1)).swap)
    (diff : (s (0,1)).2 - (s (0,1)).1 = 1) : False := by
  have h := map_add s (1,0) (0,1)
  rw [show ((1,0) : ℤ × ℤ) + (0,1) = (1,1) by decide,diag,flip] at h
  have q : (0 : ℤ) = (s (0,1)).2 + (s (0,1)).1 := congrArg Prod.fst h
  omega

open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "SphereGroup" => Additive (HomotopyGroup.Pi 2 (SSet.toTop.obj selectedV7120Nerve) selectedV7128Base)

noncomputable def sphereCode (x : SphereGroup) : Fn248 Bool
  | [] => selectedV7138Winding x
  | _::_ => 0

theorem sphereDetect (x y : SphereGroup) :
    pairSum (sphereCode x) = pairSum (sphereCode y) ↔ x = y := by
  rw [pairComplete]
  constructor
  · intro h
    apply selectedV7205Winding.1
    have e := congrFun h [false]
    simpa only [faces248,sphereCode,sub_zero] using e
  · rintro rfl
    rfl

theorem spherePrimitive (x : SphereGroup) :
    primitive (boundary Bool) 1 (sphereCode x) ↔ x ≠ 0 := by
  rw [kanPrimitive]
  constructor
  · rintro h rfl
    have z : sphereCode 0 = 0 := by
      funext l
      cases l with
      | nil => exact map_zero selectedV7138Winding
      | cons => rfl
    apply h
    rw [z]
    exact map_zero (boundary Bool)
  · intro h z
    apply h
    apply selectedV7205Winding.1
    have e := congrFun z [false]
    rw [map_zero]
    simpa only [faces248,sphereCode,sub_zero,Pi.zero_apply] using e

end Vertex

section Site

variable {I E : Type} (π : E → I) (V : E → A →+ A) (n : E → ℕ) (p : E → A)

def localRead (e : E) := decode (V e) (n e) (p e)

def fits (a : I → A) := ∀ e, a (π e) ∈ layer (V e) (n e) ∧
    a (π e) + V e (a (π e)) = p e

theorem fitsIff (bound : ∀ e, p e ∈ layer (V e) (n e)) (a : I → A) :
    fits π V n p a ↔ ∀ e, a (π e) = localRead V n p e := by
  constructor
  · intro h e
    unfold localRead
    rw [← (h e).2]
    exact ((decodeIff _ _ _).mpr (h e).1).symm
  · intro h e
    rw [h e]
    exact recoverAt _ _ _ (bound e)

theorem coverDescent (cover : Function.Surjective π)
    (bound : ∀ e, p e ∈ layer (V e) (n e)) :
    (∀ e f, π e = π f → localRead V n p e = localRead V n p f) ↔
    ∃! a : I → A, fits π V n p a := by
  constructor
  · intro h
    choose s hs using cover
    let a := fun i => localRead V n p (s i)
    refine ⟨a,(fitsIff π V n p bound a).mpr (fun e => h _ _ (hs _)),?_⟩
    intro b hb
    funext i
    have t := (fitsIff π V n p bound b).mp hb (s i)
    rw [hs] at t
    exact t
  · rintro ⟨a,ha,_⟩ e f eq
    have r := (fitsIff π V n p bound a).mp ha
    rw [← r e,← r f,eq]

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


/-- Tested modification fibres of the existing universal Hom equivalence. -/
theorem etaFibre (test : ((universalHom J F Z).functor.obj U ⟶ (universalHom J F Z).functor.obj W) → Prop) :
    (∃! a : U ⟶ W, test ((universalHom J F Z).functor.map a)) ↔ ∃! b : (universalHom J F Z).functor.obj U ⟶ (universalHom J F Z).functor.obj W, test b := by
  constructor
  · rintro ⟨a,ha,ua⟩
    refine ⟨(universalHom J F Z).functor.map a,ha,?_⟩
    intro b hb
    obtain ⟨c,hc,_⟩ := uniqueLift J F Z U W b
    have e := ua c (Eq.mpr (congrArg test hc) hb)
    exact hc.symm.trans (congrArg (fun z : U ⟶ W => (universalHom J F Z).functor.map z) e)
  · rintro ⟨b,hb,ub⟩
    obtain ⟨a,ha,ua⟩ := uniqueLift J F Z U W b
    exact ⟨a,Eq.mpr (congrArg test ha) hb,fun c t => ua c (ub _ t)⟩

/-- Surjectivity of the observation family is not presumed. Compatibility
alone leaves an independent image condition. -/
theorem etaDescent (cover : Function.Surjective π)
    (bound : ∀ e, p e ∈ layer (V e) (n e))
    (read : ((universalHom J F Z).functor.obj U ⟶ (universalHom J F Z).functor.obj W) → I → A) (sep : Function.Injective read) :
    (∃! a : U ⟶ W, fits π V n p (read ((universalHom J F Z).functor.map a))) ↔
      (∀ e f, π e = π f → localRead V n p e = localRead V n p f) ∧
      (∀ b, fits π V n p b → b ∈ Set.range read) := by
  refine (etaFibre J F Z U W (fun m => fits π V n p (read m))).trans ?_
  constructor
  · rintro ⟨m,hm,_⟩
    have r := (fitsIff π V n p bound _).mp hm
    have ok : ∀ e f, π e = π f → localRead V n p e = localRead V n p f := by
      intro e f eq
      rw [← r e,← r f,eq]
    obtain ⟨b,_,u⟩ := (coverDescent π V n p cover bound).mp ok
    exact ⟨ok,fun c hc => ⟨m,(u _ hm).trans (u _ hc).symm⟩⟩
  · rintro ⟨ok,image⟩
    obtain ⟨b,hb,u⟩ := (coverDescent π V n p cover bound).mp ok
    obtain ⟨m,hm⟩ := image b hb
    exact ⟨m,Eq.mpr (congrArg (fits π V n p) hm) hb,fun c hc => sep ((u _ hc).trans hm.symm)⟩

theorem etaComposition (a : U ⟶ W) (b : W ⟶ Y) (c : U ⟶ Y) :
    (universalHom J F Z).functor.map a ≫ (universalHom J F Z).functor.map b = (universalHom J F Z).functor.map c ↔ a ≫ b = c := by
  rw [← (universalHom J F Z).functor.map_comp]
  exact ⟨fun h => (universalHom J F Z).functor.map_injective h,fun h => congrArg (fun z : U ⟶ Y => (universalHom J F Z).functor.map z) h⟩

end Eta
end Site
#print axioms debrisSub
#print axioms terminalStep
#print axioms cofinalSpan
#print axioms shortFloor
#print axioms floorBound
#print axioms spanCriterion
#print axioms divisibleObstruction
#print axioms pieceClass
#print axioms pairClass
#print axioms doubleInj
#print axioms pairComplete
#print axioms pairNatural
#print axioms balancedIff
#print axioms balancedPrimitive
#print axioms noIntegralOrigin
#print axioms sphereDetect
#print axioms spherePrimitive
#print axioms fitsIff
#print axioms coverDescent
#print axioms etaFibre
#print axioms etaDescent
#print axioms etaComposition
end KUOS.Architecture.KanshoCofinalV4
