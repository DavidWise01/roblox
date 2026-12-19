-- All positions are room-local. Keep the middle aisle and the three thresholds clear.
return function(api, depth, part, sign, accent)
    local V, CF, E = api.Vector3, api.CFrame, api.Enum
    local M = E.Material
    local wood, gold, ink = "563341", "C89151", "14172A"
    local function box(name,x,y,z,w,h,d,color,mat,angle)
        local p=part(name,V.new(w,h,d),V.new(x,y,z),color,mat)
        if name=="Firefly" or name=="FlyingPage" or name=="Pendulum" or name=="Wire" then
            p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
        end
        if angle then p.CFrame *= CF.Angles(0,0,math.rad(angle)) end
        return p
    end
    local function orb(name,x,y,z,w,h,d,color,mat,angle)
        local p=box(name,x,y,z,w,h,d,color,mat,angle)
        if w==h and h==d then
            p.Shape=E.PartType.Ball
        else
            local mesh=api.Instance.new("SpecialMesh")
            mesh.MeshType=E.MeshType.Sphere
            mesh.Parent=p
        end
        return p
    end
    local function light(p,color,range,power)
        local source=api.Instance.new("PointLight")
        source.Color=api.Color3.fromHex(color)
        source.Range,source.Brightness=range,power
        source.Parent=p
    end
    local function plinth(x,z)
        box("Foot",x,.27,z,4,.5,3.4,gold,M.Metal)
        box("Plinth",x,1.92,z,3.5,2.9,3,ink,M.Marble)
        box("Rim",x,3.45,z,3.9,.25,3.4,accent,M.Neon)
        box("Top",x,3.68,z,4,.22,3.5,wood,M.Wood)
    end
    local function lamp(x,z)
        box("LampBase",x,.3,z,2,.6,2,ink,M.Marble)
        box("LampStem",x,3.25,z,.24,6,.24,gold,M.Metal)
        local shade=orb("Lamp",x,6.5,z,1.7,2.3,1.7,"FFDD9E",M.Neon)
        light(shade,"FFC488",14,1.8)
        box("Finial",x,7.82,z,.45,.45,.45,gold,M.Metal,45)
    end

    local stand = 11.6
    local exhibit
    if depth==0 then
        -- The concierge is missing. A brass bell still answers.
        box("Reception",-10,1.8,-1,10,3.55,3.2,wood,M.Wood)
        box("Counter",-10,3.68,-1,10.6,.32,3.65,gold,M.Metal)
        box("Kickplate",-10,.35,-1,10.2,.35,3.45,gold,M.Metal)
        sign(box("Welcome",-10,2,.65,8,1.45,.15,ink),"RECEPTION",accent)
        box("BellBase",-8,4,-1,2.4,.28,2,ink)
        exhibit=orb("Bell",-8,4.28,-1,2.1,1.3,1.8,"E7AD56",M.Metal)
        orb("BellButton",-8,5.04,-1,.56,.28,.55,accent,M.Neon)
        box("Register",-12,4,-1,2.2,.32,1.7,"803748",M.Fabric)
        for i=0,2 do
            local x=9+i*.3
            box("Suitcase",x,.89+i*1.65,0,5-i*.6,1.6,2.6,({"84412E","306366","9A5C3C"})[i+1],M.Wood)
            for _,s in {-1,1} do
                box("Strap",x+s*1.28,.89+i*1.65,0,.23,1.63,2.66,gold,M.Metal)
            end
            box("Clasp",x,1+i*1.65,1.34,.62,.35,.12,accent,M.Metal)
        end
        for _,s in {-1,1} do
            lamp(s*18,4)
            box("Sofa",s*20,1,-3,4,2,10,"84384E",M.Fabric)
            box("SofaBack",s*21.8,2.6,-3,1,3.2,10,"6C2B48",M.Fabric)
            for _,p in {-1,1} do box("Armrest",s*20,2.4,-3+p*4.6,4,1.8,.85,wood,M.Wood) end
        end
    elseif depth==1 then
        -- Endless stacks, a leaning ladder and an open book with a lit spine.
        local colors={"9C4543","367373","BF793A","76528A","DDAC66","346079","963352"}
        for _,s in {-1,1} do
            for _,z in {-7,6} do
                box("ShelfBack",s*22,6.55,z,1,13,11,wood,M.Wood)
                for _,endSide in {-1,1} do
                    box("Bookend",s*20.9,6.5,z+endSide*5.3,3,13,.4,gold,M.Wood)
                end
                for row=0,4 do
                    box("Shelf",s*20.8,.45+row*3,z,3.2,.28,11,wood,M.Wood)
                    if row<4 then
                        for i=0,5 do
                            local height=1.5+((i+row*2)%4)*.3
                            local color=colors[1+(i*3+row+s)%#colors]
                            box("Books",s*20.65,.61+row*3+height/2,z-4.2+i*1.68,2.4,height,1.56,color,M.Fabric)
                        end
                    end
                end
            end
            lamp(s*16,1)
        end
        -- Reading nook opposite the ledger.
        box("ReadingRug",-11,.07,-2,11,.1,9,"78374B",M.Fabric)
        box("Seat",-12,1.45,-3,5,2.85,4.8,"306069",M.Fabric)
        box("Backrest",-12,3.5,-5,5,4.5,1,"27515F",M.Fabric)
        for _,side in {-1,1} do
            box("ChairArm",-12+side*2.22,2.3,-2.85,.66,2.45,4.55,wood,M.Wood)
            box("Tack",-12+side*1.2,4.5,-4.45,.26,.26,.16,gold,M.Metal,45)
        end
        for i=0,4 do
            local x=-8+i%2*.35
            box("BookCover",x,.42+i*.68,-2,2.5,.65,3.2,colors[i+1],M.Fabric)
            box("Paper",x,.42+i*.68,-.4,2.22,.39,.06,"F2CF95")
        end
        for _,z in {-5,-2} do box("Rail",17.8,6,z,.25,12.35,.3,gold,M.Wood,-12) end
        for i=1,8 do box("Rung",16.55+i*.29,i*1.35,-3.5,.35,.25,3.4,wood,M.Wood) end
        plinth(stand,-1)
        for _,s in {-1,1} do
            box("Binding",stand+s,4.1,-1,2.13,.29,2.7,"A14132",M.Wood,15*s)
            box("Pages",stand+s,4.36,-1,2.08,.25,2.52,"FFDE9B",M.SmoothPlastic,15*s)
            for i=1,4 do box("Ink",stand+s,4.51,-2+i*.4,1.4,.04,.06,wood,M.SmoothPlastic,15*s) end
        end
        exhibit=box("Ledger",stand,4.23,-1,.18,.24,2.78,accent,M.Neon)
        for i=1,5 do
            box("FlyingPage",stand+math.sin(i)*1.1,5+i*.9,-1+math.cos(i),1.1,.07,1.4,"FFCA82",M.Neon,i*27)
        end
    elseif depth==2 then
        -- An indoor grove. A glass specimen casts a mint glow on the pedestal.
        for _,s in {-1,1} do
            for _,z in {-8,2,11} do
                local x=s*19
                box("Planter",x,1.15,z,5,2.25,5,"22404B",M.Marble)
                box("Soil",x,2.28,z,4.7,.25,4.7,"342731",M.Ground)
                box("Trunk",x,5,z,1.1,6.2,1.1,"71473B",M.Wood)
                for _,side in {-1,1} do
                    box("Branch",x+side,7,z,.45,3.8,.5,wood,M.Wood,-side*35)
                    orb("Canopy",x+side*2,9,z,4.2,4.8,5.6,"237568",M.Grass,side*25)
                    orb("LightFruit",x+side*2,7.4,z+2,1,1.4,1,accent,M.Neon)
                end
                orb("Crown",x,11.3,z,6,5.5,6,"268879",M.Grass)
                light(orb("Flower",x-s*2,3.3,z,1.25,1.25,1.25,"F6A3DD",M.Neon),"68FFD2",12,1.8)
            end
        end
        -- A shallow pool with lotus blossoms and a stepped fountain.
        box("Basin",11,.55,-2,9,1.1,9,"24505C",M.Marble)
        box("Pool",11,1.15,-2,8.4,.16,8.4,"248A95",M.Glass)
        for i=1,3 do
            box("Fountain",12,1.25+i*.86,-4,5-i,.95,5-i,"3A7482",M.Marble)
            box("Cascade",12,1.25+i*.86,-4+(5-i)*.5,1.12,1,.16,accent,M.Neon)
        end
        orb("Spring",12,4.55,-4,.85,.85,.85,"ADFFD2",M.Neon)
        for _,v in {{9,0},{12.8,.45},{8.4,-3}} do
            orb("LilyPad",v[1],1.32,v[2],2.35,.2,1.98,"54A259",M.Grass)
            for i=-1,1 do
                orb("Lotus",v[1]+.37*i,1.64,v[2],.58,.98,.6,"FCA6DC",M.Neon,-40*i)
            end
        end
        plinth(-stand,-1)
        for i=1,7 do
            local a=i*2*math.pi/7
            orb("Petal",-stand+1.1*math.cos(a),4.65+math.sin(a),-1,.8,2,.6,"47BFAF",M.SmoothPlastic,i*360/7-90)
        end
        exhibit=orb("Seed",-stand,4.65,-.52,1.1,1.1,.9,"FFEE9B",M.Neon)
        for i=1,13 do
            local x=12*math.sin(i*2.4)
            orb("Firefly",x,6+math.sin(i)*2,-5+math.cos(i*4)*2,.24,.24,.24,accent,M.Neon)
        end
    else
        -- Nested mirror frames and a suspended phase wave over the aisle.
        for _,s in {-1,1} do
            for _,z in {-7,6} do
                local glass=box("Mirror",s*22.6,7,z,.4,12,10,"61629D",M.Glass)
                glass.Reflectance=.55
                for i=0,2 do
                    local x=s*(22.2-i*.18)
                    for _,edge in {-1,1} do
                        box("MirrorFrame",x,7+edge*(6-i),z,.22,.18,10-2*i,accent,M.Neon)
                        box("MirrorFrame",x,7,z+edge*(5-i),.22,12-2*i,.18,accent,M.Neon)
                    end
                end
            end
        end
        -- Upright piano with two octaves and a brass music stand.
        box("Upright",-12,3.05,-4,9,6,2.8,wood,M.Wood)
        box("Soundboard",-12,4.65,-2.55,8.1,2.15,.15,ink,M.Wood)
        box("PianoLid",-12,6.17,-4,9.5,.26,3.2,gold,M.Metal)
        box("Keyboard",-12,3.05,-1.9,9,.46,1.6,ink,M.Wood)
        for i=0,13 do
            local x=-15.9+.6*i
            box("Ivory",x,3.37,-1.9,.56,.2,1.43,"FFF0C8")
            if i%7~=2 and i%7~=6 then box("Ebony",x+.3,3.55,-2.24,.29,.21,.75,ink) end
        end
        for _,side in {-1,1} do
            box("Leg",-12+side*4,1.48,-1.8,.37,2.96,.42,wood,M.Wood)
            box("Score",-12+side*.9,4.74,-2.31,1.75,2,.14,"FFE6BE")
            for i=1,5 do box("Staff",-12+side*.9,4.15+.21*i,-2.22,1.42,.045,.06,ink) end
        end
        box("Bench",-12,1.05,1,4.1,2,1.8,"693563",M.Fabric)
        for i=-6,6 do
            local y=14.8+1.15*math.sin(i*.8)
            box("Wire",i*2,(18+y)/2,-2,.055,18-y,.055,gold,M.Metal)
            orb("Pendulum",i*2,y,-2,.95,.95,.95,if i%2==0 then accent else "88F9FD",M.Neon)
        end
        plinth(stand,-1)
        orb("ClockCase",stand,5.7,-1,4.1,4.1,1,gold,M.Metal)
        exhibit=orb("Clock",stand,5.7,-.62,3.7,3.7,.5,ink)
        for i=0,11 do
            local a=math.rad(30*i)
            box("Tick",stand+1.54*math.sin(a),5.7+1.54*math.cos(a),-.35,.12,.29,.1,accent,M.Neon,-i*30)
        end
        box("Minute",stand,6.35,-.27,.12,1.3,.12,"FFF5CD",M.Neon)
        box("Hour",stand+.47,5.7,-.27,1,.16,.12,"FFF5CD",M.Neon)
        orb("Hub",stand,5.7,-.2,.32,.32,.22,accent,M.Neon)
    end
    light(exhibit,accent,11,2)
    local prompt=api.Instance.new("ProximityPrompt")
    prompt.Name="Inspect"
    prompt.ObjectText=({"Concierge bell","Guest ledger","Glass seed","Stopped clock"})[depth+1]
    prompt.ActionText=if depth==0 then "Ring" else "Investigate"
    prompt.MaxActivationDistance=7
    prompt.RequiresLineOfSight=false
    prompt.Parent=exhibit
    return exhibit
end
