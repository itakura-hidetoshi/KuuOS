import KUOS.Architecture.QiC60KanV7_270

/-! Labelled chart periods and functorial filtered comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7271
open KUOS.Architecture.QiC60KanV7270
open KUOS.Architecture.QiC60KanV7269
open KUOS.Architecture.QiC60KanV7268
open KUOS.Architecture.QiC60KanV7267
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

open KUOS.Architecture.QiC60KanV7239 KUOS.Architecture.QiC60KanV7223
open Homeomorph
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "M₀" => _root_.stdSimplex.map

section Chart
def two271 (a b : Bool) (t : Labels252) : Labels252
  | 0 => a
  | 1 => b
  | n+2 => t n

def three271 (a b c : Bool) (t : Labels252) : Labels252
  | 0 => a
  | 1 => b
  | 2 => c
  | n+3 => t n

def cell271 (a b : Bool) := cell262 1 (labels264 a b false)

theorem selectedV7271Flip (a b : Bool) : cell271 (!a) (!b) = cell271 a b := by
  let v := labels264 a b false
  have h : cell262 1 (Bool.not ∘ v) = cell262 1 v :=
    ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck 1 v x)
  rw [selectedV7264Cell (Bool.not ∘ v)] at h
  exact h

abbrev Q271 := Words270 ⧸ null270
def res271 : Words270 →+ Q271 := QuotientAddGroup.mk' null270

theorem selectedV7271Zero (w : Words270) : res271 w = 0 ↔ w ∈ null270 :=
  QuotientAddGroup.eq_zero_iff w

def v271 (s : Sim231 U 1) (t : Labels252) (i j : Fin 2) (a b c d : Bool) :=
  res271 (edge270 (pack242 s (m := 1) ![i,j],cell271 a b,two271 c d t))

variable (s : Sim231 U 1) (t : Labels252) (i j l : Fin 2) (a b c d e f : Bool)

theorem selectedV7271Match (h : (a = b ↔ c = d)) : v271 s t i j a b c d = 0 := by
  have eq : cell271 a b = cell262 1 (two271 c d t) := by
    rw [selectedV7264Cell (two271 c d t)]
    change cell271 a b = cell271 c d
    cases a <;> cases b <;> cases c <;> cases d <;> first
      | rfl
      | exact selectedV7271Flip _ _
      | exact (selectedV7271Flip _ _).symm
      | simp_all
  unfold v271
  rw [eq,selectedV7271Zero]
  apply AddSubgroup.subset_closure
  exact Or.inr ⟨_,⟨selectedV7264Chart 1 _,selectedV7266Reverse 1 _⟩,rfl⟩

theorem selectedV7271Triangle :
    v271 s t j l b e d f - v271 s t i l a e c f + v271 s t i j a b c d = 0 := by
  let T : Mark270 2 := (pack242 s (m := 2) ![i,j,l],cell262 2 (labels264 a b e),three271 c d f t)
  have h : res271 (triangle270 T) = 0 :=
    (selectedV7271Zero _).mpr (AddSubgroup.subset_closure (Or.inl ⟨T,rfl⟩))
  have face (r : ℕ) (hr : r < 3) :
      side270 r T =
      (pack242 s (m := 1) (![i,j,l] ∘ skip263 1 r),
       cell271 ((labels264 a b e) (skip242 r 0)) ((labels264 a b e) (skip242 r 1)),
       three271 c d f t ∘ skip242 r) := by
    unfold side270 T
    dsimp only
    rw [selectedV7263Face _ r hr,selectedV7264Cell (labels264 a b e ∘ skip242 r)]
    refine Prod.ext ?_ rfl
    apply ContinuousMap.ext
    intro x
    change s (M₀ ![i,j,l] (M₀ (skip263 1 r) x)) = _
    rw [_root_.stdSimplex.map_comp_apply]
    rfl
  have p0 : (![i,j,l] ∘ skip263 1 0) = ![j,l] := by funext u; fin_cases u <;> rfl
  have p1 : (![i,j,l] ∘ skip263 1 1) = ![i,l] := by funext u; fin_cases u <;> rfl
  have p2 : (![i,j,l] ∘ skip263 1 2) = ![i,j] := by funext u; fin_cases u <;> rfl
  have q0 : three271 c d f t ∘ skip242 0 = two271 d f t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q1 : three271 c d f t ∘ skip242 1 = two271 c f t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q2 : three271 c d f t ∘ skip242 2 = two271 c d t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  rw [triangle270,face 0 (by decide),face 1 (by decide),face 2 (by decide),
    p0,p1,p2,q0,q1,q2,map_add,map_sub] at h
  exact h

theorem selectedV7271Double : v271 s t i j a b c d + v271 s t i j a b c d = 0 := by
  by_cases h : a = b ↔ c = d
  · rw [selectedV7271Match s t i j a b c d h,zero_add]
  have k : (!a) = b ↔ c = d := by cases a <;> cases b <;> simp_all
  have r := selectedV7271Triangle s t i i j a (!a) c c b d
  rw [selectedV7271Match s t i j (!a) b c d k,zero_sub,neg_add_eq_zero] at r
  have z := selectedV7271Triangle s t i i i a (!a) c c a c
  rw [selectedV7271Match s t i i a a c c (by simp),sub_zero] at z
  have g : v271 s t i i (!a) a c c = v271 s t i i a (!a) c c := by
    unfold v271
    rw [← selectedV7271Flip a (!a),Bool.not_not]
  rw [g] at z
  rw [← r] at z
  exact z

