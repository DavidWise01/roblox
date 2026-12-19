-- Build the same rooms in Studio and in the offline place test.
return function(api, parent, route, decorate)
    local V, CF, C, U = api.Vector3, api.CFrame, api.Color3, api.UDim2
    local E, new = api.Enum, api.Instance.new
    local dark, brass = "191C30", "BD8953"
    local rooms = {}
    for depth = 0, route.length do
        local origin = V.new(0, 0, -depth * 48)
        local room = { arrival = CF.new(origin + V.new(0,3.5,8)), doors = {} }
        rooms[depth] = room
        local existing = parent:FindFirstChild("Room"..depth)
        if existing then
            -- The checked-in place already has the geometry. Only attach handlers.
            room.exhibit = existing:FindFirstChild("Inspect", true).Parent
            for key in route.doors do
                local panel = existing:FindFirstChild("Door"..key)
                room.doors[key] = { panel = panel, prompt = panel.ProximityPrompt }
            end
            continue
        end
        local model = new("Model")
        model.Name = "Room"..depth
        local function part(name, size, offset, color, material)
            local p = new("Part")
            p.Name, p.Anchored, p.Size = name, true, size
            p.CFrame = CF.new(origin + offset)
            p.Color = C.fromHex(color)
            p.Material = material or E.Material.SmoothPlastic
            p.Parent = model
            return p
        end
        local function sign(panel, text, color)
            local gui = new("SurfaceGui")
            gui.Face = E.NormalId.Back
            gui.CanvasSize = api.Vector2.new(700, 116)
            gui.LightInfluence = 0
            local label = new("TextLabel")
            label.Size = U.fromScale(1,1)
            label.BackgroundTransparency = 1
            label.Font = E.Font.GothamBold
            label.TextColor3, label.TextScaled, label.Text = C.fromHex(color), true, text
            label.Parent = gui
            gui.Parent = panel
        end
        local accent = ({"F4CD81", "FFB960", "63E7CF", "BD9BFF"})[depth+1]
        part("Marble", V.new(48,1,36), V.new(0,-0.5,0), "33374B", E.Material.Marble)
        part("Ceiling", V.new(48,1,36), V.new(0,18.5,0), dark)
        for _,side in {-1,1} do
            part("Wall", V.new(1,18,36), V.new(24*side,9,0), dark)
            part("Wall", V.new(48,18,1), V.new(0,9,18*side), dark)
            for _,z in {-12,0,12} do
                part("Pillar", V.new(1,18,1), V.new(23*side,9,z), brass, E.Material.Metal)
            end
            part("Inlay", V.new(.18,.03,34), V.new(4*side,.03,0), accent, E.Material.Neon)
        end
        local carpet = part("Runner", V.new(7.8,.04,34), V.new(0,.025,0), "562444", E.Material.Fabric)
        carpet.CanCollide = false
        local lamp = part("Chandelier",V.new(8,.4,5),V.new(0,16.8,0),accent,E.Material.Neon)
        local light = new("PointLight")
        light.Brightness, light.Range, light.Color = 2.4, 36, C.fromHex("FFE7C8")
        light.Parent = lamp
        local title = part("Marquee",V.new(24,2.7,.25),V.new(0,15,-17.2),dark)
        sign(title, "0"..depth.."   /   "..route.names[depth+1], accent)
        for slot = 0, 2 do
            -- Change the layout so guests learn identities, not left/right positions.
            local order = (slot+depth)%3 + 1
            local key = ("ABC"):sub(order,order)
            local spec = route.doors[key]
            local x = (slot-1)*14
            local panel = part("Door"..key,V.new(8,10,.6),V.new(x,5,-16.8),"29253F")
            for _,side in {-1,1} do
                part("Trim",V.new(.25,10,.3),V.new(x+4*side,5,-16.36),spec.color,E.Material.Neon)
            end
            part("Lintel",V.new(8.3,.25,.3),V.new(x,10,-16.36),spec.color,E.Material.Neon)
            local plaque = part("Plaque",V.new(10.8,1.7,.3),V.new(x,11.5,-16.8),dark)
            sign(plaque,key.."  ·  "..spec.name,spec.color)
            local inset = part("Axis",V.new(5,1.5,.15),V.new(x,7.8,-16.4),dark)
            sign(inset,key.."   /   "..spec.axis,spec.color)
            part("Kickplate",V.new(7,.65,.16),V.new(x,.65,-16.42),brass,E.Material.Metal)
            part("Handle",V.new(.26,2.1,.42),V.new(x+2.85,4.5,-16.27),brass,E.Material.Metal)
            local glow = new("PointLight")
            glow.Range, glow.Brightness, glow.Color = 11, 1.5, C.fromHex(spec.color)
            glow.Parent = panel
            local prompt = new("ProximityPrompt")
            prompt.ObjectText = key.." · "..spec.name
            prompt.ActionText = "Enter"
            prompt.MaxActivationDistance = 8
            prompt.HoldDuration = .15
            prompt.RequiresLineOfSight = false
            prompt.Parent = panel
            room.doors[key] = { prompt = prompt, panel = panel }
        end
        room.exhibit = decorate(api, depth, part, sign, accent)
        model.Parent = parent
    end
    return rooms
end
