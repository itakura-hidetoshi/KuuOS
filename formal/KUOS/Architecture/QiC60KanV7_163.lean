import KUOS.Architecture.QiC60KanV7_162
import KUOS.Architecture.DependentOriginationEtaV139

/-! Vertex incidence, endpoint constraints and effective descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7163
open KUOS.Architecture.QiC60KanV7162
open KUOS.Architecture.QiC60KanV7161
open KUOS.Architecture.QiC60KanV7160
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7158
open KUOS.Architecture.QiC60KanV7157
open KUOS.Architecture.QiC60KanV7156
open KUOS.Architecture.QiC60KanV7155
open KUOS.Architecture.QiC60KanV7154
open KUOS.Architecture.QiC60KanV7153
open KUOS.Architecture.QiC60KanV7152
open KUOS.Architecture.QiC60KanV7151
open KUOS.Architecture.QiC60KanV7150
open KUOS.Architecture.QiC60KanV7149
open KUOS.Architecture.QiC60KanV7148
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7144
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7142
open KUOS.Architecture.QiC60KanV7141
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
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
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj

open CategoryTheory.Limits
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "A₂" => selectedV7133Cell
local notation "M₂" => _root_.stdSimplex.map
local notation "R₂" => SelectedV7134Rim

local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Sph₃" => selectedV7124Sphere

local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex

variable {K : SSet.{0}}

local notation "P₅" => selectedV7150Product
local notation "D₈" => selectedV7148Disk
local notation "V₅" => _root_.stdSimplex.vertex
local notation "δ₅" => SimplexCategory.δ
local notation "Q₅" => selectedV7137Square
local notation "F₅" => selectedV7128Face
local notation "J₅" => stdSimplexHomeomorphUnitInterval



local notation "Gap" => SelectedV7144Gap
local notation "Tri" => (fun s : Finset I => (SelectedV7150Band s × SelectedV7150Band s) × Bool)
local notation "A₅" => selectedV7150Map


local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "cl₈" => selectedV7128Class
local notation "ρ₇" => selectedV7157Residual
open scoped Classical


local notation "P₇" => selectedV7157Prefix

local notation "C₉" => selectedV7159Class


local notation "W₉" => selectedV7159Piece
local notation "L₉" => selectedV7159Level
local notation "Pair₉" => selectedV7159Pair


local notation "T₀" => selectedV7160Tail

local notation "J₁" => selectedV7161Jump


theorem selectedV7163Vertex (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate 0) (x : S₂ m)
    (e : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)) :
    e ∈ selectedV7159Incidence (K := N₂) q p x := by
  have uniq (v w : Fin 1) : v = w := Subsingleton.elim v w
  have same (a b : SelectedV7158Occurrence (K := N₂) q p x) (i j : Fin 1) : a.val i = b.val j ↔ a = b := by
    constructor
    · intro h
      apply Subtype.ext
      apply ConcreteCategory.hom_ext
      intro k
      have ki : k = i := uniq k i
      rw [ki]
      exact h.trans (congrArg b.val (uniq j i))
    rintro rfl
    rw [uniq i j]
  intro a b i j
  rw [same,same,e.injective.eq_iff]

theorem selectedV7163Rotations (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate 0) (x : S₂ m)
    (a b c : SelectedV7158Occurrence (K := N₂) q p x) (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c) :
    ∃ s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x),
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∀ d, d ≠ a → d ≠ b → d ≠ c → s d = d ∧ t d = d := by
  obtain ⟨s,h,k,_,l⟩ := selectedV7158Orbit (K := N₂) q p x a b
  obtain ⟨r,i,j,_,w⟩ := selectedV7158Orbit (K := N₂) q p x b c
  refine ⟨s,r.trans s,selectedV7163Vertex q p x _,selectedV7163Vertex q p x _,
    h,k,l c ac.symm bc.symm,?_,?_,?_,?_⟩
  · exact (congrArg s (w a ab ac)).trans h
  · exact (congrArg s i).trans (l c ac.symm bc.symm)
  · exact (congrArg s j).trans k
  intro d da db dc
  exact ⟨l d da db,(congrArg s (w d db dc)).trans (l d da db)⟩

