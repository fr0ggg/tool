-- ARROSSIRE (stella K, aura): diventi rosso come un peperone e scotti, come sempre. Le tue guance si
-- accendono come due lampadine rosa e diventano cosi' calde che ci si puo' cuocere un uovo: accanto alla
-- tua faccia compare una padellina, l'uovo ci cade dentro "SFRIII!", e mentre sotto il nemico si accende
-- il cerchio la padella lo lancia per aria. "SPLAT!": un uovo al tegamino gigante gli atterra addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 140)
	local PAN = Color3.fromRGB(45, 45, 50)
	local WHITE = Color3.fromRGB(255, 252, 240)
	local YOLK = Color3.fromRGB(255, 190, 30)

	local function fryEgg(ps, item)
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
		local cR = item.colors[2] or PINK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
		local T = 3.2
		local st = { glow = 0, egg = "drop", eggY = 6, flip = 0 }
		local cheekL = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cR, neon = true, life = T })
		local cheekR = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cR, neon = true, life = T })
		local pan = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), color = PAN, mat = "Metal", life = 1.6 })
		local handle = S.part({ size = Vector3.new(0.4, 0.3, 2.4), color = Color3.fromRGB(110, 60, 30), life = 1.6 })
		local white = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2), color = WHITE, life = T })
		local yolk = S.part({ shape = "Ball", size = Vector3.new(1, 0.7, 1), color = YOLK, life = T })
		local function face()
			local cf = (u.root and u.root.Parent) and u.root.CFrame or CFrame.new(G.pos(u))
			return cf
		end
		S.loop(function(dt, t)
			if not cheekL.Parent then
				return false
			end
			local cf = face()
			local s = 0.9 + 0.4 * st.glow * (0.6 + 0.4 * math.sin(t * 10))
			cheekL.Size = Vector3.new(s, s * 0.7, s)
			cheekR.Size = Vector3.new(s, s * 0.7, s)
			cheekL.CFrame = cf * CFrame.new(-0.7, 1.9, -0.8)
			cheekR.CFrame = cf * CFrame.new(0.7, 1.9, -0.8)
			if pan.Parent then
				local pc = cf * CFrame.new(2.6, 2.2, -0.8) * CFrame.Angles(st.flip, 0, 0)
				pan.CFrame = pc * CFrame.Angles(0, 0, math.pi / 2)
				handle.CFrame = pc * CFrame.new(0, 0, 2.4)
				if st.egg ~= "fly" and st.egg ~= "done" then
					local ep = pc * CFrame.new(0, 0.35 + st.eggY, 0)
					white.CFrame = ep * CFrame.Angles(0, 0, math.pi / 2)
					yolk.CFrame = ep * CFrame.new(0, 0.3, 0)
				end
			end
			return t < T - 0.05
		end, T)
		S.anim(0.4, function(a)
			st.glow = a
		end)
		S.say(u.model, "SCOTTO!", cR, 0.8)
		S.anim(0.35, function(a)
			st.eggY = 6 * (1 - a * a)
		end)
		local P = S.ground(G.pos(e))
		S.seq({
			{ 0.35, function()
				st.egg = "pan"
				st.eggY = 0
				S.show("label", G.pos(u) + UP * 6, { tx = "SFRIII!", c = YOLK, size = 1 })
				S.show("sparkle", pan, { c = Color3.fromRGB(255, 160, 60), n = 6 })
			end },
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 4.2, 1.05, c)
			end },
			{ 1.0, function()
				S.anim(0.2, function(a)
					st.flip = -1.2 * math.sin(a * math.pi)
				end)
				st.egg = "fly"
				local from = white.Position
				local to = P + UP * 0.4
				S.anim(0.65, function(a)
					if not white.Parent then
						return
					end
					local p = from:Lerp(to, a) + UP * (12 * 4 * a * (1 - a))
					local r = 2.2 + 4.8 * a
					white.Size = Vector3.new(0.3, r, r)
					white.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 9, math.pi / 2 + (1 - a) * a * 12)
					yolk.Size = Vector3.new(1, 0.7, 1) * (1 + 1.4 * a)
					yolk.CFrame = CFrame.new(p + UP * 0.5)
				end)
			end },
			{ 1.2, function()
				S.fade(pan, 0.3)
				S.fade(handle, 0.3)
			end },
			{ 1.75, function()
				st.egg = "done"
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLAT!", c = YOLK, size = 1.4 })
				S.fx("pop", { c = WHITE, pos = P + UP, r = 4.5 })
				local _, list = S.hit(u, P, 4.4, 8 * k, { knock = 6, burn = 1.5, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.6, 1, u)
				end
				S.say(P + UP * 4, "AL TEGAMINO!", YOLK, 0.8)
			end },
			{ 2.6, function()
				S.fade(white, 0.5)
				S.fade(yolk, 0.5)
				st.glow = 0.3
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
				fryEgg(ps, item)
			end, "arrossire")
		end,
	}
end
