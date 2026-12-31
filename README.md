# roblox-ratelimit

**v1.0.0** — Pure token-bucket rate limiter for Roblox (Luau).

Lightweight, clock-injected, and per-caller. Perfect for protecting remotes, chat, or any player-triggered action.

## Features

- Token bucket per caller + key
- Configurable burst and refill rate
- Clock injected (easy to test, no global time dependency)
- Memory cleanup via `remove`
- Pure module, no side effects

## Quick Start

```luau
local RateLimit = require(path.to.RateLimit)

local limiter = RateLimit.new(os.clock)

local rule = { burst = 5, perSecond = 1 } -- 5 immediately, then 1 per second

if limiter.take(player, "Shoot", rule) then
	-- allowed
else
	-- rate limited
end

-- On player leave
limiter.remove(player)
```

## Credits

Wenn du dieses System in deinem Spiel oder Projekt verwendest, erwähne bitte **emilwernerpfeifer** in den Credits / About / Beschreibung.

## License

MIT
