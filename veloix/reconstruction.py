# Proton Services made this. Credit us.
pass
import os
import re
from collections import defaultdict

LUA_KEYWORDS = {
    'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function',
    'goto', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then',
    'true', 'until', 'while', 'continue',
}
RESERVED_GLOBALS = {
    'game', 'workspace', 'script', 'math', 'string', 'table', 'task', 'Enum',
    'Instance', 'Vector2', 'Vector3', 'CFrame', 'Color3', 'UDim2', 'Ray',
    'pairs', 'ipairs', 'next', 'type', 'typeof', 'tostring', 'tonumber', 'print',
    'warn', 'error', 'assert', 'select', 'unpack', 'tick', 'wait', 'spawn',
    'getgenv', 'setfenv', 'getfenv', 'loadstring', 'require', 'pcall', 'xpcall',
    'os', 'time', 'delay', 'self', 'true', 'false', 'nil', 'fns',
}
IDENT_RE = re.compile(r'^[A-Za-z_][A-Za-z0-9_]*$')






def _split_segments(text):
    pass
    segs = []
    buf = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c in ('"', "'"):
            if buf:
                segs.append((True, ''.join(buf)))
                buf = []
            q = c
            j = i + 1
            while j < n:
                if text[j] == '\\':
                    j += 2
                    continue
                if text[j] == q:
                    j += 1
                    break
                j += 1
            segs.append((False, text[i:j]))
            i = j
            continue

        if c == '[':
            m = re.match(r'\[(=*)\[', text[i:])
            if m:
                eq = m.group(1)
                close = ']' + eq + ']'
                j = text.find(close, i + len(m.group(0)))
                if j >= 0:
                    if buf:
                        segs.append((True, ''.join(buf)))
                        buf = []
                    j += len(close)
                    segs.append((False, text[i:j]))
                    i = j
                    continue
        buf.append(c)
        i += 1
    if buf:
        segs.append((True, ''.join(buf)))
    return segs


def code_re_sub(text, pattern, repl, flags=0):
    out = []
    for is_code, chunk in _split_segments(text):
        if is_code:
            out.append(re.sub(pattern, repl, chunk, flags=flags))
        else:
            out.append(chunk)
    return ''.join(out)


def token_sub(text, mapping):
    pass
    def cb(m):
        tok = m.group(0)
        return mapping.get(tok, tok)
    return code_re_sub(text, r'(?<![A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*(?![A-Za-z0-9_])', cb)


def has_token(text, ident):
    found = [False]

    def cb(m):
        if m.group(0) == ident:
            found[0] = True
        return m.group(0)
    code_re_sub(text, r'(?<![A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*(?![A-Za-z0-9_])', cb)
    return found[0]


def tokens_in(text):
    out = []

    def cb(m):
        out.append(m.group(0))
        return m.group(0)
    code_re_sub(text, r'(?<![A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*(?![A-Za-z0-9_])', cb)
    return out


def needs_parens_expr(s):
    s = s.strip()
    if not s:
        return False
    if s.startswith('not ') or s.startswith('#'):
        return True
    if s.startswith('-') and not re.match(r'^-\d', s):
        return True
    depth = 0
    for idx, c in enumerate(s):
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif depth == 0 and c in ' \t':
            rest = s[idx:].strip()
            if re.match(r'^(\+|-|\*|/|//|%|\^|\.\.|==|~=|<=|>=|<|>|and\b|or\b)', rest):
                return True
    return False


def negate_cond(cond):
    cond = cond.strip()
    while cond.startswith('(') and cond.endswith(')'):
        depth = 0
        ok = True
        for i, c in enumerate(cond):
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0 and i != len(cond) - 1:
                    ok = False
                    break
        if not ok:
            break
        cond = cond[1:-1].strip()
    if cond.startswith('not '):
        return cond[4:].strip()

    depth = 0
    for i, c in enumerate(cond):
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif depth == 0 and cond.startswith('==', i):
            return cond[:i] + '~=' + cond[i + 2:]
        elif depth == 0 and cond.startswith('~=', i):
            return cond[:i] + '==' + cond[i + 2:]
        elif depth == 0 and cond.startswith('<=', i):
            return cond[:i] + '>' + cond[i + 2:]
        elif depth == 0 and cond.startswith('>=', i):
            return cond[:i] + '<' + cond[i + 2:]
        elif depth == 0 and cond.startswith('..', i):
            pass
        elif depth == 0 and c == '<':
            return cond[:i] + '>=' + cond[i + 1:]
        elif depth == 0 and c == '>':
            return cond[:i] + '<=' + cond[i + 1:]
    if re.match(r'^[A-Za-z_][\w.:\[\]"\']*$', cond):
        return 'not ' + cond
    return 'not (' + cond + ')'


def simplify_cond(cond):
    cond = cond.strip()
    cond = re.sub(r'(?<![A-Za-z0-9_])not\s+not\s+', '', cond)
    cond = re.sub(r'(?<![A-Za-z0-9_)\]\.])\(\s*([A-Za-z_][\w.:\[\]]*)\s*\)', r'\1', cond)
    while cond.startswith('(') and cond.endswith(')'):
        depth = 0
        ok = True
        for i, c in enumerate(cond):
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0 and i != len(cond) - 1:
                    ok = False
                    break
        if not ok:
            break
        cond = cond[1:-1].strip()
    return cond


def add_expr(a, b):
    pass
    a = a.strip()
    b = b.strip()
    for x in (a, b):
        while x.startswith('(') and x.endswith(')'):
            depth = 0
            ok = True
            for i, c in enumerate(x):
                if c == '(':
                    depth += 1
                elif c == ')':
                    depth -= 1
                    if depth == 0 and i != len(x) - 1:
                        ok = False
                        break
            if not ok:
                break
            x = x[1:-1].strip()
        if x != a and x == b:
            b = x
        elif x != b and x == a:
            a = x

    def is_num(x):
        return bool(re.fullmatch(r'-?\d+(?:\.\d+)?', x))

    if is_num(a) and is_num(b):
        v = float(a) + float(b)
        return str(int(v)) if v == int(v) else repr(v)

    def split_terms(expr):
        s = expr.strip()
        terms = []
        depth = 0
        start = 0
        sign = '+'
        i = 0
        while i < len(s):
            c = s[i]
            if c in '"\'':
                q = c
                i += 1
                while i < len(s):
                    if s[i] == '\\':
                        i += 2
                        continue
                    if s[i] == q:
                        i += 1
                        break
                    i += 1
                continue
            if c in '([{':
                depth += 1
            elif c in ')]}':
                depth -= 1
            elif depth == 0 and c in '+-':

                prev = s[:i].rstrip()
                if prev and (prev[-1] in '+-*/^(%,<>=~') and not prev.endswith(')'):
                    i += 1
                    continue
                chunk = s[start:i].strip()
                if chunk:
                    terms.append((sign, chunk))
                sign = c
                start = i + 1
            i += 1
        chunk = s[start:].strip()
        if chunk:
            terms.append((sign, chunk))
        return terms

    def combine(expr):

        out = []
        for sign, t in split_terms(expr):
            if t.startswith('-') and not is_num(t):
                t = t[1:].strip()
                sign = '-' if sign == '+' else '+'
            if is_num(t):
                v = float(t) * (1 if sign == '+' else -1)
                out.append((v, None))
            else:
                out.append((0, (sign, t)))
        return out

    try:
        terms = combine(a)
        nb = b
        if is_num(nb):
            terms.append((float(nb), None))
        else:
            for sign, t in split_terms(nb):
                if t.startswith('-') and not is_num(t):
                    t = t[1:]
                    sign = '-' if sign == '+' else '+'
                if is_num(t):
                    terms.append((float(t) * (1 if sign == '+' else -1), None))
                else:
                    terms.append((0, (sign, t)))
        const = sum(v for v, sym in terms if sym is None)
        syms = defaultdict(int)
        order = []
        for v, sym in terms:
            if sym is None:
                continue
            sign, name = sym
            if name not in syms:
                order.append(name)
            syms[name] += 1 if sign == '+' else -1
        parts = []
        first = True
        if abs(const) > 1e-12 or float(const).is_integer() and const != 0:
            pass

        cval = const
        for name in order:
            coeff = syms[name]
            if coeff == 0:
                continue
            if not parts:
                if coeff == 1:
                    parts.append(name)
                elif coeff == -1:
                    parts.append('-' + name)
                else:
                    parts.append('%d * %s' % (coeff, name))
            else:
                if coeff == 1:
                    parts.append(' + ' + name)
                elif coeff == -1:
                    parts.append(' - ' + name)
                else:
                    parts.append((' + ' if coeff > 0 else ' - ') + '%d * %s' % (abs(coeff), name))
        if cval != 0 or not parts:
            cv = int(cval) if float(cval).is_integer() else cval
            if not parts:
                parts.append(str(cv))
            elif cv > 0:
                parts.append(' + ' + str(cv))
            else:
                parts.append(' - ' + str(abs(cv)))
        return ''.join(parts)
    except Exception:
        return '(%s + %s)' % (a, b)






