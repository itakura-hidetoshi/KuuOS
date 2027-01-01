import KUOS.Architecture.QiC60KanV7_253

/-! Signed augmented word chains, layer retractions and integral comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7245
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

section Bar
def pull254 (s : ℕ → ℕ) (e : Labels252) := edge252 (path252 e ∘ s)

theorem selectedV7254Pull (s : ℕ → ℕ) (b : Labels252) :
    pull254 s (edge252 b) = edge252 (b ∘ s) := by
  unfold pull254
  rw [selectedV7252Path]
  split
  · funext i
    simp only [edge252,Function.comp_apply]
    cases b (s i) <;> cases b (s (i+1)) <;> rfl
  rfl

theorem selectedV7254Compose (s t : ℕ → ℕ) (e : Labels252) :
    pull254 t (pull254 s e) = pull254 (s ∘ t) e :=
  selectedV7254Pull t (path252 e ∘ s)

theorem selectedV7254Chart (s : ℕ → ℕ) (e : Labels252) (m : ℕ) :
    chart252 m (path252 (pull254 s e)) = chart252 m (path252 e ∘ s) :=
  selectedV7252Normalize _ _

theorem selectedV7254Inner (e : Labels252) (s : ℕ → ℕ) (i j : ℕ)
    (h : s i = j) (k : s (i+1) = j+2) :
    pull254 s e i = xor (e j) (e (j+1)) := by
  simp only [pull254,edge252,Function.comp_apply,h,k]
  rw [path252, path252 e (j+1)]
  cases e j <;> cases e (j+1) <;> cases path252 e j <;> rfl

theorem selectedV7254Degenerate (e : Labels252) (s : ℕ → ℕ) (i : ℕ)
    (h : s (i+1) = s i) : pull254 s e i = false := by
  simp [pull254,edge252,h]
end Bar

section Signed
variable {V : Type}
abbrev Chain254 (V : Type) := FreeAbelianGroup (List V)
def gen254 (l : List V) : Chain254 V := FreeAbelianGroup.of l
def cone254 (v : V) : Chain254 V →+ Chain254 V :=
  FreeAbelianGroup.lift fun l => gen254 (v::l)
def faces254 : List V → Chain254 V
  | [] => 0
  | v::l => gen254 l - cone254 v (faces254 l)
def d254 : Chain254 V →+ Chain254 V := FreeAbelianGroup.lift faces254

theorem selectedV7254Basis {A : Type} [AddCommGroup A] (f g : Chain254 V →+ A)
    (h : ∀ l, f (gen254 l) = g (gen254 l)) (x : Chain254 V) : f x = g x := by
  have e : f = g := by
    ext l
    exact h l
  rw [e]

theorem selectedV7254Faces (l : List V) : d254 (gen254 l) = faces254 l := by
  simp [d254,gen254]

theorem selectedV7254Cone (v : V) (x : Chain254 V) :
    d254 (cone254 v x) = x - cone254 v (d254 x) := by
  refine selectedV7254Basis (d254.comp (cone254 v))
    (AddMonoidHom.id _ - (cone254 v).comp d254) ?_ x
  intro l
  have e : cone254 v (gen254 l) = gen254 (v::l) := by simp [cone254,gen254]
  change d254 (cone254 v (gen254 l)) = gen254 l - cone254 v (d254 (gen254 l))
  rw [e,selectedV7254Faces,selectedV7254Faces,faces254]

theorem selectedV7254Cancel (x : Chain254 V) : d254 (d254 x) = 0 := by
  refine selectedV7254Basis (d254.comp d254) 0 ?_ x
  intro l
  change d254 (d254 (gen254 l)) = 0
  rw [selectedV7254Faces]
  induction l with
  | nil => rw [faces254,map_zero]
  | cons v l ih =>
    rw [faces254,map_sub,selectedV7254Faces,selectedV7254Cone,ih,map_zero,sub_zero,sub_self]

variable (b : List V → V)
def sd254 : ℕ → (Chain254 V →+ Chain254 V)
  | 0 => AddMonoidHom.id _
  | n+1 => FreeAbelianGroup.lift fun l => cone254 (b l) (sd254 n (faces254 l))

