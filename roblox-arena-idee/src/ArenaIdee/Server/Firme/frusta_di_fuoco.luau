-- FRUSTA DI FUOCO (stella G, melee): gli schiocchi infuocati restano. Al primo colpo e poi ogni quattro
-- la frusta si allunga e si stende per terra dritta fino a oltre il nemico, tutta accesa (e' l'avviso).
-- Tu dai uno strattone, "ONDA!", e una grande GOBBA corre lungo la frusta come un'onda su una corda:
-- quando passa sotto il nemico lo solleva ("HOP!"), poi arriva in punta e la punta scatta su di colpo:
-- "SCHIOCCO!", e lui vola via. La frusta si riavvolge in un lampo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local DEEP = Color3.fromRGB(230, 50, 20)
	local N = 12

	local function wave(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		local c2 = item.colors[2] or DEEP
		local P = S.ground(G.pos(e))
		local E0 = S.ground(G.pos(u))
		local d = G.flatDir(E0, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		E0 = E0 + d * 1.5
		local E1 = P + d * 3
		local len = math.max(4, (E1 - E0).Magnitude)
		local sP = math.clamp((P - E0).Magnitude / len, 0.2, 0.95)
		local beads = {}
		for i = 1, N do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = (i % 2 == 0) and c or c2, neon = true, life = 2.2 })
		end
		-- st.out = quanto e' stesa, st.s0 = dove sta la gobba (0 mano, 1 punta), st.tip = punta alzata
		local st = { out = 0, s0 = -1, tip = 0, back = 0 }
		local hand = G.pos(u) + UP * 2
		local hopDone, snapDone = false, false
		S.loop(function(dt, t)
			if not beads[1].Parent then
				return false
			end
			for i = 1, N do
				local s = (i - 0.5) / N
				local ground = E0:Lerp(E1, s * st.out * (1 - st.back))
				local hump = 3 * math.exp(-((s - st.s0) / 0.1) ^ 2)
				local tipUp = (i >= N - 1) and st.tip * (i - N + 2) * 1.5 or 0
				local p = ground + UP * (0.4 + hump + tipUp)
				if st.out < 1 then
					p = hand:Lerp(p, st.out)
				end
				beads[i].CFrame = CFrame.new(p)
			end
			return true
		end, 2.2)
		S.anim(0.3, function(a)
			st.out = S.ease.out(a)
		end)
		local strip = S.part({ size = Vector3.new(1.4, 0.1, len), cf = CFrame.lookAt((E0 + E1) / 2 + UP * 0.06, E1 + UP * 0.06), color = c, neon = true, transp = 0.55, life = 1.6 })
		S.warn(P, 3, 1.45, c)
		S.seq({
			{ 0.45, function()
				S.say(u.model, "ONDA!", c, 0.6)
				S.anim(0.9, function(a)
					st.s0 = a * 1.05
					if not hopDone and st.s0 >= sP and u.alive then
						hopDone = true
						S.show("label", P + UP * 5, { tx = "HOP!", c = c, size = 0.9 })
						S.hit(u, P, 3, 5 * k, { knock = 4, up = 16, fx = item.fx, bag = w })
					end
				end, function()
					st.s0 = -1
					if snapDone or not u.alive then
						return
					end
					snapDone = true
					S.anim(0.15, function(a)
						st.tip = math.sin(a * math.pi)
					end)
					S.show("label", E1 + UP * 4, { tx = "SCHIOCCO!", c = c, size = 1.2 })
					S.fx("poof", { pos = E1 + UP * 2, r = 2, c = c })
					S.hit(u, P - d * 1, 3.5, 6 * k, { knock = 26, up = 8, fx = item.fx, bag = w })
				end)
			end },
			{ 1.6, function()
				S.fade(strip, 0.2)
				S.anim(0.3, function(a)
					st.back = a
				end, function()
					for i = 1, N do
						S.remove(beads[i])
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			wave(ps, item, w)
		end,
	}
end