theorem selectedV7271Cell (u : Labels252) :
    (2 : ℤ) • edge270 (s,cell262 1 u,t) ∈ null270 := by
  have x := selectedV7271Double s (fun k => t (k+2)) 0 1 (u 0) (u 1) (t 0) (t 1)
  have y : two271 (t 0) (t 1) (fun k => t (k+2)) = t := by
    funext k; match k with | 0 | 1 | _+2 => rfl
  have p : pack242 s (m := 1) ![0,1] = s := by
    rw [show (![0,1] : Fin 2 → Fin 2) = id by funext k; fin_cases k <;> rfl]
    apply ContinuousMap.ext
    intro z
    change s (M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply]
  unfold v271 at x
  rw [p,y] at x
  rw [← selectedV7271Zero,map_zsmul,show (2 : ℤ) = 1+1 by decide,add_smul,one_smul,selectedV7264Cell u]
  exact x

end Chart

section Invisible

def delta271 (A : Mark262) : Mark262
  | 0,_,_,_ => 0
  | _+1,s,g,b => diff262 A s g b

theorem selectedV7271Sub (A B : Mark262) :
    delta271 (A-B) = delta271 A - delta271 B := by
  funext n s g b
  cases n with
  | zero => exact (sub_self (0 : ℤ)).symm
  | succ n =>
    simp [delta271,diff262,alt242,mul_sub,Finset.sum_sub_distrib]

theorem selectedV7271Faces (i j : ℕ) (h : i ≤ j) :
    (face262 (n+1) (j+1)).comp (face262 n i) =
    (face262 (n+1) i).comp (face262 n j) := by
  have k : skip263 (n+1) (j+1) ∘ skip263 n i = skip263 (n+1) i ∘ skip263 n j := by
    funext u
    apply Fin.ext
    simp only [Function.comp_apply,selectedV7263Skip,selectedV7242Skip i j _ h]
  apply ContinuousMap.ext
  intro x
  change M₀ (skip263 (n+1) (j+1)) (M₀ (skip263 n i) x) =
    M₀ (skip263 (n+1) i) (M₀ (skip263 n j) x)
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply,k]

theorem selectedV7271Square (A : Mark262) : delta271 (delta271 A) = 0 := by
  funext j s g b
  match j with
  | 0 => rfl
  | 1 => simp [delta271,diff262,alt242]
  | n+2 =>
    let F (i j : ℕ) := (face262 (n+1) i).comp (face262 n j)
    let f (i j : ℕ) := A n (s.comp (F i j)) (g.comp (F i j)) (b ∘ skip242 i ∘ skip242 j)
    change alt242 ((n+2)+1) (fun i => alt242 (n+2) (f i)) = 0
    apply selectedV7242Cancel
    intro i j h
    have z : skip242 (j+1) ∘ skip242 i = skip242 i ∘ skip242 j :=
      funext fun k => selectedV7242Skip i j k h
    unfold f F
    rw [selectedV7271Faces i j h,z]

theorem selectedV7271Stable (A : Mark262) (h : invisible268 A) :
    invisible268 (delta271 A) := by
  intro j s g b t
  cases j with
  | zero => rfl
  | succ n => exact selectedV7268Invisible A h s t

def Acyclic271 := ∀ K, invisible268 K → delta271 K = 0 →
  ∃ A, invisible268 A ∧ delta271 A = K

def Extend271 := ∀ B, invisible268 (delta271 B) →
  ∃ C, delta271 C = 0 ∧ invisible268 (B-C)

def Detect271 := ∀ B, delta271 B = 0 → invisible268 B → ∃ C, delta271 C = B

theorem selectedV7271Descent : Acyclic271 ↔ Extend271 ∧ Detect271 := by
  constructor
  · intro a
    constructor
    · intro B h
      obtain ⟨A,k,e⟩ := a _ h (selectedV7271Square B)
      exact ⟨B-A,by rw [selectedV7271Sub,e,sub_self],by rwa [sub_sub_cancel]⟩
    intro B e h
    obtain ⟨A,_,k⟩ := a B h e
    exact ⟨A,k⟩
  rintro ⟨extn,det⟩ K h e
  obtain ⟨B,rfl⟩ := det K e h
  obtain ⟨C,z,w⟩ := extn B h
  exact ⟨B-C,w,by rw [selectedV7271Sub,z,sub_zero]⟩

theorem selectedV7271Obstruction (B : Mark262) (h : invisible268 (delta271 B))
    (t : ∀ C, delta271 C = 0 → ¬ invisible268 (B-C)) :
    invisible268 (delta271 B) ∧ delta271 (delta271 B) = 0 ∧
      ¬ ∃ A, invisible268 A ∧ delta271 A = delta271 B := by
  refine ⟨h,selectedV7271Square B,?_⟩
  rintro ⟨A,k,e⟩
  exact t (B-A) (by rw [selectedV7271Sub,e,sub_self]) (by rwa [sub_sub_cancel])

end Invisible

section Functorial
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

theorem selectedV7271Id {b : Bool} (x : L266 b n) : pull266 id259 x = x := by
  induction x using Quot.inductionOn with
  | h F => rfl

theorem selectedV7271Comp {b : Bool} (f g : Map259) (x : L266 b n) :
    pull266 (compose259 f g) x = pull266 g (pull266 f x) := by
  induction x using Quot.inductionOn with
  | h F => rfl

theorem selectedV7271Identity : action270 id259 = RingHom.id Total270 := by
  apply RingHom.ext
  intro x
  change pullTotal270 id259 x = x
  induction x using DirectSum.induction_on with
  | zero => exact map_zero _
  | of i x =>
    change pullTotal270 id259 (put270 i x) = put270 i x
    rw [selectedV7270Pull,selectedV7271Id]
  | add x y h k => rw [map_add,h,k]

theorem selectedV7271Compose (f g : Map259) :
    action270 (compose259 f g) = (action270 g).comp (action270 f) := by
  apply RingHom.ext
  intro x
  change pullTotal270 (compose259 f g) x = pullTotal270 g (pullTotal270 f x)
  induction x using DirectSum.induction_on with
  | zero => simp
  | of i x =>
    change pullTotal270 (compose259 f g) (put270 i x) = pullTotal270 g (pullTotal270 f (put270 i x))
    rw [selectedV7270Pull,selectedV7270Pull,selectedV7270Pull,selectedV7271Comp]
  | add x y h k => rw [map_add,map_add,map_add,h,k]