theorem selectedV7254Step (n : ℕ) (l : List V) :
    sd254 b (n+1) (gen254 l) = cone254 (b l) (sd254 b n (d254 (gen254 l))) := by
  rw [selectedV7254Faces,sd254]
  simp [gen254]

theorem selectedV7254Signed (n : ℕ) (x : Chain254 V) :
    d254 (sd254 b (n+1) x) = sd254 b n (d254 x) := by
  induction n generalizing x with
  | zero =>
    refine selectedV7254Basis (d254.comp (sd254 b 1)) ((sd254 b 0).comp d254) ?_ x
    intro l
    change d254 (sd254 b (0+1) (gen254 l)) = sd254 b 0 (d254 (gen254 l))
    rw [selectedV7254Step,selectedV7254Cone]
    change d254 (gen254 l) - cone254 (b l) (d254 (d254 (gen254 l))) = d254 (gen254 l)
    rw [selectedV7254Cancel,map_zero,sub_zero]
  | succ n ih =>
    refine selectedV7254Basis (d254.comp (sd254 b (n+2))) ((sd254 b (n+1)).comp d254) ?_ x
    intro l
    change d254 (sd254 b (n+2) (gen254 l)) = sd254 b (n+1) (d254 (gen254 l))
    rw [selectedV7254Step,selectedV7254Cone,ih,selectedV7254Cancel,map_zero,map_zero,sub_zero]

def hom254 : ℕ → (Chain254 V →+ Chain254 V)
  | 0 => 0
  | n+1 => FreeAbelianGroup.lift fun l =>
    cone254 (b l) (gen254 l - sd254 b (n+1) (gen254 l) - hom254 n (faces254 l))

theorem selectedV7254HomStep (n : ℕ) (l : List V) :
    hom254 b (n+1) (gen254 l) = cone254 (b l)
      (gen254 l - sd254 b (n+1) (gen254 l) - hom254 b n (d254 (gen254 l))) := by
  rw [selectedV7254Faces,hom254]
  simp [gen254]

theorem selectedV7254Hom (n : ℕ) (x : Chain254 V) :
    d254 (hom254 b (n+1) x) = x - sd254 b (n+1) x - hom254 b n (d254 x) := by
  induction n generalizing x with
  | zero =>
    refine selectedV7254Basis (d254.comp (hom254 b 1))
      (AddMonoidHom.id _ - sd254 b 1 - (hom254 b 0).comp d254) ?_ x
    intro l
    change d254 (hom254 b (0+1) (gen254 l)) =
      gen254 l - sd254 b 1 (gen254 l) - hom254 b 0 (d254 (gen254 l))
    rw [selectedV7254HomStep,selectedV7254Cone,map_sub,map_sub,selectedV7254Signed]
    simp [hom254,sd254]
  | succ n ih =>
    refine selectedV7254Basis (d254.comp (hom254 b (n+2)))
      (AddMonoidHom.id _ - sd254 b (n+2) - (hom254 b (n+1)).comp d254) ?_ x
    intro l
    change d254 (hom254 b (n+2) (gen254 l)) =
      gen254 l - sd254 b (n+2) (gen254 l) - hom254 b (n+1) (d254 (gen254 l))
    rw [selectedV7254HomStep,selectedV7254Cone,map_sub,map_sub,selectedV7254Signed,
      ih,selectedV7254Cancel,map_zero,sub_zero,sub_self,map_zero,sub_zero]

theorem selectedV7254Relative (n : ℕ) (P : AddSubgroup (Chain254 V)) (x : Chain254 V)
    (hx : d254 x ∈ P) (hp : ∀ y ∈ P, hom254 b n y ∈ P) :
    ∃ w, x - sd254 b (n+1) x - d254 w ∈ P := by
  refine ⟨hom254 b (n+1) x,?_⟩
  rw [selectedV7254Hom,sub_sub_cancel]
  exact hp _ hx
end Signed

