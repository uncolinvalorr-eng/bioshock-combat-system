--!strict

-- Fails when faces of the hall would flicker. Run it from the repo root: lune run tools/map/check
-- Finds pairs of pieces with faces in the same plane, facing the same way, and overlapping.
local roblox = require("@lune/roblox")
local process = require("@lune/process")

local hall = require("./hall")

local list, bad = hall.Pieces, 0
-- The water's surface can flicker against a floor or step just like a part.
table.insert(list, {
	Name = "Water",
	Size = roblox.Vector3.new(24, 4, 16),
	CFrame = roblox.CFrame.new(0, -2, -40),
	Transparency = 0.7,
})
local axes = { "X", "Y", "Z" }
local function isAligned(p)
	local r = p.CFrame.LookVector
	return math.abs(r.Z) > 0.9999 and math.abs(p.CFrame.UpVector.Y) > 0.9999
end
-- True when some sample point just outside the shared face is not inside a third, solid piece.
local function isSeen(i, j, axis, u, w, at)
	local a, b = list[i], list[j]
	local function range(n)
		return math.max(a.CFrame.Position[n] - a.Size[n] / 2, b.CFrame.Position[n] - b.Size[n] / 2),
			math.min(a.CFrame.Position[n] + a.Size[n] / 2, b.CFrame.Position[n] + b.Size[n] / 2)
	end
	local u0, u1 = range(u)
	local w0, w1 = range(w)
	for x = 0.05, 0.96, 0.09 do
		for y = 0.05, 0.96, 0.09 do
			local point = { [axis] = at, [u] = u0 + (u1 - u0) * x, [w] = w0 + (w1 - w0) * y }
			local covered = false
			for k, c in list do
				if k ~= i and k ~= j and not c.Transparency and isAligned(c) then
					local inside = true
					for _, n in axes do
						if math.abs(point[n] - c.CFrame.Position[n]) > c.Size[n] / 2 then
							inside = false
						end
					end
					if inside then
						covered = true
						break
					end
				end
			end
			if not covered then
				return true
			end
		end
	end
	return false
end
for i = 1, #list do
	for j = i + 1, #list do
		local a, b = list[i], list[j]
		if isAligned(a) and isAligned(b) then
			for k, axis in axes do
				local u, w = axes[k % 3 + 1], axes[(k + 1) % 3 + 1]
				local function overlap(n)
					local lo = math.max(
						a.CFrame.Position[n] - a.Size[n] / 2,
						b.CFrame.Position[n] - b.Size[n] / 2
					)
					local hi = math.min(
						a.CFrame.Position[n] + a.Size[n] / 2,
						b.CFrame.Position[n] + b.Size[n] / 2
					)
					return hi - lo
				end
				if overlap(u) > 0.01 and overlap(w) > 0.01 then
					for _, s in { -1, 1 } do
						local fa = a.CFrame.Position[axis] + s * a.Size[axis] / 2
						local fb = b.CFrame.Position[axis] + s * b.Size[axis] / 2
						if
							math.abs(fa - fb) < 0.015 and isSeen(i, j, axis, u, w, fa + s * 0.02)
						then
							bad += 1
							print(
								("%s / %s  %s%s at %.2f, %.1f x %.1f, near %s"):format(
									a.Name,
									b.Name,
									s > 0 and "+" or "-",
									axis,
									fa,
									overlap(u),
									overlap(w),
									tostring(a.CFrame.Position)
								)
							)
						end
					end
				end
			end
		end
	end
end
print(#list .. " pieces, " .. bad .. " flickering face pairs")
if bad > 0 then
	process.exit(1)
end
