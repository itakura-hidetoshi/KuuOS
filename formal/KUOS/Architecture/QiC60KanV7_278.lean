import KUOS.Architecture.QiC60KanV7_277

/-! Separating pure and mixed coordinates from the undetected complex.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7278
open KUOS.Architecture.QiC60KanV7277
open KUOS.Architecture.QiC60KanV7276
open KUOS.Architecture.QiC60KanV7275
open KUOS.Architecture.QiC60KanV7274
open KUOS.Architecture.QiC60KanV7273
open KUOS.Architecture.QiC60KanV7272
open KUOS.Architecture.QiC60KanV7271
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


open unitInterval
open KUOS.Architecture.QiC60KanV7240

theorem selectedV7278Shuffle (p q : ℕ) (f g : List Bool → ℤ) :
    shuffle247 p q (fun l => f l - g l) = shuffle247 p q f - shuffle247 p q g := by
  induction p generalizing q f g with
  | zero => simp only [shuffle247]
  | succ p hp =>
    induction q generalizing f g with
    | zero => simp only [shuffle247]
    | succ q hq =>
      rw [shuffle247,shuffle247,shuffle247,
        hp _ (fun l => f (true::l)) (fun l => g (true::l)),
        hq (fun l => f (false::l)) (fun l => g (false::l))]
      ring

theorem selectedV7278Pair (A B : Mark262) (x : List Bool) (q : ℕ) :
    pair276 (A-B) x q = pair276 A x q - pair276 B x q := by
  apply selectedV7231Ext
  intro s
  rw [AddMonoidHom.sub_apply,pair276,pair276,pair276,selectedV7231Basis,
    selectedV7231Basis,selectedV7231Basis]
  have e : probe276 (A-B) s = probe276 A s - probe276 B s := by
    funext l
    cases l with
    | nil => exact (sub_self (0 : ℤ)).symm
    | cons => rfl
  rw [e]
  generalize trace249 (q+1) (ix242 q) = y
  cases x with
  | nil => exact (sub_self (0 : ℤ)).symm
  | cons a x =>
    cases y with
    | nil => exact (sub_self (0 : ℤ)).symm
    | cons b y =>
      exact selectedV7278Shuffle x.length y.length
        (fun l => probe276 A s (route248 a x b y l))
        (fun l => probe276 B s (route248 a x b y l))

def read278 (A : Finite275) := coord277 (diag275 A)
def pure278 (A : Finite275) := extract273 (diag275 A)
def flat278 (c : ℕ → ℤ) := slice275 (defect273 c) empty274
def trim278 (A : Finite275) := A - section277 (read278 A)
def blind278 (A : Finite275) := residual275 A ∧ read278 A = 0

theorem selectedV7278Sub (A B : Finite275) :
    read278 (A-B) = read278 A - read278 B := by
  have e (j : ℕ) : test277 (diag275 (A-B)) j =
      test277 (diag275 A) j - test277 (diag275 B) j := by
    funext x
    change pair276 (diag275 A - diag275 B) x (2*j+2) (period277 j) = _
    rw [selectedV7278Pair,AddMonoidHom.sub_apply]
    rfl
  funext j p
  cases p with
  | zero => exact (sub_self (0 : ℤ)).symm
  | succ p =>
    simp only [read278,coord277,e,selectedV7248NormSub,Pi.sub_apply]

theorem selectedV7278Zero : read278 0 = 0 ∧ section277 0 = 0 ∧ d275 0 = 0 := by
  refine ⟨?_,?_,?_⟩
  · have h := selectedV7278Sub 0 0
    rwa [sub_self,sub_self] at h
  · have e : embed277 0 = 0 := by funext q p; simp [embed277,row277]
    have h := selectedV7277Sub 0 0
    rw [sub_self,sub_self] at h
    rw [section277,e,h]
    rfl
  have h := selectedV7271Sub 0 0
  rw [sub_self,sub_self] at h
  change slice275 (delta271 0) empty274 = _
  rw [h]
  rfl

theorem selectedV7278D (A B : Finite275) : d275 (A-B) = d275 A - d275 B := by
  change slice275 (delta271 (diag275 A - diag275 B)) empty274 = _
  rw [selectedV7271Sub]
  rfl

