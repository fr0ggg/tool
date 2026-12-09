-- ANELLO DI FUOCO (stella M, aura): il cerchio di fiamme che ti gira attorno resta. In piu' un secondo anello
-- si stacca, vola sopra il nemico e diventa una FORMINA DA BISCOTTI rovente: si abbassa (il cerchio a terra
-- avvisa) e "STAMP!" ritaglia il pavimento attorno a lui, che resta incastrato. Il disco ritagliato si cuoce,
-- diventa dorato come un biscotto e salta fuori dallo stampo: "BISCOTTO PRONTO!", il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local DOUGH = Color3.fromRGB(235, 215, 170)
	local BAKED = Color3.fromRGB(205, 140, 60)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function cutter(ps, item)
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
		local cF = G.fxColor(item.fx, item.colors[1] or FIRE)
		local R = 4.5
		local N = 10
		local L = 3.4
		local flames = {}
		for i = 1, N do
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i % 2 == 0) and cF or (item.colors[2] or FIRE), neon = true, life = L })
		end
		local st = { C = G.pos(u) + UP * 2, r = 2.5, spin = 0 }
		S.loop(function(dt, t)
			if not flames[1].Parent then
				return false
			end
			st.spin = st.spin + dt * 4
			for i = 1, N do
				local a = st.spin + i * 2 * math.pi / N
				local fl = 0.8 + 0.3 * math.sin(t * 12 + i)
				flames[i].Size = Vector3.new(fl, fl * 1.4, fl)
				flames[i].CFrame = CFrame.new(st.C + Vector3.new(math.cos(a) * st.r, 0, math.sin(a) * st.r))
			end
			return true
		end, L)
		local T = S.ground(G.pos(e))
		local from = st.C
		S.say(u.model, "FORMINA!", cF, 0.6)
		S.anim(0.5, function(a)
			st.C = from:Lerp(T + UP * 7, a) + UP * (5 * 4 * a * (1 - a))
			st.r = 2.5 + (R - 2.5) * a
		end)
		G.after(0.55, function()
			if not u.alive then
				return
			end
			T = S.ground(e.alive and G.pos(e) or T)
			S.warn(T, R, 0.6, cF)
			S.show("label", T + UP * 10, { tx = "TAGLIA-BISCOTTI!", c = DOUGH, size = 0.9 })
			local c0 = st.C
			S.anim(0.6, function(a)
				st.C = c0:Lerp(T + UP * 0.6, a * a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", T + UP * 6, { tx = "STAMP!", c = cF, size = 1.2 })
				S.shake(T, 0.5)
				S.fx("pulse", { c = cF, pos = T, r = R })
				S.hit(u, T, R, 6 * k, { knock = 2, stun = 0.6, burn = 1, fx = item.fx, bag = bag })
				-- il disco ritagliato si cuoce e salta fuori
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2 * R - 0.4, 2 * R - 0.4), color = DOUGH, mat = "Sand", life = 1.8, cf = CFrame.new(T + UP * 0.2) * VERT })
				S.warn(T, R, 0.7, BAKED)
				S.anim(0.6, function(a)
					if disc.Parent then
						disc.Color = DOUGH:Lerp(BAKED, a)
					end
				end)
				S.show("smoke", T + UP, { c = DOUGH, n = 5, r = 3 })
				G.after(0.7, function()
					if not u.alive then
						return
					end
					S.say(T + UP * 7, "BISCOTTO PRONTO!", BAKED, 0.9)
					S.hit(u, T, R, 8 * k, { knock = 14, up = 22, burn = 1, fx = item.fx, bag = bag })
					S.anim(0.5, function(a)
						if disc.Parent then
							disc.CFrame = CFrame.new(T + UP * (0.2 + 10 * a * (1.4 - a))) * CFrame.Angles(a * math.pi * 2, 0, 0) * VERT
						end
					end, function()
						S.show("props", T + UP * 3, { mode = "cube", c = BAKED, c2 = DOUGH, n = 10, size = 0.5 })
						S.fade(disc, 0.2)
					end)
					local c1 = st.C
					S.anim(0.5, function(a)
						st.C = c1 + UP * (6 * a)
						st.r = R * (1 - 0.8 * a)
					end, function()
						for i = 1, N do
							S.fade(flames[i], 0.2)
						end
					end)
				end, "anello biscotto")
			end)
		end, "anello formina")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				cutter(ps, item)
			end, "anello_di_fuoco")
		end,
	}
end
