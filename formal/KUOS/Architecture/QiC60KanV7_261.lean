import KUOS.Architecture.QiC60KanV7_260

/-! Restriction on pages, lifted coefficients and skeletal stabilization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7261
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

section Restriction
variable (V W T : Cover260) (k : ℤ) (r : ℕ) (i : ℤ)
local notation "A" => cover259 V.sets

theorem selectedV7261Square (x : Page245 (tower250 k) r i) :
    pageMap245 (compare258 A k) r i (pageMap245 (restrict258 A k) r i x) =
    pageMap245 (direct259 A k) r i (pageMap245 (project250 (double250 k)) r i x) := by
  obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 (tower250 k) r i) x
  rfl

theorem selectedV7261Bijective :
    Function.Bijective (pageMap245 (restrict258 A k) r i) := by
  obtain ⟨a,ha,_⟩ := selectedV7258Pages A k r
  obtain ⟨b,hb,_⟩ := selectedV7259Serre A
    (fun j => (V.op j).preimage down230.continuous) (fun z => V.covers (down230 z))
    (selectedV7258Stable V.sets) k r
  obtain ⟨c,hc,_⟩ := selectedV7250DoublePages k r
  have e (x) : a i (pageMap245 (restrict258 A k) r i x) = b i (c i x) := by
    rw [ha,hb,hc,selectedV7261Square]
  constructor
  · intro x y h
    apply (c i).injective
    apply (b i).injective
    rw [← e,← e,h]
  intro y
  refine ⟨(c i).symm ((b i).symm (a i y)),(a i).injective ?_⟩
  rw [e,AddEquiv.apply_symm_apply,AddEquiv.apply_symm_apply]

def cut261 := AddEquiv.ofBijective (pageMap245 (restrict258 A k) r i)
  (selectedV7261Bijective V k r i)

theorem selectedV7261CutD (x : Page245 (tower250 k) r i) :
    pageD245 (small260 V k) r i (cut261 V k r i x) =
      cut261 V k r (i+r+1) (pageD245 (tower250 k) r i x) :=
  selectedV7245PageNatural (restrict258 A k) r i x

def transition261 : Page245 (small260 V k) r i ≃+ Page245 (small260 W k) r i :=
  (cut261 V k r i).symm.trans (cut261 W k r i)

theorem selectedV7261Refine (x : Page245 (tower250 k) r i) :
    transition261 V W k r i (cut261 V k r i x) = cut261 W k r i x := by
  exact congrArg (cut261 W k r i) ((cut261 V k r i).symm_apply_apply x)

theorem selectedV7261Trans (x : Page245 (small260 V k) r i) :
    transition261 W T k r i (transition261 V W k r i x) = transition261 V T k r i x := by
  obtain ⟨y,rfl⟩ := (cut261 V k r i).surjective x
  rw [selectedV7261Refine,selectedV7261Refine,selectedV7261Refine]

theorem selectedV7261Natural (x : Page245 (small260 V k) r i) :
    pageD245 (small260 W k) r i (transition261 V W k r i x) =
    transition261 V W k r (i+r+1) (pageD245 (small260 V k) r i x) := by
  obtain ⟨y,rfl⟩ := (cut261 V k r i).surjective x
  rw [selectedV7261Refine,selectedV7261CutD,selectedV7261CutD,selectedV7261Refine]

variable (refines : ∀ j, ∃ i, W.sets j ⊆ V.sets i)
def forget261 (refines : ∀ j, ∃ i, W.sets j ⊆ V.sets i) (m : ℕ) (s : Fits258 (cover259 W.sets) m) : Fits258 A m :=
  ⟨s.val,by
    obtain ⟨j,e⟩ := s.property
    obtain ⟨i,a⟩ := refines j
    exact ⟨i,fun z h => a (e h)⟩⟩

def refine261 (k : ℤ) (refines : ∀ j, ∃ i, W.sets j ⊆ V.sets i) : FilterMap245 (small260 V k) (small260 W k) where
  f := {
    toFun x := ⟨fun m s => x.val m (forget261 V W refines m s),by
      obtain ⟨y,e⟩ := x.property
      exact ⟨y,by rw [← e]; rfl⟩⟩
    map_zero' := rfl
    map_add' _ _ := rfl }
  levels := fun _ _ e m s => e m (forget261 V W refines m s)
  chain := fun _ => rfl

theorem selectedV7261Restriction (x : Page245 (tower250 k) r i) :
    pageMap245 (refine261 V W k refines) r i (cut261 V k r i x) =
      cut261 W k r i x := by
  obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 (tower250 k) r i) x
  rfl