theorem selectedV7278Read (A : Finite275) :
    read278 (d275 A) = fun j => next273 (read278 A j) := by
  unfold read278
  rw [← selectedV7277DiagonalChain]
  exact funext (selectedV7277Coord _)

theorem selectedV7278Section (r : Table277) (h : ∀ j, r j 0 = 0) :
    residual275 (section277 r) ∧ read278 (section277 r) = r :=
  ⟨(selectedV7275Kernel _).mp (selectedV7277Residual _ (selectedV7277Embed r h)) _,
    congrArg Prod.snd (selectedV7277Split r h)⟩

theorem selectedV7278Residual (A B : Finite275) (a : residual275 A) (b : residual275 B) :
    residual275 (A-B) := by
  refine ⟨?_,(selectedV7273Subtract (diag275 A) (diag275 B)).trans ?_⟩
  · intro j s g l e
    exact (congrArg₂ (· - ·) (a.1 j s g l e) (b.1 j s g l e)).trans (sub_self _)
  rw [a.2,b.2,sub_self]

theorem selectedV7278Trim (A : Finite275) :
    read278 (trim278 A) = 0 ∧ trim278 (d275 A) = d275 (trim278 A) ∧
    (residual275 A → blind278 (trim278 A)) := by
  have k := selectedV7278Section (read278 A) (fun _ => rfl)
  have z : read278 (trim278 A) = 0 := by rw [trim278,selectedV7278Sub,k.2,sub_self]
  refine ⟨z,?_,fun h => ⟨selectedV7278Residual _ _ h k.1,z⟩⟩
  unfold trim278
  rw [selectedV7278D,selectedV7277Section (read278 A) (fun _ => rfl),selectedV7278Read]

theorem selectedV7278Fix (A : Finite275) (h : read278 A = 0) : trim278 A = A := by
  rw [trim278,h,selectedV7278Zero.2.1,sub_zero]

theorem selectedV7278Pure (c : ℕ → ℤ) (h : c 0 = 0) :
    geom275 (flat278 c) = 0 ∧ pure278 (flat278 c) = c ∧ d275 (flat278 c) = flat278 (next273 c) := by
  unfold flat278 pure278
  rw [selectedV7275Reset,selectedV7274Defect,← selectedV7275Chain,selectedV7273Chain,
    selectedV7275Geometry]
  exact ⟨(selectedV7272Kernel _).mp (selectedV7273Hidden _ h) _,selectedV7273Left c h,rfl⟩

def strip278 (A : Finite275) := A - flat278 (pure278 A)
def rest278 (A : Finite275) := trim278 (strip278 A)

theorem selectedV7278Strip (A : Finite275) :
    (residual275 (strip278 A) ↔ geom275 A = 0) ∧
    strip278 (d275 A) = d275 (strip278 A) := by
  have e : diag275 (strip278 A) = diag275 A - project273 (diag275 A) := by
    change diag275 A - diag275 (slice275 (defect273 (pure278 A)) empty274) = _
    rw [selectedV7275Reset,selectedV7274Defect]
    rfl
  obtain ⟨u,_,v⟩ := selectedV7273Residual (diag275 A)
  constructor
  · rw [residual275,e,v,selectedV7275Invisible,and_iff_left u]
  unfold strip278
  rw [selectedV7278D,(selectedV7278Pure (pure278 A) rfl).2.2]
  unfold pure278
  rw [← selectedV7277DiagonalChain,selectedV7273Extract]


def table278 (A : Finite275) : Table277 := fun i j => read278 A j (2*i+2)

theorem selectedV7278Odd (A : Finite275) (h : d275 A = 0) (j i : ℕ) :
    read278 A j (2*i+1) = 0 := by
  have e := congrFun (congrFun (selectedV7278Read A) j) (2*i+1+1)
  rw [h,selectedV7278Zero.1] at e
  change (0 : ℤ) = next273 (read278 A j) (2*i+1+1) at e
  rw [next273,show (-1 : ℤ)^(2*i+1+1) = 1 by
    rw [show 2*i+1+1 = 2*(i+1) by omega,pow_mul]; norm_num,one_mul] at e
  omega

