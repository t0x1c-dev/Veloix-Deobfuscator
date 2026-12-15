# Proton Services made this. Credit us.
import re
from .lua_ast import *

def collect_reads_expr(e, out):
    walk_regs(e, out)


def collect_reads_stmt(s, out):
    k = s[0]
    if k == 'assign':
        for t in s[1]:
            if t[0] != 'reg':
                collect_reads_expr(t, out)
        for v in s[2]:
            collect_reads_expr(v, out)
    elif k == 'callstat':
        collect_reads_expr(s[1], out)
    elif k == 'if':
        collect_reads_expr(s[1], out)
        for x in s[2] + s[3]:
            collect_reads_stmt(x, out)
    elif k == 'local':
        for e in s[2]:
            collect_reads_expr(e, out)
    elif k == 'return_expr':
        for e in s[1]:
            collect_reads_expr(e, out)
    elif k == 'return_goto' or k == 'return_halt':
        pass
    elif k in ('while', 'do'):
        if k == 'while':
            collect_reads_expr(s[1], out)
        for x in s[2]:
            collect_reads_stmt(x, out)


def assigned_regs_after(stmt, ass):
    pass


def compute_persistent(parsed):
    persistent = set()
    for ix, stmts in parsed.items():
        if stmts is None:
            continue
        ass = set()
        for s in stmts:
            reads = set()
            collect_reads_stmt(s, reads)
            for r in reads:
                if r not in ass:
                    persistent.add(r)
            if s[0] == 'assign':
                for t in s[1]:
                    if t[0] == 'reg':
                        ass.add(t[1])
    return persistent


def get_target(block):
    pass
    for s in block:
        if s[0] == 'return_goto':
            return s[1]
        if s[0] == 'do':
            return get_target(s[1])
    return None


def is_volatile(e):
    pass
    if not isinstance(e, tuple):
        return False
    k = e[0]
    if k in ('cell', 'cellref', 'cellidx', 'idx', 'field', 'genv'):
        return True
    if k in ('nil', 'bool', 'num', 'str', 'kstr', 'var', 'reg', 'global', 'vararg', 'vmclosure', 'rawfunc'):
        return False
    for c in children(e):
        if is_volatile(c):
            return True
    return False


def contains_call(e):
    if not isinstance(e, tuple):
        return False
    if e[0] in ('call', 'method'):
        return True
    for c in children(e):
        if contains_call(c):
            return True
    return False


def is_atomic(e):
    return e[0] in ('nil', 'bool', 'num', 'str', 'kstr', 'var', 'reg', 'global', 'vararg',
                    'cell', 'cellref', 'cellidx')


def is_pure_value(e):
    pass
    if not isinstance(e, tuple):
        return True
    if e[0] in ('call', 'method', 'table', 'vmclosure', 'rawfunc'):
        return False
    for c in children(e):
        if not is_pure_value(c):
            return False
    return True


