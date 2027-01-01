import KUOS.Architecture.KanshoKernelDepthV2
import KUOS.Architecture.DependentOriginationEtaV139
import KUOS.Architecture.QiC60KanV7_248

/-!
Centered observation filtration, primitive representatives and local descent.
Copyright Hidetoshi Itakura. Apache-2.0.
Mathematical source: openai/math a2bbc6fd79ca59f967fa6599169d1e688ca75185
lean/OAI/NumberTheory/Langlands/WD/{Filtration,Sub}.lean, fil and coinvFil.
Independent additive version. We keep representatives and their differences.
A weight index below measures filtration position, not Frobenius purity.
-/
namespace KUOS.Architecture.KanshoCenteredV3
open KUOS.Architecture.KanshoFilteredTransportV1
open KUOS.Architecture.KanshoKernelDepthV2
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
set_option autoImplicit false
set_option maxHeartbeats 3000000
set_option maxRecDepth 16384

variable {A : Type} [AddCommGroup A] (T : A →+ A)

def power : ℕ → A → A
  | 0, x => x
  | i+1, x => T (power i x)

theorem powerMove (i : ℕ) (x : A) : power T i (T x) = power T (i+1) x := by
  induction i with
  | zero => rfl
  | succ i ih => exact congrArg T ih

theorem powerAdd (i : ℕ) (x y : A) :
    power T i (x+y) = power T i x + power T i y := by
  induction i with
  | zero => rfl
  | succ i ih => simp only [power, ih, map_add]

theorem kernelPower (i : ℕ) (x : A) : x ∈ layer T i ↔ power T i x = 0 := by
  induction i generalizing x with
  | zero => exact AddSubgroup.mem_bot
  | succ i ih => rw [layerStep, ih, powerMove]

theorem killed (i d : ℕ) (h : d ≤ i) (x : A) (hx : x ∈ layer T d) :
    power T i x = 0 := (kernelPower T i x).mp (layerMono T h hx)

/-- Least additive subgroup containing the specified vectors at weight ≤ j. -/
def generated (P : ℕ → A → Prop) (j : ℤ) : AddSubgroup A where
  carrier := {x | ∀ H : AddSubgroup A,
    (∀ m i : ℕ, (m : ℤ) - 2*i ≤ j → ∀ a, P m a → power T i a ∈ H) → x ∈ H}
  zero_mem' := fun H _ => H.zero_mem
  add_mem' := fun hx hy H h => H.add_mem (hx H h) (hy H h)
  neg_mem' := fun hx H h => H.neg_mem (hx H h)

def center (j : ℤ) := generated T (fun m x => x ∈ layer T (m+1)) j

theorem centerTerm (j : ℤ) (m i : ℕ) (w : (m : ℤ) - 2*i ≤ j)
    (a : A) (ha : a ∈ layer T (m+1)) : power T i a ∈ center T j :=
  fun _ h => h m i w a ha

theorem centerMono : Monotone (center T) := by
  intro a b h x hx
  exact hx _ (fun m i w => centerTerm T b m i (w.trans h))

theorem lowerTwo (j : ℤ) (x : A) (hx : x ∈ center T j) :
    T x ∈ center T (j-2) := by
  apply hx ((center T (j-2)).comap T)
  intro m i w a ha
  exact centerTerm T (j-2) m (i+1) (by omega) a ha

/-- The bound d need not be a minimal exponent. -/
theorem centerBounds (d : ℕ) (h : ∀ x, x ∈ layer T d) :
    center T (-(d : ℤ)) = ⊥ ∧ center T d = ⊤ := by
  constructor
  · apply le_bot_iff.mp
    intro x hx
    apply hx
    intro m i w a ha
    by_cases e : d ≤ i
    · exact AddSubgroup.mem_bot.mpr (killed T i d e a (h a))
    · exact AddSubgroup.mem_bot.mpr (killed T i (m+1) (by omega) a ha)
  · apply top_unique
    intro x _
    exact centerTerm T d d 0 (by omega) x (layerMono T (Nat.le_succ d) (h x))