theorem selectedV7271VertexId : vertexAction270 id259 = RingHom.id VTotal270 := by
  apply RingHom.ext
  intro x
  change comparison270 (action270 id259 (comparison270.symm x)) = x
  rw [selectedV7271Identity,RingHom.id_apply,RingEquiv.apply_symm_apply]

theorem selectedV7271VertexComp (f g : Map259) :
    vertexAction270 (compose259 f g) = (vertexAction270 g).comp (vertexAction270 f) := by
  apply RingHom.ext
  intro x
  change comparison270 (action270 (compose259 f g) (comparison270.symm x)) =
    comparison270 (action270 g (comparison270.symm (comparison270 (action270 f (comparison270.symm x)))))
  rw [selectedV7271Compose,RingEquiv.symm_apply_apply]
  rfl

end Functorial

section Reduction
def cells271 : AddSubgroup Words270 :=
  AddSubgroup.closure {w | ∃ (s : Sim231 U 1) (u t : Labels252), w = edge270 (s,cell262 1 u,t)}

theorem selectedV7271Span : cells271 ≤ null270.comap (AddMonoidHom.mk'
    (fun w : Words270 => (2 : ℤ) • w) (fun _ _ => smul_add _ _ _)) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,u,t,rfl⟩
  exact selectedV7271Cell s t u

def generated271 : AddSubgroup Words270 := null270 ⊔ cells271

theorem selectedV7271Reduce {w : Words270} (h : w ∈ generated271) :
    (2 : ℤ) • w ∈ null270 := by
  obtain ⟨x,hx,y,hy,rfl⟩ := AddSubgroup.mem_sup.mp h
  rw [smul_add]
  exact null270.add_mem (null270.zsmul_mem hx _) (selectedV7271Span hy)

theorem selectedV7271Periods (K : Mark262) (h : invisible268 K)
    (d : ∀ (s : Sim231 U 2) g b, diff262 K s g b = 0)
    {w : Words270} (a : w ∈ generated271) : cost270 K w = 0 := by
  have e : cost270 K ((2 : ℤ) • w) = 0 := selectedV7270Null K h d (selectedV7271Reduce a)
  rw [map_zsmul,zsmul_eq_mul] at e
  exact (mul_eq_zero.mp e).resolve_left (by decide)

theorem selectedV7271Residual (K : Mark262) (h : invisible268 K)
    (d : ∀ (s : Sim231 U 2) g b, diff262 K s g b = 0)
    (reduce : ∀ x w, Walk270 x x w → ∃ r : ℤ, r ≠ 0 ∧ r • w ∈ generated271) :
    ∃ A, invisible268 A ∧ exactOne269 A K := by
  apply selectedV7270HOne K h d
  intro x w u
  obtain ⟨r,t,v⟩ := reduce x w u
  exact ⟨2*r,mul_ne_zero (by decide) t,by rw [mul_smul]; exact selectedV7271Reduce v⟩

end Reduction

section Detour
def ff271 := labels264 false false false
def ft271 := labels264 false true false
def tf271 := labels264 true false false

theorem selectedV7271Mismatch (A : Mark262) (e : delta271 A = 0)
    (z : val264 A false false ff271 = 0)
    (y : val264 A false true tf271 = 0) :
    val264 A false false ft271 = 0 := by
  have d (u v : Labels252) : diff262 A (const264 2) (cell262 2 u) v = 0 :=
    congrFun (congrFun (congrFun (congrFun e 2) _) _) _
  have r := selectedV7264Triangle A ft271 ff271 (d _ _)
  have u : ff271 = fun _ => false := by funext j; simp [ff271,labels264]
  rw [u] at r
  change val264 A true false (fun _ => false) - val264 A false false (fun _ => false) +
    val264 A false true (fun _ => false) = 0 at r
  rw [← u] at r
  have g : val264 A true false ff271 = val264 A false true ff271 := by
    exact congrArg (fun t => A 1 (const264 1) t ff271) (selectedV7271Flip false true)
  rw [g,z] at r
  have v := selectedV7264Triangle A (labels264 false false true) ft271 (d _ _)
  have a : ft271 ∘ skip242 0 = tf271 := by
    funext k; match k with | 0 | 1 | _+2 => rfl
  have b : ft271 ∘ skip242 1 = ff271 := by
    funext k; match k with | 0 | 1 | _+2 => rfl
  have c : ft271 ∘ skip242 2 = ft271 := by
    funext k; match k with | 0 | 1 | _+2 => rfl
  rw [a,b,c] at v
  change val264 A false true tf271 - val264 A false true ff271 + val264 A false false ft271 = 0 at v
  omega

