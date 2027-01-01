import KUOS.Architecture.QiC60KanV7_239

/-! Naturality, fourfold coherence and integral degree four.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 2400000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex
section Comparison
variable (n : ℕ)
theorem selectedV7240Class (c : Cy236 X (n+1)) :
    (out236 (n+1) X).hom (comparison236 (n+1) X (QuotientAddGroup.mk c)) =
      class236 (n+1) X c := by
  have e (B : AddSubgroup (Cy236 X (n+1))) (h : (class236 (n+1) X).ker = B) :
      quotient236 (n+1) X B h (QuotientAddGroup.mk c) = class236 (n+1) X c := by
    subst B
    rfl
  exact (ModuleCat.hom_inv_apply (out236 (n+1) X) _).trans
    (e _ (selectedV7236BoundaryKernel (n+1) X))

def push240 (f : X ⟶ Y) (s : reduced236 o (n+1)) : reduced236 (f o) (n+1) :=
  ⟨f.hom.comp s.val,fun i => ContinuousMap.ext fun p => congrArg f (DFunLike.congr_fun (s.property i) p)⟩

def cyc240 (X : TopCat.{0}) : (short236 (n+1) X).moduleCatLeftHomologyData.K ⟶ (K231 X).cycles (n+2) :=
  (short236 (n+1) X).moduleCatCyclesIso.inv ≫
    ((K231 X).cyclesIsoSc' (n+3) (n+2) (n+1) ((ComplexShape.down ℕ).prev_eq' (by rfl))
      ((ComplexShape.down ℕ).next_eq' (by rfl))).inv

theorem selectedV7240Inclusion (z : Cy236 X (n+1)) :
    (K231 X).iCycles (n+2) (cyc240 n X (cycles236 (n+1) X z)) = send231 X (n+2) z.val := by
  rw [← ModuleCat.comp_apply,cyc240,Category.assoc,cyclesIsoSc'_inv_iCycles]
  change ((short236 (n+1) X).moduleCatCyclesIso.inv ≫ (short236 (n+1) X).iCycles) _ = _
  rw [ShortComplex.moduleCatCyclesIso_inv_iCycles]
  rfl

theorem selectedV7240Projection (z : Cy236 X (n+1)) :
    (K231 X).homologyπ (n+2) (cyc240 n X (cycles236 (n+1) X z)) =
      comparison236 (n+1) X (QuotientAddGroup.mk z) := by
  have a : cyc240 n X ≫ (K231 X).homologyπ (n+2) =
      (short236 (n+1) X).moduleCatLeftHomologyData.π ≫ (out236 (n+1) X).inv := by
    unfold cyc240 out236
    rw [Category.assoc,← π_homologyIsoSc'_inv,Iso.trans_inv,← Category.assoc]
    change ((short236 (n+1) X).moduleCatCyclesIso.inv ≫ (short236 (n+1) X).homologyπ) ≫ _ = _
    rw [ShortComplex.moduleCatCyclesIso_inv_π,Category.assoc]
    rfl
  rw [← ModuleCat.comp_apply,a]
  change (out236 (n+1) X).inv (class236 (n+1) X z) = _
  exact (congrArg (fun v => (out236 (n+1) X).inv v) (selectedV7240Class n z).symm).trans
    (ModuleCat.inv_hom_apply (out236 (n+1) X) _)

theorem selectedV7240NaturalCell (f : X ⟶ Y) (s : reduced236 o (n+1)) :
    (functor236 (n+1)).map f (comparison236 (n+1) X (cl236 s)) =
      comparison236 (n+1) Y (cl236 (push240 n f s)) := by
  let z := cell236 s
  let w := cell236 (push240 n f s)
  have a : cyclesMap (chain232 f) (n+2) (cyc240 n X (cycles236 (n+1) X z)) = cyc240 n Y (cycles236 (n+1) Y w) := by
    apply (ModuleCat.mono_iff_injective ((K231 Y).iCycles (n+2))).mp inferInstance
    rw [← ModuleCat.comp_apply,cyclesMap_i,ModuleCat.comp_apply,
      selectedV7240Inclusion,selectedV7240Inclusion]
    dsimp only [z,w,cell236,delta236]
    simp only [send231,map_sub,selectedV7231Basis,selectedV7232Map]
    rfl
  change homologyMap (chain232 f) (n+2) (comparison236 (n+1) X (QuotientAddGroup.mk z)) =
    comparison236 (n+1) Y (QuotientAddGroup.mk w)
  rw [← selectedV7240Projection,← ModuleCat.comp_apply,homologyπ_naturality,
    ModuleCat.comp_apply,a,selectedV7240Projection]

def post240 (f : X ⟶ Y) (p : GenLoop (Fin (n+2)) X o) : GenLoop (Fin (n+2)) Y (f o) :=
  ⟨f.hom.comp p.val,fun z hz => congrArg f (p.property z hz)⟩

def onPi240 (f : X ⟶ Y) (o : X) (u : Group238 o n) : Group238 (f o) n :=
  Additive.ofMul (Quotient.map (post240 n (o := o) f)
    (fun _ _ h => ContinuousMap.HomotopicRel.comp_continuousMap h f.hom) u.toMul)

abbrev Conn240 (o : X) (m : ℕ) :=
  ∀ i : ℕ, i ≤ m → Subsingleton (HomotopyGroup.Pi (i+2) X o)

def hur240 (o : X) [SimplyConnectedSpace X] (h : Conn240 o n) :=
  (selectedV7239Hurewicz o n h).choose

theorem selectedV7240Rep (o : X) [SimplyConnectedSpace X] (h : Conn240 o n)
    (s : reduced236 o (n+2)) :
    hur240 n o h (deg238 s) = comparison236 (n+2) X (cl236 s) :=
  (selectedV7239Hurewicz o n h).choose_spec s

theorem selectedV7240Natural [SimplyConnectedSpace X] [SimplyConnectedSpace Y]
    (f : X ⟶ Y) (o : X) (h : Conn240 o n) (k : Conn240 (f o) n) (u : Group238 o (n+1)) :
    (functor236 (n+2)).map f (hur240 n o h u) =
      hur240 n (f o) k (onPi240 (n+1) f o u) := by
  obtain ⟨s,rfl⟩ := selectedV7238Onto o (n+1) u
  change _ = hur240 n (f o) k (deg238 (push240 (n+1) f s))
  rw [selectedV7240Rep,selectedV7240Rep,selectedV7240NaturalCell]

theorem selectedV7240Compose {Z : TopCat.{0}} (f : X ⟶ Y) (g : Y ⟶ Z) (o : X)
    (u : Group238 o n) : onPi240 n (f ≫ g) o u = onPi240 n g (f o) (onPi240 n f o u) := by
  obtain ⟨s,rfl⟩ := selectedV7238Onto o n u
  rfl
end Comparison

section Motion
variable {p : X}
def Motion240 (γ : Path o p) (s : reduced236 o (n+1)) (t : reduced236 p (n+1)) :=
  ∃ F : C(Cylinder231 (n+2),X), (∀ y, F (0,y) = s.val y) ∧ (∀ y, F (1,y) = t.val y) ∧
    ∀ i u y, F (u,face228 i y) = γ u

theorem selectedV7240Move (γ : Path o p) (s : reduced236 o (n+1)) :
    ∃ t : reduced236 p (n+1), Motion240 γ s t := by
  let E : C(Cylinder231 (n+1),X) := ⟨fun z => γ z.1,γ.continuous.comp continuous_fst⟩
  obtain ⟨F,a,b⟩ := selectedV7231Extend s.val (fun _ => E)
    (fun i y => γ.source.trans (DFunLike.congr_fun (s.property i) y).symm)
    (fun _ _ _ _ _ => rfl)
  exact ⟨⟨end234 F,fun i => ContinuousMap.ext fun y => (b i 1 y).trans γ.target⟩,F,a,fun _ => rfl,b⟩

theorem selectedV7240Motion (γ : Path o p) (s : reduced236 o (n+1)) (t : reduced236 p (n+1))
    (h : Motion240 γ s t) : cl236 s = cl236 t := by
  obtain ⟨F,a,b,c⟩ := h
  let G : C(Cylinder231 (n+2),X) := ⟨fun z => γ z.1,γ.continuous.comp continuous_fst⟩
  have e (i : Fin (n+3)) : wall239 F i = wall239 G i := ContinuousMap.ext fun z => c i z.1 z.2
  unfold cl236
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨prism239 G - prism239 F,?_⟩
  change boundary236 X (n+2) _ = (cell236 s).val - (cell236 t).val
  rw [map_sub,selectedV7239Prism F s.val t.val a b,selectedV7239Prism G
    (ContinuousMap.const _ o) (ContinuousMap.const _ p) (fun _ => γ.source) (fun _ => γ.target)]
  simp only [e,cell236,delta236]
  abel

variable [SimplyConnectedSpace X]
def transport240 (h : Conn240 o n) (k : Conn240 p n) :=
  (hur240 n o h).trans (hur240 n p k).symm

theorem selectedV7240Along (γ : Path o p) (h : Conn240 o n) (k : Conn240 p n)
    (u : Group238 o (n+1)) (v : Group238 p (n+1)) :
    (∃ s t, deg238 s = u ∧ deg238 t = v ∧ Motion240 γ s t) ↔ transport240 h k u = v := by
  have a (s : reduced236 o (n+2)) (t : reduced236 p (n+2)) (w : Motion240 γ s t) :
      transport240 h k (deg238 s) = deg238 t := by
    apply (hur240 n p k).injective
    change hur240 n p k ((hur240 n p k).symm _) = _
    rw [AddEquiv.apply_symm_apply,selectedV7240Rep,selectedV7240Rep,selectedV7240Motion γ s t w]
  constructor
  · rintro ⟨s,t,rfl,rfl,w⟩
    exact a s t w
  intro e
  obtain ⟨s,rfl⟩ := selectedV7238Onto o (n+1) u
  obtain ⟨t,w⟩ := selectedV7240Move γ s
  exact ⟨s,t,rfl,(a s t w).symm.trans e,w⟩

theorem selectedV7240Transport [SimplyConnectedSpace Y] (f : X ⟶ Y)
    (h : Conn240 o n) (k : Conn240 p n) (a : Conn240 (f o) n) (b : Conn240 (f p) n)
    (u : Group238 o (n+1)) :
    onPi240 (n+1) f p (transport240 h k u) = transport240 a b (onPi240 (n+1) f o u) := by
  apply (hur240 n (f p) b).injective
  rw [← selectedV7240Natural n f p k b]
  simp only [transport240,AddEquiv.trans_apply,AddEquiv.apply_symm_apply,selectedV7240Natural n f o h a]
end Motion

local notation "U" => target231
local notation "O" => base230
local notation "T" => tetra238
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply

section Fill
def slow240 (u t : I) := clip232 ((2-u.val)*t.val-(1-u.val))
theorem selectedV7240Clip (x : ℝ) (h : x ≤ 0) : clip232 x = 0 := by
  apply Subtype.ext
  change max 0 (min 1 x) = 0
  exact max_eq_left (le_trans (min_le_right _ _) h)

theorem selectedV7240Slow (u : I) : slow240 u 0 = 0 ∧ slow240 u 1 = 1 := by
  constructor
  · exact selectedV7240Clip _ (by change (2-u.val)*0-(1-u.val) ≤ 0; linarith [u.property.2])
  unfold slow240
  rw [show (1:I).val = 1 from rfl,show (2-u.val)*1-(1-u.val) = 1 by ring,selectedV7232Ends.2]

theorem selectedV7240Delay :
    ∃ g : C(Cylinder231 3,D 3), ∀ u t y, g (u,Cone y t) = Cone y (slow240 u t) := by
  let A := I × Cylinder231 2
  let f : C(A,Cylinder231 3) := ⟨fun z => (z.1,Cone z.2.2 z.2.1),
    continuous_fst.prodMk (selectedV7232Cone.comp
      ((continuous_snd.comp continuous_snd).prodMk (continuous_fst.comp continuous_snd)))⟩
  let g : C(A,D 3) := ⟨fun z => Cone z.2.2 (slow240 z.1 z.2.1),
    selectedV7232Cone.comp ((continuous_snd.comp continuous_snd).prodMk
      (selectedV7232Clip.comp (by fun_prop)))⟩
  have b : Function.Surjective f := by
    rintro ⟨u,p⟩
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto p
    exact ⟨(u,t,y),rfl⟩
  obtain ⟨r,h⟩ := selectedV7231Descend (X := TopCat.of (D 3)) f b g (by
    rintro ⟨u,t,y⟩ ⟨v,s,x⟩ e
    change (u,Cone y t) = (v,Cone x s) at e
    obtain ⟨rfl,k⟩ := Prod.mk.inj e
    obtain ⟨rfl,w⟩ := selectedV7232Fibres y x t s k
    change Cone y (slow240 u t) = Cone x (slow240 u t)
    rcases w with rfl|rfl
    · rw [(selectedV7240Slow u).1,(selectedV7128Ends _).1,(selectedV7128Ends _).1]
    rfl)
  exact ⟨r,fun u t y => h (u,t,y)⟩

theorem selectedV7240Fill (w : Fin 5 → Sim231 U 3)
    (v : ∀ i : Fin 4, w i.succ (V 0) = O)
    (e : ∀ i j : Fin 4, i ≤ j → face231 (w j.succ) i = face231 (w i.castSucc) j) :
    ∃ q : Sim231 U 4, ∀ i, face231 q i = w i := by
  let L (i : Fin 4) : C(Cylinder231 2,U) := ⟨fun z => w i.succ (Cone z.2 (σ z.1)),
    (w i.succ).continuous.comp (selectedV7232Cone.comp
      (continuous_snd.prodMk (unitInterval.continuous_symm.comp continuous_fst)))⟩
  obtain ⟨H,l,r⟩ := selectedV7231Extend (w 0) L (by
    intro i p
    change w i.succ (Cone p (σ 0)) = _
    rw [unitInterval.symm_zero,(selectedV7128Ends p).2]
    exact DFunLike.congr_fun (e 0 i (Fin.zero_le i)) p) (by
    intro i j h t p
    change w j.succ.succ (Cone (Face i p) (σ t)) = w i.castSucc.succ (Cone (Face j p) (σ t))
    rw [selectedV7128Natural,selectedV7128Natural]
    exact DFunLike.congr_fun (e i.succ j.succ (Nat.succ_le_succ h)) _)
  let s : reduced236 (X := U) O 2 := ⟨end234 H,fun i => ContinuousMap.ext fun y => by
    change H (1,face228 i y) = O
    rw [r]
    change w i.succ (Cone y (σ 1)) = O
    rw [unitInterval.symm_one,(selectedV7128Ends _).1,v]⟩
  obtain ⟨K,a,b,c⟩ := selectedV7237CoverRelative (by decide : 3 ≤ 2+1) (point238 O 2) s
  let p (z : Cylinder231 3) := if z.1.val ≤ 1/2 then K (clip232 (2*z.1.val),z.2)
    else H (σ (clip232 (2*z.1.val-1)),z.2)
  have cp : Continuous p := by
    unfold p
    apply continuous_if_le (continuous_subtype_val.comp continuous_fst) continuous_const
    · exact (K.continuous.comp ((selectedV7232Clip.comp
        (continuous_const.mul (continuous_subtype_val.comp continuous_fst))).prodMk continuous_snd)).continuousOn
    · exact (H.continuous.comp ((unitInterval.continuous_symm.comp (selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const))).prodMk
        continuous_snd)).continuousOn
    intro z h
    change z.1.val = 1/2 at h
    rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,
      unitInterval.symm_zero,b]
    rfl
  have start (x : D 3) : p (0,x) = O := by
    simp only [p,show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,if_pos (by norm_num : (0:ℝ) ≤ 1/2),a]
    rfl
  let F : C(Cylinder231 3,D 4) :=
    ⟨fun z => Cone z.2 z.1,selectedV7232Cone.comp (continuous_snd.prodMk continuous_fst)⟩
  have onto : Function.Surjective F := by
    intro y
    obtain ⟨x,t,rfl⟩ := selectedV7232Onto y
    exact ⟨(t,x),rfl⟩
  obtain ⟨q,k⟩ := selectedV7231Descend (X := U) F onto ⟨p,cp⟩ (by
    rintro ⟨t,y⟩ ⟨u,z⟩ h
    obtain ⟨rfl,m⟩ := selectedV7232Fibres y z t u h
    rcases m with rfl|rfl
    · exact (start y).trans (start z).symm
    rfl)
  obtain ⟨g,hg⟩ := selectedV7240Delay
  let W : Fin 5 → C(Cylinder231 3,U) := Fin.cons
    (⟨fun z => w 0 z.2,(w 0).continuous.comp continuous_snd⟩ : C(Cylinder231 3,U))
    (fun i => (w i.succ).comp g)
  have zero (t : I) (x : D 3) : W 0 (t,x) = w 0 x := rfl
  have succ (i : Fin 4) (t : I) (x : D 3) : W i.succ (t,x) = w i.succ (g (t,x)) := by
    rw [show W i.succ = (w i.succ).comp g from Fin.cons_succ _ _ _]; rfl
  have side (i : Fin 4) (t : I) (y : D 2) : W i.succ (t,Face 0 y) = w 0 (Face i y) := by
    rw [succ,← (selectedV7128Ends y).2,hg,(selectedV7240Slow t).2,(selectedV7128Ends y).2]
    exact DFunLike.congr_fun (e 0 i (Fin.zero_le i)) y
  obtain ⟨Q,_,d⟩ := selectedV7231Extend q W (by
    intro i x
    cases i using Fin.cases with
    | zero =>
      change w 0 x = q (Face 0 x)
      rw [← (selectedV7128Ends x).2]
      refine Eq.trans ?_ (k (1,x)).symm
      change w 0 x = p (1,x)
      simp only [p,show (1:I).val = 1 by rfl,if_neg (by norm_num : ¬(1:ℝ) ≤ 1/2),
        show (2:ℝ)*1-1 = 1 by norm_num,selectedV7232Ends.2,unitInterval.symm_one,l]
    | succ i =>
      obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
      change W i.succ (0,Cone y t) = q (Face i.succ (Cone y t))
      rw [succ,hg,← selectedV7128Natural]
      refine Eq.trans ?_ (k (t,face228 i y)).symm
      change w i.succ (Cone y (slow240 0 t)) = p (t,face228 i y)
      unfold p slow240
      simp only [show (0:I).val = 0 from rfl,sub_zero]
      split
      · rename_i ht
        rw [c,show clip232 (2*t.val-1) = 0 from selectedV7240Clip _ (by linarith),
          (selectedV7128Ends _).1,v]
      rw [r]
      rfl) (by
    intro i j a' u x
    cases i using Fin.cases with
    | zero => exact side j u x
    | succ i =>
      cases j using Fin.cases with
      | zero => exact False.elim (by omega)
      | succ j =>
        obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
        change W j.succ.succ (u,Face i.succ (Cone y t)) =
          W i.castSucc.succ (u,Face j.succ (Cone y t))
        rw [succ,succ,← selectedV7128Natural,← selectedV7128Natural,hg,hg,
          selectedV7128Natural,selectedV7128Natural]
        exact DFunLike.congr_fun (e i.succ j.succ a') _)
  refine ⟨end234 Q,fun i => ContinuousMap.ext fun x => (d i 1 x).trans ?_⟩
  cases i using Fin.cases with
  | zero => rfl
  | succ i =>
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
    rw [succ,hg,show slow240 1 t = t by
      unfold slow240
      rw [show (1:I).val = 1 from rfl,sub_self,sub_zero,show (2:ℝ)-1 = 1 by norm_num,one_mul]
      exact Set.projIcc_val _ _]

def faces240 (a b c d e f : ℤ) : Fin 5 → Sim231 U 3 := ![tetra238 (d-b+a) (e-c+a) (f-c+b),tetra238 d e f,
    tetra238 b c f,tetra238 a c e,tetra238 a b d]

theorem selectedV7240Realize (a b c d e f : ℤ) :
    ∃ q : Sim231 U 4, ∀ i, face231 q i = faces240 a b c d e f i := by
  let w := faces240 a b c d e f
  have seam (i j : Fin 4) (h : i ≤ j) :
      face231 (w j.succ) i = face231 (w i.castSucc) j := by
    have l (x y z : ℤ) (r : Fin 4) : face231 (tetra238 x y z) r =
        (tile238 (labels238 x y z r)).val := (selectedV7238Tetra x y z).choose_spec r
    fin_cases i <;> fin_cases j
    · change face231 (tetra238 d e f) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 0
      rw [l,l]
      change (tile238 (f-e+d)).val = (tile238 (f-c+b-(e-c+a)+(d-b+a))).val
      rw [show f-c+b-(e-c+a)+(d-b+a) = f-e+d by ring]
    · change face231 (tetra238 b c f) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 1
      rw [l,l]
      rfl
    · change face231 (tetra238 a c e) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (1 : Fin 4) ≤ 0) h)
    · change face231 (tetra238 b c f) 1 = face231 (tetra238 d e f) 1
      rw [l,l]
      rfl
    · change face231 (tetra238 a c e) 1 = face231 (tetra238 d e f) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 1 = face231 (tetra238 d e f) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (2 : Fin 4) ≤ 0) h)
    · exact False.elim ((by decide : ¬ (2 : Fin 4) ≤ 1) h)
    · change face231 (tetra238 a c e) 2 = face231 (tetra238 b c f) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 2 = face231 (tetra238 b c f) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 0) h)
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 1) h)
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 2) h)
    · change face231 (tetra238 a b d) 3 = face231 (tetra238 a c e) 3
      rw [l,l]
      rfl
  exact selectedV7240Fill w (by intro i; fin_cases i <;> exact selectedV7238Vertex _ _ _) seam

def four240 (a b c d e f : ℤ) := (selectedV7240Realize a b c d e f).choose
end Fill

#print axioms selectedV7240Class
#print axioms selectedV7240Inclusion
#print axioms selectedV7240Projection
#print axioms selectedV7240NaturalCell
#print axioms selectedV7240Rep
#print axioms selectedV7240Natural
#print axioms selectedV7240Compose
#print axioms selectedV7240Move
#print axioms selectedV7240Motion
#print axioms selectedV7240Along
#print axioms selectedV7240Transport
#print axioms selectedV7240Clip
#print axioms selectedV7240Slow
#print axioms selectedV7240Delay
#print axioms selectedV7240Fill
#print axioms selectedV7240Realize
end
end KUOS.Architecture.QiC60KanV7240