theorem selectedV7163Transport {A : Type} (γ : Γ₈) (a : I)
    (u : A → ∀ t : I, Path z₀ (γ t)) (e : Equiv.Perm A) (δ : Γ₈)
    (h : ∀ i, ((u i a).trans (u (e i) a).symm).Homotopic δ) (i j : A) :
    J₁ γ (u (e i)) (u (e j)) a = J₁ γ (u i) (u j) a := by
  have k (b : A) : J₁ γ (u b) (u (e b)) a = C₉ δ := (selectedV7159Equal _ _).mpr (h b)
  rw [selectedV7161Change γ (u i) (u j),k,k,sub_self,add_zero]

theorem selectedV7163OrbitWord {A : Type} (γ : Γ₈) (a : I)
    (u : A → ∀ t : I, Path z₀ (γ t)) (s t : Equiv.Perm A)
    (i j k : A) (si : s i = j) (sj : s j = i)
    (ti : t i = j) (tj : t j = k) (tk : t k = i)
    (δ ε : Γ₈)
    (hs : ∀ b, ((u b a).trans (u (s b) a).symm).Homotopic δ)
    (ht : ∀ b, ((u b a).trans (u (t b) a).symm).Homotopic ε) :
    SelectedV7157Word ((u i a).trans (u j a).symm) := by
  have f := selectedV7163Transport γ a u s δ hs i j
  have g := selectedV7163Transport γ a u t ε ht i j
  have h := selectedV7163Transport γ a u t ε ht j k
  rw [si,sj] at f
  rw [ti,tj] at g
  rw [tj,tk] at h
  exact selectedV7162Cycles γ a (u i) (u j) (u k)
    (congrArg ρ₇ g.symm) (congrArg ρ₇ h.symm) (congrArg ρ₇ f.symm)

theorem selectedV7163Endpoints (γ : Γ₈) (u v : ∀ t : I, Path z₀ (γ t))
    (l : u 0 = P₇ γ 0) (r : v 1 = (Path.refl z₀).cast rfl γ.target)
    (cu : Continuous (fun x : I × I => u x.1 x.2))
    (cv : Continuous (fun x : I × I => v x.1 x.2)) (a : I) :
    L₉ γ u a = 0 ∧ L₉ γ v a = C₉ γ ∧ J₁ γ u v a = C₉ γ := by
  let path : Path (0 : I) 1 := { toFun := id, continuous_toFun := continuous_id, source' := rfl, target' := rfl }
  have h := selectedV7160Level γ u 0 a (path.subpath 0 a)
    (cu.comp (((path.subpath 0 a).continuous.comp continuous_fst).prodMk continuous_snd))
  have k := selectedV7160Level γ v a 1 (path.subpath a 1)
    (cv.comp (((path.subpath a 1).continuous.comp continuous_fst).prodMk continuous_snd))
  have i : L₉ γ u a = 0 := by
    rw [← h]
    unfold selectedV7159Level
    rw [l,(selectedV7159Equal _ _).mpr (Path.Homotopic.trans_symm _),selectedV7159Zero]
  have j := k.trans ((selectedV7159Equal _ _).mpr (selectedV7157End γ v r))
  refine ⟨i,j,?_⟩
  unfold selectedV7161Jump
  rw [selectedV7160Change γ u v,i,j,sub_zero]

theorem selectedV7163Flip (γ : Γ₈) (a : I) :
    ρ₇ (J₁ γ (P₇ γ) (T₀ γ) a) = ρ₇ (J₁ γ (T₀ γ) (P₇ γ) a) ↔
    ρ₇ (C₉ (γ.trans γ)) = 0 := by
  have z := congrArg ρ₇ (selectedV7161Cocycle γ (P₇ γ) (T₀ γ) (P₇ γ) a)
  rw [map_add,(selectedV7161Boundary γ a).1] at z
  have t : J₁ γ (P₇ γ) (P₇ γ) a = 0 := by
    unfold selectedV7161Jump
    rw [selectedV7160Change γ (P₇ γ) (P₇ γ),sub_self]
  rw [t,map_zero] at z
  rw [(selectedV7161Boundary γ a).1,selectedV7159Add,map_add]
  exact ⟨fun h => by rwa [← h] at z,fun h => add_left_cancel (h.trans z.symm)⟩

