import Mathlib.AlgebraicTopology.SimplicialSet.StrictSegal
import KUOS.Architecture.QiC60KanV7_205

/-!
Homotopy above the winding degree, the based parity action and restrictions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7204
open KUOS.Architecture.QiC60KanV7175
open KUOS.Architecture.QiC60KanV7151
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7127
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7167
open KUOS.Architecture.QiC60KanV7166
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
open scoped Classical Filter
open Filter
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 5000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)
local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}
local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "M₂" => _root_.stdSimplex.map
local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex
local notation "V₅" => _root_.stdSimplex.vertex
local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)
local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "lift₄" => selectedV7136Lift
local notation "vec₄" => selectedV7137Vector
local notation "phase₄" => selectedV7137Phase
local notation "pull₄" => selectedV7120Pull
local notation "color₄" => selectedV7136Color
local notation "pt₄" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₄" => selectedV7128Two (X := X₀) (x := base177)
variable {m n d l : ℕ}
local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "TF" => selectedV7136Phase
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))

local notation "p₈" => selectedV7138Point
local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "a₇" => selectedV7137Anchor
local notation "a₆" => selectedV7120Act
local notation "w₀" => selectedV7130Sphere
local notation "C₉" => selectedV7159Class

section Compact
variable {K : Type} [TopologicalSpace K]
local notation "Y₄" => (I × K)
local notation "W₄" => (fun n => Y₄ × S₂ n × Circle)

/- A closed chart of the input uses the graph theorem for the X-coordinate.
   The remaining coordinates live in Hausdorff spaces. -/
def patch206 (U : C(K,Z₉)) (q : D₂ n) (b : Bool) : Set (W₄ n) :=
  {w | chart204 q b w.2.1 w.2.2 = U w.1.2}

theorem selectedV7206Closed (U : C(K,Z₉)) (q : D₂ n) (b : Bool) :
    IsClosed (patch206 U q b) := by
  let L := fun w : W₄ n => (lift₄ q b w.2.1).val.2
  let R := fun w : W₄ n => (U w.1.2).val.1.val.2
  let V := fun w : W₄ n => s₇ w.2.2 (vec₄ q b w.2.1)
  let W := fun w : W₄ n => (U w.1.2).val.2
  have cL : Continuous L := continuous_snd.comp (continuous_subtype_val.comp
    ((lift₄ q b).continuous.comp continuous_snd.fst))
  have cU : Continuous (fun w : W₄ n => (U w.1.2).val) :=
    continuous_subtype_val.comp (U.continuous.comp continuous_fst.snd)
  have cR : Continuous R := continuous_snd.comp (continuous_subtype_val.comp cU.fst)
  have cV : Continuous V := by
    apply continuous_pi
    intro t
    exact (continuous_subtype_val.comp continuous_snd.snd).mul
      ((continuous_apply t).comp ((vec₄ q b).continuous.comp continuous_snd.fst))
  have cW : Continuous W := cU.snd
  have cX := (selectedV7167Graph (K := N₂) ((q₉).comp U) q).preimage
    (show Continuous (fun w : W₄ n => (w.1.2,w.2.1)) from
      continuous_fst.snd.prodMk continuous_snd.fst)
  have e : patch206 U q b =
      (setOf fun w : W₄ n => R₇ N₂ q w.2.1 = q₉ (U w.1.2)) ∩
      ({w | L w = R w} ∩ {w | V w = W w}) := by
    ext w
    constructor
    · intro h
      change chart204 q b w.2.1 w.2.2 = U w.1.2 at h
      exact ⟨congrArg q₉ h,congrArg (fun z : Z₉ => z.val.1.val.2) h,
        congrArg (fun z : Z₉ => z.val.2) h⟩
    rintro ⟨a,l,r⟩
    exact Subtype.ext (Prod.ext (Subtype.ext (Prod.ext a l)) r)
  rw [e]
  exact cX.inter ((isClosed_eq cL cR).inter (isClosed_eq cV cW))

variable [CompactSpace K] [T2Space K]

