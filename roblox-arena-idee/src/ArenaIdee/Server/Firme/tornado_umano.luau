-- TORNADO UMANO (stella Q, force): il vortice normale resta. Al primo colpo e poi ogni terzo il tuo giro di
-- corsa e' cosi' veloce che raccoglie mezza citta': attorno al nemico girano un cappello a cilindro, un
-- ombrello aperto, un giornale e un vaso di fiori, sempre piu' in alto e piu' veloci: "MA QUANTA ROBA HO
-- RACCOLTO?!". Il cerchio si accende e "STOP!": il vento si ferma di colpo e tutto gli piove addosso, uno
-- dopo l'altro. L'ultimo e' un cestino di vimini che gli atterra in testa: "CAPPELLO NUOVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(150, 210, 255)
	local RED = Color3.fromRGB(220, 50, 50)
	local JUNK = {
		{ "hat", "top", Color3.fromRGB(40, 40, 45) },
		{ "umbrella", "", Color3.fromRGB(240, 90, 160) },
		{ "book", "newspaper", Color3.fromRGB(235, 235, 225) },
		{ "plant", "pot", Color3.fromRGB(200, 110, 60) },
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
		local L = 3.3
		local P = S.ground(G.pos(e))
		local things = {}
		for i = 1, #JUNK do
			local j = JUNK[i]
			local m = S.prop(j[1], j[2], { j[3], cR }, 1.6)
			S.remove(m, L)
			things[i] = { m = m, a = i * math.pi / 2, h = 1, fall = nil }
		end
		local basket = S.prop("container", "basket", { Color3.fromRGB(190, 150, 90) }, 1.8)
		S.remove(basket, L)
		local st = { spd = 3, r = 6, rise = 0, bask = nil }
		S.loop(function(dt, t)
			if not things[1].m.Parent then
				return false
			end
			for i = 1, #things do
				local th = things[i]
				if th.m.Parent then
					if th.fall then
						S.place(th.m, CFrame.new(th.fall) * CFrame.Angles(t * 3, t * 5, 0))
					else
						th.a = th.a + dt * st.spd
						local p = P + Vector3.new(math.cos(th.a), 0, math.sin(th.a)) * st.r + UP * (2 + i * 0.8 + st.rise)
						S.place(th.m, CFrame.new(p) * CFrame.Angles(t * 4 + i, th.a, 0))
					end
				end
			end
			if basket.Parent then
				local bp = st.bask or (P + Vector3.new(math.cos(-t * st.spd), 0, math.sin(-t * st.spd)) * (st.r + 1) + UP * (7 + st.rise))
				S.place(basket, CFrame.new(bp) * CFrame.Angles(st.bask and math.pi or t * 3, 0, 0))
			end
			return true
		end, L)
		S.anim(1.2, function(a)
			st.spd = 3 + 9 * a
			st.rise = 3 * a
			st.r = 6 - 1.5 * a
		end)
		S.say(G.pos(u) + UP * 6, "MA QUANTA ROBA HO RACCOLTO?!", cS, 1.1)
		S.show("smoke", P + UP * 2, { c = cS, n = 6 })
		S.seq({
			{ 0.95, function()
				P = S.ground(e.alive and G.pos(e) or P)
				S.warn(P, 4, 1.7, c)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				st.spd = 0
				S.show("label", P + UP * 11, { tx = "STOP!", c = cR, size = 1.3 })
			end },
		})
		for i = 1, #things do
			S.seq({ { 1.85 + (i - 1) * 0.1, function()
				local th = things[i]
				if not (th.m.Parent and u.alive) then
					return
				end
				local from = S.cf(th.m).Position
				local to = P + UP * 1 + Vector3.new(math.cos(th.a), 0, math.sin(th.a)) * 1.2
				S.anim(0.2, function(a)
					th.fall = from:Lerp(to, a * a)
				end, function()
					S.fx("poof", { c = cS, pos = to, r = 1.5 })
					S.hit(u, P, 4, 2 * k, { knock = 2, fx = item.fx, bag = w })
					S.fade(th.m, 0.4)
				end)
			end } })
		end
		S.seq({
			{ 2.35, function()
				if not (basket.Parent and u.alive) then
					return
				end
				local from = S.cf(basket).Position
				local top = (e.alive and G.pos(e) or P + UP * 3) + UP * 3
				S.anim(0.2, function(a)
					st.bask = from:Lerp(top, a * a)
				end, function()
					S.show("label", top + UP * 3, { tx = "CAPPELLO NUOVO!", c = cR, size = 1.1 })
					S.hit(u, P, 4, 6 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = w })
				end)
			end },
			{ 3, function()
				if basket.Parent then
					S.fade(basket, 0.3)
				end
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
