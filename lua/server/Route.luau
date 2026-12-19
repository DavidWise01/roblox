-- One run per guest. No Roblox services or shared mutable player state.
local Route = {}
Route.doors = table.freeze({
    A = table.freeze({ name = "Mandelbrot", axis = "X", color = "FFB960" }),
    B = table.freeze({ name = "Julia", axis = "Y", color = "63E7CF" }),
    C = table.freeze({ name = "Josephson", axis = "Z", color = "BD9BFF" }),
})
Route.length = 3

function Route.new()
    return { room = 0, path = "", returning = false, misses = 0, wins = 0, ticket = "" }
end

function Route.choose(old, room, door)
    if room ~= old.room or not Route.doors[door] then
        return old, "ignore"
    end
    local s = table.clone(old)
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
