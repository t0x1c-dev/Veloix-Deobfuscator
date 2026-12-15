-- This file was protected using VELOIX Obfuscator
local _cRA=_aWV("7oNkk4<lFd=%H@<G#UP.3Dj^1/o`io@lemZ>C&1a?RS<b5W;/M:1RHk4^*)<:Gkfm?;`IL-VJeXHpMgoAh&3Q/44B*1+POWBe_D[AO7YU03)j<C1gf")
local _KDI={}
do
    local _d=_bWA("z:I4K1*CEQq=\\b\\M)MfHqi?T~9:GR%'!5BEdNRKNVFW\"q~~<|vE\\>F3D/R%\"TSybM{r0U{29gS|8R^8zrk|2yd6\\4i@+$eIQ{^b#\\Md*#}Zy!9kMuS|'6Xh&aiUF*a<ZA#S/xA!VBL|jILCQ++:95(>)x<")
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
_tmp=0x29;U[0x4][0x1]=_tmp
_tmp=0x49;U[0x5][0x1]=_tmp
_tmp=0x6d;U[0x6][0x1]=_tmp
local _H={
    [_KDI[1]]=function(_,U,B,R,P,X)
        _.s1=function(...)local H,G,S;H={};H.s1={...};S={U[0x1],{}};G=_KDI[4];while G do G=X[G](H,S,B,R,P,X)end;return R(H.s0)end
        _.s2=B["pcall"]
        _.s2(_.s1)
        return _KDI[2]
    end,
    [_KDI[2]]=function(_,U,B,R,P,X)
        _.s1=B["print"]
        _.s2=_KDI[3]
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
        _.s2="unused handler"
        _.s1(_.s2)
        return false
    end,
}
local X={};G={S,K};H=_KDI[1];while H do H=R[H](X,G,_,U,B,R)end;return U(X.s0)
