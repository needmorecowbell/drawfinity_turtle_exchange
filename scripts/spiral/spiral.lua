-- Colorful angular spiral
penwidth(2)
for i = 1, 200 do
  -- Cycle through rainbow colors
  local hue = (i * 3) % 360
  local r, g, b
  if hue < 60 then
    r, g, b = 255, math.floor(hue * 255 / 60), 0
  elseif hue < 120 then
    r, g, b = math.floor((120 - hue) * 255 / 60), 255, 0
  elseif hue < 180 then
    r, g, b = 0, 255, math.floor((hue - 120) * 255 / 60)
  elseif hue < 240 then
    r, g, b = 0, math.floor((240 - hue) * 255 / 60), 255
  elseif hue < 300 then
    r, g, b = math.floor((hue - 240) * 255 / 60), 0, 255
  else
    r, g, b = 255, 0, math.floor((360 - hue) * 255 / 60)
  end
  pencolor(r, g, b)
  forward(i)
  right(91)
end