class Lifter:
    def __init__(self, fentry, persistent=None):
        self.persistent = persistent if persistent is not None else set()
        self.fentry = fentry
        self.temp_no = 0
        self.lines = []
        self.env = {}

    def newtemp(self):
        self.temp_no += 1
        return 't%d' % self.temp_no

    def freeze(self, pred):
        pass
        for q in list(self.env.keys()):
            e = self.env[q]
            if not pred(e):
                continue
            if is_atomic(e):
                if q in self.persistent and e[0] != 'reg':
                    self.env[q] = ('reg', q)
                continue
            if q in self.persistent:

                self.env[q] = ('reg', q)
            else:
                t = self.newtemp()
                self.lines.append('local %s = %s' % (t, tostr(e)))
                self.env[q] = ('var', t)

    def freeze_volatile(self):
        self.freeze(is_volatile)

    def freeze_reg(self, n):
        def pred(e):
            regs = set()
            walk_regs(e, regs)
            return n in regs
        self.freeze(pred)

    def resolve(self, e):
        if not isinstance(e, tuple):
            return e
        k = e[0]
        if k == 'reg':
            return self.env.get(e[1], e)
        if k in ('nil', 'bool', 'num', 'str', 'kstr', 'var', 'cell', 'vararg', 'cellref',
                 'global', 'vmclosure', 'rawfunc'):
            return e
        if k == 'genv':
            key = self.resolve(e[1])
            if key[0] == 'str':
                try:
                    name = key[1].decode('ascii')
                    if IDENT_RE.match(name):
                        return ('global', name)
                except Exception:
                    pass
            return ('genv', key)
        if k == 'cellidx':
            return ('cellidx', e[1], self.resolve(e[2]))
        if k == 'unpack':
            return simplify(('unpack', self.resolve(e[1])))
        if k == 'unpackm':
            return ('unpackm', [self.resolve(a) for a in e[1]])
        if k == 'un':
            return simplify(('un', e[1], self.resolve(e[2])))
        if k == 'bin':
            return simplify(('bin', e[1], self.resolve(e[2]), self.resolve(e[3])))
        if k == 'field':
            return simplify(('field', self.resolve(e[1]), e[2]))
        if k == 'idx':
            return simplify(('idx', self.resolve(e[1]), self.resolve(e[2])))
        if k == 'call':
            fn = self.resolve(e[1])
            args = [self.resolve(a) for a in e[2]]
            if fn[0] == 'cell' and len(args) == 1 and args[0][0] == 'kstr':
                return ('str', args[0][1])
            if fn[0] == 'cell' and len(args) == 1 and args[0][0] == 'str':
                try:
                    return ('str', decrypt_string_bytes(args[0][1]))
                except Exception:
                    pass
            if fn[0] == 'field' and args and args[0] == fn[1]:
                return simplify(('method', fn[1], fn[2], args[1:]))
            if fn[0] == 'idx' and args and args[0] == fn[1]:
                key = fn[2]
                if key[0] == 'str':
                    try:
                        name = key[1].decode('ascii')
                        if IDENT_RE.match(name):
                            return simplify(('method', fn[1], name, args[1:]))
                    except Exception:
                        pass
            return simplify(('call', fn, args))
        if k == 'method':
            return simplify(('method', self.resolve(e[1]), e[2],
                             [self.resolve(a) for a in e[3]]))
        if k == 'table':
            items = []
            for it in e[1]:
                if it[0] == 'item':
                    items.append(('item', self.resolve(it[1])))
                else:
                    items.append(('kv', self.resolve(it[1]), self.resolve(it[2])))
            return simplify(('table', items))
        return e

    def set_reg(self, n, val):
        pass
        self.freeze_reg(n)
        self.env[n] = val

    def lift(self, stmts):
        self.env = {}
        self.lines = []
        for s in stmts:
            k = s[0]
            if k == 'assign':
                targets, values = s[1], s[2]
                raw_rhs = values[0] if values else ('nil',)
                if len(values) > 1:
                    raw_rhs = ('tuplev', values)
                tgt = targets[0]
                eff = contains_call(raw_rhs) or (tgt[0] in ('idx', 'field', 'cell', 'cellref'))
                if eff:

                    pass
                val = self.resolve(raw_rhs) if raw_rhs[0] != 'tuplev' else ('tuplev', [self.resolve(v) for v in raw_rhs[1]])
                if eff:

                    self.freeze_volatile()
                if tgt[0] == 'reg':
                    n = tgt[1]
                    if n in self.persistent:

                        self.freeze_reg(n)
                        self.lines.append('s%d = %s' % (n, tostr(val)))
                        regs = set()
                        walk_regs(val, regs)
                        ok = is_pure_value(val) and n not in regs
                        self.env[n] = val if ok else ('reg', n)
                    else:
                        if contains_call(raw_rhs) or val[0] in ('table', 'vmclosure', 'rawfunc', 'tuplev'):
                            t = self.newtemp()
                            self.lines.append('local %s = %s' % (t, tostr(val)))
                            self.set_reg(n, ('var', t))
                        else:
                            self.set_reg(n, val)
                elif tgt[0] in ('cell', 'cellref'):
                    cellname = tgt[1] if tgt[0] == 'cell' else ('cellref_%s' % tgt[1])
                    if val[0] == 'table' and len(val[1]) == 1 and val[1][0][0] == 'item':
                        val = val[1][0][1]
                    self.lines.append('%s = %s' % (cellname, tostr(val)))
                elif tgt[0] == 'field':
                    base = self.resolve(tgt[1])
                    base_s = tostr(base)
                    if base[0] in ('bin', 'un'):
                        base_s = '(' + base_s + ')'
                    lhs = base_s + '.' + tgt[2] if IDENT_RE.match(tgt[2]) else\
                        base_s + '[' + lua_quote(tgt[2].encode()) + ']'
                    self.lines.append('%s = %s' % (lhs, tostr(val)))
                elif tgt[0] == 'idx':
                    base = self.resolve(tgt[1])
                    key = self.resolve(tgt[2])
                    base_s = tostr(base)
                    if base[0] in ('bin', 'un'):
                        base_s = '(' + base_s + ')'
                    self.lines.append('%s[%s] = %s' % (base_s, tostr(key), tostr(val)))
                else:
                    self.lines.append('%s = %s' % (tostr(tgt), tostr(val)))
            elif k == 'callstat':
                e = self.resolve(s[1])
                self.freeze_volatile()
                self.lines.append(tostr(e))
            elif k == 'if':
                cond = self.resolve(s[1])
                ta = get_target(s[2])
                tb = get_target(s[3]) if s[3] else None
                cs = tostr(cond)
                if ta is not None and tb is not None:
                    if ta == tb:
                        self.lines.append('goto H_%d' % ta)
                    else:
                        self.lines.append('if %s then goto H_%d else goto H_%d end'
                                          % (cs, ta, tb))
                elif ta is not None:
                    self.lines.append('if %s then goto H_%d end' % (cs, ta))
                elif tb is not None:
                    self.lines.append('if not (%s) then goto H_%d end' % (cs, tb))
                else:
                    self.lines.append('-- if %s then ... end' % cs)
            elif k == 'return_goto':
                self.lines.append('goto H_%d' % s[1])
            elif k == 'return_halt':
                v = self.env.get(0) or ('reg', 0)
                v = self.resolve(v) if v[0] not in ('var',) else v
                self.lines.append('return unpack(%s)' % tostr(v))
            elif k == 'return_expr':
                vals = [self.resolve(v) for v in s[1]]
                self.lines.append('return ' + ', '.join(tostr(v) for v in vals))
            elif k == 'local':
                vals = [self.resolve(v) for v in s[2]]
                self.lines.append('local ' + ', '.join(s[1]) +
                                  (' = ' + ', '.join(tostr(v) for v in vals) if vals else ''))
            elif k in ('while', 'do'):
                self.lines.append('-- [nested block]')
            else:
                self.lines.append('-- [unknown stmt %s]' % (s,))
        return self.lines






