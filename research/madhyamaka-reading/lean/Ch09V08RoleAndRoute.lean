/- MMK 9.8: synthetic model only. No claim about perception or svabhava. -/
namespace Madhyamaka.Ch09V08

inductive Role where | seeing | hearing | feeling
inductive Route where | eye | ear

structure Episode where
  person : Nat
  time : Nat
  role : Role

abbrev Occurs (e : Episode) (r : Role) : Prop := e.role = r
abbrev SameBearer (a b : Episode) : Prop := a.person = b.person

def RoleBridge : Prop :=
  ∀ (a b : Episode) (r : Role), SameBearer a b → Occurs a r → Occurs b r

def RouteBridge (works : Episode → Route → Role → Prop) : Prop :=
  ∀ (a b : Episode) (i j : Route) (r : Role),
    SameBearer a b → works a i r → works b j r

def EarlierThanBoth (t : Nat) (a b : Episode) : Prop := t < a.time ∧ t < b.time

def seeEvent : Episode := ⟨7, 1, .seeing⟩
def hearEvent : Episode := ⟨7, 2, .hearing⟩

def routeAllows : Route → Role → Bool
  | .eye, .seeing => true
  | .eye, .hearing => false
  | .eye, .feeling => false
  | .ear, .seeing => false
  | .ear, .hearing => true
  | .ear, .feeling => false

def routed (e : Episode) (i : Route) (r : Role) : Prop :=
  Occurs e r ∧ routeAllows i r = true

theorem same_bearer_different_local_roles :
    SameBearer seeEvent hearEvent ∧ Occurs seeEvent .seeing ∧
    Occurs hearEvent .hearing ∧ ¬ Occurs hearEvent .seeing := by
  exact ⟨rfl, rfl, rfl, fun h => Role.noConfusion h⟩

theorem role_bridge_conflicts_with_local_negative
    {a b : Episode} {r : Role} (same : SameBearer a b)
    (here : Occurs a r) (notThere : ¬ Occurs b r) : ¬ RoleBridge :=
  fun bridge => notThere (bridge a b r same here)

theorem route_bridge_conflicts_with_local_negative
    {works : Episode → Route → Role → Prop} {a b : Episode} {i j : Route} {r : Role}
    (same : SameBearer a b) (here : works a i r) (notThere : ¬ works b j r) :
    ¬ RouteBridge works :=
  fun bridge => notThere (bridge a b i j r same here)

theorem unchanged_person_can_lack_cross_route :
    routed hearEvent .ear .hearing ∧ ¬ routed hearEvent .eye .hearing :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion (show false = true from h.2)⟩

theorem pure_route_change_already_breaks_the_bridge : ¬ RouteBridge routed :=
  route_bridge_conflicts_with_local_negative (a := hearEvent) (b := hearEvent)
    (i := .ear) (j := .eye) (r := .hearing) rfl
    unchanged_person_can_lack_cross_route.1 unchanged_person_can_lack_cross_route.2

theorem same_bearer_does_not_determine_candidate_precedence :
    SameBearer seeEvent hearEvent ∧ EarlierThanBoth 0 seeEvent hearEvent ∧
    ¬ EarlierThanBoth 1 seeEvent hearEvent := by
  refine ⟨rfl, ⟨by decide, by decide⟩, ?_⟩
  intro h
  exact (by decide : ¬ (1 < 1)) h.1

structure PriorHypothesis where
  proposedTime : Nat
  independent : Bool

def projection (_ : PriorHypothesis) : Episode × Episode := (seeEvent, hearEvent)

theorem same_observations_do_not_decide_independence_even_when_prior :
    let x : PriorHypothesis := ⟨0, true⟩
    let y : PriorHypothesis := ⟨0, false⟩
    projection x = projection y ∧ EarlierThanBoth x.proposedTime seeEvent hearEvent ∧
    EarlierThanBoth y.proposedTime seeEvent hearEvent ∧ x.independent ≠ y.independent := by
  exact ⟨rfl, ⟨by decide, by decide⟩, ⟨by decide, by decide⟩, by decide⟩

def HistoricallySeen (es : List Episode) (e : Episode) : Prop :=
  ∃ a, a ∈ es ∧ SameBearer a e ∧ a.time < e.time ∧ Occurs a .seeing

theorem remembered_role_does_not_assert_current_action :
    HistoricallySeen [seeEvent] hearEvent ∧ ¬ Occurs hearEvent .seeing := by
  exact ⟨⟨seeEvent, List.Mem.head [], rfl, by decide, rfl⟩,
    same_bearer_different_local_roles.2.2.2⟩

theorem prior_independence_does_not_grant_route_freedom :
    let h : PriorHypothesis := ⟨0, true⟩
    EarlierThanBoth h.proposedTime seeEvent hearEvent ∧ h.independent = true ∧
      ¬ RouteBridge routed :=
  ⟨⟨by decide, by decide⟩, rfl, pure_route_change_already_breaks_the_bridge⟩

-- Finite occupancy and relations to channels are different predicates.
def occupies (site : Nat) : Prop := site = 0
def related (_ : Route) : Prop := True

theorem nonubiquitous_stationary_bearer_can_relate_to_both_routes :
    (∃ site : Nat, ¬ occupies site) ∧ related .eye ∧ related .ear ∧
      ¬ (∃ a b : Nat, occupies a ∧ occupies b ∧ a ≠ b) := by
  refine ⟨⟨1, by change 1 ≠ 0; decide⟩, trivial, trivial, ?_⟩
  rintro ⟨a, b, ha, hb, different⟩
  exact different (ha.trans hb.symm)

def supportsNegative (o : Option Bool) : Prop := o = some false

theorem missing_route_observation_is_not_documented_failure :
    ¬ supportsNegative none ∧ supportsNegative (some false) :=
  ⟨by change (none : Option Bool) ≠ some false; decide, rfl⟩

end Madhyamaka.Ch09V08

#print axioms Madhyamaka.Ch09V08.same_bearer_different_local_roles
#print axioms Madhyamaka.Ch09V08.role_bridge_conflicts_with_local_negative
#print axioms Madhyamaka.Ch09V08.route_bridge_conflicts_with_local_negative
#print axioms Madhyamaka.Ch09V08.unchanged_person_can_lack_cross_route
#print axioms Madhyamaka.Ch09V08.pure_route_change_already_breaks_the_bridge
#print axioms Madhyamaka.Ch09V08.same_bearer_does_not_determine_candidate_precedence
#print axioms Madhyamaka.Ch09V08.same_observations_do_not_decide_independence_even_when_prior
#print axioms Madhyamaka.Ch09V08.remembered_role_does_not_assert_current_action
#print axioms Madhyamaka.Ch09V08.prior_independence_does_not_grant_route_freedom
#print axioms Madhyamaka.Ch09V08.nonubiquitous_stationary_bearer_can_relate_to_both_routes
#print axioms Madhyamaka.Ch09V08.missing_route_observation_is_not_documented_failure
