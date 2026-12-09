-- KUNAI (stella D, arma): i lanci normali restano. Al primo lancio e poi ogni terzo, "TRE KUNAI!": tre kunai
-- si piantano a triangolo attorno al nemico (il cerchio rosso e' l'avviso). Da uno sbuffo di fumo sbuca la
-- tua OMBRA, che salta da un kunai all'altro lasciando a ogni salto una riga rossa luminosa che gli passa
-- vicino: tre salti e il triangolo e' chiuso. Le tre righe si accendono insieme e si stringono su di lui:
-- "TRIANGOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 190)
	local SMOKE = Color3.fromRGB(90, 90, 100)

	local function triangle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 50, 50))
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		local center = S.ground(G.pos(foe))
		local dir = G.flatDir(G.pos(u), center)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u, ps.aim)
		end
		local r0 = 4.5
		S.say(u.model, "TRE KUNAI!", c, 0.7)
		S.warn(center, r0, 1.0, c)
		-- i tre kunai volano e si piantano a triangolo
		local knives, corners = {}, {}
		local from = u.root.Position + UP * 0.8 + dir * 1.5
		for i = 1, 3 do
			local ang = math.atan2(dir.Z, dir.X) + math.pi + (i - 1) * (math.pi * 2 / 3)
			corners[i] = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r0
			local kn = S.part({ size = Vector3.new(0.25, 0.25, 1.8), color = item.colors[1] or STEEL, mat = "Metal", life = 2.4 })
			knives[i] = kn
			S.fly(kn, from, corners[i] + UP * 0.6, 0.3, 2, nil, 2)
		end
		local trails = {}
		local seen = {}
		-- la tua ombra di fumo, che salta da un kunai all'altro al posto tuo
		local shade = S.part({ size = Vector3.new(1.6, 3.6, 0.8), color = Color3.fromRGB(30, 30, 40), transp = 1, life = 2.2 })
		local function dash(i)
			if not (u.alive and u.root) then
				return
			end
			local a = (i == 1) and G.pos(u) or corners[i - 1] + UP * 2
			local b = corners[i] + UP * 2
			local nxt = corners[i % 3 + 1]
			S.fx("blink", { c = c, from = a, to = b })
			S.show("smoke", b - UP * 2, { c = SMOKE, n = 2 })
			shade.Transparency = 0.35
			shade.CFrame = CFrame.lookAt(b, b + G.flatDir(b, nxt))
			if i > 1 then
				local p0, p1 = corners[i - 1] + UP * 0.9, corners[i] + UP * 0.9
				trails[#trails + 1] = S.part({ size = Vector3.new(0.3, 0.3, (p1 - p0).Magnitude), color = c, neon = true, life = 1.4, cf = CFrame.lookAt(p0:Lerp(p1, 0.5), p1) })
				S.sweep(u, p0, p1, 2.6, 3 * k, { knock = 2, fx = item.fx, bag = w }, seen)
			end
		end
		S.seq({
			{ 0.4, function()
				S.say(u.model, "UNO...", c, 0.3)
				dash(1)
			end },
			{ 0.6, function()
				dash(2)
			end },
			{ 0.8, function()
				dash(3)
			end },
			{ 1.0, function()
				seen = {}
				if not (u.alive and u.root) then
					return
				end
				local p0, p1 = corners[3] + UP * 0.9, corners[1] + UP * 0.9
				trails[#trails + 1] = S.part({ size = Vector3.new(0.3, 0.3, (p1 - p0).Magnitude), color = c, neon = true, life = 1, cf = CFrame.lookAt(p0:Lerp(p1, 0.5), p1) })
				S.fx("blink", { c = c, from = corners[3] + UP * 2, to = corners[1] + UP * 2 })
				shade.CFrame = CFrame.lookAt(corners[1] + UP * 2, center + UP * 2)
				S.sweep(u, p0, p1, 2.6, 3 * k, { knock = 2, fx = item.fx, bag = w }, seen)
				S.warn(center, 3.2, 0.55, c)
			end },
			{ 1.55, function()
				for i = 1, 3 do
					if knives[i].Parent then
						S.fade(knives[i], 0.3)
					end
				end
				for i = 1, #trails do
					S.fade(trails[i], 0.3)
				end
				S.fade(shade, 0.3)
				if not (u.alive and u.root) then
					return
				end
				S.show("label", center + UP * 5, { tx = "TRIANGOLO!", c = c, size = 1.2 })
				S.show("ring", center + UP, { c = c, r = 3.5 })
				S.fx("pulse", { c = c, pos = center + UP, r = 3.2 })
				S.hit(u, center, 3.2, 8 * k, { knock = 30, up = 6, fx = item.fx, bag = w })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return triangle(ps, item, w)
		end,
	}
end
