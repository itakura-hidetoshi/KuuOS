from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock
import sys

from scripts import ci_runtime_frontier_parallel as ci


class RuntimeScheduleTests(TestCase):
    def runner(self):
        return SimpleNamespace(
            run_v054_full_check=Mock(return_value=0),
            check_modular_evolution_mesh_v0_1=Mock(return_value=0),
            check_v055=Mock(return_value=0),
            _runtime_environment=lambda: {},
            VALIDATORS_AFTER_V055=("prefix",),
            _run_validators=Mock(return_value=0),
            FRONTIER_STEPS_AFTER_V095=(
                ("v1","tests.repo"), ("v1","tests.repo2"),
                ("v2","tests.test_kuuos_adaptive_retrieval_policy_v0_1"),
                ("v3","tests.native")),
            _run_validator=Mock(return_value=0),
            _run_command=Mock(return_value=0))

    def test_all_pairs_preserve_command_and_order(self):
        runner = self.runner()
        self.assertEqual(ci.run(runner), 0)
        self.assertCountEqual([c.args[0] for c in runner._run_validator.call_args_list],
                              [v for v,_ in runner.FRONTIER_STEPS_AFTER_V095])
        calls = runner._run_command.call_args_list
        self.assertCountEqual([c.args[0] for c in calls],
                              [m for _,m in runner.FRONTIER_STEPS_AFTER_V095])
        for call in calls:
            self.assertEqual(call.args[1],(sys.executable,"-m","unittest","-v",call.args[0]))
        names = [c.args[0] for c in calls]
        self.assertLess(names.index("tests.repo"),names.index("tests.repo2"))
        self.assertLess(names.index("tests.test_kuuos_adaptive_retrieval_policy_v0_1"),
                        names.index("tests.native"))

    def test_both_lanes_and_prefix_fail_closed(self):
        for module in ("tests.repo","tests.native"):
            r = self.runner()
            r._run_command.side_effect = lambda m,*_: 5 if m==module else 0
            self.assertEqual(ci.run(r),5)
        r = self.runner()
        r._run_validators.return_value=1
        self.assertEqual(ci.run(r),1)
        r._run_command.assert_not_called()
        r = self.runner()
        r._run_validator.side_effect=lambda v,_: 7 if v=="v2" else 0
        self.assertEqual(ci.run(r),7)
