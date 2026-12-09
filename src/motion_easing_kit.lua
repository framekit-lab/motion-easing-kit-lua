--- Zero-dependency Lua library for 2D motion graphics easing and timecode math.
-- Online reference: https://motionclipai.com/
local M = {}

local function clamp01(t)
  if t <= 0.0 then
    return 0.0
  elseif t >= 1.0 then
    return 1.0
  end
  return t
end

local function sample_axis(u, p1, p2)
  local inv = 1.0 - u
  return 3.0 * inv * inv * u * p1 + 3.0 * inv * u * u * p2 + u * u * u
end

local function sample_dx(u, x1, x2)
  local inv = 1.0 - u
  return 3.0 * inv * inv * x1 + 6.0 * inv * u * (x2 - x1) + 3.0 * u * u * (1.0 - x2)
end

function M.cubic_bezier(x1, y1, x2, y2, t)
  local x = clamp01(t)
  if x <= 0.0 then
    return 0.0
  end
  if x >= 1.0 then
    return 1.0
  end
  local u = x
  for _ = 1, 8 do
    local err = sample_axis(u, x1, x2) - x
    if math.abs(err) < 1e-9 then
      return sample_axis(u, y1, y2)
    end
    local d = sample_dx(u, x1, x2)
    if math.abs(d) < 1e-9 then
      break
    end
    u = clamp01(u - err / d)
  end
  local lo, hi = 0.0, 1.0
  u = x
  for _ = 1, 24 do
    local cur = sample_axis(u, x1, x2)
    if math.abs(cur - x) < 1e-9 then
      break
    end
    if cur < x then
      lo = u
    else
      hi = u
    end
    u = 0.5 * (lo + hi)
  end
  return sample_axis(u, y1, y2)
end

function M.lerp_clamped(a, b, t)
  return a + (b - a) * clamp01(t)
end

function M.damped_spring(t, damping, angular_freq)
  local u = clamp01(t)
  if u <= 0.0 then
    return 0.0
  end
  if u >= 1.0 then
    return 1.0
  end
  return 1.0 - math.exp(-damping * u) * math.cos(angular_freq * u)
end

function M.frame_to_seconds(frame, fps)
  if fps <= 0 then
    return 0.0
  end
  return frame / fps
end

function M.seconds_to_frame(seconds, fps)
  if seconds <= 0 or fps <= 0 then
    return 0
  end
  return math.floor(seconds * fps + 0.5)
end

function M.format_timecode(frame, fps)
  if fps <= 0 then
    return "00:00:00:00"
  end
  local ff = frame % fps
  local total_secs = math.floor(frame / fps)
  local ss = total_secs % 60
  local mm = math.floor(total_secs / 60) % 60
  local hh = math.floor(total_secs / 3600)
  return string.format("%02d:%02d:%02d:%02d", hh, mm, ss, ff)
end

return M