/-- The lower coinvariant relation on K_(m+1) is K_m + T(K_(m+2)). -/
def debris (m : ℕ) (x : A) : Prop :=
  ∃ u ∈ layer T m, ∃ v ∈ layer T (m+2), x = u + T v

theorem coinvariant (m : ℕ) (x : A) (hx : x ∈ layer T (m+1)) :
    debris T m x ↔ ∃ u ∈ layer T m, ∃ v, x = u + T v := by
  constructor
  · rintro ⟨u,hu,v,_,e⟩
    exact ⟨u,hu,v,e⟩
  · rintro ⟨u,hu,v,e⟩
    refine ⟨u,hu,v,(layerStep T (m+1) v).mpr ?_,e⟩
    have t := (layer T (m+1)).sub_mem hx (layerMono T (Nat.le_succ m) hu)
    rwa [e,add_sub_cancel_left] at t

def primitive (m : ℕ) (x : A) := x ∈ layer T (m+1) ∧ ¬ debris T m x

theorem primitiveDepth (m : ℕ) (x : A) (h : primitive T m x) :
    x ∉ layer T m ∧ power T m x ≠ 0 := by
  have a : x ∉ layer T m := fun hx =>
    h.2 ⟨x,hx,0,(layer T (m+2)).zero_mem,by rw [map_zero,add_zero]⟩
  exact ⟨a,fun e => a ((kernelPower T m x).mpr e)⟩

/-- Recursion decreases remaining image steps, then remaining kernel length.
No complements, freeness, or canonical representatives are assumed. -/
theorem primitiveSpan (d : ℕ) (h : ∀ x, x ∈ layer T d) (j : ℤ) :
    center T j = generated T (primitive T) j := by
  apply le_antisymm
  · intro x hx
    apply hx
    intro m i w a ha
    suffices aux : ∀ k i : ℕ, d ≤ i+k → ∀ m : ℕ, (m : ℤ) - 2*i ≤ j →
        ∀ z ∈ layer T (m+1), power T i z ∈ generated T (primitive T) j from
      aux d i (by omega) m w a ha
    intro k
    induction k with
    | zero =>
      intro r b l _ z _
      rw [killed T r d (by omega) z (h z)]
      exact (generated T (primitive T) j).zero_mem
    | succ k outer =>
      intro r b l
      induction l using Nat.strong_induction_on with
      | h l inner =>
        intro e z hz
        by_cases s : debris T l z
        · obtain ⟨u,hu,v,hv,eq⟩ := s
          rw [eq,powerAdd,powerMove]
          apply (generated T (primitive T) j).add_mem
          · cases l with
            | zero =>
              rw [killed T r 0 (Nat.zero_le _) u hu]
              exact (generated T (primitive T) j).zero_mem
            | succ l => exact inner l (by omega) (by omega) u hu
          · exact outer (r+1) (by omega) (l+1) (by omega) v hv
        · exact fun _ g => g l r e z ⟨hz,s⟩
  · intro x hx
    exact hx _ (fun m i w a ha => centerTerm T j m i w a ha.1)

/-- A context map compatible with the update preserves every weight bound. -/
theorem contextMap {B : Type} [AddCommGroup B] (U : B →+ B) (f : A →+ B)
    (comm : ∀ a, f (T a) = U (f a)) (j : ℤ) (x : A) (h : x ∈ center T j) :
    f x ∈ center U j := by
  have move (i : ℕ) (a : A) : f (power T i a) = power U i (f a) := by
    induction i with
    | zero => rfl
    | succ i ih => rw [power,comm,ih,power]
  apply h ((center U j).comap f)
  intro m i w a ha
  change f (power T i a) ∈ center U j
  rw [move]
  apply centerTerm U j m i w
  rw [kernelPower,← move,(kernelPower T _ _).mp ha,map_zero]

theorem contextExact {B : Type} [AddCommGroup B] (U : B →+ B)
    (f : A →+ B) (g : B →+ A) (left : ∀ a, g (f a) = a)
    (forward : ∀ a, f (T a) = U (f a)) (back : ∀ b, g (U b) = T (g b))
    (j : ℤ) (x : A) : f x ∈ center U j ↔ x ∈ center T j := by
  refine ⟨fun h => ?_, contextMap T U f forward j x⟩
  have z := contextMap U T g back j _ h
  rwa [left] at z

