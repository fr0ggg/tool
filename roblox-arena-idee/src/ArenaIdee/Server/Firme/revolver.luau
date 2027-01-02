-- REVOLVER (stella E, arma): i colpi normali restano. Al primo colpo e poi ogni settimo fai girare il tamburo
-- "CLIC-CLIC-CLIC": accanto alla mano gira un tamburo d'argento e sopra la tua testa si accendono sei
-- proiettili dorati, uno per clic. Sul nemico compare il mirino (cerchio d'avviso), poi partono sei colpi
-- rapidi e ogni colpo spegne un'icona. Dopo l'ultimo soffi sulla canna "FFFU!": un anello di fumo si
-- allarga attorno a te (avviso a terra) e spinge via chi ti sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local DARK = Color3.fromRGB(70, 70, 75)
	local SMOKE = Color3.fromRGB(210, 210, 215)

	local function sixShots(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		local dir = S.dir(u, ps.aim)
		local at = foe and S.ground(G.pos(foe)) or S.front(u, 18, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 3.3)
		item.shots = 0
		S.say(u.model, "CLIC-CLIC-CLIC", Color3.new(1, 1, 1), 0.7)
		-- il tamburo che gira accanto alla mano
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.3, 1.3), color = item.colors[1] or Color3.fromRGB(200, 200, 210), mat = "Metal", life = 0.8 })
		S.anim(0.6, function(a)
			if drum.Parent and u.root then
				drum.CFrame = S.face(G.pos(u) + dir * 1.8 + UP * 1.2, dir) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 14, 0, 0)
			end
		end)
		-- le sei icone sopra la testa (seguono il giocatore)
		local icons = {}
		for i = 1, 6 do
			S.seq({ { (i - 1) * 0.1, function()
				icons[i] = S.part({ size = Vector3.new(0.35, 0.8, 0.35), color = GOLD, neon = true, life = 3.2 })
				S.say(G.pos(u) + UP * 4, "clic", Color3.new(1, 1, 1), 0.2)
			end } })
		end
		S.loop(function(dt, t)
			if t > 3.1 or not (u.alive and u.root) then
				for i = 1, 6 do
					S.remove(icons[i])
				end
				return false
			end
			for i = 1, 6 do
				local ic = icons[i]
				if ic and ic.Parent then
					local x = (i - 3.5) * 0.6
					ic.CFrame = CFrame.new(G.pos(u) + UP * 4.2 + Vector3.new(-dir.Z, 0, dir.X) * x)
				end
			end
			return true
		end, 3.5)
		S.warn(at, 3, 0.7, c)
		for i = 1, 6 do
			S.seq({ { 0.7 + (i - 1) * 0.18, function()
				local ic = icons[i]
				if ic and ic.Parent then
					ic.Color = DARK
					ic.Material = Enum.Material.SmoothPlastic
				end
				if not (u.alive and u.root) then
					return
				end
				local from = G.pos(u) + dir * 2 + UP * 1.2
				S.fx("muzzle", { pos = from, c = c })
				S.fx("line", { from = from, to = at + UP * 2, c = GOLD, w = 0.15 })
				S.hit(u, at, 3, 3 * k, { knock = (i == 6) and 20 or 3, fx = item.fx, bag = w })
			end } })
		end
		-- soffio sulla canna: anello di fumo che spinge via
		S.seq({
			{ 1.9, function()
				if u.alive then
					S.say(u.model, "FFFU!", SMOKE, 0.7)
					S.warn(S.ground(G.pos(u)), 8, 0.6, SMOKE)
				end
			end },
			{ 2.5, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), cf = CFrame.new(p + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), color = SMOKE, transp = 0.4, life = 0.8 })
				S.anim(0.6, function(a)
					if ring.Parent then
						ring.Size = Vector3.new(0.6, 2 + 16 * a, 2 + 16 * a)
						ring.Transparency = 0.4 + 0.6 * a
					end
				end)
				S.show("smoke", p + UP, { c = SMOKE, n = 6 })
				S.hit(u, p, 8, 4 * k, { knock = 55, up = 8, fx = item.fx, bag = w })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 7 ~= 1 then
				return false
			end
			return sixShots(ps, item, w)
		end,
	}
end
