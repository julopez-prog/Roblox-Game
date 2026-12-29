-- Tidewatch / pure shared rules. Caller owns state. Tile keys are integer IDs.
local Rules = {}
local function round(n)
    return math.floor(n + 0.5)
end

function Rules.exchange(a, d, cover, distance)
    assert(a.hp > 0 and a.hp <= a.max and d.hp > 0 and d.hp <= d.max)
    assert(distance >= 1 and distance <= a.range and cover > 0)
    assert(a.power >= 0 and d.guard >= 0)
    local attack = a.power * a.hp / a.max
    local defense = d.guard * d.hp / d.max * cover
    local total = attack + defense
    local hit = total > 0 and round(attack / total * a.power * 4.5) or 0
    local counter = 0
    if hit < d.hp and distance <= d.range and total > 0 then
        counter = round(defense / total * d.guard * 4.5)
    end
    return {hit=hit, counter=counter, attacker=math.max(0,a.hp-counter), defender=math.max(0,d.hp-hit)}
end

-- Orthogonal coastal routes. Reefs flood on even rounds. A lit buoy opens a crossing.
-- Authoritative board includes hidden sentries. Return only movement outcome.
function Rules.route(board, start, path, budget, roundNo, team)
    local pos, left = start, budget
    for i, id in ipairs(path) do
        local tile, prev = board[id], board[pos]
        if not tile or not prev or math.abs(tile.x-prev.x)+math.abs(tile.y-prev.y) ~= 1
            or tile.occupied or tile.rock or (tile.reef and roundNo%2 == 0 and tile.buoy ~= team) then
            return nil, "blocked"
        end
        local cost = tile.mud and 2 or 1
        if left < cost then return nil, "budget" end
        pos, left = id, left-cost
        if tile.control and tile.control ~= team then return pos, 0 end
    end
    return pos, left
end

function Rules.capture(unit, site)
    if unit.hp <= 0 or unit.spent or unit.start ~= site.id or unit.tile ~= site.id
        or site.owner == unit.team then return nil end
    local nextSite, nextUnit = table.clone(site), table.clone(unit)
    nextSite.owner, nextUnit.spent = unit.team, true
    return nextSite, nextUnit
end

function Rules.recover(unit)
    assert(unit.hp > 0 and not unit.spent)
    local u = table.clone(unit)
    if u.poison then u.poison = false else u.hp = math.min(u.max,u.hp+2) end
    u.spent = true
    return u
end

function Rules.research(tier, ports, discount)
    assert(tier >= 1 and tier <= 3 and ports >= 0)
    local cost = 4 + tier*ports
    return discount and math.ceil(2*cost/3) or cost
end

function Rules.grow(level, progress, gain, bonus)
    assert(level >= 1)
    local p = progress + gain
    while p >= level+1 do
        p -= level+1
        level += 1
    end
    return {level=level, progress=p, capacity=level+1,
        income=math.max(0,level+(bonus or 0)+math.min(p,0))}
end

function Rules.score(entries, percent)
    local raw = 0
    for _, event in ipairs(entries) do raw += event.count * event.value end
    return raw, round(raw * percent / 100)
end

-- Tidewatch victory: hold two lit beacons across three consecutive high tides.
function Rules.signal(streak, lit, turn)
    if turn%2 == 0 then streak = lit >= 2 and streak+1 or 0 end
    return streak, streak >= 3
end
return table.freeze(Rules)