theorem selectedV7206Along (A : Atlas204) (U : C(K,Z₉)) (H : Z₉ → I → X₀)
    (h : ∀ n (q : D₂ n) b x a t, H (chart204 q b x a) t = A.H n q b (t,x,a)) :
    Continuous (fun w : Y₄ => H (U w.2) w.1) := by
  obtain ⟨S,cov⟩ := selectedV7166Finite N₂ (Set.range ((q₉).comp U))
    (isCompact_range ((q₉).comp U).continuous)
  let Ind := ↥S × Bool
  let d := fun j : Ind => j.1.val.1
  let q := fun j : Ind => j.1.val.2
  rw [continuous_iff_isClosed]
  intro D c
  let P := fun j : Ind => patch206 U (q j) j.2 ∩
    ((fun w : W₄ (d j) => A.H (d j) (q j) j.2 (w.1.1,w.2)) ⁻¹' D)
  have cl (j : Ind) : IsClosed (P j) := (selectedV7206Closed U (q j) j.2).inter
    (c.preimage ((A.H (d j) (q j) j.2).continuous.comp
      (continuous_fst.fst.prodMk continuous_snd)))
  have e : (fun w : Y₄ => H (U w.2) w.1) ⁻¹' D = ⋃ j : Ind, Prod.fst '' P j := by
    ext w
    constructor
    · intro k
      obtain ⟨i,x,_,r⟩ := cov (q₉ (U w.2)) ⟨w.2,rfl⟩
      obtain ⟨b,a,l⟩ := selectedV7204Present (U w.2) i.val.2 x r
      refine Set.mem_iUnion.mpr ⟨(i,b),(w,x,a),⟨l,?_⟩,rfl⟩
      change A.H _ i.val.2 b (w.1,x,a) ∈ D
      rw [← h,l]
      exact k
    intro k
    obtain ⟨j,⟨y,x,a⟩,⟨l,r⟩,e⟩ := Set.mem_iUnion.mp k
    change y = w at e
    subst y
    change chart204 (q j) j.2 x a = U w.2 at l
    change H (U w.2) w.1 ∈ D
    rw [← l,h]
    exact r
  rw [e]
  exact isClosed_iUnion_of_finite (fun j => ((cl j).isCompact.image continuous_fst).isClosed)


theorem selectedV7206Compact (F : C(K,X₀)) (B : Set K) (wall : ∀ x ∈ B, F x = o₀)
    (U : C(K,Z₉)) (bd : ∀ x ∈ B, U x = z₉) (e : (q₉).comp U = F) :
    F.HomotopicRel (ContinuousMap.const _ o₀) B := by
  obtain ⟨A⟩ := selectedV7205Atlas
  obtain ⟨H,h⟩ := selectedV7204Descend A
  have ep (x) : q₉ (U x) = F x := congrArg (fun f : C(K,X₀) => f x) e
  have start (x : K) : H (U x) 0 = F x := by
    obtain ⟨n,q,u,r⟩ := selectedV7143Present (K := N₂) (q₉ (U x))
    obtain ⟨b,a,l⟩ := selectedV7204Present (U x) q u r
    rw [← l,h,A.start,r,ep]
  have stop (x : K) : H (U x) 1 = o₀ := by
    obtain ⟨n,q,u,r⟩ := selectedV7143Present (K := N₂) (q₉ (U x))
    obtain ⟨b,a,l⟩ := selectedV7204Present (U x) q u r
    rw [← l,h,A.finish]
  have an : chart204 (selectedV7124Base 0) false (V₅ 0) 1 = z₉ := by
    apply Subtype.ext
    apply Prod.ext
    · rfl
    change s₇ 1 selectedV7137Anchor = selectedV7137Anchor
    funext t
    simp [selectedV7137Scale]
  refine ⟨{ toFun := fun p => H (U p.2) p.1
            continuous_toFun := selectedV7206Along A U H h
            map_zero_left := start
            map_one_left := stop
            prop' := ?_ }⟩
  intro t x hx
  change H (U x) t = F x
  rw [bd x hx,← an,h,A.anchor,wall x hx]

end Compact

/-! A lift on a cube fixes all designated faces if at least two distinct
directions are available. The second direction connects the opposite face
to the initial wall. -/
local notation "Q" => (fun n : ℕ => Fin n → I)

def dial206 (a : Fin n) (t : I) (x : Q n) : Q n :=
  fun i => if i = a then t * x i else x i

theorem selectedV7206Dial (a : Fin n) :
    Continuous (fun z : I × Q n => dial206 a z.1 z.2) := by
  apply continuous_pi
  intro i
  by_cases e : i = a
  · simp only [dial206,if_pos e]
    exact continuous_fst.mul ((continuous_apply i).comp continuous_snd)
  simp only [dial206,if_neg e]
  exact (continuous_apply i).comp continuous_snd

theorem selectedV7206Full (a : Fin n) (x : Q n) : dial206 a 1 x = x := by
  funext i
  simp [dial206]

def walls206 (P : Fin n → Prop) (x : Q n) : Prop :=
  ∃ i, P i ∧ (x i = 0 ∨ x i = 1)

theorem selectedV7206Lift {E B : Type} [TopologicalSpace E] [TopologicalSpace B]
    {p : E → B} (c : IsCoveringMap p) (z : E) (P : Fin n → Prop)
    (a b : Fin n) (ha : P a) (hb : P b) (ab : a ≠ b)
    (F : C(Q n,B)) (h : ∀ x, walls206 P x → F x = p z) :
    ∃ U : C(Q n,E), (∀ x, p (U x) = F x) ∧ ∀ x, walls206 P x → U x = z := by
  let H : C(I × Q n,B) := ⟨fun y => F (dial206 a y.1 y.2),
    F.continuous.comp (selectedV7206Dial a)⟩
  let f := ContinuousMap.const (Q n) z
  have init (x) : H (0,x) = p (f x) :=
    h _ ⟨a,ha,Or.inl (by simp [dial206])⟩
  let G := c.liftHomotopy H f init
  let U : C(Q n,E) := ⟨fun x => G (1,x),G.continuous.comp (continuous_const.prodMk continuous_id)⟩
  have l (s x) : p (G (s,x)) = F (dial206 a s x) :=
    congrFun (c.liftHomotopy_lifts H f init) (s,x)
  have u (x) : p (U x) = F x := (l 1 x).trans (congrArg F (selectedV7206Full a x))
  have side (x) (t : ∀ s, walls206 P (dial206 a s x)) : U x = z := by
    refine Eq.trans ?_ (c.liftHomotopy_zero H f init x)
    exact c.const_of_comp (show Continuous (fun s => G (s,x)) from
      G.continuous.comp (continuous_id.prodMk continuous_const))
      (fun s r => ((l s x).trans (h _ (t s))).trans ((l r x).trans (h _ (t r))).symm) 1 0
  refine ⟨U,u,?_⟩
  rintro x ⟨i,hi,xi⟩
  by_cases e : i = a
  · subst i
    have w (t : I) : p (U (dial206 b t x)) = p z :=
      (u _).trans (h _ ⟨a,ha,by simpa only [dial206,if_neg ab] using xi⟩)
    have s := c.const_of_comp (show Continuous (fun t => U (dial206 b t x)) from
      U.continuous.comp ((selectedV7206Dial b).comp (continuous_id.prodMk continuous_const)))
      (fun t r => (w t).trans (w r).symm) 1 0
    rw [selectedV7206Full] at s
    exact s.trans (side _ fun t => ⟨b,hb,Or.inl (by simp [dial206,ab.symm])⟩)
  exact side x fun _ => ⟨i,hi,by simpa only [dial206,if_neg e] using xi⟩

def lid206 (a : Fin n) (x : Q n) : Q n := fun i => if i = a then 1 else x i

theorem selectedV7206Lid (a : Fin n) : Continuous (lid206 a) := by
  apply continuous_pi
  intro i
  by_cases e : i = a
  · simp only [lid206,if_pos e]
    exact continuous_const
  simp only [lid206,if_neg e]
  exact continuous_apply i

def side206 (a : Fin n) (x : Q n) : Prop := x a = 0 ∨ walls206 (· ≠ a) x

theorem selectedV7206Section (a : Fin n) (P : C(Q n,B₆))
    (bd : ∀ x ∈ Cube.boundary (Fin n), P x = p₈) :
    ∃ V : C(Q n,Y₈), (∀ x, V x ∈ D₇ (P x)) ∧ ∀ x, side206 a x → V x = a₇ := by
  let G : C(I × Q n,B₆) := ⟨fun z => P (dial206 a z.1 z.2),
    P.continuous.comp (selectedV7206Dial a)⟩
  have init (x) : a₇ ∈ D₇ (G (0,x)) := by
    change a₇ ∈ D₇ (P (dial206 a 0 x))
    rw [bd _ ⟨a,Or.inl (by simp [dial206])⟩]
    exact selectedV7138Anchor
  obtain ⟨V,m,k⟩ := selectedV7137Relative G (ContinuousMap.const _ a₇) init
  refine ⟨V,fun x => ?_,?_⟩
  · have e : G (1,x) = P x := congrArg P (selectedV7206Full a x)
    rw [← e]
    exact m x
  intro x hx
  apply k x
  intro t
  have e (s) : G (s,x) = p₈ := by
    apply bd (dial206 a s x)
    rcases hx with z|⟨i,hi,p⟩
    · exact ⟨a,Or.inl (by simp [dial206,z])⟩
    exact ⟨i,by simpa only [dial206,if_neg hi] using p⟩
  exact (e t).trans (e 0).symm

theorem selectedV7206Angle (a b c : Fin n) (ab : b ≠ a) (ac : c ≠ a) (bc : b ≠ c)
    (V : C(Q n,Y₈)) (h : ∀ x, V (lid206 a x) ∈ D₇ p₈)
    (wall : ∀ x, side206 a x → V x = a₇) :
    ∃ r : C(Q n,ℝ), (∀ x, V (lid206 a x) = s₇ (E₇ (π₃ (r x))) a₇) ∧
      ∀ x, walls206 (· ≠ a) x → r x = 0 := by
  obtain ⟨i,hi⟩ := (selectedV7137Regular p₈ _ selectedV7138Anchor).2
  let u : C(Q n,Circle) := ⟨fun x => ⟨V (lid206 a x) i / a₇ i,
    mem_sphere_zero_iff_norm.mpr (by
      rw [norm_div,selectedV7137Norm i p₈ _ (h x),
        ← selectedV7137Norm i p₈ _ selectedV7138Anchor,div_self (norm_ne_zero_iff.mpr hi)])⟩,
    Continuous.subtype_mk (((continuous_apply i).comp
      (V.continuous.comp (selectedV7206Lid a))).div_const _) _⟩
  let g : C(Q n,A₁) := ⟨fun x => (E₇).symm (u x),(E₇).symm.continuous.comp u.continuous⟩
  have val (x) : E₇ (g x) = u x := (E₇).apply_symm_apply _
  have z (x) (w : walls206 (· ≠ a) x) : g x = π₃ 0 := by
    apply (E₇).injective
    rw [val,AddCircle.coe_zero,selectedV7138Zero]
    apply Subtype.ext
    change V (lid206 a x) i / a₇ i = 1
    obtain ⟨j,hj,k⟩ := w
    rw [wall _ (.inr ⟨j,hj,by simpa only [lid206,if_neg hj] using k⟩),div_self hi]
  obtain ⟨r,l,e⟩ := selectedV7206Lift (AddCircle.isCoveringMap_coe (1 : ℝ)) 0
    (· ≠ a) b c ab ac bc g z
  refine ⟨r,?_,e⟩
  intro x
  obtain ⟨d,y,_⟩ := selectedV7137Torsor p₈ _ _ selectedV7138Anchor (h x)
  have t : u x = d := by
    apply Subtype.ext
    exact (div_eq_iff hi).mpr (congrFun y i).symm
  rw [l,val,t,y]

theorem selectedV7206Correct (a b c : Fin n) (ab : b ≠ a) (ac : c ≠ a) (bc : b ≠ c)
    (P : C(Q n,B₆)) (bd : ∀ x ∈ Cube.boundary (Fin n), P x = p₈) :
    ∃ U : C(Q n,Z₉), (∀ x, (U x).val.1 = P x) ∧
      ∀ x ∈ Cube.boundary (Fin n), U x = z₉ := by
  obtain ⟨V,m,w⟩ := selectedV7206Section a P bd
  have h (x) : V (lid206 a x) ∈ D₇ p₈ := by
    have e := bd (lid206 a x) ⟨a,Or.inr (by simp [lid206])⟩
    rw [← e]
    exact m _
  obtain ⟨r,l,z⟩ := selectedV7206Angle a b c ab ac bc V h w
  let k := fun x : Q n => E₇ (π₃ ((x a).val * r x))
  have ck : Continuous k := (E₇).continuous.comp
    ((AddCircle.isCoveringMap_coe (1 : ℝ)).continuous.comp
      ((continuous_subtype_val.comp (continuous_apply a)).mul r.continuous))
  have mem (x) : s₇ (k x)⁻¹ (V x) ∈ D₇ (P x) := by
    rw [(selectedV7137Regular _ _ (m x)).1]
    exact ⟨_,rfl⟩
  let U : C(Q n,Z₉) := ⟨fun x => ⟨(P x,s₇ (k x)⁻¹ (V x)),mem x⟩,by
    apply Continuous.subtype_mk
    exact P.continuous.prodMk (continuous_pi fun j =>
      (continuous_subtype_val.comp ck.inv).mul ((continuous_apply j).comp V.continuous))⟩
  refine ⟨U,fun _ => rfl,?_⟩
  intro x hx
  apply Subtype.ext
  refine Prod.ext (bd x hx) ?_
  change s₇ (k x)⁻¹ (V x) = a₇
  by_cases t : x a = 1
  · have e : lid206 a x = x := by
      funext i
      by_cases p : i = a
      · subst i
        simp [lid206,t]
      simp [lid206,p]
    have y := l x
    rw [e] at y
    unfold k
    rw [t,show (1 : I).val = 1 from rfl,one_mul,y,selectedV7137Mul,inv_mul_cancel]
    funext j
    simp [selectedV7137Scale]
  have d : side206 a x := by
    obtain ⟨i,hi⟩ := hx
    by_cases e : i = a
    · subst i
      exact .inl (hi.resolve_right t)
    exact .inr ⟨i,e,hi⟩
  have zero : (x a).val * r x = 0 := by
    rcases d with p|p
    · rw [p,show (0 : I).val = 0 from rfl,zero_mul]
    rw [z x p,mul_zero]
  unfold k
  rw [zero,AddCircle.coe_zero,selectedV7138Zero,inv_one,w x d]
  funext j
  simp [selectedV7137Scale]

theorem selectedV7206Cube (hn : 3 ≤ n) (F : C(Q n,X₀))
    (bd : ∀ x ∈ Cube.boundary (Fin n), F x = o₀) :
    F.HomotopicRel (ContinuousMap.const _ o₀) (Cube.boundary (Fin n)) := by
  let a : Fin n := ⟨0,by omega⟩
  let b : Fin n := ⟨1,by omega⟩
  let c : Fin n := ⟨2,by omega⟩
  have ab : a ≠ b := by intro h; exact Nat.zero_ne_one (congrArg Fin.val h)
  obtain ⟨P,l,m⟩ := selectedV7206Lift selectedV7131Cover p₈ (fun _ => True) a b
    trivial trivial ab F (fun x ⟨i,_,e⟩ => (bd x ⟨i,e⟩).trans selectedV7138Proj.symm)
  obtain ⟨U,e,d⟩ := selectedV7206Correct a b c ab.symm (by intro h; exact (by decide : (2:ℕ) ≠ 0) (congrArg Fin.val h))
    (by intro h; exact (by decide : (1:ℕ) ≠ 2) (congrArg Fin.val h)) P (fun x ⟨i,h⟩ => m x ⟨i,trivial,h⟩)
  apply selectedV7206Compact F _ bd U d
  apply ContinuousMap.ext
  intro x
  exact (congrArg (p₇) (e x)).trans (l x)

theorem selectedV7206Higher (hn : 3 ≤ n) : Subsingleton (HomotopyGroup.Pi n X₀ o₀) := by
  constructor
  intro x y
  induction x using Quotient.inductionOn with
  | _ f =>
    induction y using Quotient.inductionOn with
    | _ g =>
      apply Quotient.sound
      exact (selectedV7206Cube hn f.val f.property).trans
        (selectedV7206Cube hn g.val g.property).symm

/-! Evaluation after the realization unit, in all degrees. The source
uses the usual last two faces of a Kan homotopy. -/

local notation "P₆" => (fun n => SSet.PtSimplex N₂ n point177)
local notation "S₇" => (fun n => SSet.PtSimplex (S₆ N₂) n base177)
local notation "H₆" => (fun n => HomotopyGroup.Pi n X₀ o₀)
local notation "D₈" => selectedV7128Face
local notation "R₈" => selectedV7128Cone

theorem selectedV7206Component : Subsingleton (H₆ 0) := by
  have zero (f : GenLoop (Fin 0) X₀ o₀) : GenLoop.Homotopic f GenLoop.const := by
    obtain ⟨i,q,x,e⟩ := selectedV7143Present (K := N₂) (f (fun _ => 0))
    refine ⟨{ toFun := fun z => R₇ N₂ q (L₇ x (V₅ 0) z.1)
              continuous_toFun := (R₇ N₂ q).continuous.comp
                ((L₇ x (V₅ 0)).continuous.comp continuous_fst)
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro y
      rw [Path.source,e]
      exact congrArg f (Subsingleton.elim _ _)
    · intro y
      rw [Path.target]
      exact selectedV7204Vertex q
    rintro _ _ ⟨i,_⟩
    exact Fin.elim0 i
  constructor
  intro x y
  induction x using Quotient.inductionOn with
  | _ f =>
    induction y using Quotient.inductionOn with
    | _ g =>
      exact Quotient.sound ((zero f).trans (zero g).symm)

def radial206 (d : ℕ) : C(Q d,S₂ d) :=
  match d with
  | 0 => ContinuousMap.const _ (V₅ 0)
  | n+1 =>
    let tail : C(Q (n+1), Q n) := ⟨fun x i => x i.succ,continuous_pi fun i =>
      continuous_apply i.succ⟩
    let f := (radial206 n).comp tail
    ⟨fun x => R₈ (f x) (x 0),by
      apply Continuous.subtype_mk
      change Continuous (fun x : Q (n+1) => (1-(x 0).val) • (V₅ (0 : J (n+1)) : S₂ (n+1)).val +
        (x 0).val • (D₈ (0 : Fin (n+2)) (f x)).val)
      exact (continuous_const.sub (continuous_subtype_val.comp (continuous_apply 0))).smul
        continuous_const |>.add ((continuous_subtype_val.comp (continuous_apply 0)).smul
        (continuous_subtype_val.comp ((D₈ _).continuous.comp f.continuous)))⟩

theorem selectedV7206Radial (n : ℕ) (x : Q (n+1)) (hx : x ∈ Cube.boundary (Fin (n+1))) :
    ∃ (i : Fin (n+2)) (v : S₂ n), radial206 (n+1) x = D₈ i v := by
  rw [radial206]
  change ∃ (i : Fin (n+2)) (v : S₂ n),
    R₈ (radial206 n (fun j => x j.succ)) (x 0) = D₈ i v
  obtain ⟨i,h⟩ := hx
  cases i using Fin.cases with
  | zero =>
    rcases h with h|h
    · refine ⟨Fin.succ (0 : Fin (n+1)),V₅ 0,?_⟩
      rw [h,(selectedV7128Ends _).1,selectedV7128Vertex]
      exact congrArg (fun j : Fin (n+2) => (V₅ j : S₂ (n+1)))
        (Fin.succ_succAbove_zero (0 : Fin (n+1))).symm
    · exact ⟨0,radial206 n (fun j => x j.succ),by rw [h,(selectedV7128Ends _).2]⟩
  | succ i =>
    cases n with
    | zero => exact Fin.elim0 i
    | succ n =>
      obtain ⟨a,v,e⟩ := selectedV7206Radial n (fun j => x j.succ) ⟨i,h⟩
      refine ⟨a.succ,R₈ v (x 0),?_⟩
      rw [e,selectedV7128Natural]

def eval206 (d : ℕ) (v : S₇ d) : H₆ d :=
  match d, v with
  | 0, f => Quotient.mk _ (show GenLoop (Fin 0) X₀ o₀ from
      ⟨(selectedV7128Eval f.map).comp (radial206 0),fun _ ⟨i,_⟩ => Fin.elim0 i⟩)
  | 1, f => selectedV7128One (X := X₀) (x := base177) f
  | 2, f => (val₄ f).toMul
  | n+3, f => Quotient.mk _ (show GenLoop (Fin (n+3)) X₀ o₀ from
      ⟨(selectedV7128Eval f.map).comp (radial206 (n+3)),by
        intro x hx
        obtain ⟨i,v,e⟩ := selectedV7206Radial (n+2) x hx
        rw [ContinuousMap.comp_apply,e]
        exact selectedV7128Boundary f i v⟩)

def real206 (n : ℕ) (f : P₆ n) : H₆ n := eval206 n (selectedV7151Unit f)

def rel206 (n : ℕ) (f g : P₆ n) := Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n))

theorem selectedV7206Reflect (n : ℕ) (f g : P₆ n) :
    real206 n f = real206 n g ↔ rel206 n f g := by
  match n with
  | 0 =>
    have e : f = g := selectedV7124PtExt (selectedV7198Vertex _ _)
    exact iff_of_true ((selectedV7206Component).elim _ _)
      ⟨SSet.PtSimplex.RelStruct.ofEq e _⟩
  | 1 => exact selectedV7129Reflect f g
  | 2 =>
    obtain ⟨a,rfl⟩ := selectedV7124Bijection.2 f
    obtain ⟨b,rfl⟩ := selectedV7124Bijection.2 g
    change (a₀ a).toMul = (a₀ b).toMul ↔ Nonempty (SSet.PtSimplex.RelStruct (selectedV7124Sphere a) (selectedV7124Sphere b) 2)
    rw [selectedV7124Rel]
    constructor
    · intro e
      have w := congrArg (fun z => d₈ (Additive.ofMul z)) e
      change d₈ (a₀ a) = d₈ (a₀ b) at w
      rwa [selectedV7138Retract,selectedV7138Retract] at w
    rintro rfl
    rfl
  | n+3 =>
    have e := (selectedV7124Vanish (n+3) (by omega)).elim f g
    subst g
    exact iff_of_true rfl ⟨SSet.PtSimplex.RelStruct.refl _ _⟩

theorem selectedV7206Surject (n : ℕ) : Function.Surjective (real206 n) := by
  match n with
  | 0 => exact fun _ => ⟨SSet.RelativeMorphism.const,selectedV7206Component.elim _ _⟩
  | 1 =>
    intro y
    obtain ⟨b,rfl⟩ := selectedV7134PiOne.1.2 y
    exact ⟨selectedV7126Loop b,rfl⟩
  | 2 =>
    intro y
    exact ⟨selectedV7124Sphere (d₈ (Additive.ofMul y)),
      congrArg Additive.toMul (selectedV7205Recover (Additive.ofMul y))⟩
  | n+3 => exact fun _ => ⟨SSet.RelativeMorphism.const,
      (selectedV7206Higher (n := n+3) (by omega)).elim _ _⟩

def milnor206 (n : ℕ) : Quot (rel206 n) → H₆ n :=
  Quot.lift (real206 n) fun f g => (selectedV7206Reflect n f g).mpr

theorem selectedV7206Milnor (n : ℕ) : Function.Bijective (milnor206 n) := by
  constructor
  · intro x y
    induction x using Quot.ind with
    | _ f =>
      induction y using Quot.ind with
      | _ g => exact fun e => Quot.sound ((selectedV7206Reflect n f g).mp e)
  intro y
  obtain ⟨f,e⟩ := selectedV7206Surject n y
  exact ⟨Quot.mk _ f,e⟩

theorem selectedV7206Tests (n : ℕ) (y : H₆ n) :
    ∃ r : S₇ n, eval206 n r = y ∧ ∀ s, test176 N₂ r.map s := by
  obtain ⟨f,e⟩ := selectedV7206Surject n y
  refine ⟨selectedV7151Unit f,e,?_⟩
  exact (selectedV7175Strict N₂ _).mp ⟨f.map,rfl,fun g h => selectedV7145Faithful N₂ g f.map h⟩

/-! Vertex changes on a prism. At a constant vertex change this is the
old transport. The edge from 0 to g carries label -g. -/
local notation "D₀" => selectedV7120D
local notation "sig₀" => selectedV7120Sign
local notation "par₀" => selectedV7120Parity

def gauge206 (q : D₂ n) (u : J n → ℤ) : D₂ n := by
  let e := fun i j => if i ≤ j then u i + q.val.1 i j - u j else 0
  let r := fun i j k => a₆ (u i) (q.val.2 i j k)
  refine ⟨(e,r),?_,?_,?_,?_⟩
  · intro i j h
    dsimp only [e]
    split
    · rename_i a
      obtain rfl := le_antisymm a h
      rw [q.property.1 i i le_rfl,add_zero,sub_self]
    · rfl
  · intro i j k h
    dsimp only [r]
    rw [q.property.2.1 i j k h,selectedV7120Act]
    split <;> rfl
  · intro i j k a b
    have z := q.property.2.2.1 i j k a b
    unfold SelectedV7120Triangle at z ⊢
    simp only [e,r,if_pos a,if_pos b,if_pos (le_trans a b),
      (selectedV7120Crossed (u i) _ 0).1]
    omega
  intro i j k l a b c
  have z := congrArg (a₆ (u i)) (q.property.2.2.2 i j k l a b c)
  rw [(selectedV7120Action (u i) 0 _ _).2.2,(selectedV7120Action (u i) 0 _ _).2.2,
    ← (selectedV7120Action (u i) (q.val.1 i j) _ 0).2.1] at z
  dsimp only [SelectedV7120Tetra,r,e]
  rw [if_pos a,← (selectedV7120Action _ (u j) _ 0).2.1,sub_add_cancel]
  exact z

theorem selectedV7206Gauge (q : D₂ n) (u : J n → ℤ) (f : J m →o J n) :
    pull₄ f (gauge206 q u) = gauge206 (pull₄ f q) (fun i => u (f i)) := by
  apply Subtype.ext
  refine Prod.ext ?_ rfl
  funext i j
  by_cases e : i ≤ j
  · change (if f i ≤ f j then u (f i) + q.val.1 (f i) (f j) - u (f j) else 0) =
      (if i ≤ j then u (f i) + q.val.1 (f i) (f j) - u (f j) else 0)
    rw [if_pos e,if_pos (f.monotone e)]
  exact ((pull₄ f (gauge206 q u)).property.1 i j (le_of_not_ge e)).trans
    ((gauge206 (pull₄ f q) (fun i => u (f i))).property.1 i j (le_of_not_ge e)).symm

theorem selectedV7206Constant (q : D₂ n) (g : ℤ) :
    gauge206 q (fun _ => g) = selectedV7125Turn g q := by
  apply Subtype.ext
  refine Prod.ext ?_ rfl
  funext i j
  change (if i ≤ j then g + q.val.1 i j - g else 0) = q.val.1 i j
  split
  · omega
  · rename_i h
    exact (q.property.1 _ _ (le_of_not_ge h)).symm

local notation "v₀" => selectedV7120Vector
local notation "sp₀" => selectedV7120Sphere
local notation "p₀" => selectedV7128Parity

def time206 (g : ℤ) (t : Fin 2) : ℤ := if t = 0 then 0 else -g

def edge206 (g : ℤ) : D₂ 1 := gauge206 (selectedV7124Base 1) (time206 g)

theorem selectedV7206Edge (f : P₆ 1) :
    edge206 (selectedV7124Edge f) = selectedV7124Read f.map := by
  apply selectedV7124EdgeExt
  change (if (0 : Fin 2) ≤ 1 then 0 + 0 - (-selectedV7124Edge f) else 0) = selectedV7124Edge f
  simp

def prism206 (g z : ℤ) (r : J n →o Fin 3) (t : J n →o Fin 2) : D₂ n :=
  gauge206 (pull₄ r (sp₀ z)) (fun i => time206 g (t i))

theorem selectedV7206Prism (g z : ℤ) (r : J n →o Fin 3) (t : J n →o Fin 2)
    (f : J m →o J n) :
    pull₄ f (prism206 g z r t) = prism206 g z (r.comp f) (t.comp f) :=
  selectedV7206Gauge _ _ _

theorem selectedV7206Walls (g z : ℤ) (r : J n →o Fin 3) (t : J n →o Fin 2)
    (h : ¬ Function.Surjective r) :
    prism206 g z r t = pull₄ t (edge206 g) := by
  have e : pull₄ r (sp₀ z) = selectedV7124Base n := by
    apply Subtype.ext
    refine Prod.ext rfl ?_
    funext i j k
    change (if r i < r j ∧ r j < r k then v₀ z else 0) = 0
    apply if_neg
    intro p
    apply h
    intro a
    have x : a = r i ∨ a = r j ∨ a = r k := by omega
    rcases x with x|x|x
    · exact ⟨i,x.symm⟩
    · exact ⟨j,x.symm⟩
    exact ⟨k,x.symm⟩
  rw [prism206,e,edge206,selectedV7206Gauge]
  rfl

theorem selectedV7206Ends (g z : ℤ) (r : J n →o Fin 3) :
    prism206 g z r (OrderHom.const _ 0) = pull₄ r (sp₀ z) ∧
    prism206 g z r (OrderHom.const _ 1) = pull₄ r (sp₀ (sig₀ (par₀ g) z)) := by
  constructor
  · exact selectedV7206Constant (pull₄ r (sp₀ z)) 0
  change gauge206 (pull₄ r (sp₀ z)) (fun _ => -g) = _
  rw [selectedV7206Constant]
  have e : par₀ (-g) = par₀ g := by
    simp only [selectedV7120Parity,decide_eq_decide]
    omega
  rw [← e]
  exact congrArg (pull₄ r) (selectedV7125Monodromy (-g) z)

/-- On any triangular prism with these two end labels and collapsed side
triangles, the three tetrahedron identities force the same answer.
The shared face labels need not be chosen in advance. -/
theorem selectedV7206Rigid (g z w : ℤ) (A B C : D₂ 3)
    (edge : A.val.1 0 1 = g)
    (start : C.val.2 0 1 2 = v₀ z) (stop : A.val.2 1 2 3 = v₀ w)
    (ab : A.val.2 0 2 3 = B.val.2 0 2 3)
    (bc : B.val.2 0 1 3 = C.val.2 0 1 3)
    (a : A.val.2 0 1 2 = 0) (d : A.val.2 0 1 3 = 0)
    (e : B.val.2 0 1 2 = 0) (f : B.val.2 1 2 3 = 0)
    (h : C.val.2 0 2 3 = 0) (k : C.val.2 1 2 3 = 0) :
    w = sig₀ (par₀ g) z := by
  have tet (q : D₂ 3) := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  have zero (i : ℤ) : a₆ i 0 = 0 := by unfold selectedV7120Act; split <;> rfl
  have p := tet A
  have q := tet B
  have r := tet C
  unfold SelectedV7120Tetra at p q r
  rw [edge] at p
  rw [a,d,stop,ab,zero_add,add_zero,selectedV7125KernelAction] at p
  rw [e,f,zero,zero_add,zero_add,bc] at q
  rw [start,h,k,zero,add_zero,zero_add] at r
  have b : z = sig₀ (par₀ g) w := congrArg Prod.snd (r.trans (q.symm.trans p))
  rw [b]
  cases par₀ g <;> simp [selectedV7120Sign]

def parity206 : Bool ≃ H₆ 1 := Equiv.ofBijective p₀ selectedV7134PiOne.1

def act206 (u : H₆ 1) (y : G₀) : G₀ := a₀ (sig₀ (parity206.symm u) (d₈ y))

theorem selectedV7206Sign (b : Bool) (y : G₀) :
    act206 (p₀ b) y = if b then -y else y := by
  have e : parity206.symm (p₀ b) = b := parity206.symm_apply_apply b
  rw [act206,e]
  cases b <;> simp [selectedV7120Sign,selectedV7205Recover]

theorem selectedV7206Product (u v : H₆ 1) (y : G₀) :
    act206 (u * v) y = act206 u (act206 v y) := by
  obtain ⟨a,rfl⟩ := selectedV7134PiOne.1.2 u
  obtain ⟨b,rfl⟩ := selectedV7134PiOne.1.2 v
  rw [← selectedV7128Xor,selectedV7206Sign,selectedV7206Sign,selectedV7206Sign]
  cases a <;> cases b <;> simp

theorem selectedV7206Id (y : G₀) : act206 1 y = y := by
  have h : p₀ false = 1 := by
    have e := selectedV7128Xor false false
    exact mul_left_cancel (e.symm.trans (mul_one _).symm)
  rw [← h,selectedV7206Sign]
  rfl

def action206 : H₆ 1 →* AddAut G₀ where
  toFun u :=
    { toFun := act206 u
      invFun := act206 u⁻¹
      left_inv := fun y => by rw [← selectedV7206Product,inv_mul_cancel,selectedV7206Id]
      right_inv := fun y => by rw [← selectedV7206Product,mul_inv_cancel,selectedV7206Id]
      map_add' := by
        intro x y
        obtain ⟨a,rfl⟩ := selectedV7134PiOne.1.2 u
        cases a <;> simp [selectedV7206Sign,add_comm] }
  map_one' := by ext y; exact selectedV7206Id y
  map_mul' := by intro u v; ext y; exact selectedV7206Product u v y

theorem selectedV7206Transport (f : P₆ 1) (z : ℤ) :
    action206 (real206 1 f) (a₀ z) = a₀ (sig₀ (par₀ (selectedV7124Edge f)) z) := by
  change act206 (selectedV7128One (X := X₀) (x := base177) (selectedV7124Unit f)) (a₀ z) = _
  rw [← selectedV7128Reduce,act206,selectedV7138Retract]
  exact congrArg (fun b => a₀ (sig₀ b z)) (parity206.symm_apply_apply _)

theorem selectedV7206Fixed (y : G₀) :
    (∀ u, action206 u y = y) ↔ y = 0 := by
  constructor
  · intro h
    have t := congrArg d₈ ((selectedV7206Sign true y).symm.trans (h (p₀ true)))
    change d₈ (-y) = d₈ y at t
    rw [map_neg] at t
    exact selectedV7205Kernel y (by omega)
  rintro rfl u
  exact map_zero (action206 u)

/-! The strong 1-categorical locality test of v7.119 cannot hold
for the cotensor frame. It would cancel a map through the ordinary
nerve and force equality of the two sphere labels. -/
open CategoryTheory.Limits
open KUOS.Architecture.QiC60SharedEdgeV7119
open KUOS.Architecture.QiC60SharedEdgeV7113

local notation "Row₀" => selectedV7125Row
local notation "res₀" => selectedV7125Restrict
local notation "Fr₀" => selectedV7125Frame
local notation "eta₀" => selectedV7120Eta

theorem selectedV7206Spine (a b : ℤ) :
    (N₂).spine 2 (sp₀ a) = (N₂).spine 2 (sp₀ b) := by
  apply SSet.Path.ext
  · funext i
    exact selectedV7198Vertex _ _
  funext i
  apply selectedV7124EdgeExt
  rfl

theorem selectedV7206Distinct (a b : ℤ) :
    sp₀ a = sp₀ b ↔ a = b :=
  ⟨fun e => selectedV7120SphereInj e,fun e => congrArg sp₀ e⟩

theorem selectedV7206NotStrict : ¬ SSet.IsStrictSegal N₂ := by
  intro h
  exact zero_ne_one ((selectedV7206Distinct 0 1).mp
    ((h.segal 2).1 (selectedV7206Spine 0 1)))

theorem selectedV7206Collapse {Y : SSet.{0}} [Y.IsStrictSegal] (f : N₂ ⟶ Y) (a b : ℤ) :
    f.app (op ⦋2⦌) (sp₀ a) = f.app (op ⦋2⦌) (sp₀ b) := by
  apply (SSet.IsStrictSegal.segal (X := Y) 2).1
  have nat (z : ℤ) :
      Y.spine 2 (f.app (op ⦋2⦌) (sp₀ z)) = ((N₂).spine 2 (sp₀ z)).map f := by
    apply SSet.Path.ext
    · funext i
      rw [SSet.spine_vertex,SSet.Path.map_vertex,SSet.spine_vertex]
      exact (ConcreteCategory.congr_hom (f.naturality _) _).symm
    funext i
    rw [SSet.spine_arrow,SSet.Path.map_arrow,SSet.spine_arrow]
    exact (ConcreteCategory.congr_hom (f.naturality _) _).symm
  rw [nat,nat,selectedV7206Spine a b]

def insert206 : selectedV7120Bare N₂ ⟶ Fr₀ where
  app i :=
    { app j := TypeCat.ofHom fun x =>
        (prod.snd : SSet.stdSimplex.{0}.obj j.unop ⨯ SSet.stdSimplex.{0}.obj i.unop ⟶ _) ≫
          (SSet.yonedaEquiv (X := N₂) (n := i.unop)).symm x
      naturality := by
        intro j k f
        apply ConcreteCategory.hom_ext
        intro x
        change (prod.snd : SSet.stdSimplex.{0}.obj k.unop ⨯ SSet.stdSimplex.{0}.obj i.unop ⟶ _) ≫ (SSet.yonedaEquiv (X := N₂) (n := i.unop)).symm x =
          prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 _) ≫ prod.snd ≫ (SSet.yonedaEquiv (X := N₂) (n := i.unop)).symm x
        rw [← Category.assoc,prod.map_snd,Category.comp_id] }
  naturality i j f := by
    apply NatTrans.ext
    funext k
    apply ConcreteCategory.hom_ext
    intro x
    have e : (SSet.yonedaEquiv (X := N₂) (n := j.unop)).symm ((N₂).map f x) =
        SSet.stdSimplex.{0}.map f.unop ≫ (SSet.yonedaEquiv (X := N₂) (n := i.unop)).symm x := by
      apply SSet.yonedaEquiv.injective
      rw [selectedV7126Yoneda,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
    change (prod.snd : SSet.stdSimplex.{0}.obj k.unop ⨯ SSet.stdSimplex.{0}.obj j.unop ⟶ _) ≫ (SSet.yonedaEquiv (X := N₂) (n := j.unop)).symm ((N₂).map f x) =
      prod.map (𝟙 _) (SSet.stdSimplex.{0}.map f.unop) ≫ prod.snd ≫ (SSet.yonedaEquiv (X := N₂) (n := i.unop)).symm x
    rw [e,← Category.assoc,← Category.assoc,prod.map_snd]

theorem selectedV7206NoGo : ¬ SelectedV7119Complete Fr₀ := by
  intro h
  obtain ⟨g,e⟩ := (h _ (selectedV7120Tests N₂)).2 insert206
  let i := op ⦋2⦌
  have s := selectedV7206Collapse (eta₀ N₂) 0 1
  have a : ((selectedV7120Unit N₂).app i).app i (sp₀ 0) =
      ((selectedV7120Unit N₂).app i).app i (sp₀ 1) := by
    exact congrArg (fun x => ((selectedV7113Unit (hoFunctor.obj N₂)).app i).app i x) s
  have k : (insert206.app i).app i (sp₀ 0) = (insert206.app i).app i (sp₀ 1) := by
    rw [← e]
    exact congrArg (fun x => (g.app i).app i x) a
  let D : SSet.{0} := Δ[2]
  change (prod.snd : D ⨯ D ⟶ D) ≫ selectedV7124Write (sp₀ 0) =
    prod.snd ≫ selectedV7124Write (sp₀ 1) at k
  have r := congrArg (fun f : D ⨯ D ⟶ N₂ => prod.lift (𝟙 D) (𝟙 D) ≫ f) k
  dsimp only at r
  rw [← Category.assoc,← Category.assoc,prod.lift_snd,Category.id_comp,Category.id_comp] at r
  exact zero_ne_one ((selectedV7206Distinct 0 1).mp (SSet.yonedaEquiv.symm.injective r))

/-! Simplicial homotopies are maps from the pointwise product with Δ[1].
We use finite chains of such homotopies, without quotienting the frame. -/
set_option maxHeartbeats 450000
set_option maxRecDepth 2500
open CategoryTheory.MonoidalCategory
abbrev T₁ : SSet.{0} := Δ[1]
local notation "pair₀" => CategoryTheory.CartesianMonoidalCategory.lift
variable {A B : SSet.{0}}

def step206 (f g : A ⟶ B) : Prop :=
  ∃ h : A ⊗ T₁ ⟶ B, SSet.ι₀ ≫ h = f ∧ SSet.ι₁ ≫ h = g

def chain206 (f g : A ⟶ B) := Relation.ReflTransGen step206 f g

def equiv206 (f : A ⟶ B) : Prop :=
  ∃ g : B ⟶ A, chain206 (f ≫ g) (𝟙 A) ∧ chain206 (g ≫ f) (𝟙 B)

def run206 (h : A ⊗ T₁ ⟶ B) {i : SimplexCategoryᵒᵖ} (t : (T₁).obj i) :
    SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ SSet.stdSimplex.{0}.obj i.unop ⨯ B :=
  prod.lift prod.fst (CategoryTheory.CartesianMonoidalCategory.lift prod.snd (prod.fst ≫ (SSet.yonedaEquiv (X := T₁) (n := i.unop)).symm t) ≫ h)

theorem selectedV7206Run (h : A ⊗ T₁ ⟶ B) {i j : SimplexCategoryᵒᵖ}
    (f : i ⟶ j) (t : (T₁).obj i) :
    run206 h ((T₁).map f t) ≫ prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 B) =
      prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 A) ≫ run206 h t := by
  have e : (SSet.yonedaEquiv (X := T₁) (n := j.unop)).symm ((T₁).map f t) =
      SSet.stdSimplex.{0}.map f.unop ≫ (SSet.yonedaEquiv (X := T₁) (n := i.unop)).symm t := by
    apply SSet.yonedaEquiv.injective
    rw [Equiv.apply_symm_apply]
    rfl
  apply prod.hom_ext
  · unfold run206
    rw [Category.assoc,prod.map_fst,← Category.assoc,prod.lift_fst,Category.assoc,prod.lift_fst,prod.map_fst]
  simp only [run206,Category.assoc,prod.map_snd,prod.lift_snd,Category.comp_id,e]
  rw [← Category.assoc _ _ h]
  have w : prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 A) ≫ pair₀ prod.snd
      ((prod.fst : SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ _) ≫ (SSet.yonedaEquiv (X := T₁) (n := i.unop)).symm t) =
      pair₀ prod.snd (prod.fst ≫ SSet.stdSimplex.{0}.map f.unop ≫ (SSet.yonedaEquiv (X := T₁) (n := i.unop)).symm t) := by
    simp [CategoryTheory.CartesianMonoidalCategory.comp_lift]
  rw [w]

