-- GEOMETRIA GA-009 R1. Use scalar doubles throughout, including the basis change.
local M = {limit=96, cap=1024}
function M.escape(x,y,a,b)
    for k=0,M.limit do
        if x*x+y*y>4 then return k end
        x,y=x*x-y*y+a,2*x*y+b
    end
    return nil
end
function M.pair(n)
    assert(type(n)=="number" and n%1==0 and n>=1 and n<=8,"Clock index must be 1–8")
    local p,q=1,1
    for i=2,n do p,q=q,p+q end
    return p,q
end
function M.jacobi(A,B,C)
    local function axis(u,v,w,s)
        local out={}
        for i=1,3 do out[i]=(u*A[i]+v*B[i]+w*C[i])/math.sqrt(s) end
        return table.freeze(out)
    end
    return axis(-1,1,0,2),axis(-1,-1,2,6),axis(1,1,1,3)
end
function M.observe(d)
    local a,b,u,v,n,t,o=d.a,d.b,d.u,d.v,d.n,d.t,d.offset
    for _,key in {"a","b","u","v","n","t","offset"} do
        assert(type(d[key])=="number" and math.abs(d[key])<math.huge,"Enter all seven numbers")
    end
    assert(a*a+b*b<=4,"Parameter magnitude exceeds 2")
    assert(math.max(math.abs(u),math.abs(v))<=2,"Seed coordinates must be within ±2")
    assert(t>=0 and t<=360 and math.abs(o)<=180,"Clock 0–360°, offset ±180°")
    local p,q=M.pair(n)
    local ka,kb=M.escape(0,0,a,b),M.escape(u,v,a,b)
    local phase=((q-p)*t+o)*(2*math.pi)/360
    local A=table.freeze({(ka or M.limit)/M.limit,0,0})
    local B=table.freeze({0,(kb or M.limit)/M.limit,0})
    local C=table.freeze({0,0,math.sin(phase)})
    local rho,lambda,center=M.jacobi(A,B,C)
    return table.freeze({input=table.freeze({a=a,b=b,u=u,v=v,n=n,t=t,offset=o}),
        p=p,q=q,ka=ka,kb=kb,phase=phase,A=A,B=B,C=C,rho=rho,lambda=lambda,center=center})
end
function M.hotel(max)
    if max==nil then max=M.cap end
    assert(max%1==0 and max>=1 and max<=M.cap,"Invalid capacity")
    local log={}
    local h={}
    function h:admit(d)
        assert(#log<max,"Register full")
        local e=table.freeze({id=#log+1,state=M.observe(d)})
        table.insert(log,e)
        return e
    end
    function h:read(room)
        assert(room%1==0 and room>=0 and room<#log,"Empty room")
        return log[#log-room]
    end
    function h:size() return #log end
    function h:history() return table.clone(log) end
    return table.freeze(h)
end
return table.freeze(M)