theorem selectedV7278Recover (A : Finite275) (h : d275 A = 0) :
    section277 (read278 A) = finite277 (table278 A) := by
  have e : embed277 (read278 A) = rows277 (table278 A) := by
    funext q p
    unfold embed277 rows277
    simp only [row277]
    split
    · split
      · unfold table278
        rw [show 2*(p/2-1)+2 = p by omega]
      by_cases u : p = 0
      · subst p
        rfl
      exact (congrArg (read278 A (q/2-1)) (show p = 2*(p/2)+1 by omega)).trans
        (selectedV7278Odd A h _ _)
    rfl
  rw [section277,e]
  rfl

theorem selectedV7278Decompose (A : Finite275) (k : residual275 A) (h : d275 A = 0) :
    blind278 (trim278 A) ∧ d275 (trim278 A) = 0 ∧
    A = trim278 A + finite277 (table278 A) := by
  refine ⟨(selectedV7278Trim A).2.2 k,?_,?_⟩
  · rw [← (selectedV7278Trim A).2.1,h,selectedV7278Fix _ selectedV7278Zero.1]
  rw [trim278,selectedV7278Recover A h,sub_add_cancel]

theorem selectedV7278TrimFinite (a : Table277) : trim278 (finite277 a) = 0 := by
  have e : table278 (finite277 a) = a := funext fun i => funext fun j =>
    selectedV7277Recover a i j
  rw [trim278,selectedV7278Recover _ (selectedV7277Finite a).2.2,e,sub_self]

theorem selectedV7278TrimSub (A B : Finite275) :
    trim278 (A-B) = trim278 A - trim278 B := by
  have e (r s : Table277) : embed277 (r-s) = embed277 r - embed277 s := by
    funext q p
    simp only [embed277,row277,Pi.sub_apply]
    split <;> simp
  have u (r s : Table277) : section277 (r-s) = section277 r - section277 s := by
    unfold section277
    rw [e,selectedV7277Sub]
    rfl
  unfold trim278
  rw [selectedV7278Sub,u]
  abel

theorem selectedV7278Generation :
    (∀ A, residual275 A → d275 A = 0 →
      ∃ a P, residual275 P ∧ d275 P = A - finite277 a) ↔
    (∀ B, blind278 B → d275 B = 0 → ∃ Q, blind278 Q ∧ d275 Q = B) := by
  constructor
  · intro h B k d
    obtain ⟨a,P,u,v⟩ := h B k.1 d
    refine ⟨trim278 P,(selectedV7278Trim P).2.2 u,?_⟩
    rw [← (selectedV7278Trim P).2.1,v,selectedV7278TrimSub,selectedV7278TrimFinite,
      sub_zero,selectedV7278Fix B k.2]
  intro h A k d
  obtain ⟨u,v,_⟩ := selectedV7278Decompose A k d
  obtain ⟨Q,t,e⟩ := h _ u v
  exact ⟨table278 A,Q,t.1,by rw [e,trim278,selectedV7278Recover A d]⟩

theorem selectedV7278Unique (A : Finite275) (a : Table277)
    (P : Finite275) (e : d275 P = A - finite277 a) (i j : ℕ) :
    2 ∣ table278 A i j - a i j := by
  have t := congrFun (congrFun (selectedV7278Read P) j) (2*i+1+1)
  rw [e,selectedV7278Sub,Pi.sub_apply,Pi.sub_apply] at t
  change table278 A i j - table278 (finite277 a) i j = next273 (read278 P j) (2*i+1+1) at t
  have u : table278 (finite277 a) i j = a i j := selectedV7277Recover a i j
  rw [u,next273,show (-1 : ℤ)^(2*i+1+1) = 1 by
    rw [show 2*i+1+1 = 2*(i+1) by omega,pow_mul]; norm_num,one_mul] at t
  exact ⟨read278 P j (2*i+1),by omega⟩