def rowPath206 (h : A ⊗ T₁ ⟶ B) : Row₀ B ⊗ T₁ ⟶ Row₀ A where
  app i := TypeCat.ofHom fun x => run206 h x.2 ≫ x.1
  naturality i j f := by
    apply ConcreteCategory.hom_ext
    intro x
    change run206 h ((T₁).map f x.2) ≫ prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 B) ≫ x.1 =
      prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 A) ≫ run206 h x.2 ≫ x.1
    rw [← Category.assoc,selectedV7206Run,Category.assoc]

theorem selectedV7206Endpoint (h : A ⊗ T₁ ⟶ B) (i : SimplexCategoryᵒᵖ) (v : Fin 2) :
    run206 h (SSet.stdSimplex.objMk (m := i) (OrderHom.const _ v)) =
      prod.map (𝟙 (SSet.stdSimplex.{0}.obj i.unop))
        (CategoryTheory.CartesianMonoidalCategory.lift (𝟙 A) (SSet.const (SSet.stdSimplex.obj₀Equiv.symm v)) ≫ h) := by
  have e : (SSet.yonedaEquiv (X := T₁) (n := i.unop)).symm
      (SSet.stdSimplex.objMk (m := i) (OrderHom.const _ v)) =
      SSet.const (SSet.stdSimplex.obj₀Equiv.symm v) := by
    apply SSet.yonedaEquiv.injective
    rw [Equiv.apply_symm_apply]
    rfl
  apply prod.hom_ext
  · unfold run206
    rw [prod.lift_fst,prod.map_fst,Category.comp_id]
  simp only [run206,prod.lift_snd,prod.map_snd,e]
  rw [← Category.assoc prod.snd,CategoryTheory.CartesianMonoidalCategory.comp_lift,
    Category.comp_id,SSet.comp_const,SSet.comp_const]

