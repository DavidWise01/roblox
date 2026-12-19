local Players = game:GetService("Players")
local Route = require(script.Parent.Route)
local buildRooms = require(script.Parent.Rooms)
local rooms = buildRooms({
    Instance = Instance, Color3 = Color3, CFrame = CFrame,
    Vector2 = Vector2, Vector3 = Vector3, UDim2 = UDim2, Enum = Enum,
}, workspace, Route)

local guests = {}
local function show(player, state)
    player:SetAttribute("HotelStatus", "ROOM 0"..state.room.."     /     CHECKOUTS "..state.wins)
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

for roomId, room in rooms do
    for key, door in room.doors do
        door.prompt.Triggered:Connect(function(player)
            local guest = guests[player]
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local body = character and character:FindFirstChildOfClass("Humanoid")
            if not guest or not root or not body or body.Health <= 0 then return end
            if (root.Position - door.panel.CFrame.Position).Magnitude > 10 then return end
            local now = os.clock()
            if now < guest.ready then return end
            local nextState, result = Route.choose(guest.state, roomId, key)
            if result == "ignore" then return end
            guest.ready = now + .45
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
