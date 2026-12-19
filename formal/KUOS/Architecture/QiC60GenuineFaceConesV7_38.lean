import KUOS.Architecture.QiC60EdgeEntranceV7_37

/-! Genuine face cones and simultaneous entrance filling. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section



variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b)



variable (D : SelectedV721Object A B)

/-- A cone in the actual face path category. Every leg keeps all the flags
of P and every path factor. Restriction composition needs transport. -/
def selectedV738Cone (P : Polygon)
    (V : SelectedV688Space (selectedV700Site (Site.face P)) A B) :=
  {l : ∀ (s : Site) (i : s ≤ Site.face P),
      V ⟶ (selectedV706Restrict A B i).obj (D.family s) //
    ∀ (s t : Site) (h : s ≤ t) (k : t ≤ Site.face P),
      l s (le_trans h k) ≫ (selectedV720Transport A B D.family h k).inv ≫
        (selectedV706Restrict A B k).map (D.glue s t h) = l t k}

variable {X : SelectedV721Object A B}
variable (z : selectedV720Zero A B X.family X.glue)

theorem selectedV738Square {s t u : Site} (h : s ≤ t) (k : t ≤ u)
    (f : X.family s ⟶ D.family s) (g : X.family t ⟶ D.family t)
    (l : X.family u ⟶ (selectedV706Restrict A B (le_trans h k)).obj (D.family s))
    (m : X.family u ⟶ (selectedV706Restrict A B k).obj (D.family t))
    (hf : (selectedV706Restrict A B (le_trans h k)).map f = X.glue s u (le_trans h k) ≫ l)
    (hg : (selectedV706Restrict A B k).map g = X.glue t u k ≫ m)
    (hz : selectedV720Zero A B X.family X.glue) :
    (selectedV706Restrict A B k).map
        ((selectedV706Restrict A B h).map f ≫ D.glue s t h) =
      (selectedV706Restrict A B k).map (X.glue s t h ≫ g) ↔
    l ≫ (selectedV720Transport A B D.family h k).inv ≫
      (selectedV706Restrict A B k).map (D.glue s t h) = m := by
  letI := (selectedV720Iso A B X.family X.glue).mp hz s u (le_trans h k)
  have hn : (selectedV706Restrict A B k).map ((selectedV706Restrict A B h).map f) ≫
      (selectedV720Transport A B D.family h k).hom =
      (selectedV720Transport A B X.family h k).hom ≫
        (selectedV706Restrict A B (le_trans h k)).map f :=
    selectedV727Natural (selectedV706Compose A B h k) f
  have H := (Iso.eq_comp_inv (selectedV720Transport A B D.family h k)).mpr hn
  rw [Functor.map_comp, Functor.map_comp, H, hf, hg, ← Category.assoc
    ((selectedV706Restrict A B k).map (X.glue s t h)), X.coherent s t u h k]
  simp only [Category.assoc, cancel_epi]

def selectedV738Leg (f : X ⟶ D) (P : Polygon) (s : Site) (i : s ≤ Site.face P)
    (hz : selectedV720Zero A B X.family X.glue) :
    X.family (Site.face P) ⟶ (selectedV706Restrict A B i).obj (D.family s) :=
  letI := (selectedV720Iso A B X.family X.glue).mp hz _ _ i
  inv (X.glue _ _ i) ≫ (selectedV706Restrict A B i).map (f.val s)

theorem selectedV738Recover (f : X ⟶ D) (P : Polygon) (s : Site) (i : s ≤ Site.face P) :
    (selectedV706Restrict A B i).map (f.val s) =
      X.glue _ _ i ≫ selectedV738Leg A B D f P s i z := by
  letI := (selectedV720Iso A B X.family X.glue).mp z _ _ i
  unfold selectedV738Leg
  rw [IsIso.hom_inv_id_assoc]