theorem weightExact (j : ℤ) (x : A) (scope : ∃ n, x ∈ layer T n) :
    x + T x ∈ center T j ↔ x ∈ center T j := by
  have down (a : A) (h : a ∈ center T j) : T a ∈ center T j :=
    centerMono T (show j-2 ≤ j by omega) (lowerTwo T j a h)
  constructor
  · obtain ⟨n,hn⟩ := scope
    intro h
    induction n generalizing x with
    | zero =>
      rw [bottomZero T x hn]
      exact (center T j).zero_mem
    | succ n ih =>
      have p := down _ h
      rw [map_add] at p
      have q := (center T j).sub_mem h (ih (T x) ((layerStep T n x).mp hn) p)
      rwa [add_sub_cancel_right] at q
  · exact fun h => (center T j).add_mem h (down x h)

theorem exactGrade (j : ℤ) (x : A) (scope : ∃ n, x ∈ layer T n) :
    (x + T x ∈ center T j ∧ x + T x ∉ center T (j-1)) ↔
    (x ∈ center T j ∧ x ∉ center T (j-1)) := by
  simp only [weightExact T j x scope, weightExact T (j-1) x scope]

section Kan
variable {D : Type}

def boundary (D : Type) : Fn248 D →+ Fn248 D where
  toFun := faces248
  map_zero' := by
    have h := selectedV7248Minus (0 : Fn248 D) 0
    rw [sub_self,sub_self] at h
    exact h
  map_add' := by
    intro f g
    have h := selectedV7248Minus (f+g) g
    rw [add_sub_cancel_right] at h
    exact (sub_eq_iff_eq_add.mp h.symm)

theorem kanDepth (f : Fn248 D) : f ∈ layer (boundary D) 2 :=
  (kernelPower (boundary D) 2 f).mpr (selectedV7248D2 f)

theorem kanRead (f : Fn248 D) :
    decode (boundary D) 2 (f + faces248 f) = f :=
  (stopIff (boundary D) 2 f ⟨2,kanDepth f⟩).mp
    ((sameDepth (boundary D) 2 f ⟨2,kanDepth f⟩).mpr (kanDepth f))

/-- An explicit contraction of the full list complex, indexed by a local point. -/
theorem kanSplit (a : D) (f : Fn248 D) :
    f = (fun l => faces248 f (a::l)) + faces248 (fun l => f (a::l)) := by
  funext l
  change f l = faces248 f (a::l) + faces248 (fun t => f (a::t)) l
  rw [selectedV7248Cons,sub_add_cancel]

theorem kanPrimitive (f : Fn248 D) :
    primitive (boundary D) 1 f ↔ faces248 f ≠ 0 := by
  constructor
  · intro h
    exact (primitiveDepth (boundary D) 1 f h).2
  · intro ne
    refine ⟨kanDepth f, ?_⟩
    rintro ⟨u,hu,v,_,e⟩
    apply ne
    change boundary D f = 0
    rw [e,map_add,(show boundary D u = 0 from (kernelPower (boundary D) 1 u).mp hu)]
    exact zero_add _ |>.trans (selectedV7248D2 v)

theorem kanStrings (j : ℤ) :
    center (boundary D) j = generated (boundary D) (primitive (boundary D)) j :=
  primitiveSpan (boundary D) 2 kanDepth j

/-- A label is unique for the actual double cover. No converse identifying
paths from equality of sheets is used. -/
theorem sheetRead (γ : Path selectedV7128Base selectedV7128Base)
    (f : Fn248 Bool) :
    ∃! b, selectedV7131Sheet b =
      selectedV7131Cover.monodromy (Path.Homotopic.Quotient.mk γ) selectedV7131Origin ∧
      decode (boundary Bool) 2 (f + faces248 f) [b] = f [b] := by
  obtain ⟨b,hb,u⟩ := selectedV7131Parity γ
  exact ⟨b,⟨hb,congrFun (kanRead f) [b]⟩,fun c h => u c h.1⟩

