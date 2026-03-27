-- Shape Showcase
-- Displays all four shape types (rectangle, ellipse, polygon, star)
-- side by side with fill colors.

-- speed(0)

-- Get origin so placement works correctly
local ox, oy = position()

local shapes = {
  {dx = -200, fn = "rect"},
  {dx = -80,  fn = "ellipse"},
  {dx = 40,   fn = "polygon"},
  {dx = 160,  fn = "star"},
}

for _, s in ipairs(shapes) do
  pencolor("#333333")
  fillcolor("#6699cc")
  penwidth(2)
  penup()
  goto_pos(ox + s.dx, oy)
  pendown()

  if s.fn == "rect" then
    rectangle(80, 100)
  elseif s.fn == "ellipse" then
    ellipse(50, 70)
  elseif s.fn == "polygon" then
    polygon(6, 50)
  elseif s.fn == "star" then
    star(5, 50, 20)
  end
end