section Layers
variable {M N : Type} [AddCommGroup M] [AddCommGroup N]
variable {S : Tower245 M} {T : Tower245 N} (F : FilterMap245 S T) (G : FilterMap245 T S)
def retract254 (i : ℤ) := ∀ y ∈ T.level i, y - F.f (G.f y) ∈ T.level (i+1)

theorem selectedV7254Fill (i : ℤ) (r : retract254 F G i) (h : layer249 F G i) :
    fill253 F i := by
  obtain ⟨H,a,b,c⟩ := h
  intro z u v t
  have d := (S.level _).add_mem (c z u) (b _ v)
  rw [sub_add_cancel] at d
  have e := (S.level _).sub_mem (G.levels _ _ t) d
  have j : z + S.delta (H z) ∈ S.level (i+1) := by
    convert e using 1
    abel
  have k := (S.level _).sub_mem (G.levels _ _ (F.levels _ _ j)) (G.levels _ _ t)
  rw [map_add,map_add,add_sub_cancel_left,F.chain,G.chain] at k
  refine ⟨G.f (F.f (H z)) - H z,
    (S.level _).sub_mem (G.levels _ _ (F.levels _ _ (a _ u))) (a _ u),?_,?_⟩
  · rw [map_sub]
    convert (S.level _).sub_mem j k using 1
    abel
  rw [map_sub,← neg_sub]
  exact (T.level _).neg_mem (r _ (F.levels _ _ (a _ u)))

theorem selectedV7254ConeExact (i : ℤ) (r : retract254 F G i) (h : layer249 F G i) :
    coneExact253 F i :=
  selectedV7253Local F i (fun y hy => ⟨G.f y,G.levels _ _ hy,r y hy⟩)
    (selectedV7254Fill F G i r h)

theorem selectedV7254Pages (r : ∀ i, retract254 F G i) (h : ∀ i, layer249 F G i) (n : ℕ) :
    ∃ e : ∀ i, Page245 S n i ≃+ Page245 T n i,
      (∀ i x, e i x = pageMap245 F n i x) ∧
      ∀ i x, pageD245 T n i (e i x) = e (i+n+1) (pageD245 S n i x) :=
  selectedV7253Pages F (fun i => selectedV7254ConeExact F G i (r i) (h i)) n
end Layers

section Mixed
variable {R : Type} [Ring R] (f : R →+* Mixed251)

theorem selectedV7254Mono
    (free : ∀ x, f (x+x) = 0 → x+x = 0)
    (tors : ∀ x, x+x = 0 → f x = 0 → x = 0) : Function.Injective f := by
  intro x y e
  have a : f (x-y) = 0 := by rw [map_sub,e,sub_self]
  exact sub_eq_zero.mp (tors _ (free _ (by rw [map_add,a,add_zero])) a)

theorem selectedV7254Onto
    (free : ∀ y : Mixed251, ∃ x, f (x+x) = y+y)
    (tors : ∀ y : Mixed251, y+y = 0 → ∃ x, x+x = 0 ∧ f x = y) :
    Function.Surjective f := by
  intro y
  obtain ⟨x,h⟩ := free y
  rw [map_add] at h
  obtain ⟨z,_,k⟩ := tors (y-f x) (by rw [sub_add_sub_comm,h,sub_self])
  exact ⟨z+x,by rw [map_add,k,sub_add_cancel]⟩

theorem selectedV7254Integral
    (a : ∀ x, f (x+x) = 0 → x+x = 0)
    (b : ∀ x, x+x = 0 → f x = 0 → x = 0)
    (c : ∀ y : Mixed251, ∃ x, f (x+x) = y+y)
    (d : ∀ y : Mixed251, y+y = 0 → ∃ x, x+x = 0 ∧ f x = y) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ x = mixed252 (f x) :=
  ⟨(RingEquiv.ofBijective f ⟨selectedV7254Mono f a b,selectedV7254Onto f c d⟩).trans
    mixed252,fun _ => rfl⟩
end Mixed

section Trees
variable {Z : Type} [TopologicalSpace Z] {p q n : ℕ}
inductive Tree254 (Z : Type) [TopologicalSpace Z] : ℕ → Type where
  | node {k : ℕ} (label : C(Z, Metric248 k)) : Tree254 Z k
  | insertAt {i j : ℕ} (a : Fin (j+1)) (x : Tree254 Z i) (y : Tree254 Z j) :
      Tree254 Z (i+j)

