-- Run from the repository root with Lune after building the place.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local Route = require("../server/Route")
local buildRooms = require("../server/Rooms")
local interiors = require("../server/Interiors")
local checks, routes, misses = 0, 0, 0
local function check(condition, label)
    assert(condition, label)
    checks += 1
end

local other = Route.new()
local function play(path)
    routes += 1
    local s = Route.new()
    local origin = s
    for i = 1, 3 do
        local prev = s
        local k = path:sub(i,i)
        local reason
        s, reason = Route.choose(s, i-1, k)
        check(s.room == i and s.path == path:sub(1,i), "outbound")
        check(reason == (if i==3 then "mirror" else "forward"), "stage")
        check(Route.choose(s, i-1, k) == s, "delayed repeat")
        check(prev.room == i-1, "immutable predecessor")
    end
    check(s.returning and not Route.message(s):find(path,1,true), "mirror conceals ticket")
    for i = 3, 1, -1 do
        local expected = path:sub(i,i)
        for wrong in Route.doors do
            if wrong ~= expected then
                local retry, reason = Route.choose(s, i, wrong)
                check(reason == "miss" and retry.room == i and retry.path == path, "stay on miss")
                check(retry.wins == 0 and retry.misses == 1, "no false win")
                retry = Route.choose(retry, i, wrong)
                check(Route.message(retry):find(Route.doors[expected].name,1,true), "second hint")
                local recovered = Route.choose(retry, i, expected)
                check(recovered.room == i-1 and recovered.misses == 0, "recoverable")
                misses += 1
            end
        end
        local reason
        s, reason = Route.choose(s, i, expected)
        check(s.room == i-1 and s.misses == 0, "return")
        check(reason == (if i==1 then "checkout" else "back"), "return phase")
    end
    check(s.wins == 1 and s.ticket == path and s.path == "" and not s.returning, "checkout")
    check(origin.path == "" and origin.wins == 0 and other.room == 0, "guest isolation")
    local replay = Route.choose(s, 0, "B")
    check(replay.wins == 1 and replay.path == "B" and replay.room == 1, "next run")
end
for a in Route.doors do
    for b in Route.doors do
        for c in Route.doors do play(a..b..c) end
    end
end
check(routes == 27 and misses == 162, "branch coverage")
check(Route.choose(other,0,"D")==other and Route.choose(other,99,"A")==other, "invalid door/room")

-- Each of the eight stamp subsets, both early and late collection.
for mask=0,7 do
    for _,late in {false,true} do
        local guest = Route.inspect(Route.new(),0)
        check(guest.stamps==0 and Route.discovery(guest):find("Three"),"bell")
        local function inspect(i)
            check(Route.inspect(guest,0)==guest,"stale inspection")
            if bit32.btest(mask,bit32.lshift(1,i-1)) then
                local prev=guest
                guest=Route.inspect(guest,i)
                check(Route.stampCount(guest)==Route.stampCount(prev)+1,"new stamp")
                check(Route.inspect(guest,i).stamps==guest.stamps,"no duplicate")
                check(guest.note~="" and guest.path==prev.path,"discovery")
            end
        end
        for i=1,3 do
            guest=Route.choose(guest,i-1,"C")
            if not late then inspect(i) end
        end
        for i=3,1,-1 do
            if late then inspect(i) end
            local retry=Route.choose(guest,i,"A")
            check(retry.stamps==guest.stamps,"miss keeps stamps")
            guest=Route.choose(retry,i,"C")
        end
        check(guest.wins==1 and guest.stamps==0,"optional and reset")
        check((Route.discovery(guest):find("Guest 000")~=nil)==(mask==7),"secret threshold")
        check(Route.choose(guest,0,"B").note=="" and other.stamps==0,"next guest and run")
    end
end

