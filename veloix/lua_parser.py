# Proton Services made this. Credit us.
import re
from .lua_lexer import tokenize
from .decoders import lua_unescape

def parse_int(txt):
    txt = txt.strip()
    if txt.lower().startswith('0b'):
        return int(txt, 2)
    return int(txt, 0)


def split_ups(ups):
    text = ups.strip()
    if text.startswith('{') and text.endswith('}'):
        text = text[1:-1]
    items = []
    depth = 0
    current = []
    for ch in text:
        if ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
        if ch == ',' and depth == 0:
            items.append(''.join(current).strip())
            current = []
        else:
            current.append(ch)
    tail = ''.join(current).strip()
    if tail:
        items.append(tail)
    return [item for item in items if item]


KDI_NAME = '_KDI'
VMC_RE = None


def configure_kdi_name(name):
    global KDI_NAME, VMC_RE
    KDI_NAME = name
    VMC_RE = re.compile(
        r'function\(\.\.\.\)local ([A-Za-z_]\w*),([A-Za-z_]\w*),([A-Za-z_]\w*);\1=\{\};\1\.s1=\{\.\.\.\};'
        r'\3=(\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}|[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*);'
        r'\2=' + re.escape(name) + r'\[(\d+)\];while \2 do \2=[A-Za-z_]\w*\[\2\]\([^)]*\)end;'
        r'return [A-Za-z_]\w*\(\1\.s0\)end')


BINOPS = [
    ('or',), ('and',),
    ('<', '>', '<=', '>=', '~=', '=='),
    ('..',),
    ('+', '-'),
    ('*', '/', '//', '%'),
]


def match_end(toks, i):
    depth = 0
    pending_do = False
    k = i
    while k < len(toks):
        kind, text, pos = toks[k]
        if kind == 'kw':
            if text in ('for', 'while'):
                pending_do = True
            elif text == 'do':
                pending_do = False
                depth += 1
            elif text in ('function', 'if', 'repeat'):
                depth += 1
            elif text == 'until':
                depth -= 1
                if depth == 0:
                    return k
            elif text == 'end':
                depth -= 1
                if depth == 0:
                    return k
        k += 1
    raise ValueError('no matching end')