theorem selectedV7206Row {f g : A ⟶ B} (p : step206 f g) :
    step206 (res₀ f) (res₀ g) := by
  obtain ⟨h,rfl,rfl⟩ := p
  refine ⟨rowPath206 h,?_,?_⟩
  · apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro u
    exact congrArg (fun a => a ≫ u) (selectedV7206Endpoint h i 0)
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro u
  exact congrArg (fun a => a ≫ u) (selectedV7206Endpoint h i 1)

theorem selectedV7206Chain {f g : A ⟶ B} (p : chain206 f g) :
    chain206 (res₀ f) (res₀ g) := by
  unfold chain206 at *
  induction p with
  | refl => exact .refl
  | tail _ h ih => exact .tail ih (selectedV7206Row h)

theorem selectedV7206Contra {C : SSet.{0}} (f : A ⟶ B) (g : B ⟶ C) :
    res₀ (f ≫ g) = res₀ g ≫ res₀ f := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro u
  change prod.map (𝟙 _) (f ≫ g) ≫ u = prod.map (𝟙 _) f ≫ prod.map (𝟙 _) g ≫ u
  rw [← Category.assoc,prod.map_map,Category.id_comp]

theorem selectedV7206Identity (A : SSet.{0}) : res₀ (𝟙 A) = 𝟙 _ := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro u
  change prod.map (𝟙 _) (𝟙 A) ≫ u = u
  rw [prod.map_id_id,Category.id_comp]

theorem selectedV7206Cotensor (f : A ⟶ B) (e : equiv206 f) : equiv206 (res₀ f) := by
  obtain ⟨g,a,b⟩ := e
  refine ⟨res₀ g,?_,?_⟩
  · rw [← selectedV7206Contra,← selectedV7206Identity]
    exact selectedV7206Chain b
  rw [← selectedV7206Contra,← selectedV7206Identity]
  exact selectedV7206Chain a

