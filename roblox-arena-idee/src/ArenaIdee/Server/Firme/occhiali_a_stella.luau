-- OCCHIALI A STELLA (stella R, shoot): le due stelline sparate a ogni sguardo restano. Al primo colpo e poi
-- ogni cinque, un paio di OCCHIALI A STELLA giganti vola sopra il nemico e scende piatto a terra come uno
-- STAMPINO per biscotti: "STAMPO!". Il contorno della stella in cui e' finito lui si accende (e' l'avviso),
-- "CRIC CRAC!", e quel pezzo di pavimento a forma di stella viene ritagliato... poi salta su e si ribalta
-- come una frittella, "HOPLA'!", portandolo in aria. Ricade a faccia in giu': "TUNF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local NEON = Color3.fromRGB(250, 250, 90)
	local DIRT = Color3.fromRGB(150, 120, 90)
	local RO, RI = 4.2, 1.8

	local function starPts(i)
		local ang = i * math.pi / 5
		local r = (i % 2 == 0) and RO or RI
		return math.cos(ang) * r, math.sin(ang) * r
	end

	local function stamp(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.starT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or GOLD
		local c2 = item.colors[2] or NEON
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		-- due contorni a stella (10 lati l'uno) + il ponticello: la lente A e' attorno al nemico
		local centers = { P, P + side * 9.4 }
		local edges = {}
		for s = 1, 2 do
			for i = 0, 9 do
				local x1, z1 = starPts(i)
				local x2, z2 = starPts(i + 1)
				local a = side * x1 + d * z1
				local b = side * x2 + d * z2
				edges[#edges + 1] = { s = s, a = a, b = b, p = S.part({ size = Vector3.new(0.35, 0.35, (b - a).Magnitude + 0.2), color = c1, mat = "Metal", life = L }) }
			end
		end
		local bridge = S.part({ size = Vector3.new(0.4, 0.4, 1.4), color = c1, mat = "Metal", life = L })
		-- il biscotto di pavimento a stella sotto il nemico
		local core = S.part({ shape = "Cylinder", size = Vector3.new(0.7, RI * 2.2, RI * 2.2), color = DIRT, mat = "Ground", life = L, transp = 1 })
		local tips = {}
		for i = 1, 5 do
			tips[i] = S.part({ size = Vector3.new(1.5, 0.7, RO - RI + 0.6), color = DIRT, mat = "Ground", life = L, transp = 1 })
		end
		local st = { y = 12, h = 0, flip = 0, slab = false }
		S.loop(function(dt, t)
			if not bridge.Parent then
				return false
			end
			for i = 1, #edges do
				local ed = edges[i]
				local C = centers[ed.s] + UP * (st.y + 0.2)
				ed.p.CFrame = CFrame.lookAt(C + (ed.a + ed.b) / 2, C + ed.b)
			end
			local by = P + side * 4.7 + UP * (st.y + 0.6)
			bridge.CFrame = CFrame.lookAt(by, by + side)
			if st.slab then
				local base = CFrame.new(P + UP * (0.35 + st.h)) * CFrame.fromAxisAngle(side, st.flip)
				core.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 5 do
					local ang = (i - 1) * 2 * math.pi / 5
					local dirv = side * math.cos(ang) + d * math.sin(ang)
					local loc = dirv * (RI + (RO - RI) / 2 - 0.1)
					tips[i].CFrame = base * CFrame.lookAt(loc, loc + dirv)
				end
			end
			return true
		end, L)
		S.say(P + UP * 13, "STAMPO!", c1, 0.6)
		S.anim(0.45, function(a)
			st.y = 12 * (1 - S.ease.out(a))
		end, function()
			S.shake(P, 0.3)
			for i = 1, 10 do
				edges[i].p.Material = Enum.Material.Neon
				edges[i].p.Color = c2
			end
		end)
		S.warn(P, RO, 1.55, c)
		S.seq({
			{ 0.85, function()
				S.say(P + UP * 6, "CRIC CRAC!", c2, 0.5)
				st.slab = true
				core.Transparency = 0
				for i = 1, 5 do
					tips[i].Transparency = 0
				end
				S.fx("crater", { pos = P, r = RO })
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "HOPLA'!", c = c1, size = 1.2 })
				S.hit(u, P, RO, 7 * k, { knock = 4, up = 36, fx = item.fx, bag = bag })
				S.warn(P, RO, 0.85, c)
				S.anim(0.8, function(a)
					st.h = 7 * math.sin(a * math.pi)
					st.flip = math.pi * S.ease.inOut(a)
				end)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TUNF!", c = c2, size = 1.1 })
				S.fx("thud", { pos = P, r = RO })
				S.hit(u, P, RO, 4 * k, { knock = 12, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				for i = 1, #edges do
					S.fade(edges[i].p, 0.3)
				end
				S.fade(bridge, 0.3)
				S.fade(core, 0.3)
				for i = 1, 5 do
					S.fade(tips[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.starT or 0) then
				return
			end
			G.after(0.1, function()
				stamp(ps, item, w)
			end, "occhiali_a_stella")
		end,
	}
end
