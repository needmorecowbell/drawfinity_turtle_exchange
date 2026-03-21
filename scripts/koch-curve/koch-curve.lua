-- Koch snowflake
pencolor("#1e66f5")
penwidth(2)

function koch(size, depth)
  if depth == 0 then
    forward(size)
  else
    koch(size / 3, depth - 1)
    left(60)
    koch(size / 3, depth - 1)
    right(120)
    koch(size / 3, depth - 1)
    left(60)
    koch(size / 3, depth - 1)
  end
end

local size = 300
local depth = 3

-- Position to center the snowflake
penup()
backward(size / 2)
left(90)
forward(size / 3)
right(90)
pendown()

-- Draw three sides
for i = 1, 3 do
  koch(size, depth)
  right(120)
end
