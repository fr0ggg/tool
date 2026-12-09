-- LATTE (stella R, buff): il latte che rende le ossa forti come l'acciaio resta (i colpi fanno meno male).
-- In piu' sopra il nemico si ferma una GOCCIA di latte gigante e cade AL RALLENTATORE, come nelle foto
-- della scienza: "PLIC!", "CLIC!" scatta il flash e attorno a lui schizza su la CORONA DI LATTE, un anello
-- di punte bianche che lo tiene fermo. Poi dal centro rimbalza su lo zampillo: "PLOC!", e lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MILK = Color3.fromRGB(250, 250, 245)
	local SKY = Color3.fromRGB(150, 205, 255)
	local N = 8

	local function splash(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[1] or MILK
		local c = G.fxColor(item.fx, item.colors[2] or SKY)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local drop = S.part({ shape = "Ball", size = Vector3.new(2.6, 3.6, 2.6), color = cM, mat = "Glass", transp = 0.1, life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cM, transp = 1, life = L })
		local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.4, 1.4), color = cM, transp = 1, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cM, transp = 1, life = L })
		local spikes, tips = {}, {}
		for i = 1, N do
			spikes[i] = S.part({ size = Vector3.new(0.7, 1, 0.7), color = cM, transp = 1, life = L })
			tips[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cM, transp = 1, life = L })
		end
		-- y = quota della goccia, crown/jet = 0..1 quanto sono cresciuti
		local st = { y = 16, crown = 0, jet = 0, on = false }
		S.loop(function(dt, t)
			if not drop.Parent then
				return false
			end
			drop.CFrame = CFrame.new(P + UP * st.y)
			local r = 2.2 + 1.6 * st.crown
			local h = 4 * st.crown
			disc.Transparency = st.on and 0.05 or 1
			disc.Size = Vector3.new(0.3, r * 2, r * 2)
			disc.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, N do
				local a = i * math.pi * 2 / N
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				spikes[i].Transparency = st.on and 0 or 1
				tips[i].Transparency = st.on and 0 or 1
				spikes[i].Size = Vector3.new(0.7, math.max(0.2, h), 0.7)
				spikes[i].CFrame = CFrame.lookAt(P + out * r + UP * (h / 2), P + out * (r + 3) + UP * (h / 2)) * CFrame.Angles(-0.35, 0, 0)
				tips[i].CFrame = CFrame.new(P + out * (r + 0.6) + UP * (h + 0.3 + math.sin(t * 9 + i) * 0.15))
			end
			local jh = 9 * st.jet
			jet.Transparency = st.jet > 0.02 and 0 or 1
			cap.Transparency = jet.Transparency
			jet.Size = Vector3.new(math.max(0.2, jh), 1.4, 1.4)
			jet.CFrame = CFrame.new(P + UP * (jh / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			cap.CFrame = CFrame.new(P + UP * (jh + 0.8))
			return u.alive
		end, L)
		S.say(P + UP * 19, "AL RALLENTATORE...", c, 0.9)
		S.warn(P, 4.2, 1.05, c)
		S.anim(1.05, function(a)
			st.y = 16 - 15 * a * a
		end)
		S.seq({
			{ 1.05, function()
				drop.Transparency = 1
				st.on = true
				S.anim(0.3, function(a)
					st.crown = S.ease.back(a)
				end)
				S.show("label", P + UP * 7, { tx = "PLIC!", c = cM, size = 1.1 })
				S.show("flash", P + UP * 3, { c = MILK, r = 10 })
				S.say(P + UP * 9, "CLIC!", c, 0.5)
				if u.alive then
					S.hit(u, P, 4.2, 7 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				end
				S.warn(P, 3, 0.65, c)
			end },
			{ 1.7, function()
				S.anim(0.25, function(a)
					st.jet = S.ease.out(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 11, { tx = "PLOC!", c = c, size = 1.3 })
				S.show("sparkle", P + UP * 6, { c = cM, c2 = c, n = 10 })
				S.hit(u, P, 3, 8 * k, { knock = 6, up = 36, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				S.anim(0.6, function(a)
					st.crown = 1 - a
					st.jet = 1 - a
				end, function()
					st.on = false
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
			G.after(0.15, function()
				splash(ps, item)
			end, "latte")
		end,
	}
end
