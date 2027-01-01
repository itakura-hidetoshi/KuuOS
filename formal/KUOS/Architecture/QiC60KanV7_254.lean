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
    have aux : ∀ x y : Bool, decide ((!x) ≠ !y) = decide (x ≠ y) := by decide
    exact aux _ _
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
  simp only [path252]
  have aux : ∀ x a b : Bool,
      decide (x ≠ (if b then !(if a then !x else x) else (if a then !x else x))) =
      xor a b := by decide
  exact aux _ _ _

theorem selectedV7254Degenerate (e : Labels252) (s : ℕ → ℕ) (i : ℕ)
    (h : s (i+1) = s i) : pull254 s e i = false := by
  simp [pull254,edge252,h]

theorem selectedV7254Trace (n : ℕ) (x y : Labels252) (h : ∀ i < n, x i = y i) :
    trace249 n x = trace249 n y := by
  induction n generalizing x y with
  | zero => rfl
  | succ n ih =>
    rw [trace249,trace249,h 0 (by omega)]
    exact congrArg (List.cons (y 0)) (ih _ _ (fun i hi => h (i+1) (by omega)))

theorem selectedV7254Finite (m : ℕ) (e f : Labels252) (h : ∀ i < m, e i = f i) :
    chart252 m (path252 e) = chart252 m (path252 f) := by
  have a : trace249 (m+1) (path252 e) = trace249 (m+1) (path252 f) := by
    apply selectedV7254Trace
    intro i hi
    induction i with
    | zero => rfl
    | succ i ih => simp only [path252,h i (by omega),ih (by omega)]
  funext t
  apply Subtype.ext
  change baseMap251 m (path252 e) t = baseMap251 m (path252 f) t
  rw [baseMap251,baseMap251,a]

theorem selectedV7254Outer (e : Labels252) (s : ℕ → ℕ) (i : ℕ)
    (h : s (i+1) = s i + 1) : pull254 s e i = e (s i) := by
  have a := congrFun (selectedV7252Edges e) (s i)
  simpa only [pull254,edge252,Function.comp_apply,h] using a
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
    rw [selectedV7254HomStep,selectedV7254Cone,map_sub d254,map_sub d254,selectedV7254Signed]
    have a : ∀ y : Chain254 V, hom254 b 0 y = 0 := fun _ => rfl
    have c : ∀ y : Chain254 V, sd254 b 0 y = y := fun _ => rfl
    simp only [a,c,sub_self,map_zero,sub_zero]
  | succ n ih =>
    refine selectedV7254Basis (d254.comp (hom254 b (n+2)))
      (AddMonoidHom.id _ - sd254 b (n+2) - (hom254 b (n+1)).comp d254) ?_ x
    intro l
    change d254 (hom254 b (n+2) (gen254 l)) =
      gen254 l - sd254 b (n+2) (gen254 l) - hom254 b (n+1) (d254 (gen254 l))
    rw [selectedV7254HomStep,selectedV7254Cone,map_sub d254,map_sub d254,selectedV7254Signed,
      ih,selectedV7254Cancel,map_zero,sub_zero,sub_self,map_zero,sub_zero]

theorem selectedV7254Relative (n : ℕ) (P : AddSubgroup (Chain254 V)) (x : Chain254 V)
    (hx : d254 x ∈ P) (hp : ∀ y ∈ P, hom254 b n y ∈ P) :
    ∃ w, x - sd254 b (n+1) x - d254 w ∈ P := by
  refine ⟨hom254 b (n+1) x,?_⟩
  rw [selectedV7254Hom,sub_sub_cancel]
  exact hp _ hx

/-- The degree index counts vertices. The empty word has degree zero. -/
def span254 (P : Set V) (n : ℕ) : AddSubgroup (Chain254 V) :=
  AddSubgroup.closure {x | ∃ l : List V, l.length = n ∧ (∀ v ∈ l, v ∈ P) ∧ x = gen254 l}

theorem selectedV7254Extend {P : Set V} {n : ℕ} (A : AddSubgroup (Chain254 V))
    (f : Chain254 V →+ Chain254 V)
    (h : ∀ l : List V, l.length = n → (∀ v ∈ l, v ∈ P) → f (gen254 l) ∈ A)
    {x : Chain254 V} (hx : x ∈ span254 P n) : f x ∈ A := by
  have e : span254 P n ≤ A.comap f := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨l,a,c,rfl⟩
    exact h l a c
  exact e hx