EXIT = -1


class Loop:
    def __init__(self, header, nodes, exit_target):
        self.header = header
        self.nodes = nodes
        self.exit = exit_target
        self.spec = None


class FuncStruct:
    def __init__(self, entry, handlers, lifted, placeholder_counter, warnings):
        self.entry = entry
        self.warnings = warnings
        self.next_ph = placeholder_counter
        self.removals = defaultdict(set)
        self.specs = {}
        self.loops = {}
        self.raw_lines = {h: [ln for ln in lifted[h] if ln.strip()] for h in handlers}
        self.blocks = {}
        self.terms = {}
        self._parse_blocks()
        self._preprocess()
        self._analyze()
        self._detect_special_loops()
        self.ast = self._emit_function()


    def _parse_blocks(self):
        for h, lines in self.raw_lines.items():
            lines = list(lines)
            term = None
            body = list(lines)
            if lines:
                last = lines[-1].strip()
                m = re.match(r'^goto H_(\d+)$', last)
                if m:
                    term = ('goto', int(m.group(1)))
                    body = lines[:-1]
                else:
                    m = re.match(r'^if (.*) then goto H_(\d+) else goto H_(\d+) end$', last)
                    if m:
                        term = ('branch', m.group(1), int(m.group(2)), int(m.group(3)))
                        body = lines[:-1]
                    elif last.startswith('return'):
                        term = ('return', last)
                        body = lines[:-1]
                    else:

                        self.warnings.append('handler %d has no terminator: %r' % (h, last))
                        term = ('return', '')
                        body = lines
            else:
                term = ('return', '')

            clean = []
            for ln in body:
                s = ln.strip()
                if re.match(r'^_\(.*\)$', s):
                    continue

                s = re.sub(r'("(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)*\')\s*\((?:[^()]|\([^()]*\))*\)', r'\1', s)
                clean.append(s)
            self.blocks[h] = clean
            self.terms[h] = term

    def _rewrite_targets(self, old, new):
        for h, term in list(self.terms.items()):
            if h == old:
                continue
            k = term[0]
            if k == 'goto' and term[1] == old:
                self.terms[h] = ('goto', new)
            elif k == 'branch':
                a, b = term[2], term[3]
                changed = False
                if a == old:
                    a = new
                    changed = True
                if b == old:
                    b = new
                    changed = True
                if changed:
                    self.terms[h] = ('branch', term[1], a, b)

    def _preprocess(self):

        for h, term in list(self.terms.items()):
            if term[0] == 'branch':
                cond, a, b = term[1], term[2], term[3]
                if a == b:
                    self.terms[h] = ('goto', a)
                    continue
                c = cond.strip()
                if c == 'true':
                    self.terms[h] = ('goto', a)
                elif c == 'false':
                    self.terms[h] = ('goto', b)

        changed = True
        guard = 0
        while changed and guard < 1000:
            guard += 1
            changed = False
            for h in list(self.blocks.keys()):
                if h not in self.blocks:
                    continue
                term = self.terms.get(h)
                if term and term[0] == 'goto' and not self.blocks[h]:
                    t = term[1]
                    if t == h or t not in self.blocks:
                        continue
                    self._rewrite_targets(h, t)
                    del self.blocks[h]
                    del self.terms[h]
                    if self.entry == h:
                        self.entry = t
                    changed = True
                    break

        seen = set()
        stack = [self.entry]
        while stack:
            x = stack.pop()
            if x in seen or x not in self.blocks:
                continue
            seen.add(x)
            term = self.terms[x]
            if term[0] == 'goto':
                stack.append(term[1])
            elif term[0] == 'branch':
                stack.append(term[2])
                stack.append(term[3])
        for h in list(self.blocks.keys()):
            if h not in seen:
                del self.blocks[h]
                del self.terms[h]

    def _succ(self, h):
        term = self.terms[h]
        if term[0] == 'goto':
            return [term[1]]
        if term[0] == 'branch':
            out = []
            if term[2] not in out:
                out.append(term[2])
            if term[3] not in out:
                out.append(term[3])
            return out
        return []

    def _analyze(self):
        nodes = list(self.blocks.keys())
        self.nodes = set(nodes)
        self.succ = {h: [t for t in self._succ(h) if t in self.blocks] for h in nodes}
        self.preds = {h: [] for h in nodes}
        for h in nodes:
            for t in self.succ[h]:
                self.preds[t].append(h)

        seen = set()
        order = []

        def dfs(x):
            st = [(x, 0)]
            seen.add(x)
            while st:
                n, i = st[-1]
                if i < len(self.succ[n]):
                    st[-1] = (n, i + 1)
                    t = self.succ[n][i]
                    if t not in seen:
                        seen.add(t)
                        st.append((t, 0))
                else:
                    st.pop()
                    order.append(n)
        if self.entry in self.blocks:
            dfs(self.entry)
        order.reverse()
        self.rpo = order

        alln = set(order)
        dom = {self.entry: {self.entry}}
        for h in order:
            if h != self.entry:
                dom[h] = set(alln)
        changed = True
        while changed:
            changed = False
            for h in order:
                if h == self.entry:
                    continue
                ps = [p for p in self.preds[h] if p in alln]
                if not ps:
                    nd = {h}
                else:
                    nd = set(alln)
                    for p in ps:
                        nd &= dom[p]
                    nd.add(h)
                if nd != dom[h]:
                    dom[h] = nd
                    changed = True
        self.dom = dom

        backedges = [(h, t) for h in order for t in self.succ[h] if t in dom[h]]
        byh = defaultdict(set)
        for tail, hdr in backedges:
            region = {n for n in order if hdr in dom.get(n, set())}
            ln = {hdr, tail}
            st = [tail]
            while st:
                n = st.pop()
                for p in self.preds.get(n, []):
                    if p in region and p not in ln and p != hdr:
                        ln.add(p)
                        st.append(p)
            byh[hdr].update(ln)
        for hdr, ln in byh.items():
            exits = set()
            for n in ln:
                for s in self.succ[n]:
                    if s not in ln:
                        exits.add(s)
            if len(exits) != 1:
                self.warnings.append('loop %d has %d exits: %s' % (hdr, len(exits), sorted(exits)))
                exit_t = sorted(exits)[0] if exits else None
            else:
                exit_t = next(iter(exits))
            loop = Loop(hdr, ln, exit_t)
            self.loops[hdr] = loop


        for hdr, loop in self.loops.items():
            term = self.terms.get(hdr)
            primary = loop.exit
            cur_exits = set()
            for n in loop.nodes:
                for s in self.succ.get(n, []):
                    if s not in loop.nodes:
                        cur_exits.add(s)
            if term and term[0] == 'branch':
                outs = [t for t in (term[2], term[3]) if t not in loop.nodes and t in self.blocks]
                if len(outs) == 1:
                    primary = outs[0]

            for x in sorted(cur_exits):
                xt = self.terms.get(x)
                if not (xt and xt[0] == 'goto' and xt[1] in cur_exits and xt[1] != x):
                    if primary is None or (self.terms.get(primary, ('',))[0] == 'goto' and self.terms.get(primary)[1] in cur_exits):
                        primary = x
            changed = True
            while changed:
                changed = False
                exits = set()
                for n in loop.nodes:
                    for s in self.succ.get(n, []):
                        if s not in loop.nodes:
                            exits.add(s)
                for x in list(exits):
                    if x == primary:
                        continue
                    xt = self.terms.get(x)
                    if xt and xt[0] == 'goto' and (xt[1] == primary or xt[1] in exits):
                        loop.nodes.add(x)
                        changed = True
                        break
            exits = set()
            for n in loop.nodes:
                for s in self.succ.get(n, []):
                    if s not in loop.nodes:
                        exits.add(s)
            if primary is None and exits:

                cands = sorted(exits)
                rets = [x for x in cands if self.terms.get(x, ('',))[0] == 'return']
                primary = cands[0]
            if primary is not None and primary not in exits and exits:
                primary = sorted(exits)[0]
            loop.exit = primary
            loop.exits = exits


        post_succ = {h: list(self.succ[h]) for h in nodes}
        for hdr, loop in self.loops.items():
            if loop.exit is None:
                post_succ[hdr].append(EXIT)
        pd = {EXIT: {EXIT}}
        for h in nodes:
            pd[h] = set(nodes) | {EXIT}
        changed = True
        while changed:
            changed = False
            for h in nodes:
                ss = post_succ[h]
                if not ss:
                    nd = {h, EXIT}
                else:
                    nd = set(pd[ss[0]])
                    for s in ss[1:]:
                        nd &= pd[s]
                    nd.add(h)
                if nd != pd[h]:
                    pd[h] = nd
                    changed = True
        self.postdom = pd


    def _body_lines(self, h):
        return [ln for i, ln in enumerate(self.blocks[h]) if i not in self.removals[h]]

    def _detect_special_loops(self):
        for hdr, loop in self.loops.items():
            spec = self._detect_generic(loop) or self._detect_numeric(loop) or self._detect_while(loop)
            if spec:
                loop.spec = spec
                self.specs[hdr] = spec

    def _new_placeholder(self, kind):
        self.next_ph += 1
        return '__L%s%d' % (kind, self.next_ph)

    def _outside_preds(self, loop):
        return [p for p in self.preds.get(loop.header, []) if p not in loop.nodes]

    def _detect_generic(self, loop):
        hdr = loop.header
        hl = self._body_lines(hdr)
        term = self.terms[hdr]
        if len(hl) != 2 or term[0] != 'branch':
            return None
        m1 = re.match(r'^(\w+) = \{(\w+)\((\w+), (\w+)\)\}$', hl[0].strip())
        if not m1:
            return None
        R, A, B, C = m1.groups()
        m2 = re.match(r'^(\w+) = (\w+)\[1\]$', hl[1].strip())
        if not m2 or m2.group(1) != C or m2.group(2) != R:
            return None
        cond = term[1].strip()
        condc = re.sub(r'\s+', '', cond)
        if condc == R + '[1]~=nil':
            body_t, exit_t = term[2], term[3]
        elif condc == R + '[1]==nil':
            body_t, exit_t = term[3], term[2]
        else:
            return None
        if body_t not in loop.nodes:
            return None
        if exit_t in loop.nodes and exit_t != loop.exit:

            pass
        outpreds = self._outside_preds(loop)
        if len(outpreds) != 1:
            return None
        P = outpreds[0]
        pl = self.blocks[P]
        found = None
        for i, line in enumerate(pl):
            m = re.match(r'^(?:local\s+)?(\w+) = \{(.+)\}$', line.strip())
            if not m:
                continue
            T = m.group(1)
            inner = m.group(2).strip()
            if i + 3 >= len(pl):
                continue
            m_a = re.match(r'^(\w+) = %s\[1\]$' % re.escape(T), pl[i + 1].strip())
            m_b = re.match(r'^(\w+) = %s\[2\]$' % re.escape(T), pl[i + 2].strip())
            m_c = re.match(r'^(\w+) = %s\[3\]$' % re.escape(T), pl[i + 3].strip())
            if not (m_a and m_b and m_c):
                continue
            if (m_a.group(1), m_b.group(1), m_c.group(1)) == (A, B, C):
                found = (i, T, inner)
                break
        if not found:
            return None
        idx_rm, T, expr = found

        two_var = False
        for n in loop.nodes:
            if n == hdr:
                continue
            texts = list(self.blocks[n])
            t = self.terms[n]
            if t[0] == 'branch':
                texts.append(t[1])
            for txt in texts:
                if re.search(r'(?<![A-Za-z0-9_])%s\[2\]' % re.escape(R), txt):
                    two_var = True
                    break
            if two_var:
                break
        mode = None
        if re.match(r'^ipairs\s*\(', expr):
            mode = 'ipairs'
        elif re.match(r'^pairs\s*\(', expr):
            mode = 'pairs'
        elif 'gmatch' in expr:
            mode = 'gmatch'

        for j in range(idx_rm, idx_rm + 4):
            self.removals[P].add(j)
        subs = []
        if two_var:
            if mode == 'ipairs':
                bases = ['i', 'v']
                ph = [self._new_placeholder('I'), self._new_placeholder('V')]
            else:
                bases = ['k', 'v']
                ph = [self._new_placeholder('K'), self._new_placeholder('V')]
            K, V = ph
            subs.append((r'(?<![A-Za-z0-9_])%s\[2\]' % re.escape(R), V))
            subs.append((r'(?<![A-Za-z0-9_])%s\[1\]' % re.escape(R), K))
            subs.append((r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(C), K))
        else:
            if mode == 'ipairs':
                bases = ['i']
            elif mode == 'pairs':
                bases = ['k']
            else:
                bases = ['v']
            ph = [self._new_placeholder('V')]
            V = ph[0]
            subs.append((r'(?<![A-Za-z0-9_])%s\[1\]' % re.escape(R), V))
            subs.append((r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(C), V))
        return {
            'kind': 'forgen',
            'header': hdr,
            'nodes': loop.nodes,
            'exit': loop.exit,
            'body_start': body_t,
            'expr': expr,
            'placeholders': ph,
            'bases': bases,
            'subs': subs,
        }

    def _detect_numeric(self, loop):
        hdr = loop.header
        hl = self._body_lines(hdr)
        term = self.terms[hdr]
        if term[0] != 'branch' or not hl:
            return None
        idx_reg = step_reg = None
        neg_step = False
        inc_idx = None
        for ln_i, ln in enumerate(hl):
            m = re.match(r'^(\w+) = (\w+) \+ (\w+)$', ln.strip())
            if m and m.group(1) == m.group(2):
                idx_reg, step_reg = m.group(1), m.group(3)
                inc_idx = ln_i
                break
            m = re.match(r'^(\w+) = (\w+) - (\w+)$', ln.strip())
            if m and m.group(1) == m.group(2):
                idx_reg, step_reg = m.group(1), m.group(3)
                neg_step = True
                inc_idx = ln_i
                break
        if not idx_reg:
            return None
        condc = re.sub(r'\s+', '', term[1])
        flag_reg = limit_reg = None

        m = re.match(r'^(\w+)and%s>=(\w+)ornot\1and%s<=(\w+)$' % (re.escape(idx_reg), re.escape(idx_reg)), condc)
        if not m:
            m = re.match(r'^not(\w+)and%s<=(\w+)or\1and%s>=(\w+)$' % (re.escape(idx_reg), re.escape(idx_reg)), condc)
        if m:
            flag_reg = m.group(1)
            if m.lastindex == 3:
                limit_reg = m.group(2)
                if m.group(3) != limit_reg:
                    return None
            else:
                limit_reg = m.group(2)
        if not limit_reg:

            m = re.match(r'^%s(<=|>=|<|>)(\w+)$' % re.escape(idx_reg), condc)
            if not m:
                m = re.match(r'^(\w+)(<=|>=|<|>)(%s)$' % re.escape(idx_reg), condc)
                if m:
                    limit_reg = m.group(1)
                    cmp_op = {'<=': '>=', '>=': '<=', '<': '>', '>': '<'}[m.group(2)]
                else:
                    return None
            else:
                limit_reg = m.group(2)
                cmp_op = m.group(1)
            if cmp_op not in ('<=', '>='):
                return None
            flag_reg = None

        if term[2] in loop.nodes and term[3] not in loop.nodes:
            body_t, exit_t = term[2], term[3]
        elif term[3] in loop.nodes and term[2] not in loop.nodes:
            body_t, exit_t = term[3], term[2]
        else:
            return None

        if flag_reg is None:
            pass
        outpreds = self._outside_preds(loop)
        if len(outpreds) != 1:
            return None
        P = outpreds[0]
        pl = self.blocks[P]
        env = {}
        last_idx = {}

        def sub_env(rhs):
            def cb(m):
                tok = m.group(0)
                return env.get(tok, tok)
            return code_re_sub(rhs, r'(?<![A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*(?![A-Za-z0-9_])', cb)

        for i, line in enumerate(pl):
            m = re.match(r'^(?:local\s+)?(s\d+|t\d+) = (.*)$', line.strip())
            if m:
                var, rhs = m.group(1), m.group(2).strip()
                env[var] = sub_env(rhs)
                last_idx[var] = i
        if idx_reg not in env or step_reg not in env or limit_reg not in env:
            return None
        if flag_reg and flag_reg not in env:
            return None
        step_expr = env[step_reg]
        if neg_step:
            if re.fullmatch(r'-?\d+(?:\.\d+)?', step_expr):
                v = -float(step_expr)
                step_expr = str(int(v)) if v == int(v) else repr(v)
            else:
                step_expr = '-' + step_expr
        init_expr = env[idx_reg]
        limit_expr = env[limit_reg]
        flag_val = env.get(flag_reg, None)
        if flag_reg and flag_val not in ('true', 'false'):
            return None
        start_expr = add_expr(init_expr, step_expr)

        def node_texts(n):
            ts = list(self.blocks[n])
            t = self.terms[n]
            if t[0] == 'branch':
                ts.append(t[1])
            return ts

        def count_token_in(nset, reg, exclude=()):
            cnt = 0
            for n in nset:
                for j, txt in enumerate(self.blocks[n]):
                    if (n, j) in exclude:
                        continue
                    if has_token(txt, reg):
                        cnt += 1
                t = self.terms[n]
                if t[0] == 'branch' and n not in exclude and has_token(t[1], reg):
                    cnt += 1
            return cnt

        body_nodes = loop.nodes - {hdr}
        outside_nodes = self.nodes - loop.nodes

        relevant_lines = {}
        for reg in [idx_reg, step_reg, limit_reg] + ([flag_reg] if flag_reg else []):
            if reg in last_idx:
                relevant_lines[reg] = last_idx[reg]

        def count_outside(reg):
            cnt = 0
            for n in outside_nodes:
                for j, txt in enumerate(self.blocks[n]):
                    if n == P and j == relevant_lines.get(reg):
                        continue
                    if has_token(txt, reg):
                        cnt += 1
                t = self.terms[n]
                if t[0] == 'branch' and has_token(t[1], reg):
                    cnt += 1
            return cnt

        def count_body(reg):
            return count_token_in(body_nodes, reg)


        if count_outside(idx_reg):
            return None
        if flag_reg and count_body(flag_reg):
            return None

        to_remove = set()
        if idx_reg in last_idx:
            to_remove.add(last_idx[idx_reg])
        if flag_reg:
            if count_outside(flag_reg) == 0:
                to_remove.add(last_idx[flag_reg])
        for reg in (step_reg, limit_reg):
            if count_outside(reg) == 0 and count_body(reg) == 0:
                to_remove.add(last_idx[reg])
        for j in to_remove:
            self.removals[P].add(j)
        ph = self._new_placeholder('I')
        subs = [(r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(idx_reg), ph)]
        return {
            'kind': 'fornum',
            'header': hdr,
            'nodes': loop.nodes,
            'exit': loop.exit,
            'body_start': body_t,
            'var': ph,
            'start': start_expr,
            'limit': limit_expr,
            'step': None if step_expr == '1' else step_expr,
            'subs': subs,
        }

    def _detect_while(self, loop):
        hdr = loop.header
        term = self.terms[hdr]
        hl = self._body_lines(hdr)
        if term[0] != 'branch':
            return None
        cond, a, b = term[1], term[2], term[3]
        if a == hdr or b == hdr:
            return None
        if a in loop.nodes and b not in loop.nodes:
            body_t, exit_t, body_cond = a, b, cond
        elif b in loop.nodes and a not in loop.nodes:
            body_t, exit_t, body_cond = b, a, negate_cond(cond)
        else:
            return None
        spec = {
            'kind': 'while',
            'header': hdr,
            'nodes': loop.nodes,
            'exit': loop.exit,
            'body_start': body_t,
            'cond': simplify_cond(body_cond),
            'header_lines': hl,
            'clean': False,
        }
        if not hl:
            spec['clean'] = True
            return spec
        if len(hl) == 1:
            m = re.match(r'^(?:local\s+)?(s\d+|cell_\w+|t\d+) = (.*)$', hl[0].strip())
            if m:
                R, expr = m.group(1), m.group(2).strip()

                used = False
                for n in loop.nodes:
                    if n == hdr:
                        continue
                    ts = list(self.blocks[n])
                    t = self.terms[n]
                    if t[0] == 'branch':
                        ts.append(t[1])
                    for txt in ts:
                        if has_token(txt, R):
                            used = True
                            break
                    if used:
                        break
                if not used and has_token(body_cond, R):
                    rep = expr if not needs_parens_expr(expr) else '(' + expr + ')'
                    body_cond = code_re_sub(simplify_cond(body_cond), r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(R), lambda mm: rep)
                    spec['cond'] = body_cond
                    spec['header_lines'] = []
                    spec['clean'] = True
                    return spec
        return spec


    def _apply_subs(self, text, ctx):
        for lctx in reversed(ctx):
            for pat, rep in lctx.get('subs', []):
                text = code_re_sub(text, pat, lambda m, r=rep: r)
        return text

    def _emit_block_lines(self, h, ctx, out):
        lines = self.blocks[h]
        for i, ln in enumerate(lines):
            if i in self.removals[h]:
                continue
            txt = self._apply_subs(ln, ctx)
            if not txt.strip():
                continue
            out.append(('line', txt))

    def _terminal(self, t, ctx):
        if t is None:
            return None
        for c in reversed(ctx):
            if t == c['header']:
                return 'continue'
            if t == c['exit']:
                return 'break'
        return None

    def _emit_region(self, start, stop, ctx):
        out = []
        cur = start
        guard = 0
        while cur is not None and cur != stop:
            guard += 1
            if guard > 100000:
                self.warnings.append('emission guard triggered in fn %s' % self.entry)
                break
            if cur not in self.blocks:
                self.warnings.append('fn %s jump to missing block %s' % (self.entry, cur))
                break

            if ctx:
                act = ctx[-1]
                if cur == act['exit']:
                    out.append(('break',))
                    return out
                if cur == act['header']:
                    out.append(('continue',))
                    return out
            loop = self.loops.get(cur)
            if loop is not None and not any(c['header'] == cur for c in ctx):
                if cur in self.emitted:

                    pass
                out.extend(self._emit_loop(loop, ctx))
                cur = loop.exit
                continue
            if cur in self.emitted:
                self.warnings.append('fn %s re-emitting block %d' % (self.entry, cur))
            self.emitted.add(cur)
            self._emit_block_lines(cur, ctx, out)
            term = self.terms[cur]
            if term[0] == 'return':
                if term[1]:
                    out.append(('line', self._apply_subs(term[1], ctx)))
                return out
            if term[0] == 'goto':
                cur = term[1]
                continue
            if term[0] == 'branch':
                cond = simplify_cond(self._apply_subs(term[1], ctx))
                res = self._emit_branch(cur, cond, term[2], term[3], stop, ctx)
                out.extend(res['nodes'])
                cur = res['next']
                if res.get('stop_region'):
                    return out
                continue
            self.warnings.append('unknown term in fn %s block %s: %r' % (self.entry, cur, term))
            return out
        return out

    def _common_postdom(self, a, b, allowed):
        pa = self.postdom.get(a, {EXIT})
        pb = self.postdom.get(b, {EXIT})
        common = (pa & pb) & (allowed | {EXIT})
        if not common:
            return None
        common.discard(EXIT)
        if not common:
            return None
        return max(common, key=lambda n: len(self.postdom.get(n, {n})))

    def _emit_branch(self, cur, cond, a, b, stop, ctx):
        nodes = []
        if a == b:
            return {'nodes': nodes, 'next': a}
        cond = simplify_cond(cond)
        if cond == 'true':
            return {'nodes': nodes, 'next': a}
        if cond == 'false':
            return {'nodes': nodes, 'next': b}

        if a == stop:
            if b == stop:
                return {'nodes': nodes, 'next': stop}
            tb = self._terminal(b, ctx)
            if tb in ('break', 'continue'):
                nodes.append(('if', negate_cond(cond), [(tb,)], []))
                return {'nodes': nodes, 'next': stop}
            nodes.append(('if', negate_cond(cond), self._emit_region(b, stop, ctx), []))
            return {'nodes': nodes, 'next': stop}
        if b == stop:
            ta = self._terminal(a, ctx)
            if ta in ('break', 'continue'):
                nodes.append(('if', cond, [(ta,)], []))
                return {'nodes': nodes, 'next': stop}
            nodes.append(('if', cond, self._emit_region(a, stop, ctx), []))
            return {'nodes': nodes, 'next': stop}

        ta = self._terminal(a, ctx)
        tb = self._terminal(b, ctx)
        if ta and tb:
            if ta == tb:
                nodes.append((ta,))
            else:
                nodes.append(('if', cond, [(ta,)], [(tb,)]))
            return {'nodes': nodes, 'next': None, 'stop_region': True}
        if ta:
            nodes.append(('if', cond, [(ta,)], []))
            return {'nodes': nodes, 'next': b}
        if tb:
            nodes.append(('if', negate_cond(cond), [(tb,)], []))
            return {'nodes': nodes, 'next': a}

        if ctx:
            act = ctx[-1]
            allowed = set(act['nodes']) | {act['exit'], act['header']}
        else:
            allowed = set(self.nodes)
        if stop is not None:
            allowed.add(stop)
        join = self._common_postdom(a, b, allowed)
        if join is None and stop is not None:
            join = stop
        if join is None:

            then_nodes = self._emit_region(a, None, ctx)
            else_nodes = self._emit_region(b, None, ctx)
            nodes.append(('if', cond, then_nodes, else_nodes))
            return {'nodes': nodes, 'next': None, 'stop_region': True}
        if join == a:
            nodes.append(('if', negate_cond(cond), self._emit_region(b, join, ctx), []))
            return {'nodes': nodes, 'next': join}
        if join == b:
            nodes.append(('if', cond, self._emit_region(a, join, ctx), []))
            return {'nodes': nodes, 'next': join}
        then_nodes = self._emit_region(a, join, ctx)
        else_nodes = self._emit_region(b, join, ctx)
        nodes.append(('if', cond, then_nodes, else_nodes))
        return {'nodes': nodes, 'next': join}

    def _emit_return_target(self, n, stop, ctx):
        term = self.terms[n]
        if not self.blocks[n] and not self.removals[n]:
            return [('line', term[1])] if term[1] else [('line', 'return')]
        return self._emit_region(n, stop, ctx)

    def _emit_loop(self, loop, ctx):
        spec = loop.spec
        hdr = loop.header
        if spec and spec['kind'] == 'forgen':
            lctx = {
                'header': hdr, 'exit': loop.exit, 'nodes': loop.nodes,
                'subs': spec['subs'],
            }
            self.emitted.add(hdr)
            body = self._emit_region(spec['body_start'], hdr, ctx + [lctx])
            return [('forgen', list(spec['placeholders']), spec['expr'], body, list(spec['bases']))]
        if spec and spec['kind'] == 'fornum':
            lctx = {
                'header': hdr, 'exit': loop.exit, 'nodes': loop.nodes,
                'subs': spec['subs'],
            }
            self.emitted.add(hdr)
            body = self._emit_region(spec['body_start'], hdr, ctx + [lctx])
            return [('fornum', spec['var'], spec['start'], spec['limit'], spec['step'], body)]
        if spec and spec['kind'] == 'while' and spec.get('clean'):
            lctx = {'header': hdr, 'exit': loop.exit, 'nodes': loop.nodes, 'subs': []}
            self.emitted.add(hdr)
            body = self._emit_region(spec['body_start'], hdr, ctx + [lctx])
            return [('while', simplify_cond(self._apply_subs(spec['cond'], ctx)), body)]

        lctx = {'header': hdr, 'exit': loop.exit, 'nodes': loop.nodes, 'subs': []}
        newctx = ctx + [lctx]
        self.emitted.add(hdr)
        body = []

        self._emit_block_lines(hdr, newctx, body)
        term = self.terms[hdr]
        if term[0] == 'branch':
            cond = simplify_cond(self._apply_subs(term[1], newctx))
            res = self._emit_branch(hdr, cond, term[2], term[3], hdr, newctx)
            body.extend(res['nodes'])
            nxt = res['next']
            if nxt is not None and nxt != hdr and not res.get('stop_region'):
                body.extend(self._emit_region(nxt, hdr, newctx))
        elif term[0] == 'goto':
            nxt = term[1]
            if nxt != hdr:
                body.extend(self._emit_region(nxt, hdr, newctx))
        elif term[0] == 'return':
            if term[1]:
                body.append(('line', self._apply_subs(term[1], newctx)))
        return [('while', None, body)]

    def _emit_function(self):
        self.emitted = set()
        if self.entry not in self.blocks:
            self.warnings.append('fn %s entry block missing' % self.entry)
            return []
        body = self._emit_region(self.entry, None, [])

        missing = [h for h in self.blocks if h not in self.emitted]
        if missing:
            self.warnings.append('fn %s un-emitted blocks %s' % (self.entry, sorted(missing)[:10]))
        return body






