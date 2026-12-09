-- LIMA (stella T, melee): le quattro grattatine a ogni passata restano. Al primo colpo e poi ogni tre,
-- accanto al nemico cade un TONDINO DI FERRO e una lima gigante ci passa sopra tre volte, "GRAT! GRAT!
-- GRAT!": a ogni passata si alza una nuvoletta di LIMATURA scura. I granellini non ricadono: si mettono
-- ad archi attorno al nemico come i disegni di una calamita (il cerchio e' l'avviso), poi "CLIC!" gli
-- saltano tutti addosso e lo incollano. Per finire la lima gli da' una spolverata di piatto: "SPOLVERATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(110, 115, 125)
	local GRIP = Color3.fromRGB(200, 50, 45)
	local DUST = Color3.fromRGB(55, 55, 60)
	local NF = 12

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.limaT = G.now() + 3
		print("DBG go")
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cG = item.colors[2] or GRIP
		local c = G.fxColor(item.fx, Color3.fromRGB(160, 170, 190))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 4.5 + UP * 1.5
		local L = 2.9
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.6, 0.6), color = Color3.fromRGB(150, 90, 60), mat = "Metal", life = L })
		bar.CFrame = CFrame.lookAt(B, B + d) * CFrame.Angles(0, math.pi / 2, 0)
		local file = S.part({ size = Vector3.new(1.2, 0.3, 6), color = cS, mat = "DiamondPlate", life = L })
		local grip = S.part({ size = Vector3.new(0.8, 0.8, 2.2), color = cG, life = L })
		local function place(cf)
			file.CFrame = cf
			grip.CFrame = cf * CFrame.new(0, 0, 4)
		end
		place(CFrame.lookAt(B + UP * 0.45, B + UP * 0.45 + d))
		-- dove andranno i granellini: quattro archi a petalo attorno al nemico
		local spots = {}
		for j = 1, 4 do
			for m = -1, 1 do
				local an = j * math.pi / 2 + m * 0.35
				local r = (m == 0) and 3.6 or 2.6
				spots[#spots + 1] = P + UP * 1.5 + (side * math.cos(an) + d * math.sin(an)) * r
			end
		end
		local grains = {}
		S.say(B + UP * 3, "GRAT! GRAT! GRAT!", cS, 0.9)
		S.anim(0.9, function(a)
			local off = 2.2 * math.sin(a * math.pi * 6)
			local p = B + UP * 0.45 + d * off
			place(CFrame.lookAt(p, p + d))
		end)
		for s = 1, 3 do
			G.after(0.3 * s - 0.15, function()
				S.show("smoke", B + UP, { c = DUST, c2 = cS, n = 4, r = 1.5 })
				for i = (s - 1) * 4 + 1, s * 4 do
					local g = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = DUST, mat = "Metal", life = L })
					grains[i] = g
					S.fly(g, B + UP * 0.5, spots[i], 0.35, 2)
				end
			end, "lima grat")
		end
		S.seq({
			{ 0.6, function()
				S.warn(P, 3.2, 0.85, c)
			end },
			{ 1.45, function()
				print("DBG t145", u.alive, w.item == item)
				if not (u.alive and w.item == item) then
					return
				end
				for i = 1, NF do
					local g = grains[i]
					if g and g.Parent then
						S.fly(g, g.Position, P + UP * (1 + (i % 3)), 0.12, 0)
						S.remove(g, 0.9)
					end
				end
				S.show("label", P + UP * 5, { tx = "CLIC!", c = cS, size = 1 })
				local _, list = S.hit(u, P, 3.2, 5 * k, { knock = 0, slow = 1.5, bag = bag })
				print("DBG clic", _, k)
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1, 1, u)
				end
			end },
			{ 1.55, function()
				local p = P + side * 4 + UP * 2
				place(CFrame.lookAt(p, p + d))
				S.warn(P, 3.6, 0.65, c)
			end },
			{ 2.2, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.anim(0.2, function(a)
					local p = P + side * (4 - 8 * a) + UP * 2
					place(CFrame.lookAt(p, p + d))
				end)
				S.show("label", P + UP * 6, { tx = "SPOLVERATA!", c = cG, size = 1.2 })
				S.show("smoke", P + UP, { c = DUST, c2 = cS, n = 8, r = 3 })
				print("DBG spol", S.hit(u, P, 3.6, 6 * k, { knock = 22, fx = item.fx, bag = bag }))
			end },
			{ 2.55, function()
				S.fade(file, 0.25)
				S.fade(grip, 0.25)
				S.fade(bar, 0.25)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.limaT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
