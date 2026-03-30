-- Cherry Blossom Tree
-- A lush sakura tree with multi-petal blossom clusters, bark gradients,
-- fallen petals, and organic branching. Uses position()/goto_pos() for
-- all backtracking to avoid drift from backward().

-- speed(0)
math.randomseed(42)

-- ── Heading helper ──────────────────────────────────────────────────
-- No direct "set heading" API; compute delta and turn.
function set_heading(target)
  local delta = target - heading()
  -- normalise to (-180, 180]
  while delta > 180 do delta = delta - 360 end
  while delta <= -180 do delta = delta + 360 end
  if delta > 0 then
    right(delta)
  elseif delta < 0 then
    left(-delta)
  end
end

-- ── Colour palettes ─────────────────────────────────────────────────
-- Bark colours (indexed darkest → lightest for depth mapping)
local bark_colors = {
  "#3B2112", -- deep base
  "#4A2D1A",
  "#5C3822",
  "#6B4A2E",
  "#7C5F3A",
  "#8B7048",
  "#9B7B5B",
  "#A8896A",
  "#B59878",
}

-- Blossom petal colours — richer palette with deeper rose tones
local petal_colors = {
  "#FFB7C5", -- classic sakura pink
  "#FFC1CC",
  "#FFDDE4",
  "#FFE8ED",
  "#FFFFFF", -- white accent
  "#F8A4B8",
  "#E8829A", -- deeper rose
  "#FCD2D8", -- soft warm pink
}

