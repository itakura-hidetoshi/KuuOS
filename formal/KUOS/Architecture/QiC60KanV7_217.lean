import KUOS.Architecture.QiC60KanV7_216

/-! Skeletal descent of singular homotopies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7217
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "p₉" => (SSet.toTop.map project207)
local notation "P₉" => (TopCat.toSSet.map p₉)
variable {A B : SSet.{0}}


variable {m n l : ℕ}

structure Root217 (x : A _⦋m⦌) where
  dim : ℕ
  cell : A.nonDegenerate dim
  p : ⦋m⦌ ⟶ ⦋dim⦌
  epi : Epi p
  eqn : x = A.map p.op cell.val

def root217 (x : A _⦋m⦌) : Root217 x :=
  Classical.choice (by
    obtain ⟨d,p,e,y,h⟩ := A.exists_nonDegenerate x
    exact ⟨⟨d,y,p,e,h⟩⟩)

theorem selectedV7217Root (x : A _⦋m⦌) (u v : Root217 x) : u = v := by
  obtain ⟨i,y,p,h,e⟩ := u
  obtain ⟨j,z,q,k,r⟩ := v
  haveI : Epi p := h
  haveI : Epi q := k
  obtain rfl := A.unique_nonDegenerate_dim x p y e q z r
  obtain rfl := A.unique_nonDegenerate_simplex x p y e q z r
  obtain rfl := A.unique_nonDegenerate_map x p y e q y r
  rfl

def rank217 (x : A _⦋m⦌) := (root217 x).dim

theorem selectedV7217Rank (x : A _⦋m⦌) : rank217 x ≤ m := by
  haveI := (root217 x).epi
  exact SimplexCategory.le_of_epi (root217 x).p

theorem selectedV7217Bound (x : A _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) :
    rank217 (A.map f.op x) ≤ n := by
  let r := root217 (A.map f.op x)
  haveI := r.epi
  obtain ⟨⟨s⟩⟩ := isSplitEpi_of_epi r.p
  have k : A.map (s.section_ ≫ f).op x = r.cell.val := by
    rw [op_comp,Functor.map_comp,ConcreteCategory.comp_apply,r.eqn,
      ← ConcreteCategory.comp_apply,← Functor.map_comp,← op_comp,s.id,op_id,Functor.map_id]
    rfl
  haveI := A.mono_of_nonDegenerate r.cell _ x k
  exact SimplexCategory.len_le_of_mono (s.section_ ≫ f)

theorem selectedV7217Down (x : A _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) :
    rank217 (A.map f.op x) ≤ rank217 x := by
  have h : A.map f.op x = A.map (f ≫ (root217 x).p).op (root217 x).cell.val := by
    rw [op_comp,Functor.map_comp,ConcreteCategory.comp_apply,← (root217 x).eqn]
  rw [h]
  exact selectedV7217Bound _ _

theorem selectedV7217Proper (x : A _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) (e : ¬ Epi f) :
    rank217 (A.map f.op x) < n := by
  have k : (image f).len < n := by
    apply lt_of_le_of_ne (SimplexCategory.len_le_of_mono (image.ι f))
    intro h
    haveI := (SimplexCategory.isIso_iff_of_mono (image.ι f)).mpr h
    apply e
    rw [← image.fac f]
    infer_instance
  have w : A.map f.op x = A.map (factorThruImage f).op (A.map (image.ι f).op x) := by
    rw [← ConcreteCategory.comp_apply,← Functor.map_comp,← op_comp,image.fac f]
  rw [w]
  exact lt_of_le_of_lt (selectedV7217Bound _ (factorThruImage f)) k

/- A value need not be unique. Only its restrictions and validity are prescribed. -/
structure Scheme217 (A : SSet.{0}) where
  D : ℕ → Type
  res : ∀ {m n}, (⦋m⦌ ⟶ ⦋n⦌) → D n → D m
  comp : ∀ {l m n} (f : ⦋l⦌ ⟶ ⦋m⦌) (g : ⦋m⦌ ⟶ ⦋n⦌) (d : D n),
    res f (res g d) = res (f ≫ g) d
  valid : ∀ {n}, A _⦋n⦌ → D n → Prop
  pull : ∀ {m n} (f : ⦋m⦌ ⟶ ⦋n⦌) (x : A _⦋n⦌) (d : D n),
    valid x d → valid (A.map f.op x) (res f d)

variable (S : Scheme217 A)

