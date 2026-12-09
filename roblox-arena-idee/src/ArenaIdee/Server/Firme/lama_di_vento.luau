-- LAMA DI VENTO (stella G, sparo): le mezzelune d'aria normali restano. Al primo tiro e poi ogni quarto,
-- "FIUUU...": tre lame di vento ti girano attorno come un mulinello, tirandosi dietro foglie, mentre sul
-- nemico si accende il cerchio celeste. Poi partono insieme da tre lati diversi, si incrociano proprio su
-- di lui con uno "ZAC!" a stella e lasciano un piccolo vortice che lo fa roteare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(170, 225, 255)
	local LEAF = Color3.fromRGB(110, 190, 80)

	local function whirl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or SKY
		local fxc = G.fxColor(item.fx, c)
		item.ready = math.max(item.ready or 0, G.now() + 1.4)
		local e = S.enemy(u, 60)
		local at = e and S.ground(G.pos(e)) or S.front(u, 18, ps.aim)
		local blades, leaves = {}, {}
		for i = 1, 3 do
			blades[i] = S.part({ size = Vector3.new(3.4, 0.15, 0.9), color = c, neon = true, transp = 0.25, life = 1.6 })
			leaves[i] = S.part({ size = Vector3.new(0.5, 0.08, 0.35), color = LEAF, life = 1.6 })
		end
		S.say(u.model, "FIUUU...", c, 0.7)
		S.warn(at, 3.5, 0.75, fxc)
		local seen = {}
		local launched, prev, starts = false, {}, {}
		S.loop(function(dt, t)
			if not u.alive or t > 1.3 then
				for i = 1, 3 do
					S.remove(blades[i])
					S.remove(leaves[i])
				end
				return false
			end
			local center = G.pos(u) + UP * 0.5
			for i = 1, 3 do
				local ang = t * 9 + i * math.pi * 2 / 3
				local orbit = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.2 + UP * (t * 1.5)
				local p = orbit
				if t > 0.75 then
					-- partono dal punto in cui erano e piombano a spirale sul bersaglio
					local a = math.min(1, (t - 0.75) / 0.25)
					p = (starts[i] or orbit):Lerp(at + UP * 2, a)
					if prev[i] then
						S.sweep(u, prev[i], p, 1.4, 4 * k, { knock = 6, fx = item.fx, bag = w }, seen)
					end
					prev[i] = p
				else
					starts[i] = orbit
				end
				if blades[i].Parent then
					blades[i].CFrame = CFrame.new(p) * CFrame.Angles(0, -ang + math.pi / 2, math.rad(15))
					leaves[i].CFrame = CFrame.new(p + Vector3.new(math.sin(ang * 2), 0.6, math.cos(ang * 2))) * CFrame.Angles(ang, ang * 2, 0)
				end
			end
			if t > 1.0 and not launched then
				launched = true
				S.show("label", at + UP * 6, { tx = "ZAC!", c = Color3.new(1, 1, 1), size = 1.3 })
				S.show("glyphs", at + UP * 2, { tx = "/\\*", c = c, n = 9, mode = "burst", dur = 0.6 })
				S.fx("vortex", { c = c, pos = at, r = 3.5, time = 1 })
				local _, list = S.hit(u, at, 3.5, 7 * k, { knock = 6, up = 30, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1, 1, u)
				end
			end
			return true
		end, 1.4)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return whirl(ps, item, w)
		end,
	}
end