def walk_nodes(nodes, fn):
    for node in nodes:
        fn(node)


def iter_texts(nodes):
    pass
    for node in nodes:
        k = node[0]
        if k == 'line':
            yield node[1]
        elif k == 'if':
            yield node[1]
            yield from iter_texts(node[2])
            yield from iter_texts(node[3])
        elif k == 'while':
            if node[1]:
                yield node[1]
            yield from iter_texts(node[2])
        elif k == 'fornum':
            yield node[2]
            yield node[3]
            if node[4]:
                yield node[4]
            yield from iter_texts(node[5])
        elif k == 'forgen':
            yield node[2]
            yield from iter_texts(node[3])


def has_code_token(text, token):
    return has_token(text, token)






class Namer:
    def __init__(self, structs, fn_names, cells_used, cell_owner, assigns_by_var,
                 children, warnings):
        self.structs = structs
        self.fn_names = fn_names
        self.cells_used = cells_used
        self.cell_owner = cell_owner
        self.assigns_by_var = assigns_by_var
        self.children = children
        self.warnings = warnings
        self.used_global_names = set(LUA_KEYWORDS) | set(RESERVED_GLOBALS)
        self.cell_names = {}
        self.func_top_names = {}
        self.func_params = {}
        self.func_reg_map = {}
        self.func_reserved = {}
        self.func_shared = {}
        self.func_owned_top = {}

    def _alloc_var(self, scope_used, base_hint):
        pass
        if base_hint == 'T':
            i = 1
            while True:
                name = 't%d' % i
                if name not in scope_used:
                    scope_used.add(name)
                    self.used_global_names.add(name)
                    return name
                i += 1

        if base_hint and IDENT_RE.match(base_hint) and base_hint not in LUA_KEYWORDS:
            if base_hint not in scope_used:
                scope_used.add(base_hint)
                self.used_global_names.add(base_hint)
                return base_hint

        i = 1
        while True:
            name = 'v%d' % i
            if name not in scope_used:
                scope_used.add(name)
                self.used_global_names.add(name)
                return name
            i += 1

    def classify_var(self, var, assigns):
        pass
        if not assigns:
            return ('var', None)
        svcs = []
        for rhs in assigns:
            m = re.match(r'^game:GetService\("([A-Za-z_]\w*)"\)$', rhs.strip())
            if not m:
                svcs = None
                break
            svcs.append(m.group(1))
        if svcs and len(set(svcs)) == 1:
            return ('semantic', svcs[0])
        first = assigns[0].strip()
        if first.startswith('{') or first.startswith('setmetatable({'):
            return ('table', None)
        return ('var', None)

    def collect_assigns(self, text_iter, var):
        out = []
        pat = re.compile(r'^\s*(?:local\s+)?%s = (.*)$' % re.escape(var))
        for txt in text_iter:
            m = pat.match(txt)
            if m:
                out.append(m.group(1).strip())
        return out

    def collect_top(self, entry):
        st = self.structs[entry]
        return st

    def prepare(self):

        all_texts_by_func = {}
        for f, st in self.structs.items():
            all_texts_by_func[f] = list(iter_texts(st.ast))
        all_assigns = defaultdict(list)
        for f, texts in all_texts_by_func.items():
            for txt in texts:
                m = re.match(r'^\s*(?:(?:local\s+)?(s\d+|cell_[A-Za-z0-9_]+)) = (.*)$', txt)
                if m:
                    all_assigns[m.group(1)].append(m.group(2).strip())
        self.all_assigns = all_assigns
        self.all_texts_by_func = all_texts_by_func
        self._prepare_func(self.root_entry, [], [])

    def _prepare_func(self, entry, ancestor_cells, traced):
        st = self.structs[entry]
        texts = self.all_texts_by_func[entry]


        subtree_cells = set()
        stack = [entry]
        while stack:
            f = stack.pop()
            for txt in self.all_texts_by_func.get(f, []):
                for c in re.findall(r'(?<![A-Za-z0-9_])cell_[A-Za-z0-9_]+', txt):
                    if c in self.cells_used:
                        subtree_cells.add(c)
            stack.extend(self.children.get(f, []))
        owned = sorted(c for c in subtree_cells if self.cell_owner.get(c) == entry)

        order_cells = []
        seen_c = set()
        stack = [entry]

        for f in [entry] + self._descendants(entry):
            for txt in self.all_texts_by_func.get(f, []):
                for c in re.findall(r'(?<![A-Za-z0-9_])cell_[A-Za-z0-9_]+', txt):
                    if c in owned and c not in seen_c:
                        seen_c.add(c)
                        order_cells.append(c)
        for c in owned:
            if c not in seen_c:
                order_cells.append(c)

        upvals = set()
        for txt in texts:
            for c in re.findall(r'(?<![A-Za-z0-9_])cell_[A-Za-z0-9_]+', txt):
                if c in self.cells_used and self.cell_owner.get(c) != entry:
                    upvals.add(c)
        reserved = set()
        for c in upvals:
            if c in self.cell_names:
                reserved.add(self.cell_names[c])
            else:
                self.warnings.append('cell %s used in fn %s before owner allocation' % (c, entry))
        scope_used = set(reserved)

        max_arg = 0
        for txt in texts:
            for m in re.finditer(r'(?<![A-Za-z0-9_])s1\[(\d+)\]', txt):
                max_arg = max(max_arg, int(m.group(1)))

        params = []
        for _ in range(max_arg):
            params.append(self._alloc_var(scope_used, None))
        self.func_params[entry] = params

        top_names = []
        own_cell_names = set()
        for c in order_cells:

            kind, hint = self.classify_var(c, self.all_assigns.get(c, []))
            if kind == 'semantic':
                name = self._alloc_var(scope_used, hint)
            elif kind == 'table':
                name = self._alloc_var(scope_used, 'T')
            else:
                name = self._alloc_var(scope_used, None)
            self.cell_names[c] = name
            own_cell_names.add(name)
            top_names.append(name)
        self.func_shared[entry] = set(reserved) | own_cell_names

        order_regs = []
        seen_r = set()
        for txt in texts:

            for tok in tokens_in(txt):
                if re.fullmatch(r's\d+', tok) and tok not in seen_r:
                    if tok == 's1' and not any(re.match(r'^\s*s1 = ', txt) for txt in texts):
                        continue
                    seen_r.add(tok)
                    order_regs.append(tok)
        reg_assigns = {}
        for reg in order_regs:
            lhs_pat = re.compile(r'^\s*%s = (.*)$' % re.escape(reg))
            rs = []
            for txt in texts:
                m = lhs_pat.match(txt)
                if m:
                    rs.append(m.group(1).strip())
            reg_assigns[reg] = rs
        reg_map = {}
        for reg in order_regs:
            kind, hint = self.classify_var(reg, reg_assigns.get(reg, []))
            if kind == 'semantic':
                name = self._alloc_var(scope_used, hint)
            elif kind == 'table':
                name = self._alloc_var(scope_used, 'T')
            else:
                name = self._alloc_var(scope_used, None)
            reg_map[reg] = name
            top_names.append(name)
        self.func_reg_map[entry] = reg_map
        self.func_top_names[entry] = top_names
        self.func_scope_used = getattr(self, 'func_scope_used', {})
        self.func_scope_used[entry] = scope_used
        self.func_reserved[entry] = set(scope_used)

        for c in self.children.get(entry, []):
            if c not in traced:
                self._prepare_func(c, ancestor_cells + [entry], traced + [entry])

    def _descendants(self, entry):
        out = []
        for c in self.children.get(entry, []):
            out.append(c)
            out.extend(self._descendants(c))
        return out


    def _choose_loop_names(self, bases, env, scope_used, active):
        names = []
        for base in bases:
            n = 1
            while True:
                cand = base if n == 1 else base + str(n)
                if cand not in scope_used and cand not in active and cand not in LUA_KEYWORDS:
                    break
                n += 1
            names.append(cand)
            active.add(cand)
        return names

    def rename_function(self, entry):
        st = self.structs[entry]
        reg_map = self.func_reg_map.get(entry, {})
        fn_map = self.fn_names
        cells = self.cell_names
        params = self.func_params.get(entry, [])
        scope_used = self.func_scope_used.get(entry, set())
        self._cur_entry = entry
        self._scope_used = scope_used

        def rename_text(text, env):
            def s1_cb(m):
                idx = int(m.group(1))
                if 1 <= idx <= len(params):
                    return params[idx - 1]
                return m.group(0)
            text = code_re_sub(text, r'(?<![A-Za-z0-9_])s1\[(\d+)\]', s1_cb)

            def tok_cb(m):
                tok = m.group(0)
                if tok in env:
                    return env[tok]
                if tok.startswith('fn_') and tok[3:].isdigit():
                    return 'fns.' + fn_map.get(int(tok[3:]), tok)
                if tok.startswith('cell_'):
                    return cells.get(tok, tok)
                if re.fullmatch(r's\d+', tok):
                    if tok == 's1' and tok not in reg_map:
                        return tok
                    return reg_map.get(tok, tok)
                return tok
            return code_re_sub(text, r'(?<![A-Za-z0-9_])[A-Za-z_][A-Za-z0-9_]*(?![A-Za-z0-9_])', tok_cb)

        def alloc_temp(rhs):
            kind = 'T' if rhs.strip().startswith('{') else None
            i = 1
            if kind == 'T':
                while True:
                    name = 't%d' % i
                    if name not in scope_used:
                        scope_used.add(name)
                        return name
                    i += 1
            i = 1
            while True:
                name = 'v%d' % i
                if name not in scope_used:
                    scope_used.add(name)
                    return name
                i += 1

        def walk(nodes, env):
            out = []
            local_env = dict(env)
            for node in nodes:
                k = node[0]
                if k == 'line':
                    txt = node[1]
                    m = re.match(r'^local\s+(t\d+)\s*=\s*(.*)$', txt.strip())
                    if m:
                        old, rhs = m.group(1), m.group(2)
                        rhs_r = rename_text(rhs, local_env)
                        new = alloc_temp(rhs_r)
                        local_env[old] = new
                        out.append(('line', 'local %s = %s' % (new, rhs_r)))
                    else:
                        out.append(('line', rename_text(txt, local_env)))
                elif k == 'if':
                    cond = rename_text(node[1], local_env)
                    then_nodes = walk(node[2], dict(local_env))
                    else_nodes = walk(node[3], dict(local_env))
                    out.append(('if', cond, then_nodes, else_nodes))
                elif k == 'while':
                    cond = rename_text(node[1], local_env) if node[1] else None
                    body_nodes = walk(node[2], dict(local_env))
                    out.append(('while', cond, body_nodes))
                elif k == 'fornum':
                    ph, start, limit, step, body = node[1], node[2], node[3], node[4], node[5]
                    names = self._choose_loop_names(['i'], local_env, scope_used, set())

                    name = names[0]
                    cenv = dict(local_env)
                    cenv[ph] = name
                    s_r = rename_text(start, local_env)
                    l_r = rename_text(limit, local_env)
                    st_r = rename_text(step, local_env) if step else None
                    body_r = walk(body, cenv)
                    out.append(('fornum', name, s_r, l_r, st_r, body_r))
                elif k == 'forgen':
                    phs, expr, body, bases = node[1], node[2], node[3], node[4]
                    expr_r = rename_text(expr, local_env)
                    names = self._choose_loop_names(bases, local_env, scope_used, set())
                    cenv = dict(local_env)
                    for ph, nm in zip(phs, names):
                        cenv[ph] = nm
                    body_r = walk(body, cenv)
                    out.append(('forgen', names, expr_r, body_r))
                elif k in ('break', 'continue'):
                    out.append((k,))
                else:
                    out.append(node)
            return out




        self._rename_text = rename_text
        return self._walk_with_loops(st.ast, {}, scope_used)

    def _walk_with_loops(self, nodes, env, scope_used):

        entry = self._cur_entry
        reg_map = self.func_reg_map.get(entry, {})
        fn_map = self.fn_names
        cells = self.cell_names
        params = self.func_params.get(entry, [])
        rename_text = self._rename_text

        def alloc_temp(rhs):
            kind = 'T' if rhs.strip().startswith('{') else None
            i = 1
            if kind == 'T':
                while True:
                    name = 't%d' % i
                    if name not in scope_used:
                        scope_used.add(name)
                        return name
                    i += 1
            i = 1
            while True:
                name = 'v%d' % i
                if name not in scope_used:
                    scope_used.add(name)
                    return name
                i += 1

        def body_tokens(ns):
            toks = set()
            for txt in iter_texts(ns):
                toks.update(tokens_in(txt))
            return toks

        def choose(bases, active, body_toks):
            names = []
            for base in bases:
                n = 1
                while True:
                    cand = base if n == 1 else base + str(n - 1)
                    if cand not in active and cand not in LUA_KEYWORDS and cand not in body_toks:
                        break
                    n += 1
                names.append(cand)
                active.add(cand)
            return names

        def walk(nodes, env, active):
            out = []
            local_env = dict(env)
            for node in nodes:
                k = node[0]
                if k == 'line':
                    txt = node[1]
                    m = re.match(r'^local\s+(t\d+)\s*=\s*(.*)$', txt.strip())
                    if m:
                        old, rhs = m.group(1), m.group(2)
                        rhs_r = rename_text(rhs, local_env)
                        new = alloc_temp(rhs_r)
                        local_env[old] = new
                        out.append(('line', 'local %s = %s' % (new, rhs_r)))
                    else:
                        out.append(('line', rename_text(txt, local_env)))
                elif k == 'if':
                    cond = rename_text(node[1], local_env)
                    out.append(('if', cond,
                                walk(node[2], dict(local_env), set(active)),
                                walk(node[3], dict(local_env), set(active))))
                elif k == 'while':
                    cond = rename_text(node[1], local_env) if node[1] else None
                    out.append(('while', cond, walk(node[2], dict(local_env), set(active))))
                elif k == 'fornum':
                    ph, start, limit, step, body = node[1], node[2], node[3], node[4], node[5]
                    act = set(active)
                    btok = body_tokens(body)
                    name = choose(['i'], act, btok)[0]
                    cenv = dict(local_env)
                    cenv[ph] = name
                    s_r = rename_text(start, local_env)
                    l_r = rename_text(limit, local_env)
                    st_r = rename_text(step, local_env) if step else None
                    body_r = walk(body, cenv, act)
                    out.append(('fornum', name, s_r, l_r, st_r, body_r))
                elif k == 'forgen':
                    phs, expr, body, bases = node[1], node[2], node[3], node[4]
                    expr_r = rename_text(expr, local_env)
                    act = set(active)
                    btok = body_tokens(body)
                    names = choose(list(bases), act, btok)
                    cenv = dict(local_env)
                    for ph, nm in zip(phs, names):
                        cenv[ph] = nm
                    body_r = walk(body, cenv, act)
                    out.append(('forgen', names, expr_r, body_r))
                elif k in ('break', 'continue'):
                    out.append((k,))
                else:
                    out.append(node)
            return out

        return walk(nodes, env, set())






