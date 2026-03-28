--!strict
-- Debug logging module. Use Debug.print() instead of print() so logs
-- are visible in Studio but stripped in production.

local RunService = game:GetService("RunService")

local IS_STUDIO = RunService:IsStudio()

local Debug = {}

function Debug.print(...: any)
	if IS_STUDIO then
		print(...)
	end
end

function Debug.warn(...: any)
	if IS_STUDIO then
		warn(...)
	end
end

return Debug