theorem kanLog {X N R : Type} (log : X → Set (N × R)) (read : X → Fn248 D)
    (old : ∀ x y, read x = read y → log x = log y) :
    ∀ q : N × R, ∀ x y, read x + faces248 (read x) = read y + faces248 (read y) →
      (q ∈ log x ↔ q ∈ log y) :=
  protectLog (layer (boundary D)) (layer (boundary D)) (AddMonoidHom.id _ + boundary D)
    (bottomZero _) (layerReflect _) log read 2 (fun x => kanDepth (read x)) old

/-- With a chosen local vertex the initial vector is unique modulo boundaries.
The choice is local, and no invariant choice over all vertices is made. -/
theorem kanUnique (a : D) (f : Fn248 D) :
    ∃! p : Fn248 D, (∀ l, p l = faces248 p (a::l)) ∧
      ∃ g, f = p + faces248 g := by
  let p : Fn248 D := fun l => faces248 f (a::l)
  have eq (z : Fn248 D) (h : ∃ g, f = z + faces248 g) : faces248 f = faces248 z := by
    obtain ⟨g,hg⟩ := h
    change boundary D f = boundary D z
    rw [hg,map_add,show boundary D (faces248 g) = 0 from selectedV7248D2 g,add_zero]
  have ep : ∃ g, f = p + faces248 g := ⟨fun l => f (a::l),kanSplit a f⟩
  refine ⟨p,⟨fun l => congrFun (eq p ep) (a::l),ep⟩,?_⟩
  intro z hz
  funext l
  exact (hz.1 l).trans (congrFun (eq z hz.2).symm (a::l))

theorem kanInitial (a : D) (p : Fn248 D)
    (fixed : ∀ l, p l = faces248 p (a::l)) (nz : p ≠ 0) :
    primitive (boundary D) 1 p := by
  apply (kanPrimitive p).mpr
  intro h
  apply nz
  funext l
  exact (fixed l).trans (congrFun h (a::l))

theorem kanMiddle (a : D) (f : Fn248 D) :
    f ∈ center (boundary D) 0 ↔ ∃ g, f = faces248 g := by
  constructor
  · intro hf
    have closed : faces248 f = 0 := by
      have q := lowerTwo (boundary D) 0 f hf
      change boundary D f ∈ center (boundary D) (-(2 : ℤ)) at q
      have low : center (boundary D) (-(2 : ℤ)) = ⊥ := (centerBounds (boundary D) 2 kanDepth).1
      rw [low] at q
      exact AddSubgroup.mem_bot.mp q
    refine ⟨fun l => f (a::l), ?_⟩
    have e := kanSplit a f
    rw [closed] at e
    exact e.trans (zero_add (faces248 (fun l => f (a::l))))
  · rintro ⟨g,rfl⟩
    exact centerTerm (boundary D) 0 1 1 (by decide) g (kanDepth g)

theorem kanMiddleLow (a : D) :
    center (boundary D) 0 = center (boundary D) (-1) := by
  refine le_antisymm ?_ (centerMono (boundary D) (by decide : (-1 : ℤ) ≤ 0))
  intro f hf
  obtain ⟨g,rfl⟩ := (kanMiddle a f).mp hf
  exact centerTerm (boundary D) (-1) 1 1 (by decide) g (kanDepth g)

theorem kanTransport {E : Type} (r : D → E) (f : Fn248 E) (l : List D) :
    (f + faces248 f) (l.map r) =
      ((fun t : List D => f (t.map r)) + faces248 (fun t => f (t.map r))) l := by
  simp only [Pi.add_apply]
  rw [selectedV7248Map r l f (fun t => f (t.map r)) (fun _ _ => rfl)]

