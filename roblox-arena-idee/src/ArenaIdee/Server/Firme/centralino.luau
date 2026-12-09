-- CENTRALINO (stella T, aura): resti in attesa... e i nemici attorno restano in attesa con te, come sempre.
-- In piu' accanto a te si alza un vecchio CENTRALINO di legno con le prese d'ottone: "CENTRALINO, RESTI
-- IN LINEA...". Tre cordoni di stoffa partono dalle prese e volano fino al nemico, e ogni spinotto si
-- infila in una presa che spunta per terra accanto a lui: "TAC! TAC! TAC!" (il cerchio e' l'avviso). Poi
-- "GLIELO PASSO!": i cordoni si tendono e lo strattonano verso di te, e "TUUU... TUUU...": linea caduta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 75, 40)
	local BRASS = Color3.fromRGB(210, 170, 70)
	local CORD = Color3.fromRGB(60, 50, 45)
	local SEG = 5

	local function bez(a, b, cc, t)
		local m1 = a:Lerp(cc, t)
		local m2 = cc:Lerp(b, t)
		return m1:Lerp(m2, t)
	end

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, BRASS)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local B = O + sd * 4.5
		local panel = S.part({ size = Vector3.new(5, 4, 0.7), color = cW, mat = "Wood", life = L, cf = S.face(B + UP * 3, d) })
		local jacks, socks, plugs, cords = {}, {}, {}, {}
		local st = { s = { 0, 0, 0 }, sag = 2.5, pull = 0 }
		local ends = {}
		for i = 1, 3 do
			jacks[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.7, 0.7), color = BRASS, mat = "Metal", life = L, cf = S.face(B + UP * 3 + sd * ((i - 2) * 1.4), d) * CFrame.new(0, 0, -0.4) * CFrame.Angles(0, math.pi / 2, 0) })
			local a = (i - 2) * 1.1
			ends[i] = P - d * 2.4 * math.cos(a) + sd * 2.4 * math.sin(a)
			socks[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = BRASS, mat = "Metal", transp = 1, life = L, cf = CFrame.new(ends[i] + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
			plugs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = BRASS, mat = "Metal", life = L })
			cords[i] = {}
			for j = 1, SEG do
				cords[i][j] = S.part({ size = Vector3.new(0.25, 0.25, 0.3), color = CORD, mat = "Fabric", life = L })
			end
		end
		S.loop(function()
			if not panel.Parent then
				return false
			end
			for i = 1, 3 do
				local A = jacks[i].Position
				local E = ends[i] + UP * 0.6 + (A - ends[i]) * 0.25 * st.pull
				local cc = (A + E) / 2 + UP * st.sag
				local s = math.max(0.02, st.s[i])
				local prev = A
				for j = 1, SEG do
					local p = bez(A, E, cc, s * j / SEG)
					local l = (p - prev).Magnitude
					local sg = cords[i][j]
					if l < 0.05 then
						sg.CFrame = CFrame.new(p)
					else
						sg.Size = Vector3.new(0.25, 0.25, l + 0.1)
						sg.CFrame = CFrame.lookAt((p + prev) / 2, p)
					end
					prev = p
				end
				plugs[i].CFrame = CFrame.new(prev)
			end
			return u.alive
		end, L)
		S.say(panel, "CENTRALINO, RESTI IN LINEA...", BRASS, 0.9)
		S.warn(P, 4, 1.1, c)
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.25, function()
				if not u.alive then
					return
				end
				socks[i].Transparency = 0
				S.anim(0.4, function(a)
					st.s[i] = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", ends[i] + UP * 3, { tx = "TAC!", c = BRASS, size = 0.7 })
					S.hit(u, ends[i], 2.8, 2 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = bag })
				end)
			end, "centralino cordone")
		end
		S.seq({
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.say(panel, "GLIELO PASSO!", BRASS, 0.6)
				S.warn(P, 4.2, 0.6, c)
				S.anim(0.5, function(a)
					st.sag = 2.5 * (1 - a)
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.pull = a
				end)
				S.hit(u, P + d * 3, 6, 7 * k, { knock = 35, fx = item.fx, bag = bag })
				if e.alive then
					S.status(e, "confuse", 1.5)
				end
				S.show("label", P + UP * 6, { tx = "DRIIIN!", c = BRASS, size = 1.2 })
			end },
			{ 2.4, function()
				S.say(panel, "TUUU... TUUU...", BRASS, 0.7)
				S.anim(0.4, function(a)
					for i = 1, 3 do
						st.s[i] = 1 - a
					end
				end)
			end },
			{ 2.9, function()
				S.fade(panel, 0.3)
				for i = 1, 3 do
					S.fade(jacks[i], 0.3)
					S.fade(socks[i], 0.3)
					S.fade(plugs[i], 0.3)
					for j = 1, SEG do
						S.fade(cords[i][j], 0.3)
					end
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
			end, "centralino")
		end,
	}
end
