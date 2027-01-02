-- LEVITAZIONE ACUSTICA (stella O, aura): le onde sonore che fanno galleggiare i nemici restano. In piu'
-- sopra il nemico scende un grosso ALTOPARLANTE a testa in giu' e sotto di lui spunta il disco che
-- rimbalza il suono, come nell'esperimento di scienze: fra i due si accendono gli anelli delle onde e
-- quattro palline di polistirolo restano sospese. "DO! MI! SOL!": a ogni nota il nemico sale di un
-- anello (il cerchio e' l'avviso). Poi l'altoparlante stona, "SKREEE!", il suono si spegne e giu' tutti:
-- "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(70, 225, 255)
	local FOAM = Color3.fromRGB(250, 250, 255)
	local DARK = Color3.fromRGB(40, 42, 50)

	local function concert(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or CYAN
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local box = S.part({ size = Vector3.new(4, 1.6, 4), color = DARK, mat = "Metal", life = L })
		local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = cA, neon = true, life = L })
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.6, 4.6), color = Color3.fromRGB(190, 195, 205), mat = "Metal", life = L })
		local rings, balls = {}, {}
		for i = 1, 4 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.6, 3.6), color = cA, neon = true, transp = 1, life = L })
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = FOAM, life = L })
		end
		-- top = altezza dell'altoparlante, lit = anello acceso, drop = caduta finale, wob = stonatura
		local st = { top = 26, lit = 0, drop = 0, wob = 0, on = false }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local T = CFrame.new(P + UP * st.top) * CFrame.Angles(math.sin(t * 40) * 0.12 * st.wob, 0, 0)
			box.CFrame = T
			cone.CFrame = T * CFrame.new(0, -0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			cone.Size = Vector3.new(0.4, 3.2 + (st.on and math.sin(t * 50) * 0.25 or 0), 3.2)
			plate.CFrame = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local y = 2.2 * i
				rings[i].CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
				rings[i].Transparency = st.on and (i == st.lit and 0.1 or 0.75) or 1
				local by = math.max(0.5, y + 0.4 + math.sin(t * 6 + i) * 0.2 - st.drop * y)
				balls[i].Position = P + Vector3.new(math.cos(i * 1.6) * 2.4, by, math.sin(i * 1.6) * 2.4)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.top = 26 - 15 * S.ease.out(a)
		end, function()
			st.on = true
			S.say(box, "PROVA SUONO...", cA, 0.6)
			S.show("ring", P + UP * 4, { c = c, n = 3, r = 4 })
		end)
		S.warn(P, 4, 1.9, c)
		local notes = { "DO!", "MI!", "SOL!" }
		for i = 1, 3 do
			G.after(1 + (i - 1) * 0.4, function()
				if not (u.alive and box.Parent) then
					return
				end
				st.lit = i + 1
				S.show("label", P + UP * (6 + i), { tx = notes[i], c = cA, size = 0.8 + i * 0.15 })
				S.show("glyphs", P + UP * (2 * i), { tx = "♪♫", c = c, mode = "rise", n = 5 })
				S.hit(u, P, 4, 2 * k, { knock = 0, up = 9, fx = item.fx, bag = bag })
			end, "levitazione nota")
		end
		S.seq({
			{ 2.0, function()
				if not box.Parent then
					return
				end
				st.wob = 1
				S.say(box, "SKREEE!", Color3.fromRGB(255, 90, 90), 0.5)
				S.show("glitch", box, { c = c })
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 2.6, function()
				if not (u.alive and box.Parent) then
					return
				end
				st.on = false
				st.wob = 0
				S.anim(0.2, function(a)
					st.drop = a
				end)
				S.show("label", P + UP * 6, { tx = "PLOF!", c = FOAM, size = 1.3 })
				S.fx("thud", { pos = P, r = 4.5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.anim(0.35, function(a)
					st.top = 11 + 15 * a
				end)
				for _, p in ipairs({ box, cone, plate, balls[1], balls[2], balls[3], balls[4] }) do
					S.fade(p, 0.35)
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
			G.after(0.1, function()
				concert(ps, item)
			end, "levitazione_acustica")
		end,
	}
end
