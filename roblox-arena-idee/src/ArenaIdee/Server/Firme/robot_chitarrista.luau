-- ROBOT CHITARRISTA (stella R, melee): l'assolo a 360 gradi resta. Al primo colpo e poi ogni quarto accanto
-- a te atterra un ROBOTTINO con la chitarra: "UN, DUE, TRE, QUATTRO!". Suona cosi' forte che trema tutto e
-- gli saltano via i bulloni, che piovono sul nemico a raffiche ("TIN TIN TIN!", ogni raffica col suo
-- cerchio). Poi l'"ACCORDO FINALE!": un'onda di suono corre fino al nemico e lo spazza via... e il robottino
-- si smonta in un mucchietto di pezzi: "...SERVE UN CACCIAVITE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(255, 60, 70)
	local NOTE = Color3.fromRGB(255, 230, 120)

	local function concert(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.anT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, NOTE)
		local L = 3.8
		local d0 = S.dir(u, ps.aim)
		local R = S.ground(G.pos(u) + Vector3.new(-d0.Z, 0, d0.X) * 3.5)
		local bot = S.prop("toy", "robot_toy", { cS, cR }, 3)
		S.remove(bot, L)
		local guitar = S.part({ size = Vector3.new(1.6, 0.5, 0.25), color = cR, neon = true, life = L })
		local st = { shake = 0, fall = 0, face = d0 }
		S.loop(function(dt, t)
			if not (bot.Parent and guitar.Parent) then
				return false
			end
			local j = st.shake * math.sin(t * 70)
			local cf = S.face(R, st.face) * CFrame.new(j * 0.2, 0, 0) * CFrame.Angles(st.fall, 0, j * 0.08)
			S.place(bot, cf)
			guitar.CFrame = cf * CFrame.new(0, 1.3, -0.7) * CFrame.Angles(0, 0, 0.6 + j * 0.3)
			return true
		end, L)
		S.say(bot, "UN, DUE, TRE, QUATTRO!", cR, 0.7)
		local function volley(T, n)
			local P
			G.after(T, function()
				if not (u.alive and w.item == item) then
					return
				end
				P = S.ground(e.alive and G.pos(e) or G.pos(u) + d0 * 12)
				st.face = G.flatDir(R, P)
				st.shake = 0.6 + n * 0.3
				S.show("label", R + UP * 5, { tx = (n == 1) and "DRANNNG!" or "DRIIINNNG!", c = c, size = 0.8 + n * 0.15 })
				S.show("glyphs", R + UP * 3, { tx = "♪♫", c = c, c2 = cR, n = 6, mode = "burst" })
				S.warn(P, 3.2, 0.6, c)
				for b = 1, 3 do
					local off = Vector3.new(math.random(-15, 15) / 10, 0, math.random(-15, 15) / 10)
					local bolt = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.45, 0.45), color = cS, mat = "Metal", cf = CFrame.new(R + UP * 2.5), life = 1.2 })
					S.fly(bolt, R + UP * 2.5, P + off + UP * 0.3, 0.6, 5, function()
						S.fade(bolt, 0.3)
					end, 2)
				end
			end, "chitarrista raffica")
			G.after(T + 0.6, function()
				if not (P and u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 4, { tx = "TIN TIN TIN!", c = cS, size = 0.8 })
				S.hit(u, P, 3.2, 3 * k, { knock = 6, fx = item.fx, bag = bag })
			end, "chitarrista bulloni")
		end
		volley(0.45, 1)
		volley(1.2, 2)
		S.seq({
			{ 2.0, function()
				if not (u.alive and w.item == item) then
					return
				end
				local P = S.ground(e.alive and G.pos(e) or G.pos(u) + d0 * 12)
				st.face = G.flatDir(R, P)
				st.shake = 1.4
				S.say(bot, "ACCORDO FINALE!", cR, 0.6)
				S.warn(P, 4, 0.65, cR)
				G.after(0.65, function()
					if not (u.alive and w.item == item) then
						return
					end
					S.fx("line", { c = c, from = R + UP * 2, to = P + UP * 1.5, w = 1.2 })
					S.show("ring", P + UP, { c = c, r = 4 })
					S.show("label", P + UP * 6, { tx = "SDRANGGG!", c = c, size = 1.3 })
					S.hit(u, P, 4, 6 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
				end, "chitarrista accordo")
			end },
			{ 2.8, function()
				st.shake = 0
				S.show("props", R + UP * 1.5, { c = cS, c2 = cR, n = 8, size = 0.5 })
				S.show("label", R + UP * 3, { tx = "CLANG!", c = cS, size = 0.8 })
				S.anim(0.3, function(a)
					st.fall = -1.4 * a
				end)
				S.say(R + UP * 3, "...SERVE UN CACCIAVITE", cS, 0.8)
			end },
			{ 3.4, function()
				S.fade(bot, 0.3)
				S.fade(guitar, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			concert(ps, item, w)
		end,
	}
end
