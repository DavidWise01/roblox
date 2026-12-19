-- Four furnished galleries show one page of the GA-009 observation register.
-- Only the architecture moves. The original walkable footprint remains authoritative.
local TweenService=game:GetService("TweenService")
local V=Vector3.new
local function bind(room,depth)
    local origin=V(0,0,-48*depth)
    local sign=room.Marquee:FindFirstChildWhichIsA("TextLabel",true)
    local title=sign.Text
    local shell={}
    local trim=Instance.new("Folder")
    trim.Name="JacobiVault"
    trim.Parent=room
    local function beam(name,color,material)
        local part=Instance.new("Part")
        part.Name=name
        part.Anchored=true
        part.CanCollide=false
        part.CanTouch=false
        part.CanQuery=false
        part.Material=material
        part.Color=color
        part.CastShadow=false
        part.Parent=trim
        return part
    end
    for _,part in room:GetChildren() do
        local name=part.Name
        if name=="Wall" or name=="Marble" or name=="Ceiling" or name=="Pillar" or name=="Chandelier" or name=="Inlay" then
            table.insert(shell,{part=part,pos=part.Position-origin,size=part.Size,color=part.Color})
            if name=="Wall" and part.Size.X<2 then
                -- Keep players inside the server's floor even in a wider gallery.
                local rail=beam("Boundary",part.Color,part.Material)
                rail.Size=V(1,7,36)
                rail.Position=origin+V(part.Position.X,3.5,0)
                rail.Transparency=1
                rail.CanQuery=true
                rail.CanCollide=true
            end
        end
    end
    local ribs={}
    for _,z in {-15,-7,1,9,16} do
        for side=-1,1,2 do
            local bronze=beam("Rib",Color3.fromHex("AD8049"),Enum.Material.Metal)
            local strip=beam("Filament",Color3.new(1,1,1),Enum.Material.Neon)
            table.insert(ribs,{z=z,side=side,rib=bronze,strip=strip})
        end
    end
    local last
    return function(entry,age)
        if last==(entry and entry.id or 0) then return end
        local initial=last==nil
        last=entry and entry.id or 0
        local function move(part,props)
            if initial then
                for k,v in props do part[k]=v end
            else
                TweenService:Create(part,TweenInfo.new(.75,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),props):Play()
            end
        end
        local s=entry and entry.state
        local zero={0,0,0}
        local r,l,g=zero,zero,zero
        if s then r,l,g=s.rho,s.lambda,s.center end
        local west,east=-6*r[1],6*r[2]
        local width=48+west+east
        local mid=(east-west)/2
        local height=s and 22+4*l[3] or 18
        local hue=(.12+.37*g[1]+.21*g[2]+.42*g[3])%1
        local glow=Color3.fromHSV(hue,.58,1)
        local ridge=mid+6*(l[1]-l[2])
        room:SetAttribute("ObservationID",entry and entry.id or nil)
        room:SetAttribute("RegisterRoom",entry and age or nil)
        sign.Text=entry and (title.."   ·   R"..age.." / ID "..entry.id) or title
        for _,b in shell do
            local part=b.part
            local n=part.Name
            local pos,size,color=b.pos,b.size,b.color
            if n=="Marble" or n=="Ceiling" then
                size=V(width,size.Y,size.Z)
                pos=V(mid,n=="Ceiling" and height+.5 or pos.Y,0)
            elseif n=="Wall" or n=="Pillar" then
                local endWall=size.X>2
                size=V(endWall and width or size.X,height,size.Z)
                pos=V(endWall and mid or pos.X+(pos.X<0 and -west or east),height/2,pos.Z)
            elseif n=="Chandelier" and s then
                pos=V(5*(g[2]-g[1]),height-2.5,7*g[3])
                size=V(6+5*g[1],.4,4+5*g[2])
                color=glow
            elseif n=="Inlay" and s then
                pos=V(pos.X*(1+.32*math.abs(g[3])),pos.Y,0)
                color=glow
            end
            move(part,{Position=origin+pos,Size=size,Color=color})
        end
        for _,b in ribs do
            local x=b.side<0 and -23.5-west or 23.5+east
            local start=origin+V(x,16.9,b.z)
            local finish=origin+V(ridge,height-.45,b.z)
            local cf=CFrame.lookAt((start+finish)/2,finish)
            local span=(finish-start).Magnitude+.1
            move(b.rib,{CFrame=cf,Size=V(.55,.45,span),Transparency=s and 0 or 1})
            move(b.strip,{CFrame=cf*CFrame.new(0,-.24,0),Size=V(.17,.06,span),Color=glow,Transparency=s and .12 or 1})
        end
    end
end
return function(hotel,register)
    local galleries={}
    for depth=0,3 do galleries[depth]=bind(hotel:WaitForChild("Room"..depth),depth) end
    return function(selected)
        local base=math.floor(selected/4)*4
        for depth=0,3 do
            local age=base+depth
            galleries[depth](age<register:size() and register:read(age) or nil,age)
        end
        return base
    end
end
