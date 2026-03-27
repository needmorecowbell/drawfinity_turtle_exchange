-- Starfield — fly through space
-- Stars stream outward from center with parallax depth effect.
-- Farther stars move faster, simulating a warp-speed flythrough.

hide()
set_spawn_limit(200)

local ox, oy = position()
local NUM_STARS = 120
local FIELD = 500       -- stars live within this radius
local STEPS = 200       -- simulation length
local SPEED_MULT = 3    -- how fast stars drift outward

-- Pseudo-random using a simple LCG (deterministic, no os.time)
local seed = 42
function rng()
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed / 2147483648
end

-- Star data: angle from center, distance, brightness
local stars = {}
local handles = {}

for i = 1, NUM_STARS do
  local angle = rng() * math.pi * 2
  local dist = rng() * FIELD * 0.8 + 10
  local brightness = rng() * 0.7 + 0.3
  local size = rng() * 2 + 1

  stars[i] = {
    angle = angle,
    dist = dist,
    brightness = brightness,
    size = size,
  }

  local sx = math.cos(angle) * dist
  local sy = math.sin(angle) * dist
  local id = "star" .. i
  handles[i] = spawn(id, {x = sx, y = sy})
  handles[i].hide()

  -- Draw initial star
  local grey = math.floor(brightness * 255)
  local hex = string.format("#%02x%02x%02x", grey, grey, grey)
  handles[i].pencolor(hex)
  handles[i].fillcolor(hex)
  handles[i].ellipse(size, size)
end

-- Animate: stars drift outward, wrap when past field edge
simulate(STEPS, function(step)
  for i = 1, NUM_STARS do
    local s = stars[i]

    -- Move outward — speed proportional to distance (parallax)
    s.dist = s.dist + (s.dist * 0.02 * SPEED_MULT)

    -- Wrap back to center when past field boundary
    if s.dist > FIELD then
      s.dist = rng() * 20 + 5
      s.angle = rng() * math.pi * 2
      s.brightness = rng() * 0.7 + 0.3
      s.size = rng() * 2 + 1
    end

    -- Grow stars as they approach (depth effect)
    local scale = s.dist / FIELD
    local drawSize = s.size + scale * 4

    -- Update position
    local sx = math.cos(s.angle) * s.dist
    local sy = math.sin(s.angle) * s.dist

    local h = handles[i]
    h.penup()
    h.goto_pos(ox + sx, oy + sy)
    h.pendown()

    -- Brightness increases as star approaches
    local b = math.min(255, math.floor(s.brightness * (0.4 + scale * 0.6) * 255))
    local hex = string.format("#%02x%02x%02x", b, b, math.min(255, b + 30))
    h.pencolor(hex)
    h.fillcolor(hex)
    h.ellipse(drawSize, drawSize)
  end
end)
