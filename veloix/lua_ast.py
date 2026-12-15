# Proton Services made this. Credit us.
import re
from .decoders import quote_lua_bytes




REG_RE = re.compile(r'^s(\d+)$')

KDI_TABLE = []
KDI_TEXT = {}
FN_CELLS = {}
STRING_DECRYPT = None
KDI_NAME = "_KDI"
FRAME_NAME = "_"
CELLS_NAME = "U"
ENV_NAME = "B"
UNPACK_NAME = "R"


def configure(kdi_table, kdi_text, fn_cells, string_decrypt=None):
    global KDI_TABLE, KDI_TEXT, FN_CELLS, STRING_DECRYPT
    KDI_TABLE = kdi_table
    KDI_TEXT = kdi_text
    FN_CELLS = fn_cells
    STRING_DECRYPT = string_decrypt


def configure_names(frame, cells, env, unpack):
    global FRAME_NAME, CELLS_NAME, ENV_NAME, UNPACK_NAME
    FRAME_NAME = frame
    CELLS_NAME = cells
    ENV_NAME = env
    UNPACK_NAME = unpack


def decrypt_string_bytes(data):
    if STRING_DECRYPT is None:
        return data
    return STRING_DECRYPT(data)

IDENT_RE = re.compile(r'^[A-Za-z_][A-Za-z0-9_]*$')
LUA_KEYWORDS = {
    'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function',
    'goto', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then',
    'true', 'until', 'while',
}


def is_const(e):
    return e[0] in ('nil', 'bool', 'num', 'str')


def is_pure_val(e):
    return e[0] in ('nil', 'bool', 'num', 'str', 'var', 'reg', 'cell')


def has_effect(e):
    if not isinstance(e, tuple):
        return False
    k = e[0]
    if k in ('call', 'method', 'table', 'vmclosure', 'rawfunc'):
        return True
    if k in ('nil', 'bool', 'num', 'str', 'var', 'reg', 'cell', 'vararg'):
        return False
    for x in e[1:]:
        if isinstance(x, tuple) and has_effect(x):
            return True
        if isinstance(x, list):
            for y in x:
                if isinstance(y, tuple):
                    if has_effect(y):
                        return True
                elif isinstance(y, tuple) is False and isinstance(y, (list,)):
                    pass
    return False


def children(e):
    pass
    k = e[0]
    if k in ('nil', 'bool', 'num', 'str', 'kstr', 'var', 'reg', 'cell', 'vararg', 'vmclosure', 'rawfunc'):
        return
    if k == 'un':
        yield e[2]
    elif k == 'bin':
        yield e[2]; yield e[3]
    elif k in ('field',):
        yield e[1]
    elif k == 'idx':
        yield e[1]; yield e[2]
    elif k in ('call',):
        yield e[1]
        for a in e[2]:
            yield a
    elif k in ('method',):
        yield e[1]
        for a in e[3]:
            yield a
    elif k == 'table':
        for it in e[1]:
            if it[0] == 'item':
                yield it[1]
            else:
                yield it[1]; yield it[2]
    elif k in ('paren', 'unpack', 'genv'):
        for x in e[1:]:
            yield x


def walk_regs(e, out):
    if not isinstance(e, tuple):
        return
    if e[0] == 'reg':
        out.add(e[1])
        return
    for c in children(e):
        walk_regs(c, out)


def expr_key(e):
    return e


def lua_quote(data: bytes) -> str:
    try:
        s = data.decode('utf-8')
    except Exception:
        s = None
    if s is not None and all((c.isprintable() or c in ' \n\r\t') for c in s):
        out = ['"']
        for c in s:
            if c == '"':
                out.append('\\"')
            elif c == '\\':
                out.append('\\\\')
            elif c == '\n':
                out.append('\\n')
            elif c == '\r':
                out.append('\\r')
            elif c == '\t':
                out.append('\\t')
            else:
                out.append(c)
        out.append('"')
        return ''.join(out)
    out = ['"']
    for b in data:
        if b == 0x22:
            out.append('\\"')
        elif b == 0x5C:
            out.append('\\\\')
        elif 32 <= b < 127:
            out.append(chr(b))
        elif b == 10:
            out.append('\\n')
        elif b == 13:
            out.append('\\r')
        elif b == 9:
            out.append('\\t')
        else:
            out.append('\\%03d' % b)
    out.append('"')
    return ''.join(out)


def fmt_num(v):
    if isinstance(v, float):
        if v == int(v) and abs(v) < 1e16:
            return str(int(v))
        return repr(v)
    return str(v)






