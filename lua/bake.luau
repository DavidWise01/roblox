-- Run once on a fresh Rojo build. Keep the edit view and runtime on one builder.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local build = require("./server/Rooms")
local path = "HilbertHotel.rbxlx"
local place = r.deserializePlace(fs.readFile(path))
assert(not place.Workspace:FindFirstChild("HilbertHotel"), "Rebuild with Rojo first")
local hotel = r.Instance.new("Folder")
hotel.Name, hotel.Parent = "HilbertHotel", place.Workspace
build(r, hotel, require("./server/Route"), require("./server/Interiors"))
local camera = r.Instance.new("Camera")
camera.CFrame = r.CFrame.lookAt(r.Vector3.new(0, 7.5, 15), r.Vector3.new(0, 6, -8))
camera.Focus = r.CFrame.new(0, 6, -8)
camera.Parent = place.Workspace
place.Workspace.CurrentCamera = camera
fs.writeFile(path, r.serializePlace(place, true))
print("Baked four rooms with "..#hotel:GetDescendants().." instances")