/-- A simplex is in the spine iff its vertices lie in an interval of
length at most one. Degenerate simplices are retained. -/
local notation "idx" => SSet.stdSimplex.asOrderHom
def spine206 (n : ℕ) : (Δ[n] : SSet.{0}).Subcomplex where
  obj _ := {x | ∀ a b, (idx x a).val ≤ (idx x b).val + 1}
  map f _ h := fun a b => h (f.unop.toOrderHom a) (f.unop.toOrderHom b)

abbrev Sp₆ (n : ℕ) := (spine206 n).toSSet

def cut206 {i : SimplexCategoryᵒᵖ} (k : ℕ) (x : (Δ[n] : SSet.{0}).obj i)
    (t : (T₁).obj i) : (Δ[n] : SSet.{0}).obj i :=
  SSet.stdSimplex.objMk ⟨fun a => ⟨min (idx x a).val (k + (idx t a).val),
    lt_of_le_of_lt (min_le_left _ _) (idx x a).isLt⟩,
    fun a b e => show min (idx x a).val (k + (idx t a).val) ≤
      min (idx x b).val (k + (idx t b).val) from
      min_le_min (idx x |>.monotone e) (Nat.add_le_add_left (idx t |>.monotone e) k)⟩

theorem selectedV7206Cut {i : SimplexCategoryᵒᵖ} (k : ℕ)
    (x : (Sp₆ n).obj i) (t : (T₁).obj i) :
    cut206 k x.val t ∈ (spine206 n).obj i := by
  intro a b
  have h := x.property a b
  have s := (idx t a).isLt
  change min (idx x.val a).val (k + (idx t a).val) ≤
    min (idx x.val b).val (k + (idx t b).val) + 1
  omega

def trim206 (n k : ℕ) : (Δ[n] : SSet.{0}) ⟶ Δ[n] where
  app i := TypeCat.ofHom fun x => cut206 k x (SSet.stdSimplex.objMk (OrderHom.const _ 0))
  naturality _ _ _ := by rfl

def sweep206 (n k : ℕ) : (Δ[n] : SSet.{0}) ⊗ T₁ ⟶ Δ[n] where
  app i := TypeCat.ofHom fun x => cut206 k x.1 x.2
  naturality _ _ _ := by rfl

def trimSp206 (n k : ℕ) : Sp₆ n ⟶ Sp₆ n where
  app i := TypeCat.ofHom fun x => ⟨(trim206 n k).app i x.val,
    selectedV7206Cut k x (SSet.stdSimplex.objMk (OrderHom.const _ 0))⟩
  naturality _ _ _ := by rfl

def sweepSp206 (n k : ℕ) : Sp₆ n ⊗ T₁ ⟶ Sp₆ n where
  app i := TypeCat.ofHom fun x => ⟨cut206 k x.1.val x.2,selectedV7206Cut k x.1 x.2⟩
  naturality _ _ _ := by rfl

theorem selectedV7206Steps (n k : ℕ) :
    chain206 (trim206 n 0) (trim206 n k) ∧ chain206 (trimSp206 n 0) (trimSp206 n k) := by
  unfold chain206
  induction k with
  | zero => exact ⟨.refl,.refl⟩
  | succ k h =>
    exact ⟨h.1.tail ⟨sweep206 n k,rfl,rfl⟩,h.2.tail ⟨sweepSp206 n k,rfl,rfl⟩⟩

theorem selectedV7206Trim (n : ℕ) :
    trim206 n n = 𝟙 _ ∧ trim206 n 0 = SSet.const (SSet.stdSimplex.obj₀Equiv.symm 0) := by
  constructor
  · apply NatTrans.ext
    funext i
    obtain ⟨⟨d⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro x
    apply DFunLike.ext
    intro j
    apply Fin.ext
    change min (idx x j).val (n+0) = (idx x j).val
    exact min_eq_left (Nat.le_of_lt_succ (idx x j).isLt)
  apply NatTrans.ext
  funext i
  obtain ⟨⟨d⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  apply DFunLike.ext
  intro j
  apply Fin.ext
  change min (idx x j).val (0+0) = 0
  simp

def start206 (n : ℕ) : (Sp₆ n) _⦋0⦌ :=
  ⟨SSet.stdSimplex.obj₀Equiv.symm 0,fun _ _ => Nat.zero_le _⟩

theorem selectedV7206SpineEquiv (n : ℕ) : equiv206 (spine206 n).ι := by
  have r (k : ℕ) : trimSp206 n k ≫ (spine206 n).ι =
      (spine206 n).ι ≫ trim206 n k := rfl
  obtain ⟨a,b⟩ := selectedV7206Steps n n
  obtain ⟨u,v⟩ := selectedV7206Trim n
  have e : trimSp206 n n = 𝟙 _ := by
    apply (cancel_mono (spine206 n).ι).mp
    rw [r,u,Category.comp_id,Category.id_comp]
  have d : trimSp206 n 0 = SSet.const (start206 n) := by
    apply (cancel_mono (spine206 n).ι).mp
    rw [r,v,SSet.comp_const,SSet.const_comp]
    rfl
  refine ⟨SSet.const (start206 n),?_,?_⟩
  · rw [SSet.comp_const,← d,← e]
    exact b
  rw [SSet.const_comp]
  rw [u,v] at a
  exact a

theorem selectedV7206Segal (n : ℕ) :
    equiv206 (res₀ (spine206 n).ι) :=
  selectedV7206Cotensor _ (selectedV7206SpineEquiv n)

theorem selectedV7206Rezk (f : (Δ[1] : SSet.{0}) ⟶ Δ[0]) :
    equiv206 (res₀ f) := by
  apply selectedV7206Cotensor
  refine ⟨SSet.const (SSet.stdSimplex.obj₀Equiv.symm 0),?_,?_⟩
  · rw [SSet.comp_const,← (selectedV7206Trim 1).2,← (selectedV7206Trim 1).1]
    exact (selectedV7206Steps 1 1).1
  rw [selectedV7126Point _ (SSet.const (SSet.stdSimplex.obj₀Equiv.symm 0) ≫ f) (𝟙 _)]
  exact Relation.ReflTransGen.refl

/-- The walking isomorphism has one arrow between any two objects.
An n-simplex is exactly a word of n+1 objects, with no order constraint. -/
def walking206 : SSet.{0} where
  obj i := J i.unop.len → Bool
  map f := TypeCat.ofHom (fun x j => x (f.unop.toOrderHom j))
  map_id _ := rfl
  map_comp _ _ := rfl

def forget206 : walking206 ⟶ Δ[0] :=
  SSet.const (SSet.stdSimplex.obj₀Equiv.symm 0)

def switch206 : walking206 ⊗ T₁ ⟶ walking206 where
  app i := TypeCat.ofHom fun x j => if idx x.2 j = 0 then false else x.1 j
  naturality _ _ _ := by rfl

theorem selectedV7206Complete : equiv206 (res₀ forget206) := by
  apply selectedV7206Cotensor
  let v : walking206 _⦋0⦌ := fun _ => false
  refine ⟨SSet.const v,?_,?_⟩
  · rw [SSet.comp_const]
    exact Relation.ReflTransGen.single (show step206 (SSet.const v) (𝟙 walking206) from
      ⟨switch206,rfl,rfl⟩)
  rw [selectedV7126Point _ (SSet.const v ≫ forget206) (𝟙 _)]
  exact Relation.ReflTransGen.refl

theorem selectedV7206Frame :
    (∀ n, equiv206 (res₀ (spine206 n).ι)) ∧ equiv206 (res₀ forget206) ∧
      ¬ SelectedV7119Complete Fr₀ :=
  ⟨selectedV7206Segal,selectedV7206Complete,selectedV7206NoGo⟩

/-- Compatibility with the last-index Kan multiplication in each positive degree. -/
theorem selectedV7206Mul (n : ℕ) (f g k : P₆ (n+1))
    (p : SSet.PtSimplex.MulStruct f g k (Fin.last n)) :
    real206 (n+1) k = real206 (n+1) f * real206 (n+1) g := by
  match n with
  | 0 => exact selectedV7128MulOne (X := X₀) (x := base177) _ _ _ (selectedV7124UnitMul p)
  | 1 => exact congrArg Additive.toMul (selectedV7128MulTwo (X := X₀) (x := base177) _ _ _ (selectedV7124UnitMul p))
  | n+2 => exact (selectedV7206Higher (n := n+3) (by omega)).elim _ _

/-- A single cylinder on the whole nerve. Its vertex track is the
specified edge, not just some edge of the same parity. -/
def cylinder206 (g : ℤ) : N₂ ⊗ T₁ ⟶ N₂ where
  app i := TypeCat.ofHom fun x => gauge206 x.1 (fun j => time206 g (idx x.2 j))
  naturality i j f := by
    apply ConcreteCategory.hom_ext
    intro x
    exact (selectedV7206Gauge x.1 (fun a => time206 g (idx x.2 a)) f.unop.toOrderHom).symm

theorem selectedV7206Cylinder (g : ℤ) :
    SSet.ι₀ ≫ cylinder206 g = 𝟙 N₂ ∧
      SSet.ι₁ ≫ cylinder206 g = selectedV7125Transport (-g) := by
  constructor
  · apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    exact selectedV7206Constant q 0
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro q
  exact selectedV7206Constant q (-g)

theorem selectedV7206Track (f : P₆ 1) :
    (cylinder206 (selectedV7124Edge f)).app (op ⦋1⦌)
      (selectedV7124Base 1,SSet.stdSimplex.objMk (OrderHom.id : Fin 2 →o Fin 2)) =
      selectedV7124Read f.map := selectedV7206Edge f

/-! Removing the signed sphere identified by comparison yields an actual
closed input. All panels descend, without choosing a preferred reading. -/
open KUOS.Architecture.QiC60KanV7171
open KUOS.Architecture.QiC60KanV7197
open KUOS.Architecture.QiC60KanV7192
open KUOS.Architecture.QiC60KanV7182
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV135 (Link)
open KUOS.Architecture.MandalaInclusionV1

def remainder206 (γ : Γ₈) := γ.trans (w₀ (d₈ (C₉ γ))).symm

theorem selectedV7206Remainder (γ : Γ₈) :
    SelectedV7139Closed (remainder206 γ) := by
  apply (selectedV7139Kernel _ _ (selectedV7159Read (remainder206 γ))).mp
  rw [remainder206,selectedV7159Add,selectedV7173Reverse,selectedV7171Sphere,
    selectedV7205Recover,add_neg_cancel,map_zero]

theorem selectedV7206Panels (γ : Γ₈) :
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 (remainder206 γ).symm v ∧ track172 (sq172 (remainder206 γ)).symm w ∧
      good178 B ∧ ∀ x : T₈,
        (∀ a b : fibre182 B Set.univ x, ∃ g ∈ group182 B Set.univ x, g a = b) ∧
        ∀ p : Panels (fun _ => fibre182 B Set.univ x),
          ∃! u : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) u =
            (fun f c i => read182 B Set.univ x (p f c i)) :=
  selectedV7205Panels _ (selectedV7206Remainder γ)

/-! Extension on a horn times a simplex, relative to its boundary.
First trivialize the crossed-module labels by vertex and edge data.
No injectivity of the spine map is used here. -/
local notation "P₂" => (ℤ × ℤ)

theorem selectedV7206Linear (g : ℤ) (a b : P₂) :
    a₆ g (a-b) = a₆ g a - a₆ g b := by
  unfold selectedV7120Act
  split <;> rfl

theorem selectedV7206Even (g : ℤ) (a b : P₂) :
    a₆ (g + D₀ a) b = a₆ g b := by
  rw [(selectedV7120Action g (D₀ a) b 0).2.1,(selectedV7120Crossed g a b).2]
  congr 1
  abel

theorem selectedV7206Undo (g : ℤ) (a : P₂) :
    a₆ g (a₆ (-g) a) = a := by
  rw [← (selectedV7120Action g (-g) a 0).2.1,add_neg_cancel]
  exact (selectedV7120Action 0 0 a 0).1

theorem selectedV7206BoundarySum (a b c : P₂) :
    D₀ (a+b-c) = D₀ a + D₀ b - D₀ c := by
  rw [map_sub,map_add]

