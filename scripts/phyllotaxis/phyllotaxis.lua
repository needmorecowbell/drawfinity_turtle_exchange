-- Phyllotaxis (sunflower spiral)
-- Seeds are placed at the golden angle apart, creating
-- the classic sunflower seed arrangement found in nature.

-- Capture starting position so the pattern draws relative to placement
local origin_x, origin_y = position()

local golden_angle = 137.507764
local scale = 4
local num_seeds = 300

for n = 1, num_seeds do
  -- Polar coordinates: angle = n * golden_angle, radius = sqrt(n) * scale
  local angle_deg = n * golden_angle
  local radius = math.sqrt(n) * scale
  local angle_rad = math.rad(angle_deg)

  local x = origin_x + radius * math.cos(angle_rad)
  local y = origin_y + radius * math.sin(angle_rad)

  -- Move to seed position without drawing
  penup()
  goto_pos(x, y)
  pendown()

  -- Color cycles through the rainbow based on seed index
  local hue = (n * 3) % 360
  local r, g, b
  if hue < 60 then
    r, g, b = 255, math.floor(hue * 255 / 60), 0
  elseif hue < 120 then
    r, g, b = math.floor((120 - hue) * 255 / 60), 255, 0
  elseif hue < 180 then
    r, g, b = 0, 255, math.floor((hue - 120) * 255 / 60)
  elseif hue < 240 then
    r, g, b = 0, math.floor((240 - hue) * 255 / 60), 255
  elseif hue < 300 then
    r, g, b = math.floor((hue - 240) * 255 / 60), 0, 255
  else
    r, g, b = 255, 0, math.floor((360 - hue) * 255 / 60)
  end
  pencolor(r, g, b)

  -- Draw a small dot: size grows slightly with distance from center
  local dot_size = 1 + n / 150
  penwidth(dot_size)
  forward(1)
  backward(1)
end