def eval254 : {k : ℕ} → Tree254 Z k → Z → Metric248 k
  | _, .node f => f
  | _, .insertAt a x y => fun z => graft253 a (eval254 x z) (eval254 y z)

theorem selectedV7254Continuous (t : Tree254 Z n) : Continuous (eval254 t) := by
  induction t with
  | node f => exact f.continuous
  | insertAt a x y hx hy => exact (selectedV7253GraftContinuous a).comp (hx.prodMk hy)

def same254 (x : Tree254 Z p) (y : Tree254 Z q) :=
  p = q ∧ ∀ z, graph253 (eval254 x z) = graph253 (eval254 y z)

theorem selectedV7254Equal {x y : Tree254 Z n} (h : same254 x y) :
    eval254 x = eval254 y :=
  funext fun z => selectedV7253Faithful (h.2 z)

theorem selectedV7254Nested (a : Fin (q+1)) (b : Fin (p+1))
    (x : Tree254 Z p) (y : Tree254 Z q) (z : Tree254 Z n) :
    same254 (.insertAt (j := p+q) ⟨a.val+b.val,by omega⟩ z (.insertAt a x y))
      (.insertAt a (.insertAt b z x) y) :=
  ⟨by omega,fun w => selectedV7253NestedMetric a b (eval254 x w) (eval254 y w) (eval254 z w)⟩

theorem selectedV7254Separate (a b : Fin (q+1)) (h : a < b)
    (x : Tree254 Z p) (y : Tree254 Z q) (z : Tree254 Z n) :
    same254 (.insertAt (j := p+q) ⟨p+b.val,by omega⟩ z (.insertAt a x y))
      (.insertAt (j := n+q) ⟨a.val,by omega⟩ x (.insertAt b z y)) :=
  ⟨by omega,fun w => selectedV7253SeparateMetric a b h (eval254 x w) (eval254 y w) (eval254 z w)⟩

theorem selectedV7254Context {i j : ℕ} {x : Tree254 Z p} {u : Tree254 Z i}
    {y : Tree254 Z q} {v : Tree254 Z j} (a : Fin (q+1)) (b : Fin (j+1))
    (e : a.val = b.val) (h : same254 x u) (k : same254 y v) :
    same254 (.insertAt a x y) (.insertAt b u v) := by
  obtain ⟨rfl,hx⟩ := h
  obtain ⟨rfl,hy⟩ := k
  obtain rfl := Fin.ext e
  refine ⟨rfl,fun w => ?_⟩
  simp only [eval254,selectedV7253Graft,hx w,hy w]

theorem selectedV7254Trans {x : Tree254 Z p} {y : Tree254 Z q} {z : Tree254 Z n}
    (h : same254 x y) (k : same254 y z) : same254 x z :=
  ⟨h.1.trans k.1,fun w => (h.2 w).trans (k.2 w)⟩
end Trees

#print axioms selectedV7254Pull
#print axioms selectedV7254Compose
#print axioms selectedV7254Chart
#print axioms selectedV7254Inner
#print axioms selectedV7254Degenerate
#print axioms selectedV7254Basis
#print axioms selectedV7254Faces
#print axioms selectedV7254Cone
#print axioms selectedV7254Cancel
#print axioms selectedV7254Step
#print axioms selectedV7254Signed
#print axioms selectedV7254HomStep
#print axioms selectedV7254Hom
#print axioms selectedV7254Relative
#print axioms selectedV7254Fill
#print axioms selectedV7254ConeExact
#print axioms selectedV7254Pages
#print axioms selectedV7254Mono
#print axioms selectedV7254Onto
#print axioms selectedV7254Integral
#print axioms selectedV7254Continuous
#print axioms selectedV7254Equal
#print axioms selectedV7254Nested
#print axioms selectedV7254Separate
#print axioms selectedV7254Context
#print axioms selectedV7254Trans
end
end KUOS.Architecture.QiC60KanV7254
