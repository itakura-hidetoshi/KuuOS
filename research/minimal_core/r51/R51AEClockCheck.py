"""Check time domains and only allow an observational extension of the pinned loop."""
import ast, hashlib, json, sys, textwrap, types
from pathlib import Path

def need(ok,*args):
    if not ok:raise ValueError('clock or source pin')

def blob(b):
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def check(path):
    base=Path(__file__).resolve().parent
    data=path.read_bytes()
    sha='cf7641f9a12b6aa7e7a417dff5f99b018c0f5717'
    need(blob(data)==sha)
    code=data.decode()
    need('def now():return time.clock_gettime_ns(time.CLOCK_BOOTTIME)' in code)
    drain=(base/'R51ACDrain.c').read_bytes()
    need(blob(drain)=='c716c21e42ecb0540b544e9fa5dabbb6fb0876aa')
    term=drain.split(b'static void terminal(')[1].split(b'R51U_END')[0]
    need(term.count(b'clock_gettime(CLOCK_MONOTONIC,')==2)
    prior=(base/'receipt_v711_r51ad.json').read_bytes()
    need(blob(prior)=='1e07cec6f973377efaacd67d8261c58be25ab20a')
    rows=json.loads(prior)['cross']['rows']['AC']['independent']['intervals']
    need(len(rows)==1 and rows[0]['lookup_ns']==60633)
    raw=(base/'R51AEDriver.py').read_text()
    start=raw.index('                source=source.decode()')
    end=raw.index('                namespace={}',start)
    inject=textwrap.dedent(raw[start:end])
    env=dict(need=need)
    exec('def transform(source):\n'+textwrap.indent(inject,'    ')+'    return body',env)
    body=env['transform'](data)
    compile(body,'<observed>','exec')
    class RemoveClocks(ast.NodeTransformer):
        def visit_Assign(self,node):
            if ast.unparse(node.value)=='time.monotonic_ns()' and ast.unparse(node.targets[0]) in ('decision','left','right','drain'):
                return None
            return node
        def visit_Expr(self,node):
            if ast.unparse(node).startswith("print('R51AE_EDGE',"):return None
            return node
    need(body.count('time.monotonic_ns()')==4 and body.count('R51AE_EDGE')==1)
    old=ast.parse(code[code.index('def outer('):code.index('def finish(')])
    need(ast.dump(RemoveClocks().visit(ast.parse(body)))==ast.dump(old))
    return dict(prior='R51AD',receipt_blob=blob(prior),prior_cross_clock_differences='WITHDRAWN',
                affected_fields=['last_saved_sample_to_lookup_ns','lookup_end_to_cycle_end_ns'],
                prior_lookup_interval_ns=60633,prior_kill_order='NO_DATA',
                cycle='CLOCK_BOOTTIME',collector_terminal='CLOCK_MONOTONIC',
                observed_outer_ast_equal_after_removing_four_clock_reads_and_one_print=True,
                current_kill_and_lookup_comparison='CLOCK_MONOTONIC only')
print(json.dumps(check(Path(sys.argv[1])),sort_keys=True))