local container = roblox.Instance.new("Folder")
local rooms = buildRooms(roblox,container,Route,interiors)
check(#container:GetChildren()==4,"four rooms")
local count = 0
for depth = 0, 3 do
    local room = rooms[depth]
    check(room.arrival.Position.Z == 8-depth*48,"landing")
    local slots = {}
    for key, spec in Route.doors do
        local door = room.doors[key]
        check(door.panel.Anchored and door.prompt.Parent == door.panel,"mounted prompt")
        check(door.prompt.ObjectText:find(spec.name,1,true),"door identity")
        check(door.prompt.MaxActivationDistance == 8,"interaction radius")
        local x = door.panel.CFrame.Position.X
        check(not slots[x] and math.abs(x)<=14,"separate slots")
        slots[x] = true
        if depth>0 then
            check(x~=rooms[depth-1].doors[key].panel.CFrame.Position.X,"permutation")
        end
        count += 1
    end
end
check(count==12,"door count")
local place = roblox.deserializePlace(fs.readFile("HilbertHotel.rbxlx"))
local baked=place.Workspace.HilbertHotel
check(place.Workspace.CurrentCamera.CFrame.Position.Z==15,"lobby edit camera")
local before=#baked:GetDescendants()
local loaded=buildRooms(roblox,baked,Route,interiors)
check(#baked:GetDescendants()==before and before==#container:GetDescendants(),"reuse baked rooms")
local parts, prompts=0,0
for depth=0,3 do
    local model=baked:FindFirstChild("Room"..depth)
    local exhibit=loaded[depth].exhibit
    check(exhibit.Name==({"Bell","Ledger","Seed","Clock"})[depth+1] and exhibit.Parent==model,"exhibit")
    check(exhibit.Inspect.MaxActivationDistance==7 and exhibit.Inspect.ObjectText~="","inspect prompt")
    check(model:FindFirstChild(({"Suitcase","Books","Canopy","Pendulum"})[depth+1]),"landmark")
    local fresh=container:FindFirstChild(model.Name):GetChildren()
    check(#fresh==#model:GetChildren(),"furnishing count")
    for i,p in model:GetChildren() do
        local ref=fresh[i]
        check(p.Name==ref.Name and p.CFrame==ref.CFrame and p.Size==ref.Size and p.Anchored,"part "..p.Name)
        parts+=1
        -- Reserve a six-stud aisle and a full-width turning lane before the doors.
        local pos=p.CFrame.Position
        local x,z=math.abs(pos.X),pos.Z+depth*48
        local low=pos.Y-p.Size.Y/2
        if p.CanCollide and low<7 and pos.Y+p.Size.Y/2>.1 then
            local span=math.abs(p.CFrame.RightVector.X)*p.Size.X/2 + math.abs(p.CFrame.UpVector.X)*p.Size.Y/2
            local near,far=z-p.Size.Z/2,z+p.Size.Z/2
            check(x-span>=3 or near>=11 or far<=-15,"aisle "..p.Name)
            check(x-span>=16 or near>=-11 or far<=-15,"door lane "..p.Name)
        end
    end
    for key,door in loaded[depth].doors do
        check(door.panel.Parent==model and door.prompt.Parent==door.panel and door.panel.Name=="Door"..key,"live mount")
    end
end
for _,p in baked:GetDescendants() do
    if p:IsA("ProximityPrompt") then prompts+=1 end
end
check(prompts==16,"12 entrances and 4 exhibits")
print(parts,"anchored parts |",prompts,"prompts")
local scripts = {
    JacobiRooms="lua/client/JacobiRooms.luau",
    Jacobi="lua/client/Jacobi.luau", JacobiPanel="lua/client/JacobiPanel.client.luau",
    Hotel="lua/server/Hotel.server.luau", HotelHUD="lua/client/HotelHUD.client.luau",
    Interiors="lua/server/Interiors.luau",
    Rooms="lua/server/Rooms.luau", Route="lua/server/Route.luau",
}
local found=0
for _, obj in place:GetDescendants() do
    if obj:IsA("LuaSourceContainer") then
        local path=scripts[obj.Name]
        check(path and obj.Source==fs.readFile(path),"packaged source "..obj.Name)
        check(#luau.compile(obj.Source)>0,"compilation "..obj.Name)
        scripts[obj.Name]=nil
        found+=1
    end
end
check(found==8 and next(scripts)==nil,"source inventory")
check(place.Workspace.LobbySpawn:IsA("SpawnLocation"),"lobby spawn")
print(string.format("PASS | %d checks | %d routes | %d wrong choices | %d doors | %d packaged scripts", checks,routes,misses,count,found))
