-- SUPERVELOCITA' (stella C, potere): la corsa velocissima normale resta. Mentre corri lasci una scia di
-- piccoli fulmini a zig-zag per terra (si accendono gialli e crepitano: chi li calpesta prende la
-- scossa). Finale "GIRA GIRA!": giri attorno a te stesso cosi' veloce che si alza un vortice di vento
-- (anello d'avviso che gira): i nemici dentro girano come trottole, confusi, e vengono sparati via di lato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOLT = Color3.fromRGB(255, 230, 60)
	local WIND = Color3.fromRGB(230, 240, 255)

	local function dash(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or BOLT)
		local time = math.clamp((item.p and item.p.time) or 4, 3, 6)
		S.say(u.model, "ZOOOM!", c, 0.7)

		-- 1) scia di fulmini (max 10 pezzi): si accendono dopo 0,5 s e crepitano per 1 s
		local bolts = {}
		local last = G.pos(u)
		local zapped = {}
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > time + 1.5 then
				return false
			end
			local p = G.pos(u)
			local d = Vector3.new(p.X - last.X, 0, p.Z - last.Z)
			if t < time and d.Magnitude > 3 and #bolts < 10 then
				local g = S.ground((p + last) / 2)
				local zig = (#bolts % 2 == 0) and 0.6 or -0.6
				local part = S.part({ size = Vector3.new(0.25, 0.1, d.Magnitude), cf = CFrame.lookAt(g + UP * 0.06, g + UP * 0.06 + d) * CFrame.Angles(0, zig, 0), color = Color3.fromRGB(150, 150, 120), transp = 0.3, life = 2 })
				bolts[#bolts + 1] = { part = part, pos = g, born = t }
				last = p
			end
			for i = 1, #bolts do
				local b = bolts[i]
				local age = t - b.born
				if b.part.Parent and age >= 0.5 and age < 1.5 then
					b.part.Color = c
					b.part.Material = Enum.Material.Neon
					local list = G.targets(u.team, b.pos, 2)
					for j = 1, #list do
						local o = list[j].u
						if not zapped[o] then
							zapped[o] = true
							S.hitOne(u, o, 3 * k, { knock = 10, stun = 0.3, bag = bag })
							S.fx("bolt", { from = b.pos + UP * 3, to = G.pos(o), c = c })
						end
					end
				elseif b.part.Parent and age >= 1.5 then
					S.remove(b.part)
				end
			end
			return true
		end, time + 2)

		-- 2) vortice finale
		local r = 16
		S.seq({
			{ time - 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "GIRA GIRA!", WIND, 0.8)
				S.warn(S.ground(G.pos(u)), r, 0.8, WIND)
				local rings = {}
				for i = 1, 3 do
					rings[i] = S.part({ size = Vector3.new(0.2, 3 + i * 3, 3 + i * 3), shape = "Cylinder", color = WIND, neon = true, transp = 0.6, life = 1.6 })
				end
				S.anim(1.5, function(a)
					if not (u.alive and u.root) then
						return
					end
					local p = G.pos(u)
					for i = 1, 3 do
						local s = (3 + i * 3) * (a < 0.55 and 1 or (1 + (a - 0.55) * 4))
						rings[i].Size = Vector3.new(0.2, s, s)
						rings[i].CFrame = CFrame.new(p + UP * (i * 0.8 - 1)) * CFrame.Angles(0, a * 40 * i, math.pi / 2 + 0.2)
					end
				end, function()
					for i = 1, 3 do
						S.remove(rings[i])
					end
				end)
			end },
			{ time, function()
				if not (u.alive and u.root) then
					return
				end
				local p = G.pos(u)
				S.fx("vortex", { pos = S.ground(p), r = r, c = WIND, time = 0.8 })
				local n, list = S.hit(u, S.ground(p), r, 8 * k, { knock = 0, bag = bag })
				for i = 1, #list do
					local o = list[i].u
					local d = G.flatDir(p, G.pos(o))
					-- spinta di lato (tangente) e confusione: girano come trottole
					G.knock(o, Vector3.new(-d.Z, 0, d.X) * 60 + d * 25 + UP * 15)
					S.status(o, "confuse", 1.5, 1, u)
					S.show("glyphs", G.pos(o) + UP * 2, { tx = "@", c = WIND, n = 3, mode = "spin" })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dash(ps, item)
		end,
	}
end
