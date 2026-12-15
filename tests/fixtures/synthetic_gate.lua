-- This file was protected using VELOIX Obfuscator
local _cRA=_aWV(".lTI383p]5E&_rT0J6OU=AV(J1G;]t4sk\\l9O0e^;c+oF>]!,Y:/>pU/Mq-44B5m29dP!AH\"L]4=(#bl;Hn9PIPlL-?[=7f,Xat*,%WMjCas=C6UjZ")
local _KDI={}
do
    local _d=_bWA("]&vVfD[5?P/-{9{!r!R8/$#.1X&+p'x&]gp{%L(,y|V`pZ_OW0?{,KB'l%ka.7}9q_F<b&FrJ/`0gbET)EW_}O={V$\\z2\"vPgM9AI!-Hgw1<[qJ^8h<T<Y%fqS(a\\0~`>+/4_a_siZfr^/LZ!(/I#3HI;UvP4w942XJ?6`i5sBT|z7YG`lz..jWzC\"5;0L^Y7D;=`%z8i$3+8MicTN&C6UnuE757T9=_Y>^|+*`L&y5Pzz&XUQEq^=Z+gaeQmu.(,#*tQ;X")
    local _buf={}
    local _i=1
    while _i<=#_d do
        local _n=_d:byte(_i)*256+_d:byte(_i+1)
        _buf[#_buf+1]=_d:sub(_i+2,_i+1+_n)
        _i=_i+2+_n
    end
    _KDI=_buf
end
local U={{},{},{},{},{},{},{}}
local _tmp
_tmp=0x63;U[0x4][0x1]=_tmp
_tmp=0x07;U[0x5][0x1]=_tmp
_tmp=0xc9;U[0x6][0x1]=_tmp
local _H={
    [_KDI[1]]=function(_,U,B,R,P,X)
        _.s1=B["print"]
        _.s2="pass"
        _.s1(_.s2)
        if _.s3 then return _KDI[2] else return _KDI[3] end
    end,
    [_KDI[2]]=function(_,U,B,R,P,X)
        _.s1=function(...)local H,G,S;H={};H.s1={...};S={U[0x1],{}};G=_KDI[4];while G do G=X[G](H,S,B,R,P,X)end;return R(H.s0)end
        _.s2=B["pcall"]
        _.s2(_.s1)
        return _KDI[6]
    end,
    [_KDI[3]]=function(_,U,B,R,P,X)
        _.s1=B["print"]
        _.s2="fail"
        _.s1(_.s2)
        return false
    end,
    [_KDI[4]]=function(_,U,B,R,P,X)
        _.s1=B["print"]
        _.s2=_KDI[5]
        _.s1(_.s2)
        return false
    end,
    [_KDI[6]]=function(_,U,B,R,P,X)
        _.s1=B["print"]
        _.s2=_KDI[3]
        _.s1(_.s2)
        return false
    end,
}
local X={};G={S,K};H=_KDI[1];while H do H=R[H](X,G,_,U,B,R)end;return U(X.s0)