class Parser:
    def __init__(self, toks, text):
        self.t = toks
        self.text = text
        self.i = 0

    def cur(self):
        return self.t[self.i] if self.i < len(self.t) else ('eof', '', -1)

    def at(self, text):
        return self.i < len(self.t) and self.t[self.i][1] == text

    def take(self):
        tok = self.t[self.i]
        self.i += 1
        return tok

    def expect(self, text):
        if not self.at(text):
            raise ValueError('expected %r got %r at %s' % (text, self.cur(), self.i))
        self.i += 1

    def parse_program(self, stops=()):
        stmts = []
        while self.i < len(self.t):
            if self.cur()[1] in stops:
                break
            s = self.parse_stmt()
            if s is not None:
                stmts.append(s)
            while self.at(';'):
                self.i += 1
        return stmts

    def parse_block(self, stops):
        return self.parse_program(stops)

    def parse_stmt(self):
        kind, text, pos = self.cur()
        if kind == 'kw':
            if text == 'return':
                return self.parse_return()
            if text == 'if':
                return self.parse_if()
            if text == 'local':
                self.i += 1
                names = []
                while True:
                    names.append(self.take()[1])
                    if self.at(','):
                        self.i += 1
                        continue
                    break
                exprs = []
                if self.at('='):
                    self.i += 1
                    exprs = self.parse_exprlist()
                return ('local', names, exprs)
            if text == 'while':
                self.i += 1
                cond = self.parse_expr()
                self.expect('do')
                body = self.parse_block({'end'})
                self.expect('end')
                return ('while', cond, body)
            if text == 'do':
                self.i += 1
                body = self.parse_block({'end'})
                self.expect('end')
                return ('do', body)

        first = self.parse_expr()
        if self.at(',') or self.at('='):
            targets = [first]
            while self.at(','):
                self.i += 1
                targets.append(self.parse_expr())
            self.expect('=')
            values = self.parse_exprlist()
            return ('assign', targets, values)
        return ('callstat', first)

    def parse_exprlist(self):
        out = [self.parse_expr()]
        while self.at(','):
            self.i += 1
            out.append(self.parse_expr())
        return out

    def parse_return(self):
        self.expect('return')

        if self.at(KDI_NAME) and self.i + 3 < len(self.t) and self.t[self.i + 1][1] == '['\
                and self.t[self.i + 2][0] == 'num' and self.t[self.i + 3][1] == ']':
            n = parse_int(self.t[self.i + 2][1])
            self.i += 4
            return ('return_goto', n)
        if self.at('false'):
            self.i += 1
            return ('return_halt',)
        if self.i >= len(self.t) or self.cur()[1] in ('else', 'end', 'elseif', 'until'):
            return ('return_expr', [])
        exprs = self.parse_exprlist()
        return ('return_expr', exprs)

    def parse_if(self):
        self.expect('if')
        cond = self.parse_expr()
        self.expect('then')
        thenb = self.parse_block({'else', 'elseif', 'end'})
        elseb = []
        if self.at('elseif'):
            elseb = [self.parse_if_from_elseif()]
        elif self.at('else'):
            self.i += 1
            elseb = self.parse_block({'end'})
        self.expect('end')
        return ('if', cond, thenb, elseb)

    def parse_if_from_elseif(self):

        self.expect('elseif')
        cond = self.parse_expr()
        self.expect('then')
        thenb = self.parse_block({'else', 'elseif', 'end'})
        elseb = []
        if self.at('elseif'):
            elseb = [self.parse_if_from_elseif()]
        elif self.at('else'):
            self.i += 1
            elseb = self.parse_block({'end'})
        return ('if', cond, thenb, elseb)


    def parse_expr(self):
        return self.parse_bin(0)

    def parse_bin(self, level):
        if level >= len(BINOPS):
            return self.parse_unary()
        left = self.parse_bin(level + 1)
        ops = BINOPS[level]
        while self.cur()[1] in ops and self.cur()[0] in ('op', 'kw'):
            op = self.take()[1]
            right = self.parse_bin(level + 1)
            left = ('bin', op, left, right)
        return left

    def parse_unary(self):
        kind, text, pos = self.cur()
        if kind == 'kw' and text == 'not' or kind == 'op' and text in ('-', '#', '~'):
            self.i += 1
            return ('un', text, self.parse_unary())
        return self.parse_power()

    def parse_power(self):
        base = self.parse_simple()
        if self.at('^'):
            self.i += 1
            return ('bin', '^', base, self.parse_unary())
        return base

    def parse_simple(self):
        kind, text, pos = self.cur()
        if kind == 'num':
            self.i += 1
            return self.parse_suffix(('num', parse_num(text)))
        if kind == 'str':
            self.i += 1
            return self.parse_suffix(('str', lua_unescape(text[1:-1])))
        if kind == 'kw':
            if text == 'nil':
                self.i += 1
                return self.parse_suffix(('nil',))
            if text == 'true':
                self.i += 1
                return self.parse_suffix(('bool', True))
            if text == 'false':
                self.i += 1
                return self.parse_suffix(('bool', False))
            if text == 'function':
                end = match_end(self.t, self.i)
                raw = self.text[self.t[self.i][2]:self.t[end][2] + 3]
                mm = VMC_RE.fullmatch(raw) if VMC_RE is not None else None
                if mm:
                    node = ('vmclosure', int(mm.group(5)), split_ups(mm.group(4)))
                else:
                    node = ('rawfunc', raw)
                self.i = end + 1
                return self.parse_suffix(node)
        if kind == 'op' and text == '...':
            self.i += 1
            return self.parse_suffix(('vararg',))
        if kind == 'op' and text == '{':
            return self.parse_suffix(self.parse_table())
        if kind == 'op' and text == '(':
            self.i += 1
            e = self.parse_expr()
            self.expect(')')
            return self.parse_suffix(('paren', e))
        if kind in ('name', 'kw'):
            self.i += 1
            node = ('var', text)
            return self.parse_suffix(node)
        raise ValueError('unexpected token %r' % (self.cur(),))

    def parse_table(self):
        self.expect('{')
        items = []
        while not self.at('}'):
            if self.at('['):
                self.i += 1
                k = self.parse_expr()
                self.expect(']')
                self.expect('=')
                v = self.parse_expr()
                items.append(('kv', k, v))
            elif self.cur()[0] == 'name' and self.i + 1 < len(self.t) and self.t[self.i + 1][1] == '=':
                k = self.take()[1]
                self.i += 1
                v = self.parse_expr()
                items.append(('kv', ('str', k.encode()), v))
            else:
                items.append(('item', self.parse_expr()))
            if self.at(',') or self.at(';'):
                self.i += 1
        self.expect('}')
        return ('table', items)

    def parse_suffix(self, node):
        while True:
            if self.at('.'):
                self.i += 1
                name = self.take()[1]
                node = ('field', node, name)
            elif self.at('['):
                self.i += 1
                k = self.parse_expr()
                self.expect(']')
                node = ('idx', node, k)
            elif self.at('('):
                self.i += 1
                args = []
                if not self.at(')'):
                    args = self.parse_exprlist()
                self.expect(')')
                node = ('call', node, args)
            elif self.at(':'):
                self.i += 1
                name = self.take()[1]
                self.expect('(')
                args = []
                if not self.at(')'):
                    args = self.parse_exprlist()
                self.expect(')')
                node = ('method', node, name, args)
            else:
                return node


def parse_num(text):
    t = text.lower()
    if t.startswith('0b'):
        return int(text, 2)
    if t.startswith('0x'):
        return int(text, 16)
    if '.' in text or 'e' in t:
        return float(text)
    return int(text)
