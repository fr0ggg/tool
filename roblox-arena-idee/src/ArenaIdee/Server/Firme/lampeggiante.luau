-- LAMPEGGIANTE (stella I, aura): blu e rosso che confondono e ti fanno sfrecciare restano. In piu' il
-- girofaro ti salta via dalla testa e atterra in testa al nemico come un cappello ("WIU WIU!"): gira
-- sempre piu' veloce e i due fasci, blu e rosso, spazzano tutto attorno a lui facendo girare la testa.
-- Poi si pianta (cerchio d'avviso), diventa rovente, fa "BZZT!" e scoppia in un lampo bicolore che sbalza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 90, 255)
	local RED = Color3.fromRGB(255, 40, 40)
	local DARK = Color3.fromRGB(35, 35, 40)

	local function hop(ps, item)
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
		local cB = item.colors[1] or BLUE
		local cR = item.colors[2] or RED
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 5 * sz
		local L = 7 * sz
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6) * sz, color = DARK, life = 2.8 })
		local dome = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = cB, neon = true, transp = 0.2, life = 2.8 })
		local beamB = S.part({ size = Vector3.new(0.3, 0.8, L), color = cB, neon = true, transp = 0.45, life = 2.8, shadow = false })
		local beamR = S.part({ size = Vector3.new(0.3, 0.8, L), color = cR, neon = true, transp = 0.45, life = 2.8, shadow = false })
		local from = G.pos(u) + UP * 3
		local st = { mode = "fly", ang = 0, speed = 3, pos = from, lock = nil, hot = 0 }
		local dazed = {}
		S.say(base, "WIU WIU!", cB, 0.8)
		S.loop(function(dt, t)
			if not base.Parent then
				return false
			end
			if st.mode == "fly" then
				local a = math.min(1, t / 0.45)
				local to = e.alive and (G.pos(e) + UP * 3) or st.pos
				st.pos = from:Lerp(to, a) + UP * (5 * math.sin(a * math.pi))
				if a >= 1 then
					st.mode = "ride"
				end
			elseif st.mode == "ride" and e.alive then
				st.pos = G.pos(e) + UP * 3
			end
			st.ang = st.ang + dt * st.speed
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.ang, 0)
			base.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			dome.CFrame = cf * CFrame.new(0, 0.6 * sz, 0)
			dome.Color = (math.floor(t * 6) % 2 == 0) and cB or cR
			if st.hot > 0 then
				dome.Color = Color3.new(1, 1 - st.hot * 0.6, 1 - st.hot)
			end
			beamB.CFrame = cf * CFrame.new(0, 0.6 * sz, -L / 2)
			beamR.CFrame = cf * CFrame.new(0, 0.6 * sz, L / 2)
			-- i fasci fanno girare la testa (niente danni)
			if st.mode == "ride" and u.alive then
				local list = S.targets(u.team, st.pos, L)
				for i = 1, #list do
					local t2 = list[i].u
					if not dazed[t2] then
						dazed[t2] = true
						S.status(t2, "confuse", 1.2, 1, u)
					end
				end
			end
			return t < 2.7
		end, 2.8)
		G.after(0.5, function()
			st.speed = 9
		end, "lampeggiante giri")
		G.after(1.1, function()
			if not (u.alive and base.Parent) then
				return
			end
			-- si pianta li': da qui il bersaglio e' fermo
			st.mode = "lock"
			st.speed = 16
			local P = S.ground(st.pos)
			S.warn(P, R, 0.75, cR)
			S.say(base, "BZZT!", Color3.new(1, 1, 0.6), 0.6)
			S.anim(0.75, function(a)
				st.hot = a
				st.speed = 16 + 20 * a
			end)
			G.after(0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BZZT-BAM!", c = cR, size = 1.3 })
				S.show("flash", P, { c = cB, r = 12 })
				S.flash(P + UP * 3, cR, R + 2)
				S.show("props", P + UP * 3, { mode = "ball", c = cB, c2 = cR, n = 8, size = 0.5 })
				local _, list = S.hit(u, P, R, 9 * k, { knock = 28, up = 10, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
				S.remove(base)
				S.remove(dome)
				S.remove(beamB)
				S.remove(beamR)
			end, "lampeggiante scoppio")
		end, "lampeggiante rovente")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hop(ps, item)
		end,
	}
end