theorem selectedV7271Detour (B : Mark262) (h : invisible268 (delta271 B))
    (z : val264 B false false ff271 = 0) (y : val264 B false true tf271 = 0)
    (g : C(D 2,Real252)) (a : g.comp (face262 1 1) = cell271 false false)
    (b : g.comp (face262 1 2) = cell271 false false)
    (t : tight266 (g.comp (face262 1 0)) ft271)
    (nz : B 1 (const264 1) (g.comp (face262 1 0)) ft271 ≠ 0) :
    ¬ ∃ C, invisible268 C ∧ delta271 C = delta271 B := by
  refine (selectedV7271Obstruction B h ?_).2.2
  intro A e k
  have w (u : C(D 1,Real252)) (v : Labels252) (l : tight266 u v) :
      A 1 (const264 1) u v = B 1 (const264 1) u v :=
    (sub_eq_zero.mp (show B 1 (const264 1) u v - A 1 (const264 1) u v = 0 from k _ _ _ _ l)).symm
  have r (v : Labels252) := w (cell262 1 v) v ⟨selectedV7264Chart 1 v,selectedV7266Reverse 1 v⟩
  have m := r tf271
  rw [selectedV7264Cell tf271] at m
  change A 1 (const264 1) (cell271 true false) tf271 = B 1 (const264 1) (cell271 true false) tf271 at m
  rw [show cell271 true false = cell271 false true from selectedV7271Flip false true] at m
  have p : val264 A false false ff271 = 0 := (r ff271).trans z
  have q := selectedV7271Mismatch A e p (m.trans y)
  let l := three271 false false true (fun _ => false)
  have l0 : l ∘ skip242 0 = ft271 := by funext j; match j with | 0 | 1 | _+2 => rfl
  have l1 : l ∘ skip242 1 = ft271 := by funext j; match j with | 0 | 1 | _+2 => rfl
  have l2 : l ∘ skip242 2 = ff271 := by funext j; match j with | 0 | 1 | _+2 => rfl
  have d : diff262 A (const264 2) g l = 0 :=
    congrFun (congrFun (congrFun (congrFun e 2) _) _) _
  unfold diff262 at d
  rw [selectedV7264Alt,l0,l1,l2,a,b] at d
  change A 1 (const264 1) (g.comp (face262 1 0)) ft271 - val264 A false false ft271 +
    val264 A false false ff271 = 0 at d
  rw [q,p,sub_zero,add_zero,w _ _ t] at d
  exact nz d

end Detour

section Stage
variable {M N : Type} [AddCommGroup M] [AddCommGroup N] {S : Tower245 M} {T : Tower245 N}

theorem selectedV7271Window (F : FilterMap245 S T) (onto : Function.Surjective F.f)
    (p : ℕ) (reflect : ∀ j : ℤ, j ≤ (p : ℤ)+1 → ∀ x, F.f x ∈ T.level j → x ∈ S.level j)
    (r : ℕ) (i : ℤ) (h : i+r ≤ p) :
    Function.Bijective (pageMap245 F r i) := by
  constructor
  · intro x y e
    rw [← sub_eq_zero]
    have hx : pageMap245 F r i (x-y) = 0 := by rw [map_sub,e,sub_self]
    generalize x-y = w at hx ⊢
    obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 S r i) w
    change pageClass245 T r i (onCycle245 F r i v) = 0 at hx
    obtain ⟨y,a,b⟩ := (selectedV7245Boundary T r i _).mp hx
    obtain ⟨z,rfl⟩ := onto y
    apply (selectedV7245Boundary S r i v).mpr
    refine ⟨z,reflect _ (by omega) _ a,reflect _ (by omega) _ ?_⟩
    rw [map_sub,F.chain]
    exact b
  intro x
  obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 T r i) x
  obtain ⟨z,hz⟩ := onto v.val
  have a : z ∈ cycle245 S r i := by
    refine ⟨reflect _ (by omega) _ ?_,?_⟩
    · rw [hz]
      exact v.property.1
    change S.delta z ∈ S.level (i+r+1)
    apply reflect _ (by omega)
    rw [F.chain,hz]
    exact v.property.2
  refine ⟨pageClass245 S r i ⟨z,a⟩,?_⟩
  exact congrArg (pageClass245 T r i) (show onCycle245 F r i ⟨z,a⟩ = v from Subtype.ext hz)

abbrev Space271 (E : TopCat.{0}) := TopCat.of (E × Real252)
variable (E : TopCat.{0}) (p : ℕ)

def proj271 : Space271 E → Real252 := fun x => x.2
def embed271 : C(Prod270 E (layer252 p),Space271 E) :=
  ⟨fun x => (x.1,x.2.val),continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd)⟩

def global271 := tower257 _ (selectedV7257Skeletal (proj271 E))

def stage271 : FilterMap245 (global271 E)
    (tower257 _ (neighborhood270 E p).hb) :=
  pull270 (neighborhood270 E p).hb (selectedV7257Skeletal (proj271 E)) (embed271 E p)
    (by
      intro i x h
      change x ∈ flag270 E (layer252 p) p i at h
      rw [selectedV7270Skeletal] at h
      exact h)

theorem selectedV7271Onto : Function.Surjective (stage271 E p).f := by
  classical
  intro F
  let f (j : ℕ) (s : Sim231 (Prod270 E (layer252 p)) j) := (embed271 E p).comp s
  have inj (j : ℕ) : Function.Injective (f j) := by
    intro x y e
    apply ContinuousMap.ext
    intro z
    have q : ((x z).1,(x z).2.val) = ((y z).1,(y z).2.val) :=
      DFunLike.congr_fun e z
    have v := Prod.mk.inj q
    exact Prod.ext v.1 (Subtype.ext v.2)
  refine ⟨fun j => extend231 (Function.extend (f j) (fun s => F j (basis231 s)) (fun _ => 0)),?_⟩
  funext j
  apply selectedV7231Ext
  intro s
  change extend231 _ (push236 (embed271 E p) j (basis231 s)) = F j (basis231 s)
  rw [push236,selectedV7231Basis,selectedV7231Basis]
  exact (inj j).extend_apply _ _ s

theorem selectedV7271Reflect (i : ℤ) (h : i ≤ (p : ℤ)+1) (F : All257 (Space271 E))
    (a : (stage271 E p).f F ∈ (tower257 _ (neighborhood270 E p).hb).level i) :
    F ∈ (global271 E).level i := by
  intro j
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,hs,rfl⟩
  have k (x) : (s x).2 ∈ layer252 p :=
    selectedV7261Mono (by omega : (i-1).toNat ≤ p)
      (show s x ∈ skeletal257 (proj271 E) i from hs ⟨x,rfl⟩).2
  let u : Sim231 (Prod270 E (layer252 p)) j :=
    ⟨fun x => ((s x).1,⟨(s x).2,k x⟩),s.continuous.fst.prodMk (s.continuous.snd.subtype_mk k)⟩
  have w : basis231 u ∈ support256 _ (flag270 E (layer252 p) p i) j := by
    apply AddSubgroup.subset_closure
    refine ⟨u,?_,rfl⟩
    rintro _ ⟨x,rfl⟩
    exact Or.inr (hs ⟨x,rfl⟩)
  have z : F j (push236 (embed271 E p) j (basis231 u)) = 0 := a j w
  rw [push236,selectedV7231Basis] at z
  exact z

