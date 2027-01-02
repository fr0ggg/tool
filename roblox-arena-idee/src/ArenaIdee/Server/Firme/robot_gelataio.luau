-- ROBOT GELATAIO (stella N, shoot): le palline di gelato a parabola restano. Al primo tiro e poi ogni terzo
-- il robot vuole decorare il nemico: sopra di lui vola uno SPARGICODETTE gigante che si gira a testa in giu'.
-- "TAC TAC!": il robot lo scuote e piove una grandinata di codette colorate (il cerchio avvisa). Poi il tappo
-- salta, "POP!", e tutto il barattolo si svuota in un mucchio di codette ghiacciate: "TROPPE CODETTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 190)
	local MINT = Color3.fromRGB(150, 235, 200)
	local SCAN = Color3.fromRGB(120, 230, 255)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local GLASS = Color3.fromRGB(230, 245, 255)
	local RAIN = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 210, 60), Color3.fromRGB(90, 200, 255), Color3.fromRGB(140, 230, 110), Color3.fromRGB(200, 120, 255) }

	local function decorate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c = G.fxColor(item.fx, MINT)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(4, 2.6, 2.6), color = GLASS, mat = "Glass", transp = 0.45, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.9, 2.9), color = item.colors[3] or STEEL, mat = "Metal", life = L })
		local bits = {}
		for i = 1, 5 do
			bits[i] = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = RAIN[i], life = L })
		end
		local st = { pos = G.pos(u) + UP * 5, tilt = 0, shake = 0, capOn = true }
		S.loop(function(dt, t)
			if not jar.Parent then
				return false
			end
			local F = CFrame.new(st.pos + Vector3.new(math.sin(t * 45) * st.shake, 0, 0)) * CFrame.Angles(0, 0, st.tilt)
			jar.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
			if st.capOn then
				cap.CFrame = F * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			for i = 1, 5 do
				if bits[i].Parent then
					bits[i].CFrame = F * CFrame.new(math.cos(i * 1.3) * 0.6, -1.1 + (i % 3) * 0.6, math.sin(i * 1.3) * 0.6) * CFrame.Angles(t * 3 + i, i, 0)
				end
			end
			return true
		end, L)
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a))
			st.tilt = math.pi * a
		end)
		S.show("beamto", u, { c = SCAN, from = G.pos(u) + UP * 2, dur = 0.5 })
		S.say(u.model or G.pos(u), "BIP! MANCANO LE CODETTE!", SCAN, 0.9)
		S.seq({
			{ 0.45, function()
				S.warn(P, 3.5, 0.7, c)
			end },
			{ 0.55, function()
				st.shake = 0.35
				S.show("label", P + UP * 12, { tx = "TAC TAC!", c = STEEL, size = 0.9 })
			end },
			{ 1.15, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("glyphs", P + UP * 6, { tx = "I", c = c1, c2 = MINT, n = 20, r = 3, dur = 0.8, mode = "rain" })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
				S.warn(P, 4.2, 0.65, c)
				S.say(st.pos + UP * 3, "ANCORA UN PO'...", c1, 0.6)
			end },
			{ 1.8, function()
				if not (u.alive and w.item == item) then
					return
				end
				st.shake = 0
				st.capOn = false
				local cp = cap.Position
				S.fly(cap, cp, cp + Vector3.new(4, 3, 2), 0.5, 3, function()
					S.fade(cap, 0.3)
				end, 2)
				S.show("label", P + UP * 11, { tx = "POP!", c = STEEL, size = 1 })
				local heap = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c1, mat = "Pebble", life = 1.4, cf = CFrame.new(P) })
				S.anim(0.25, function(a)
					if heap.Parent then
						local d = 1 + 7.5 * S.ease.out(a)
						heap.Size = Vector3.new(d, d, d)
						heap.CFrame = CFrame.new(P - UP * d * 0.2)
					end
				end, function()
					S.fade(heap, 0.9)
				end)
				S.show("props", P + UP * 2, { mode = "cube", c = RAIN[1], c2 = RAIN[3], n = 10, size = 0.4 })
				S.show("label", P + UP * 7, { tx = "TROPPE CODETTE!", c = c, size = 1.2 })
				local _, list = S.hit(u, P, 4.2, 8 * k, { knock = 12, up = 10, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "freeze", 1, 1, u)
				end
			end },
			{ 2.5, function()
				S.fade(jar, 0.4)
				for i = 1, 5 do
					S.fade(bits[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			decorate(ps, item, w)
		end,
	}
end