_CALL_IN_RHS_RE = re.compile(r'(?:[A-Za-z_]\w*|\]|\))\s*\(')
_CLOSURE_RE = re.compile(r'^fn_\d+$')


def _is_pure(rhs):
    if _CLOSURE_RE.match(rhs):
        return True
    return _CALL_IN_RHS_RE.search(rhs) is None


def _ident_positions(line, name):
    pos = []
    i = 0
    n = len(line)
    q = None
    while i < n:
        c = line[i]
        if q:
            if c == '\\':
                i += 2
                continue
            if c == q:
                q = None
            i += 1
            continue
        if c in ('"', "'"):
            q = c
            i += 1
            continue
        if c.isalpha() or c == '_':
            if i == 0 or not (line[i-1].isalnum() or line[i-1] == '_'):
                j = i
                while j < n and (line[j].isalnum() or line[j] == '_'):
                    j += 1
                if line[i:j] == name:
                    pos.append(i)
                i = j
                continue
        i += 1
    return pos

def _replace_ident(line, name, rep):
    pos = _ident_positions(line, name)
    for p in reversed(pos):
        line = line[:p] + rep + line[p+len(name):]
    return line

def _has_named_key(items):
    depth = 0
    q = None
    i = 0
    n = len(items)
    while i < n:
        c = items[i]
        if q:
            if c == '\\':
                i += 2
                continue
            if c == q:
                q = None
            i += 1
            continue
        if c in ('"', "'"):
            q = c
            i += 1
            continue
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif c == '=' and depth == 0:
            prev = items[i-1] if i else ''
            nxt = items[i+1] if i+1 < n else ''
            if prev not in ('=', '~', '<', '>') and nxt != '=':
                return True
        i += 1
    return False