theorem selectedV7254Word {P : Set V} (l : List V) (h : ∀ v ∈ l, v ∈ P) :
    gen254 l ∈ span254 P l.length :=
  AddSubgroup.subset_closure ⟨l,rfl,h,rfl⟩

theorem selectedV7254Prefix {P : Set V} {n : ℕ} {v : V} (hv : v ∈ P)
    {x : Chain254 V} (hx : x ∈ span254 P n) :
    cone254 v x ∈ span254 P (n+1) := by
  refine selectedV7254Extend _ (cone254 v) ?_ hx
  intro l hl h
  have e : cone254 v (gen254 l) = gen254 (v::l) := by simp [cone254,gen254]
  have k : ∀ w ∈ v::l, w ∈ P := by
    intro w hw
    rcases List.mem_cons.mp hw with hw | hw
    · exact hw.symm ▸ hv
    exact h w hw
  exact AddSubgroup.subset_closure ⟨v::l,by rw [List.length_cons,hl],k,e⟩

theorem selectedV7254BoundarySupport {P : Set V} (v : V) (l : List V)
    (h : ∀ w ∈ v::l, w ∈ P) : faces254 (v::l) ∈ span254 P l.length := by
  induction l generalizing v with
  | nil =>
    rw [faces254,faces254,map_zero,sub_zero]
    exact selectedV7254Word [] (by simp)
  | cons w l ih =>
    have k : ∀ z ∈ w::l, z ∈ P := fun z hz => h z (List.mem_cons_of_mem _ hz)
    rw [faces254]
    exact (span254 P (w::l).length).sub_mem (selectedV7254Word _ k)
      (selectedV7254Prefix (h v (by simp)) (ih w k))

theorem selectedV7254Carrier (P : Set V)
    (hb : ∀ v l, (∀ w ∈ v::l, w ∈ P) → b (v::l) ∈ P) (n : ℕ) :
    (∀ x ∈ span254 P n, sd254 b n x ∈ span254 P n) ∧
    (∀ x ∈ span254 P n, hom254 b n x ∈ span254 P (n+1)) := by
  induction n with
  | zero => exact ⟨fun _ hx => hx, fun _ _ => (span254 P 1).zero_mem⟩
  | succ n ih =>
    have s : ∀ x ∈ span254 P (n+1), sd254 b (n+1) x ∈ span254 P (n+1) := by
      intro x hx
      refine selectedV7254Extend _ (sd254 b (n+1)) ?_ hx
      rintro (⟨⟩|⟨v,l⟩) hl h
      · simp at hl
      simp only [List.length_cons,Nat.succ.injEq] at hl
      subst n
      rw [selectedV7254Step,selectedV7254Faces]
      exact selectedV7254Prefix (hb v l h) (ih.1 _ (selectedV7254BoundarySupport v l h))
    refine ⟨s,?_⟩
    intro x hx
    refine selectedV7254Extend _ (hom254 b (n+1)) ?_ hx
    rintro (⟨⟩|⟨v,l⟩) hl h
    · simp at hl
    simp only [List.length_cons,Nat.succ.injEq] at hl
    subst n
    rw [selectedV7254HomStep,selectedV7254Faces]
    have u := selectedV7254Word (v::l) h
    exact selectedV7254Prefix (hb v l h) ((span254 P (l.length+1)).sub_mem
      ((span254 P (l.length+1)).sub_mem u (s _ u))
      (ih.2 _ (selectedV7254BoundarySupport v l h)))

theorem selectedV7254RelativeCycle (P : Set V)
    (hb : ∀ v l, (∀ w ∈ v::l, w ∈ P) → b (v::l) ∈ P) (n : ℕ) (x : Chain254 V)
    (hx : d254 x ∈ span254 P n) :
    x - sd254 b (n+1) x - d254 (hom254 b (n+1) x) ∈ span254 P (n+1) := by
  rw [selectedV7254Hom,sub_sub_cancel]
  exact (selectedV7254Carrier b P hb n).2 _ hx
end Signed

section Simplex
variable {m : ℕ}
abbrev Delta254 (m : ℕ) := _root_.stdSimplex ℝ (Fin (m+1))
def center254 : List (Delta254 m) → Delta254 m
  | [] => vertex253 0
  | [v] => v
  | v::w::l => mix252 ⟨ratio253 l.length,(selectedV7253Ratio l.length).1.le,
      (selectedV7253Ratio l.length).2.le⟩ v (center254 (w::l))