theorem selectedV7278Missed (i : ℕ) :
    ∃ A, compare277 A = 0 ∧ d275 A = 0 ∧ ¬ ∃ P, d275 P = A := by
  let c := spike273 (2*i+2) 1
  let F := flat278 c
  have hc : c 0 = 0 := by simp [c,spike273]
  have u := selectedV7278Pure c hc
  have d : d275 F = 0 := by
    rw [show F = slice275 (defect273 c) empty274 from rfl,← selectedV7275Chain,
      selectedV7273Closed]
    rfl
  have k := selectedV7278Section (read278 F) (fun _ => rfl)
  have g : geom275 (trim278 F) = 0 := by
    apply (selectedV7275Invisible _).mp
    intro j s t b h
    exact (congrArg₂ (· - ·) ((selectedV7275Invisible F).mpr u.1 j s t b h)
      (k.1.1 j s t b h)).trans (sub_self _)
  refine ⟨trim278 F,Prod.ext g (selectedV7278Trim F).1,?_,?_⟩
  · rw [← (selectedV7278Trim F).2.1,d,selectedV7278Fix _ selectedV7278Zero.1]
  rintro ⟨P,e⟩
  have a : pure278 (trim278 F) = c := by
    change extract273 (diag275 F - diag275 (section277 (read278 F))) = _
    rw [selectedV7273Subtract,k.1.2,sub_zero]
    exact u.2.1
  have b := selectedV7273Necessary (diag275 P) i
  rw [selectedV7277DiagonalChain,e] at b
  have w : detect273 (diag275 (trim278 F)) i = 1 := by
    change pure278 (trim278 F) (2*i+2) = 1
    rw [a]
    simp [c,spike273]
  rw [w] at b
  omega


def compare278 (A : Finite275) := (geom275 A,pure278 A,read278 (strip278 A))

theorem selectedV7278Chain (A : Finite275) :
    compare278 (d275 A) = (diff257 (Above272 U) (compare278 A).1,
      next273 (compare278 A).2.1,fun j => next273 ((compare278 A).2.2 j)) := by
  unfold compare278
  rw [selectedV7275Differential,(selectedV7278Strip A).2,selectedV7278Read]
  unfold pure278
  rw [← selectedV7277DiagonalChain,selectedV7273Extract]

theorem selectedV7278Kernel (A : Finite275) : compare278 A = 0 ↔ blind278 A := by
  have e (h : pure278 A = 0) : strip278 A = A := by
    have z : defect273 0 = 0 := by
      funext j s g b
      simp [defect273,inflate273,form273]
    rw [strip278,h,flat278,z,show slice275 0 empty274 = 0 from rfl,sub_zero]
  constructor
  · intro h
    have u : pure278 A = 0 := congrArg (fun x => x.2.1) h
    have v : read278 (strip278 A) = 0 := congrArg (fun x => x.2.2) h
    rw [e u] at v
    exact ⟨⟨(selectedV7275Invisible A).mpr (congrArg Prod.fst h),u⟩,v⟩
  intro h
  exact Prod.ext ((selectedV7275Invisible A).mp h.1.1)
    (Prod.ext h.1.2 (show read278 (strip278 A) = 0 by rw [e h.1.2,h.2]))

theorem selectedV7278Full (A : Finite275) (g : geom275 A = 0) (d : d275 A = 0) :
    compare278 (rest278 A) = 0 ∧ d275 (rest278 A) = 0 ∧
    A = rest278 A + finite277 (table278 (strip278 A)) + flat278 (pure278 A) := by
  have z : strip278 0 = 0 := by
    have h := selectedV7273Subtract 0 0
    rw [sub_self,sub_self] at h
    have u : pure278 0 = 0 := h
    have v : defect273 0 = 0 := by
      funext j s t b
      simp [defect273,inflate273,form273]
    rw [strip278,u,flat278,v,show slice275 0 empty274 = 0 from rfl,sub_zero]
  have u : d275 (strip278 A) = 0 := by rw [← (selectedV7278Strip A).2,d,z]
  obtain ⟨k,t,e⟩ := selectedV7278Decompose _ ((selectedV7278Strip A).1.mpr g) u
  refine ⟨(selectedV7278Kernel _).mpr k,t,?_⟩
  rw [rest278,← e,strip278,sub_add_cancel]

section Descent
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

