-- Spiderweb
-- Radial frame threads connected by a sticky spiral, inspired by
-- orb-weaver spiders. Demonstrates: repeat_n, isdown, sleep, print, home

local origin_x, origin_y = position()

-- Number of radial spokes and spiral turns
local spokes = 18
local rings = 14
local max_radius = 140
local spoke_angle = 360 / spokes

print("Weaving spiderweb with " .. spokes .. " spokes...")

-- Precompute spoke endpoint positions using coordinate math
-- so both phases use the same coordinate system
local spoke_tips = {}
for s = 0, spokes - 1 do
  -- Turtle heading 0 = up (negative Y), angles go clockwise
  local angle_rad = math.rad(s * spoke_angle)
  spoke_tips[s] = {
    x = origin_x + max_radius * math.sin(angle_rad),
    y = origin_y - max_radius * math.cos(angle_rad)
  }
end

-- Phase 1: Draw radial frame threads from center
pencolor(180, 180, 200)
penwidth(1.5)

local spoke_idx = 0
repeat_n(spokes, function()
  -- Draw spoke from origin to precomputed tip
  penup()
  goto_pos(origin_x, origin_y)
  pendown()

  if not isdown() then
    pendown()
  end

  goto_pos(spoke_tips[spoke_idx].x, spoke_tips[spoke_idx].y)
  spoke_idx = spoke_idx + 1
end)

print("Frame complete. Adding spiral threads...")
sleep(300)

-- Phase 2: Connect spokes with spiral rings (sticky silk)
penwidth(0.7)

for ring = 1, rings do
  local t = ring / rings
  local radius_frac = t

  -- Opacity increases toward the outer rings (fresher silk)
  penopacity(0.4 + 0.6 * t)
  pencolor(200, 210, 230)

  for s = 0, spokes - 1 do
    local s_next = (s + 1) % spokes

    -- Interpolate from origin to spoke tip at this ring's fraction
    local x1 = origin_x + (spoke_tips[s].x - origin_x) * radius_frac
    local y1 = origin_y + (spoke_tips[s].y - origin_y) * radius_frac
    local x2 = origin_x + (spoke_tips[s_next].x - origin_x) * radius_frac
    local y2 = origin_y + (spoke_tips[s_next].y - origin_y) * radius_frac

    -- Move to start, then draw to end
    penup()
    goto_pos(x1, y1)
    pendown()
    goto_pos(x2, y2)
  end
end

-- Phase 3: Mark the center hub
penup()
goto_pos(origin_x, origin_y)
pendown()
penopacity(1.0)
pencolor(220, 220, 240)
penwidth(3)
forward(1)
backward(1)

print("Web complete: " .. spokes .. " spokes, " .. rings .. " rings")