theorem selectedV7271Global (r : ℕ) (i : ℤ) (h : i+r ≤ p) :
    Function.Bijective (pageMap245 (stage271 E p) r i) :=
  selectedV7271Window _ (selectedV7271Onto E p) p (selectedV7271Reflect E p) r i h

theorem selectedV7271Serre (r : ℕ) (i : ℤ) (h : i+r ≤ p) :
    let P := neighborhood270 E p
    ∃ e : Page245 (global271 E) r i ≃+ Page245 (tower257 _ P.ha) r i,
      ∀ x, pageMap245 (restrict270 P) r i (e x) = pageMap245 (stage271 E p) r i x := by
  obtain ⟨e,w,_⟩ := selectedV7270Pages (neighborhood270 E p) r
  refine ⟨(AddEquiv.ofBijective _ (selectedV7271Global E p r i h)).trans (e i).symm,?_⟩
  intro x
  rw [← w]
  exact (e i).apply_symm_apply _

end Stage

section Higher
abbrev Cube271 (k : ℕ) := Fin k → I

theorem selectedV7271Cubes (k : ℕ) (h : 2 ≤ m)
    (F G : Tree254 (Rim248 m) n → C(Metric248 m × Cube271 k,Metric248 n))
    (rim : ∀ u (x : Rim248 m) t, F u (x.val,t) = eval254 u x ∧ G u (x.val,t) = eval254 u x)
    (faces : ∀ u x (t : Cube271 k) (j : Fin k), t j = 0 ∨ t j = 1 → F u (x,t) = G u (x,t)) :
    ∃ H : Tree254 (Rim248 m) n → C((Metric248 m × Cube271 k) × I,Metric248 n),
      (∀ u z, H u (z,0) = F u z ∧ H u (z,1) = G u z) ∧
      (∀ u (x : Rim248 m) t r, H u ((x.val,t),r) = canon270 h u x.val) ∧
      (∀ u x (t : Cube271 k) (j : Fin k), t j = 0 ∨ t j = 1 → ∀ r, H u ((x,t),r) = F u (x,t)) ∧
      ∀ u v x y, F u x = F v y → G u x = G v y → ∀ r, H u (x,r) = H v (y,r) := by
  obtain ⟨H,a,b,c⟩ := selectedV7268Family F G
  refine ⟨H,a,?_,fun u x t j w => b u _ (faces u x t j w),c⟩
  intro u x t r
  obtain ⟨e,d⟩ := rim u x t
  rw [b u _ (e.trans d.symm),e]
  obtain ⟨L,w,q,_⟩ := selectedV7270Straighten (n := n) h
  exact (q u x 1).symm.trans (w u x.val).2
end Higher

section Excursion

def clock271 (x : D 2) : I :=
  ⟨min 1 (2 * min (x.val 1) (x.val 2)),
    le_min zero_le_one (mul_nonneg (by norm_num) (le_min (x.property.1 _) (x.property.1 _))),
    min_le_left _ _⟩

