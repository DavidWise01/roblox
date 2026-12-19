local Players = game:GetService("Players")
local Route = require(script.Parent.Route)
local buildRooms = require(script.Parent.Rooms)
local hotel = workspace:FindFirstChild("HilbertHotel") or Instance.new("Folder")
hotel.Name, hotel.Parent = "HilbertHotel", workspace
local rooms = buildRooms({
    Instance = Instance, Color3 = Color3, CFrame = CFrame,
    Vector2 = Vector2, Vector3 = Vector3, UDim2 = UDim2, Enum = Enum,
}, hotel, Route, require(script.Parent.Interiors))

local guests = {}
local function show(player, state)
    player:SetAttribute("HotelStatus", "0"..state.room.." · "..Route.names[state.room+1].."   /   STAMPS "..Route.stampCount(state).."/3   /   WINS "..state.wins)
    player:SetAttribute("HotelFind", Route.discovery(state))
    player:SetAttribute("HotelClue", Route.message(state))
end

local function join(player)
    if guests[player] then return end
    local guest = { state = Route.new(), ready = 0 }
    guests[player] = guest
    local function place(character)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        -- CharacterAdded can fire before Roblox places the rig at the lobby spawn.
        if not root then return end
        repeat
            game:GetService("RunService").Heartbeat:Wait()
            if player.Character ~= character or guests[player] ~= guest then return end
        until character:IsDescendantOf(workspace)
        if root:IsDescendantOf(character) then
            character:PivotTo(rooms[guest.state.room].arrival)
        end
    end
    player.CharacterAdded:Connect(place)
    show(player, guest.state)
    if player.Character then task.spawn(place, player.Character) end
end

local function nearby(player, roomId, target)
    local guest = guests[player]
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local body = character and character:FindFirstChildOfClass("Humanoid")
    if not guest or guest.state.room ~= roomId or not root or not body or body.Health <= 0 then return end
    if (root.Position - target.CFrame.Position).Magnitude > 10 then return end
    local now = os.clock()
    if now < guest.ready then return end
    guest.ready = now + .45
    return guest, character, root
end

for roomId, room in rooms do
    room.exhibit.Inspect.Triggered:Connect(function(player)
        local guest = nearby(player, roomId, room.exhibit)
        if not guest then return end
        guest.state = Route.inspect(guest.state, roomId)
        show(player, guest.state)
    end)
    for key, door in room.doors do
        door.prompt.Triggered:Connect(function(player)
            local guest, character, root = nearby(player, roomId, door.panel)
            if not guest then return end
            local nextState, result = Route.choose(guest.state, roomId, key)
            if result == "ignore" then return end
            guest.state = nextState
            if result ~= "miss" then
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                character:PivotTo(rooms[nextState.room].arrival)
            end
            show(player, nextState)
        end)
    end
end
Players.PlayerRemoving:Connect(function(player) guests[player] = nil end)
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do join(player) end