_TABLE_DEF_RE = re.compile(r'^(?:local (t\d+)|s(\d+)) = \{(.*)\}$')

def _has_nonliteral_ident(text):
    i = 0
    n = len(text)
    q = None
    while i < n:
        c = text[i]
        if q:
            if c == '\\':
                i += 2
                continue
            if c == q:
                q = None
            i += 1
            continue
        if c in ('"', "'"):
            q = c
            i += 1
            continue
        if c.isalpha() or c == '_':
            j = i
            while j < n and (text[j].isalnum() or text[j] == '_'):
                j += 1
            word = text[i:j]
            if word not in ('true', 'false', 'nil'):
                return True
            i = j
            continue
        i += 1
    return False

def _fold_tables(lines):
    lines = list(lines)
    changed = False
    i = 0
    while i < len(lines):
        m = _TABLE_DEF_RE.match(lines[i].strip())
        if not m:
            i += 1
            continue
        var = m.group(1) or ('s' + m.group(2))
        items = m.group(3).strip()
        if items.startswith('function') or _has_named_key(items):
            i += 1
            continue
        upat = 'unpack(%s)' % var
        use_line = None
        if i + 1 < len(lines):
            nxt = lines[i+1]
            if upat in nxt and len(_ident_positions(nxt, var)) == 1:
                use_line = i + 1
        if use_line is None and not _has_nonliteral_ident(items):
            for j in range(i+1, len(lines)):
                lj = lines[j]
                if not _ident_positions(lj, var):
                    continue
                if upat in lj and len(_ident_positions(lj, var)) == 1:
                    use_line = j
                break
        if use_line is None:
            i += 1
            continue
        ok = True
        for j in range(use_line+1, len(lines)):
            lj = lines[j]
            mdef = re.match(r'^\s*(?:local\s+)?%s\s*=' % re.escape(var), lj)
            if mdef:
                rhs_part = lj.split('=', 1)[1]
                if _ident_positions(rhs_part, var):
                    ok = False
                break
            if _ident_positions(lj, var):
                ok = False
                break
        if not ok:
            i += 1
            continue
        lines[use_line] = lines[use_line].replace(upat, items)
        del lines[i]
        changed = True
        i = max(i-1, 0)
    return lines, changed

def _needs_parens(rhs):
    s = rhs.strip()
    if not s:
        return False
    if s.startswith('not ') or s.startswith('#'):
        return True
    if s.startswith('-') and not re.match(r'-\d', s):
        return True
    depth = 0
    q = None
    i = 0
    n = len(s)
    ops = (' .. ', ' + ', ' - ', ' * ', ' / ', ' // ', ' % ', ' ^ ',
           ' == ', ' ~= ', ' <= ', ' >= ', ' < ', ' > ', ' and ', ' or ')
    while i < n:
        c = s[i]
        if q:
            if c == '\\':
                i += 2
                continue
            if c == q:
                q = None
            i += 1
            continue
        if c in ('"', "'"):
            q = c
            i += 1
            continue
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif depth == 0 and c == ' ':
            for op in ops:
                if s.startswith(op, i):
                    return True
        i += 1
    return False

