-- Brush Preset Comparison
-- Draws wavy lines with each brush preset at thin, thick, and
-- semi-transparent settings. Shows visual differences between
-- pen, pencil, marker, and highlighter.

-- speed(0)

-- Get origin so placement works correctly
local ox, oy = position()

local presets = {"pen", "pencil", "marker", "highlighter"}
local colors  = {"#222222", "#555555", "#2266aa", "#ffaa00"}

for i, preset in ipairs(presets) do
  local baseY = oy - 150 + (i - 1) * 100

  penpreset(preset)
  pencolor(colors[i])

  -- Thin stroke
  penwidth(2)
  penopacity(1.0)
  penup()
  goto_pos(ox - 180, baseY - 15)
  pendown()
  for step = 0, 40 do
    goto_pos(ox - 180 + step * 9, baseY - 15 + math.sin(step * 0.4) * 12)
  end

  -- Thick stroke
  penwidth(8)
  penup()
  goto_pos(ox - 180, baseY + 15)
  pendown()
  for step = 0, 40 do
    goto_pos(ox - 180 + step * 9, baseY + 15 + math.sin(step * 0.4) * 12)
  end

  -- Semi-transparent stroke
  penwidth(5)
  penopacity(0.4)
  penup()
  goto_pos(ox - 180, baseY + 40)
  pendown()
  for step = 0, 40 do
    goto_pos(ox - 180 + step * 9, baseY + 40 + math.sin(step * 0.4) * 12)
  end
end

penpreset(nil)
penopacity(1.0)