theorem kanActions (γ : Path selectedV7128Base selectedV7128Base) :
    ∃ r : Bool → Bool, Function.Bijective r ∧
      (∀ b, selectedV7131Sheet (r b) =
        selectedV7131Cover.monodromy (Path.Homotopic.Quotient.mk γ) (selectedV7131Sheet b)) ∧
      ∀ f : Fn248 Bool, ∀ l : List Bool, (f + faces248 f) (l.map r) =
        ((fun t : List Bool => f (t.map r)) + faces248 (fun t => f (t.map r))) l := by
  let e := Equiv.ofBijective selectedV7131Sheet selectedV7131Sheets
  let u := selectedV7131Cover.monodromy (Path.Homotopic.Quotient.mk γ)
  have b : Function.Bijective u := selectedV7131Cover.monodromy_bijective (Path.Homotopic.Quotient.mk γ)
  refine ⟨fun x => e.symm (u (e x)), e.symm.bijective.comp (b.comp e.bijective), ?_, ?_⟩
  · intro x
    exact e.apply_symm_apply (u (e x))
  · exact fun f l => kanTransport _ f l

end Kan

section Descent
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV137
open KUOS.Architecture.DependentOriginationEtaV136
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.DependentOriginationEtaV139

variable (U : Link → A →+ A)

def send (a : Link → A) : Link → A := fun c => a c + U c (a c)

theorem recoverAt (n : ℕ) (y : A) (hy : y ∈ layer T n) :
    decode T n y ∈ layer T n ∧ decode T n y + T (decode T n y) = y := by
  obtain ⟨x,⟨hx,rfl⟩,_⟩ := uniqueOnLayer T n y hy
  rw [(decodeIff T n x).mpr hx]
  exact ⟨hx,rfl⟩

theorem finiteFaithful (x y : A) (hx : ∃ n, x ∈ layer T n)
    (hy : ∃ n, y ∈ layer T n) (e : x + T x = y + T y) : x = y := by
  obtain ⟨i,hi⟩ := hx
  obtain ⟨j,hj⟩ := hy
  exact faithfulAt (layer T) (layer T) (AddMonoidHom.id A + T)
    (bottomZero T) (layerReflect T) (max i j) x y
    (layerMono T (le_max_left i j) hi) (layerMono T (le_max_right i j) hj) e

/-- Different local depths are allowed, with one update per shared link. -/
theorem panelDescent (p : Panels (fun _ => A))
    (localFin : ∀ f c h, ∃ n, p f c h ∈ layer (U c) n) :
    compatiblePanels p ↔ ∃! a : Link → A,
      (∀ c, ∃ n, a c ∈ layer (U c) n) ∧ panelsOf (send U a) = p := by
  constructor
  · intro ok
    obtain ⟨y,ey,uy⟩ := (starDescent p).mp ok
    have fin : ∀ c, ∃ n, y c ∈ layer (U c) n := by
      intro c
      have b := localFin (tailFace c) c (starUnion c).1
      rw [← ey] at b
      exact b
    choose n hn using fin
    let a : Link → A := fun c => decode (U c) (n c) (y c)
    have recv : send U a = y := funext fun c => (recoverAt (U c) _ _ (hn c)).2
    have ha : ∀ c, ∃ k, a c ∈ layer (U c) k :=
      fun c => ⟨n c,(recoverAt (U c) _ _ (hn c)).1⟩
    refine ⟨a,⟨ha,by rw [recv,ey]⟩,?_⟩
    intro b hb
    funext c
    exact finiteFaithful (U c) _ _ (hb.1 c) (ha c)
      (congrFun ((uy _ hb.2).trans recv.symm) c)
  · rintro ⟨a,⟨_,e⟩,_⟩
    rw [← e]
    exact fun _ _ _ _ _ => rfl