theorem selectedV7271Excursion :
    ∃ g : C(D 2,Real252), g.comp (face262 1 1) = cell271 false false ∧
      g.comp (face262 1 2) = cell271 false false ∧ tight266 (g.comp (face262 1 0)) ft271 := by
  have no : ¬ Set.range (chart252 1 ft271) ⊆ layer252 0 :=
    fun h => Bool.noConfusion (show false = true from (selectedV7265Edge ft271).mp h)
  obtain ⟨_,⟨x,rfl⟩,hx⟩ := Set.not_subset.mp no
  let y := face262 0 0 (center251 0)
  have hy : chart252 1 ft271 y ∈ layer252 0 := by
    change ((cell262 1 ft271).comp (face262 0 0)) (center251 0) ∈ _
    rw [selectedV7263Face _ 0 (by decide)]
    exact selectedV7261Bound _ _ _
  obtain ⟨H,a,d,_,r⟩ := selectedV7252Homotopy (cell262 1 ft271)
    (ContinuousMap.const (D 0) y) (ContinuousMap.const _ x) ∅ (by simp)
  have c : Continuous clock271 := by
    have v (i : Fin 3) : Continuous (fun x : D 2 => x.val i) :=
      (continuous_apply i).comp continuous_subtype_val
    exact (continuous_const.min (continuous_const.mul ((v 1).min (v 2)))).subtype_mk _
  let g : C(D 2,Real252) := ⟨fun z => H (clock271 z,center251 0),H.continuous.comp (c.prodMk continuous_const)⟩
  have base : Set.range (cell271 false false) ⊆ layer252 0 :=
    (selectedV7265Edge ff271).mpr rfl
  have side (j : ℕ) (e : j = 1 ∨ j = 2) : g.comp (face262 1 j) = cell271 false false := by
    apply ContinuousMap.ext
    intro z
    have k : clock271 (face262 1 j z) = 0 := by
      apply Subtype.ext
      change min (1 : ℝ) (2 * min ((face262 1 j z).val 1) ((face262 1 j z).val 2)) = 0
      rcases e with rfl|rfl
      · have v : (face262 1 1 z).val 1 = 0 := selectedV7263Zero 1 (by decide) z
        rw [v,min_eq_left ((face262 1 1 z).property.1 2),mul_zero,min_eq_right zero_le_one]
      have v : (face262 1 2 z).val 2 = 0 := selectedV7263Zero 2 (by decide) z
      rw [v,min_eq_right ((face262 1 2 z).property.1 1),mul_zero,min_eq_right zero_le_one]
    change H (clock271 (face262 1 j z),center251 0) = _
    rw [k,a]
    exact (selectedV7269Base _ hy ff271 (center251 0)).trans
      (selectedV7269Base _ (base ⟨z,rfl⟩) ff271 (center251 0)).symm
  let u : D 1 := ⟨![1/2,1/2],by
    constructor
    · intro i; fin_cases i <;> norm_num
    change (∑ i : Fin 2, (![1/2,1/2] : Fin 2 → ℝ) i) = 1
    norm_num [Fin.sum_univ_two]⟩
  have hit : clock271 (face262 1 0 u) = 1 := by
    have v : (face262 1 0 u).val 1 = 1/2 := selectedV7263Coordinate 0 u 0
    have w : (face262 1 0 u).val 2 = 1/2 := selectedV7263Coordinate 0 u 1
    apply Subtype.ext
    change min (1 : ℝ) (2 * min ((face262 1 0 u).val 1) ((face262 1 0 u).val 2)) = 1
    rw [v,w]
    norm_num
  have ends (j : ℕ) (hj : j < 2) :
      tight266 ((g.comp (face262 1 0)).comp (face262 0 j)) (ft271 ∘ skip242 j) := by
    apply (selectedV7267Vertex _ _).mpr
    have e : (g.comp (face262 1 0)).comp (face262 0 j) =
        (g.comp (face262 1 (j+1))).comp (face262 0 0) :=
      congrArg g.comp (selectedV7271Faces 0 j (Nat.zero_le _)).symm
    rw [e,side _ (by omega)]
    rintro _ ⟨z,rfl⟩
    exact base ⟨_,rfl⟩
  refine ⟨g,side _ (by omega),side _ (by omega),⟨?_,fun j hj => (ends j hj).1⟩,
    ⟨?_,fun j hj => (ends j hj).2⟩⟩
  · intro p hp
    have pos : 1 ≤ p := by
      by_contra! bad
      have w := hp (Set.mem_range_self u)
      rw [show p = 0 by omega] at w
      change H (clock271 (face262 1 0 u),center251 0) ∈ layer252 0 at w
      rw [hit,d] at w
      exact hx w
    rintro _ ⟨z,rfl⟩
    exact selectedV7261Mono pos (selectedV7261Bound _ _ _)
  intro p hp
  rintro _ ⟨z,rfl⟩
  exact hp (r ⟨(clock271 (face262 1 0 z),center251 0),rfl⟩)
end Excursion

section Parity

structure Parity271 where
  val : C(D 1,Real252) → Bool
  base : val (cell271 false false) = false
  turn : val (cell271 false true) = true
  law : ∀ g : C(D 2,Real252), val (g.comp (face262 1 1)) =
    (val (g.comp (face262 1 0)) ^^ val (g.comp (face262 1 2)))

def weight271 (a b p : Bool) : ℤ := if p then 0 else sign264 b - sign264 a

def test271 (P : Parity271) : Mark262
  | 1,_,g,b => weight271 (b 0) (b 1) (P.val g)
  | _,_,_,_ => 0

theorem selectedV7271Table :
    ∀ a b c p q r : Bool, q = (p ^^ r) → (b = c → p = false) →
      (a = c → q = false) → (a = b → r = false) →
      weight271 b c p - weight271 a c q + weight271 a b r = 0 := by decide

theorem selectedV7271Test (P : Parity271) : invisible268 (delta271 (test271 P)) := by
  intro j s g b h
  match j with
  | 0 => rfl
  | 1 => simp [delta271,diff262,test271,alt242]
  | 2 =>
    have k (i : ℕ) (hi : i < 3) (a : b (skip242 i 0) = b (skip242 i 1)) :
        P.val (g.comp (face262 1 i)) = false := by
      have t := (selectedV7267TightFace h i hi).2.1 0
        ((selectedV7265Edge (b ∘ skip242 i)).mpr a)
      have e : g.comp (face262 1 i) = cell271 false false := by
        apply ContinuousMap.ext
        intro x
        exact (selectedV7269Base _ (t ⟨x,rfl⟩) ff271 (center251 0)).trans
          (selectedV7269Base _ ((selectedV7265Edge ff271).mpr rfl ⟨x,rfl⟩) ff271 (center251 0)).symm
      rw [e,P.base]
    change diff262 (test271 P) s g b = 0
    rw [diff262,selectedV7264Alt]
    exact selectedV7271Table (b 0) (b 1) (b 2) _ _ _ (P.law g)
      (k 0 (by decide)) (k 1 (by decide)) (k 2 (by decide))
  | _+3 => simp [delta271,diff262,test271,alt242]

theorem selectedV7271NonExact (P : Parity271) :
    ¬ ∃ C, invisible268 C ∧ delta271 C = delta271 (test271 P) := by
  obtain ⟨g,a,b,t⟩ := selectedV7271Excursion
  have v := P.law g
  rw [a,b,P.base,Bool.xor_false] at v
  refine selectedV7271Detour (test271 P) (selectedV7271Test P) ?_ ?_ g a b t ?_
  · change weight271 false false (P.val (cell271 false false)) = 0
    rw [P.base]
    decide
  · change weight271 true false (P.val (cell271 false true)) = 0
    rw [P.turn]
    rfl

  · change weight271 false true (P.val (g.comp (face262 1 0))) ≠ 0
    rw [← v]
    decide

theorem selectedV7271NoGo (P : Parity271) : ¬ Acyclic271 :=
  fun h => selectedV7271NonExact P (h _ (selectedV7271Test P) (selectedV7271Square _))
end Parity

section Category
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

/-- Opposite of the one-object category of the specified lifted maps. -/
inductive LiftOp271 : Type where
  | space

