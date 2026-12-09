-- BARISTA (stella R, buff): l'espresso al volo che ti fa andare a mille resta. In piu' sotto il nemico si
-- allarga una TAZZA gigante piena di schiuma (il bordo e il cerchio sono l'avviso), e dall'alto la lattiera
-- del barista versa un filo di latte che gli disegna attorno un CUORE perfetto: "LATTE ART!". Quando il cuore
-- si chiude la schiuma si gonfia in una nuvola soffice, "FRRRSH!", che lo fa rimbalzare in aria; poi il
-- barista ci spolvera sopra il cacao: "CON AMORE!", e chi ci resta sotto si muove piano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CUP = Color3.fromRGB(245, 245, 240)
	local COFFEE = Color3.fromRGB(150, 95, 55)
	local FOAM = Color3.fromRGB(250, 235, 210)
	local STEEL = Color3.fromRGB(205, 210, 220)
	local ND = 12

	-- punto del cuore (t da 0 a 1), nel piano (fianco, avanti), raggio circa 3.5
	local function heart(t)
		local a = t * math.pi * 2
		local x = 16 * math.sin(a) ^ 3
		local y = 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)
		return x * 0.2, y * 0.2 + 0.6
	end

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or COFFEE
		local c = G.fxColor(item.fx, FOAM)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1, 1), color = CUP, life = L, cf = CFrame.new(P + UP * 0.3) * flat })
		local milk = S.part({ shape = "Cylinder", size = Vector3.new(0.72, 1, 1), color = cC, life = L, cf = CFrame.new(P + UP * 0.32) * flat })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = CUP, life = L, cf = CFrame.lookAt(P + side * 6.4 + UP * 0.4, P + side * 8) })
		local jug = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.8, 1.8), color = STEEL, mat = "Metal", life = L })
		local stream = S.part({ size = Vector3.new(0.3, 1, 0.3), color = FOAM, life = L, transp = 1 })
		S.anim(0.35, function(a)
			local r = 11 * S.ease.back(a)
			rim.Size = Vector3.new(0.7, r, r)
			milk.Size = Vector3.new(0.72, r - 1, r - 1)
		end)
		S.say(P + UP * 6, "LATTE ART!", cC, 0.8)
		S.warn(P, 4.5, 1.3, c)
		local dots = {}
		local jy = P + UP * 6
		S.anim(1.2, function(a)
			local want = math.floor(a * ND)
			local x, y = heart(a)
			local spot = P + side * x + d * y + UP * 0.75
			jug.CFrame = CFrame.new(Vector3.new(spot.X, jy.Y, spot.Z)) * CFrame.Angles(0.4, 0, math.pi / 2)
			stream.Transparency = 0.1
			stream.Size = Vector3.new(0.3, jy.Y - spot.Y - 1, 0.3)
			stream.CFrame = CFrame.new((spot + Vector3.new(spot.X, jy.Y - 1, spot.Z)) / 2)
			while #dots < want do
				local i = #dots + 1
				local x2, y2 = heart(i / ND)
				dots[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.4, 1.1), color = FOAM, life = L - 0.4, cf = CFrame.new(P + side * x2 + d * y2 + UP * 0.75) })
			end
		end, function()
			stream.Transparency = 1
		end)
		S.seq({
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRRRSH!", c = FOAM, size = 1.3 })
				local puff = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = FOAM, transp = 0.2, life = 0.9, cf = CFrame.new(P + UP) })
				S.anim(0.35, function(a)
					local r = 2 + 7 * S.ease.out(a)
					puff.Size = Vector3.new(r, r * 0.6, r)
				end, function()
					S.fade(puff, 0.4)
				end)
				S.hit(u, P, 4.5, 7 * k, { knock = 5, up = 28, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				S.warn(P, 4.5, 0.6, cC)
				S.fly(jug, jug.Position, P + UP * 7, 0.3, 1)
				S.say(P + UP * 7, "UN PIZZICO DI CACAO...", cC, 0.6)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("smoke", P + UP * 4, { c = cC, n = 8 })
				S.show("label", P + UP * 6, { tx = "CON AMORE!", c = Color3.fromRGB(255, 120, 150), size = 1.1 })
				S.hit(u, P, 4.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				for _, p in ipairs({ rim, milk, handle, jug, stream }) do
					S.fade(p, 0.4)
				end
				for i = 1, #dots do
					S.fade(dots[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "barista")
		end,
	}
end