def render_nodes(nodes, indent, lines):
    pad = '    ' * indent
    for node in nodes:
        k = node[0]
        if k == 'line':
            txt = node[1].strip()
            if txt:
                lines.append(pad + txt)
        elif k == 'break':
            lines.append(pad + 'break')
        elif k == 'continue':
            lines.append(pad + 'continue')
        elif k == 'if':
            cond, then_n, else_n = node[1], node[2], node[3]
            lines.append(pad + 'if %s then' % cond)
            render_nodes(then_n, indent + 1, lines)
            if else_n:

                if len(else_n) == 1 and else_n[0][0] == 'if':
                    cur = else_n[0]
                    while True:
                        lines.append(pad + 'elseif %s then' % cur[1])
                        render_nodes(cur[2], indent + 1, lines)
                        if cur[3]:
                            if len(cur[3]) == 1 and cur[3][0][0] == 'if':
                                cur = cur[3][0]
                                continue
                            lines.append(pad + 'else')
                            render_nodes(cur[3], indent + 1, lines)
                        break
                else:
                    lines.append(pad + 'else')
                    render_nodes(else_n, indent + 1, lines)
            lines.append(pad + 'end')
        elif k == 'while':
            cond, body = node[1], node[2]
            if cond is None:
                lines.append(pad + 'while true do')
            else:
                lines.append(pad + 'while %s do' % cond)
            render_nodes(body, indent + 1, lines)
            lines.append(pad + 'end')
        elif k == 'fornum':
            var, start, limit, step, body = node[1], node[2], node[3], node[4], node[5]
            head = 'for %s = %s, %s' % (var, start, limit)
            if step:
                head += ', ' + step
            lines.append(pad + head + ' do')
            render_nodes(body, indent + 1, lines)
            lines.append(pad + 'end')
        elif k == 'forgen':
            names, expr, body = node[1], node[2], node[3]
            lines.append(pad + 'for %s in %s do' % (', '.join(names), expr))
            render_nodes(body, indent + 1, lines)
            lines.append(pad + 'end')


