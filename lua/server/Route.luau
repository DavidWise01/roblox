-- One run per guest. No Roblox services or shared mutable player state.
local Route = {}
Route.doors = table.freeze({
    A = table.freeze({ name = "Mandelbrot", axis = "X", color = "FFB960" }),
    B = table.freeze({ name = "Julia", axis = "Y", color = "63E7CF" }),
    C = table.freeze({ name = "Josephson", axis = "Z", color = "BD9BFF" }),
})
Route.length = 3
Route.names = table.freeze({"RECEPTION", "ENDLESS STACKS", "NIGHT GARDEN", "MIRROR HALL"})
local hints = {
    "Ring the bell at reception.",
    "Look for the open ledger.",
    "Find the seed in the glowing flower.",
    "Investigate the stopped clock.",
}
local notes = {
    "Three stamps reveal the missing guest.",
    "The last guest signed in tomorrow.",
    "A tiny hotel glows inside the seed.",
    "The hands point to your arrival.",
}

function Route.new()
    return { room = 0, path = "", returning = false, misses = 0, wins = 0, ticket = "", stamps = 0, note = "" }
end

function Route.inspect(old, room)
    if room ~= old.room then return old end
    local s = table.clone(old)
    if room > 0 then
        s.stamps = bit32.bor(s.stamps, bit32.lshift(1, room-1))
    end
    s.note = notes[room+1]
    return s
end

function Route.discovery(s)
    if s.note ~= "" then return s.note end
    if s.stamps == 7 then return "All stamps found. Check out for the secret." end
    if s.room > 0 and bit32.btest(s.stamps, bit32.lshift(1,s.room-1)) then
        return "Stamp collected here."
    end
    return hints[s.room+1]
end

function Route.stampCount(s)
    local n = 0
    for i = 0, Route.length-1 do
        if bit32.btest(s.stamps, bit32.lshift(1,i)) then n += 1 end
    end
    return n
end

function Route.choose(old, room, door)
    if room ~= old.room or not Route.doors[door] then
        return old, "ignore"
    end
    local s = table.clone(old)
    s.note = ""
    if not old.returning then
        s.path ..= door
        s.room += 1
        s.returning = s.room == Route.length
        return s, if s.returning then "mirror" else "forward"
    end
    if door ~= old.path:sub(room, room) then
        s.misses = math.min(2, s.misses + 1)
        return s, "miss"
    end
    s.misses = 0
    s.room -= 1
    if s.room == 0 then
        s.note = if s.stamps == 7 then "Guest 000 was you. Welcome back, tomorrow." else "Find all 3 stamps for a secret checkout."
        s.stamps = 0
        s.ticket = s.path
        s.path = ""
        s.wins += 1
        s.returning = false
        return s, "checkout"
    end
    return s, "back"
end

function Route.message(s)
    if s.returning then
        if s.misses >= 2 then
            local key = s.path:sub(s.room, s.room)
            return "Hint   ·   Take "..key.." / "..Route.doors[key].name
        end
        if s.misses == 1 then return "That door stayed shut. Try another." end
        if s.room == Route.length then return "Mirror room. Repeat your route backwards." end
        return "Retrace your steps. "..s.room.." to go."
    end
    if s.room > 0 then return "Remember "..s.path.."   ·   Choose another door." end
    if s.ticket ~= "" then return "Checked out! "..s.ticket.." → "..s.ticket:reverse().."   ·   Pick a new route." end
    return "Choose three doors. Remember the order."
end

return table.freeze(Route)
