-- Run from the repository root with Lune after building the place.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local Route = require("../server/Route")
local buildRooms = require("../server/Rooms")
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

local container = roblox.Instance.new("Folder")
local rooms = buildRooms(roblox,container,Route)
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
local scripts = {
    Hotel="lua/server/Hotel.server.luau", HotelHUD="lua/client/HotelHUD.client.luau",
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
check(found==4 and next(scripts)==nil,"source inventory")
check(place.Workspace.LobbySpawn:IsA("SpawnLocation"),"lobby spawn")
print(string.format("PASS | %d checks | %d routes | %d wrong choices | %d doors | %d packaged scripts", checks,routes,misses,count,found))