def emit_program(lifted, new_funcs, own, closures, fn_cells, out_path, root_entry, main_entry=None):
    warnings = []
    if main_entry is None:
        main_entry = root_entry
    ph_counter = [0]


    handler_to_func = {}
    structs = {}
    for f, blocks in new_funcs.items():
        for h in blocks:
            handler_to_func[h] = f

    for idx, f in enumerate(sorted(new_funcs.keys())):
        entry_h = main_entry if f == root_entry else f
        st = FuncStruct(entry_h, new_funcs[f], lifted, idx * 100000, warnings)
        st.owner = f
        structs[f] = st


    ph_re = re.compile(r'__L([A-Z])(\d+)')
    ph_map = {}

    def remap_ast(nodes):
        out = []
        for node in nodes:
            k = node[0]
            if k == 'line':
                def cb(m):
                    key = m.group(0)
                    if key not in ph_map:
                        ph_map[key] = '__L%s%d' % (m.group(1), len(ph_map) + 1)
                    return ph_map[key]
                out.append(('line', ph_re.sub(cb, node[1])))
            elif k == 'if':
                out.append(('if', remap_text(node[1]), remap_ast(node[2]), remap_ast(node[3])))
            elif k == 'while':
                out.append(('while', remap_text(node[1]) if node[1] else None, remap_ast(node[2])))
            elif k == 'fornum':
                ph = remap_ph(node[1])
                out.append(('fornum', ph, remap_text(node[2]), remap_text(node[3]),
                            remap_text(node[4]) if node[4] else None, remap_ast(node[5])))
            elif k == 'forgen':
                phs = [remap_ph(x) for x in node[1]]
                out.append(('forgen', phs, remap_text(node[2]), remap_ast(node[3]), node[4]))
            else:
                out.append(node)
        return out

    def remap_ph(p):
        if p not in ph_map:
            m = ph_re.match(p)
            ph_map[p] = '__L%s%d' % (m.group(1) if m else 'X', len(ph_map) + 1)
        return ph_map[p]

    def remap_text(t):
        return ph_re.sub(lambda m: remap_ph(m.group(0)), t)

    for f, st in structs.items():
        st.ast = remap_ast(st.ast)


        for hdr, spec in st.specs.items():
            if 'subs' in spec:
                news = []
                for pat, rep in spec['subs']:
                    nrep = remap_ph(rep) if rep.startswith('__L') else rep
                    news.append((pat, nrep))
                spec['subs'] = news
            if spec['kind'] == 'fornum':
                spec['var'] = remap_ph(spec['var'])
            elif spec['kind'] == 'forgen':
                spec['placeholders'] = [remap_ph(x) for x in spec['placeholders']]


    parent = {}
    for home, entry, ups in closures:
        if entry not in new_funcs or entry == root_entry:
            continue
        p = handler_to_func.get(home)
        if p is None:
            p = own.get(home)
        if p not in new_funcs:
            p = root_entry
        if entry in parent and parent[entry] != p:
            warnings.append('closure %d has multiple parents %s/%s' % (entry, parent[entry], p))
        parent[entry] = p
    children = defaultdict(list)
    for e, p in parent.items():
        children[p].append(e)
    for p in children:
        children[p].sort()

    for f in new_funcs:
        if f != root_entry and f not in parent:
            warnings.append('closure %d missing parent, attached to root' % f)
            parent[f] = root_entry
            children[root_entry].append(f)
    for p in children:
        children[p] = sorted(set(children[p]))


    fn_names = {}
    counter = [0]

    def assign_fn(e):
        counter[0] += 1
        fn_names[e] = 'fn%d' % counter[0]
        for c in children.get(e, []):
            assign_fn(c)
    for c in sorted(children.get(root_entry, [])):
        assign_fn(c)

    all_texts_by_func = {}
    cells_used = set()
    cell_re = re.compile(r'(?<![A-Za-z0-9_])cell_[A-Za-z0-9_]+')
    for f, st in structs.items():
        texts = list(iter_texts(st.ast))
        all_texts_by_func[f] = texts
        for txt in texts:
            for c in cell_re.findall(txt):
                cells_used.add(c)
    cell_owner = {}
    for c in cells_used:
        m = re.match(r'^cell_f(\d+)_', c)
        cell_owner[c] = int(m.group(1)) if m else root_entry

    for c, o in cell_owner.items():
        if o not in structs:
            warnings.append('cell %s owner fn %s not active' % (c, o))

    namer = Namer(structs, fn_names, cells_used, cell_owner, {}, children, warnings)
    namer.all_texts_by_func = all_texts_by_func
    namer.root_entry = root_entry

    namer.prepare()
    renamed_asts = {}
    for f in structs:
        renamed_asts[f] = namer.rename_function(f)


    def scan_leftovers(ast, where):
        for txt in iter_texts(ast):
            for pat in (r'\bs\d+\b', r'\bcell_[A-Za-z0-9_]+', r'\bfn_\d+\b', r'\b__L[A-Z]\d+'):
                for m in re.finditer(pat, txt):
                    warnings.append('leftover %s in fn %s: %s' % (m.group(0), where, txt[:80]))

    for f, ast in renamed_asts.items():
        scan_leftovers(ast, f)


    def clean_lines(nodes):
        out = []
        for node in nodes:
            k = node[0]
            if k == 'line':
                txt = node[1].strip()
                if not txt:
                    continue
                if re.match(r'^_\(', txt):
                    continue
                if re.match(r'^(?:"[^"]*"|\'[^\']*\'|\d+(?:\.\d+)?)\s*\(', txt):
                    continue
                if re.search(r'=\s*(?:"[^"]*"|\'[^\']*\'|\d+(?:\.\d+)?)\s*\(', txt):

                    continue
                out.append(('line', txt))
            elif k == 'if':
                tn, en = clean_lines(node[2]), clean_lines(node[3])
                cond = node[1]
                has_call = any(is_code and ('(' in chunk or ':' in chunk) for is_code, chunk in _split_segments(cond))
                if not tn and not en and not has_call:
                    continue
                out.append(('if', cond, tn, en))
            elif k == 'while':
                out.append(('while', node[1], clean_lines(node[2])))
            elif k == 'fornum':
                out.append(('fornum', node[1], node[2], node[3], node[4], clean_lines(node[5])))
            elif k == 'forgen':
                out.append(('forgen', node[1], node[2], clean_lines(node[3])))
            else:
                out.append(node)
        return out

    for f in renamed_asts:
        renamed_asts[f] = clean_lines(renamed_asts[f])


    def _find_token_positions(text, ident):
        pos = []
        base = 0
        for is_code, chunk in _split_segments(text):
            if is_code:
                for m in re.finditer(r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(ident), chunk):
                    pos.append(base + m.start())
            base += len(chunk)
        return pos

    def _nodes_have_token(nodes, ident):
        for nd in nodes:
            k = nd[0]
            if k == 'line':
                if has_token(nd[1], ident):
                    return True
            elif k == 'if':
                if has_token(nd[1], ident) or _nodes_have_token(nd[2], ident) or _nodes_have_token(nd[3], ident):
                    return True
            elif k == 'while':
                if (nd[1] and has_token(nd[1], ident)) or _nodes_have_token(nd[2], ident):
                    return True
            elif k == 'fornum':
                for x in nd[2:5]:
                    if x and has_token(x, ident):
                        return True
                if _nodes_have_token(nd[5], ident):
                    return True
            elif k == 'forgen':
                if has_token(nd[2], ident) or _nodes_have_token(nd[3], ident):
                    return True
        return False

    def _suffix_safe(rest, ident):
        for nd in rest:
            k = nd[0]
            if k == 'line':
                txt = nd[1].strip()
                if re.match(r'^%s\s*=' % re.escape(ident), txt):
                    return True
                if has_token(txt, ident):
                    return False
            elif k in ('break', 'continue'):
                continue
            else:
                if _nodes_have_token([nd], ident):
                    return False
        return True

    def _primary_ok(rhs):
        r = rhs.strip()
        if re.match(r'^[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*$', r):
            return True
        if re.match(r'^(?:"(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)*\'|-?\d+(?:\.\d+)?)$', r):
            return True
        if r in ('true', 'false', 'nil'):
            return True
        return False

    def _try_substitute(nxt, ident, rhs, pos):
        prefix = nxt[:pos]
        suffix = nxt[pos + len(ident):]
        p = prefix.strip()
        ok_prefix = False
        if p == '':
            ok_prefix = True
        elif re.match(r'^(?:local\s+)?[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*|\[[^\]]*\])*\s*=\s*$', prefix):
            ok_prefix = True
        elif re.match(r'^return\s+$', prefix):
            ok_prefix = True
        if not ok_prefix:
            return None
        if p == '' and suffix[:1] in '.[(:':
            if not _primary_ok(rhs):
                return None
            repl = rhs
        elif suffix.strip() == '':
            repl = rhs
        elif suffix[:1] in '.[(:':
            repl = rhs if _primary_ok(rhs) else '(' + rhs + ')'
        else:
            return None
        return prefix + repl + suffix

    def _inline_nodes(nodes, cand):
        nodes = [
            (('if', nd[1], _inline_nodes(nd[2], cand), _inline_nodes(nd[3], cand))
             if nd[0] == 'if' else
             ('while', nd[1], _inline_nodes(nd[2], cand))
             if nd[0] == 'while' else
             ('fornum', nd[1], nd[2], nd[3], nd[4], _inline_nodes(nd[5], cand))
             if nd[0] == 'fornum' else
             ('forgen', nd[1], nd[2], _inline_nodes(nd[3], cand))
             if nd[0] == 'forgen' else nd)
            for nd in nodes
        ]
        out = []
        i = 0
        changed = False
        while i < len(nodes):
            nd = nodes[i]
            if nd[0] == 'line' and i + 1 < len(nodes) and nodes[i + 1][0] == 'line':
                txt = nd[1].strip()
                m = re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.+)$', txt)
                if m and m.group(1) in cand:
                    name, rhs = m.group(1), m.group(2).strip()
                    if rhs and not has_token(rhs, name):
                        nxt = nodes[i + 1][1].strip()
                        if not re.match(r'^%s\s*=' % re.escape(name), nxt):
                            positions = _find_token_positions(nxt, name)
                            if len(positions) == 1 and _suffix_safe(nodes[i + 2:], name):
                                rep = _try_substitute(nxt, name, rhs, positions[0])
                                if rep is not None:
                                    out.append(('line', rep))
                                    i += 2
                                    changed = True
                                    continue
            out.append(nd)
            i += 1
        if changed:
            return _inline_nodes(out, cand)
        return out

    def _is_pure_rhs(rhs):
        for is_code, chunk in _split_segments(rhs):
            if is_code and ('(' in chunk or ':' in chunk):
                return False
        return True

    def _count_reads(nodes, cand):
        counts = {n: 0 for n in cand}

        def scan(text, skip_lhs=False):
            t = text.strip()
            if skip_lhs:
                m = re.match(r'^[A-Za-z_][A-Za-z0-9_]*\s*=\s*', t)
                if m:
                    t = t[m.end():]
            for is_code, chunk in _split_segments(t):
                if not is_code:
                    continue
                for tok in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', chunk):
                    if tok in counts:
                        counts[tok] += 1

        def visit(ns):
            for nd in ns:
                k = nd[0]
                if k == 'line':
                    scan(nd[1], skip_lhs=True)
                elif k == 'if':
                    scan(nd[1])
                    visit(nd[2])
                    visit(nd[3])
                elif k == 'while':
                    if nd[1]:
                        scan(nd[1])
                    visit(nd[2])
                elif k == 'fornum':
                    for x in nd[2:5]:
                        if x:
                            scan(x)
                    visit(nd[5])
                elif k == 'forgen':
                    scan(nd[2])
                    visit(nd[3])
        visit(nodes)
        return counts

    def _dce_nodes(nodes, cand):
        nodes = [
            (('if', nd[1], _dce_nodes(nd[2], cand), _dce_nodes(nd[3], cand))
             if nd[0] == 'if' else
             ('while', nd[1], _dce_nodes(nd[2], cand))
             if nd[0] == 'while' else
             ('fornum', nd[1], nd[2], nd[3], nd[4], _dce_nodes(nd[5], cand))
             if nd[0] == 'fornum' else
             ('forgen', nd[1], nd[2], _dce_nodes(nd[3], cand))
             if nd[0] == 'forgen' else nd)
            for nd in nodes
        ]
        changed = True
        while changed:
            changed = False
            counts = _count_reads(nodes, cand)
            out = []
            for nd in nodes:
                if nd[0] == 'line':
                    txt = nd[1].strip()
                    m = re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.+)$', txt)
                    if m and m.group(1) in cand and counts.get(m.group(1), 0) == 0 and _is_pure_rhs(m.group(2)):
                        changed = True
                        continue
                out.append(nd)
            nodes = out
        return nodes

    def _prune_empty(nodes):
        out = []
        for nd in nodes:
            k = nd[0]
            if k == 'if':
                tn, en = _prune_empty(nd[2]), _prune_empty(nd[3])
                has_call = any(is_code and ('(' in chunk or ':' in chunk) for is_code, chunk in _split_segments(nd[1]))
                if not tn and not en and not has_call:
                    continue
                out.append(('if', nd[1], tn, en))
            elif k == 'while':
                out.append(('while', nd[1], _prune_empty(nd[2])))
            elif k == 'fornum':
                out.append(('fornum', nd[1], nd[2], nd[3], nd[4], _prune_empty(nd[5])))
            elif k == 'forgen':
                out.append(('forgen', nd[1], nd[2], _prune_empty(nd[3])))
            else:
                out.append(nd)
        return out

    for f in list(renamed_asts):
        params = set(namer.func_params.get(f, []))
        shared = namer.func_shared.get(f, set())
        cand = set(namer.func_top_names.get(f, [])) - shared - params
        ast = _inline_nodes(renamed_asts[f], cand)
        ast = _dce_nodes(ast, cand)
        ast = _prune_empty(ast)
        if ast and ast[-1] == ('line', 'return'):
            ast = ast[:-1]
        renamed_asts[f] = ast


    lines = ['-- This file was deobfuscated by Proton Services | [v0.1-Beta]', '']

    def render_function(entry, indent):
        pad = '    ' * indent
        fn = fn_names[entry]
        params = namer.func_params.get(entry, [])
        lines.append(pad + 'fns.%s = function(%s)' % (fn, ', '.join(params)))
        body_pad = '    ' * (indent + 1)
        decls = namer.func_top_names.get(entry, [])
        if decls:
            lines.append(body_pad + 'local ' + ', '.join(decls))
        kids = children.get(entry, [])
        if kids:
            lines.append(body_pad + 'local fns = {}')
            for c in kids:
                render_function(c, indent + 1)
        render_nodes(renamed_asts[entry], indent + 1, lines)
        lines.append(pad + 'end')


    root_decls = namer.func_top_names.get(root_entry, [])
    if root_decls:
        lines.append('local ' + ', '.join(root_decls))
    root_kids = children.get(root_entry, [])
    if fn_names:
        lines.append('local fns = {}')
        for c in root_kids:
            render_function(c, 0)
            lines.append('')
    render_nodes(renamed_asts.get(root_entry, []), 0, lines)

    text = '\n'.join(lines).rstrip() + '\n'
    if out_path:
        with open(out_path, 'w', encoding='utf-8') as fh:
            fh.write(text)
    return {
        'text': text,
        'warnings': warnings,
        'functions': len(fn_names),
        'chars': len(text),
        'lines': text.count('\n'),
    }