theorem selectedV7261Canonical (x : Page245 (small260 V k) r i) :
    pageMap245 (refine261 V W k refines) r i x = transition261 V W k r i x := by
  obtain ⟨y,rfl⟩ := (cut261 V k r i).surjective x
  rw [selectedV7261Restriction,selectedV7261Refine]

theorem selectedV7261RefinementIso :
    Function.Bijective (pageMap245 (refine261 V W k refines) r i) := by
  have e : (⇑(pageMap245 (refine261 V W k refines) r i)) = ⇑(transition261 V W k r i) :=
    funext (selectedV7261Canonical V W k r i refines)
  rw [e]
  exact (transition261 V W k r i).bijective
end Restriction

section Local
open KUOS.Architecture.QiC60KanV7240
variable (f g : Map259)
def push261 (m : ℕ) := (selectedV7258Pull m f.top f.equiv).exists.choose
theorem selectedV7261Push (x : C233 n) :
    push261 f n (proj233 n x) = proj233 n (push236 (X := U) (Y := U) f.top n x) :=
  (selectedV7258Pull n f.top f.equiv).exists.choose_spec x

theorem selectedV7261Chain (x : Tw233 (n+1)) :
    d258 n (push261 f (n+1) x) = push261 f n (d258 n x) := by
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 (n+1)) x
  change d258 n (push261 f (n+1) (proj233 (n+1) c)) =
    push261 f n (d258 n (proj233 (n+1) c))
  rw [selectedV7261Push,selectedV7258D,selectedV7258D,selectedV7261Push,selectedV7240Push]

def pull261 (m : ℕ) : cycles258 m →+ cycles258 m where
  toFun F := ⟨F.val.comp (push261 f m),fun y => by
    rw [AddMonoidHom.comp_apply,← selectedV7261Chain]
    exact F.property _⟩
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7261Cob (F : Co258 n) :
    pull261 f (n+1) (cob258 n F) = cob258 n (F.comp (push261 f n)) := by
  apply Subtype.ext
  apply AddMonoidHom.ext
  intro x
  exact congrArg F (selectedV7261Chain f x)

def local261 (m : ℕ) : Sign258 m →+ Sign258 m :=
  QuotientAddGroup.map _ _ (pull261 f (m+1)) (by
    rintro _ ⟨x,rfl⟩
    exact ⟨_,(selectedV7261Cob f x).symm⟩)

theorem selectedV7261Coc (F : cycles258 n) :
    coc258 n (pull261 f n F) = signPull259 f (coc258 n F) := by
  apply Subtype.ext
  apply AddMonoidHom.ext
  intro x
  exact congrArg F.val (selectedV7261Push f x)

