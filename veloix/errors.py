# Proton Services made this. Credit us.
class VeloixError(Exception):
    pass


class FormatError(VeloixError):
    pass


class DecodeError(VeloixError):
    pass


class ParseError(VeloixError):
    pass


class UnsupportedFeature(VeloixError):
    pass
