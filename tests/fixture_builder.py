# Proton Services made this. Credit us.
import random

from veloix.decoders import cipher_decode, decode_base85, decode_base91, lua_unescape


DEFAULT_ALPHABET = (
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    "0123456789!#$%&()*+,-./:;<=>?@[]^_`{|}~\"'\\"
)


def make_alphabet(seed: int) -> bytes:
    rng = random.Random(seed)
    chars = list(DEFAULT_ALPHABET)
    rng.shuffle(chars)
    return "".join(chars[:91]).encode("ascii")


def encode_base85(data: bytes) -> bytes:
    out = bytearray()
    index = 0
    while index < len(data):
        chunk = data[index:index + 4]
        value = int.from_bytes(chunk.ljust(4, b"\x00"), "big")
        count = len(chunk) + 1
        digits = [0] * 5
        for position in range(4, -1, -1):
            digits[position] = value % 85
            value //= 85
        for digit in digits[:count]:
            out.append(digit + 33)
        index += len(chunk)
    return bytes(out)


def encode_base91(data: bytes, alphabet: bytes) -> bytes:
    out = bytearray()
    buffer = 0
    bits = 0
    for byte in data:
        buffer |= byte << bits
        bits += 8
        if bits > 13:
            value = buffer & 8191
            if value > 88:
                buffer >>= 13
                bits -= 13
            else:
                value = buffer & 16383
                buffer >>= 14
                bits -= 14
            out.append(alphabet[value % 91])
            out.append(alphabet[value // 91])
    if bits:
        out.append(alphabet[buffer % 91])
        if bits > 7 or buffer > 90:
            out.append(alphabet[buffer // 91])
    result = bytes(out)
    if decode_base91(result, alphabet) != data:
        raise ValueError("base91 roundtrip mismatch")
    return result


def encrypt_bytes(plain: bytes, first: int, step: int, initial: int) -> bytes:
    raw = bytearray()
    previous = initial
    for index, byte in enumerate(plain, 1):
        key = (first + index * step + previous) & 0xFF
        encoded = (byte + key) & 0xFF
        raw.append(encoded)
        previous = encoded
    result = bytes(raw)
    if cipher_decode(result, first, step, initial) != plain:
        raise ValueError("cipher roundtrip mismatch")
    return result


def lua_escape(data: bytes) -> str:
    out = []
    for byte in data:
        if 32 <= byte < 127 and byte not in (34, 92):
            out.append(chr(byte))
        elif byte == 34:
            out.append('\\"')
        elif byte == 92:
            out.append("\\\\")
        else:
            out.append("\\%03d" % byte)
    return "".join(out)


def build_container(entries: list[bytes]) -> bytes:
    out = bytearray()
    for entry in entries:
        if len(entry) > 65535:
            raise ValueError("entry too large")
        out.append((len(entry) >> 8) & 0xFF)
        out.append(len(entry) & 0xFF)
        out.extend(entry)
    return bytes(out)


def build_synthetic_source(
    seed: int = 7,
    cipher=(41, 73, 109),
    extra_entries: int = 4,
    root_handler: int = 1,
    closure_handler: int = 4,
    with_closure: bool = True,
    gate: bool = False,
) -> str:
    alphabet = make_alphabet(seed)
    first, step, initial = cipher
    encrypted_text = b"synthetic hello"
    closure_text = b"closure hello"
    plain_entries = [
        b"handler_1",
        b"handler_2",
        b"padding_" + str(seed).encode("ascii"),
    ]
    entries = [None] * 6
    entries[0] = plain_entries[0]
    entries[1] = plain_entries[1]
    entries[2] = encrypt_bytes(encrypted_text, first, step, initial)
    entries[3] = b"handler_4"
    entries[4] = encrypt_bytes(closure_text, first, step, initial)
    entries[5] = b"unused_handler"
    for index in range(extra_entries):
        text = ("extra_%d_%d" % (seed, index)).encode("ascii")
        if index % 2 == 0:
            raw = encrypt_bytes(text, first, step, initial)
        else:
            raw = text
        entries.append(raw)
    packed = build_container(entries)
    encoded_entries = bytes(packed)
    alphabet_text = encode_base85(alphabet)
    payload_text = encode_base91(packed, alphabet)
    if decode_base85(alphabet_text) != alphabet:
        raise ValueError("alphabet base85 roundtrip mismatch")
    handler_four_key = 4
    if not with_closure:
        handler_four_key = 4
    lines = [
        "-- This file was protected using VELOIX Obfuscator",
        'local _cRA=_aWV("%s")' % lua_escape(alphabet_text),
        "local _KDI={}",
        "do",
        '    local _d=_bWA("%s")' % lua_escape(payload_text),
        "    local _buf={}",
        "    local _i=1",
        "    while _i<=#_d do",
        "        local _n=_d:byte(_i)*256+_d:byte(_i+1)",
        "        _buf[#_buf+1]=_d:sub(_i+2,_i+1+_n)",
        "        _i=_i+2+_n",
        "    end",
        "    _KDI=_buf",
        "end",
        "local U={{},{},{},{},{},{},{}}",
        "local _tmp",
        "_tmp=0x%02x;U[0x4][0x1]=_tmp" % first,
        "_tmp=0x%02x;U[0x5][0x1]=_tmp" % step,
        "_tmp=0x%02x;U[0x6][0x1]=_tmp" % initial,
        "local _H={",
        "    [_KDI[1]]=function(_,U,B,R,P,X)",
        ]
    closure_wrapper = (
        "        _.s1=function(...)local H,G,S;H={};H.s1={...};S={U[0x1],{}};G=_KDI[%d];while G do G=X[G](H,S,B,R,P,X)end;return R(H.s0)end"
        % closure_handler
    )
    if gate:
        lines.extend([
            '        _.s1=B["print"]',
            '        _.s2="pass"',
            "        _.s1(_.s2)",
            "        if _.s3 then return _KDI[2] else return _KDI[3] end",
            "    end,",
            "    [_KDI[2]]=function(_,U,B,R,P,X)",
            closure_wrapper,
            '        _.s2=B["pcall"]',
            "        _.s2(_.s1)",
            "        return _KDI[6]",
            "    end,",
            "    [_KDI[3]]=function(_,U,B,R,P,X)",
            '        _.s1=B["print"]',
            '        _.s2="fail"',
            "        _.s1(_.s2)",
            "        return false",
            "    end,",
        ])
    else:
        lines.extend([
            closure_wrapper,
            '        _.s2=B["pcall"]',
            "        _.s2(_.s1)",
            "        return _KDI[2]",
            "    end,",
            "    [_KDI[2]]=function(_,U,B,R,P,X)",
            '        _.s1=B["print"]',
            "        _.s2=_KDI[3]",
            "        _.s1(_.s2)",
            "        return false",
            "    end,",
        ])
    lines.extend([
        "    [_KDI[4]]=function(_,U,B,R,P,X)",
        '        _.s1=B["print"]',
        "        _.s2=_KDI[5]",
        "        _.s1(_.s2)",
        "        return false",
        "    end,",
        "    [_KDI[6]]=function(_,U,B,R,P,X)",
        '        _.s1=B["print"]',
        "        _.s2=_KDI[3]" if gate else '        _.s2="unused handler"',
        "        _.s1(_.s2)",
        "        return false",
        "    end,",
        "}",
        "local X={};G={S,K};H=_KDI[%d];while H do H=R[H](X,G,_,U,B,R)end;return U(X.s0)" % root_handler,
        "",
    ])
    source = "\n".join(lines)
    return source
