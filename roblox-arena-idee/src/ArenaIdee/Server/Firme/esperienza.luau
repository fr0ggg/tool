-- ESPERIENZA (stella G, sparo): le sfere verdi che inseguono restano. Al primo colpo e poi ogni terzo,
-- attorno al nemico cadono a terra otto sfere d'esperienza che tintinnano e girano piano in tondo, come
-- un bottino da raccogliere ("PLING!", cerchio d'avviso al centro). Poi si fanno ingorde: "CLING!" corrono
-- tutte insieme verso il centro e si scontrano addosso a lui, con la scritta "+1000 XP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8

	local function loot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local green = item.colors[1] or Color3.fromRGB(90, 255, 90)
		local dark = item.colors[2] or Color3.fromRGB(30, 160, 60)
		local fxc = G.fxColor(item.fx, green)
		local P = S.ground(G.pos(e))
		local orbs = {}
		for i = 1, N do
			orbs[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i % 2 == 0) and green or dark, neon = true, life = 1.6 })
		end
		local st = { r = 6.5, ang = 0, rush = false }
		S.loop(function(dt, t)
			if not orbs[1].Parent then
				return false
			end
			if not st.rush then
				st.ang = st.ang + dt * 1.5
			end
			for i = 1, N do
				local a = st.ang + (i / N) * math.pi * 2
				local bob = st.rush and 1 or (0.8 + math.abs(math.sin(t * 6 + i)) * 1.2)
				orbs[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * bob)
			end
			return true
		end, 1.7)
		S.show("sparkle", P + UP, { c = green, n = 10 })
		S.say(P + UP * 4, "PLING! PLING!", green, 0.7)
		S.show("glyphs", P + UP * 2, { tx = "XP", c = green, mode = "up" })
		S.warn(P, 3, 0.85, fxc)
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 5, "CLING!", green, 0.5)
			local r0 = st.r
			st.rush = true
			S.anim(0.15, function(a)
				st.r = r0 * (1 - a)
			end, function()
				for i = 1, N do
					S.remove(orbs[i])
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "+1000 XP!", c = green, size = 1.3 })
				S.show("ring", P, { c = fxc, r = 5, n = 2 })
				S.fx("nova", { c = green, pos = P + UP, r = 3.5 })
				S.hit(u, P, 3, 9 * k, { knock = 15, up = 10, fx = item.fx, bag = w })
			end)
		end, "esperienza bottino")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			loot(ps, item, w)
		end,
	}
end
