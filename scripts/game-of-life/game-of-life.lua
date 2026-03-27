-- Conway's Game of Life
-- 25x25 grid, 625 cell turtles. Heavily seeded for sustained activity.
-- Uses overdraw (not erase) to toggle cells — erase removes whole strokes.
-- B3/S23 rules via nearby_turtles() + read_board() blackboard.

set_spawn_limit(700)
hide()

local ox, oy = position()
local ROWS = 25
local COLS = 25
local CELL = 16
local GENS = 80
local RADIUS = CELL * 1.5

local ALIVE_COLOR = "#1e1e2e"
local DEAD_COLOR = "#eff1f5"
local GRID_COLOR = "#ccd0da"

-- Initialize grid state
local alive = {}
for r = 1, ROWS do
  alive[r] = {}
  for c = 1, COLS do
    alive[r][c] = false
  end
end

-- Seed: R-pentomino near center (chaotic methuselah, active 1000+ gens)
local mr = math.floor(ROWS / 2)
local mc = math.floor(COLS / 2)
alive[mr][mc + 1]     = true
alive[mr][mc + 2]     = true
alive[mr + 1][mc]     = true
alive[mr + 1][mc + 1] = true
alive[mr + 2][mc + 1] = true

-- Seed: Diehard methuselah in upper-right (dies at gen 130, active throughout)
alive[4][19] = true
alive[4][20] = true
alive[5][20] = true
alive[5][24] = true
alive[6][18] = true
alive[6][24] = true
alive[6][25] = true

-- Seed: Glider heading south-east from top-left
alive[2][3]  = true
alive[3][4]  = true
alive[4][2]  = true
alive[4][3]  = true
alive[4][4]  = true

-- Seed: Glider heading south-east from mid-left
alive[10][2] = true
alive[11][3] = true
alive[12][1] = true
alive[12][2] = true
alive[12][3] = true

-- Seed: Lightweight Spaceship (LWSS) heading east from left edge
alive[18][2] = true
alive[18][5] = true
alive[19][6] = true
alive[20][2] = true
alive[20][6] = true
alive[21][3] = true
alive[21][4] = true
alive[21][5] = true
alive[21][6] = true

-- Seed: Blinker top-center
alive[3][13] = true
alive[3][14] = true
alive[3][15] = true

-- Seed: Beacon bottom-left (period 2 oscillator)
alive[22][4] = true
alive[22][5] = true
alive[23][4] = true
alive[24][7] = true
alive[25][6] = true
alive[25][7] = true

-- Seed: Blinker bottom-right
alive[23][22] = true
alive[24][22] = true
alive[25][22] = true

-- Draw grid background and lines
-- speed(0)

-- Fill background so overdraw works cleanly
pencolor(DEAD_COLOR)
fillcolor(DEAD_COLOR)
penup()
goto_pos(ox, oy)
pendown()
rectangle(COLS * CELL + 4, ROWS * CELL + 4)

-- Grid lines
pencolor(GRID_COLOR)
penwidth(1)
local gw = COLS * CELL
local gh = ROWS * CELL
for r = 0, ROWS do
  penup()
  goto_pos(ox - gw / 2, oy - gh / 2 + r * CELL)
  pendown()
  goto_pos(ox + gw / 2, oy - gh / 2 + r * CELL)
end
for c = 0, COLS do
  penup()
  goto_pos(ox - gw / 2 + c * CELL, oy - gh / 2)
  pendown()
  goto_pos(ox - gw / 2 + c * CELL, oy + gh / 2)
end

-- Spawn cell turtles — visible so you can watch them work
local cells = {}
for r = 1, ROWS do
  cells[r] = {}
  for c = 1, COLS do
    local id = "c" .. r .. "_" .. c
    local x = (c - 1) * CELL - (COLS * CELL / 2) + CELL / 2
    local y = (r - 1) * CELL - (ROWS * CELL / 2) + CELL / 2
    cells[r][c] = spawn(id, {x = x, y = y})
    publish(id, alive[r][c] and 1 or 0)
  end
end

-- Draw initial alive cells
for r = 1, ROWS do
  for c = 1, COLS do
    if alive[r][c] then
      local t = cells[r][c]
      t.fillcolor(ALIVE_COLOR)
      t.pencolor(ALIVE_COLOR)
      t.rectangle(CELL - 2, CELL - 2)
    end
  end
end

-- Run simulation — each generation is a simulate() step
simulate(GENS, function(gen)
  -- Count neighbors for each cell
  local next_alive = {}
  for r = 1, ROWS do
    next_alive[r] = {}
    for c = 1, COLS do
      local id = "c" .. r .. "_" .. c
      activate(id)
      local neighbors = nearby_turtles(RADIUS)
      local live_count = 0
      for _, n in ipairs(neighbors) do
        if n.id ~= "main" then
          local state = read_board(n.id)
          if state == 1 then
            live_count = live_count + 1
          end
        end
      end

      if alive[r][c] then
        next_alive[r][c] = (live_count == 2 or live_count == 3)
      else
        next_alive[r][c] = (live_count == 3)
      end
    end
  end

  -- Update changed cells — overdraw with alive or dead color
  for r = 1, ROWS do
    for c = 1, COLS do
      if next_alive[r][c] ~= alive[r][c] then
        local t = cells[r][c]
        if next_alive[r][c] then
          t.fillcolor(ALIVE_COLOR)
          t.pencolor(ALIVE_COLOR)
        else
          t.fillcolor(DEAD_COLOR)
          t.pencolor(DEAD_COLOR)
        end
        t.rectangle(CELL - 2, CELL - 2)
      end
      alive[r][c] = next_alive[r][c]
      publish("c" .. r .. "_" .. c, alive[r][c] and 1 or 0)
    end
  end
end)
