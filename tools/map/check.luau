--!strict

-- Fails when faces of the map would flicker. Run it from the repo root: lune run tools/map/check
-- Finds pairs of pieces, at any angle, with faces in the same plane, facing the
-- same way, and overlapping where a player could see them.
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Arena = require("./arena")
local City = require("./city")
local Dressing = require("./dressing")

local CFrame = roblox.CFrame
local Vector3 = roblox.Vector3

-- Faces closer than this, in studs, count as one plane.
local SAME_PLANE = 0.015
local SMALLEST_OVERLAP = 0.01
local SAMPLES = 10

type Point = { number }
type Face = {
	Center: Vector3,
	Normal: Vector3,
	Right: Vector3,
	Up: Vector3,
	Width: number,
	Height: number,
}

local pieces: { Arena.Piece } = table.clone(Arena.Pieces)
for _, list in { Dressing.Pieces, City.Pieces } do
	for _, piece in list do
		-- Graffiti is only letters on an invisible part.
		if piece.Transparency ~= 1 then
			table.insert(pieces, piece)
		end
	end
end
-- The water's surface can flicker against a floor or step just like a part.
for _, water in Arena.Waters do
	table.insert(pieces, {
		Name = "Water",
		Size = water.High - water.Low,
		CFrame = CFrame.new((water.Low + water.High) / 2),
		Material = "Water",
		Color = { 0, 0, 0 },
		Transparency = 0.7,
	})
end

local function getFaces(piece: Arena.Piece): { Face }
	local cframe, size = piece.CFrame, piece.Size
	local x, y, z = cframe.RightVector, cframe.UpVector, -cframe.LookVector
	local faces = {}
	local function add(
		normal: Vector3,
		depth: number,
		right: Vector3,
		width: number,
		up: Vector3,
		height: number
	)
		for _, side in { -1, 1 } do
			table.insert(faces, {
				Center = cframe.Position + normal * (side * depth / 2),
				Normal = normal * side,
				Right = right,
				Up = up,
				Width = width,
				Height = height,
			})
		end
	end
	add(x, size.X, y, size.Y, z, size.Z)
	add(y, size.Y, z, size.Z, x, size.X)
	add(z, size.Z, x, size.X, y, size.Y)
	return faces
end

-- The corners of the area two faces share, measured across and up the first one.
local function getOverlap(a: Face, b: Face): { Point }
	local corners: { Point } = {}
	for _, corner in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		local offset = b.Center
			+ b.Right * (corner[1] * b.Width / 2)
			+ b.Up * (corner[2] * b.Height / 2)
			- a.Center
		table.insert(corners, { offset:Dot(a.Right), offset:Dot(a.Up) })
	end
	-- Cuts the second face down along each edge of the first.
	for _, edge in { { 1, a.Width / 2 }, { 2, a.Height / 2 } } do
		for _, side in { -1, 1 } do
			local kept: { Point } = {}
			for index, corner in corners do
				local after = corners[index % #corners + 1]
				local inside = edge[2] - side * corner[edge[1]]
				local insideAfter = edge[2] - side * after[edge[1]]
				if inside >= 0 then
					table.insert(kept, corner)
				end
				if inside * insideAfter < 0 then
					local t = inside / (inside - insideAfter)
					table.insert(kept, {
						corner[1] + (after[1] - corner[1]) * t,
						corner[2] + (after[2] - corner[2]) * t,
					})
				end
			end
			corners = kept
		end
	end
	return corners
end

local function getExtent(corners: { Point }, axis: number): number
	local low, high = math.huge, -math.huge
	for _, corner in corners do
		low = math.min(low, corner[axis])
		high = math.max(high, corner[axis])
	end
	return high - low
end

local function isCovered(point: Vector3, first: number, second: number): boolean
	for index, piece in pieces do
		if index ~= first and index ~= second and not piece.Transparency and not piece.Shape then
			local offset = piece.CFrame:PointToObjectSpace(point)
			local half = piece.Size / 2
			if
				math.abs(offset.X) <= half.X
				and math.abs(offset.Y) <= half.Y
				and math.abs(offset.Z) <= half.Z
			then
				return true
			end
		end
	end
	return false
end

-- True when a point just outside the shared area is not inside a third, solid piece.
local function isSeen(face: Face, corners: { Point }, first: number, second: number): boolean
	for index = 2, #corners - 1 do
		local a, b, c = corners[1], corners[index], corners[index + 1]
		for i = 0, SAMPLES - 1 do
			for j = 0, SAMPLES - 1 - i do
				local u, w = (i + 1 / 3) / SAMPLES, (j + 1 / 3) / SAMPLES
				local across = a[1] + (b[1] - a[1]) * u + (c[1] - a[1]) * w
				local up = a[2] + (b[2] - a[2]) * u + (c[2] - a[2]) * w
				local point = face.Center + face.Right * across + face.Up * up + face.Normal * 0.02
				if not isCovered(point, first, second) then
					return true
				end
			end
		end
	end
	return false
end

local allFaces = {}
for index, piece in pieces do
	allFaces[index] = getFaces(piece)
end

local bad = 0
for first = 1, #pieces do
	for second = first + 1, #pieces do
		local a, b = pieces[first], pieces[second]
		local reach = (a.Size.Magnitude + b.Size.Magnitude) / 2
		if (a.CFrame.Position - b.CFrame.Position).Magnitude > reach + SAME_PLANE then
			continue
		end
		for _, faceA in allFaces[first] do
			for _, faceB in allFaces[second] do
				if
					faceA.Normal:Dot(faceB.Normal) < 0.9999
					or math.abs((faceB.Center - faceA.Center):Dot(faceA.Normal)) >= SAME_PLANE
				then
					continue
				end
				local corners = getOverlap(faceA, faceB)
				if
					#corners >= 3
					and getExtent(corners, 1) > SMALLEST_OVERLAP
					and getExtent(corners, 2) > SMALLEST_OVERLAP
					and isSeen(faceA, corners, first, second)
				then
					bad += 1
					print(`{a.Name} / {b.Name} facing {faceA.Normal}, near {a.CFrame.Position}`)
				end
			end
		end
	end
end
print(`{#pieces} pieces, {bad} flickering face pairs`)
if bad > 0 then
	process.exit(1)
end