def selectedV738Extract (f : X ⟶ D) (P : Polygon)
    (hz : selectedV720Zero A B X.family X.glue) :
    selectedV738Cone A B D P (X.family (Site.face P)) :=
  ⟨fun s i => selectedV738Leg A B D f P s i hz, fun s t h k =>
    (selectedV738Square A B D (X := X) h k (f.val s) (f.val t) _ _
      (selectedV738Recover A B D hz f P s (le_trans h k))
      (selectedV738Recover A B D hz f P t k) hz).mp
        (congrArg (fun w => (selectedV706Restrict A B k).map w) (f.property s t h))⟩

theorem selectedV738Lift
    (l : ∀ P, selectedV738Cone A B D P (X.family (Site.face P)))
    (hz : selectedV720Zero A B X.family X.glue) :
    ∃! f : X ⟶ D, ∀ (P : Polygon) (s : Site) (i : s ≤ Site.face P),
      (selectedV706Restrict A B i).map (f.val s) = X.glue _ _ i ≫ (l P).val s i := by
  obtain ⟨p,hp,_⟩ := selectedV707Comparison A B X.family (fun i j h => Or.inl ⟨X.glue i j h⟩)
  obtain ⟨q,hq,_⟩ := selectedV707Comparison A B D.family (fun i j h => Or.inl ⟨D.glue i j h⟩)
  let P₀ : Polygon := .pentagon .north
  have ep : p = q := (hp (Site.face P₀)).symm.trans
    ((selectedV688ShapeHom (selectedV700Site (Site.face P₀))
      ((l P₀).val (Site.face P₀) le_rfl)).trans (hq (Site.face P₀)))
  have aux (s : Site) := (selectedV727Faces A B s (X.family s) (D.family s)
    ((hp s).trans (ep.trans (hq s).symm))
    (fun P k => X.glue _ _ k ≫ (l P).val s k)).exists
  choose r hr using aux
  have hc : selectedV719Compatible A B X.glue D.glue r := by
    intro s t h
    apply selectedV727Local A B t
    intro P k
    exact (selectedV738Square A B D (X := X) h k (r s) (r t) _ _
      (hr s P (le_trans h k)) (hr t P k) hz).mpr ((l P).property s t h k)
  refine ⟨⟨r,hc⟩, fun P s i => hr s P i, ?_⟩
  intro f hf
  apply Subtype.ext
  funext s
  exact selectedV727Local A B s (f.val s) (r s)
    (fun P i => (hf P s i).trans (hr s P i).symm)


theorem selectedV738Realize
    (l : ∀ P, selectedV738Cone A B D P (X.family (Site.face P)))
    (hz : selectedV720Zero A B X.family X.glue) :
    ∃! f : X ⟶ D, (fun P => selectedV738Extract A B D f P hz) = l := by
  obtain ⟨f,hf,uf⟩ := selectedV738Lift A B D (X := X) l hz
  refine ⟨f, ?_, ?_⟩
  · funext P
    apply Subtype.ext
    funext s i
    letI := (selectedV720Iso A B X.family X.glue).mp hz _ _ i
    apply (cancel_epi (X.glue _ _ i)).mp
    exact (selectedV738Recover A B D hz f P s i).symm.trans (hf P s i)
  · intro g hg
    apply uf
    intro P s i
    have eq : (selectedV738Extract A B D g P hz).val s i = (l P).val s i :=
      congrArg (fun w : selectedV738Cone A B D P (X.family (Site.face P)) =>
        w.val s i) (congrFun hg P)
    exact (selectedV738Recover A B D hz g P s i).trans
      (congrArg (fun u => X.glue _ _ i ≫ u) eq)

def selectedV738Equiv (T : SelectedV721Object A B)
    (hz : selectedV720Zero A B T.family T.glue) :
    (T ⟶ D) ≃ (∀ P, selectedV738Cone A B D P (T.family (Site.face P))) :=
  Equiv.ofBijective (fun f P => selectedV738Extract A B D f P hz)
    ⟨fun _ g h => (selectedV738Realize A B D (X := T)
      (fun P => selectedV738Extract A B D g P hz) hz).unique h rfl,
      fun l => (selectedV738Realize A B D (X := T) l hz).exists⟩

