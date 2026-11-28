-- Color math: sRGB <-> OKLab/OKLCH (Björn Ottosson, 2020), gamut mapping,
-- WCAG contrast and nearest xterm-256 color.
--
-- OKLCH is used instead of HSL because it is perceptually uniform: two colors
-- with the same L look equally bright, so rotating the hue (which is all the
-- classic color-wheel harmonies do) keeps the result balanced. In HSL, yellow
-- and blue at the same "lightness" look wildly different.
local M = {}

local function cbrt(x)
  return x < 0 and -((-x) ^ (1 / 3)) or x ^ (1 / 3)
end

local function to_linear(c)
  return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end

local function from_linear(c)
  return c <= 0.0031308 and c * 12.92 or 1.055 * c ^ (1 / 2.4) - 0.055
end

M.hex_to_rgb = function(hex)
  hex = hex:gsub('^#', '')
  return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

M.rgb_to_hex = function(r, g, b)
  local function byte(c)
    return math.floor(math.max(0, math.min(1, c)) * 255 + 0.5)
  end
  return ('#%02x%02x%02x'):format(byte(r), byte(g), byte(b))
end

-- linear sRGB -> OKLab
local function linear_to_oklab(r, g, b)
  local l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  local m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  local s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
end

-- OKLab -> linear sRGB (may be out of [0, 1] = out of gamut)
local function oklab_to_linear(L, a, b)
  local l = (L + 0.3963377774 * a + 0.2158037573 * b) ^ 3
  local m = (L - 0.1055613458 * a - 0.0638541728 * b) ^ 3
  local s = (L - 0.0894841775 * a - 1.2914855480 * b) ^ 3
  return 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
end

M.hex_to_oklab = function(hex)
  local r, g, b = M.hex_to_rgb(hex)
  return linear_to_oklab(to_linear(r), to_linear(g), to_linear(b))
end

--- @return number L 0..1, number C chroma (~0..0.37), number h hue in degrees
M.hex_to_oklch = function(hex)
  local L, a, b = M.hex_to_oklab(hex)
  local h = math.deg(math.atan2(b, a)) % 360
  return L, math.sqrt(a * a + b * b), h
end

local function in_gamut(r, g, b)
  local e = 1e-4
  return r >= -e and r <= 1 + e and g >= -e and g <= 1 + e and b >= -e and b <= 1 + e
end

-- OKLCH -> hex. Out-of-gamut colors keep their lightness and hue and lose
-- chroma until they fit (binary search), which preserves the "feel" of the
-- color far better than clipping RGB channels.
M.oklch_to_hex = function(L, C, h)
  L = math.max(0, math.min(1, L))
  local rad = math.rad(h)
  local function try(c)
    return oklab_to_linear(L, c * math.cos(rad), c * math.sin(rad))
  end
  local r, g, b = try(C)
  if not in_gamut(r, g, b) then
    local lo, hi = 0, C
    for _ = 1, 24 do
      local mid = (lo + hi) / 2
      if in_gamut(try(mid)) then
        lo = mid
      else
        hi = mid
      end
    end
    r, g, b = try(lo)
  end
  return M.rgb_to_hex(from_linear(r), from_linear(g), from_linear(b))
end

-- WCAG 2 relative luminance and contrast ratio (1..21).
M.luminance = function(hex)
  local r, g, b = M.hex_to_rgb(hex)
  return 0.2126 * to_linear(r) + 0.7152 * to_linear(g) + 0.0722 * to_linear(b)
end

M.contrast = function(a, b)
  local la, lb = M.luminance(a), M.luminance(b)
  if la < lb then
    la, lb = lb, la
  end
  return (la + 0.05) / (lb + 0.05)
end

-- Moves `fg` lightness away from `bg` (keeping hue and chroma) until the
-- contrast ratio reaches `min`. Returns fg unchanged if it already does.
M.ensure_contrast = function(fg, bg, min)
  if not min or M.contrast(fg, bg) >= min then
    return fg
  end
  local L, C, h = M.hex_to_oklch(fg)
  local step = M.luminance(bg) > 0.18 and -0.01 or 0.01
  local out = fg
  for _ = 1, 100 do
    L = L + step
    if L <= 0 or L >= 1 then
      break
    end
    out = M.oklch_to_hex(L, C, h)
    if M.contrast(out, bg) >= min then
      break
    end
  end
  return out
end

-- Nearest color in the xterm-256 cube/grayscale ramp (16..255), measured in
-- OKLab so the match is perceptual. 0..15 are skipped: terminals redefine them.
local xterm
M.to_cterm = function(hex)
  if not xterm then
    xterm = {}
    local levels = { 0, 95, 135, 175, 215, 255 }
    for i = 0, 215 do
      local r, g, b = levels[math.floor(i / 36) + 1], levels[math.floor(i / 6) % 6 + 1], levels[i % 6 + 1]
      xterm[#xterm + 1] = { 16 + i, M.hex_to_oklab(M.rgb_to_hex(r / 255, g / 255, b / 255)) }
    end
    for i = 0, 23 do
      local v = (8 + 10 * i) / 255
      xterm[#xterm + 1] = { 232 + i, M.hex_to_oklab(M.rgb_to_hex(v, v, v)) }
    end
  end
  local L, a, b = M.hex_to_oklab(hex)
  local best, best_d = 16, math.huge
  for _, c in ipairs(xterm) do
    local d = (L - c[2]) ^ 2 + (a - c[3]) ^ 2 + (b - c[4]) ^ 2
    if d < best_d then
      best, best_d = c[1], d
    end
  end
  return best
end

-- Hue offsets (degrees) of the classic color-wheel harmonies. The first entry
-- is the secondary accent, the second the tertiary.
M.harmonies = {
  complementary = { 180 },
  split = { 150, 210 },
  analogous = { 30, -30 },
  triadic = { 120, 240 },
  tetradic = { 180, 60 },
  square = { 180, 90 },
}

--- Returns up to two colors that pair with `hex` under the given harmony.
--- Lightness and chroma are kept, so the results look as bright and as
--- saturated as the base color. 'monochromatic' varies lightness/chroma instead.
M.harmony = function(hex, kind)
  local L, C, h = M.hex_to_oklch(hex)
  if kind == 'monochromatic' then
    return { M.oklch_to_hex(L + 0.12, C * 0.6, h), M.oklch_to_hex(L - 0.12, C * 1.1, h) }
  end
  local out = {}
  for _, offset in ipairs(M.harmonies[kind] or {}) do
    out[#out + 1] = M.oklch_to_hex(L, C, (h + offset) % 360)
  end
  return out
end

-- Tints a neutral gray towards `hue` with the given OKLCH chroma.
M.tint = function(hex, hue, chroma)
  local L = M.hex_to_oklch(hex)
  return M.oklch_to_hex(L, chroma, hue)
end

return M
