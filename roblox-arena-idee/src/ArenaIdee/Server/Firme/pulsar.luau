-- PULSAR (stella H, aura): le onde di energia attorno a te restano. In piu' sopra la tua testa gira
-- una stellina pesantissima con un anello: a ogni "BIP" punta il nemico e una riga sottile a terra mostra
-- la sua mira (l'avviso), poi spara due getti di luce opposti lungo quella riga. Al terzo, "BIIIP!", la
-- stellina collassa: un anello d'avviso attorno a te e poi "COLLASSO!", chi e' vicino viene risucchiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 250, 255)
	local BLUE = Color3.fromRGB(140, 200, 255)

	local function pulse(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local R = 12 * math.clamp(item.size or 1, 0.8, 1.4)
		local L = 22
		local star = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = WHITE, neon = true, life = 3.6 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.4, 3.4), color = c, neon = true, transp = 0.3, life = 3.6 })
		local spinRate = 6
		S.loop(function(dt, t)
			if not (star.Parent and u.alive) then
				S.remove(star)
				S.remove(ring)
				return false
			end
			spinRate = spinRate + dt * 6
			local p = G.pos(u) + UP * 5
			star.Position = p
			ring.CFrame = CFrame.new(p) * CFrame.Angles(0, t * spinRate, 0) * CFrame.Angles(0, 0, math.rad(90) + math.sin(t * 4) * 0.3)
			return true
		end, 3.6)

		local function beat(i, txt)
			if not (u.alive and star.Parent) then
				return
			end
			local g = S.ground(G.pos(u))
			local e = S.enemy(u, 40)
			local d = e and G.flatDir(g, G.pos(e)) or S.dir(u)
			local a, b = g - d * L, g + d * L
			-- la mira si blocca qui: la riga resta ferma 0,55 s
			local preview = S.part({ size = Vector3.new(0.4, 0.1, L * 2), cf = CFrame.lookAt(g + UP * 0.2, g + UP * 0.2 + d), color = c, neon = true, transp = 0.65, life = 0.6 })
			S.show("label", star.Position + UP * 2, { tx = txt, c = c, size = 0.6 + i * 0.2 })
			G.after(0.55, function()
				S.remove(preview)
				if not u.alive then
					return
				end
				local beam = S.part({ size = Vector3.new(1.2, 1.2, L * 2), cf = CFrame.lookAt(g + UP * 2, g + UP * 2 + d), color = WHITE, neon = true, transp = 0.1, life = 0.25 })
				S.fade(beam, 0.25)
				S.fx("line", { c = c, from = a + UP * 2, to = b + UP * 2, w = 1 })
				S.line(u, a + UP * 2, b + UP * 2, 2, 5 * k, { bag = bag, fx = item.fx, knock = 12 })
			end, "pulsar getto")
		end

		beat(1, "BIP")
		G.after(0.7, function()
			beat(2, "BIP")
		end, "pulsar")
		G.after(1.4, function()
			beat(3, "BIIIP!")
		end, "pulsar")
		-- il collasso: anello d'avviso e poi risucchio
		G.after(2.1, function()
			if not (u.alive and star.Parent) then
				return
			end
			local g = S.ground(G.pos(u))
			S.warn(g, R, 0.7, c)
			S.show("ring", g, { c = WHITE, r = R, n = 2 })
			S.anim(0.7, function(a)
				if star.Parent then
					star.Size = Vector3.new(1, 1, 1) * (1.4 + a * 2.2)
				end
			end, function()
				if not u.alive then
					return
				end
				S.remove(star)
				S.remove(ring)
				S.show("label", g + UP * 7, { tx = "COLLASSO!", c = WHITE, size = 1.2 })
				S.fx("nova", { big = true, c = c, pos = g + UP * 2, r = R })
				local n, list = S.hit(u, g, R, 8 * k, { bag = bag, fx = item.fx, knock = 0, stun = 0.4 })
				for i = 1, #list do
					local t = list[i].u
					if t.alive then
						-- verso il centro (la stellina pesa tantissimo)
						G.knock(t, G.flatDir(G.pos(t), g) * 35 + UP * 8)
					end
				end
			end)
		end, "pulsar collasso")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				pulse(ps, item)
			end, "pulsar")
		end,
	}
end
