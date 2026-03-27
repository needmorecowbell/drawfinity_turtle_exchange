-- Smiley Face
-- Draws a filled blue circle then overdraws white shapes for eyes
-- and a smile arc. Demonstrates layered drawing with fill colors.

-- speed(0)

-- Get origin so placement works correctly
local ox, oy = position()

-- Draw a filled circle backdrop
pencolor("#2255aa")
fillcolor("#2255aa")
penup()
goto_pos(ox, oy)
pendown()
ellipse(150, 150)

-- Overdraw white shapes for eyes (erase can't carve into shapes)
pencolor("#ffffff")
fillcolor("#ffffff")

-- Left eye
penup()
goto_pos(ox - 40, oy - 30)
pendown()
ellipse(12, 18)

-- Right eye
penup()
goto_pos(ox + 40, oy - 30)
pendown()
ellipse(12, 18)

-- Smile — overdraw a white arc using thick line segments
penwidth(10)
penup()
goto_pos(ox - 55, oy + 15)
pendown()
for i = 1, 20 do
  local t = i / 20
  local x = ox - 55 + t * 110
  local y = oy + 15 + math.sin(t * math.pi) * 40
  goto_pos(x, y)
end

-- Add a hat on top
penwidth(3)
pencolor("#cc3333")
fillcolor("#cc3333")
penup()
goto_pos(ox, oy - 100)
pendown()
rectangle(120, 20)
penup()
goto_pos(ox, oy - 130)
pendown()
rectangle(70, 40)