structure Layer217 (n : ℕ) where
  val : ∀ {m} (x : A _⦋m⦌), rank217 x < n → S.D m
  ok : ∀ {m} (x : A _⦋m⦌) (h : rank217 x < n), S.valid x (val x h)
  nat : ∀ {l m} (f : ⦋l⦌ ⟶ ⦋m⦌) (x : A _⦋m⦌) (h : rank217 x < n),
    val (A.map f.op x) (lt_of_le_of_lt (selectedV7217Down x f) h) = S.res f (val x h)

def fills217 (n : ℕ) : Prop :=
  ∀ (L : Layer217 S n) (x : A.nonDegenerate n), ∃ d : S.D n, S.valid x.val d ∧
    ∀ {m} (f : ⦋m⦌ ⟶ ⦋n⦌) (e : ¬ Epi f),
      L.val (A.map f.op x.val) (selectedV7217Proper x.val f e) = S.res f d

theorem selectedV7217Step (L : Layer217 S n) (h : fills217 S n) :
    ∃ M : Layer217 S (n+1), ∀ {m} (x : A _⦋m⦌) (a : rank217 x < n),
      M.val x (Nat.lt_succ_of_lt a) = L.val x a := by
  classical
  let d := fun x => Classical.choose (h L x)
  have b := fun x => Classical.choose_spec (h L x)
  have lift (m : ℕ) (x : A _⦋m⦌) (a : rank217 x < n+1) :
      ∃ v : S.D m, S.valid x v ∧ (∀ k : rank217 x < n, v = L.val x k) ∧
        (∀ (y : A.nonDegenerate n) (p : ⦋m⦌ ⟶ ⦋n⦌), Epi p → x = A.map p.op y.val →
          v = S.res p (d y)) := by
    by_cases k : rank217 x < n
    · refine ⟨L.val x k,L.ok x k,fun _ => rfl,?_⟩
      intro y p ep e
      have w := selectedV7217Root x (root217 x) ⟨n,y,p,ep,e⟩
      have u : rank217 x = n := congrArg Root217.dim w
      exact False.elim (k.ne u)
    have u : (root217 x).dim = n := Nat.le_antisymm (Nat.le_of_lt_succ a) (Nat.le_of_not_lt k)
    have r : ∃ (y : A.nonDegenerate n) (p : ⦋m⦌ ⟶ ⦋n⦌), Epi p ∧ x = A.map p.op y.val := by
      generalize w : root217 x = t at u
      obtain ⟨i,z,q,eq,r⟩ := t
      change i = n at u
      subst i
      exact ⟨z,q,eq,r⟩
    obtain ⟨z,q,eq,r⟩ := r
    refine ⟨S.res q (d z),?_,fun l => (k l).elim,?_⟩
    · exact r.symm ▸ S.pull q z.val (d z) (b z).1
    intro v g eg w
    haveI := eq
    haveI := eg
    obtain rfl := A.unique_nonDegenerate_simplex x q z r g v w
    obtain rfl := A.unique_nonDegenerate_map x q z r g z w
    rfl
  choose V hv using lift
  refine ⟨⟨fun x a => V _ x a,fun x a => (hv _ x a).1,?_⟩,fun x a => (hv _ x _).2.1 a⟩
  intro l m f x a
  by_cases k : rank217 x < n
  · rw [(hv _ x a).2.1 k,(hv _ _ _).2.1 (lt_of_le_of_lt (selectedV7217Down x f) k)]
    exact L.nat f x k
  have u : (root217 x).dim = n := Nat.le_antisymm (Nat.le_of_lt_succ a) (Nat.le_of_not_lt k)
  generalize w : root217 x = t at u
  obtain ⟨i,y,p,ep,e⟩ := t
  change i = n at u
  subst i
  rw [(hv _ x a).2.2 y p ep e,S.comp]
  have j : A.map f.op x = A.map (f ≫ p).op y.val := by
    rw [op_comp,Functor.map_comp,ConcreteCategory.comp_apply,← e]
  by_cases g : Epi (f ≫ p)
  · exact (hv _ _ _).2.2 y _ g j
  have z := selectedV7217Proper y.val (f ≫ p) g
  have c : rank217 (A.map f.op x) < n := j.symm ▸ z
  rw [(hv _ _ _).2.1 c]
  exact (show L.val (A.map f.op x) c = L.val (A.map (f ≫ p).op y.val) z by
    simp only [j]).trans ((b y).2 _ g)

#print axioms selectedV7217Root
#print axioms selectedV7217Rank
#print axioms selectedV7217Bound
#print axioms selectedV7217Down
#print axioms selectedV7217Proper
#print axioms selectedV7217Step
end
end KUOS.Architecture.QiC60KanV7217