def face254 (J : Set (Fin (m+1))) : Set (Delta254 m) :=
  {x | ∀ i ∈ J, x.val i = 0}

theorem selectedV7254Center (J : Set (Fin (m+1))) (v : Delta254 m) (l : List (Delta254 m))
    (h : ∀ w ∈ v::l, w ∈ face254 J) : center254 (v::l) ∈ face254 J := by
  induction l generalizing v with
  | nil => rw [center254]; exact h v (by simp)
  | cons w l ih =>
    have t := ih w (fun z hz => h z (List.mem_cons_of_mem _ hz))
    intro i hi
    rw [center254]
    simp only [mix252,h v (by simp) i hi,t i hi,mul_zero,add_zero]

theorem selectedV7254Simplex (J : Set (Fin (m+1))) (n : ℕ) (x : Chain254 (Delta254 m))
    (hx : d254 x ∈ span254 (face254 J) n) :
    x - sd254 center254 (n+1) x - d254 (hom254 center254 (n+1) x) ∈
      span254 (face254 J) (n+1) :=
  selectedV7254RelativeCycle center254 _ (selectedV7254Center J) n x hx
end Simplex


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

section Sections
variable (k i : ℤ)

theorem selectedV7254Lift (y : ↥((double250 k).f.range))
    (hy : y ∈ (image250 (double250 k)).level i) :
    ∃ x ∈ (singularTower251 k).level i, (comparison251 k).f x = y := by
  let P := double250 k
  refine ⟨_,(fromCharts251 k).levels _ _ ((include250 P).levels _ _ hy),?_⟩
  change (project250 P).f ((compare251 k).symm (compare251 k ((include250 P).f y))) = y
  rw [AddEquiv.symm_apply_apply]
  obtain ⟨z,h⟩ := y.property
  apply Subtype.ext
  change P.f y.val = y.val
  rw [← h]
  exact selectedV7250DoubleIdem _ _

theorem selectedV7254SectionFill : fill253 (comparison251 k) i := by
  let P := double250 k
  let A := toCharts251 k
  let B := fromCharts251 k
  have r (x) : (project250 P).f ((include250 P).f x) = x := by
    obtain ⟨y,h⟩ := x.property
    apply Subtype.ext
    change P.f x.val = x.val
    rw [← h]
    exact selectedV7250DoubleIdem _ _
  have fill := selectedV7253Kernel (project250 P) (include250 P) i r
    (selectedV7250DoubleLayer k i)
  intro z u v t
  have a := A.levels _ _ v
  rw [A.chain] at a
  obtain ⟨w,b,c,d⟩ := fill (A.f z) (A.levels _ _ u) a t
  refine ⟨B.f w,B.levels _ _ b,?_,?_⟩
  · have e := B.levels _ _ c
    have g : B.f (A.f z) = z := (compare251 k).apply_symm_apply _
    rw [map_sub,g,B.chain] at e
    exact e
  change (project250 P).f (A.f (B.f w)) ∈ _
  have g : A.f (B.f w) = w := (compare251 k).symm_apply_apply _
  rw [g]
  exact d

theorem selectedV7254SectionCone : coneExact253 (comparison251 k) i := by
  apply selectedV7253Local
  · intro y hy
    obtain ⟨x,hx,e⟩ := selectedV7254Lift k i y hy
    exact ⟨x,hx,by rw [e,sub_self]; exact AddSubgroup.zero_mem _⟩
  exact selectedV7254SectionFill k i
end Sections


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

def free254 (x : Mixed251) : P248 × P248 := ((ring251 x).scalar,(ring251 x).even)
def tors254 (x : Mixed251) : Q248 × Q248 := ((ring251 x).odd,(ring251 x).square)

