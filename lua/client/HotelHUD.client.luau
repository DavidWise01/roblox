local player = game:GetService("Players").LocalPlayer

-- Keep the three entrances in view on tall screens without taking over camera controls.
local viewportChanged
local function bindCamera()
    if viewportChanged then viewportChanged:Disconnect() end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local function resize()
        local size = camera.ViewportSize
        if size.X < 2 or size.Y < 2 then return end
        local aspect = size.X / size.Y
        local vertical = 2 * math.deg(math.atan(0.64 / aspect))
        camera.FieldOfView = math.clamp(vertical, 70, 115)
    end
    viewportChanged = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
    resize()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
bindCamera()
local screen = Instance.new("ScreenGui")
screen.Name = "HotelTicket"
screen.ResetOnSpawn = false
screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
screen.Parent = player:WaitForChild("PlayerGui")

local ticket = Instance.new("Frame")
ticket.BackgroundColor3 = Color3.fromHex("141525")
ticket.BackgroundTransparency = .08
ticket.AnchorPoint = Vector2.new(.5,1)
ticket.Position = UDim2.new(.5,0,1,-12)
ticket.Size = UDim2.new(.94,0,0,86)
ticket.Parent = screen
local size = Instance.new("UISizeConstraint")
size.MaxSize = Vector2.new(480,86)
size.Parent = ticket
Instance.new("UICorner").Parent = ticket

local function line(attr, top, height, fontSize, tint)
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1,-20,0,height)
    text.Position = UDim2.fromOffset(10,top)
    text.BackgroundTransparency = 1
    text.Font = Enum.Font.GothamBold
    text.TextScaled = true
    text.TextWrapped = true
    text.TextColor3 = Color3.fromHex(tint)
    local limit = Instance.new("UITextSizeConstraint")
    limit.MaxTextSize = fontSize
    limit.MinTextSize = 10
    limit.Parent = text
    text.Parent = ticket
    local function refresh() text.Text = player:GetAttribute(attr) or "" end
    player:GetAttributeChangedSignal(attr):Connect(refresh)
    refresh()
end
line("HotelStatus",4,18,13,"F9CA79")
line("HotelClue",23,32,18,"FFF7E5")
line("HotelFind",55,26,15,"91EBD5")

-- Animate only noncolliding decorations. No server movement or shared quest state.
local tween = game:GetService("TweenService")
local hotel = workspace:WaitForChild("HilbertHotel")
local function animate(p)
    if p.Name ~= "Firefly" and p.Name ~= "FlyingPage" then return end
    local period = 1.4 + math.abs(p.Position.X) % 1.3
    local lift = if p.Name == "Firefly" then .78 else .42
    tween:Create(p,TweenInfo.new(period,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
        {CFrame = p.CFrame + Vector3.new(0,lift,0)}):Play()
end
hotel.DescendantAdded:Connect(animate)
for _, item in hotel:GetDescendants() do animate(item) end
