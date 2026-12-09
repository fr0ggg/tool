-- RACCHETTA DA TENNIS (stella R, shoot): le palline a raffica restano. Al primo colpo e poi ogni quattro,
-- davanti al nemico spunta una RETE DA TENNIS e tu batti una pallina gigante. La pallina prende il nastro,
-- "TOC!", e ci resta in bilico rotolando avanti e indietro sul bordo: "NOOO..." "...SI'!" (il cerchio e'
-- l'avviso). Cade dalla sua parte: "NET!", e lo colpisce rimbalzando. Subito dopo la seconda di servizio,
-- velocissima, lungo la corsia accesa: "ACE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(220, 240, 60)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, YELLOW)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude
		local M = O + d * math.max(2.5, dist - 4)
		local L = 3.2
		local net = S.part({ size = Vector3.new(10, 2.6, 0.15), color = Color3.fromRGB(30, 30, 35), transp = 0.45, life = L })
		local tape = S.part({ size = Vector3.new(10, 0.3, 0.3), color = c2, life = L })
		local postA = S.part({ size = Vector3.new(0.35, 3.4, 0.35), color = c1, life = L })
		local postB = S.part({ size = Vector3.new(0.35, 3.4, 0.35), color = c1, life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = YELLOW, life = L })
		local st = { up = 0 }
		local function setNet()
			local y = -3 + 3 * st.up
			local F = S.face(M + UP * (1.3 + y), d)
			net.CFrame = F
			tape.CFrame = F * CFrame.new(0, 1.4, 0)
			postA.CFrame = F * CFrame.new(5, 0.4, 0)
			postB.CFrame = F * CFrame.new(-5, 0.4, 0)
		end
		setNet()
		S.anim(0.3, function(a)
			st.up = S.ease.back(a)
			setNet()
		end)
		local T = M + UP * 3.7
		local from = G.pos(u) + UP * 4
		ball.CFrame = CFrame.new(from)
		S.say(u.model, "SERVIZIO!", c1, 0.6)
		S.fly(ball, from, T, 0.4, 2, function()
			if not ball.Parent then
				return
			end
			S.show("label", T + UP * 2, { tx = "TOC!", c = c2, size = 0.8 })
			S.warn(P, 3.6, 1.3, c)
			S.say(T + UP * 3, "NOOO...", c, 0.5)
			-- in bilico sul nastro: rotola di qua e di la'
			S.anim(0.85, function(a)
				local x = math.sin(a * math.pi * 3) * 2.2 * (1 - a * 0.5)
				ball.CFrame = CFrame.new(T + side * x) * CFrame.Angles(0, 0, -x)
			end, function()
				if not (u.alive and ball.Parent) then
					return
				end
				S.say(T + UP * 3, "...SI'!", c, 0.5)
				S.fly(ball, T, P + UP * 1, 0.3, 1.5, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "NET!", c = c1, size = 1.2 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3.6, 8 * k, { knock = 10, up = 10, stun = 0.4, fx = item.fx, bag = bag })
					S.fly(ball, P + UP, P + d * 7 + UP * 0.9, 0.5, 4)
				end)
			end)
		end)
		-- seconda di servizio: corsia accesa, poi la pallina velocissima
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				local a0 = G.pos(u) + UP * 2
				local lane = S.part({ size = Vector3.new(1.4, 0.1, (P - S.ground(a0)).Magnitude), color = c, neon = true, transp = 0.5, life = 0.8,
					cf = CFrame.lookAt((S.ground(a0) + P) / 2 + UP * 0.1, P + UP * 0.1) })
				S.warn(P, 3, 0.65, c)
				S.say(u.model, "SECONDA...", c1, 0.5)
				st.a0 = a0
				st.lane = lane
			end },
			{ 2.4, function()
				if not (u.alive and st.a0) then
					return
				end
				local b2 = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = YELLOW, neon = true, life = 0.6 })
				local seen = {}
				local last = st.a0
				S.anim(0.15, function(a)
					local p = st.a0:Lerp(P + UP * 1.5, a)
					if b2.Parent then
						b2.CFrame = CFrame.new(p)
					end
					S.sweep(u, last, p, 1.8, 6 * k, { knock = 18, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.show("label", P + UP * 7, { tx = "ACE!", c = YELLOW, size = 1.4 })
					S.show("sparkle", P + UP * 2, { c = YELLOW, n = 8 })
					S.fade(b2, 0.2)
				end)
			end },
			{ 2.75, function()
				for _, p in ipairs({ net, tape, postA, postB, ball }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.telT or 0) then
				return
			end
			w.telT = G.now() + 3.5
			G.after(0.1, function()
				go(ps, item)
			end, "racchetta_tennis")
		end,
	}
end