theorem selectedV7254Torsion (x : Mixed251) : x+x = 0 ↔ free254 x = 0 := by
  have d (p : P248) (e : p+p = 0) : p = 0 :=
    (mul_eq_zero.mp ((two_mul p).trans e)).resolve_left (by norm_num)
  have t (p : Q248) : p+p = 0 := by
    have u : (1:ZMod 2)+1 = 0 := by decide
    have k : (1:Q248)+1 = 0 := by simpa using congrArg (Polynomial.C : ZMod 2 →+* Q248) u
    simpa only [add_mul,one_mul,zero_mul] using congrArg (fun z => z*p) k
  constructor
  · intro h
    have e := congrArg ring251 h
    rw [map_add,map_zero] at e
    exact Prod.ext (d _ (congrArg Form248.scalar e)) (d _ (congrArg Form248.even e))
  intro h
  have a : (ring251 x).scalar = 0 := congrArg Prod.fst h
  have b : (ring251 x).even = 0 := congrArg Prod.snd h
  apply ring251.injective
  rw [map_add,map_zero]
  have c : (ring251 x).scalar + (ring251 x).scalar = 0 := by rw [a,add_zero]
  have e : (ring251 x).even + (ring251 x).even = 0 := by rw [b,add_zero]
  exact vec248.injective (Prod.ext c (Prod.ext (t _) (Prod.ext (t _) e)))

theorem selectedV7254Free (x y : Mixed251) : x+x = y+y ↔ free254 x = free254 y := by
  have e : free254 (x-y) = free254 x - free254 y := by
    unfold free254
    rw [map_sub]
    rfl
  rw [← sub_eq_zero,← sub_add_sub_comm,selectedV7254Torsion,e,sub_eq_zero]

theorem selectedV7254Coordinates (x y : Mixed251) (a : free254 x = free254 y)
    (b : tors254 x = tors254 y) : x = y :=
  by
    have u := congrArg Prod.fst a
    have v := congrArg Prod.snd a
    have w := congrArg Prod.fst b
    have z := congrArg Prod.snd b
    exact ring251.injective (vec248.injective (Prod.ext u (Prod.ext w (Prod.ext z v))))

theorem selectedV7254TorsionBasis (u : Q248 × Q248) :
    ∃ x : Mixed251, x+x = 0 ∧ tors254 x = u := by
  refine ⟨ring251.symm ⟨0,u.1,u.2,0⟩,?_⟩
  rw [selectedV7254Torsion,free254,tors254,RingEquiv.apply_symm_apply]
  exact ⟨rfl,rfl⟩