def flat206 (b : J n → J n → P₂) (z : ∀ i, b i i = 0) : D₂ n := by
  let e := fun i j => if i ≤ j then D₀ (b i j) else 0
  let t := fun i j k => if i ≤ j ∧ j ≤ k then b i j + b j k - b i k else 0
  refine ⟨(e,t),?_,?_,?_,?_⟩
  · intro i j h
    dsimp only [e]
    split
    · rename_i g
      rw [le_antisymm h g,z,map_zero]
    · rfl
  · intro i j k h
    dsimp only [t]
    split
    · rename_i g
      rcases h with p|p
      · rw [le_antisymm p g.1,z,zero_add,sub_self]
      rw [le_antisymm p g.2,z,add_zero,sub_self]
    · rfl
  · intro i j k a c
    simp only [SelectedV7120Triangle,e,t,if_pos a,if_pos c,if_pos (le_trans a c),
      if_pos (And.intro a c),selectedV7206BoundarySum]
    abel
  intro i j k l a c d
  simp only [SelectedV7120Tetra,e,t,if_pos a,if_pos (And.intro a c),
    if_pos (And.intro (le_trans a c) d),if_pos (And.intro c d),
    if_pos (And.intro a (le_trans c d)),(selectedV7120Crossed 0 _ _).2]
  abel

theorem selectedV7206Flat (b : J n → J n → P₂) (z : ∀ i, b i i = 0)
    (f : J m →o J n) :
    pull₄ f (flat206 b z) = flat206 (fun i j => b (f i) (f j)) (fun i => z (f i)) := by
  let q := pull₄ f (flat206 b z)
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    by_cases a : i ≤ j
    · change (if f i ≤ f j then D₀ (b (f i) (f j)) else 0) =
        (if i ≤ j then D₀ (b (f i) (f j)) else 0)
      rw [if_pos a,if_pos (f.monotone a)]
    change q.val.1 i j = if i ≤ j then D₀ (b (f i) (f j)) else 0
    rw [if_neg a,q.property.1 i j (le_of_not_ge a)]
  funext i j k
  by_cases a : i ≤ j ∧ j ≤ k
  · let t := b (f i) (f j) + b (f j) (f k) - b (f i) (f k)
    change (if f i ≤ f j ∧ f j ≤ f k then t else 0) =
      (if i ≤ j ∧ j ≤ k then t else 0)
    rw [if_pos a,if_pos (And.intro (f.monotone a.1) (f.monotone a.2))]
  have h : j ≤ i ∨ k ≤ j := or_iff_not_imp_left.mpr fun l => le_of_not_ge (fun r => a ⟨le_of_not_ge l,r⟩)
  change q.val.2 i j k = if i ≤ j ∧ j ≤ k then b (f i) (f j) + b (f j) (f k) - b (f i) (f k) else 0
  rw [if_neg a,q.property.2.1 i j k h]

section
variable {V : Type} (e : V → V → ℤ) (r : V → V → V → P₂)
def gap206 (u : V → ℤ) (f g : V → V) (x y : V) : P₂ :=
  a₆ (-u x) (r (f x) (f y) (g y) - r (f x) (g x) (g y))

local notation "Tri₆" => SelectedV7120Triangle
local notation "Tet₆" => SelectedV7120Tetra

theorem selectedV7206PrismEdge (f g : V → V) (u v : V → ℤ)
    (b c : V → V → P₂) (x y : V)
    (p : e (f x) (g x) = u x - v x) (q : e (f y) (g y) = u y - v y)
    (h : b x y = c x y + gap206 r u f g x y)
    (s : Tri₆ (e (f x) (f y)) (e (f y) (g y)) (e (f x) (g y)) (r (f x) (f y) (g y)))
    (t : Tri₆ (e (f x) (g x)) (e (g x) (g y)) (e (f x) (g y)) (r (f x) (g x) (g y))) :
    (e (f x) (f y) = u x - u y + D₀ (b x y)) ↔
    (e (g x) (g y) = v x - v y + D₀ (c x y)) := by
  unfold SelectedV7120Triangle at s t
  rw [h,gap206,map_add,(selectedV7120Crossed _ _ 0).1,map_sub]
  omega

theorem selectedV7206PrismFace (f g : V → V) (u v : V → ℤ)
    (b c : V → V → P₂) (x y z : V)
    (p : e (f x) (g x) = u x - v x)
    (q : e (f x) (f y) = u x - u y + D₀ (b x y))
    (h : ∀ i j, b i j = c i j + gap206 r u f g i j)
    (s : Tet₆ (e (f x) (f y)) (r (f x) (f y) (f z)) (r (f x) (f z) (g z))
      (r (f y) (f z) (g z)) (r (f x) (f y) (g z)))
    (t : Tet₆ (e (f x) (f y)) (r (f x) (f y) (g y)) (r (f x) (g y) (g z))
      (r (f y) (g y) (g z)) (r (f x) (f y) (g z)))
    (w : Tet₆ (e (f x) (g x)) (r (f x) (g x) (g y)) (r (f x) (g y) (g z))
      (r (g x) (g y) (g z)) (r (f x) (g x) (g z))) :
    (a₆ (-u x) (r (f x) (f y) (f z)) = b x y + b y z - b x z) ↔
    (a₆ (-v x) (r (g x) (g y) (g z)) = c x y + c y z - c x z) := by
  unfold SelectedV7120Tetra at s t w
  have L := congrArg (a₆ (-u x)) s
  have M := congrArg (a₆ (-u x)) t
  have N := congrArg (a₆ (-u x)) w
  have mul (i : ℤ) (a d : P₂) := (selectedV7120Action i 0 a d).2.2
  have comp (i j : ℤ) (a : P₂) := (selectedV7120Action i j a 0).2.1
  simp only [mul,← comp,q,p,show -u x + (u x - v x) = -v x by omega,
    show -u x + (u x - u y) = -u y by omega,
    selectedV7206Even] at L M N
  simp only [h,gap206,selectedV7206Linear]
  constructor
  · intro H
    linear_combination (norm := abel) H - L + M - N
  intro H
  linear_combination (norm := abel) L - M + N + H
end

section
variable {V W : Type} [PartialOrder V] (U : W → Set V)
structure Table206 where
  e : V → V → ℤ
  r : V → V → V → P₂
  tri : ∀ i x y z, x ∈ U i → y ∈ U i → z ∈ U i → x ≤ y → y ≤ z →
    SelectedV7120Triangle (e x y) (e y z) (e x z) (r x y z)
  tet : ∀ i x y z w, x ∈ U i → y ∈ U i → z ∈ U i → w ∈ U i → x ≤ y → y ≤ z → z ≤ w →
    SelectedV7120Tetra (e x y) (r x y z) (r x z w) (r y z w) (r x y w)
  diag : ∀ x, r x x x = 0
  base : ∀ x, e x x = 0

variable {U} (T : Table206 U) (f g : V →o V)

def primitive206 (u : V → ℤ) (b : V → V → P₂) : Prop :=
  (∀ i x y, x ∈ U i → y ∈ U i → x ≤ y →
    T.e (f x) (f y) = u x - u y + D₀ (b x y)) ∧
  ∀ i x y z, x ∈ U i → y ∈ U i → z ∈ U i → x ≤ y → y ≤ z →
    a₆ (-u x) (T.r (f x) (f y) (f z)) = b x y + b y z - b x z

def exact206 : Prop := ∃ u b, primitive206 T f u b

theorem selectedV7206Slide (le : ∀ x, f x ≤ g x)
    (vis : ∀ i, ∃ j, ∀ x ∈ U i, f x ∈ U j ∧ g x ∈ U j) :
    exact206 T f ↔ exact206 T g := by
  have both (u v : V → ℤ) (b c : V → V → P₂)
      (p : ∀ x, T.e (f x) (g x) = u x - v x)
      (h : ∀ x y, b x y = c x y + gap206 T.r u f g x y) :
      primitive206 T f u b ↔ primitive206 T g v c := by
    have edge (i : W) (x y : V) (a : x ∈ U i) (d : y ∈ U i) (l : x ≤ y) :
        (T.e (f x) (f y) = u x - u y + D₀ (b x y)) ↔
        (T.e (g x) (g y) = v x - v y + D₀ (c x y)) := by
      obtain ⟨j,jv⟩ := vis i
      obtain ⟨A,B⟩ := jv x a
      obtain ⟨C,D⟩ := jv y d
      exact selectedV7206PrismEdge T.e T.r f g u v b c x y (p x) (p y) (h x y)
        (T.tri j _ _ _ A C D (f.monotone l) (le y))
        (T.tri j _ _ _ A B D (le x) (g.monotone l))
    have face (i : W) (x y z : V) (a : x ∈ U i) (d : y ∈ U i) (k : z ∈ U i)
        (l : x ≤ y) (m : y ≤ z) (q : T.e (f x) (f y) = u x - u y + D₀ (b x y)) :
        (a₆ (-u x) (T.r (f x) (f y) (f z)) = b x y + b y z - b x z) ↔
        (a₆ (-v x) (T.r (g x) (g y) (g z)) = c x y + c y z - c x z) := by
      obtain ⟨j,jv⟩ := vis i
      obtain ⟨A,B⟩ := jv x a
      obtain ⟨C,D⟩ := jv y d
      obtain ⟨E,F⟩ := jv z k
      exact selectedV7206PrismFace T.e T.r f g u v b c x y z (p x) q h
        (T.tet j _ _ _ _ A C E F (f.monotone l) (f.monotone m) (le z))
        (T.tet j _ _ _ _ A C D F (f.monotone l) (le y) (g.monotone m))
        (T.tet j _ _ _ _ A B D F (le x) (g.monotone l) (g.monotone m))
    constructor
    · intro r
      exact ⟨fun i x y a d l => (edge i x y a d l).mp (r.1 i x y a d l),
        fun i x y z a d k l m => (face i x y z a d k l m (r.1 i x y a d l)).mp
          (r.2 i x y z a d k l m)⟩
    intro r
    have t := fun i x y a d l => (edge i x y a d l).mpr (r.1 i x y a d l)
    exact ⟨t,fun i x y z a d k l m => (face i x y z a d k l m (t i x y a d l)).mpr
      (r.2 i x y z a d k l m)⟩
  constructor
  · rintro ⟨u,b,h⟩
    let v := fun x => u x - T.e (f x) (g x)
    let c := fun x y => b x y - gap206 T.r u f g x y
    exact ⟨v,c,(both u v b c (fun x => by dsimp [v]; omega)
      (fun x y => (sub_add_cancel _ _).symm)).mp h⟩
  rintro ⟨v,c,h⟩
  let u := fun x => T.e (f x) (g x) + v x
  let b := fun x y => c x y + gap206 T.r u f g x y
  exact ⟨u,b,(both u v b c (fun x => (add_sub_cancel_right _ _).symm)
    (fun _ _ => rfl)).mpr h⟩
end

