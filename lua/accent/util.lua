local M = {}

-- Converts a spec that uses palette pairs into nvim_set_hl() arguments:
--   { fg = p.accent, bg = p.bg_alt, sp = p.red, bold = true }
-- Plain strings ('NONE', '#rrggbb') are passed through for gui only.
-- Specs with `link` are returned untouched.
M.resolve = function(spec)
  if spec.link then
    return spec
  end
  local out = {}
  for k, v in pairs(spec) do
    if (k == 'fg' or k == 'bg') and type(v) == 'table' then
      out[k] = v[1]
      out['cterm' .. k] = v[2]
    elseif k == 'fg' or k == 'bg' then
      out[k] = v
      if v == 'NONE' then
        out['cterm' .. k] = 'NONE'
      end
    elseif k == 'sp' and type(v) == 'table' then
      out.sp = v[1]
    else
      out[k] = v
    end
  end
  return out
end

return M
