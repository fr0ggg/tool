-- MALTEMPO (stella P, aura): il tempaccio che ti porti dietro resta. In piu' accanto al nemico spunta la
-- CASETTA DEL METEO di legno, quella coi due omini sul binario: esce l'omino col sole, "BEL TEMPO!"... no,
-- gira ed esce quello con l'ombrello, "MALTEMPO!". Non si decide e gira sempre piu' veloce, "DECIDITI!",
-- schizzando gocce (il cerchio e' l'avviso). Alla fine vince l'ombrello: la nuvoletta sopra il tetto vola
-- sul nemico e gli rovescia addosso tutta la pioggia in un colpo: "SCROOOSCIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local SUN = Color3.fromRGB(255, 210, 60)
	local RAIN = Color3.fromRGB(70, 120, 200)
	local GREY = Color3.fromRGB(90, 95, 110)

	local function house(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root and S.enemy(u, 45)) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or GREY
		local cW = item.colors[2] or RAIN
		local c = G.fxColor(item.fx, cW)
		local L = 3.8
		local e = S.enemy(u, 45)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = P + side * 5
		local f = G.flatDir(H, G.pos(u))
		if f.Magnitude < 0.1 then
			f = -d
		end
		local body = S.part({ size = Vector3.new(3.2, 3, 2.4), color = WOOD, mat = "Wood", life = L })
		local roofA = S.part({ size = Vector3.new(3.8, 0.3, 2.2), color = Color3.fromRGB(170, 60, 50), mat = "Wood", life = L })
		local roofB = S.part({ size = Vector3.new(3.8, 0.3, 2.2), color = Color3.fromRGB(170, 60, 50), mat = "Wood", life = L })
		local figs = {}
		local cols = { SUN, cW }
		for i = 1, 2 do
			figs[i] = {
				S.part({ shape = "Cylinder", size = Vector3.new(1.3, 0.8, 0.8), color = cols[i], life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(245, 205, 170), life = L }),
				S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = cols[i], neon = i == 1, life = L }),
			}
		end
		local cloud = {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.8, 2.2), color = cD, life = L })
		end
		-- rise = quanto e' uscita da terra, rot = giro del binario, cl = nuvola (0 sul tetto, 1 sul nemico)
		local st = { rise = 0, rot = 0, cl = 0, big = 1 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local base = CFrame.lookAt(H + UP * (-4 + 4 * st.rise), H + UP * (-4 + 4 * st.rise) + f)
			body.CFrame = base * CFrame.new(0, 1.5, 0)
			roofA.CFrame = base * CFrame.new(-0.95, 3.4, 0) * CFrame.Angles(0, 0, 0.6)
			roofB.CFrame = base * CFrame.new(0.95, 3.4, 0) * CFrame.Angles(0, 0, -0.6)
			for i = 1, 2 do
				local fc = base * CFrame.Angles(0, st.rot + (i - 1) * math.pi, 0) * CFrame.new(0, 0, -1.8)
				figs[i][1].CFrame = fc * CFrame.new(0, 0.65, 0) * CFrame.Angles(0, 0, math.pi / 2)
				figs[i][2].CFrame = fc * CFrame.new(0, 1.65, 0)
				figs[i][3].CFrame = fc * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local top = (H + UP * 6.5):Lerp(P + UP * 8, st.cl)
			for i = 1, 3 do
				cloud[i].CFrame = CFrame.new(top + side * ((i - 2) * 1.4 * st.big) + UP * math.sin(t * 3 + i) * 0.2)
				cloud[i].Size = Vector3.new(2.2, 1.8, 2.2) * st.big
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		local function turn(at, word, col, dur)
			G.after(at, function()
				if not u.alive then
					return
				end
				local r0 = st.rot
				S.anim(dur, function(a)
					st.rot = r0 + math.pi * a
				end)
				S.say(H + UP * 6, word, col, 0.5)
			end, "maltempo giro")
		end
		G.after(0.3, function()
			S.say(H + UP * 6, "BEL TEMPO!", SUN, 0.5)
		end, "maltempo sole")
		turn(0.55, "MALTEMPO!", cW, 0.2)
		turn(0.8, "BEL...", SUN, 0.12)
		turn(0.95, "MAL...", cW, 0.1)
		G.after(0.8, function()
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.warn(P, 4.5, 0.65, c)
			S.show("label", H + UP * 8, { tx = "DECIDITI!", c = SUN, size = 1 })
			local r0 = st.rot
			S.anim(0.65, function(a)
				st.rot = r0 + a * a * 9
			end)
		end, "maltempo decidi")
		G.after(1.5, function()
			if not u.alive then
				return
			end
			S.show("props", H + UP * 2, { mode = "ball", c = cW, c2 = Color3.fromRGB(200, 230, 255), n = 10, size = 0.4 })
			S.hit(u, P, 4.5, 4 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = bag })
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.anim(0.45, function(a)
				st.cl = S.ease.inOut(a)
				st.big = 1 + a * 0.8
			end)
			S.warn(P, 4, 0.65, c)
		end, "maltempo schizzi")
		G.after(2.15, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "SCROOOSCIO!", c = cW, size = 1.4 })
			S.part({ shape = "Cylinder", size = Vector3.new(8, 4.5, 4.5), cf = CFrame.new(P + UP * 4) * CFrame.Angles(0, 0, math.pi / 2), color = cW, transp = 0.45, life = 0.5 })
			S.fx("geyser", { c = cW, pos = P, r = 4 })
			S.hit(u, P, 4, 9 * k, { knock = 12, slow = 2, fx = item.fx, bag = bag })
			S.say(figs[2][2], "TE L'AVEVO DETTO.", cW, 0.8)
		end, "maltempo scroscio")
		G.after(2.8, function()
			for i = 1, 3 do
				S.fade(cloud[i], 0.4)
			end
			S.anim(0.4, function(a)
				st.rise = 1 - a
			end)
		end, "maltempo via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- breve attesa: il bersaglio si sceglie dopo l'entrata
			G.after(0.2, function()
				house(ps, item)
			end, "maltempo")
		end,
	}
end
