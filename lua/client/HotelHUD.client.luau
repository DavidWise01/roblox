local player = game:GetService("Players").LocalPlayer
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
ticket.Size = UDim2.new(.94,0,0,66)
ticket.Parent = screen
local size = Instance.new("UISizeConstraint")
size.MaxSize = Vector2.new(480,66)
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
line("HotelClue",23,38,18,"FFF7E5")