def norm(e, fentry):
    if not isinstance(e, tuple):
        return e
    k = e[0]
    if k in ('nil', 'bool', 'num', 'str', 'var', 'reg', 'vararg'):
        return e
    if k == 'paren':
        return norm(e[1], fentry)
    if k == 'un':
        return ('un', e[1], norm(e[2], fentry))
    if k == 'bin':
        return ('bin', e[1], norm(e[2], fentry), norm(e[3], fentry))
    if k == 'field':
        if e[1] == ('var', FRAME_NAME):
            mm = REG_RE.match(e[2])
            if mm:
                return ('reg', int(mm.group(1)))
        return simplify(('field', norm(e[1], fentry), e[2]))
    if k == 'idx':
        obj = norm(e[1], fentry)
        key = norm(e[2], fentry)

        if obj == ('var', KDI_NAME) and key[0] == 'num' and isinstance(key[1], int):
            n = key[1]
            if 1 <= n <= len(KDI_TABLE):
                kind, data = KDI_TEXT[n]
                return ('str', data) if kind == 'plain' else ('kstr', data)
            return ('var', KDI_NAME + '[%d]' % n)

        if obj[0] == 'idx' and obj[1] == ('var', CELLS_NAME) and obj[2][0] == 'num':
            kk = obj[2][1]
            if key == ('num', 1):
                cells = FN_CELLS.get(fentry, [])
                if isinstance(kk, int) and 1 <= kk <= len(cells):
                    return ('cell', cells[kk - 1])
                return ('cellref', kk)
            return ('cellidx', kk, key)
        if obj in (('cell',),) or (isinstance(obj, tuple) and obj and obj[0] in ('cell', 'cellref')):
            if key == ('num', 1):
                return obj
        if obj == ('var', CELLS_NAME) and key[0] == 'num':
            kk = key[1]
            cells = FN_CELLS.get(fentry, [])
            if isinstance(kk, int) and 1 <= kk <= len(cells):
                return ('cell', cells[kk - 1])
            return ('cellref', kk)

        if obj == ('var', ENV_NAME):
            if key[0] == 'str':
                try:
                    name = key[1].decode('ascii')
                    if IDENT_RE.match(name):
                        return ('global', name)
                except Exception:
                    pass
            return ('genv', key)
        return simplify(('idx', obj, key))
    if k == 'call':
        fn = norm(e[1], fentry)
        args = [norm(a, fentry) for a in e[2]]
        if fn == ('var', UNPACK_NAME):
            if len(args) == 1:
                return simplify(('unpack', args[0]))
            return ('unpackm', args)
        if fn == ('var', KDI_NAME):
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
        obj = norm(e[1], fentry)
        args = [norm(a, fentry) for a in e[3]]
        return simplify(('method', obj, e[2], args))
    if k == 'table':
        items = []
        for it in e[1]:
            if it[0] == 'item':
                items.append(('item', norm(it[1], fentry)))
            else:
                items.append(('kv', norm(it[1], fentry), norm(it[2], fentry)))
        return simplify(('table', items))
    if k == 'unpack':
        return simplify(('unpack', norm(e[1], fentry)))
    if k == 'vmclosure':
        return e
    if k == 'rawfunc':
        return e
    if k == 'genv':
        return ('genv', norm(e[1], fentry))
    return e


