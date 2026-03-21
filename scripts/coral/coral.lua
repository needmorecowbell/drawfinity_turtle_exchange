-- Coral Growth
-- Simulates branching coral polyps using recursive growth with
-- transparency layers — deeper branches fade behind newer ones.
-- Demonstrates: penopacity, heading, speed, home

speed(8)

-- Coral branch: recursive with fade
-- Uses the same symmetric turn pattern as the tree script
function branch(size, depth, max_depth)
  if depth == 0 or size < 2 then return end

  -- Opacity fades for deeper (older) branches
  local opacity = 0.3 + 0.7 * (depth / max_depth)
  penopacity(opacity)

  -- Color shifts from deep coral to pale pink at tips
  local t = depth / max_depth
  local r = math.floor(255 - 50 * (1 - t))
  local g = math.floor(80 + 100 * (1 - t))
  local b = math.floor(90 + 100 * (1 - t))
  pencolor(r, g, b)
  penwidth(math.max(1, depth * 0.7))

  forward(size)

  -- Symmetric turn pattern (proven in tree script):
  -- left(A) → branch → right(A+B) → branch → left(B) → backward
  local left_angle = 20
  local right_angle = 25

  left(left_angle)
  branch(size * 0.72, depth - 1, max_depth)

  right(left_angle + right_angle)
  branch(size * 0.65, depth - 1, max_depth)

  left(right_angle)
  backward(size)
end

-- Draw coral from center base
local max_depth = 8

-- Central trunk
penup()
home()
pendown()
left(90)
branch(50, max_depth, max_depth)

-- Side shoots
penup()
home()
pendown()
left(70)
branch(40, max_depth - 1, max_depth)

penup()
home()
pendown()
left(110)
branch(40, max_depth - 1, max_depth)

-- Reset opacity
penopacity(1.0)
