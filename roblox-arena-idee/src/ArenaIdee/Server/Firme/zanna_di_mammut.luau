-- ZANNA DI MAMMUT (stella R, melee): le mazzate fredde e pesanti con la zanna restano. Al primo colpo e poi
-- ogni quattro, accanto al nemico sbuca da un mucchio di neve un MAMMUT CUCCIOLO tutto peloso: "HO PERSO IL
-- MIO DENTINO!". Annusa in giro e fa una giravolta con la proboscide che spazza il nemico, "SPAZZ!" (il
-- cerchio e' l'avviso). Non lo trova e fa i capricci, "UFFA!": saltella e atterra sul nemico, "PUM!". Poi vede la
-- tua zanna, "...ME LA PRESTI?", e si rituffa nella neve.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local FUR = Color3.fromRGB(150, 95, 55)

	local function baby(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.cuccioloT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or Color3.fromRGB(240, 230, 205)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4.5
		local L = 3.3
		local mound = S.part({ shape = "Ball", size = Vector3.new(5, 2.4, 5), color = SNOW, mat = "Snow", life = L, cf = CFrame.new(Q) })
		local pup = S.prop("dino", "mammoth", { FUR, item.colors[2] or Color3.fromRGB(110, 70, 40), cI }, 3.6)
		S.remove(pup, L)
		local st = { pos = Q - UP * 4, yaw = 0 }
		local face = G.flatDir(Q, P)
		S.loop(function()
			if not pup.Parent then
				return false
			end
			S.place(pup, CFrame.lookAt(st.pos, st.pos + face) * CFrame.Angles(0, st.yaw, 0))
			return u.alive
		end, L)
		S.show("smoke", Q, { c = SNOW, n = 8 })
		S.anim(0.4, function(a)
			st.pos = Q - UP * 4 * (1 - S.ease.back(a))
		end)
		S.warn(P, 4.5, 1.0, c)
		S.seq({
			{ 0.4, function()
				S.say(pup, "HO PERSO IL MIO DENTINO!", cI, 0.9)
				-- annusa a destra e a sinistra
				S.anim(0.6, function(a)
					st.yaw = math.sin(a * math.pi * 3) * 0.6
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.yaw = a * math.pi * 2
				end)
				S.show("label", P + UP * 6, { tx = "SPAZZ!", c = cI, size = 1.1 })
				S.fx("cone", { c = SNOW, dir = -side, from = Q, range = 7 })
				S.hit(u, P, 4.5, 6 * k, { knock = 18, slow = 1, fx = item.fx, bag = bag })
				S.warn(P, 4, 1.05, c)
			end },
			{ 1.5, function()
				S.say(pup, "UFFA!", Color3.fromRGB(255, 140, 140), 0.7)
				S.show("glyphs", pup, { tx = "!", c = Color3.fromRGB(255, 120, 120), n = 4, mode = "burst" })
			end },
			{ 1.6, function()
				if not pup.Parent then
					return
				end
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(P, a) + UP * (6 * 4 * a * (1 - a))
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PUM!", c = FUR, size = 1.3 })
				S.fx("quake", { pos = P, r = 6 })
				S.show("props", P + UP, { c = SNOW, n = 10, mode = "ball", dur = 0.6 })
				S.hit(u, P, 4, 8 * k, { knock = 10, up = 6, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				face = G.flatDir(P, G.pos(u))
				S.say(pup, "...ME LA PRESTI?", cI, 0.7)
			end },
			{ 2.85, function()
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from - UP * 4 * a
				end)
				S.show("smoke", P, { c = SNOW, n = 6 })
				S.fade(mound, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cuccioloT or 0) then
				return
			end
			baby(ps, item, w)
		end,
	}
end
