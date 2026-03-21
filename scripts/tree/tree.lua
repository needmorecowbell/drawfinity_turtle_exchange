-- Fractal tree
function tree(size, depth)
  if depth == 0 then return end
  -- Branches get thinner and greener as they grow
  penwidth(math.max(1, depth * 0.8))
  if depth > 4 then
    pencolor("#7c5f3a")
  else
    pencolor("#40a02b")
  end
  forward(size)
  left(25)
  tree(size * 0.7, depth - 1)
  right(50)
  tree(size * 0.7, depth - 1)
  left(25)
  backward(size)
end

tree(80, 8)