local notation "R₈" => selectedV722Comparison A B

theorem selectedV738Assemble
    (V : ∀ P : Polygon, SelectedV688Space (selectedV700Site (Site.face P)) A B)
    (l : ∀ P, selectedV738Cone A B D P (V P)) :
    ∃ U, ∀ P, ((R₈).obj U).family (Site.face P) = V P := by
  obtain ⟨p,hp,_⟩ := selectedV707Comparison A B D.family (fun i j h => Or.inl ⟨D.glue i j h⟩)
  have shape (P : Polygon) : (V P).1 = p :=
    (selectedV688ShapeHom (selectedV700Site (Site.face P))
      ((l P).val (Site.face P) le_rfl)).trans (hp (Site.face P))
  have aux (P : Polygon) : ∃ x : selectedV688Fibre (selectedV700Site (Site.face P)) p,
      (⟨p,x⟩ : SelectedV688Space (selectedV700Site (Site.face P)) A B) = V P := by
    have h := shape P
    generalize V P = W at h ⊢
    rcases W with ⟨q,y⟩
    change q = p at h
    subst q
    exact ⟨y,rfl⟩
  choose x hx using aux
  refine ⟨⟨p,selectedV702Glue p x⟩, fun P => ?_⟩
  exact (congrArg (fun w : selectedV688Fibre (selectedV700Site (Site.face P)) p =>
    (⟨p,w⟩ : SelectedV688Space (selectedV700Site (Site.face P)) A B))
    (selectedV702Right p x P)).trans (hx P)

theorem selectedV738Entrance :
    (∃ U, Nonempty ((R₈).obj U ⟶ D)) ↔
      ∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B D P V) := by
  constructor
  · rintro ⟨U,⟨f⟩⟩ P
    exact ⟨_,⟨selectedV738Extract A B D f P (selectedV727Zero A B U)⟩⟩
  · intro h
    choose V hv using h
    let l := fun P => Classical.choice (hv P)
    obtain ⟨U,hu⟩ := selectedV738Assemble A B D V l
    refine ⟨U,⟨(selectedV738Equiv A B D _ (selectedV727Zero A B U)).symm ?_⟩⟩
    intro P
    rw [hu P]
    exact l P

theorem selectedV738Obstruction :
    (∀ U, IsEmpty ((R₈).obj U ⟶ D)) ↔
      ∃ P : Polygon, ∀ V, IsEmpty (selectedV738Cone A B D P V) := by
  classical
  simp only [← not_nonempty_iff, ← not_exists]
  exact (not_congr (selectedV738Entrance A B D)).trans not_forall

def selectedV738Terminal (P : Polygon)
    {V : SelectedV688Space (selectedV700Site (Site.face P)) A B}
    (c : selectedV738Cone A B D P V) : Prop :=
  ∀ W, ∀ l : selectedV738Cone A B D P W,
    ∃! g : W ⟶ V, ∀ (s : Site) (i : s ≤ Site.face P), g ≫ c.val s i = l.val s i

theorem selectedV738Comp {Y : SelectedV721Object A B}
    (hz : selectedV720Zero A B X.family X.glue)
    (hy : selectedV720Zero A B Y.family Y.glue)
    (u : X ⟶ Y) (f : Y ⟶ D) (P : Polygon) (s : Site) (i : s ≤ Site.face P) :
    (selectedV738Extract A B D (u ≫ f) P hz).val s i =
      u.val (Site.face P) ≫ (selectedV738Extract A B D f P hy).val s i := by
  letI := (selectedV720Iso A B X.family X.glue).mp hz _ _ i
  apply (cancel_epi (X.glue _ _ i)).mp
  change X.glue _ _ i ≫ selectedV738Leg A B D (u ≫ f) P s i hz =
    X.glue _ _ i ≫ u.val (Site.face P) ≫ selectedV738Leg A B D f P s i hy
  rw [← selectedV738Recover A B D hz (u ≫ f) P s i, ← Category.assoc,
    ← u.property s _ i, Category.assoc, ← selectedV738Recover A B D hy f P s i]
  exact (selectedV706Restrict A B i).map_comp (u.val s) (f.val s)