instance liftCategory271 : Category.{0} LiftOp271 where
  Hom _ _ := Map259
  id _ := id259
  comp f g := compose259 f g
  id_comp _ := rfl
  comp_id _ := rfl
  assoc _ _ _ := rfl

def localFunctor271 : LiftOp271 ⥤ RingCat.{0} where
  obj _ := RingCat.of Total270
  map f := RingCat.ofHom (action270 f)
  map_id _ := by
    change RingCat.ofHom (action270 id259) = _
    rw [selectedV7271Identity]
    rfl
  map_comp f g := by
    change RingCat.ofHom (action270 (compose259 f g)) = _
    rw [selectedV7271Compose]
    rfl

def vertexFunctor271 : LiftOp271 ⥤ RingCat.{0} where
  obj _ := RingCat.of VTotal270
  map f := RingCat.ofHom (vertexAction270 f)
  map_id _ := by
    change RingCat.ofHom (vertexAction270 id259) = _
    rw [selectedV7271VertexId]
    rfl
  map_comp f g := by
    change RingCat.ofHom (vertexAction270 (compose259 f g)) = _
    rw [selectedV7271VertexComp]
    rfl

def ringIso271 : RingCat.of Total270 ≅ RingCat.of VTotal270 where
  hom := RingCat.ofHom comparison270.toRingHom
  inv := RingCat.ofHom comparison270.symm.toRingHom
  hom_inv_id := by
    apply ConcreteCategory.hom_ext
    intro x
    exact comparison270.symm_apply_apply x
  inv_hom_id := by
    apply ConcreteCategory.hom_ext
    intro x
    exact comparison270.apply_symm_apply x

def natural271 : localFunctor271 ≅ vertexFunctor271 :=
  NatIso.ofComponents (fun _ => ringIso271) (by
    intro X Y f
    apply ConcreteCategory.hom_ext
    intro x
    exact (selectedV7270Natural f x).symm)

theorem selectedV7271Natural (x : Total270) :
    natural271.hom.app LiftOp271.space x = comparison270 x := rfl

theorem selectedV7271Inverse (y : VTotal270) :
    natural271.inv.app LiftOp271.space y = comparison270.symm y := rfl

end Category

section Reset

def wrap271 (s : Sim231 U 1) (g : C(D 1,Real252)) (i j : Fin 2) (a b : Bool) (t : Labels252) :=
  res271 (edge270 (pack242 s (m := 1) ![i,j],
    g.comp ⟨M₀ ![i,j],_root_.stdSimplex.continuous_map _⟩,two271 a b t))

theorem selectedV7271Prism (s : Sim231 U 1) (g : C(D 1,Real252)) (i j l : Fin 2)
    (a b c : Bool) (t : Labels252) :
    wrap271 s g j l b c t - wrap271 s g i l a c t + wrap271 s g i j a b t = 0 := by
  let T : Mark270 2 := (pack242 s (m := 2) ![i,j,l],
    g.comp ⟨M₀ ![i,j,l],_root_.stdSimplex.continuous_map _⟩,three271 a b c t)
  have h : res271 (triangle270 T) = 0 :=
    (selectedV7271Zero _).mpr (AddSubgroup.subset_closure (Or.inl ⟨T,rfl⟩))
  have face (r : ℕ) :
      side270 r T =
      (pack242 s (m := 1) (![i,j,l] ∘ skip263 1 r),
       g.comp ⟨M₀ (![i,j,l] ∘ skip263 1 r),_root_.stdSimplex.continuous_map _⟩,
       three271 a b c t ∘ skip242 r) := by
    refine Prod.ext ?_ (Prod.ext ?_ rfl)
    · apply ContinuousMap.ext
      intro x
      change s (M₀ ![i,j,l] (M₀ (skip263 1 r) x)) = _
      rw [_root_.stdSimplex.map_comp_apply]
      rfl
    apply ContinuousMap.ext
    intro x
    change g (M₀ ![i,j,l] (M₀ (skip263 1 r) x)) = _
    rw [_root_.stdSimplex.map_comp_apply]
    rfl
  have p0 : (![i,j,l] ∘ skip263 1 0) = ![j,l] := by funext u; fin_cases u <;> rfl
  have p1 : (![i,j,l] ∘ skip263 1 1) = ![i,l] := by funext u; fin_cases u <;> rfl
  have p2 : (![i,j,l] ∘ skip263 1 2) = ![i,j] := by funext u; fin_cases u <;> rfl
  have q0 : three271 a b c t ∘ skip242 0 = two271 b c t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q1 : three271 a b c t ∘ skip242 1 = two271 a c t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  have q2 : three271 a b c t ∘ skip242 2 = two271 a b t := by
    funext u; match u with | 0 | 1 | _+2 => rfl
  rw [triangle270,face 0,face 1,face 2,p0,p1,p2,q0,q1,q2,map_add,map_sub] at h
  exact h

def reset271 : Words270 →+ Words270 := FreeAbelianGroup.lift fun a : Mark270 1 =>
  edge270 (a.1,a.2.1,two271 false false (fun k => a.2.2 (k+2)))

def vertical271 (x : Mark270 0) : Q271 :=
  let v : C(D 1,D 0) := ⟨M₀ (fun _ => 0),_root_.stdSimplex.continuous_map _⟩
  res271 (edge270 (x.1.comp v,x.2.1.comp v,two271 (x.2.2 0) false (fun k => x.2.2 (k+1))))

