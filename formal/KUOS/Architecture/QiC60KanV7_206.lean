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

def radial206 : ∀ n, C(Q n,S₂ n)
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
termination_by n

def eval206 : ∀ n, S₇ n → H₆ n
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
    unfold e
    split
    · rename_i a
      obtain rfl := le_antisymm a h
      rw [q.property.1 i i le_rfl,add_zero,sub_self]
    · rfl
  · intro i j k h
    unfold r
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
  unfold SelectedV7120Tetra r e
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
end
end KUOS.Architecture.QiC60KanV7206
