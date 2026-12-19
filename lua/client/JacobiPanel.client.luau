-- Session-local register. Reading or editing never changes an admitted observation.
local M=require(script.Parent:WaitForChild("Jacobi"))
local register=M.hotel()
register:admit({a=-.8,b=.156,u=.2,v=.1,n=3,t=60,offset=0})
local project=require(script.Parent:WaitForChild("JacobiRooms"))(workspace:WaitForChild("HilbertHotel"),register)
local screen=Instance.new("ScreenGui")
screen.Name="JacobiRegister"
screen.ResetOnSpawn=false
screen.DisplayOrder=8
screen.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
screen.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local function make(parent,class,name,x,y,w,h,bg,txt,fg,size)
    local o=Instance.new(class)
    o.Name=name
    o.Size=UDim2.fromOffset(w,h)
    o.Position=UDim2.fromOffset(x,y)
    o.BorderSizePixel=0
    if bg then
        o.BackgroundColor3=Color3.fromHex(bg)
        Instance.new("UICorner",o).CornerRadius=UDim.new(0,8)
    else o.BackgroundTransparency=1 end
    if txt then
        o.Text=txt
        o.Font=Enum.Font.GothamMedium
        o.TextColor3=Color3.fromHex(fg or "FFF7E5")
        o.TextSize=size or 15
    end
    o.Parent=parent
    return o
end
local gold,mint,lilac="FFCA79","87EDDA","CBB1FF"
local toggle=make(screen,"TextButton","Open",0,0,116,44,"191A30","Jacobi  ·  1",gold,14)
toggle.AnchorPoint=Vector2.new(.5,0)
toggle.Position=UDim2.new(.5,0,0,6)
local panel=make(screen,"Frame","Panel",0,0,390,466,"141525")
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Visible=false
local scale=Instance.new("UIScale",panel)
local function label(name,y,text,color,size)
    local item=make(panel,"TextLabel",name,16,y,358,24,nil,text,color,size)
    item.TextXAlignment=Enum.TextXAlignment.Left
    return item
end
label("Title",13,"HILBERT HOTEL   /   GA-009",gold,17)
local close=make(panel,"TextButton","Close",338,8,40,36,"33344E","×",nil,24)
local state=label("Status",46,"",mint,14)
local fields={}
local function row(y,title,color,keys,names)
    make(panel,"TextLabel",title,10,y,118,36,nil,title,color,14)
    for i,key in keys do
        local width=246/#keys
        local x=128+width*(i-1)
        make(panel,"TextLabel",key.."Label",x,y,23,36,nil,names[i],color,14)
        local input=make(panel,"TextBox",key,x+24,y,width-28,36,"282A43","",nil,15)
        input.ClearTextOnFocus=false
        fields[key]=input
    end
end
row(77,"A   Mandelbrot",gold,{"a","b"},{"a","b"})
row(120,"B   Julia",mint,{"u","v"},{"u","v"})
row(163,"C   Josephson",lilac,{"n","t","offset"},{"n","t","δ"})
local pins=label("Pins",207,"",gold,14)
local vectors={}
for i,key in {"rho","lambda","center"} do
    vectors[key]=label(key,210+i*25,"",nil,15)
    vectors[key].Font=Enum.Font.Code
end
local newer=make(panel,"TextButton","Newer",16,322,108,38,"30314B","Newer")
local index=make(panel,"TextBox","Room",132,322,126,38,"282A43","0",mint)
local older=make(panel,"TextButton","Older",266,322,108,38,"30314B","Older")
local admit=make(panel,"TextButton","Admit",16,370,358,46,mint,"Admit to room 0","141525",17)
local guide=label("Guide",424,"New entries shift older rooms up by one.",lilac,14)
-- Keep the compact portrait layout and reflow short, wide viewports.
local portrait={}
for _,item in panel:GetChildren() do
    if item:IsA("GuiObject") then
        portrait[item]={item.Position,item.Size,item.TextSize}
    end
end
local function place(item,x,y,w,h,font)
    item.Position=UDim2.fromOffset(x,y)
    item.Size=UDim2.fromOffset(w,h)
    if font then item.TextSize=font end