theorem selectedV7271Vertical (a : Mark270 1) (r : ℕ) :
    vertical271 (side270 r a) =
      wrap271 a.1 a.2.1 (skip263 0 r 0) (skip263 0 r 0)
        (a.2.2 (skip242 r 0)) false (fun k => a.2.2 (skip242 r (k+1))) := by
  have p : skip263 0 r ∘ (fun _ : Fin 2 => 0) = ![skip263 0 r 0,skip263 0 r 0] := by
    funext u; fin_cases u <;> rfl
  unfold vertical271 wrap271
  apply congrArg res271
  apply congrArg edge270
  refine Prod.ext ?_ (Prod.ext ?_ rfl)
  · apply ContinuousMap.ext
    intro z
    change a.1 (M₀ (skip263 0 r) (M₀ (fun _ : Fin 2 => (0 : Fin 1)) z)) = _
    rw [_root_.stdSimplex.map_comp_apply,p]
    rfl
  apply ContinuousMap.ext
  intro z
  change a.2.1 (M₀ (skip263 0 r) (M₀ (fun _ : Fin 2 => (0 : Fin 1)) z)) = _
  rw [_root_.stdSimplex.map_comp_apply,p]
  rfl

theorem selectedV7271Straight (s : Sim231 U 1) (g : C(D 1,Real252)) (a b : Bool) (t : Labels252) :
    wrap271 s g 0 1 a b t = res271 (edge270 (s,g,two271 a b t)) := by
  have e : (⟨M₀ (![0,1] : Fin 2 → Fin 2),_root_.stdSimplex.continuous_map _⟩ : C(D 1,D 1)) =
      ContinuousMap.id _ := by
    apply ContinuousMap.ext
    intro z
    change M₀ (![0,1] : Fin 2 → Fin 2) z = z
    rw [show (![0,1] : Fin 2 → Fin 2) = id by funext k; fin_cases k <;> rfl,
      _root_.stdSimplex.map_id_apply]
  unfold wrap271 pack242
  rw [e]
  rfl

theorem selectedV7271ResetEdge (a : Mark270 1) :
    res271 (edge270 a) - res271 (reset271 (edge270 a)) =
      vertical271 (side270 1 a) - vertical271 (side270 0 a) := by
  rcases a with ⟨s,g,b⟩
  let t := fun k => b (k+2)
  have u := selectedV7271Prism s g 0 0 1 (b 0) false false t
  have v := selectedV7271Prism s g 0 1 1 (b 0) (b 1) false t
  have e : two271 (b 0) (b 1) t = b := by funext j; match j with | 0 | 1 | _+2 => rfl
  rw [selectedV7271Straight s g false false t] at u
  rw [selectedV7271Straight s g (b 0) (b 1) t,e] at v
  have m : reset271 (edge270 (s,g,b)) = edge270 (s,g,two271 false false t) := by
    simp [reset271,edge270,t]
  rw [m,selectedV7271Vertical,selectedV7271Vertical]
  change res271 (edge270 (s,g,b)) - res271 (edge270 (s,g,two271 false false t)) =
    wrap271 s g 0 0 (b 0) false t - wrap271 s g 1 1 (b 1) false t
  apply sub_eq_zero.mp
  calc
    _ = (wrap271 s g 1 1 (b 1) false t - wrap271 s g 0 1 (b 0) false t + res271 (edge270 (s,g,b))) -
        (res271 (edge270 (s,g,two271 false false t)) - wrap271 s g 0 1 (b 0) false t +
          wrap271 s g 0 0 (b 0) false t) := by abel
    _ = 0 := by rw [v,u,sub_self]

theorem selectedV7271Reset {x y w} (a : Walk270 x y w) :
    res271 w - res271 (reset271 w) = vertical271 x - vertical271 y := by
  induction a with
  | nil => simp
  | edge a => exact selectedV7271ResetEdge a
  | @rev x y w _ h =>
    rw [map_neg,map_neg,map_neg]
    calc
      _ = -(res271 w - res271 (reset271 w)) := by abel
      _ = _ := by rw [h,neg_sub]
  | join _ _ h k =>
    rw [map_add,map_add,map_add,add_sub_add_comm,h,k,sub_add_sub_cancel]

theorem selectedV7271Loop {x w} (a : Walk270 x x w) (k : ℤ) :
    k • w ∈ null270 ↔ k • reset271 w ∈ null270 := by
  have t := selectedV7271Reset a
  rw [sub_self] at t
  rw [← selectedV7271Zero,← selectedV7271Zero,map_zsmul,map_zsmul,sub_eq_zero.mp t]
end Reset

#print axioms selectedV7271Flip
#print axioms selectedV7271Zero
#print axioms selectedV7271Match
#print axioms selectedV7271Triangle
#print axioms selectedV7271Double
#print axioms selectedV7271Cell
#print axioms selectedV7271Sub
#print axioms selectedV7271Faces
#print axioms selectedV7271Square
#print axioms selectedV7271Stable
#print axioms selectedV7271Descent
#print axioms selectedV7271Obstruction
#print axioms selectedV7271Id
#print axioms selectedV7271Comp
#print axioms selectedV7271Identity
#print axioms selectedV7271Compose
#print axioms selectedV7271VertexId
#print axioms selectedV7271VertexComp
#print axioms selectedV7271Span
#print axioms selectedV7271Reduce
#print axioms selectedV7271Periods
#print axioms selectedV7271Residual
#print axioms selectedV7271Mismatch
#print axioms selectedV7271Detour
#print axioms selectedV7271Window
#print axioms selectedV7271Onto
#print axioms selectedV7271Reflect
#print axioms selectedV7271Global
#print axioms selectedV7271Serre
#print axioms selectedV7271Cubes
#print axioms selectedV7271Excursion
#print axioms selectedV7271Table
#print axioms selectedV7271Test
#print axioms selectedV7271NonExact
#print axioms selectedV7271NoGo
#print axioms selectedV7271Natural
#print axioms selectedV7271Inverse
#print axioms selectedV7271Prism
#print axioms selectedV7271Vertical
#print axioms selectedV7271Straight
#print axioms selectedV7271ResetEdge
#print axioms selectedV7271Reset
#print axioms selectedV7271Loop
end
end KUOS.Architecture.QiC60KanV7271