theorem selectedV7261Class (F : cycles258 (n+1)) :
    localIso258 n (local261 f n (QuotientAddGroup.mk' (cob258 n).range F)) =
    cls247 n (signPull259 f (coc258 (n+1) F)) :=
  congrArg (cls247 n) (selectedV7261Coc f F)

theorem selectedV7261Atom (F : cycles258 n) :
    signedAtom258 (pull261 f n F) = atom259 f (signedAtom258 F) :=
  congrArg Atom251.twist (selectedV7261Coc f F)

theorem selectedV7261AW (F : cycles258 p) (G : cycles258 q)
    (s : Sim231 U n) (x : ℕ → Index249 n) :
    eval251 s x (mul251 (signedAtom258 (pull261 f p F)) (signedAtom258 (pull261 f q G))) =
    eval251 (f.top.comp s) x (mul251 (signedAtom258 F) (signedAtom258 G)) := by
  rw [selectedV7261Atom,selectedV7261Atom,← selectedV7259Multiply,selectedV7259EvalPull]

theorem selectedV7261Mixed (F : cycles258 n) :
    mixed259 f (read258 (signedAtom258 F)) = read258 (signedAtom258 (pull261 f n F)) := by
  rw [selectedV7261Atom,selectedV7259Mixed]

theorem selectedV7261Unique (h : Mixed258 →+* Mixed258)
    (a : ∀ m (F : coc244 m), h (read258 (.base F)) = read258 (.base (base259 f F)))
    (b : ∀ m (F : cycles258 m), h (read258 (signedAtom258 F)) =
      read258 (signedAtom258 (pull261 f m F))) : h = mixed259 f := by
  have e : ring258.toRingHom.comp (h.comp ring258.symm.toRingHom) =
      ring258.toRingHom.comp ((mixed259 f).comp ring258.symm.toRingHom) := by
    apply selectedV7259Ext
    intro z
    apply congrArg ring258
    change h (read258 z) = mixed259 f (read258 z)
    cases z with
    | base F => rw [a,selectedV7259Mixed]; rfl
    | twist F =>
      obtain ⟨G,rfl⟩ := (coc258 _).surjective F
      exact (b _ G).trans (selectedV7261Mixed f G).symm
  apply RingHom.ext
  intro x
  obtain ⟨y,rfl⟩ := ring258.symm.surjective x
  exact ring258.injective (DFunLike.congr_fun e y)

theorem selectedV7261Composite (F : cycles258 n) :
    pull261 (compose259 f g) n F = pull261 g n (pull261 f n F) := by
  apply (coc258 n).injective
  rw [selectedV7261Coc,selectedV7261Coc,selectedV7261Coc]
  apply Subtype.ext
  apply selectedV7231Ext
  intro s
  change (coc258 n F).val (push236 (X := U) (Y := U) (compose259 f g).top n (basis231 (X := U) s)) =
    (coc258 n F).val (push236 (X := U) (Y := U) f.top n (push236 (X := U) (Y := U) g.top n (basis231 (X := U) s)))
  simp only [push236,selectedV7231Basis]
  rfl

theorem selectedV7261Contravariant (x : Sign258 n) :
    local261 (compose259 f g) n x = local261 g n (local261 f n x) := by
  obtain ⟨F,rfl⟩ := QuotientAddGroup.mk'_surjective (cob258 n).range x
  exact congrArg (QuotientAddGroup.mk' (cob258 n).range) (selectedV7261Composite f g F)

theorem selectedV7261Identity (x : Sign258 n) : local261 id259 n x = x := by
  obtain ⟨F,rfl⟩ := QuotientAddGroup.mk'_surjective (cob258 n).range x
  have e : pull261 id259 (n+1) F = F := by
    apply (coc258 _).injective
    rw [selectedV7261Coc]
    apply Subtype.ext
    apply selectedV7231Ext
    intro s
    change (coc258 _ F).val (push236 (X := U) (Y := U) id259.top _ (basis231 (X := U) s)) = _
    rw [push236,selectedV7231Basis]
    rfl
  exact congrArg (QuotientAddGroup.mk' (cob258 n).range) e

def signed261 (m : ℕ) : signed247 m →+ signed247 m where
  toFun := signPull259 f
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7261Boundary (F : signed247 (n+1)) (a : F ∈ bd247 n) :
    signPull259 f F ∈ bd247 n := by
  have b : cls247 n F = 0 := (QuotientAddGroup.eq_zero_iff _).mpr a
  obtain ⟨Q,e⟩ := (selectedV7247Exact F).mp b
  have t : cls247 n (signPull259 f F) = 0 := by
    apply (selectedV7247Exact _).mpr
    refine ⟨minus259 f Q,fun x => ?_⟩
    change F.val (push236 (X := U) (Y := U) f.top (n+1) x) =
      Q.val (push236 (X := U) (Y := U) f.top n (boundary236 U n x))
    rw [e,selectedV7240Push]
  exact (QuotientAddGroup.eq_zero_iff _).mp t

def equivariant261 (m : ℕ) : Twist247 m →+ Twist247 m :=
  QuotientAddGroup.map _ _ (signed261 f (m+1)) (fun _ e => selectedV7261Boundary f _ e)

theorem selectedV7261Iso (x : Sign258 n) :
    localIso258 n (local261 f n x) = equivariant261 f n (localIso258 n x) := by
  obtain ⟨F,rfl⟩ := QuotientAddGroup.mk'_surjective (cob258 n).range x
  exact selectedV7261Class f F

theorem selectedV7261EquivariantId (x : Twist247 n) :
    equivariant261 id259 n x = x := by
  obtain ⟨y,rfl⟩ := (localIso258 n).surjective x
  rw [← selectedV7261Iso,selectedV7261Identity]

theorem selectedV7261EquivariantComp (x : Twist247 n) :
    equivariant261 (compose259 f g) n x = equivariant261 g n (equivariant261 f n x) := by
  obtain ⟨y,rfl⟩ := (localIso258 n).surjective x
  rw [← selectedV7261Iso,← selectedV7261Iso,← selectedV7261Iso,selectedV7261Contravariant]
end Local

section Skeleta
open unitInterval

theorem selectedV7261Bound (m : ℕ) (b : Labels252) (t : D m) :
    chart252 m b t ∈ layer252 m := by
  have len (l : List Bool) (w : ℕ → ℝ) : (weighted251 l w).length ≤ l.length := by
    induction l generalizing w with
    | nil => exact le_rfl
    | cons a l ih =>
      simp only [weighted251,List.length_cons]
      have e := ih (fun i => w (i+1))
      split
      · exact Nat.succ_le_succ e
      exact Nat.le.step e
  have tr (j : ℕ) (a : Labels252) : (trace249 j a).length = j := by
    induction j generalizing a with
    | zero => rfl
    | succ j ih => simp only [trace249,List.length_cons,ih]
  change skeletal251 m (baseMap251 m b t)
  apply (selectedV7251Short m _).mpr
  exact ⟨_,(len (trace249 (m+1) b) (fun i => t.val (ix242 m i))).trans_eq (tr _ _),rfl⟩

theorem selectedV7261Mono {i j : ℕ} (e : i ≤ j) : layer252 i ⊆ layer252 j := by
  intro z h
  obtain ⟨w,a,b⟩ := (selectedV7251Short _ _).mp h
  exact (selectedV7251Short _ _).mpr ⟨w,a.trans (Nat.succ_le_succ e),b⟩

variable {S : Set Real252}
def sweep261 (h : ℕ → C(S × I,S)) : ℕ → C(S × I,S)
  | 0 => ⟨Prod.fst,continuous_fst⟩
  | n+1 => (sweep261 h n).comp ⟨fun z => (h n z,z.2),
      (h n).continuous.prodMk continuous_snd⟩

variable (h : ℕ → C(S × I,S))
    (fixes : ∀ n (z : S), z.val ∈ layer252 (p+n) → ∀ t, h n (z,t) = z)
    (start : ∀ n (z : S), h n (z,0) = z)
    (step : ∀ n (z : S), z.val ∈ layer252 (p+n+1) → (h n (z,1)).val ∈ layer252 (p+n))

include fixes in
theorem selectedV7261Stable (z : S) (a : z.val ∈ layer252 (p+m)) (e : m ≤ n) (t : I) :
    sweep261 h n (z,t) = sweep261 h m (z,t) := by
  induction e with
  | refl => rfl
  | @step j l ih =>
    change sweep261 h j (h j (z,t),t) = _
    rw [fixes j z (selectedV7261Mono (Nat.add_le_add_left l p) a) t,ih]

include start in
theorem selectedV7261Start (z : S) (m : ℕ) : sweep261 h m (z,0) = z := by
  induction m with
  | zero => rfl
  | succ m ih =>
    change sweep261 h m (h m (z,0),0) = _
    rw [start,ih]

include step in
theorem selectedV7261End (z : S) (a : z.val ∈ layer252 (p+m)) :
    (sweep261 h m (z,1)).val ∈ layer252 p := by
  induction m generalizing z with
  | zero => exact a
  | succ m ih => exact ih _ (step m z a)

include fixes start step in
theorem selectedV7261Retract (o : IsOpen S) (a : layer252 p ⊆ S) :
    ∃ H : C(S × I,S), (∀ z : S, H (z,0) = z ∧ (H (z,1)).val ∈ layer252 p) ∧
      ∀ z (e : z ∈ layer252 p) t, H (⟨z,a e⟩,t) = ⟨z,a e⟩ := by
  have bound (z : S) : ∃ m, z.val ∈ layer252 (p+m) := by
    obtain ⟨m,b,t,e⟩ := selectedV7252Coverage z.val
    refine ⟨m,?_⟩
    rw [← e]
    exact selectedV7261Mono (Nat.le_add_left m p) (selectedV7261Bound _ _ _)
  let F (z : S) := (sweep261 h (bound z).choose).curry z
  have agree (z : S) (m : ℕ) (u : z.val ∈ layer252 (p+m)) :
      F z = (sweep261 h m).curry z := by
    apply ContinuousMap.ext
    intro t
    rcases le_total m (bound z).choose with l|l
    · exact selectedV7261Stable h fixes z u l t
    exact (selectedV7261Stable h fixes z (bound z).choose_spec l t).symm
  have c : Continuous F := by
    apply continuous_def.mpr
    intro T ht
    have d : IsOpen (Subtype.val '' (F ⁻¹' T) : Set Real252) := by
      intro m b
      have v := o.isOpenMap_subtype_val _ (ht.preimage (sweep261 h m).curry.continuous)
      convert v.preimage (selectedV7252Continuous m b) using 1
      ext x
      change (∃ z : S, F z ∈ T ∧ z.val = chart252 m b x) ↔
        ∃ z : S, (sweep261 h m).curry z ∈ T ∧ z.val = chart252 m b x
      apply exists_congr
      intro z
      apply and_congr_left
      intro hz
      rw [agree z m (by rw [hz]; exact selectedV7261Mono (Nat.le_add_left m p) (selectedV7261Bound _ _ _))]
    simpa only [Set.preimage_image_eq _ Subtype.val_injective] using
      d.preimage (continuous_subtype_val : Continuous (Subtype.val : S → Real252))
  refine ⟨(⟨F,c⟩ : C(S,C(I,S))).uncurry,fun z =>
    ⟨selectedV7261Start h start z (bound z).choose,
     selectedV7261End h step z (bound z).choose_spec⟩,?_⟩
  intro z e t
  exact congrArg (fun u : C(I,S) => u t) (agree ⟨z,a e⟩ 0 e)
end Skeleta

section Trees
variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7261Common {ι : Type} (t : ι → Tree254 Z n) (u : Tree254 Z n)
    (h : ∀ i, eval254 (t i) = eval254 u) :
    ∃! w, (Relation.ReflTransGen Step255 u w ∧ ¬ ∃ z, Step255 w z) ∧
      ∀ i, Relation.ReflTransGen Step255 (t i) w := by
  obtain ⟨w,a,b⟩ := selectedV7260Terminal u
  refine ⟨w,⟨a,fun i => ?_⟩,fun y d => b y d.1⟩
  obtain ⟨y,c,_⟩ := selectedV7260Terminal (t i)
  have e : flat255 y = flat255 w := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun ((selectedV7255Path c.1).symm.trans
      ((h i).trans (selectedV7255Path a.1))))
  have stop (v : Tree254 Z n) (d : ¬ ∃ z, Step255 v z) : v = flat255 v := by
    have aux {x : Tree254 Z n} (r : Relation.ReflTransGen Step255 v x) : v = x := by
      induction r with
      | refl => rfl
      | tail _ j ih => rw [ih] at d; exact False.elim (d ⟨_,j⟩)
    exact aux (selectedV7255Normal v)
  rw [← (stop y c.2).trans (e.trans (stop w a.2).symm)]
  exact c.1
end Trees

#print axioms selectedV7261Square
#print axioms selectedV7261Bijective
#print axioms selectedV7261CutD
#print axioms selectedV7261Refine
#print axioms selectedV7261Trans
#print axioms selectedV7261Natural
#print axioms selectedV7261Restriction
#print axioms selectedV7261Canonical
#print axioms selectedV7261RefinementIso
#print axioms selectedV7261Push
#print axioms selectedV7261Chain
#print axioms selectedV7261Cob
#print axioms selectedV7261Coc
#print axioms selectedV7261Class
#print axioms selectedV7261Atom
#print axioms selectedV7261AW
#print axioms selectedV7261Mixed
#print axioms selectedV7261Unique
#print axioms selectedV7261Composite
#print axioms selectedV7261Contravariant
#print axioms selectedV7261Identity
#print axioms selectedV7261Boundary
#print axioms selectedV7261Iso
#print axioms selectedV7261EquivariantId
#print axioms selectedV7261EquivariantComp
#print axioms selectedV7261Bound
#print axioms selectedV7261Mono
#print axioms selectedV7261Stable
#print axioms selectedV7261Start
#print axioms selectedV7261End
#print axioms selectedV7261Retract
#print axioms selectedV7261Common
end
end KUOS.Architecture.QiC60KanV7261