/-- Test products and images on coordinates without assuming an integral ring map. -/
theorem selectedV7254Compare (g : R →+ Mixed251)
    (fa : ∀ x, free254 (g x) = 0 → x+x = 0)
    (ta : ∀ x, x+x = 0 → tors254 (g x) = 0 → x = 0)
    (fo : ∀ p, ∃ x, free254 (g x) = p)
    (toT : ∀ q, ∃ x, x+x = 0 ∧ tors254 (g x) = q)
    (fm : ∀ x y, free254 (g (x*y)) = free254 (g x * g y))
    (tm : ∀ x y, tors254 (g (x*y)) = tors254 (g x * g y)) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ x = mixed252 (g x) := by
  have mono : Function.Injective g := by
    intro x y h
    have e : g (x-y) = 0 := by rw [map_sub,h,sub_self]
    apply sub_eq_zero.mp
    apply ta
    · apply fa
      rw [e,free254,map_zero]
      rfl
    rw [e,tors254,map_zero]
    rfl
  have onto : Function.Surjective g := by
    intro y
    obtain ⟨x,h⟩ := fo (free254 y)
    obtain ⟨z,k,r⟩ := toT (tors254 (y-g x))
    have a := (selectedV7254Torsion (g z)).mp (by rw [← map_add,k,map_zero])
    have u : y-g x + (y-g x) = 0 := by
      rw [sub_add_sub_comm,(selectedV7254Free _ _).mpr h,sub_self]
    have j := selectedV7254Coordinates _ _ (a.trans ((selectedV7254Torsion _).mp u).symm) r
    exact ⟨z+x,by rw [map_add,j,sub_add_cancel]⟩
  let e := AddEquiv.ofBijective g ⟨mono,onto⟩
  let w : R ≃+* Mixed251 :=
    { e with map_mul' := fun x y => selectedV7254Coordinates _ _ (fm x y) (tm x y) }
  exact ⟨w.trans mixed252,fun _ => rfl⟩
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
  | @insertAt i j a x y hx hy =>
    change Continuous (fun w => graft253 a (eval254 x w) (eval254 y w))
    exact (selectedV7253GraftContinuous (p := i) (q := j) a).comp
      (f := fun w : Z => (eval254 x w,eval254 y w)) (hx.prodMk hy)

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

/-- A path keeps each intermediate tree and its own arity. -/
inductive Moves254 {Z : Type} [TopologicalSpace Z] : {i j : ℕ} → Tree254 Z i → Tree254 Z j → Prop where
  | refl {i : ℕ} (x : Tree254 Z i) : Moves254 x x
  | nested {p q n : ℕ} (a : Fin (q+1)) (b : Fin (p+1))
      (x : Tree254 Z p) (y : Tree254 Z q) (z : Tree254 Z n) :
      Moves254 (.insertAt (j := p+q) ⟨a.val+b.val,by omega⟩ z (.insertAt a x y))
        (.insertAt a (.insertAt b z x) y)
  | separate {p q n : ℕ} (a b : Fin (q+1)) (h : a < b)
      (x : Tree254 Z p) (y : Tree254 Z q) (z : Tree254 Z n) :
      Moves254 (.insertAt (j := p+q) ⟨p+b.val,by omega⟩ z (.insertAt a x y))
        (.insertAt (j := n+q) ⟨a.val,by omega⟩ x (.insertAt b z y))
  | inside {p q i j : ℕ} {x : Tree254 Z p} {u : Tree254 Z i}
      {y : Tree254 Z q} {v : Tree254 Z j} (a : Fin (q+1)) (b : Fin (j+1))
      (e : a.val = b.val) (h : Moves254 x u) (k : Moves254 y v) :
      Moves254 (.insertAt a x y) (.insertAt b u v)
  | back {i j : ℕ} {x : Tree254 Z i} {y : Tree254 Z j} (h : Moves254 x y) : Moves254 y x
  | next {i j k : ℕ} {x : Tree254 Z i} {y : Tree254 Z j} {z : Tree254 Z k}
      (h : Moves254 x y) (g : Moves254 y z) : Moves254 x z

theorem selectedV7254Moves {x : Tree254 Z p} {y : Tree254 Z q} (h : Moves254 x y) :
    same254 x y := by
  induction h with
  | refl _ => exact ⟨rfl,fun _ => rfl⟩
  | nested a b u v w => exact selectedV7254Nested a b u v w
  | separate a b e u v w => exact selectedV7254Separate a b e u v w
  | inside a b e _ _ ih jh => exact selectedV7254Context a b e ih jh
  | back _ ih => exact ⟨ih.1.symm,fun w => (ih.2 w).symm⟩
  | next _ _ ih jh => exact selectedV7254Trans ih jh

theorem selectedV7254Coherence {x : Tree254 Z p} {y : Tree254 Z q} (h : Moves254 x y)
    (e : p = q) : (fun w => cast (congrArg Metric248 e) (eval254 x w)) = eval254 y := by
  subst q
  exact selectedV7254Equal (selectedV7254Moves h)
end Trees

#print axioms selectedV7254Pull
#print axioms selectedV7254Compose
#print axioms selectedV7254Chart
#print axioms selectedV7254Inner
#print axioms selectedV7254Degenerate
#print axioms selectedV7254Trace
#print axioms selectedV7254Finite
#print axioms selectedV7254Outer
#print axioms selectedV7254Basis
#print axioms selectedV7254Faces
#print axioms selectedV7254Cone
#print axioms selectedV7254Cancel
#print axioms selectedV7254Step
#print axioms selectedV7254Signed
#print axioms selectedV7254HomStep
#print axioms selectedV7254Hom
#print axioms selectedV7254Relative
#print axioms selectedV7254Extend
#print axioms selectedV7254Word
#print axioms selectedV7254Prefix
#print axioms selectedV7254BoundarySupport
#print axioms selectedV7254Carrier
#print axioms selectedV7254RelativeCycle
#print axioms selectedV7254Center
#print axioms selectedV7254Simplex
#print axioms selectedV7254Fill
#print axioms selectedV7254ConeExact
#print axioms selectedV7254Pages
#print axioms selectedV7254Lift
#print axioms selectedV7254SectionFill
#print axioms selectedV7254SectionCone
#print axioms selectedV7254Mono
#print axioms selectedV7254Onto
#print axioms selectedV7254Integral
#print axioms selectedV7254Torsion
#print axioms selectedV7254Free
#print axioms selectedV7254Coordinates
#print axioms selectedV7254TorsionBasis
#print axioms selectedV7254Compare
#print axioms selectedV7254Continuous
#print axioms selectedV7254Equal
#print axioms selectedV7254Nested
#print axioms selectedV7254Separate
#print axioms selectedV7254Context
#print axioms selectedV7254Trans
#print axioms selectedV7254Moves
#print axioms selectedV7254Coherence
end
end KUOS.Architecture.QiC60KanV7254