abbrev V206 (m n : ℕ) := J m × J n
abbrev W206 (p : J m) (n : ℕ) := {j : J m // j ≠ p} ⊕ J n

def window206 (p : J m) (n : ℕ) : W206 p n → Set (V206 m n)
  := Sum.elim (fun i => {x | x.1 ≠ i.val}) (fun j => {x | x.2 ≠ j})

theorem selectedV7206Windows (p : J (m+1)) (T : Table206 (window206 p n)) :
    exact206 T (OrderHom.id : V206 (m+1) n →o V206 (m+1) n) := by
  let O := V206 (m+1) n
  let f : O →o O := ⟨fun x => (min x.1 p,x.2),
    fun _ _ l => ⟨min_le_min l.1 le_rfl,l.2⟩⟩
  let g : O →o O := ⟨fun x => (p,x.2),fun _ _ l => ⟨le_rfl,l.2⟩⟩
  let k : O →o O := OrderHom.const _ (p,0)
  have keep (i : W206 p n) (x : O) (a : x ∈ window206 p n i) :
      f x ∈ window206 p n i ∧ g x ∈ window206 p n i := by
    cases i with
    | inl i =>
      change x.1 ≠ i.val at a
      change min x.1 p ≠ i.val ∧ p ≠ i.val
      constructor
      · rcases le_total x.1 p with h | h
        · rwa [min_eq_left h]
        rw [min_eq_right h]
        exact Ne.symm i.property
      exact Ne.symm i.property
    | inr j => exact ⟨a,a⟩
  apply (selectedV7206Slide T f OrderHom.id (fun _ => ⟨min_le_left _ _,le_rfl⟩)
    (fun i => ⟨i,fun x h => ⟨(keep i x h).1,h⟩⟩)).mp
  apply (selectedV7206Slide T f g (fun _ => ⟨min_le_right _ _,le_rfl⟩)
    (fun i => ⟨i,keep i⟩)).mpr
  obtain ⟨j,hj⟩ := exists_ne p
  apply (selectedV7206Slide T k g (fun _ => ⟨le_rfl,Fin.zero_le _⟩)
    (fun _ => ⟨.inl ⟨j,hj⟩,fun _ _ => ⟨Ne.symm hj,Ne.symm hj⟩⟩)).mp
  refine ⟨fun _ => 0,fun _ _ => 0,?_,?_⟩
  · intro i x y _ _ _
    change T.e (p,0) (p,0) = _
    rw [T.base,map_zero,sub_zero,add_zero]
  intro i x y z _ _ _ _ _
  change a₆ (-0) (T.r (p,0) (p,0) (p,0)) = _
  rw [T.diag,neg_zero,zero_add,sub_zero]
  rfl

abbrev box206 (p : J m) (n : ℕ) :=
  (SSet.horn.{0} m p).unionProd (SSet.boundary n)
abbrev grid206 (m n : ℕ) : SSet.{0} := Δ[m] ⊗ Δ[n]

def coord206 {i : SimplexCategoryᵒᵖ} (x : (grid206 m n).obj i) :
    J i.unop.len →o V206 m n :=
  ⟨fun a => (idx x.1 a,idx x.2 a),fun _ _ h => ⟨(idx x.1).monotone h,(idx x.2).monotone h⟩⟩

section
variable {p : J m}
abbrev Box₆ (p : J m) (n : ℕ) := (box206 p n).toSSet

theorem selectedV7206Visible {i : SimplexCategoryᵒᵖ} (x : (grid206 m n).obj i) :
    x ∈ (box206 p n).obj i ↔ ∃ k, ∀ a, coord206 x a ∈ window206 p n k := by
  rw [box206,SSet.Subcomplex.mem_unionProd_iff,mem_horn_iff]
  constructor
  · rintro (b|h)
    · change ¬ Function.Surjective (idx x.2) at b
      obtain ⟨j,hj⟩ := not_forall.mp b
      exact ⟨.inr j,fun a e => hj ⟨a,e⟩⟩
    rw [ne_eq,Set.eq_univ_iff_forall] at h
    obtain ⟨j,hj⟩ := not_forall.mp h
    exact ⟨.inl ⟨j,fun e => hj (.inr e)⟩,fun a e => hj (.inl ⟨a,e⟩)⟩
  rintro ⟨k,h⟩
  cases k with
  | inl j =>
    right
    intro e
    rcases Set.eq_univ_iff_forall.mp e j.val with ⟨a,t⟩|t
    · exact h a t
    exact j.property t
  | inr j =>
    left
    intro s
    obtain ⟨a,t⟩ := s j
    exact h a t

def seen206 (p : J m) (a b c d : V206 m n) : Prop :=
  ∃ k, a ∈ window206 p n k ∧ b ∈ window206 p n k ∧ c ∈ window206 p n k ∧ d ∈ window206 p n k

def four206 (a b c d : V206 m n) (i : a ≤ b) (j : b ≤ c) (k : c ≤ d)
    (h : seen206 p a b c d) : (Box₆ p n) _⦋3⦌ := by
  refine ⟨(SSet.stdSimplex.objMk (selectedV7123Tuple a.1 b.1 c.1 d.1 i.1 j.1 k.1),
    SSet.stdSimplex.objMk (selectedV7123Tuple a.2 b.2 c.2 d.2 i.2 j.2 k.2)),?_⟩
  obtain ⟨z,A,B,C,D⟩ := h
  apply (selectedV7206Visible _).mpr
  refine ⟨z,?_⟩
  intro t
  fin_cases t
  · exact A
  · exact B
  · exact C
  exact D

theorem selectedV7206Seen (x : (Box₆ p n) _⦋d⦌) (a b c l : J d) :
    seen206 p (coord206 x.val a) (coord206 x.val b) (coord206 x.val c) (coord206 x.val l) := by
  obtain ⟨i,h⟩ := (selectedV7206Visible x.val).mp x.property
  exact ⟨i,h a,h b,h c,h l⟩

variable (phi : (Box₆ p n) ⟶ N₂)

def raw206 (a b c d : V206 m n) (i : a ≤ b) (j : b ≤ c) (k : c ≤ d)
    (h : seen206 p a b c d) : D₂ 3 :=
  phi.app _ (four206 a b c d i j k h)

def line206 (a b : V206 m n) : ℤ :=
  if h : a ≤ b ∧ seen206 p a b b b then
    (raw206 phi a b b b h.1 le_rfl le_rfl h.2).val.1 0 1 else 0

def tile206 (a b c : V206 m n) : P₂ :=
  if h : a ≤ b ∧ b ≤ c ∧ seen206 p a b c c then
    (raw206 phi a b c c h.1 h.2.1 le_rfl h.2.2).val.2 0 1 2 else 0

theorem selectedV7206Read (x : (Box₆ p n) _⦋d⦌) (a b c l : J d) (i : a ≤ b) (j : b ≤ c) (k : c ≤ l) :
    raw206 phi _ _ _ _ ((coord206 x.val).monotone i) ((coord206 x.val).monotone j)
      ((coord206 x.val).monotone k) (selectedV7206Seen x a b c l) =
      pull₄ (selectedV7123Tuple a b c l i j k) (phi.app _ x) := by
  let f : ⦋3⦌ ⟶ ⦋d⦌ := SimplexCategory.Hom.mk (selectedV7123Tuple a b c l i j k)
  have h : four206 _ _ _ _ ((coord206 x.val).monotone i) ((coord206 x.val).monotone j)
      ((coord206 x.val).monotone k) (selectedV7206Seen x a b c l) =
      ((Box₆ p n)).map f.op x := by
    apply Subtype.ext
    apply Prod.ext <;> apply SSet.stdSimplex.objEquiv.injective <;> ext t <;> fin_cases t <;> rfl
  unfold raw206
  rw [h]
  exact ConcreteCategory.congr_hom (phi.naturality f.op) x

theorem selectedV7206Line (x : (Box₆ p n) _⦋d⦌) (a b : J d) (i : a ≤ b) :
    line206 phi (coord206 x.val a) (coord206 x.val b) = (phi.app _ x).val.1 a b := by
  rw [line206,dif_pos ⟨(coord206 x.val).monotone i,selectedV7206Seen x a b b b⟩,
    selectedV7206Read phi x a b b b i le_rfl le_rfl]
  rfl

theorem selectedV7206Tile (x : (Box₆ p n) _⦋d⦌) (a b c : J d) (i : a ≤ b) (j : b ≤ c) :
    tile206 phi (coord206 x.val a) (coord206 x.val b) (coord206 x.val c) =
      (phi.app _ x).val.2 a b c := by
  rw [tile206,dif_pos ⟨(coord206 x.val).monotone i,(coord206 x.val).monotone j,
    selectedV7206Seen x a b c c⟩,selectedV7206Read phi x a b c c i j le_rfl]
  rfl

theorem selectedV7206Patch (a b c d : V206 m n) (i : a ≤ b) (j : b ≤ c) (k : c ≤ d)
    (h : seen206 p a b c d) :
    let e := line206 phi
    let r := tile206 phi
    SelectedV7120Triangle (e a b) (e b c) (e a c) (r a b c) ∧
      SelectedV7120Tetra (e a b) (r a b c) (r a c d) (r b c d) (r a b d) := by
  let x := four206 a b c d i j k h
  let y := phi.app _ x
  have q := y.property.2.2.1 0 1 2 (by decide) (by decide)
  have z := y.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  unfold y at q z
  rw [← selectedV7206Line phi x 0 1 (by decide),← selectedV7206Line phi x 1 2 (by decide),
    ← selectedV7206Line phi x 0 2 (by decide),← selectedV7206Tile phi x 0 1 2 (by decide) (by decide)] at q
  rw [← selectedV7206Line phi x 0 1 (by decide),← selectedV7206Tile phi x 0 1 2 (by decide) (by decide),
    ← selectedV7206Tile phi x 0 2 3 (by decide) (by decide),← selectedV7206Tile phi x 1 2 3 (by decide) (by decide),
    ← selectedV7206Tile phi x 0 1 3 (by decide) (by decide)] at z
  exact ⟨q,z⟩

def table206 : Table206 (window206 p n) where
  e := line206 phi
  r := tile206 phi
  tri := fun i x y z a b c l h =>
    (selectedV7206Patch phi x y z z l h le_rfl ⟨i,a,b,c,c⟩).1
  tet := fun i x y z w a b c d l h t =>
    (selectedV7206Patch phi x y z w l h t ⟨i,a,b,c,d⟩).2
  diag := by
    intro x
    by_cases h : seen206 p x x x x
    · let y := four206 x x x x le_rfl le_rfl le_rfl h
      exact (selectedV7206Tile phi y 0 0 0 le_rfl le_rfl).trans
        ((phi.app _ y).property.2.1 _ _ _ (.inl le_rfl))
    rw [tile206,dif_neg (fun e => h e.2.2)]
  base := by
    intro x
    by_cases h : seen206 p x x x x
    · let y := four206 x x x x le_rfl le_rfl le_rfl h
      exact (selectedV7206Line phi y 0 0 le_rfl).trans ((phi.app _ y).property.1 _ _ le_rfl)
    rw [line206,dif_neg (fun e => h e.2)]
end

def rebuild206 (u : V206 m n → ℤ) (b : V206 m n → V206 m n → P₂)
    (z : ∀ x, b x x = 0) : grid206 m n ⟶ N₂ where
  app _ := TypeCat.ofHom fun x =>
    gauge206 (flat206 (fun i j => b (coord206 x i) (coord206 x j))
      (fun _ => z _)) (fun i => u (coord206 x i))
  naturality i j f := by
    apply ConcreteCategory.hom_ext
    intro x
    have e := selectedV7206Gauge (flat206 (fun s t => b (coord206 x s) (coord206 x t))
      (fun _ => z _)) (fun s => u (coord206 x s)) f.unop.toOrderHom
    rw [selectedV7206Flat] at e
    exact e.symm

theorem selectedV7206Box (p : J (m+1)) (phi : Box₆ p n ⟶ N₂) :
    ∃ τ : grid206 (m+1) n ⟶ N₂, (box206 p n).ι ≫ τ = phi := by
  obtain ⟨u,c,he,ht⟩ := selectedV7206Windows p (table206 phi)
  let b := fun x y => if x = y then (0 : P₂) else c x y
  have z : ∀ x, b x x = 0 := fun _ => if_pos rfl
  have live (i) (x) (a : x ∈ window206 p n i) (y) : b x y = c x y := by
    dsimp only [b]
    split
    · subst y
      have t : a₆ (-u x) ((table206 phi).r x x x) = c x x + c x x - c x x :=
        ht i x x x a a a le_rfl le_rfl
      rw [(table206 phi).diag,add_sub_cancel_right] at t
      rw [← t,selectedV7120Act]
      split <;> rfl
    rfl
  refine ⟨rebuild206 u b z,?_⟩
  apply NatTrans.ext
  funext i
  obtain ⟨⟨d⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  obtain ⟨j,h⟩ := (selectedV7206Visible x.val).mp x.property
  let v := coord206 x.val
  let q := (rebuild206 u b z).app _ x.val
  change q = phi.app _ x
  apply Subtype.ext
  apply Prod.ext
  · funext s t
    by_cases a : s ≤ t
    · have e : line206 phi (v s) (v t) = u (v s) - u (v t) + D₀ (c (v s) (v t)) :=
        he j _ _ (h s) (h t) (v.monotone a)
      change (if s ≤ t then u (v s) + (if s ≤ t then D₀ (b (v s) (v t)) else 0) -
        u (v t) else 0) = _
      rw [if_pos a,if_pos a,live j _ (h s),← selectedV7206Line phi x s t a]
      exact (show u (v s) + D₀ (c (v s) (v t)) - u (v t) =
        u (v s) - u (v t) + D₀ (c (v s) (v t)) by abel).trans e.symm
    exact (q.property.1 _ _ (le_of_not_ge a)).trans
      ((phi.app _ x).property.1 _ _ (le_of_not_ge a)).symm
  funext s t w
  by_cases a : s ≤ t ∧ t ≤ w
  · have e : a₆ (-u (v s)) (tile206 phi (v s) (v t) (v w)) =
        c (v s) (v t) + c (v t) (v w) - c (v s) (v w) :=
      ht j _ _ _ (h s) (h t) (h w) (v.monotone a.1) (v.monotone a.2)
    change a₆ (u (v s)) (if s ≤ t ∧ t ≤ w then b (v s) (v t) + b (v t) (v w) -
      b (v s) (v w) else 0) = _
    rw [if_pos a,live j _ (h s),live j _ (h t),live j _ (h s),← e,selectedV7206Undo]
    exact selectedV7206Tile phi x s t w a.1 a.2
  have d : t ≤ s ∨ w ≤ t := or_iff_not_imp_left.mpr fun l => le_of_not_ge (fun r => a ⟨le_of_not_ge l,r⟩)
  exact (q.property.2.1 _ _ _ d).trans ((phi.app _ x).property.2.1 _ _ _ d).symm

section
open CategoryTheory.CartesianMonoidalCategory
variable {X Y : SSet.{0}}

abbrev wr206 {i : SimplexCategoryᵒᵖ} (x : X.obj i) :=
  (SSet.yonedaEquiv (X := X) (n := i.unop)).symm x

theorem selectedV7206Write {i j : SimplexCategoryᵒᵖ} (f : i ⟶ j) (x : X.obj i) :
    wr206 (X.map f x) = SSet.stdSimplex.{0}.map f.unop ≫ wr206 x := by
  apply SSet.yonedaEquiv.injective
  unfold wr206
  rw [Equiv.apply_symm_apply,SSet.yonedaEquiv_comp,SSet.yonedaEquiv_map]
  exact (SSet.yonedaEquiv_symm_app_objEquiv_symm x f.unop).symm

def uncurry206 (f : X ⟶ Row₀ A) : X ⊗ A ⟶ N₂ where
  app _ := TypeCat.ofHom fun z => SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 z.2) ≫ f.app _ z.1)
  naturality i j a := by
    apply ConcreteCategory.hom_ext
    rintro ⟨x,y⟩
    have e : f.app j (X.map a x) =
        prod.map (SSet.stdSimplex.{0}.map a.unop) (𝟙 A) ≫ f.app i x :=
      ConcreteCategory.congr_hom (f.naturality a) x
    change SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 (A.map a y)) ≫ f.app j (X.map a x)) =
      (N₂).map a (SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 y) ≫ f.app i x))
    rw [← selectedV7126Yoneda a,e,selectedV7206Write,← Category.assoc,← Category.assoc]
    congr 2
    apply prod.hom_ext <;> simp