theorem selectedV7163Third (γ : Γ₈) :
    ∃ w : ∀ t : I, Path z₀ (γ t), Continuous (fun p : I × I => w p.1 p.2) ∧
      ∀ a, J₁ γ (T₀ γ) w a = C₉ γ ∧
        (ρ₇ (J₁ γ (T₀ γ) w a) = ρ₇ (J₁ γ w (P₇ γ) a) ↔
          ρ₇ (C₉ ((γ.trans γ).trans γ)) = 0) := by
  obtain ⟨w,h,k⟩ := selectedV7162Realize γ (C₉ γ + C₉ γ)
  refine ⟨w,h,?_⟩
  intro a
  have e := selectedV7163Endpoints γ (P₇ γ) (T₀ γ) rfl
    (selectedV7160Suffix γ).2 (selectedV7160Prefix γ) (selectedV7160Suffix γ).1 a
  have b : J₁ γ (T₀ γ) w a = C₉ γ := by
    unfold selectedV7161Jump
    rw [selectedV7160Change γ (T₀ γ) w,k,e.2.1,add_sub_cancel_right]
  refine ⟨b,?_⟩
  have j : J₁ γ w (P₇ γ) a = -(C₉ γ + C₉ γ) := by
    unfold selectedV7161Jump
    rw [selectedV7160Change γ w (P₇ γ),e.1,k,zero_sub]
  rw [b,j,map_neg,selectedV7159Add,selectedV7159Add,eq_neg_iff_add_eq_zero,
    add_comm (ρ₇ (C₉ γ)),map_add ρ₇ (C₉ γ + C₉ γ)]

section Stars
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV135 (Link)
local notation "R₁" => selectedV7161Panel

theorem selectedV7163Descent (γ : Γ₈) (a : Link → I) :
    (∃! b : Link → G₀, panelsOf b = R₁ γ a (selectedV7161Sides γ)) ↔
    (∃! b : Link → G₀, panelsOf b = R₁ (γ.trans γ) a (selectedV7161Sides (γ.trans γ))) ∧
    (∃! b : Link → G₀, panelsOf b = R₁ ((γ.trans γ).trans γ) a
      (selectedV7161Sides ((γ.trans γ).trans γ))) := by
  rw [selectedV7161Star,selectedV7161Star,selectedV7161Star,selectedV7162Powers]

theorem selectedV7163Correction (γ : Γ₈) (a : Link → I)
    (u v : ∀ t : I, Path z₀ (γ t))
    (l : u 0 = P₇ γ 0) (r : v 1 = (Path.refl z₀).cast rfl γ.target)
    (cu : Continuous (fun x : I × I => u x.1 x.2))
    (cv : Continuous (fun x : I × I => v x.1 x.2)) (t : I) :
    SelectedV7157Word ((u t).trans (v t).symm) ↔
      ∃! b : Link → G₀, panelsOf b = R₁ γ a (selectedV7161Sides γ) := by
  have e := selectedV7163Endpoints γ u v l r cu cv t
  rw [selectedV7161Member,e.1,e.2.1,map_zero,eq_comm,selectedV7161Star]
end Stars

theorem selectedV7163Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      SelectedV7157Word (γ.trans γ) ∧ SelectedV7157Word ((γ.trans γ).trans γ)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7162Kernel
  intro γ k
  obtain ⟨i,j⟩ := h γ k
  obtain ⟨w,_,b⟩ := selectedV7163Third γ
  refine ⟨0,w,congrArg ρ₇ ((selectedV7161Boundary γ 0).1.trans (b 0).1.symm),
    (b 0).2.mpr ?_,(selectedV7163Flip γ 0).mpr ?_⟩
  · exact (selectedV7157Read _ _ (selectedV7159Read _)).mp j
  exact (selectedV7157Read _ _ (selectedV7159Read _)).mp i