theorem panelObstruction (a : Link → A) (j : Link → ℤ)
    (scope : ∀ c, ∃ n, a c ∈ layer (U c) n) :
    (¬ ∀ c, a c ∈ center (U c) (j c)) ↔
      ∃ f c, ∃ h : c ∈ starAt f, panelsOf (send U a) f c h ∉ center (U c) (j c) := by
  rw [← obstructionDescent (send U a) (fun c x => x ∈ center (U c) (j c))]
  exact not_congr (forall_congr' fun c => (weightExact (U c) (j c) _ (scope c)).symm)

theorem panelQuestions {N R : Type} (log : (Link → A) → Set (N × R))
    (a b : Link → A) (ha : ∀ c, ∃ n, a c ∈ layer (U c) n)
    (hb : ∀ c, ∃ n, b c ∈ layer (U c) n)
    (e : panelsOf (send U a) = panelsOf (send U b)) (q : N × R) :
    q ∈ log a ↔ q ∈ log b := by
  have ab : a = b := by
    funext c
    apply finiteFaithful (U c) _ _ (ha c) (hb c)
    exact congrArg (fun p : Panels (fun _ => A) => p (tailFace c) c (starUnion c).1) e
  rw [ab]

theorem kanDescent (p : Panels (fun _ => Fn248 Bool)) :
    compatiblePanels p ↔ ∃! a : Link → Fn248 Bool,
      panelsOf (send (fun _ => boundary Bool) a) = p := by
  rw [panelDescent (fun _ => boundary Bool) p (fun _ _ _ => ⟨2,kanDepth _⟩)]
  have h (a : Link → Fn248 Bool) : ∀ c, ∃ n, a c ∈ layer (boundary Bool) n :=
    fun c => ⟨2,kanDepth _⟩
  constructor
  · rintro ⟨a,⟨_,e⟩,u⟩
    exact ⟨a,e,fun b hb => u b ⟨h b,hb⟩⟩
  · rintro ⟨a,e,u⟩
    exact ⟨a,⟨h a,e⟩,fun b hb => u b hb.2⟩

/-- Different encoders on neighboring panels need only agree after decoding.
Finite scope of every sent value is checked locally. -/
theorem panelChange (p : Panels (fun _ => A)) (V : Panels (fun _ => A →+ A))
    (n : Panels (fun _ => ℕ)) (bound : ∀ f c h, p f c h ∈ layer (V f c h) (n f c h)) :
    compatiblePanels (A := fun _ => A) (fun f c h => decode (V f c h) (n f c h) (p f c h)) ↔
    ∃! a : Link → A, ∀ f c h, a c ∈ layer (V f c h) (n f c h) ∧
      a c + V f c h (a c) = p f c h := by
  let q : Panels (fun _ => A) := fun f c h => decode (V f c h) (n f c h) (p f c h)
  have iffA (a : Link → A) : panelsOf a = q ↔
      ∀ f c h, a c ∈ layer (V f c h) (n f c h) ∧ a c + V f c h (a c) = p f c h := by
    constructor
    · intro e f c h
      have t : a c = q f c h := congrFun (congrFun (congrFun e f) c) h
      rw [t]
      exact recoverAt _ _ _ (bound f c h)
    · intro e
      funext f c h
      have z := e f c h
      change a c = decode (V f c h) (n f c h) (p f c h)
      rw [← z.2]
      exact ((decodeIff _ _ _).mpr z.1).symm
  change compatiblePanels q ↔ _
  rw [starDescent]
  constructor
  · rintro ⟨a,e,u⟩
    exact ⟨a,(iffA a).mp e,fun b hb => u b ((iffA b).mpr hb)⟩
  · rintro ⟨a,e,u⟩
    exact ⟨a,(iffA a).mpr e,fun b hb => u b ((iffA b).mp hb)⟩

end Descent

#print axioms powerMove
#print axioms powerAdd
#print axioms kernelPower
#print axioms killed
#print axioms centerTerm
#print axioms centerMono
#print axioms lowerTwo
#print axioms centerBounds
#print axioms coinvariant
#print axioms primitiveDepth
#print axioms primitiveSpan
#print axioms contextMap
#print axioms contextExact
#print axioms weightExact
#print axioms exactGrade
#print axioms kanDepth
#print axioms kanRead
#print axioms kanSplit
#print axioms kanPrimitive
#print axioms kanStrings
#print axioms sheetRead
#print axioms kanLog
#print axioms kanUnique
#print axioms kanInitial
#print axioms kanMiddle
#print axioms kanMiddleLow
#print axioms kanTransport
#print axioms kanActions
#print axioms recoverAt
#print axioms finiteFaithful
#print axioms panelDescent
#print axioms panelObstruction
#print axioms panelQuestions
#print axioms kanDescent
#print axioms panelChange
end KUOS.Architecture.KanshoCenteredV3
