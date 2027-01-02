-- ATOMO (stella F, scudo): la bolla normale resta e tu diventi il nucleo. Attorno a te girano tre elettroni
-- luminosi su orbite storte: se un colpo nemico ci passa vicino, l'elettrone lo mangia con uno "ZAP!".
-- Dopo un attimo "SALTO QUANTICO!": a terra si accende un grande anello (l'avviso) e gli elettroni
-- saltano di colpo sull'orbita lontana, girando come trottole: chi sta sull'anello prende la scossa.
-- Poi tornano vicini e verso la fine fanno un secondo salto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(110, 200, 255)
	local RED = Color3.fromRGB(240, 70, 70)
	local TILT = { CFrame.Angles(0.5, 0, 0), CFrame.Angles(-0.5, 0, 0.6), CFrame.Angles(0, 0, -0.7) }

	local function nucleus(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local c2 = item.colors[2] or RED
		local T = math.clamp((item.p and item.p.time) or 6, 3, 7)
		local Rfar = 13 * math.clamp(item.size or 1, 0.8, 1.3)
		local el = {}
		for i = 1, 3 do
			el[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i == 2) and c2 or c, neon = true, life = T + 0.3 })
		end
		local orbit, spin, t = 3.5, 4, 0
		local eaten = 0
		S.loop(function(dt)
			t = t + dt
			if t > T or not (u.alive and u.root) then
				for i = 1, 3 do
					S.remove(el[i])
				end
				return false
			end
			local center = u.root.Position
			for i = 1, 3 do
				local ang = t * spin + i * 2.1
				local local3 = Vector3.new(math.cos(ang) * orbit, 0, math.sin(ang) * orbit)
				local tilt = (orbit > 6) and CFrame.new() or TILT[i]
				local p = (CFrame.new(center) * tilt * CFrame.new(local3)).Position
				if el[i].Parent then
					el[i].CFrame = CFrame.new(p)
				end
				-- gli elettroni mangiano i proiettili nemici vicini
				local near = S.projectiles(u, p, 3.5)
				for j = 1, #near do
					if eaten < 8 then
						eaten = eaten + 1
						S.absorb(near[j])
						S.fx("pop", { pos = p, r = 1.5, c = c })
						S.show("label", p + UP * 2, { tx = "ZAP!", c = c, size = 0.6 })
					end
				end
			end
			return true
		end, T + 0.5)

		-- salto quantico: anello d'avviso, poi gli elettroni saltano lontano (centro bloccato all'avviso)
		local function jump(n, dmg)
			if not (u.alive and u.root) then
				return
			end
			local center = S.ground(G.pos(u))
			S.warn(center, Rfar + 2, 0.7, c)
			S.show("ring", center, { c = c, c2 = c2, r = Rfar, n = 2, dur = 0.7 })
			S.say(u.model, n == 1 and "SALTO QUANTICO!" or "ANCORA UN SALTO!", c, 0.9)
			G.after(0.7, function()
				if not (u.alive and u.root) then
					return
				end
				orbit = Rfar
				spin = 9
				S.flash(center + UP * 2, c, Rfar)
				for i = 1, 3 do
					if el[i].Parent then
						el[i].Size = Vector3.new(2, 2, 2)
					end
				end
				local list = S.targets(u.team, center, Rfar + 2)
				for j = 1, #list do
					local o = list[j].u
					local d = G.pos(o) - center
					if Vector3.new(d.X, 0, d.Z).Magnitude >= 4 then
						S.hitOne(u, o, dmg * k, { knock = 35, stun = 0.6, fx = item.fx, bag = bag })
						S.fx("bolt", { c = c, from = center + UP * 3, to = G.pos(o) })
					end
				end
				G.after(0.7, function()
					orbit = 3.5
					spin = 4
					for i = 1, 3 do
						if el[i].Parent then
							el[i].Size = Vector3.new(1, 1, 1)
						end
					end
				end, "atomo rientro")
			end, "atomo salto " .. n)
		end
		G.after(0.6, function()
			jump(1, 8)
		end, "atomo 1")
		G.after(math.min(T - 1.6, 3.6), function()
			jump(2, 5)
		end, "atomo 2")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			nucleus(ps, item)
		end,
	}
end
