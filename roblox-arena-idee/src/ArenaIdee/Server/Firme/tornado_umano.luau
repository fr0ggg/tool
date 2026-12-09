-- TORNADO UMANO (stella Q, force): il vortice normale resta. Al primo colpo e poi ogni terzo il tuo giro di
-- corsa e' cosi' veloce che raccoglie mezza citta': attorno al nemico girano un cappello a cilindro, un
-- ombrello, un giornale, un vaso di fiori e un cestino, sempre piu' veloci: "MA QUANTA ROBA HO RACCOLTO?!".
-- Il cerchio si accende e "STOP!": tutto resta fermo per aria un attimo... poi la roba gli piomba addosso da
-- ogni lato nello stesso istante, "CIAF-CLONK!", e il mucchio scoppia sparpagliandosi tutt'intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(150, 210, 255)
	local RED = Color3.fromRGB(220, 50, 50)
	local JUNK = {
		{ "hat", "top", Color3.fromRGB(40, 40, 45) },
		{ "umbrella", "", Color3.fromRGB(240, 90, 160) },
		{ "book", "newspaper", Color3.fromRGB(235, 235, 225) },
		{ "plant", "pot", Color3.fromRGB(200, 110, 60) },
		{ "container", "basket", Color3.fromRGB(190, 150, 90) },
	}

	local function gather(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or SKY
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cS)
		local L = 3.2
		local P = S.ground(G.pos(e))
		local N = #JUNK
		local things = {}
		for i = 1, N do
			local j = JUNK[i]
			local m = S.prop(j[1], j[2], { j[3], cR }, 1.6)
			S.remove(m, L)
			things[i] = { m = m, a = i * math.pi * 2 / N, h = 2 + i * 0.7 }
		end
		-- spd: velocita' del giro; r: raggio; pull: 0 = in orbita, 1 = tutti al centro
		local st = { spd = 3, r = 7, pull = 0, frozen = false }
		S.loop(function(dt, t)
			if not things[1].m.Parent then
				return false
			end
			for i = 1, N do
				local th = things[i]
				if th.m.Parent and not th.gone then
					if not st.frozen then
						th.a = th.a + dt * st.spd
					end
					local rr = st.r * (1 - st.pull) + 0.6
					local hh = th.h * (1 - st.pull) + 2.2 * st.pull
					local p = P + Vector3.new(math.cos(th.a), 0, math.sin(th.a)) * rr + UP * hh
					local wob = st.frozen and math.sin(t * 30 + i) * 0.04 or 0
					S.place(th.m, CFrame.new(p) * CFrame.Angles(st.frozen and wob or (t * 4 + i), th.a, wob))
				end
			end
			return true
		end, L)
		S.anim(1.1, function(a)
			st.spd = 3 + 9 * a
			st.r = 7 - 2 * a
		end)
		S.say(G.pos(u) + UP * 6, "MA QUANTA ROBA HO RACCOLTO?!", cS, 1.1)
		S.show("smoke", P + UP * 2, { c = cS, n = 6 })
		S.seq({
			{ 0.9, function()
				P = S.ground(e.alive and G.pos(e) or P)
				S.warn(P, 4, 1.0, c)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				st.frozen = true
				S.show("label", P + UP * 10, { tx = "STOP!", c = cR, size = 1.3 })
				S.show("glyphs", P + UP * 7, { tx = "...", c = cS, n = 3, mode = "rise" })
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.warn(P, 5, 0.5, c)
				S.anim(0.18, function(a)
					st.pull = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "CIAF-CLONK!", c = cR, size = 1.4 })
					S.fx("poof", { c = cS, pos = P + UP * 2, r = 3 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 10 * k, { knock = 4, stun = 0.7, fx = item.fx, bag = w })
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				-- il mucchio scoppia: ognuno vola via nel suo verso
				S.show("props", P + UP * 2, { c = cS, c2 = cR, n = 8 })
				for i = 1, N do
					local th = things[i]
					if th.m.Parent then
						th.gone = true
						local out = Vector3.new(math.cos(th.a), 0, math.sin(th.a))
						local from = S.cf(th.m).Position
						S.fly(th.m, from, S.ground(P + out * 9) + UP, 0.45, 4, function()
							S.fade(th.m, 0.3)
						end, 2)
					end
				end
				S.hit(u, P, 5, 4 * k, { knock = 18, up = 6, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			gather(ps, item, w)
		end,
	}
end
