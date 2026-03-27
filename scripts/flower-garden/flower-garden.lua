-- Flower Garden
-- Uses spawned turtles to draw flowers with ellipse petals,
-- then adds stems and ground with the main turtle.

-- speed(0)

-- Get origin so placement works correctly
local ox, oy = position()

function draw_flower(id, cx, cy, petalColor, centerColor)
  local t = spawn(id, {x = cx, y = cy})
  t.pencolor(petalColor)
  t.fillcolor(petalColor)

  -- Draw petals as ellipses arranged in a circle using trig
  for p = 1, 6 do
    local angle = (p - 1) * math.pi / 3
    local px = cx + math.sin(angle) * 25
    local py = cy - math.cos(angle) * 25
    t.penup()
    t.goto_pos(px, py)
    t.pendown()
    t.ellipse(18, 18)
  end

  -- Center
  t.pencolor(centerColor)
  t.fillcolor(centerColor)
  t.penup()
  t.goto_pos(cx, cy)
  t.pendown()
  t.ellipse(14, 14)
end

draw_flower("rose", ox - 120, oy + 40, "#ff6688", "#ffdd44")
draw_flower("violet", ox, oy + 20, "#aa66ff", "#ffdd44")
draw_flower("marigold", ox + 120, oy + 50, "#ff8844", "#ffdd44")

-- Stems
pencolor("#338833")
penwidth(3)
for _, dx in ipairs({-120, 0, 120}) do
  penup()
  goto_pos(ox + dx, oy + 60)
  pendown()
  goto_pos(ox + dx, oy + 140)
end

-- Ground
pencolor("#558855")
fillcolor("#558855")
penup()
goto_pos(ox, oy + 150)
pendown()
rectangle(400, 20)
