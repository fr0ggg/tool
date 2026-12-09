-- ROBOT GELATAIO (stella N, shoot): le palline di gelato a parabola restano. Al primo tiro e poi ogni terzo
-- il sensore del robot si confonde: "PALLINA RILEVATA!"... ma la pallina e' il nemico! Attorno a lui sale da
-- terra un CONO di cialda gigante (il cerchio avvisa) e lui ci resta dentro fino alla vita. Piovono le codette
-- colorate, poi "CON LA CIALDA!": un biscotto a ventaglio vola e gli si pianta in testa, e il gelato-nemico
-- resta congelato. "BUON APPETITO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAFER = Color3.fromRGB(215, 160, 85)
	local PINK = Color3.fromRGB(255, 160, 190)
	local MINT = Color3.fromRGB(150, 235, 200)
	local SCAN = Color3.fromRGB(120, 230, 255)

	local function serve(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or Color3.fromRGB(245, 230, 190)
		local c = G.fxColor(item.fx, MINT)
		local me = G.pos(u)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local rings = {}
		for i = 1, 4 do
			local r = 1.6 + i * 1
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, r, r), color = (i % 2 == 0) and WAFER or Color3.fromRGB(195, 135, 65), mat = "WoodPlanks", transp = 0.15, life = L })
		end
		local st = { y = -4.5 }
		S.loop(function()
			if not rings[1].Parent then
				return false
			end
			for i = 1, 4 do
				rings[i].CFrame = CFrame.new(P + UP * (st.y + i * 0.9)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.show("beamto", u, { c = SCAN, from = me + UP * 2, dur = 0.5 })
		S.show("holo", P, { tx = "PALLINA RILEVATA!", c = SCAN, dur = 1 })
		S.say(u.model or me, "BIP! GUSTO: NEMICO", SCAN, 0.8)
		S.warn(P, 3.5, 0.7, c)
		S.seq({
			{ 0.7, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.anim(0.25, function(a)
					st.y = -4.5 + 4.5 * S.ease.back(a)
				end)
				S.show("label", P + UP * 6, { tx = "CONO!", c = WAFER })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
				S.show("glyphs", P, { tx = "I", c = c1, c2 = MINT, n = 18, r = 3, dur = 0.8, mode = "rain" })
			end },
			{ 1.3, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CODETTE!", c = c1 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = w })
				S.warn(P, 3.5, 0.6, c)
				S.say(u.model or me, "CON LA CIALDA!", c2, 0.7)
				local wafer = S.part({ size = Vector3.new(0.4, 2.8, 1.6), color = c2, mat = "WoodPlanks", life = 2 })
				S.fly(wafer, G.pos(u) + UP * 3, P + UP * 5, 0.55, 5, nil, 1.5)
			end },
			{ 1.9, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BUON APPETITO!", c = c, size = 1.1 })
				S.show("sparkle", P + UP * 3, { c = c, c2 = Color3.new(1, 1, 1), n = 10 })
				local _, list = S.hit(u, P, 3.5, 9 * k, { knock = 10, up = 12, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "freeze", 1.2, 1, u)
				end
			end },
			{ 2.6, function()
				S.anim(0.5, function(a)
					st.y = -4.5 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			serve(ps, item, w)
		end,
	}
end
