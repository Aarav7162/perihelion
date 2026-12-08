--!strict
-- Relativistic time-dilation calculations for Acheron's gravity well.

local TimeDilationMath = {}

-- Approximate dilation factor relative to Upper Observation Ring / Earth per chapter.
-- Ch 1: 1x | Ch 2: 12x | Ch 3: 180x | Ch 4: ~4032x (10 min -> ~4 weeks) | Ch 5: ~58400x (6 hr -> ~40 yrs)
local CHAPTER_DILATION: { [number]: number } = {
	[1] = 1,
	[2] = 12,
	[3] = 180,
	[4] = 4032,
	[5] = 58400,
}

function TimeDilationMath.GetDilationFactor(chapter: number): number
	return CHAPTER_DILATION[chapter] or 1
end

function TimeDilationMath.FormatDuration(totalSeconds: number): string
	local s = math.max(0, math.floor(totalSeconds))
	if s < 3600 then
		local mins = math.floor(s / 60)
		local secs = s % 60
		return string.format("%02d:%02d", mins, secs)
	elseif s < 86400 then
		local hrs = math.floor(s / 3600)
		local mins = math.floor((s % 3600) / 60)
		return string.format("%02dh %02dm", hrs, mins)
	elseif s < 31536000 then
		local days = math.floor(s / 86400)
		local hrs = math.floor((s % 86400) / 3600)
		return string.format("%dd %02dh", days, hrs)
	else
		local years = math.floor(s / 31536000)
		local days = math.floor((s % 31536000) / 86400)
		return string.format("%dy %dd", years, days)
	end
end

return TimeDilationMath
