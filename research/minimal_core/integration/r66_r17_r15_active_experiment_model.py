"""R15 finite, one-step Bayesian experimental design for observer research.

This pure module does not read files, clocks, the environment, or native state.
Its caller must validate and bind source bytes, receipts, workload, and runner
identity. A finite Gaussian-to-categorical observation model is a declared
research assumption, not a calibrated account of CPU time. Information gain
selects a proposed observation; it never qualifies an optimization or grants
permission. The retained active-inference kernel is not changed or imitated.

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

import bisect
import hashlib
import itertools
import json
import math
import statistics


COHORTS = ("normal-observed", "normal-reversed",
           "optimized-observed", "optimized-reversed")
ACTION_IDS = ("ANCHOR", "LONG_LIFETIME", "MORE_REPORTS")
ACTION_SPECS = {
    "ANCHOR": {"exact_replays": 64, "report_snapshots": 2},
    "LONG_LIFETIME": {"exact_replays": 256, "report_snapshots": 2},
    "MORE_REPORTS": {"exact_replays": 64, "report_snapshots": 5},
}
INTERCEPT_GRID = (-.25, -.125, -.05, 0., .05, .125, .25)
REPLAY_GRID = (-.15, -.075, -.03, 0., .03, .075, .15)
REPORT_GRID = (-.05, -.02, 0., .02, .05)
STATES = tuple(itertools.product(INTERCEPT_GRID, REPLAY_GRID, REPORT_GRID))
BIN_EDGES = (-.5, -.25, -.1, -.05, -.02, 0., .02, .05, .1, .25, .5)
BIN_COUNT = len(BIN_EDGES) + 1
MAIN_NOISE_SD_MULTIPLIER = 2.
NOISE_FLOOR = .02
MAIN_COST_WEIGHT = .1
ADDITIONAL_CPU_BUDGET_NS = 90_000_000_000
LOW_PREDICTIVE_MASS = .01
IDENTITY_TOLERANCE = 2e-10
SELECTION_TOLERANCE = 1e-12
PLAN_SCHEMA = "r66-r17-r15-active-experiment-plan-v1"
UPDATE_SCHEMA = "r66-r17-r15-active-experiment-update-v1"
FLAGS = dict(authority=False, execution_permission=False,
    production_activation=False, performance_certified=False,
    current_main_certified=False, independent_runner_certified=False,
    native_cycle_executed=False, native_cycle_adoption=False,
    full_original_native_oracle_completed=False, headroom_135_certified=False,
    native_selection_changed=False, serializer_selection_changed=False,
    automatic_optimization_adoption=False, grants_execution_authority=False,
    grants_truth_authority=False, historical_environment_substituted=False,
    historical_clock_substituted=False, current_reads_skipped=False,
    future_only=True, current_native_execution_eligibility="HOLD")


def need(condition, reason):
    if not condition:
        raise ValueError("r66r17r15_model:" + reason)


def raw(value):
    try:
        return (json.dumps(value, sort_keys=True, ensure_ascii=False,
                           separators=(",", ":"), allow_nan=False) + "\n").encode()
    except (ValueError, TypeError) as error:
        raise ValueError("r66r17r15_model:finite_JSON") from error


def digest(value):
    return hashlib.sha256(raw(value)).hexdigest()


def _copy(value):
    return json.loads(raw(value))


def _number(value, label):
    need(type(value) in (int, float), label)
    try:
        result = float(value)
    except (ValueError, OverflowError) as error:
        raise ValueError("r66r17r15_model:" + label) from error
    need(math.isfinite(result), label)
    return result


def _positive_ns(value, label):
    need(type(value) is int and value > 0, label)
    _number(value, label)
    return value


def _distribution(values, label):
    need(type(values) in (tuple, list) and len(values) > 0, label + ":shape")
    numbers = tuple(_number(value, label + ":finite") for value in values)
    need(all(value >= 0 for value in numbers), label + ":negative")
    need(math.isclose(math.fsum(numbers), 1., rel_tol=0., abs_tol=1e-10),
         label + ":normalization")
    return numbers


def entropy(probabilities):
    probabilities = _distribution(probabilities, "entropy_distribution")
    return -math.fsum(value * math.log(value) for value in probabilities if value > 0)


def kl_divergence(p, q):
    p, q = (_distribution(values, "KL_distribution") for values in (p, q))
    need(len(p) == len(q), "KL_shape")
    need(all(not a or b > 0 for a, b in zip(p, q)), "KL_zero_support")
    result = math.fsum(a * (math.log(a) - math.log(b)) for a, b in zip(p, q) if a > 0)
    need(result >= -IDENTITY_TOLERANCE, "KL_negative_beyond_roundoff")
    return result


def bayes_update(prior, likelihood_of_observation):
    prior = _distribution(prior, "Bayes_prior")
    need(type(likelihood_of_observation) in (list, tuple)
         and len(prior) == len(likelihood_of_observation), "Bayes_shape")
    likelihood = tuple(_number(x, "Bayes_likelihood_finite")
                       for x in likelihood_of_observation)
    need(all(0 <= x <= 1 for x in likelihood), "Bayes_likelihood_range")
    weights = tuple(p * value for p, value in zip(prior, likelihood))
    mass = math.fsum(weights)
    need(mass > 0, "Bayes_observation_has_zero_predictive_support")
    posterior = tuple(value / mass for value in weights)
    _distribution(posterior, "Bayes_posterior")
    return posterior, mass


def _identity(left, right, label):
    need(math.isclose(left, right, rel_tol=IDENTITY_TOLERANCE,
                      abs_tol=IDENTITY_TOLERANCE), label)


def information_metrics(posterior, likelihood, preferences=None):
    """Exactly enumerate a finite joint; zero-probability outcomes contribute 0."""
    posterior = _distribution(posterior, "information_posterior")
    need(type(likelihood) in (tuple, list) and len(likelihood) == len(posterior),
         "information_state_shape")
    likelihood = tuple(_distribution(row, "information_likelihood") for row in likelihood)
    size = len(likelihood[0])
    need(all(len(row) == size for row in likelihood), "information_outcome_shape")
    if preferences is None:
        preferences = (1. / size,) * size
    preferences = _distribution(preferences, "information_preferences")
    need(len(preferences) == size, "preference_shape")
    predictive = tuple(math.fsum(p * row[j] for p, row in zip(posterior, likelihood))
                       for j in range(size))
    _distribution(predictive, "predictive_distribution")
    expected_kl, expected_entropy = [], []
    for j, mass in enumerate(predictive):
        if mass == 0:
            continue
        after, recomputed_mass = bayes_update(posterior, [row[j] for row in likelihood])
        _identity(mass, recomputed_mass, "predictive_Bayes_mass")
        expected_kl.append(mass * kl_divergence(after, posterior))
        expected_entropy.append(mass * entropy(after))
    eig = math.fsum(expected_kl)
    expected_posterior_entropy = math.fsum(expected_entropy)
    prior_entropy = entropy(posterior)
    entropy_difference = prior_entropy - expected_posterior_entropy
    mutual_information = math.fsum(
        p * value * (math.log(value) - math.log(predictive[j]))
        for p, row in zip(posterior, likelihood) if p > 0
        for j, value in enumerate(row) if value > 0)
    _identity(eig, entropy_difference, "EIG_entropy_difference")
    _identity(eig, mutual_information, "EIG_mutual_information")
    risk = kl_divergence(predictive, preferences)
    ambiguity = math.fsum(p * entropy(row) for p, row in zip(posterior, likelihood))
    need(all(not q or c > 0 for q, c in zip(predictive, preferences)),
         "preference_zero_support")
    cross_entropy = -math.fsum(q * math.log(c) for q, c in zip(predictive, preferences) if q > 0)
    efe_risk_ambiguity = risk + ambiguity
    efe_cross_entropy_information = cross_entropy - mutual_information
    _identity(efe_risk_ambiguity, efe_cross_entropy_information, "EFE_two_decompositions")
    return dict(predictive_probabilities=list(predictive),
        posterior_entropy_nats=prior_entropy,
        expected_posterior_entropy_nats=expected_posterior_entropy,
        expected_information_gain_nats=eig,
        entropy_difference_nats=entropy_difference, mutual_information_nats=mutual_information,
        outcome_risk_nats=risk, ambiguity_nats=ambiguity,
        preference_cross_entropy_nats=cross_entropy,
        efe_risk_plus_ambiguity_nats=efe_risk_ambiguity,
        efe_cross_entropy_minus_information_nats=efe_cross_entropy_information,
        identities_verified=True, information_gain_subtracted_twice=False)


def outcome_bin(value):
    return bisect.bisect_right(BIN_EDGES, _number(value, "outcome_finite"))


def categorical_normal(mean, sigma):
    """Stable CDF differences, using survival functions for positive tails."""
    mean, sigma = _number(mean, "mean_finite"), _number(sigma, "sigma_finite")
    need(sigma > 0, "sigma_positive")
    bounds = (None,) + BIN_EDGES + (None,)
    masses = []
    for lo, hi in zip(bounds, bounds[1:]):
        lower = None if lo is None else (lo - mean) / sigma
        upper = None if hi is None else (hi - mean) / sigma
        if lower is None:
            mass = .5 * math.erfc(-upper / math.sqrt(2.))
        elif upper is None:
            mass = .5 * math.erfc(lower / math.sqrt(2.))
        elif lower >= 0:
            mass = .5 * (math.erfc(lower / math.sqrt(2.)) - math.erfc(upper / math.sqrt(2.)))
        elif upper <= 0:
            mass = .5 * (math.erfc(-upper / math.sqrt(2.)) - math.erfc(-lower / math.sqrt(2.)))
        else:
            mass = .5 * (math.erf(upper / math.sqrt(2.)) - math.erf(lower / math.sqrt(2.)))
        need(math.isfinite(mass) and mass >= 0, "normal_CDF_mass")
        masses.append(mass)
    total = math.fsum(masses)
    need(total > 0, "normal_CDF_zero_support")
    result = tuple(value / total for value in masses)
    _distribution(result, "normal_CDF_distribution")
    return result


def action_features(action):
    need(action in ACTION_IDS, "unknown_measurement_action")
    spec = ACTION_SPECS[action]
    return (1., (spec["exact_replays"] - 64) / 64., float(spec["report_snapshots"] - 2))


def _likelihood(action, sigma):
    features = action_features(action)
    return tuple(categorical_normal(math.fsum(t * x for t, x in zip(state, features)), sigma)
                 for state in STATES)


def _prior(kind):
    need(kind in ("uniform", "zero_slopes"), "unknown_prior_design")
    weights = [1. if kind == "uniform" or state[1] == state[2] == 0. else 0. for state in STATES]
    total = math.fsum(weights)
    return tuple(value / total for value in weights)


def _cohorts(value):
    need(type(value) is dict and set(value) == set(COHORTS), "four_cohort_domain")
    result = _copy(value)
    for key, row in result.items():
        need(type(row) is dict, "cohort_object:" + key)
        _positive_ns(row.get("baseline_median_total_ns"), "positive_baseline:" + key)
        differences = row.get("paired_total_differences_ns")
        need(type(differences) is list and len(differences) == 6
             and all(type(item) is int for item in differences), "six_integer_paired_differences:" + key)
        if row.get("actual_cpu_ns") is not None:
            _positive_ns(row["actual_cpu_ns"], "actual_CPU:" + key)
    return result


def _costs(value):
    need(type(value) is dict, "cost_prediction_object")
    result = _copy(value)
    _positive_ns(result.get("anchor_cpu_ns"), "anchor_CPU_normalizer")
    need(type(result.get("actions")) is dict and set(result["actions"]) == set(ACTION_IDS),
         "cost_action_domain")
    for action, row in result["actions"].items():
        need(type(row) is dict, "cost_action_object")
        _positive_ns(row.get("predicted_cpu_ns"), "positive_predicted_CPU:" + action)
    return result


def _context(value):
    need(type(value) is dict, "context_object")
    return _copy(value)


def _fit(cohorts, prior_kind, noise_sd_multiplier):
    prior = _prior(prior_kind)
    fitted = {}
    for key in COHORTS:
        row = cohorts[key]
        baseline = row["baseline_median_total_ns"]
        differences = row["paired_total_differences_ns"]
        sample_sd = statistics.stdev(differences)
        sigma = max(NOISE_FLOOR, noise_sd_multiplier * sample_sd / baseline)
        median = float(statistics.median(differences))
        observation = median / baseline
        index = outcome_bin(observation)
        likelihood = _likelihood("ANCHOR", sigma)
        posterior, mass = bayes_update(prior, [row[index] for row in likelihood])
        fitted[key] = dict(anchor_baseline_median_total_ns=baseline,
            anchor_paired_difference_median_ns=median, pair_sample_sd_ns=sample_sd,
            normalized_anchor_observation=observation, observation_bin=index,
            sigma=sigma, noise_sd_multiplier=noise_sd_multiplier,
            prior_predictive_mass=mass,
            anchor_low_predictive_mass=mass < LOW_PREDICTIVE_MASS,
            prior_probabilities=list(prior), posterior_probabilities=list(posterior),
            prior_entropy_nats=entropy(prior), posterior_entropy_nats=entropy(posterior),
            paired_round_count=6, likelihood_observation_count=1,
            six_rounds_treated_as_independent_observations=False,
            noise_divided_by_sqrt_six=False)
    return fitted


def _action_information(fitted):
    result = {}
    for action in ACTION_IDS:
        per_cohort = {key: information_metrics(row["posterior_probabilities"],
                         _likelihood(action, row["sigma"])) for key, row in fitted.items()}
        result[action] = dict(cohorts=per_cohort,
            total_expected_information_gain_nats=math.fsum(
                row["expected_information_gain_nats"] for row in per_cohort.values()))
    return result


def _select(information, costs, cost_weight):
    choices = {}
    selected, best = "STOP", 0.
    for action in ACTION_IDS:
        predicted_cpu = costs["actions"][action]["predicted_cpu_ns"]
        relative_cpu = predicted_cpu / costs["anchor_cpu_ns"]
        eig = information[action]["total_expected_information_gain_nats"]
        utility = eig - cost_weight * relative_cpu
        admissible = predicted_cpu <= ADDITIONAL_CPU_BUDGET_NS
        choices[action] = dict(expected_information_gain_nats=eig,
            predicted_cpu_ns=predicted_cpu, cost_relative_to_anchor=relative_cpu,
            cost_penalty_nats=cost_weight * relative_cpu, utility_nats=utility,
            predicted_budget_eligible=admissible,
            obstruction=None if admissible else "PREDICTED_ADDITIONAL_CPU_BUDGET_EXCEEDED")
        if admissible and utility > best + SELECTION_TOLERANCE:
            selected, best = action, utility
    choices["STOP"] = dict(expected_information_gain_nats=0., predicted_cpu_ns=0,
        cost_relative_to_anchor=0., cost_penalty_nats=0., utility_nats=0.,
        predicted_budget_eligible=True, obstruction=None)
    return selected, choices


def _model_specification():
    return dict(model="finite_one_step_Bayesian_experimental_design",
        state_coordinates=["anchor_intercept", "per_extra_64_replays", "per_extra_report"],
        state_count=len(STATES), states=[list(state) for state in STATES],
        action_specs={key: dict(value, features=list(action_features(key)))
                      for key, value in ACTION_SPECS.items()},
        observation="median(compact_total_ns-baseline_total_ns)/original_anchor_baseline_median_ns",
        observation_bin_edges=list(BIN_EDGES), bin_count=BIN_COUNT,
        bin_convention="[-infinity,e0),[e0,e1),...,[last,+infinity)",
        likelihood="normalized Normal-CDF differences over finite outcome bins",
        sigma_formula="max(0.02, noise_sd_multiplier*sampleSD(six_pair_differences)/anchor_baseline_median)",
        primary_prior="uniform", primary_noise_sd_multiplier=MAIN_NOISE_SD_MULTIPLIER,
        primary_cost_weight=MAIN_COST_WEIGHT, noise_floor=NOISE_FLOOR,
        likelihood_observations_per_cohort=1,
        cohorts_conditionally_independent_by_design=True,
        six_rounds_independent=False, standard_error_shrinkage=False,
        outcome_preferences=[1. / BIN_COUNT] * BIN_COUNT,
        preferences_role="EFE decomposition audit only; no preferred CPU result imposed",
        objective="sum_four_cohort_EIG - lambda*predicted_CPU/anchor_CPU",
        additional_predicted_CPU_budget_ns=ADDITIONAL_CPU_BUDGET_NS,
        budget_is_prediction_not_runtime_enforcement=True,
        low_predictive_mass_threshold=LOW_PREDICTIVE_MASS,
        tie_policy="STOP on zero utility; then fixed action order within numerical tolerance",
        numerical_identity_tolerance=IDENTITY_TOLERANCE,
        numerical_selection_tolerance=SELECTION_TOLERANCE,
        noise_prior_grid_and_linearity_are_design_assumptions=True,
        likelihood_empirically_calibrated=False, extrapolation_validated=False,
        exact_enumeration_within_model=True, real_world_inference_is_conditional=True,
        original_active_inference_kernel_modified=False,
        full_active_inference_process_theory_implemented=False,
        source_receipt_runner_validation_owned_by_caller=True)


def build_plan(cohorts, cost_predictions, context):
    """Return a deterministic plan; inputs must already be source/receipt verified."""
    cohorts, cost_predictions, context = _cohorts(cohorts), _costs(cost_predictions), _context(context)
    fitted = _fit(cohorts, "uniform", MAIN_NOISE_SD_MULTIPLIER)
    information = _action_information(fitted)
    selected, choices = _select(information, cost_predictions, MAIN_COST_WEIGHT)
    sensitivity = []
    for prior_kind in ("uniform", "zero_slopes"):
        for multiplier in (1., 2., 4.):
            alternative = information if prior_kind == "uniform" and multiplier == MAIN_NOISE_SD_MULTIPLIER else \
                _action_information(_fit(cohorts, prior_kind, multiplier))
            for weight in (0., .05, .1, .25):
                alternative_selected, alternatives = _select(alternative, cost_predictions, weight)
                sensitivity.append(dict(prior=prior_kind, noise_sd_multiplier=multiplier,
                    cost_weight=weight, selected_action=alternative_selected,
                    action_scores=alternatives, agrees_with_primary=alternative_selected == selected))
    inputs = dict(cohorts=cohorts, cost_predictions=cost_predictions, context=context)
    return dict(schema=PLAN_SCHEMA, status="STOP" if selected == "STOP" else "PROPOSED_BOUNDED_OBSERVATION",
        scope="AIF-inspired one-step Bayesian experimental design",
        selected_action=selected, action_specs=_model_specification()["action_specs"],
        selected_action_is_optimization_adoption=False,
        model_specification=_model_specification(), construction_inputs=inputs,
        construction_inputs_sha256=digest(inputs), context=context,
        cohort_posteriors=fitted, action_information=information, action_scores=choices,
        sensitivity=sensitivity,
        sensitivity_consensus=all(row["agrees_with_primary"] for row in sensitivity),
        sensitivity_disagreement_changes_primary_selection=False,
        sensitivity_is_finite_not_continuous_proof=True,
        cost_predictions_are_unobserved_estimates=True,
        cost_model_empirically_calibrated=False,
        historical_partial_improvement_is_not_erased=True,
        original_optimization_adoption_gate_unchanged=True,
        unknowns=dict(native_CPU_improvement=None, exact_observer_overhead=None,
            validity_on_other_runners=None, real_world_model_calibration=None,
            causal_mechanism_identification=None), **FLAGS)


def verify_plan(plan):
    need(type(plan) is dict and plan.get("schema") == PLAN_SCHEMA, "plan_schema")
    inputs = plan.get("construction_inputs")
    need(type(inputs) is dict and set(inputs) == {"cohorts", "cost_predictions", "context"},
         "plan_construction_inputs")
    derived = build_plan(inputs["cohorts"], inputs["cost_predictions"], inputs["context"])
    need(raw(derived) == raw(plan), "plan_exact_rederivation")
    return derived


def update_with_observation(plan, new_cohorts, action, context):
    """Check the *frozen* predictive distribution before one new cohort update."""
    plan = verify_plan(plan)
    need(action in ACTION_IDS and action == plan["selected_action"], "observation_action_not_selected")
    need(plan["action_scores"][action]["predicted_budget_eligible"] is True,
         "observation_action_over_predicted_budget")
    new_cohorts, context = _cohorts(new_cohorts), _context(context)
    updates = {}
    for key in COHORTS:
        previous, row = plan["cohort_posteriors"][key], new_cohorts[key]
        denominator = previous["anchor_baseline_median_total_ns"]
        median = float(statistics.median(row["paired_total_differences_ns"]))
        normalized = median / denominator
        index = outcome_bin(normalized)
        likelihood = _likelihood(action, previous["sigma"])
        prior = previous["posterior_probabilities"]
        after, mass = bayes_update(prior, [likelihood_row[index] for likelihood_row in likelihood])
        recorded_mass = plan["action_information"][action]["cohorts"][key]["predictive_probabilities"][index]
        _identity(mass, recorded_mass, "frozen_predictive_mass_rederived")
        before_entropy, after_entropy = entropy(prior), entropy(after)
        features = action_features(action)
        predicted_mean = math.fsum(probability * math.fsum(t * x for t, x in zip(state, features))
                                   for probability, state in zip(prior, STATES))
        updates[key] = dict(anchor_baseline_median_total_ns=denominator,
            newly_observed_baseline_median_total_ns=row["baseline_median_total_ns"],
            new_baseline_used_as_normalizer=False,
            paired_difference_median_ns=median, normalized_observation=normalized,
            observation_bin=index, frozen_predictive_mass=mass,
            predictive_surprise_nats=-math.log(mass),
            model_mismatch=mass < LOW_PREDICTIVE_MASS,
            low_predictive_mass_threshold=LOW_PREDICTIVE_MASS,
            predicted_normalized_difference_mean=predicted_mean,
            observed_minus_predicted_normalized_difference=normalized - predicted_mean,
            prior_probabilities=list(prior), posterior_probabilities=list(after),
            prior_entropy_nats=before_entropy, posterior_entropy_nats=after_entropy,
            entropy_reduction_nats=before_entropy - after_entropy,
            entropy_change_clamped=False, realized_posterior_KL_nats=kl_divergence(after, prior),
            sigma=previous["sigma"], sigma_refit_after_observation=False,
            likelihood_observation_count=1, paired_round_count=6,
            original_measurement_preserved=True)
    predicted_cpu = plan["action_scores"][action]["predicted_cpu_ns"]
    actual_values = [new_cohorts[key].get("actual_cpu_ns") for key in COHORTS]
    actual_cpu = sum(actual_values) if all(value is not None for value in actual_values) else None
    mismatch = any(row["model_mismatch"] for row in updates.values())
    return dict(schema=UPDATE_SCHEMA,
        status="OBSERVATION_RECORDED_WITH_MODEL_MISMATCH" if mismatch else "OBSERVATION_RECORDED",
        scope="one new observation per cohort under the frozen finite model",
        action=action, plan_sha256=digest(plan), plan_context=plan["context"], observation_context=context,
        observation_inputs=new_cohorts, observation_inputs_sha256=digest(new_cohorts),
        cohort_updates=updates, model_mismatch_observed=mismatch,
        mismatch_is_model_warning_not_optimization_verdict=True,
        further_policy_selection_performed=False,
        cost=dict(predicted_cpu_ns=predicted_cpu, actual_cpu_ns=actual_cpu,
            actual_minus_predicted_cpu_ns=None if actual_cpu is None else actual_cpu - predicted_cpu,
            relative_prediction_error=None if actual_cpu is None else actual_cpu / predicted_cpu - 1.,
            actual_exceeds_predicted_budget=None if actual_cpu is None else actual_cpu > ADDITIONAL_CPU_BUDGET_NS,
            observation_scope="sum of supplied actual_cpu_ns for all four cohorts",
            missing_actual_cost_kept_NO_DATA=actual_cpu is None,
            predicted_cost_relabelled_as_measured=False),
        unknowns=dict(native_CPU_improvement=None, exact_observer_overhead=None,
            validity_on_other_runners=None, causal_mechanism_identification=None), **FLAGS)


def selftest():
    """Deterministic semantic tests; no real workload, file, or Native execution."""
    tests = []
    posterior, mass = bayes_update((.25, .75), (.8, .2))
    _identity(mass, .35, "selftest_Bayes_mass")
    _identity(posterior[0], 4. / 7., "selftest_Bayes_posterior")
    tests.append("exact_Bayes_fraction")
    uninformative = information_metrics((.5, .5), ((.5, .5), (.5, .5)))
    informative = information_metrics((.5, .5), ((1., 0.), (0., 1.)))
    _identity(uninformative["expected_information_gain_nats"], 0., "selftest_uninformative")
    _identity(informative["expected_information_gain_nats"], math.log(2.), "selftest_informative")
    _identity(entropy(uninformative["predictive_probabilities"]),
              entropy(informative["predictive_probabilities"]), "selftest_equal_output_entropy")
    tests.extend(("uninformative_EIG_zero", "noisy_output_is_not_information"))
    nonuniform = information_metrics((.3, .7), ((.9, .1), (.2, .8)), (.8, .2))
    need(nonuniform["identities_verified"], "selftest_nonuniform_identities")
    tests.extend(("expected_KL_equals_MI_equals_entropy_difference", "EFE_two_forms_nonuniform_preferences"))
    surprising, unused = bayes_update((.99, .01), (.01, .99))
    need(entropy((.99, .01)) - entropy(surprising) < 0, "selftest_entropy_can_increase")
    tests.append("realized_entropy_reduction_can_be_negative")
    tiny, unused = bayes_update((1e-320, 1.), (1., 0.))
    need(math.isfinite(kl_divergence(tiny, (1e-320, 1.))), "selftest_tiny_support_KL")
    tests.append("positive_tiny_support_KL_does_not_overflow")
    for mean in (-.7, 0., .7):
        _distribution(categorical_normal(mean, .02), "selftest_normal_tails")
    need(categorical_normal(0., .02)[-1] > 0, "selftest_positive_tail_not_cancelled")
    need(outcome_bin(-.5) == 1 and outcome_bin(.5) == 11, "selftest_bin_edges")
    tests.append("CDF_tails_and_bin_boundary_convention")
    fixtures = {key: dict(baseline_median_total_ns=1_000_000_000,
        paired_total_differences_ns=[20_000_000, 22_000_000, 18_000_000,
                                     21_000_000, 19_000_000, 20_000_000]) for key in COHORTS}
    costs = dict(anchor_cpu_ns=1_000_000_000,
        actions={key: dict(predicted_cpu_ns=1_000_000_000 if key == "ANCHOR" else 2_000_000_000)
                 for key in ACTION_IDS})
    plan = build_plan(fixtures, costs, {"kind": "synthetic_selftest"})
    need(len(STATES) == 245 and len(plan["sensitivity"]) == 24, "selftest_finite_domain")
    need(all(row["likelihood_observation_count"] == 1 and not row["noise_divided_by_sqrt_six"]
             for row in plan["cohort_posteriors"].values()), "selftest_one_cohort_observation")
    need(plan["selected_action"] in ACTION_IDS, "selftest_informative_action")
    tests.extend(("245_states_24_fixed_sensitivity_cases", "one_median_observation_not_six_iid"))
    blocked_costs = _copy(costs)
    for row in blocked_costs["actions"].values():
        row["predicted_cpu_ns"] = ADDITIONAL_CPU_BUDGET_NS + 1
    blocked = build_plan(fixtures, blocked_costs, {})
    need(blocked["selected_action"] == "STOP"
         and all(row["selected_action"] == "STOP" for row in blocked["sensitivity"]),
         "selftest_budget_is_not_overridden_by_EIG_or_lambda")
    tests.append("overbudget_actions_never_selected")
    observed = _copy(fixtures)
    for row in observed.values():
        row["baseline_median_total_ns"] = 2_000_000_000
    update = update_with_observation(plan, observed, plan["selected_action"], {"kind": "new_synthetic_observation"})
    need(all(row["normalized_observation"] == .02 and not row["new_baseline_used_as_normalizer"]
             for row in update["cohort_updates"].values()), "selftest_original_anchor_denominator")
    need(update["cost"]["actual_cpu_ns"] is None, "selftest_cost_NO_DATA")
    tests.extend(("update_retains_original_anchor_denominator", "unmeasured_actual_cost_NO_DATA"))
    anchor_only_costs = _copy(blocked_costs)
    anchor_only_costs["actions"]["ANCHOR"]["predicted_cpu_ns"] = 1_000_000_000
    anchor_only = build_plan(fixtures, anchor_only_costs, {})
    need(anchor_only["selected_action"] == "ANCHOR", "selftest_anchor_only_selection")
    unexpected = {key: dict(baseline_median_total_ns=2_000_000_000,
        paired_total_differences_ns=[600_000_000] * 6, actual_cpu_ns=250_000_007)
        for key in COHORTS}
    surprised = update_with_observation(anchor_only, unexpected, "ANCHOR", {"new": True})
    need(surprised["model_mismatch_observed"] is True
         and all(0 < row["frozen_predictive_mass"] < LOW_PREDICTIVE_MASS
                 for row in surprised["cohort_updates"].values())
         and surprised["observation_inputs"] == unexpected,
         "selftest_low_predictive_mass_is_retained")
    need(surprised["cost"]["actual_cpu_ns"] == 1_000_000_028
         and surprised["cost"]["actual_minus_predicted_cpu_ns"] == 28,
         "selftest_measured_cost_error")
    tests.extend(("low_predictive_mass_keeps_evidence_and_updates", "measured_cost_prediction_error"))
    rejections = []
    def reject(label, operation):
        try:
            operation()
        except ValueError:
            rejections.append(label)
            return
        raise ValueError("r66r17r15_model:selftest_expected_rejection:" + label)
    reject("NaN", lambda: information_metrics((float("nan"), .5), ((.5, .5), (.5, .5))))
    reject("zero_predictive_support", lambda: bayes_update((.5, .5), (0., 0.)))
    reject("inconsistent_shapes", lambda: information_metrics((.5, .5), ((.5, .5), (1.,))))
    reject("negative_probability", lambda: information_metrics((-.1, 1.1), ((.5, .5), (.5, .5))))
    reject("not_normalized", lambda: information_metrics((.5, .6), ((.5, .5), (.5, .5))))
    reject("zero_preference_support", lambda: information_metrics((.5, .5), ((1., 0.), (0., 1.)), (1., 0.)))
    reject("zero_noise", lambda: categorical_normal(0., 0.))
    bad = _copy(fixtures); bad[COHORTS[0]]["paired_total_differences_ns"].pop()
    reject("wrong_round_count", lambda: build_plan(bad, costs, {}))
    bad = _copy(fixtures); bad[COHORTS[0]]["baseline_median_total_ns"] = 0
    reject("zero_anchor", lambda: build_plan(bad, costs, {}))
    reject("nonfinite_context", lambda: build_plan(fixtures, costs, {"x": float("inf")}))
    changed = _copy(plan); changed["action_scores"]["ANCHOR"]["utility_nats"] += .1
    reject("tampered_plan_score", lambda: verify_plan(changed))
    changed = _copy(plan); changed["authority"] = True
    reject("tampered_authority", lambda: verify_plan(changed))
    reject("STOP_has_no_observation", lambda: update_with_observation(blocked, observed, "STOP", {}))
    wrong = next(action for action in ACTION_IDS if action != plan["selected_action"])
    reject("unselected_observation", lambda: update_with_observation(plan, observed, wrong, {}))
    return dict(schema="r66-r17-r15-active-experiment-model-selftest-v1", status="PASS",
        positive_cases=tests, rejected_cases=rejections, state_count=len(STATES),
        sensitivity_case_count=24, real_workload_executed=False, **FLAGS)


if __name__ == "__main__":
    print(raw(selftest()).decode(), end="")