abbrev Liftable278 := {b : C(X₀,X₀) // ∃ f : Map259, f.bot = b}
def choice278 (b : Liftable278) := b.property.choose

inductive Base278 : Type where
  | space

instance baseCategory278 : Category.{0} Base278 where
  Hom _ _ := Liftable278
  id _ := ⟨id259.bot,id259,rfl⟩
  comp a b := ⟨a.val.comp b.val,compose259 (choice278 a) (choice278 b),
    congrArg₂ (fun f g => ContinuousMap.comp f g) a.property.choose_spec b.property.choose_spec⟩
  id_comp _ := Subtype.ext rfl
  comp_id _ := Subtype.ext rfl
  assoc _ _ _ := Subtype.ext rfl

variable {R : Type} [Ring R]
def restrict278 (act : Map259 → R →+* R)
    (comp : ∀ f g, act (compose259 f g) = (act g).comp (act f)) (f : Map259) :
    stable274 act →+* stable274 act :=
  ((act f).comp (stable274 act).subtype).codRestrict (stable274 act)
    (fun x => selectedV7274Stable act comp f x.property)

def descend278 (act : Map259 → R →+* R)
    (comp : ∀ f g, act (compose259 f g) = (act g).comp (act f))
    (unit : act id259 = RingHom.id R) : Base278 ⥤ RingCat.{0} where
  obj _ := RingCat.of (stable274 act)
  map b := RingCat.ofHom (restrict278 act comp (choice278 b))
  map_id _ := by
    apply ConcreteCategory.hom_ext
    intro x
    apply Subtype.ext
    let b : Liftable278 := ⟨id259.bot,id259,rfl⟩
    change act (choice278 b) x.val = x.val
    rw [x.property (choice278 b) id259 b.property.choose_spec,unit]
    rfl
  map_comp a b := by
    apply ConcreteCategory.hom_ext
    intro x
    apply Subtype.ext
    change act (choice278 (a ≫ b)) x.val = act (choice278 b) (act (choice278 a) x.val)
    have h : (choice278 (a ≫ b)).bot = (compose259 (choice278 a) (choice278 b)).bot := by
      exact (a ≫ b : Liftable278).property.choose_spec.trans
        (congrArg₂ (fun f g => ContinuousMap.comp f g) a.property.choose_spec b.property.choose_spec).symm
    rw [x.property _ _ h,comp]
    rfl

def fixedIso278 : RingCat.of (stable274 action270) ≅ RingCat.of (stable274 vertexAction270) where
  hom := RingCat.ofHom iso274.toRingHom
  inv := RingCat.ofHom iso274.symm.toRingHom
  hom_inv_id := by
    apply ConcreteCategory.hom_ext
    intro x
    exact iso274.symm_apply_apply x
  inv_hom_id := by
    apply ConcreteCategory.hom_ext
    intro x
    exact iso274.apply_symm_apply x

def natural278 : descend278 action270 selectedV7271Compose selectedV7271Identity ≅
    descend278 vertexAction270 selectedV7271VertexComp selectedV7271VertexId :=
  NatIso.ofComponents (fun _ => fixedIso278) (by
    intro X Y b
    apply ConcreteCategory.hom_ext
    intro x
    exact selectedV7274Natural (choice278 b) (choice278 b) rfl x)

theorem selectedV7278Natural (x : stable274 action270) :
    natural278.hom.app Base278.space x = iso274 x := rfl
end Descent

section Trees
variable {Y Z ι κ τ : Type} [TopologicalSpace Y] [TopologicalSpace Z]

theorem selectedV7278Trees (ρ : C(Y,Z)) (F G : τ → C(Z,Metric248 n))
    (f : ι → Blend274 Z κ) (g : κ → Blend274 Z τ) (b : Blend274 Z ι) (y : Y) (r t : I) :
    square276 F G (subst275 g (subst275 f b)) ((ρ y,r),t) =
      square276 (fun i => (F i).comp ρ) (fun i => (G i).comp ρ)
        (subst275 (fun i => subst275 (fun k => reparam275 ρ (g k)) (reparam275 ρ (f i)))
          (reparam275 ρ b)) ((y,r),t) := by
  rw [selectedV7277Square,selectedV7275BaseChange,selectedV7275BaseChange,selectedV7275Assoc]

def cube278 (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ) (b : Blend274 Z ι) :=
  blend274 (fun i => square276 F G (f i)) (reparam275 first276 (reparam275 first276 b))

theorem selectedV7278Cube (F G : κ → C(Z,Metric248 n)) (f : ι → Blend274 Z κ)
    (b : Blend274 Z ι) (z : Z) (r : I) :
    cube278 F G f b ((z,r),0) = through276 F G (subst275 f b) (z,r) ∧
    cube278 F G f b ((z,r),1) =
      through276 (fun i => blend274 F (f i)) (fun i => blend274 G (f i)) b (z,r) := by
  change through276 (fun i => through276 F G (f i))
    (fun i => join272 (blend274 F (f i)) (blend274 G (f i))) (reparam275 first276 b) ((z,r),0) = _ ∧
    through276 (fun i => through276 F G (f i))
    (fun i => join272 (blend274 F (f i)) (blend274 G (f i))) (reparam275 first276 b) ((z,r),1) = _
  constructor
  · refine (selectedV7276At _ _ (fun i => through276 F G (f i)) _ _ 0
      (fun _ => (selectedV7272Join _ _ _).1)).trans ?_
    simp only [through276,selectedV7275BaseChange,selectedV7275Eval]
  exact selectedV7276At _ _ (fun i => join272 (blend274 F (f i)) (blend274 G (f i))) _ _ 1
    (fun _ => (selectedV7272Join _ _ _).2.1)
end Trees


theorem selectedV7278GeomSub (A B : Finite275) :
    geom275 (A-B) = geom275 A - geom275 B := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [Pi.sub_apply,AddMonoidHom.sub_apply]
  unfold geom275
  rw [selectedV7272ReadBasis,selectedV7272ReadBasis,selectedV7272ReadBasis]
  rfl

theorem selectedV7278PureSub (A B : Finite275) :
    pure278 (A-B) = pure278 A - pure278 B :=
  selectedV7273Subtract (diag275 A) (diag275 B)

theorem selectedV7278Onto (F : All257 (Above272 U)) (c : ℕ → ℤ) (r : Table277) :
    (∃ A, compare278 A = (F,c,r)) ↔ c 0 = 0 ∧ ∀ j, r j 0 = 0 := by
  constructor
  · rintro ⟨A,e⟩
    have a : pure278 A = c := congrArg (fun x => x.2.1) e
    have b : read278 (strip278 A) = r := congrArg (fun x => x.2.2) e
    rw [← a,← b]
    exact ⟨rfl,fun _ => rfl⟩
  rintro ⟨u,v⟩
  let A := slice275 (write272 (fun _ => F)) empty274
  let B := A - flat278 (pure278 A - c)
  have k := selectedV7278Pure (pure278 A - c) (by rw [Pi.sub_apply,u]; exact sub_self _)
  have b : pure278 B = c := by
    rw [show B = A - flat278 (pure278 A - c) from rfl,selectedV7278PureSub,k.2.1,sub_sub_cancel]
  have g : geom275 B = F := by
    unfold B
    rw [selectedV7278GeomSub,k.1,sub_zero]
    exact selectedV7275Onto F
  let s := read278 (strip278 B) - r
  have t := selectedV7278Section s (by
    intro j
    unfold s
    rw [Pi.sub_apply,Pi.sub_apply,v]
    exact sub_self _)
  have w : pure278 (B - section277 s) = c := by
    rw [selectedV7278PureSub,b,show pure278 (section277 s) = 0 from t.1.2,sub_zero]
  refine ⟨B - section277 s,Prod.ext ?_ (Prod.ext w ?_)⟩
  · change geom275 (B - section277 s) = F
    rw [selectedV7278GeomSub,g,(selectedV7275Invisible _).mp t.1.1,sub_zero]
  change read278 (strip278 (B - section277 s)) = r
  have p : strip278 (B - section277 s) = strip278 B - section277 s := by
    unfold strip278
    rw [w,b]
    abel
  rw [p,selectedV7278Sub,t.2]
  exact sub_sub_cancel _ _


theorem selectedV7278CompareSub (A B : Finite275) :
    compare278 (A-B) = compare278 A - compare278 B := by
  have t : strip278 (A-B) = strip278 A - strip278 B := by
    have k (c d : ℕ → ℤ) : flat278 (c-d) = flat278 c - flat278 d := by
      funext j s g b
      simp only [flat278,slice275,defect273,inflate273,form273,Pi.sub_apply]
      split <;> simp
    unfold strip278
    rw [selectedV7278PureSub,k]
    abel
  unfold compare278
  rw [selectedV7278GeomSub,selectedV7278PureSub,t,selectedV7278Sub]
  rfl

def acyclic278 := ∀ B, blind278 B → d275 B = 0 → ∃ Q, blind278 Q ∧ d275 Q = B

theorem selectedV7278Lift (h : acyclic278) (A : Finite275) (e : compare278 (d275 A) = 0) :
    ∃ B, d275 B = 0 ∧ compare278 B = compare278 A := by
  obtain ⟨Q,k,u⟩ := h _ ((selectedV7278Kernel _).mp e) (selectedV7275Square A)
  exact ⟨A-Q,by rw [selectedV7278D,u,sub_self],
    by rw [selectedV7278CompareSub,(selectedV7278Kernel _).mpr k,sub_zero]⟩

theorem selectedV7278Reflect (h : acyclic278) (A P : Finite275) (d : d275 A = 0)
    (e : compare278 A = compare278 (d275 P)) :
    ∃ B, d275 B = A ∧ compare278 B = compare278 P := by
  have k : blind278 (A - d275 P) := by
    rw [← selectedV7278Kernel,selectedV7278CompareSub,e,sub_self]
  obtain ⟨Q,b,u⟩ := h _ k (by rw [selectedV7278D,d,selectedV7275Square,sub_zero])
  refine ⟨P - (0-Q),?_,?_⟩
  · rw [selectedV7278D,selectedV7278D,selectedV7278Zero.2.2,u]
    abel
  have z := selectedV7278CompareSub 0 0
  rw [sub_self,sub_self] at z
  rw [selectedV7278CompareSub,selectedV7278CompareSub,z,(selectedV7278Kernel _).mpr b,
    sub_self,sub_zero]

theorem selectedV7278Filtered (i : ℤ) (F : All257 (Above272 U)) :
    F ∈ (over272 U).level i ↔
      ∃ c r A, markedRel262 i (diag275 A) ∧ compare278 A = (F,c,r) := by
  rw [selectedV7275Strict]
  constructor
  · rintro ⟨A,h,rfl⟩
    exact ⟨pure278 A,read278 (strip278 A),A,h,rfl⟩
  rintro ⟨_,_,A,h,e⟩
  exact ⟨A,h,congrArg Prod.fst e⟩

#print axioms selectedV7278Shuffle
#print axioms selectedV7278Pair
#print axioms selectedV7278Sub
#print axioms selectedV7278Zero
#print axioms selectedV7278D
#print axioms selectedV7278Read
#print axioms selectedV7278Section
#print axioms selectedV7278Residual
#print axioms selectedV7278Trim
#print axioms selectedV7278Fix
#print axioms selectedV7278Pure
#print axioms selectedV7278Strip
#print axioms selectedV7278Odd
#print axioms selectedV7278Recover
#print axioms selectedV7278Decompose
#print axioms selectedV7278TrimFinite
#print axioms selectedV7278TrimSub
#print axioms selectedV7278Generation
#print axioms selectedV7278Unique
#print axioms selectedV7278Missed
#print axioms selectedV7278Chain
#print axioms selectedV7278Kernel
#print axioms selectedV7278Full
#print axioms selectedV7278Natural
#print axioms selectedV7278Trees
#print axioms selectedV7278Cube
#print axioms selectedV7278GeomSub
#print axioms selectedV7278PureSub
#print axioms selectedV7278Onto
#print axioms selectedV7278CompareSub
#print axioms selectedV7278Lift
#print axioms selectedV7278Reflect
#print axioms selectedV7278Filtered
end
end KUOS.Architecture.QiC60KanV7278