def _inline_temps(lines):
    lines = list(lines)
    changed = False
    i = 0
    while i < len(lines):
        m = re.match(r'^local (t\d+) = (.*)$', lines[i].strip())
        if not m:
            i += 1
            continue
        name, rhs = m.group(1), m.group(2).strip()
        if not rhs or rhs == '{}' or i + 1 >= len(lines):
            i += 1
            continue
        uses = 0
        use_line = None
        for j in range(i+1, len(lines)):
            c = len(_ident_positions(lines[j], name))
            if c:
                if use_line is None:
                    use_line = j
                uses += c
        if uses != 1:
            i += 1
            continue
        const_rhs = (bool(re.match(r'^(?:fn_\d+|-?\d[\w.]*|true|false|nil)$', rhs))
                     or (len(rhs) >= 2 and rhs[0] == rhs[-1] and rhs[0] in ('"', "'")))
        if not const_rhs and use_line != i+1:
            i += 1
            continue
        rep = '(' + rhs + ')' if _needs_parens(rhs) else rhs
        lines[use_line] = _replace_ident(lines[use_line], name, rep)
        del lines[i]
        changed = True
        i = max(i-1, 0)
    return lines, changed

_STR_IDX_RE = re.compile(r'\["([A-Za-z_][A-Za-z0-9_]*)"\]')

def _dot_index(line):
    out = []
    i = 0
    n = len(line)
    while i < n:
        c = line[i]
        if c in ('"', "'"):
            q = c
            j = i + 1
            while j < n:
                if line[j] == '\\':
                    j += 2
                    continue
                if line[j] == q:
                    j += 1
                    break
                j += 1
            out.append(line[i:j])
            i = j
            continue
        if c == '[':
            m = _STR_IDX_RE.match(line, i)
            if m:
                key = m.group(1)
                prev = ''.join(out).rstrip()
                if key not in LUA_KEYWORDS and prev and (prev[-1].isalnum() or prev[-1] in '_)]'):
                    out.append('.' + key)
                    i = m.end()
                    continue
        out.append(c)
        i += 1
    return ''.join(out)

def _strip_unpack_braces(line):
    while True:
        idx = line.find('unpack({')
        if idx < 0:
            break
        start = idx + len('unpack(')
        depth = 0
        q = None
        end = None
        i = start
        while i < len(line):
            c = line[i]
            if q:
                if c == '\\':
                    i += 2
                    continue
                if c == q:
                    q = None
                i += 1
                continue
            if c in ('"', "'"):
                q = c
                i += 1
                continue
            if c == '{':
                depth += 1
            elif c == '}':
                depth -= 1
                if depth == 0:
                    end = i
                    break
            i += 1
        if end is None:
            break
        j = end + 1
        while j < len(line) and line[j] == ' ':
            j += 1
        if j >= len(line) or line[j] != ')':
            break
        inner = line[start+1:end].strip()
        if _has_named_key(inner):
            break
        line = line[:idx] + inner + line[j+1:]
    return line

def _dead_temps(lines):
    used = set()
    kept = []
    removed = 0
    for ln in reversed(lines):
        s = ln.strip()
        m = re.match(r'^local (t\d+) = (.*)$', s)
        if m:
            name, rhs = m.group(1), m.group(2)
            if name not in used:
                if _is_pure(rhs):
                    removed += 1
                    continue
                if (not _needs_parens(rhs) and rhs.endswith(')') and '(' in rhs
                        and re.match(r'^[A-Za-z_]', rhs)):
                    removed += 1
                    kept.append(rhs)
                    used.discard(name)
                    used.update(x for x in re.findall(r'\bt\d+\b', rhs) if x != name)
                    continue
            used.discard(name)
            used.update(x for x in re.findall(r'\bt\d+\b', rhs) if x != name)
        else:
            used.update(re.findall(r'\bt\d+\b', s))
        kept.append(ln)
    kept.reverse()
    return kept, removed

def apply_cleanup(lines):
    lines = list(lines)
    for _ in range(10):
        anych = False
        lines, nrem = _dead_temps(lines)
        if nrem:
            anych = True
        lines, ch = _fold_tables(lines)
        anych |= ch
        lines, ch = _inline_temps(lines)
        anych |= ch
        newlines = [_dot_index(_strip_unpack_braces(l)) for l in lines]
        if newlines != lines:
            anych = True
            lines = newlines
        if not anych:
            break
    lines, _ = _dead_temps(lines)
    return lines