theorem selectedV738TerminalLift {Y : SelectedV721Object A B}
    (hz : selectedV720Zero A B X.family X.glue)
    (hy : selectedV720Zero A B Y.family Y.glue)
    (r : Y ⟶ D)
    (term : ∀ P, selectedV738Terminal A B D P (selectedV738Extract A B D r P hy))
    (f : X ⟶ D) : ∃! u : X ⟶ Y, u ≫ r = f := by
  have aux (P : Polygon) := term P _ (selectedV738Extract A B D f P hz)
  choose g hg using fun P => (aux P).exists
  obtain ⟨u,hu,uu⟩ := selectedV727Lift A B (X := X) (Y := Y) hy g
  refine ⟨u, ?_, ?_⟩
  · apply (selectedV738Equiv A B D X hz).injective
    funext P
    apply Subtype.ext
    funext s i
    exact (selectedV738Comp A B D hz hy u r P s i).trans
      ((congrArg (fun w => w ≫ (selectedV738Extract A B D r P hy).val s i)
        (hu P)).trans (hg P s i))
  · intro v hv
    apply uu
    intro P
    refine (aux P).unique ?_ (hg P)
    intro s i
    exact (selectedV738Comp A B D hz hy v r P s i).symm.trans
      (congrArg (fun w : X ⟶ D => (selectedV738Extract A B D w P hz).val s i) hv)

theorem selectedV738Universal
    (h : ∀ P : Polygon, ∃ V, ∃ c : selectedV738Cone A B D P V,
      selectedV738Terminal A B D P c) :
    ∃ G, ∃ r : (R₈).obj G ⟶ D, ∀ U, ∀ f : (R₈).obj U ⟶ D,
      ∃! g : U ⟶ G, (R₈).map g ≫ r = f := by
  choose V c hc using h
  obtain ⟨G,hG⟩ := selectedV738Assemble A B D V c
  have aux (P : Polygon) : ∃ l : selectedV738Cone A B D P (((R₈).obj G).family (Site.face P)),
      selectedV738Terminal A B D P l := by
    rw [hG P]
    exact ⟨c P,hc P⟩
  choose l hl using aux
  have hz := selectedV727Zero A B G
  obtain ⟨r,hr,_⟩ := selectedV738Realize A B D (X := (R₈).obj G) l hz
  have ht (P : Polygon) : selectedV738Terminal A B D P (selectedV738Extract A B D r P hz) := by
    have e : selectedV738Extract A B D r P hz = l P := congrFun hr P
    rw [e]
    exact hl P
  refine ⟨G,r,?_⟩
  intro U f
  obtain ⟨u,hu,uu⟩ := selectedV738TerminalLift A B D (selectedV727Zero A B U) hz r ht f
  let F := selectedV723Full A B
  refine ⟨F.preimage u, ?_, ?_⟩
  · exact (congrArg (fun w => w ≫ r) (F.map_preimage u)).trans hu
  · intro g hg
    exact (F.preimage_map g).symm.trans (congrArg F.preimage (uu _ hg))

#print axioms selectedV738Cone
#print axioms selectedV738Square
#print axioms selectedV738Leg
#print axioms selectedV738Recover
#print axioms selectedV738Extract
#print axioms selectedV738Lift
#print axioms selectedV738Realize
#print axioms selectedV738Equiv
#print axioms selectedV738Assemble
#print axioms selectedV738Entrance
#print axioms selectedV738Obstruction
#print axioms selectedV738Terminal
#print axioms selectedV738Comp
#print axioms selectedV738TerminalLift
#print axioms selectedV738Universal
end
end KUOS.Architecture.QiC60SharedEdgeV738
