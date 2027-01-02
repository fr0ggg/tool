-- FABBRICA (stella H, aura): lo smog velenoso resta. In piu' accanto al nemico spunta dal pavimento un
-- BRACCIO ROBOT giallo e nero della catena di montaggio ("BIP BIP: PEZZO TROVATO!"). Si snoda, si piega sopra
-- di lui (cerchio d'avviso) e la pinza si chiude: "PRESO!". Lo solleva, poi lo sbatte giu' dentro uno
-- scatolone che si chiude di colpo: "IMBALLATO!" e lo scatolone scoppia in uno sbuffo di smog.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(245, 200, 30)
	local DARK = Color3.fromRGB(45, 45, 50)
	local CARD = Color3.fromRGB(190, 145, 90)
	local L1, L2 = 5, 5.5

	local function arm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or YEL
		local smog = G.fxColor(item.fx, Color3.fromRGB(120, 170, 60))
		local P = S.ground(G.pos(e))
		local side = G.flatDir(G.pos(u), P):Cross(UP).Unit
		local B = S.ground(P + side * 6)
		local h = G.flatDir(B, P)
		local dist = ((P - B) * Vector3.new(1, 0, 1)).Magnitude
		local life = 3.6
		local base = S.part({ shape = "Cylinder", size = Vector3.new(2, 3, 3), color = DARK, mat = "Metal", life = life, cf = CFrame.new(B + UP) * CFrame.Angles(0, 0, math.pi / 2) })
		local s1 = S.part({ size = Vector3.new(0.9, 0.9, L1), color = c, mat = "Metal", life = life })
		local s2 = S.part({ size = Vector3.new(0.8, 0.8, L2), color = c, mat = "Metal", life = life })
		local f1 = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = DARK, mat = "Metal", life = life })
		local f2 = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = DARK, mat = "Metal", life = life })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(255, 120, 30), neon = true, life = life })
		local st = { x = 1.5, y = 6, grip = 1, rise = -4 }
		local SH = B + UP * 2
		S.loop(function(dt, t)
			if not s1.Parent then
				return false
			end
			local S0 = SH + UP * st.rise
			local D = math.clamp(math.sqrt(st.x * st.x + st.y * st.y), 0.5, L1 + L2 - 0.05)
			local cosA = math.clamp((L1 * L1 + D * D - L2 * L2) / (2 * L1 * D), -1, 1)
			local a1 = math.atan2(st.y, st.x) + math.acos(cosA)
			local E = S0 + h * (math.cos(a1) * L1) + UP * (math.sin(a1) * L1)
			local T = S0 + h * (st.x / math.sqrt(st.x * st.x + st.y * st.y) * D) + UP * (st.y / math.sqrt(st.x * st.x + st.y * st.y) * D)
			s1.CFrame = CFrame.lookAt((S0 + E) / 2, E)
			s2.CFrame = CFrame.lookAt((E + T) / 2, T)
			f1.CFrame = CFrame.new(T - UP * 0.6 + side * (0.3 + st.grip * 0.6))
			f2.CFrame = CFrame.new(T - UP * 0.6 - side * (0.3 + st.grip * 0.6))
			lamp.CFrame = CFrame.new(S0 + UP * 0.6)
			lamp.Transparency = (math.floor(t * 6) % 2 == 0) and 0 or 0.7
			base.CFrame = CFrame.new(B + UP * (1 + st.rise * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, life)
		local function move(time, x, y, ease)
			local x0, y0 = st.x, st.y
			S.anim(time, function(a)
				local q = (ease or S.ease.inOut)(a)
				st.x = x0 + (x - x0) * q
				st.y = y0 + (y - y0) * q
			end)
		end
		S.anim(0.3, function(a)
			st.rise = -4 * (1 - a)
		end)
		S.say(lamp, "BIP BIP: PEZZO TROVATO!", c, 0.9)
		S.warn(P, 3.5, 0.9, c)
		move(0.85, dist, 0, nil)
		S.seq({
			{ 0.9, function()
				if not (s1.Parent and u.alive) then
					return
				end
				st.grip = 0
				S.show("label", P + UP * 6, { tx = "PRESO!", c = c })
				local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 0, up = 18, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
				move(0.5, dist, 7, S.ease.out)
				S.warn(P, 5, 0.85, smog)
			end },
			{ 1.6, function()
				if s1.Parent then
					S.say(lamp, "IMBALLAGGIO...", smog, 0.6)
				end
			end },
			{ 1.75, function()
				if not (s1.Parent and u.alive) then
					return
				end
				move(0.12, dist, -0.5, S.ease.lin)
				local box = S.part({ size = Vector3.new(4.5, 4, 4.5), cf = CFrame.new(P + UP * 2), color = CARD, mat = "Cardboard", transp = 0.15, life = 1.2 })
				S.show("label", P + UP * 7, { tx = "IMBALLATO!", c = CARD, size = 1.3 })
				S.shake(P, 1.2)
				S.hit(u, P, 5, 10 * k, { knock = 30, up = 12, fx = item.fx, bag = bag })
				G.after(0.6, function()
					if box.Parent then
						S.show("props", P + UP * 2, { mode = "cube", c = CARD, n = 10, r = 5, size = 0.6 })
						S.show("smoke", P + UP * 2, { c = smog, n = 5 })
						S.remove(box)
					end
				end, "fabbrica scatola")
			end },
			{ 2.4, function()
				st.grip = 1
				move(0.4, 1.5, 6, nil)
				S.anim(0.6, function(a)
					st.rise = -6 * a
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
			arm(ps, item)
		end,
	}
end
