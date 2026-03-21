-- Dandelion Seed Head
-- Radiating seed stalks arranged using the golden angle, just like
-- phyllotaxis — but here each seed fans out into delicate filaments.

local origin_x, origin_y = position()

local golden_angle = 137.507764
local num_seeds = 80
local stalk_length = 60
local filament_count = 6
local filament_length = 8

for n = 1, num_seeds do
  -- Golden-angle placement for each seed stalk direction
  local angle_deg = n * golden_angle
  local angle_rad = math.rad(angle_deg)

  -- Stalk length varies slightly for a natural look
  local len = stalk_length + 10 * math.sin(n * 0.5)

  -- Compute stalk tip position
  local tip_x = origin_x + len * math.cos(angle_rad)
  local tip_y = origin_y + len * math.sin(angle_rad)

  -- Stalk: thin, pale green line from center to tip
  penup()
  goto_pos(origin_x, origin_y)
  pendown()
  penwidth(0.5)
  pencolor(180, 200, 160)
  goto_pos(tip_x, tip_y)

  -- Seed pappus (filament fan) at the tip
  for f = 1, filament_count do
    -- Fan the filaments in a narrow cone around the stalk direction
    local spread = (f - (filament_count + 1) / 2) * 12
    local fil_rad = math.rad(angle_deg + spread)
    local fil_x = tip_x + filament_length * math.cos(fil_rad)
    local fil_y = tip_y + filament_length * math.sin(fil_rad)

    penup()
    goto_pos(tip_x, tip_y)
    pencolor(240, 240, 245)
    penwidth(0.3)
    pendown()
    goto_pos(fil_x, fil_y)
  end
end

-- Draw a small brown center nub
penup()
goto_pos(origin_x, origin_y)
pendown()
pencolor(120, 90, 50)
penwidth(4)
forward(1)
backward(1)