-- ── Draw a multi-petal blossom cluster ──────────────────────────────
-- Places 4-6 overlapping ellipses via trig around the current position.
function draw_blossom(cx, cy, size, depth)
  local num_petals = math.random(4, 6)
  local base_radius = size * 0.45
  local petal_rx = size * 0.6
  local petal_ry = size * 0.4

  -- Depth-based layering: closer to tips = more prominent
  local depth_factor = (4 - depth) / 3  -- 1.0 at depth 1, 0.33 at depth 3

  for i = 1, num_petals do
    local angle = (i - 1) * (2 * math.pi / num_petals) + math.random() * 0.3
    local px = cx + math.cos(angle) * base_radius
    local py = cy + math.sin(angle) * base_radius

    local color = petal_colors[math.random(1, #petal_colors)]
    pencolor(color)
    fillcolor(color)
    penopacity(0.50 + depth_factor * 0.35 + math.random() * 0.15)
    penwidth(0.5)

    penup()
    goto_pos(px, py)
    pendown()
    ellipse(petal_rx * (0.8 + math.random() * 0.4),
            petal_ry * (0.8 + math.random() * 0.4))
  end

  -- Stamen centre dot
  pencolor("#D4A84B")
  fillcolor("#E8C65A")
  penopacity(0.9)
  penup()
  goto_pos(cx, cy)
  pendown()
  ellipse(size * 0.12, size * 0.12)

  -- Reset fill
  fillcolor(nil)
  penopacity(1.0)
end

-- ── Main recursive branch ───────────────────────────────────────────
local MAX_DEPTH = 8

function branch(size, depth)
  if depth <= 0 or size < 2 then return end

  -- ── Save state before this branch segment ──
  local sx, sy = position()
  local sh = heading()

  -- ── Bark style: darker/thicker at high depth (near trunk) ──
  local color_idx = math.min(depth, #bark_colors)
  pencolor(bark_colors[color_idx])
  local width = depth * 2.5 + 1.0
  penwidth(width)
  penopacity(1.0)
  fillcolor(nil)

  -- Draw the branch segment
  forward(size)
  local ex, ey = position()
  local eh = heading()

  -- ── At tips: draw blossom cluster (depth 1-3) ──
  if depth <= 3 then
    local blossom_scale = (depth == 3) and 0.8 or 1.4
    draw_blossom(ex, ey, size * blossom_scale, depth)
  end

  -- ── Recurse into child branches ──
  if depth > 1 then
    -- Wider spread for cherry tree's characteristic spreading canopy
    local spread = 28 + math.random() * 22  -- 28-50 degree spread
    local left_angle = spread + (math.random() - 0.5) * 12
    local right_angle = spread + (math.random() - 0.5) * 12

    -- Left branch
    set_heading(eh)
    left(left_angle)
    branch(size * (0.68 + math.random() * 0.14), depth - 1)

    -- Right branch
    penup()
    goto_pos(ex, ey)
    pendown()
    set_heading(eh)
    right(right_angle)
    branch(size * (0.68 + math.random() * 0.14), depth - 1)

    -- Occasional centre branch for density (45% chance at depth >= 3)
    if depth >= 3 and math.random() < 0.45 then
      penup()
      goto_pos(ex, ey)
      pendown()
      set_heading(eh)
      local centre_offset = (math.random() - 0.5) * 10
      if centre_offset >= 0 then left(centre_offset) else right(-centre_offset) end
      branch(size * (0.55 + math.random() * 0.1), depth - 2)
    end
  end

  -- ── Restore state: go back to start of this segment ──
  penup()
  goto_pos(sx, sy)
  set_heading(sh)
  pendown()
end

-- ── Draw trunk base with texture ────────────────────────────────────
function draw_trunk_base(bx, by)
  local base_width = MAX_DEPTH * 2.5 + 6
  for i = 1, 5 do
    local ox = (math.random() - 0.5) * 4
    local shade = math.random(35, 55)
    pencolor(string.format("#%02X%02X%02X", shade, math.floor(shade * 0.7), math.floor(shade * 0.4)))
    penwidth(base_width + math.random() * 3 - 1.5)
    penup()
    goto_pos(bx + ox, by)
    pendown()
    set_heading(0)
    forward(15 + math.random() * 8)
  end
end

-- ── Draw fallen petals on the ground ────────────────────────────────
function draw_fallen_petals(ground_y, cx)
  for i = 1, 35 do
    local px = cx + (math.random() - 0.5) * 340
    local py = ground_y + math.random() * 12 - 3

    local color = petal_colors[math.random(1, 5)]
    pencolor(color)
    fillcolor(color)
    penopacity(0.3 + math.random() * 0.5)
    penwidth(0.5)

    local rx = 2 + math.random() * 3
    local ry = 1.5 + math.random() * 2

    penup()
    goto_pos(px, py)
    pendown()
    ellipse(rx, ry)
  end
  fillcolor(nil)
  penopacity(1.0)
end

-- ── Draw a few falling petals in the air ────────────────────────────
function draw_falling_petals(base_x, base_y)
  for i = 1, 18 do
    local px = base_x + (math.random() - 0.5) * 280
    local py = base_y - math.random() * 240

    local color = petal_colors[math.random(1, 5)]
    pencolor(color)
    fillcolor(color)
    penopacity(0.2 + math.random() * 0.4)
    penwidth(0.3)

    local rx = 1.5 + math.random() * 2.5
    local ry = 1 + math.random() * 1.5

    penup()
    goto_pos(px, py)
    pendown()
    ellipse(rx, ry)
  end
  fillcolor(nil)
  penopacity(1.0)
end

-- ════════════════════════════════════════════════════════════════════
-- MAIN DRAWING
-- ════════════════════════════════════════════════════════════════════

local ox, oy = position()

-- The tree grows upward from a base point below centre
local base_x = ox
local base_y = oy + 120  -- trunk base near bottom

-- ── Ground hint ─────────────────────────────────────────────────────
pencolor("#5E4B35")
penwidth(2)
penopacity(0.25)
penup()
goto_pos(base_x - 200, base_y + 2)
pendown()
goto_pos(base_x + 200, base_y + 2)

-- ── Trunk base texture ──────────────────────────────────────────────
draw_trunk_base(base_x, base_y)

-- ── Main tree ───────────────────────────────────────────────────────
penup()
goto_pos(base_x, base_y)
set_heading(0) -- face upward (0 = up in Drawfinity)
pendown()

branch(90, MAX_DEPTH)

-- ── Fallen petals on the ground ─────────────────────────────────────
draw_fallen_petals(base_y + 4, base_x)

-- ── Petals drifting in the air ──────────────────────────────────────
draw_falling_petals(base_x, base_y)

-- ── Clean up ────────────────────────────────────────────────────────
penup()
penopacity(1.0)
hide()
