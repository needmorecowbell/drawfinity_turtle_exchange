-- Fibonacci Spiral
-- Draws the golden spiral by tracing quarter-circle arcs through
-- Fibonacci-proportioned squares — the same geometry that governs
-- shell growth and phyllotaxis packing.

local origin_x, origin_y = position()

local scale = 2
local steps = 14  -- number of Fibonacci arcs

-- Generate Fibonacci sequence
local fib = {1, 1}
for i = 3, steps do
  fib[i] = fib[i - 1] + fib[i - 2]
end

-- Draw each quarter-circle arc
penwidth(2)
for i = 1, steps do
  local radius = fib[i] * scale
  local arc_steps = 20  -- smoothness of each quarter arc

  -- Color gradient: warm gold to deep teal
  local t = (i - 1) / (steps - 1)
  local r = math.floor(255 * (1 - t * 0.6))
  local g = math.floor(140 + 115 * t)
  local b = math.floor(30 + 180 * t)
  pencolor(r, g, b)

  -- Approximate a 90-degree arc with small forward/turn steps
  local arc_angle = 90 / arc_steps
  local arc_length = (2 * math.pi * radius / 4) / arc_steps

  for _ = 1, arc_steps do
    forward(arc_length)
    right(arc_angle)
  end
end