def simplify(e):
    if not isinstance(e, tuple):
        return e
    k = e[0]
    if k in ('nil', 'bool', 'num', 'str', 'kstr', 'var', 'reg', 'cell', 'vararg', 'cellref', 'global', 'genv', 'unpackm', 'vmclosure', 'rawfunc'):
        return e
    if k == 'field':
        return ('field', e[1], e[2])
    if k == 'cellidx':
        return ('cellidx', e[1], e[2])
    if k == 'idx':
        obj, key = e[1], e[2]
        if obj[0] == 'table' and key[0] == 'num':
            kv = key[1]
            items = obj[1]
            if all(it[0] == 'item' for it in items):
                if isinstance(kv, int) and 1 <= kv <= len(items):
                    return items[kv - 1][1]
                return ('nil',)
            for it in items:
                if it[0] == 'kv':
                    kk = it[1]
                    if kk[0] == 'num' and kk[1] == kv:
                        return it[2]
                    if kk[0] == 'str' and isinstance(kv, str) and kk[1] == kv:
                        return it[2]
            if isinstance(kv, int) and kv >= 1:
                n = 0
                for it in items:
                    if it[0] == 'kv':
                        continue
                    n += 1
                    if n == kv:
                        return it[1]
            return ('nil',) if kv[0] == 'num' else ('idx', obj, key)
        if obj[0] == 'table' and key[0] == 'str':
            for it in obj[1]:
                if it[0] == 'kv' and it[1][0] == 'str' and it[1][1] == key[1]:
                    return it[2]
            return ('nil',)
        if key[0] == 'str':
            try:
                name = key[1].decode('ascii')
                if IDENT_RE.match(name):
                    return ('field', obj, name)
            except Exception:
                pass
        return ('idx', obj, key)
    if k == 'unpack':
        return ('unpack', e[1])
    if k == 'call':
        return ('call', e[1], e[2])
    if k == 'method':
        return ('method', e[1], e[2], e[3])
    if k == 'table':
        return ('table', e[1])
    if k == 'un':
        op, a = e[1], e[2]
        if op == 'not':
            if a[0] == 'bool':
                return ('bool', not a[1])
            if a[0] == 'nil':
                return ('bool', True)
            if a[0] in ('num', 'str', 'table'):
                return ('bool', False)
            return ('un', 'not', a)
        if op == '-':
            if a[0] == 'num':
                return ('num', -a[1])
            return ('un', '-', a)
        if op == '#':
            if a[0] == 'str':
                return ('num', len(a[1]))
            if a[0] == 'table' and all(it[0] == 'item' for it in a[1]):
                return ('num', len(a[1]))
            return ('un', '#', a)
        return ('un', op, a)
    if k == 'bin':
        op, a, b = e[1], e[2], e[3]

        if op == 'and':
            if a[0] == 'bool':
                return b if a[1] else a
            if a[0] == 'nil':
                return a
            if b[0] == 'bool' and b[1] and a[0] == 'bool':
                return a
            return ('bin', op, a, b)
        if op == 'or':
            if a[0] == 'bool':
                return a if a[1] else b
            if a[0] == 'nil':
                return b
            return ('bin', op, a, b)

        an, bn = a[0] == 'num', b[0] == 'num'
        if op == '..':
            if a[0] == 'str' and b[0] == 'str':
                return ('str', a[1] + b[1])
            return ('bin', op, a, b)
        if an and bn:
            av, bv = a[1], b[1]
            try:
                if op == '+': return ('num', av + bv)
                if op == '-': return ('num', av - bv)
                if op == '*': return ('num', av * bv)
                if op == '/':
                    return ('num', float(av) / float(bv)) if bv != 0 else ('bin', op, a, b)
                if op == '//':
                    return ('num', int(av // bv)) if bv != 0 else ('bin', op, a, b)
                if op == '%':
                    return ('num', av % bv) if bv != 0 else ('bin', op, a, b)
                if op == '^':
                    return ('num', av ** bv)
            except Exception:
                pass
            if op in ('<', '>', '<=', '>=', '==', '~='):
                res = {'<': av < bv, '>': av > bv, '<=': av <= bv, '>=': av >= bv,
                       '==': av == bv, '~=': av != bv}[op]
                return ('bool', res)
        if a[0] == 'str' and b[0] == 'str' and op in ('==', '~=', '<', '>', '<=', '>='):
            res = {'==': a[1] == b[1], '~=': a[1] != b[1], '<': a[1] < b[1],
                   '>': a[1] > b[1], '<=': a[1] <= b[1], '>=': a[1] >= b[1]}[op]
            return ('bool', res)
        if a[0] == 'bool' and b[0] == 'bool' and op in ('==', '~='):
            return ('bool', (a[1] == b[1]) if op == '==' else (a[1] != b[1]))
        return ('bin', op, a, b)
    return e






PREC = {'or': 1, 'and': 2, '<': 3, '>': 3, '<=': 3, '>=': 3, '~=': 3, '==': 3,
        '..': 4, '+': 5, '-': 5, '*': 6, '/': 6, '//': 6, '%': 6,
        'un': 7, '^': 8, 'atom': 9}


def prec_of(e):
    k = e[0]
    if k == 'bin':
        return PREC[e[1]]
    if k == 'un':
        return PREC['un']
    return PREC['atom']


def tostr(e, parent_prec=0, right=False):
    k = e[0]
    if k == 'nil':
        s = 'nil'
    elif k == 'bool':
        s = 'true' if e[1] else 'false'
    elif k == 'num':
        s = fmt_num(e[1])
    elif k in ('str', 'kstr'):
        s = lua_quote(e[1])
    elif k == 'var':
        s = e[1]
    elif k == 'reg':
        s = 's%d' % e[1]
    elif k == 'cell':
        s = e[1]
    elif k == 'cellref':
        s = 'U[%s][1]' % e[1]
    elif k == 'cellidx':
        s = 'U[%s][%s]' % (e[1], tostr(e[2]))
    elif k == 'global':
        s = e[1]
    elif k == 'genv':
        s = '_G[%s]' % tostr(e[1])
    elif k == 'vararg':
        s = '...'
    elif k == 'field':
        base = tostr(e[1], PREC['atom'])
        if e[1][0] in ('bin', 'un'):
            base = '(' + tostr(e[1]) + ')'
        if IDENT_RE.match(e[2]):
            s = base + '.' + e[2]
        else:
            s = base + '[' + lua_quote(e[2].encode()) + ']'
    elif k == 'idx':
        base = tostr(e[1], PREC['atom'])
        if e[1][0] in ('bin', 'un'):
            base = '(' + tostr(e[1]) + ')'
        key = e[2]
        dot = None
        if key[0] in ('str', 'kstr'):
            try:
                nm = key[1].decode('ascii')
            except Exception:
                nm = None
            if nm and IDENT_RE.match(nm) and nm not in LUA_KEYWORDS:
                dot = nm
        if dot:
            s = base + '.' + dot
        else:
            s = base + '[' + tostr(key) + ']'
    elif k == 'call':
        fn = e[1]
        fs = tostr(fn, PREC['atom'])
        if fn[0] in ('bin', 'un'):
            fs = '(' + tostr(fn) + ')'
        s = fs + '(' + ', '.join(tostr(a) for a in e[2]) + ')'
    elif k == 'method':
        base = tostr(e[1], PREC['atom'])
        if e[1][0] in ('bin', 'un'):
            base = '(' + tostr(e[1]) + ')'
        s = base + ':' + e[2] + '(' + ', '.join(tostr(a) for a in e[3]) + ')'
    elif k == 'unpack':
        s = 'unpack(' + tostr(e[1]) + ')'
    elif k == 'unpackm':
        s = 'unpack(' + ', '.join(tostr(a) for a in e[1]) + ')'
    elif k == 'un':
        op = e[1]
        sub = tostr(e[2], PREC['un'])
        if op == 'not':
            s = 'not ' + sub
        elif op == '-':
            s = '-' + sub
        elif op == '#':
            s = '#' + sub
        else:
            s = op + ' ' + sub
    elif k == 'bin':
        op = e[1]
        p = PREC[op]
        ls = tostr(e[2], p)
        rs = tostr(e[3], p + 1 if op in ('..', '^') else p, True)
        s = ls + ' ' + op + ' ' + rs
    elif k == 'table':
        parts = []
        for it in e[1]:
            if it[0] == 'item':
                parts.append(tostr(it[1]))
            else:
                kk, vv = it[1], it[2]
                if kk[0] == 'str':
                    try:
                        nm = kk[1].decode('ascii')
                    except Exception:
                        nm = None
                    if nm and IDENT_RE.match(nm):
                        parts.append(nm + ' = ' + tostr(vv))
                    else:
                        parts.append('[' + tostr(kk) + '] = ' + tostr(vv))
                else:
                    parts.append('[' + tostr(kk) + '] = ' + tostr(vv))
        s = '{' + ', '.join(parts) + '}'
    elif k == 'vmclosure':
        s = 'fn_%d' % e[1]
    elif k == 'rawfunc':
        s = e[1]
    else:
        s = '<%s>' % (e,)
    if prec_of(e) < parent_prec:
        return '(' + s + ')'
    return s


def expr_deps(e):
    pass
    regs = set()
    vol = [False]

    def rec(x):
        if not isinstance(x, tuple):
            return
        k = x[0]
        if k == 'reg':
            regs.add(x[1]); return
        if k in ('cell', 'cellref', 'cellidx', 'field', 'idx', 'global', 'genv'):
            vol[0] = True
        for c in children(x):
            rec(c)
    rec(e)
    return regs, vol[0]


def norm_stmt(s, fentry):
    k = s[0]
    if k == 'assign':
        return ('assign', [norm(t, fentry) for t in s[1]],
                [norm(v, fentry) for v in s[2]])
    if k == 'callstat':
        return ('callstat', norm(s[1], fentry))
    if k == 'if':
        return ('if', norm(s[1], fentry),
                [norm_stmt(x, fentry) for x in s[2]],
                [norm_stmt(x, fentry) for x in s[3]])
    if k == 'return_expr':
        return ('return_expr', [norm(v, fentry) for v in s[1]])
    if k == 'local':
        return ('local', s[1], [norm(v, fentry) for v in s[2]])
    if k == 'while':
        return ('while', norm(s[1], fentry), [norm_stmt(x, fentry) for x in s[2]])
    if k == 'do':
        return ('do', [norm_stmt(x, fentry) for x in s[1]])
    return s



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
