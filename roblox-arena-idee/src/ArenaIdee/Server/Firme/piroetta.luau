-- PIROETTA (stella R, melee): la giravolta normale che solleva chi ti sta attorno resta. Al primo colpo e poi
-- ogni tre, sopra il nemico si stacca un enorme SEME D'ACERO rosa che ti ha visto e vuole fare come te:
-- "ANCH'IO!". Scende girando a elica in una spirale lenta, "FRRRR...", e quando tocca terra la sua ala
-- continua a girare e spazza tutto attorno (il cerchio avvisa). Poi dal seme spunta un ALBERELLO che apre
-- le due foglioline di scatto e fa volare il nemico: "UN ALBERELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local LILAC = Color3.fromRGB(200, 160, 240)
	local LEAF = Color3.fromRGB(110, 200, 90)

	local function seed(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.piT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local pod = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.1), color = cP, life = L })
		local wing = S.part({ size = Vector3.new(4.6, 0.12, 1.5), color = cL, transp = 0.15, mat = "Fabric", life = L })
		local st = { pos = P + UP * 14, spin = 0, rate = 9, tilt = 0.35 }
		S.loop(function(dt, t)
			if not (pod.Parent and u.alive) then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			pod.CFrame = cf
			wing.CFrame = cf * CFrame.Angles(0, 0, st.tilt) * CFrame.new(2.6, 0, 0)
			return true
		end, L)
		S.say(st.pos + UP * 2, "ANCH'IO!", cP, 0.6)
		S.warn(P, 4, 1.1, c)
		-- la spirale: gira attorno al nemico stringendo e scendendo
		S.anim(1.1, function(a)
			local an = a * math.pi * 3
			local r = 3 * (1 - a)
			st.pos = P + Vector3.new(math.cos(an) * r, 0, math.sin(an) * r) + UP * (14 - 12.8 * a)
		end)
		G.after(0.45, function()
			S.say(P + UP * 9, "FRRRR...", cL, 0.6)
		end, "piroetta frrr")
		G.after(1.1, function()
			if not u.alive then
				return
			end
			-- tocca terra: l'ala spazza attorno a lui
			st.tilt = 0
			st.rate = 22
			S.show("label", P + UP * 6, { tx = "TOC!", c = cP, size = 1 })
			S.show("ring", P + UP * 0.5, { c = cL, r = 4.5 })
			S.fx("swing", { c = cL, pos = P + UP, r = 4.5 })
			S.hit(u, P, 4.5, 6 * k, { knock = 10, slow = 0.8, fx = item.fx, bag = bag })
			S.anim(0.5, function(a)
				st.rate = 22 * (1 - a)
			end)
			S.warn(P, 3.2, 0.7, c)
		end, "piroetta atterra")
		G.after(1.6, function()
			if not (u.alive and pod.Parent) then
				return
			end
			-- spunta l'alberello dal seme
			local base = st.pos
			local stem = S.part({ size = Vector3.new(0.35, 0.2, 0.35), color = LEAF, life = 1.3 })
			local lf = {}
			for j = 1, 2 do
				lf[j] = S.part({ size = Vector3.new(1.6, 0.12, 0.9), color = LEAF, mat = "Grass", life = 1.3 })
			end
			local function setTree(h, open)
				stem.Size = Vector3.new(0.35, h, 0.35)
				stem.CFrame = CFrame.new(base + UP * (h / 2))
				for j = 1, 2 do
					local sgn = (j == 1) and 1 or -1
					lf[j].CFrame = CFrame.new(base + UP * h) * CFrame.Angles(0, 0, sgn * (1.3 - open)) * CFrame.new(sgn * 0.8, 0, 0)
				end
			end
			S.anim(0.5, function(a)
				setTree(0.2 + 2.6 * S.ease.back(a), 0)
			end)
			S.say(base + UP * 5, "SPUNTA...", LEAF, 0.5)
			G.after(0.7, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					setTree(2.8, 1.3 * a)
				end)
				S.show("label", P + UP * 6.5, { tx = "UN ALBERELLO!", c = LEAF, size = 1.2 })
				S.show("sparkle", P + UP * 3, { c = cP, n = 8 })
				S.hit(u, P, 3.2, 4 * k, { knock = 6, up = 16, fx = item.fx, bag = bag })
				S.fade(stem, 0.4)
				S.fade(lf[1], 0.4)
				S.fade(lf[2], 0.4)
				S.fade(pod, 0.4)
				S.fade(wing, 0.4)
			end, "piroetta foglie")
		end, "piroetta albero")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.piT or 0) then
				return
			end
			seed(ps, item, w)
		end,
	}
end
