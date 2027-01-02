--[[
	Timeline: matematica pura (niente API Roblox).
	- curve di easing
	- campionamento di tracce di keyframe
	- "time warp": la coreografia si ferma durante gli impact frames (hitstop)
]]

local Timeline = {}

local cos = math.cos
local pi = math.pi

---------------------------------------------------------------------
-- Easing
---------------------------------------------------------------------
local Ease = {}

function Ease.linear(x)
	return x
end

-- "hold": resta sul valore precedente e scatta solo all'arrivo (stacco netto)
function Ease.hold(x)
	if x >= 1 then
		return 1
	end
	return 0
end

function Ease.quadIn(x)
	return x * x
end

function Ease.quadOut(x)
	local y = 1 - x
	return 1 - y * y
end

function Ease.quadInOut(x)
	if x < 0.5 then
		return 2 * x * x
	end
	local y = 1 - x
	return 1 - 2 * y * y
end

function Ease.cubicIn(x)
	return x * x * x
end

function Ease.cubicOut(x)
	local y = 1 - x
	return 1 - y * y * y
end

function Ease.cubicInOut(x)
	if x < 0.5 then
		return 4 * x * x * x
	end
	local y = 1 - x
	return 1 - 4 * y * y * y
end

function Ease.quartOut(x)
	local y = 1 - x
	return 1 - y * y * y * y
end

function Ease.quintOut(x)
	local y = 1 - x
	return 1 - y * y * y * y * y
end

function Ease.expoIn(x)
	if x <= 0 then
		return 0
	end
	return 2 ^ (10 * x - 10)
end

function Ease.expoOut(x)
	if x >= 1 then
		return 1
	end
	return 1 - 2 ^ (-10 * x)
end

function Ease.sineInOut(x)
	return 0.5 - 0.5 * cos(pi * x)
end

function Ease.backOut(x)
	local c1 = 1.70158
	local c3 = c1 + 1
	local y = x - 1
	return 1 + c3 * y * y * y + c1 * y * y
end

function Ease.backIn(x)
	local c1 = 1.70158
	local c3 = c1 + 1
	return c3 * x * x * x - c1 * x * x
end

Timeline.Ease = Ease

function Timeline.ease(name, x)
	local f = Ease[name]
	if f then
		return f(x)
	end
	return x
end

---------------------------------------------------------------------
-- Keyframe
---------------------------------------------------------------------

-- Trova il segmento attivo. Ritorna: indice a, indice b, alpha (gia' con easing).
-- L'easing usato e' quello del keyframe di ARRIVO (campo "e").
function Timeline.locate(keys, t)
	local n = #keys
	if n == 0 then
		return 0, 0, 0
	end
	if t <= keys[1].t then
		return 1, 1, 0
	end
	if t >= keys[n].t then
		return n, n, 0
	end
	for i = 1, n - 1 do
		local b = keys[i + 1]
		if t < b.t then
			local a = keys[i]
			local span = b.t - a.t
			local x = 0
			if span > 0 then
				x = (t - a.t) / span
			end
			local f = Ease[b.e or "linear"] or Ease.linear
			return i, i + 1, f(x)
		end
	end
	return n, n, 0
end

local ZERO3 = { 0, 0, 0 }

-- Interpola un campo vettoriale (array di numeri) tra due keyframe.
function Timeline.sampleVec(keys, t, field, out)
	local i0, i1, a = Timeline.locate(keys, t)
	local v0 = keys[i0][field] or ZERO3
	local v1 = keys[i1][field] or ZERO3
	for i = 1, #v0 do
		out[i] = v0[i] + ((v1[i] or v0[i]) - v0[i]) * a
	end
	return out
end

-- Interpola una posa completa: per ogni giunto {x, y, z} in gradi.
-- I giunti che mancano in una posa valgono {0, 0, 0}.
function Timeline.samplePose(keys, t, joints, out)
	local i0, i1, a = Timeline.locate(keys, t)
	local p0 = keys[i0].p
	local p1 = keys[i1].p
	for j = 1, #joints do
		local name = joints[j]
		local v0 = p0[name] or ZERO3
		local v1 = p1[name] or ZERO3
		local o = out[name]
		if not o then
			o = { 0, 0, 0 }
			out[name] = o
		end
		o[1] = v0[1] + (v1[1] - v0[1]) * a
		o[2] = v0[2] + (v1[2] - v0[2]) * a
		o[3] = v0[3] + (v1[3] - v0[3]) * a
	end
	return out
end

---------------------------------------------------------------------
-- Time warp (hitstop)
-- holds = lista ordinata di { t = tempoCoreografia, d = durataReale }
---------------------------------------------------------------------

-- Tempo reale -> tempo coreografia.
-- Ritorna anche l'indice dell'hold in corso (0 se nessuno) e i secondi passati dentro l'hold.
function Timeline.toChoreo(holds, realT)
	local shift = 0
	for i = 1, #holds do
		local h = holds[i]
		local startReal = h.t + shift
		if realT < startReal then
			break
		end
		if realT < startReal + h.d then
			return h.t, i, realT - startReal
		end
		shift = shift + h.d
	end
	return realT - shift, 0, 0
end

-- Tempo coreografia -> tempo reale (l'istante in cui quel momento viene raggiunto).
function Timeline.toReal(holds, choreoT)
	local shift = 0
	for i = 1, #holds do
		local h = holds[i]
		if h.t < choreoT then
			shift = shift + h.d
		else
			break
		end
	end
	return choreoT + shift
end

return Timeline