theorem selectedV7206UnLeft (f : X ⟶ Row₀ A) (j : Y ⟶ X) :
    uncurry206 (j ≫ f) = (j ▷ A) ≫ uncurry206 f := rfl

theorem selectedV7206UnRight (f : X ⟶ Row₀ B) (j : A ⟶ B) :
    uncurry206 (f ≫ res₀ j) = (X ◁ j) ≫ uncurry206 f := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  rintro ⟨x,y⟩
  change SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 y) ≫ prod.map (𝟙 _) j ≫ f.app i x) =
    SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 (j.app i y)) ≫ f.app i x)
  unfold wr206
  rw [← SSet.yonedaEquiv_symm_comp,← Category.assoc]
  congr 2
  apply prod.hom_ext <;> simp
end

section
variable {X : SSet.{0}}
theorem selectedV7206Separate {f g : X ⟶ Row₀ A}
    (e : uncurry206 f = uncurry206 g) : f = g := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  change (f.app i x : SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ N₂) = g.app i x
  apply NatTrans.ext
  funext j
  apply ConcreteCategory.hom_ext
  intro y
  let u := wr206 (X := SSet.stdSimplex.{0}.obj i.unop ⨯ A) (i := j) y
  let a : j.unop ⟶ i.unop := SSet.stdSimplex.objEquiv (SSet.yonedaEquiv (u ≫ prod.fst))
  let z : A.obj j := SSet.yonedaEquiv (u ≫ prod.snd)
  have p : u ≫ prod.fst = SSet.stdSimplex.{0}.map a := by
    apply SSet.yonedaEquiv.injective
    rw [SSet.yonedaEquiv_map]
    exact (Equiv.symm_apply_apply _ _).symm
  have b : prod.lift (𝟙 _) (wr206 z) ≫ prod.map (SSet.stdSimplex.{0}.map a) (𝟙 A) = u := by
    apply prod.hom_ext
    · rw [Category.assoc,prod.map_fst,← Category.assoc,prod.lift_fst,Category.id_comp,p]
    rw [Category.assoc,prod.map_snd,Category.comp_id,prod.lift_snd]
    exact Equiv.symm_apply_apply _ _
  have t (s : X ⟶ Row₀ A) : (uncurry206 s).app j (X.map a.op x,z) = (s.app i x).app j y := by
    have r : s.app j (X.map a.op x) =
        prod.map (SSet.stdSimplex.{0}.map a) (𝟙 A) ≫ s.app i x :=
      ConcreteCategory.congr_hom (s.naturality a.op) x
    change SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 z) ≫ s.app j (X.map a.op x)) = _
    rw [r,← Category.assoc,b,SSet.yonedaEquiv_comp]
    unfold u wr206
    rw [Equiv.apply_symm_apply]
  rw [← t f,← t g,e]

theorem selectedV7206Transpose (τ : (Δ[m] : SSet.{0}) ⊗ A ⟶ N₂) :
    ∃ f : Δ[m] ⟶ Row₀ A, uncurry206 f = τ := by
  let w : (Δ[m] : SSet.{0}) ⨯ A ⟶ N₂ := pair₀ prod.fst prod.snd ≫ τ
  let f := (SSet.yonedaEquiv (X := Row₀ A) (n := ⦋m⦌)).symm w
  refine ⟨f,?_⟩
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  rintro ⟨x,y⟩
  let a := SSet.stdSimplex.objEquiv x
  have e : f.app i x = prod.map (SSet.stdSimplex.{0}.map a) (𝟙 A) ≫ w := rfl
  change SSet.yonedaEquiv (prod.lift (𝟙 _) (wr206 y) ≫ f.app i x) = τ.app i (x,y)
  rw [e]
  unfold w
  rw [← Category.assoc,← Category.assoc,SSet.yonedaEquiv_comp]
  apply congrArg (τ.app i)
  rw [CategoryTheory.CartesianMonoidalCategory.comp_lift]
  simp only [Category.assoc,prod.map_fst,prod.map_snd,Category.comp_id,prod.lift_fst_assoc,
    prod.lift_snd,Category.id_comp]
  apply Prod.ext
  · change SSet.yonedaEquiv (SSet.stdSimplex.{0}.map a) = x
    rw [SSet.yonedaEquiv_map]
    exact Equiv.symm_apply_apply _ x
  change SSet.yonedaEquiv (wr206 y) = y
  exact Equiv.apply_symm_apply _ y
end

open SSet.modelCategoryQuillen in
theorem selectedV7206Matching (n : ℕ) :
    HomotopicalAlgebra.Fibration (res₀ (SSet.boundary n).ι) := by
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨d,⟨p⟩⟩ := hi
  constructor
  intro f g sq
  let S := SSet.horn.{0} (d+1) p
  let T := SSet.boundary.{0} n
  have e : (S.ι ▷ T.toSSet) ≫ uncurry206 g = (S.toSSet ◁ T.ι) ≫ uncurry206 f := by
    rw [← selectedV7206UnLeft,← selectedV7206UnRight]
    exact congrArg uncurry206 sq.w.symm
  let P := SSet.Subcomplex.unionProd.isPushout S T
  let h := P.desc (uncurry206 g) (uncurry206 f) e
  obtain ⟨τ,k⟩ := selectedV7206Box p h
  obtain ⟨l,t⟩ := selectedV7206Transpose τ
  refine CommSq.HasLift.mk' { l := l, fac_left := ?_, fac_right := ?_ }
  · apply selectedV7206Separate
    rw [selectedV7206UnLeft,t]
    change (S.ι ▷ _) ≫ τ = _
    rw [← SSet.Subcomplex.unionProd.ι₂_ι S T,Category.assoc,k]
    exact P.inr_desc _ _ _
  apply selectedV7206Separate
  rw [selectedV7206UnRight,t]
  change (_ ◁ T.ι) ≫ τ = _
  rw [← SSet.Subcomplex.unionProd.ι₁_ι S T,Category.assoc,k]
  exact P.inl_desc _ _ _

/-! Concrete Reedy, spine, and walking-isomorphism tests for the
cotensor frame. The first map is restriction to the entire boundary.
Only the homotopy equivalences, not strict inverses, are asserted. -/
open SSet.modelCategoryQuillen in
theorem selectedV7206CompleteSegal :
    (∀ n, HomotopicalAlgebra.Fibration (res₀ (SSet.boundary n).ι)) ∧
    (∀ n, equiv206 (res₀ (spine206 n).ι)) ∧ equiv206 (res₀ forget206) :=
  ⟨selectedV7206Matching,selectedV7206Segal,selectedV7206Complete⟩

theorem selectedV7206Faithful : Function.Injective action206 := by
  intro u v eq
  obtain ⟨a,rfl⟩ := selectedV7134PiOne.1.2 u
  obtain ⟨b,rfl⟩ := selectedV7134PiOne.1.2 v
  have e := congrArg (fun f : AddAut G₀ => d₈ (f (a₀ 1))) eq
  change d₈ (act206 (p₀ a) (a₀ 1)) = d₈ (act206 (p₀ b) (a₀ 1)) at e
  rw [selectedV7206Sign,selectedV7206Sign] at e
  cases a <;> cases b <;> first | rfl | norm_num [selectedV7138Retract] at e

/-- Transport of every based two-simplex by the actual cylinder,
intertwined with the action on the target of the comparison. -/
theorem selectedV7206Monodromy (f : P₆ 1) (v : P₆ 2) :
    ∃ w : P₆ 2,
      (cylinder206 (selectedV7124Edge f)).app (op ⦋2⦌)
        (selectedV7124Read v.map,SSet.stdSimplex.objMk (OrderHom.const _ 1)) =
        selectedV7124Read w.map ∧
      real206 2 w = (action206 (real206 1 f) (Additive.ofMul (real206 2 v))).toMul := by
  obtain ⟨z,rfl⟩ := selectedV7124Bijection.2 v
  refine ⟨selectedV7124Sphere (sig₀ (par₀ (selectedV7124Edge f)) z),?_,?_⟩
  · rw [selectedV7124ReadSphere,selectedV7124ReadSphere]
    exact (selectedV7206Ends (n := 2) (selectedV7124Edge f) z OrderHom.id).2
  exact congrArg Additive.toMul (selectedV7206Transport f z).symm

#print axioms selectedV7206Closed
#print axioms selectedV7206Along
#print axioms selectedV7206Compact
#print axioms selectedV7206Dial
#print axioms selectedV7206Full
#print axioms selectedV7206Lift
#print axioms selectedV7206Lid
#print axioms selectedV7206Section
#print axioms selectedV7206Angle
#print axioms selectedV7206Correct
#print axioms selectedV7206Cube
#print axioms selectedV7206Higher
#print axioms selectedV7206Component
#print axioms selectedV7206Radial
#print axioms selectedV7206Reflect
#print axioms selectedV7206Surject
#print axioms selectedV7206Milnor
#print axioms selectedV7206Tests
#print axioms selectedV7206Gauge
#print axioms selectedV7206Constant
#print axioms selectedV7206Edge
#print axioms selectedV7206Prism
#print axioms selectedV7206Walls
#print axioms selectedV7206Ends
#print axioms selectedV7206Rigid
#print axioms selectedV7206Sign
#print axioms selectedV7206Product
#print axioms selectedV7206Id
#print axioms selectedV7206Transport
#print axioms selectedV7206Fixed
#print axioms selectedV7206Spine
#print axioms selectedV7206Distinct
#print axioms selectedV7206NotStrict
#print axioms selectedV7206Collapse
#print axioms selectedV7206NoGo
#print axioms selectedV7206Run
#print axioms selectedV7206Endpoint
#print axioms selectedV7206Row
#print axioms selectedV7206Chain
#print axioms selectedV7206Contra
#print axioms selectedV7206Identity
#print axioms selectedV7206Cotensor
#print axioms selectedV7206Cut
#print axioms selectedV7206Steps
#print axioms selectedV7206Trim
#print axioms selectedV7206SpineEquiv
#print axioms selectedV7206Segal
#print axioms selectedV7206Rezk
#print axioms selectedV7206Complete
#print axioms selectedV7206Frame
#print axioms selectedV7206Mul
#print axioms selectedV7206Cylinder
#print axioms selectedV7206Track
#print axioms selectedV7206Remainder
#print axioms selectedV7206Panels
#print axioms selectedV7206Linear
#print axioms selectedV7206Even
#print axioms selectedV7206Undo
#print axioms selectedV7206BoundarySum
#print axioms selectedV7206Flat
#print axioms selectedV7206PrismEdge
#print axioms selectedV7206PrismFace
#print axioms selectedV7206Slide
#print axioms selectedV7206Windows
#print axioms selectedV7206Visible
#print axioms selectedV7206Seen
#print axioms selectedV7206Read
#print axioms selectedV7206Line
#print axioms selectedV7206Tile
#print axioms selectedV7206Patch
#print axioms selectedV7206Box
#print axioms selectedV7206Write
#print axioms selectedV7206UnLeft
#print axioms selectedV7206UnRight
#print axioms selectedV7206Separate
#print axioms selectedV7206Transpose
#print axioms selectedV7206Matching
#print axioms selectedV7206CompleteSegal
#print axioms selectedV7206Faithful
#print axioms selectedV7206Monodromy
end
end KUOS.Architecture.QiC60KanV7206