theorem selectedV7163Approx {J : Type} [Finite J] (γ : Γ₈)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, a i x = a j y →
      ∃ (k : ℕ) (g : ⦋k⦌ ⟶ ⦋d i⦌) (h : ⦋k⦌ ⟶ ⦋d j⦌),
        (N₂).map g.op (q i) = (N₂).map h.op (q j) ∧
        (u i x,u j y) ∈ Pair₉ g h ∧ (M₂ (f i) x,M₂ (f j) y) ∈ Pair₉ g h) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (a j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  apply selectedV7162Approx (A := Unit) γ a cov d q u f start rim
  intro i j x y e
  obtain ⟨k,g,h,b,⟨v,p⟩,⟨w,r⟩⟩ := seam i j x y e
  refine ⟨fun _ => k,fun _ => g,fun _ => h,fun _ => b,?_⟩
  intro t
  apply subset_closure
  apply Set.mem_iUnion.mpr
  refine ⟨(),L₇ v w t,?_⟩
  have p₁ := congrArg Prod.fst p
  have p₂ := congrArg Prod.snd p
  have r₁ := congrArg Prod.fst r
  have r₂ := congrArg Prod.snd r
  change M₂ g v = u i x at p₁
  change M₂ h v = u j y at p₂
  change M₂ g w = M₂ (f i) x at r₁
  change M₂ h w = M₂ (f j) y at r₂
  change (M₂ g (L₇ v w t),M₂ h (L₇ v w t)) = _
  rw [selectedV7147Affine,selectedV7147Affine,p₁,p₂,r₁,r₂]

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7163Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (sur : Function.Surjective val)
    {A : Type} [Fintype A]
    (q : D → K _⦋n⦌) (sample : A → S₂ n)
    (detect : ∀ f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x),
      (∀ i, selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i)) →
      (U₆ K).app (op ⦋n⦌) (q (val f)) = SSet.yonedaEquiv f.map)
    (fixOne : ∀ (f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)) i,
      selectedV7128Eval f.map (sample i) ≠ R₇ K (q (val f)) (sample i) →
      ∃ g, val g = val f ∧ selectedV7128Eval g.map (sample i) = R₇ K (q (val f)) (sample i) ∧
        ∀ j, j ≠ i → selectedV7128Eval g.map (sample j) = selectedV7128Eval f.map (sample j)) :
    Function.Bijective cmp := by
  apply selectedV7162Compare cl onto eq val cmp nat lift sur
    (fun f i => selectedV7128Eval f.map (sample i) = R₇ K (q (val f)) (sample i))
  · exact fun f h => ⟨_,detect f h⟩
  intro f i h
  obtain ⟨g,e,b,c⟩ := fixOne f i h
  refine ⟨g,e,?_,?_⟩
  · rwa [e]
  intro j l
  rw [e,c j (by rintro rfl; exact h l),l]

theorem selectedV7163Effective {A B Z : SSet.{0}} (p : A ⟶ B) (f : A ⟶ Z)
    (cover : ∀ k, Function.Surjective (p.app k))
    (agree : ∀ k (x y : A.obj k), p.app k x = p.app k y → f.app k x = f.app k y) :
    ∃! g : B ⟶ Z, p ≫ g = f := by
  choose s hs using fun k (b : B.obj k) => cover k b
  have ev (k) (x : A.obj k) : f.app k (s k (p.app k x)) = f.app k x :=
    agree k _ _ (hs k _)
  let g : B ⟶ Z :=
    { app := fun k => TypeCat.ofHom (fun b : B.obj k => f.app k (s k b))
      naturality := by
        intro k l u
        apply ConcreteCategory.hom_ext
        intro b
        change f.app l (s l (B.map u b)) = Z.map u (f.app k (s k b))
        have hp : p.app l (A.map u (s k b)) = B.map u b := by
          exact (ConcreteCategory.congr_hom (p.naturality u) (s k b)).trans
            (congrArg (B.map u) (hs k b))
        exact (agree l _ _ ((hs l _).trans hp.symm)).trans
          (ConcreteCategory.congr_hom (f.naturality u) (s k b)) }
  refine ⟨g,(selectedV7162Observe _ _).mpr ev,?_⟩
  intro h e
  apply (selectedV7162Observe _ _).mpr
  intro k b
  obtain ⟨x,rfl⟩ := cover k b
  exact ((selectedV7162Observe _ _).mp e k x).trans (ev k x).symm

#print axioms selectedV7163Vertex
#print axioms selectedV7163Rotations
#print axioms selectedV7163Transport
#print axioms selectedV7163OrbitWord
#print axioms selectedV7163Endpoints
#print axioms selectedV7163Flip
#print axioms selectedV7163Third
#print axioms selectedV7163Descent
#print axioms selectedV7163Correction
#print axioms selectedV7163Kernel
#print axioms selectedV7163Approx
#print axioms selectedV7163Compare
#print axioms selectedV7163Effective
end
end KUOS.Architecture.QiC60KanV7163
