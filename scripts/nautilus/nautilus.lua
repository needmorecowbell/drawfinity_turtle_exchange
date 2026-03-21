-- Nautilus Shell
-- A logarithmic spiral with chambered compartments, mimicking the
-- cross-section of a nautilus shell. The spiral follows the same
-- golden-ratio growth factor that links it to phyllotaxis.

local origin_x, origin_y = position()

local growth_rate = 0.1  -- controls how fast the spiral expands
local total_angle = 1080  -- three full revolutions
local step_angle = 2
local chamber_interval = 60  -- degrees between chamber walls

penwidth(2)

-- Trace the outer spiral wall
local prev_x, prev_y = nil, nil
for deg = 0, total_angle, step_angle do
  local rad = math.rad(deg)
  local r = 4 * math.exp(growth_rate * rad)

  local px = origin_x + r * math.cos(rad)
  local py = origin_y + r * math.sin(rad)

  -- Shell color: creamy exterior with pearly interior gradient
  local t = deg / total_angle
  local red = math.floor(245 - 60 * t)
  local green = math.floor(220 - 80 * t)
  local blue = math.floor(180 - 20 * t)
  pencolor(red, green, blue)

  penup()
  goto_pos(px, py)
  pendown()

  if prev_x then
    -- Draw segment connecting to previous point
    penup()
    goto_pos(prev_x, prev_y)
    pendown()
    goto_pos(px, py)
  end

  -- Draw chamber wall at regular intervals
  if deg > 0 and deg % chamber_interval == 0 then
    penwidth(1)
    pencolor(200, 180, 150)
    penup()
    goto_pos(origin_x, origin_y)
    pendown()
    goto_pos(px, py)
    penwidth(2)
  end

  prev_x, prev_y = px, py
end

-- Inner highlight spiral (pearly sheen)
penwidth(1)
for deg = 0, total_angle, step_angle do
  local rad = math.rad(deg)
  local r = 3.5 * math.exp(growth_rate * rad)

  local px = origin_x + r * math.cos(rad)
  local py = origin_y + r * math.sin(rad)

  local t = deg / total_angle
  pencolor(255, math.floor(240 - 30 * t), math.floor(220 - 40 * t))

  penup()
  goto_pos(px, py)
  pendown()
  forward(1)
  backward(1)
end
