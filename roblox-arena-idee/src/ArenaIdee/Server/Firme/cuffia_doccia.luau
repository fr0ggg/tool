-- CUFFIA DA DOCCIA (stella N, shield): la bolla di plastica impermeabile che ti protegge resta. In piu'
-- davanti a te spuntano due paletti e in mezzo una cuffia gigante tesa per l'elastico, con dentro una
-- SAPONETTA rosa: "STIRA... STIRA..." l'elastico si allunga all'indietro (cerchio sul nemico), poi
-- "SBOING!" la saponetta parte ad arco e gli piomba addosso. Ma e' insaponata: gli scivola via e
-- rimbalza altre due volte, "SLIP!" "SLIP!", ognuna col suo cerchietto, prima di sciogliersi in bolle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POST = Color3.fromRGB(230, 230, 235)
	local SOAP = Color3.fromRGB(255, 150, 190)

	local function sling(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(150, 210, 255)
		local cB = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local c = G.fxColor(item.fx, cA)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = O + d * 3.5
		local L = 3.3
		local posts, bands = {}, {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = POST, life = L, cf = CFrame.new(F + side * 2.2 * s + UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
			bands[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cB, life = L })
		end
		local cap = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.4, 2.6), color = cA, mat = "Fabric", life = L })
		local soap = S.part({ size = Vector3.new(1.6, 0.8, 1.1), color = SOAP, life = L })
		local st = { pull = 0, free = false }
		S.loop(function(dt, t)
			if not cap.Parent then
				return false
			end
			local C = F + UP * 3.6 - d * 3.5 * st.pull + Vector3.new(0, math.sin(t * 50) * 0.05 * st.pull, 0)
			cap.CFrame = CFrame.lookAt(C, C + d) * CFrame.Angles(math.pi / 2, 0, 0)
			if not st.free then
				soap.CFrame = CFrame.lookAt(C + d * 0.3, C + d + d * 0.3)
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local top = F + side * 2.2 * s + UP * 3.8
				local edge = C + side * 1.1 * s
				bands[i].Size = Vector3.new(0.25, 0.25, (edge - top).Magnitude)
				bands[i].CFrame = CFrame.lookAt((top + edge) / 2, edge)
			end
			return true
		end, L)
		-- STIRA... l'elastico si tende (avviso sul nemico)
		S.say(cap, "STIRA... STIRA...", cA, 0.9)
		S.show("meter", F + UP * 6, { tx = "ELASTICO", c = cA, dur = 0.8 })
		S.warn(P, 3.5, 1.15, c)
		S.anim(0.85, function(a)
			st.pull = S.ease.out(a)
		end)
		G.after(0.85, function()
			if not u.alive then
				return
			end
			st.free = true
			S.show("label", F + UP * 6, { tx = "SBOING!", c = cA, size = 1.1 })
			S.anim(0.15, function(a)
				st.pull = 1 - a * 1.3
			end, function()
				S.anim(0.4, function(a)
					st.pull = -0.3 * (1 - a) * math.cos(a * 12)
				end)
			end)
			S.fly(soap, soap.Position, P + UP * 0.6, 0.3, 4, nil, 2)
		end, "cuffia lancio")
		-- tre tocchi: il primo forte, poi due rimbalzi insaponati
		local spots = { P, S.ground(P + d * 2.5 + side * 1.5), S.ground(P + d * 1.5 - side * 2) }
		local times = { 1.15, 1.75, 2.35 }
		for i = 2, 3 do
			G.after(times[i] - 0.65, function()
				S.warn(spots[i], 3, 0.65, SOAP)
			end, "cuffia avviso")
		end
		for i = 1, 3 do
			G.after(times[i], function()
				if not u.alive then
					return
				end
				local p = spots[i]
				if i == 1 then
					S.show("label", p + UP * 5, { tx = "PATAPLOF!", c = SOAP, size = 1.2 })
					S.fx("pop", { c = cB, pos = p + UP, r = 3.5 })
					S.hit(u, p, 3.5, 7 * k, { knock = 20, up = 6, fx = item.fx, bag = bag })
				else
					S.show("label", p + UP * 4, { tx = "SLIP!", c = SOAP, size = 0.9 })
					S.show("props", p + UP, { mode = "ball", c = cB, c2 = cA, n = 6, size = 0.35 })
					S.hit(u, p, 3, 3 * k, { knock = 14, slow = 1, fx = item.fx, bag = bag })
				end
				if i < 3 then
					S.fly(soap, p + UP * 0.6, spots[i + 1] + UP * 0.6, 0.55, 3, nil, 1)
				else
					S.fx("pop", { c = SOAP, pos = p + UP, r = 2 })
					S.remove(soap)
					S.fade(cap, 0.4)
					S.fade(posts[1], 0.4)
					S.fade(posts[2], 0.4)
					S.fade(bands[1], 0.4)
					S.fade(bands[2], 0.4)
				end
			end, "cuffia rimbalzo")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				sling(ps, item)
			end, "cuffia doccia")
		end,
	}
end
