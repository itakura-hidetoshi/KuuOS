import unittest,tempfile,subprocess,sys,json
from pathlib import Path
from run_original_integration import copy_runtime,git,blob

class CopyTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup);self.root=Path(self.tmp.name);self.repo=self.root/'repo';self.repo.mkdir()
        self.g('init','-q');self.g('config','user.email','fixture@example.invalid');self.g('config','user.name','fixture');(self.repo/'runtime').mkdir();self.data=b'x = 1\n';(self.repo/'runtime'/'test.py').write_bytes(self.data);self.g('add','.');self.g('commit','-qm','fixture');self.commit=self.g('rev-parse','HEAD').strip().decode();self.tree=self.g('rev-parse','HEAD^{tree}').strip().decode();self.entries={'runtime/test.py':blob(self.data)};self.dest=self.root/'copy';self.dest.mkdir()
    def g(self,*args):return git(self.repo,*args)
    def test_copy_fixed_git_object_not_worktree(self):
        (self.repo/'runtime'/'test.py').write_bytes(b'changed\n');(self.repo/'runtime'/'evil.py').write_bytes(b'bad\n');n=copy_runtime(self.repo,self.dest,self.commit,self.tree,self.entries);self.assertEqual(n,1);self.assertEqual((self.dest/'runtime'/'test.py').read_bytes(),self.data);self.assertFalse((self.dest/'runtime'/'evil.py').exists());self.assertEqual((self.repo/'runtime'/'test.py').read_bytes(),b'changed\n')
    def test_tree_mismatch(self):
        with self.assertRaisesRegex(RuntimeError,'tree_mismatch'):copy_runtime(self.repo,self.dest,self.commit,'0'*40,self.entries)
    def test_entry_mismatch(self):
        with self.assertRaisesRegex(RuntimeError,'MCP_entry_blob_mismatch'):copy_runtime(self.repo,self.dest,self.commit,self.tree,{'runtime/test.py':'0'*40})
    def test_nonempty_destination(self):
        (self.dest/'runtime').mkdir();self.assertRaisesRegex(RuntimeError,'destination_runtime_exists',copy_runtime,self.repo,self.dest,self.commit,self.tree,self.entries)
    def test_symlink_refused(self):
        (self.repo/'runtime'/'alias').symlink_to('test.py');self.g('add','.');self.g('commit','-qm','symlink');c=self.g('rev-parse','HEAD').strip().decode();t=self.g('rev-parse','HEAD^{tree}').strip().decode()
        with self.assertRaisesRegex(RuntimeError,'unsupported_runtime_tree_entry'):copy_runtime(self.repo,self.dest,c,t,self.entries)

class CliTests(unittest.TestCase):
    def test_isolated_runner_no_optin(self):
        p=subprocess.run([sys.executable,'-I',str(Path(__file__).with_name('run_original_integration.py')),'--repo','/nonexistent'],capture_output=True,text=True)
        self.assertEqual(p.returncode,2,p.stderr);self.assertEqual(json.loads(p.stdout)['reason'],'fixture_execution_not_requested')
    def test_isolated_runner_missing_checkout(self):
        p=subprocess.run([sys.executable,'-I',str(Path(__file__).with_name('run_original_integration.py')),'--repo','/nonexistent','--run-original-fixtures'],capture_output=True,text=True)
        self.assertEqual(p.returncode,2,p.stderr);self.assertEqual(json.loads(p.stdout)['reason'],'pinned_git_object_db_unavailable')
