-- Spirograph with Erasing
-- Draws a dense spirograph using line segments, erases an X through it,
-- then draws a star at the center. Demonstrates draw-erase-draw on
-- line-based art.

-- speed(0)

-- Get origin so placement works correctly
local ox, oy = position()

-- Draw a dense spirograph
pencolor("#cc2244")
penwidth(2)

-- Start with pen down at first point
local startAngle = 0.13
local startR = 80 + 30 * math.sin(0.03)
penup()
goto_pos(ox + math.cos(startAngle) * startR, oy + math.sin(startAngle) * startR)
pendown()

for i = 2, 600 do
  local angle = i * 0.13
  local r = 100 + 40 * math.sin(i * 0.03)
  goto_pos(ox + math.cos(angle) * r, oy + math.sin(angle) * r)
end

-- Erase two crossing slashes through the spirograph
penmode("erase")
penwidth(12)
penup()
goto_pos(ox - 110, oy - 110)
pendown()
goto_pos(ox + 110, oy + 110)

penup()
goto_pos(ox + 110, oy - 110)
pendown()
goto_pos(ox - 110, oy + 110)

-- Draw a star where the slashes cross
penmode("draw")
penwidth(2)
pencolor("#ffaa00")
fillcolor("#ffdd44")
penup()
goto_pos(ox, oy)
pendown()
star(8, 30, 12)