end
local function resize()
    local viewport=panel.Parent.AbsoluteSize
    local wide=viewport.X>viewport.Y and viewport.Y<480
    local w,h=390,466
    if wide then
        w,h=600,268
        place(panel.Title,12,5,276,22,15)
        place(state,12,27,287,22,13)
        place(close,544,6,48,48)
        place(guide,310,8,230,40,12)
        guide.TextWrapped=true
        local function inputs(title,y,keys)
            place(panel[title],6,y,92,48,12)
            local step=200/#keys
            for i,key in keys do
                local left=98+(i-1)*step
                place(panel[key.."Label"],left,y,16,48,13)
                place(fields[key],left+16,y,step-19,48,14)
            end
        end
        inputs("A   Mandelbrot",54,{"a","b"})
        inputs("B   Julia",108,{"u","v"})
        inputs("C   Josephson",162,{"n","t","offset"})
        place(pins,310,55,282,24,13)
        for i,k in {"rho","lambda","center"} do
            place(vectors[k],310,58+i*24,282,24,14)
        end
        place(newer,308,162,92,48)
        place(index,405,162,88,48)
        place(older,498,162,94,48)
        place(admit,8,215,584,48)
    else
        guide.TextWrapped=false
        for item,v in portrait do
            item.Position,item.Size,item.TextSize=v[1],v[2],v[3]
        end
        -- Keep the title clear of the close button.
        panel.Title.Size=UDim2.fromOffset(316,24)
    end
    panel.Size=UDim2.fromOffset(w,h)
    scale.Scale=math.clamp(math.min((viewport.X-10)/w,(viewport.Y-10)/h),.1,1.2)
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local current,loading=0,false
local function draft()
    local d={}
    for key,input in fields do d[key]=tonumber(input.Text) end
    return d
end
local function paint(selected)
    local ok,s=pcall(M.observe,draft())
    local valid=ok and register:size()<M.cap
    admit.Interactable=valid
    admit.BackgroundTransparency=valid and 0 or .6
    admit.Text=register:size()==M.cap and "Register full" or "Admit to room 0"
    state.TextColor3=ok and Color3.fromHex(mint) or Color3.fromHex("FF9687")
    if not ok then
        state.Text=tostring(s):match("[^:]+$") or "Check inputs"
        pins.Text=""
        for _,v in vectors do v.Text="" end
        return
    end
    state.Text=(selected and ("Room %d   ·   ID %d"):format(current,register:read(current).id) or "Preview").."   /   "..register:size().." of 1024"
    pins.Text=("X %.3f    Y %.3f    Z %.3f    ·    %d / %d"):format(s.A[1],s.B[2],s.C[3],s.p,s.q)
    for key,title in {rho="ρ",lambda="λ",center="G"} do
        local v=s[key]
        vectors[key].Text=("%s   %.5f    %.5f    %.5f"):format(title,v[1],v[2],v[3])
    end
end
local function read(r)
    if not r or r%1~=0 or r<0 or r>=register:size() then index.Text=tostring(current) return end
    local base=project(r)
    guide.Text=("Gallery 00–03   ·   Register rooms %d–%d"):format(base,base+3)
    current=r
    loading=true
    for k,v in register:read(r).state.input do fields[k].Text=tostring(v) end
    index.Text=tostring(r)
    loading=false
    older.Interactable=r+1<register:size()
    newer.Interactable=r>0
    older.TextTransparency=older.Interactable and 0 or .65
    newer.TextTransparency=newer.Interactable and 0 or .65
    paint(true)
end
for _,field in fields do field:GetPropertyChangedSignal("Text"):Connect(function() if not loading then paint(false) end end) end
index.FocusLost:Connect(function() read(tonumber(index.Text)) end)
older.Activated:Connect(function() read(current+1) end)
newer.Activated:Connect(function() read(current-1) end)
admit.Activated:Connect(function()
    if not pcall(register.admit,register,draft()) then paint(false) return end
    toggle.Text="Jacobi  ·  "..register:size()
    read(0)
end)
local function syncTicket()
    local ticket=screen.Parent:FindFirstChild("HotelTicket")
    if ticket then ticket.Enabled=not panel.Visible end
end
panel:GetPropertyChangedSignal("Visible"):Connect(syncTicket)
screen.Parent.ChildAdded:Connect(function(child)
    if child.Name=="HotelTicket" then syncTicket() end
end)
toggle.Activated:Connect(function() panel.Visible=true toggle.Visible=false end)
close.Activated:Connect(function() panel.Visible=false toggle.Visible=true end)
read(0)
