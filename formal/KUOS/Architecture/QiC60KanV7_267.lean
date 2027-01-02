import KUOS.Architecture.QiC60KanV7_266

/-! Radial tubes, quotient descent, relative primitives and local distributivity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7267
open KUOS.Architecture.QiC60KanV7266
open KUOS.Architecture.QiC60KanV7265
open KUOS.Architecture.QiC60KanV7264
open KUOS.Architecture.QiC60KanV7263
open KUOS.Architecture.QiC60KanV7262
open KUOS.Architecture.QiC60KanV7261
open KUOS.Architecture.QiC60KanV7260
open KUOS.Architecture.QiC60KanV7259
open KUOS.Architecture.QiC60KanV7258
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


variable {m p q : ℕ} {k : ℤ}

open unitInterval

section Tubes
abbrev Tube267 (b : Labels252) (S : Set Real252) (j : ℕ) :=
  ↥(tube264 (chart252 j b ⁻¹' S))

variable {b : Labels252} {S : Set Real252}

def slide267 (z : Tube267 b S n × I) : Tube267 b S n :=
  ⟨move264 z.1.val z.2,selectedV7264Stable z.1.property z.2⟩

theorem selectedV7267Slide (b : Labels252) (S : Set Real252) (n : ℕ) :
    Continuous (slide267 (b := b) (S := S) (n := n)) := by
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  exact (selectedV7262Deform n).comp
    ((continuous_subtype_val.comp continuous_fst).prodMk continuous_snd)

theorem selectedV7267Tube (x : Tube267 b S (n+1)) :
    slide267 (x,0) = x ∧
    chart252 (n+1) b (slide267 (x,1)).val.val ∈ S ∩ layer252 n ∧
    (∀ t, radial262 (slide267 (x,t)).val = radial262 x.val) := by
  refine ⟨Subtype.ext (Subtype.ext (selectedV7262Ends x.val).1),
    ⟨?_,selectedV7262Step b x.val⟩,fun t => selectedV7264Ray x.val t⟩
  change chart252 (n+1) b (mix252 1 x.val.val (radial262 x.val)) ∈ S
  rw [selectedV7252End]
  exact x.property

theorem selectedV7267Seam (x : Tube267 b S n) (a : ∃ i, x.val.val.val i = 0) (t : I) :
    slide267 (x,t) = x :=
  Subtype.ext (Subtype.ext (selectedV7262Fixed x.val a t))

structure Atlas267 (S : Set Real252) (p j : ℕ) where
  X : Type
  [space : TopologicalSpace X]
  q : X → ↥(window266 S p (j+1))
  onto : Function.Surjective q
  finalOpen : ∀ V, IsOpen (q ⁻¹' V) → IsOpen V
  path : C(X × I,↥(window266 S p (j+1)))
  overlap : ∀ x y, q x = q y → ∀ t, path (x,t) = path (y,t)
  start : ∀ x, path (x,0) = q x
  stop : ∀ x, (path (x,1)).val ∈ layer252 (p+j)
  fixed : ∀ x, (q x).val ∈ layer252 (p+j) → ∀ t, path (x,t) = q x

attribute [local instance] Atlas267.space

theorem selectedV7267Descent (o : IsOpen S) (a : layer252 p ⊆ S)
    (A : ∀ j, Atlas267 S p j) :
    ∃ K : C(↥S × I,↥S), (∀ z, K (z,0) = z ∧ (K (z,1)).val ∈ layer252 p) ∧
      ∀ z : S, z.val ∈ layer252 p → ∀ t, K (z,t) = z := by
  choose r e using fun j z => (A j).onto z
  let F (j : ℕ) (z : window266 S p (j+1)) := (A j).path.curry (r j z)
  have cont (j : ℕ) : Continuous (F j) := by
    have c : Continuous (fun x => F j ((A j).q x)) := by
      apply (A j).path.curry.continuous.congr
      intro x
      apply ContinuousMap.ext
      intro t
      exact (A j).overlap _ _ (e j ((A j).q x)).symm t
    exact continuous_def.mpr fun V h => (A j).finalOpen _ (h.preimage c)
  let H (j : ℕ) := (⟨F j,cont j⟩ :
    C(↥(window266 S p (j+1)),C(I,↥(window266 S p (j+1))))).uncurry
  apply selectedV7266Global o a H
  · exact fun j x => ((A j).start _).trans (e j x)
  · exact fun j x => (A j).stop _
  · intro j x h t
    exact ((A j).fixed (r j x) (by rw [e]; exact h) t).trans (e j x)
end Tubes

section Marking
theorem selectedV7267Vertex (g : C(D 0,Real252)) (b : Labels252) :
    tight266 g b ↔ Set.range g ⊆ layer252 0 := by
  have e := selectedV7265Solid b 0 (fun i h => congrArg b (show i = 0 by omega))
  constructor
  · exact fun h => h.2 0 e
  · intro a
    exact ⟨fun p _ => e.trans (selectedV7261Mono (Nat.zero_le p)),
      fun p _ => a.trans (selectedV7261Mono (Nat.zero_le p))⟩

theorem selectedV7267Missing :
    ∃ g : C(D 0,Real252), (∀ b, coupled264 0 g b) ∧ ¬ ∃ b, tight266 g b := by
  let b := labels264 false true false
  have a : ¬ Set.range (chart252 1 b) ⊆ layer252 0 :=
    fun h => Bool.noConfusion (show false = true from (selectedV7265Edge b).mp h)
  obtain ⟨z,⟨x,rfl⟩,d⟩ := Set.not_subset.mp a
  let g : C(D 0,Real252) := ContinuousMap.const _ (chart252 1 b x)
  refine ⟨g,?_,?_⟩
  · intro c
    have e := selectedV7265Solid c 0 (fun i h => congrArg c (show i = 0 by omega))
    exact fun p _ => e.trans (selectedV7261Mono (Nat.zero_le p))
  rintro ⟨c,h⟩
  exact d ((selectedV7267Vertex g c).mp h ⟨_root_.stdSimplex.vertex 0,rfl⟩)
end Marking

section Kernel
def residual267 (A : Mark262) : Mark262 :=
  fun j s g b => A j s g b - A j s (cell262 j b) b

theorem selectedV7267Kernel (A : Mark262) : sample262 (residual267 A) = 0 := by
  funext j s b
  exact sub_self _

theorem selectedV7267Filtered {i : ℤ} {A : Mark262} (h : coupledRel264 i A) :
    coupledRel264 i (residual267 A) := by
  intro j s g b u r e a
  exact sub_eq_zero.mpr ((h j s g b u r e a).trans
    (h j s _ b (selectedV7264Chart j b) r e (selectedV7264Respects u r a)).symm)

theorem selectedV7267Chain (A : Mark262) (s : Sim231 U (n+1))
    (g : C(D (n+1),Real252)) (b : Labels252) :
    diff262 (residual267 A) s g b =
      diff262 A s g b - diff262 A s (cell262 (n+1) b) b := by
  unfold diff262
  refine Eq.trans (selectedV7242Eq (n+2) (g := fun i =>
    A n (pack242 s (fun j : Index249 n => ix242 (n+1) (skip242 i j.val)))
      (g.comp (face262 n i)) (b ∘ skip242 i) -
    A n (pack242 s (fun j : Index249 n => ix242 (n+1) (skip242 i j.val)))
      ((cell262 (n+1) b).comp (face262 n i)) (b ∘ skip242 i)) ?_) ?_
  · intro i h
    simp only [residual267,selectedV7263Face b i h]
  simp only [alt242,smul_sub,Finset.sum_sub_distrib]

def primitive267 (A K : Mark262) := ∀ j (s : Sim231 U (j+1)) g b,
  coupled264 (j+1) g b → diff262 A s g b = K (j+1) s g b

theorem selectedV7267Primitive (K : Mark262) (h : sample262 K = 0) (i : ℤ) :
    (∃ A, coupledRel264 i A ∧ primitive267 A K) ↔
    ∃ A, coupledRel264 i A ∧ sample262 A = 0 ∧ primitive267 A K := by
  constructor
  · rintro ⟨A,f,d⟩
    refine ⟨residual267 A,selectedV7267Filtered f,selectedV7267Kernel A,?_⟩
    intro j s g b u
    have z : K (j+1) s (cell262 (j+1) b) b = 0 :=
      congrFun (congrFun (congrFun h (j+1)) s) b
    rw [selectedV7267Chain,d j s g b u,d j s _ b (selectedV7264Chart _ _),z,sub_zero]
  · rintro ⟨A,f,_,d⟩
    exact ⟨A,f,d⟩

theorem selectedV7267TightFace {g : C(D (n+1),Real252)} {b : Labels252}
    (a : tight266 g b) (i : ℕ) (h : i < n+2) :
    tight266 (g.comp (face262 n i)) (b ∘ skip242 i) :=
  ⟨selectedV7264Faces a.1 i h,a.2.2 i h⟩

def tightRel267 (i : ℤ) (A : Mark262) : Prop :=
  ∀ j s (g : C(D j,Real252)) b, tight266 g b →
    ∀ p : ℕ, (p : ℤ) < i → Set.range g ⊆ layer252 p → A j s g b = 0

def exact267 (A K : Mark262) := ∀ j (s : Sim231 U (j+1)) g b,
  tight266 g b → diff262 A s g b = K (j+1) s g b

theorem selectedV7267Tight (K : Mark262) (h : sample262 K = 0) (i : ℤ) :
    (∃ A, tightRel267 i A ∧ exact267 A K) ↔
    ∃ A, tightRel267 i A ∧ sample262 A = 0 ∧ exact267 A K := by
  have chart (j : ℕ) (b : Labels252) : tight266 (cell262 j b) b :=
    ⟨selectedV7264Chart j b,selectedV7266Reverse j b⟩
  constructor
  · rintro ⟨A,f,d⟩
    refine ⟨residual267 A,?_,selectedV7267Kernel A,?_⟩
    · intro j s g b u r e a
      exact sub_eq_zero.mpr ((f j s g b u r e a).trans
        (f j s _ b (chart j b) r e (selectedV7264Respects u.1 r a)).symm)
    intro j s g b u
    have z : K (j+1) s (cell262 (j+1) b) b = 0 :=
      congrFun (congrFun (congrFun h (j+1)) s) b
    rw [selectedV7267Chain,d j s g b u,d j s _ b (chart _ _),z,sub_zero]
  · rintro ⟨A,f,_,d⟩
    exact ⟨A,f,d⟩
end Kernel

section Local
open KUOS.Architecture.QiC60SharedEdgeV7120
variable {b c : Bool}

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
variable {s : Sim231 X₀ n}

theorem selectedV7267Restrict (g : C(D m,D n)) :
    Function.Bijective (fun u : Sheet263 s => restrict263 u g) := by
  constructor
  · intro u v h
    rcases selectedV7263Two u v with a|a
    · exact a.symm
    subst v
    exact False.elim (selectedV7263Free (restrict263 u g) h.symm)
  intro v
  let u : Sheet263 s := ⟨pick238 s,selectedV7238Pick s⟩
  rcases selectedV7263Two (restrict263 u g) v with a|a
  · exact ⟨u,a.symm⟩
  exact ⟨turn263 u,a.symm⟩

def route267 (b : Bool) (s : Sim231 X₀ n) (g : C(D m,D n)) (h : C(D p,D n)) :
    Fibre263 b (s.comp g) ≃ Fibre263 b (s.comp h) :=
  (along263 b s g).trans (along263 b s h).symm

theorem selectedV7267Transport (u : Sheet263 s) (g : C(D m,D n)) (h : C(D p,D n)) :
    route267 b s g h = transport263 b (restrict263 u g) (restrict263 u h) := by
  apply Equiv.ext
  intro F
  apply (along263 b s h).injective
  change along263 b s h ((along263 b s h).symm (along263 b s g F)) = _
  rw [Equiv.apply_symm_apply,selectedV7263Along u g,selectedV7263Along u h]
  exact (selectedV7263Trans _ _ _ _).symm

theorem selectedV7267Triangle (g : C(D m,D n)) (h : C(D p,D n)) (l : C(D q,D n))
    (F : Fibre263 b (s.comp g)) :
    route267 b s h l (route267 b s g h F) = route267 b s g l F := by
  simp only [route267,Equiv.trans_apply,Equiv.apply_symm_apply]

theorem selectedV7267Add {F G R T : ZR264 b n}
    (h : rel266 b n F G) (e : rel266 b n R T) :
    rel266 b n (addZ265 F R) (addZ265 G T) := by
  cases n with
  | zero => exact congrArg₂ addZ265 (show F = G from h) (show R = T from e)
  | succ n => exact selectedV7265AddExact h e

theorem selectedV7267Refl (F : ZR264 b n) : rel266 b n F F := by
  cases n with
  | zero => exact Eq.refl F
  | succ n => exact selectedV7265Refl F

def sum267 (x y : R266 b n) : R266 b n :=
  Quot.lift (fun F : ZR264 b n => Quot.map (addZ265 F)
    (fun _ _ e => selectedV7267Add (selectedV7267Refl F) e))
    (by
      intro F G e
      funext z
      refine Quot.inductionOn z ?_
      intro T
      exact Quot.sound (selectedV7267Add e (selectedV7267Refl T))) x y

def localSum267 (x y : L266 b n) : L266 b n :=
  iso266 b n (sum267 ((iso266 b n).symm x) ((iso266 b n).symm y))

theorem selectedV7267Sum (F G : ZL264 b n) :
    ∃ H : ZL264 b n, (∀ s u, (H.val s).val u = (F.val s).val u + (G.val s).val u) ∧
      localSum267 (Quot.mk _ F) (Quot.mk _ G) = Quot.mk _ H := by
  obtain ⟨A,rfl⟩ := (cycle264 b n).surjective F
  obtain ⟨B,rfl⟩ := (cycle264 b n).surjective G
  refine ⟨cycle264 b _ (addZ265 A B),fun _ _ => rfl,?_⟩
  change localSum267 (iso266 b n (Quot.mk _ A)) (iso266 b n (Quot.mk _ B)) = _
  rw [localSum267,Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rfl

theorem selectedV7267Natural (f : Map259) (x y : L266 b n) :
    pull266 f (localSum267 x y) = localSum267 (pull266 f x) (pull266 f y) := by
  refine Quot.inductionOn x ?_
  intro F
  refine Quot.inductionOn y ?_
  intro G
  obtain ⟨H,h,e⟩ := selectedV7267Sum F G
  rw [e]
  change Quot.mk _ (lz264 f H) = localSum267 (Quot.mk _ (lz264 f F)) (Quot.mk _ (lz264 f G))
  obtain ⟨J,j,d⟩ := selectedV7267Sum (lz264 f F) (lz264 f G)
  rw [d]
  apply congrArg (Quot.mk _)
  apply Subtype.ext
  funext s
  apply Subtype.ext
  funext u
  rw [j]
  exact h (f.bot.comp s) (map263 f u)

theorem selectedV7267Left (x y : L266 b p) (z : L266 c q) :
    localTimes266 (localSum267 x y) z = localSum267 (localTimes266 x z) (localTimes266 y z) := by
  obtain ⟨a,rfl⟩ := (iso266 b p).surjective x
  obtain ⟨d,rfl⟩ := (iso266 b p).surjective y
  obtain ⟨e,rfl⟩ := (iso266 c q).surjective z
  simp only [localSum267,localTimes266,Equiv.symm_apply_apply]
  apply congrArg (iso266 _ _)
  refine Quot.inductionOn a ?_
  intro F
  refine Quot.inductionOn d ?_
  intro G
  refine Quot.inductionOn e ?_
  intro T
  change Quot.mk _ (cupZ265 (addZ265 F G) T) = Quot.mk _ (addZ265 (cupZ265 F T) (cupZ265 G T))
  apply congrArg (Quot.mk _)
  apply Subtype.ext
  apply Subtype.ext
  funext u
  have h0 := selectedV7263Cup (plus265 F.val G.val) T.val (down230.comp u) ⟨u,rfl⟩
  have h1 := selectedV7263Cup F.val T.val (down230.comp u) ⟨u,rfl⟩
  have h2 := selectedV7263Cup G.val T.val (down230.comp u) ⟨u,rfl⟩
  exact h0.trans ((add_mul _ _ _).trans (congrArg₂ (· + ·) h1 h2).symm)

theorem selectedV7267Right (x y : L266 b p) (z : L266 c q) :
    localTimes266 z (localSum267 x y) = localSum267 (localTimes266 z x) (localTimes266 z y) := by
  obtain ⟨a,rfl⟩ := (iso266 b p).surjective x
  obtain ⟨d,rfl⟩ := (iso266 b p).surjective y
  obtain ⟨e,rfl⟩ := (iso266 c q).surjective z
  simp only [localSum267,localTimes266,Equiv.symm_apply_apply]
  apply congrArg (iso266 _ _)
  refine Quot.inductionOn a ?_
  intro F
  refine Quot.inductionOn d ?_
  intro G
  refine Quot.inductionOn e ?_
  intro T
  change Quot.mk _ (cupZ265 T (addZ265 F G)) = Quot.mk _ (addZ265 (cupZ265 T F) (cupZ265 T G))
  apply congrArg (Quot.mk _)
  apply Subtype.ext
  apply Subtype.ext
  funext u
  have h0 := selectedV7263Cup T.val (plus265 F.val G.val) (down230.comp u) ⟨u,rfl⟩
  have h1 := selectedV7263Cup T.val F.val (down230.comp u) ⟨u,rfl⟩
  have h2 := selectedV7263Cup T.val G.val (down230.comp u) ⟨u,rfl⟩
  exact h0.trans ((mul_add _ _ _).trans (congrArg₂ (· + ·) h1 h2).symm)
end Local

section Trees
variable {Z : Type} [TopologicalSpace Z]

theorem selectedV7267Insert (i : Fin (m+1)) {x y : Tree254 Z n} {u v : Tree254 Z m}
    (l : Relation.ReflTransGen Sub262 x y) (r : Relation.ReflTransGen Sub262 u v) :
    Relation.ReflTransGen Sub262 (.insertAt i x u) (.insertAt i y v) :=
  .single (.both i (selectedV7262Sub l) (selectedV7262Sub r))

theorem selectedV7267Fill (h : 2 ≤ m) (u v : Tree254 (Rim248 m) n)
    (a : Relation.ReflTransGen Sub262 u v) :
    ∃ f : C(Metric248 m × I,Metric248 n),
      (∀ z, f (z,0) = eval254 (extendTree264 h u) z ∧ f (z,1) = eval254 (extendTree264 h v) z) ∧
      (∀ z : Rim248 m, ∀ t, f (z.val,t) = eval254 u z) ∧
      ∀ g : C(Metric248 m × I,Metric248 n),
        (∀ z, g (z,0) = eval254 (extendTree264 h u) z ∧ g (z,1) = eval254 (extendTree264 h v) z) →
        (∀ z : Rim248 m, ∀ t, g (z.val,t) = eval254 u z) →
        ∃ H : C((Metric248 m × I) × I,Metric248 n),
          (∀ x, H (x,0) = f x ∧ H (x,1) = g x) ∧
          (∀ z t, H ((z,0),t) = f (z,0) ∧ H ((z,1),t) = f (z,1)) ∧
          ∀ z : Rim248 m, ∀ s t, H ((z.val,s),t) = eval254 u z := by
  obtain ⟨f,e,d⟩ := selectedV7265Interior h u v a
  refine ⟨f,e,d,?_⟩
  intro g k r
  obtain ⟨H,j,l,w⟩ := selectedV7266Square (Set.range (fun z : Rim248 m => z.val)) f g
    (fun z => (e z).1.trans (k z).1.symm) (fun z => (e z).2.trans (k z).2.symm)
    (by rintro _ ⟨z,rfl⟩ t; exact (d z t).trans (r z t).symm)
  exact ⟨H,j,l,fun z s t => (w _ ⟨z,rfl⟩ s t).trans (d z s)⟩
end Trees

#print axioms selectedV7267Slide
#print axioms selectedV7267Tube
#print axioms selectedV7267Seam
#print axioms selectedV7267Descent
#print axioms selectedV7267Vertex
#print axioms selectedV7267Missing
#print axioms selectedV7267Kernel
#print axioms selectedV7267Filtered
#print axioms selectedV7267Chain
#print axioms selectedV7267Primitive
#print axioms selectedV7267TightFace
#print axioms selectedV7267Tight
#print axioms selectedV7267Restrict
#print axioms selectedV7267Transport
#print axioms selectedV7267Triangle
#print axioms selectedV7267Add
#print axioms selectedV7267Refl
#print axioms selectedV7267Sum
#print axioms selectedV7267Natural
#print axioms selectedV7267Left
#print axioms selectedV7267Right
#print axioms selectedV7267Insert
#print axioms selectedV7267Fill
end
end KUOS.Architecture.QiC60KanV7267
