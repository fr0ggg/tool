-- LIQUEFARSI (stella T, transform): diventi una pozza d'acqua che scivola ovunque, come sempre. In piu'
-- davanti al nemico spunta una PORTA chiusa, "CHIUSO!". Nessun problema per chi e' liquido: un rivolo d'acqua
-- parte da te, arriva alla porta e passa nella fessura sotto l'uscio, "SLURP!", mentre la porta trema.
-- Dall'altra parte l'acqua si allarga sotto i piedi del nemico (il cerchio avvisa) e sale di colpo in una
-- colonna, "TA-DAAA!", che lo lancia in alto; poi la colonna ricade tutt'attorno: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 240)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local FRAME = Color3.fromRGB(235, 230, 215)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function door(ps, item)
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
		local cW = item.colors[1] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local D = P - d * 3.5
		local L = 3.2
		local face = CFrame.lookAt(D, D + d)
		local postL = S.part({ size = Vector3.new(0.4, 5.6, 0.5), color = FRAME, life = L })
		local postR = S.part({ size = Vector3.new(0.4, 5.6, 0.5), color = FRAME, life = L })
		local lintel = S.part({ size = Vector3.new(3.4, 0.4, 0.5), color = FRAME, life = L })
		local panel = S.part({ size = Vector3.new(2.6, 5, 0.25), color = item.colors[2] or WOOD, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(230, 190, 80), mat = "Metal", life = L })
		local stream = S.part({ size = Vector3.new(1.2, 0.12, 0.1), color = cW, mat = "Glass", transp = 0.2, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.5, 0.5), color = cW, mat = "Glass", transp = 0.2, life = L, cf = CFrame.new(P + UP * 0.06) * V })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = cW, mat = "Glass", transp = 0.25, life = L, cf = CFrame.new(P - UP * 5) * V })
		-- rise = porta che esce da terra; flow = rivolo da te alla porta (0..1); rattle = tremito della porta
		local st = { rise = 0, flow = 0, rattle = 0, pool = 0, col = 0 }
		local len = math.max(1, (D - O).Magnitude - 1)
		S.loop(function(dt, t)
			if not panel.Parent then
				return false
			end
			local y = -5.8 * (1 - st.rise)
			local f = face * CFrame.new(0, y, 0) * CFrame.Angles(0, math.sin(t * 40) * 0.05 * st.rattle, 0)
			postL.CFrame = f * CFrame.new(-1.5, 2.8, 0)
			postR.CFrame = f * CFrame.new(1.5, 2.8, 0)
			lintel.CFrame = f * CFrame.new(0, 5.6, 0)
			panel.CFrame = f * CFrame.new(0, 2.85, 0)
			knob.CFrame = f * CFrame.new(0.9, 2.6, 0.2)
			local l = len * st.flow
			local m = O + d * (1 + l / 2) + UP * 0.06
			stream.Size = Vector3.new(1.2 - 0.9 * st.rattle, 0.12, math.max(0.1, l))
			stream.CFrame = CFrame.lookAt(m, m + d)
			local r = 0.5 + 6.5 * st.pool
			pool.Size = Vector3.new(0.12, r, r)
			local h = math.max(0.1, 8 * st.col)
			col.Size = Vector3.new(h, 3 + st.col, 3 + st.col)
			col.CFrame = CFrame.new(P + UP * (h / 2)) * V
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(D + UP * 7, "CHIUSO!", FRAME, 0.5)
		S.seq({
			{ 0.35, function()
				S.say(u.model, "MI SCIOLGO...", cW, 0.5)
				S.anim(0.5, function(a)
					st.flow = a
				end)
			end },
			{ 0.85, function()
				-- l'acqua si infila sotto l'uscio
				S.show("label", D + UP * 6.5, { tx = "SLURP!", c = cW, size = 1.1 })
				S.anim(0.4, function(a)
					st.rattle = math.sin(a * math.pi)
				end)
				S.warn(P, 3.6, 1.0, c)
			end },
			{ 1.15, function()
				S.anim(0.45, function(a)
					st.pool = S.ease.out(a)
				end)
				local list = S.targets(u.team, P, 3.6)
				for i = 1, #list do
					S.status(list[i].u, "slow", 1, 1, u)
				end
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.col = S.ease.back(a)
				end)
				S.show("label", P + UP * 9, { tx = "TA-DAAA!", c = cW, size = 1.4 })
				S.fx("geyser", { c = cW, pos = P, r = 3 })
				S.hit(u, P, 3.6, 11 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
				S.warn(P, 5, 0.6, c)
			end },
			{ 2.45, function()
				S.anim(0.25, function(a)
					st.col = 1 - a
					st.pool = 1 + 0.4 * a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = c, size = 1.2 })
				S.show("ring", P + UP * 0.5, { c = cW, r = 6, dur = 0.4 })
				S.show("props", P + UP * 3, { c = cW, c2 = Color3.new(1, 1, 1), n = 10, mode = "ball", size = 0.5 })
				S.hit(u, P, 5, 4 * k, { knock = 18, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.anim(0.3, function(a)
					st.rise = 1 - a
					st.flow = 1 - a
				end)
				for _, p in ipairs({ stream, pool, col }) do
					S.fade(p, 0.35)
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
			door(ps, item)
		end,
	}
end
