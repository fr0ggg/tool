-- SEMAFORO (stella F, arma): le mazzate normali restano. Al primo colpo e poi ogni quarto, sotto il nemico
-- si dipingono le strisce pedonali e accanto spunta un semaforo vero. VERDE ("VAI VAI!"), poi GIALLO
-- con il cerchio d'avviso ("ATTENZIONE!"), poi ROSSO: "STOP!", chi e' sulle strisce resta fermo e gli
-- arriva in faccia il foglietto della MULTA. Infine il palo traballa e crolla di traverso sulle strisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local OFF = Color3.fromRGB(45, 45, 45)
	local YELLOW = Color3.fromRGB(255, 200, 30)

	local function crossing(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 16) or S.enemy(u, 30)
		if not foe then
			return
		end
		local k = S.mul(item)
		local cPole = item.colors[1] or Color3.fromRGB(60, 60, 65)
		local RED = item.colors[2] or Color3.fromRGB(240, 40, 40)
		local GREEN = item.colors[3] or Color3.fromRGB(40, 220, 80)
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		local center = S.ground(G.pos(foe))
		local d = G.flatDir(G.pos(u), center)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- strisce pedonali
		for i = -2, 2 do
			local p = center + d * i * 1.6 + UP * 0.07
			S.part({ size = Vector3.new(8, 0.1, 0.9), cf = CFrame.lookAt(p, p + d), color = WHITE, life = 3 })
		end
		-- il semaforo: palo, scatola e tre luci
		local foot = center + side * 5
		local pole = S.part({ size = Vector3.new(0.5, 7, 0.5), color = cPole, mat = "Metal", life = 3 })
		local box = S.part({ size = Vector3.new(1.4, 3.4, 1), color = cPole, life = 3 })
		local lamps = {}
		for i = 1, 3 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = OFF, life = 3 })
		end
		local tilt = { a = 0 }
		local function place()
			if not pole.Parent then
				return false
			end
			local cf = CFrame.lookAt(foot, foot - d) * CFrame.Angles(0, 0, tilt.a)
			pole.CFrame = cf * CFrame.new(0, 3.5, 0)
			box.CFrame = cf * CFrame.new(0, 7.6, 0)
			for i = 1, 3 do
				lamps[i].CFrame = cf * CFrame.new(0, 8.7 - (i - 1) * 1.1, -0.4)
			end
			return true
		end
		S.anim(0.25, function(a)
			place()
		end)
		S.loop(function()
			return place()
		end, 3)
		lamps[3].Color = GREEN
		lamps[3].Material = Enum.Material.Neon
		S.say(box, "VAI VAI!", GREEN, 0.4)
		S.seq({
			{ 0.4, function()
				lamps[3].Color = OFF
				lamps[3].Material = Enum.Material.SmoothPlastic
				lamps[2].Color = YELLOW
				lamps[2].Material = Enum.Material.Neon
				S.say(box, "ATTENZIONE!", YELLOW, 0.7)
				S.warn(center, 4.5, 0.7, YELLOW)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				lamps[2].Color = OFF
				lamps[2].Material = Enum.Material.SmoothPlastic
				lamps[1].Color = RED
				lamps[1].Material = Enum.Material.Neon
				S.flash(lamps[1].Position, RED, 6)
				S.show("label", center + UP * 4, { tx = "STOP!", c = RED, size = 1.2 })
				local _, list = S.hit(u, center, 4.5, 6 * k, { knock = 2, stun = 1.4, fx = item.fx, bag = w })
				for i = 1, #list do
					local t = list[i].u
					local ticket = S.part({ size = Vector3.new(1.2, 1.6, 0.1), color = Color3.fromRGB(255, 250, 210), life = 1.3 })
					S.fly(ticket, lamps[1].Position, G.pos(t) + UP * 1.5, 0.35, 2, function()
						S.show("label", t, { tx = "MULTA!", c = YELLOW })
					end, 2)
				end
				-- il palo comincia a traballare (avviso del crollo)
				S.warn(center, 4.5, 0.6, cPole)
				S.anim(0.6, function(a)
					tilt.a = math.sin(a * 25) * 0.08
				end)
				S.say(box, "OPS...", WHITE, 0.6)
			end },
			{ 1.7, function()
				S.anim(0.3, function(a)
					tilt.a = -(math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.fx("thud", { pos = center, r = 4 })
					S.shake(center, 1)
					S.hit(u, center, 4.5, 5 * k, { knock = 22, fx = item.fx, bag = w })
					S.show("label", center + UP * 3, { tx = "DONG!", c = cPole })
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				crossing(ps, item, w)
			end
		end,
	}
end
