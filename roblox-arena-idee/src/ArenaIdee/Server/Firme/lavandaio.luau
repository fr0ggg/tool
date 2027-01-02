-- LAVANDAIO (stella K, buff): il lavaggio che toglie le macchie a te e ai compagni resta. In piu' sotto il
-- nemico spunta una TINOZZA di legno piena d'acqua e sapone (il cerchio e' l'avviso), con dentro l'asse da
-- lavare a righe: "BUCATO A MANO!". L'asse strofina avanti e indietro, "SCRUB! SCRUB!", e lo rallenta fra le
-- bolle. Poi "RISCIACQUO!": dalla tinozza sale uno zampillo d'acqua che lo lancia in aria. "PULITO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local WATER = Color3.fromRGB(150, 210, 245)
	local SOAP = Color3.fromRGB(250, 250, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function laundry(ps, item)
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
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 4
		local L = 3
		local tub = S.part({ shape = "Cylinder", size = Vector3.new(2, 2 * R, 2 * R), color = WOOD, mat = "Wood", life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2 * R - 0.6, 2 * R - 0.6), color = cW, transp = 0.3, life = L })
		local board = S.part({ size = Vector3.new(3.4, 4, 0.3), color = Color3.fromRGB(200, 170, 120), mat = "Wood", life = L })
		local ribs = {}
		for i = 1, 4 do
			ribs[i] = S.part({ size = Vector3.new(3, 0.25, 0.25), color = Color3.fromRGB(170, 170, 175), mat = "Metal", life = L })
		end
		local foam = {}
		for i = 1, 5 do
			foam[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SOAP, transp = 0.2, life = L })
		end
		local st = { y = -2.5, rub = 0, up = 0 }
		local cf0 = S.face(P, d)
		S.loop(function(dt, t)
			if not tub.Parent then
				return false
			end
			local b = cf0 * CFrame.new(0, st.y, 0)
			tub.CFrame = b * CFrame.new(0, 1, 0) * VERT
			water.CFrame = b * CFrame.new(0, 2 + st.up, 0) * VERT
			local bc = b * CFrame.new(st.rub * 1.6, 2.6, -1.2) * CFrame.Angles(-0.25, 0, 0)
			board.CFrame = bc
			for i = 1, 4 do
				ribs[i].CFrame = bc * CFrame.new(0, -1 + (i - 1) * 0.65, 0.2)
			end
			for i = 1, 5 do
				local a = i * 1.26 + t * 1.5
				foam[i].CFrame = b * CFrame.new(math.cos(a) * 2.6, 2.3 + math.abs(math.sin(t * 3 + i)) * 0.6, math.sin(a) * 2.6)
			end
			return t < L - 0.05
		end, L)
		S.anim(0.3, function(a)
			st.y = -2.5 + 2.5 * S.ease.back(a)
		end)
		S.warn(P, R, 1, c)
		S.say(board, "BUCATO A MANO!", c, 0.8)
		local function scrub(dir)
			S.anim(0.25, function(a)
				st.rub = dir * (2 * a - 1)
			end)
		end
		S.seq({
			{ 0.5, function()
				scrub(1)
			end },
			{ 0.8, function()
				scrub(-1)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCRUB! SCRUB!", c = cW, size = 1 })
				S.show("props", P + UP * 2, { mode = "ball", c = SOAP, c2 = cW, n = 8, size = 0.5 })
				S.hit(u, P, R, 4 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
				scrub(1)
			end },
			{ 1.3, function()
				scrub(-1)
				P = S.ground(G.pos(e))
				S.say(board, "RISCIACQUO!", c, 0.7)
				S.warn(P, R, 0.75, c)
				S.anim(0.7, function(a)
					st.up = math.sin(a * math.pi * 6) * 0.3
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.fx("geyser", { c = cW, pos = P, r = R })
				S.show("label", P + UP * 8, { tx = "SPLAAASH!", c = cW, size = 1.3 })
				S.hit(u, P, R, 8 * k, { knock = 8, up = 24, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				S.show("sparkle", P + UP * 4, { c = SOAP, n = 10 })
				S.say(P + UP * 6, "PULITO!", SOAP, 0.6)
				S.anim(0.5, function(a)
					st.y = -3 * a
				end)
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
				laundry(ps, item)
			end, "lavandaio")
		end,
	}
end
