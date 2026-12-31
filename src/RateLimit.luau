--!strict
-- Pure token-bucket rate limiter for Roblox (Luau).
-- Clock is injected so the module stays pure and testable.
--
-- Usage:
--   burst = how many requests are allowed immediately
--   perSecond = how many tokens are refilled per second

export type Rule = { burst: number, perSecond: number }

type Bucket = { tokens: number, at: number }

export type Limiter = {
	take: (caller: any, key: string, rule: Rule) -> boolean, -- true = allowed (consumes 1 token)
	remove: (caller: any) -> (), -- call on player leave to free memory
	count: () -> number, -- number of callers with stored state (for leak tests)
}

local RateLimit = {}

-- Creates a new limiter.
-- clock should return a monotonically increasing number (e.g. os.clock or tick).
function RateLimit.new(clock: () -> number): Limiter
	local buckets: { [any]: { [string]: Bucket } } = {}
	local limiter = {}

	function limiter.take(caller: any, key: string, rule: Rule): boolean
		local now = clock()
		local mine = buckets[caller]
		if not mine then
			mine = {}
			buckets[caller] = mine
		end
		local bucket = mine[key]
		if not bucket then
			bucket = { tokens = rule.burst, at = now }
			mine[key] = bucket
		else
			-- Protect against a clock that jumps backwards
			local elapsed = math.max(0, now - bucket.at)
			bucket.tokens = math.min(rule.burst, bucket.tokens + elapsed * rule.perSecond)
			bucket.at = math.max(bucket.at, now)
		end
		if bucket.tokens < 1 then
			return false
		end
		bucket.tokens -= 1
		return true
	end

	function limiter.remove(caller: any)
		buckets[caller] = nil
	end

	function limiter.count(): number
		local total = 0
		for _ in buckets do
			total += 1
		end
		return total
	end

	return limiter
end

return RateLimit
