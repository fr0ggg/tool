-- CARAMELLA PICCANTE (stella O, aura): corri urlando con le fiamme attorno come sempre. In piu' scarti la
-- caramella, "CRIC CRAC... GNAM", e dici tranquillo "...NON E' PICCANTE". Poi sopra la tua testa spunta un
-- TERMOMETRO gigante: la colonnina rossa sale, sale, e salta il tappo, "PING!". Sputi una fiammata da
-- cartone animato dritta verso il nemico (la corsia accesa e' l'avviso), che saltella tenendosi i piedi:
-- "SCOTTA SCOTTA!". Alla fine dal cielo ti cade in testa un secchio d'acqua: "SPLASH... AAAH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 50, 40)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local GLASS = Color3.fromRGB(230, 240, 255)
	local WATER = Color3.fromRGB(90, 170, 255)

	local function spicy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local L = 3.4
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.8, 0.8), color = GLASS, mat = "Glass", transp = 0.3, life = L })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cR, neon = true, life = L })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = cR, neon = true, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.9, 0.9), color = Color3.fromRGB(180, 180, 190), mat = "Metal", life = L })
		local st = { lvl = 0, capOff = false, on = true }
		S.loop(function(dt, t)
			if not (st.on and u.alive and u.root and tube.Parent) then
				return false
			end
			local base = u.root.Position + UP * 4.5
			local shake = Vector3.new(math.sin(t * 40) * 0.08 * st.lvl, 0, 0)
			bulb.CFrame = CFrame.new(base + shake)
			tube.CFrame = CFrame.new(base + shake + UP * 2.4) * CFrame.Angles(0, 0, math.pi / 2)
			local h = 0.1 + 3.6 * st.lvl
			col.Size = Vector3.new(h, 0.5, 0.5)
			col.CFrame = CFrame.new(base + shake + UP * (0.5 + h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			if not st.capOff then
				cap.CFrame = CFrame.new(base + shake + UP * 4.5) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return t < L
		end, L)
		S.say(u.model, "CRIC CRAC... GNAM", cR, 0.5)
		G.after(0.4, function()
			if u.alive then
				S.say(u.model, "...NON E' PICCANTE", Color3.new(1, 1, 1), 0.5)
			end
		end, "caramella")
		S.anim(1.0, function(a)
			st.lvl = a * a
		end)
		local A, B, P
		G.after(0.45, function()
			if not (u.alive and e.alive) then
				return
			end
			A = G.pos(u)
			P = S.ground(G.pos(e))
			local d = G.flatDir(A, P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			B = P + d * 3
			local len = (B - A).Magnitude
			for i = 1, 3 do
				S.warn(S.ground(A + (B - A) * (i / 3)), 3, 0.65 + i * 0.05, c)
			end
			S.show("meter", A + UP * 10, { tx = "PICCANTE", c = cR, dur = 0.6 })
			st.len = len
		end, "caramella avviso")
		G.after(1.0, function()
			st.capOff = true
			S.show("label", cap.Position + UP, { tx = "PING!", c = cO, size = 0.9 })
			S.fly(cap, cap.Position, cap.Position + UP * 8 + Vector3.new(3, 0, 0), 0.6, 3, function()
				S.fade(cap, 0.2)
			end, 2)
		end, "caramella tappo")
		G.after(1.15, function()
			if not (u.alive and A) then
				return
			end
			local mouth = G.pos(u) + UP * 1.5
			S.fx("cone", { c = c, dir = (B - A).Unit, from = mouth, range = st.len or 12 })
			S.fx("line", { big = true, c = cO, from = mouth, to = B + UP, w = 2.4 })
			S.show("label", P + UP * 7, { tx = "FUOOOCO!", c = cR, size = 1.3 })
			S.line(u, A, B, 3, 9 * k, { knock = 8, burn = 2, fx = item.fx, bag = bag })
			S.warn(P, 3.5, 0.6, c)
			S.anim(0.8, function(a)
				st.lvl = 1 - a
			end)
		end, "caramella fiammata")
		G.after(1.75, function()
			if not (u.alive and P) then
				return
			end
			S.show("glyphs", P + UP * 3, { tx = "!!", c = cO, n = 6, mode = "burst" })
			S.say(P + UP * 8, "SCOTTA SCOTTA!", cO, 0.7)
			S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = bag })
		end, "caramella saltelli")
		G.after(2.2, function()
			if not (u.alive and u.root) then
				return
			end
			-- il secchio d'acqua che ti cade in testa (niente danni: e' per spegnerti)
			local top = u.root.Position + UP * 4
			local bucket = S.part({ size = Vector3.new(1.8, 1.6, 1.8), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 1.4 })
			S.fly(bucket, top + UP * 14, top, 0.35, 0, function()
				S.show("smoke", top, { c = WATER, n = 6 })
				S.show("smoke", top + UP, { c = Color3.fromRGB(235, 235, 235), n = 4 })
				S.say(u.model, "SPLASH... AAAH!", WATER, 0.8)
				S.fade(bucket, 0.6)
			end)
			S.fade(tube, 0.5)
			S.fade(bulb, 0.5)
			S.fade(col, 0.5)
		end, "caramella secchio")
		G.after(L, function()
			st.on = false
		end, "caramella stop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spicy(ps, item)
		end,
	}
end
