-- TRAMPOLI (stella I, buff): sui trampoli diventi altissimo come sempre. In piu' dal cielo scendono due
-- TRAMPOLI GIGANTI a strisce che camminano da soli: tre passoni che scavalcano il nemico ("TOC!" "TOC!"
-- "TOC!"), ognuno sul suo cerchio d'avviso, e il secondo gli pianta il piede proprio in testa. Poi
-- traballano, "OPLA'... OPLAAA!", e cadono lunghi distesi in avanti come due alberi tagliati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local RED = Color3.fromRGB(220, 50, 50)
	local LH = 14

	local function stride(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local wood = item.colors[1] or WOOD
		local band = item.colors[2] or RED
		local c = G.fxColor(item.fx, band)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local legs = {}
		for s = -1, 1, 2 do
			local leg = {
				foot = P - d * 7 + side * s * 1.6, lift = 22, tilt = 0,
				pole = S.part({ size = Vector3.new(0.7, 0.7, LH), color = wood, mat = "Wood", life = 3.8 }),
				rest = S.part({ size = Vector3.new(1.8, 1, 0.4), color = band, mat = "Wood", life = 3.8 }),
				b1 = S.part({ size = Vector3.new(0.85, 0.85, 0.8), color = band, life = 3.8 }),
				b2 = S.part({ size = Vector3.new(0.85, 0.85, 0.8), color = band, life = 3.8 }),
			}
			legs[#legs + 1] = leg
		end
		local function draw(leg)
			local axis = UP * math.cos(leg.tilt) + d * math.sin(leg.tilt)
			local base = leg.foot + UP * leg.lift
			local function at(h)
				return base + axis * h
			end
			leg.pole.CFrame = CFrame.lookAt(at(LH / 2), at(LH))
			leg.rest.CFrame = CFrame.lookAt(at(2), at(3)) * CFrame.new(0, 0.6, 0)
			leg.b1.CFrame = CFrame.lookAt(at(6), at(7))
			leg.b2.CFrame = CFrame.lookAt(at(10), at(11))
		end
		S.loop(function()
			if not (u.alive and legs[1].pole.Parent) then
				return false
			end
			draw(legs[1])
			draw(legs[2])
			return true
		end, 3.8)
		S.say(u.model, "PASSO DA GIGANTE!", band, 0.9)
		-- tre passi alternati: l'avviso 0,6 s prima di ogni piede
		local plan = { { 1, -3 }, { 2, 0 }, { 1, 3 } }
		for n = 1, 3 do
			local t0 = 0.1 + (n - 1) * 0.5
			S.seq({ { t0, function()
				if not (u.alive and legs[1].pole.Parent) then
					return
				end
				local tgt = S.enemy(u, 45)
				local C = (n == 2 and tgt) and S.ground(G.pos(tgt)) or P
				local leg = legs[plan[n][1]]
				local s = (plan[n][1] == 1) and -1 or 1
				local to = C + d * plan[n][2] + side * s * ((n == 2) and 0 or 1.6)
				S.warn(to, 2.8, 0.6, c)
				local from, l0 = leg.foot, leg.lift
				S.anim(0.6, function(a)
					leg.foot = from:Lerp(to, S.ease.inOut(a))
					leg.lift = l0 * (1 - a) * (1 - a) + 5 * math.sin(math.pi * a)
				end, function()
					leg.lift = 0
					if not u.alive then
						return
					end
					S.show("label", to + UP * 5, { tx = "TOC!", c = band, size = 0.9 })
					S.fx("thud", { pos = to, r = 2.5 })
					S.hit(u, to, 2.8, 5 * k, { knock = 16, up = 6, fx = item.fx, bag = bag })
				end)
			end } })
		end
		-- traballano e cadono in avanti
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 9, "OPLA'... OPLAAA!", band, 1)
				for i = 1, 2 do
					local f = legs[i].foot
					S.part({ size = Vector3.new(2.4, 0.1, LH), color = c, neon = true, transp = 0.45, life = 0.8,
						cf = CFrame.lookAt(f + d * (LH / 2) + UP * 0.08, f + d * LH + UP * 0.08) })
				end
				S.anim(0.75, function(a)
					for i = 1, 2 do
						legs[i].tilt = math.sin(a * 18) * 0.08 * a
					end
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.anim(0.35, function(a)
					for i = 1, 2 do
						legs[i].tilt = (math.pi / 2 - 0.05) * a * a
					end
				end, function()
					if not u.alive then
						return
					end
					S.shake(P, 1)
					local seen = {}
					for i = 1, 2 do
						local f = legs[i].foot
						S.fx("thud", { pos = f + d * LH * 0.7, r = 3 })
						S.sweep(u, f + UP, f + d * LH + UP, 1.4, 6 * k, { knock = 14, up = 14, stun = 0.5, fx = item.fx, bag = bag }, seen)
						S.fade(legs[i].pole, 0.6)
						S.fade(legs[i].rest, 0.6)
						S.fade(legs[i].b1, 0.6)
						S.fade(legs[i].b2, 0.6)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			stride(ps, item)
		end,
	}
end
