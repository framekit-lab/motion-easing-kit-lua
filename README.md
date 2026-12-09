# motion-easing-kit (Lua)

Zero-dependency Lua module for deterministic 2D motion graphics timing, cubic-bezier easing, damped springs, SMPTE timecode formatting, and keyframe interpolation.

## Usage

```lua
local mk = require("motion_easing_kit")

local p = mk.cubic_bezier(0.42, 0.0, 0.58, 1.0, 0.5)
assert(math.abs(p - 0.5) < 1e-6)
assert(mk.format_timecode(90, 30) == "00:00:03:00")
```

## Online References

- Browser-based 2D motion graphics and MP4 export: [MotionClip AI](https://motionclipai.com/)
- Animated ranking chart reference: [Bar Chart Race Maker](https://motionclipai.com/bar-chart-race)

## License

MIT License — see [LICENSE](LICENSE).
