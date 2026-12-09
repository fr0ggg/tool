-- FATTORINO DELLA PIZZA (stella Q, mount): lo scooter delle consegne sfreccia con la sua scia bollente come
-- sempre. Ogni tanto inchioda vicino al nemico: "UNA PIZZA AL METRO!", il bauletto si apre e ne esce una
-- pizza lunga che non finisce mai, come i fazzoletti di un mago: "UN METRO... CINQUE METRI... DIECI METRI!".
-- La pizza lunghissima trema per aria (il cerchio e' l'avviso), poi gira come il braccio di un cancello e
-- spazza via il nemico: "CONSEGNATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRUST = Color3.fromRGB(225, 175, 105)
	local SAUCE = Color3.fromRGB(200, 45, 35)
	local CHEESE = Color3.fromRGB(255, 248, 220)
	local RED = Color3.fromRGB(215, 50, 40)
	local NM = 5

	local function longPizza(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 40))
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local L = 3.2
		local full = math.clamp((P - me.pos).Magnitude + 3, 8, 22)
		local aim = math.atan2(d.Z, d.X)
		local trunk = S.part({ size = Vector3.new(1.8, 1.4, 1.8), color = cR, life = L })
		local lid = S.part({ size = Vector3.new(1.9, 0.25, 1.9), color = cR, life = L })
		local base = S.part({ size = Vector3.new(1, 0.35, 3), color = CRUST, mat = "Sand", life = L })
		local sauce = S.part({ size = Vector3.new(1, 0.08, 2.4), color = SAUCE, life = L })
		local dots = {}
		for i = 1, NM do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.3, 0.9), color = CHEESE, life = L })
		end
		-- len: quanto e' uscita; ang: verso della pizza (parte di lato, a 90 gradi dal nemico)
		local st = { lid = 0, len = 0.5, ang = aim - 1.7, wob = 0 }
		S.loop(function(dt, tt)
			if not (trunk.Parent and model.Parent) then
				return false
			end
			local back = S.face(me.pos + UP * 2.6 - d * 1.6, d)
			trunk.CFrame = back
			lid.CFrame = back * CFrame.new(0, 0.7, 0.9) * CFrame.Angles(st.lid, 0, 0) * CFrame.new(0, 0.1, -0.9)
			local O = back.Position + UP * 0.9
			local a = st.ang + math.sin(tt * 16) * st.wob
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local mid = O + dir * (st.len / 2)
			local cf = CFrame.lookAt(mid, mid + dir) * CFrame.Angles(0, 0, math.sin(tt * 9) * st.wob)
			base.Size = Vector3.new(3, 0.35, st.len)
			base.CFrame = cf
			sauce.Size = Vector3.new(2.4, 0.08, math.max(0.2, st.len - 0.6))
			sauce.CFrame = cf * CFrame.new(0, 0.2, 0)
			for i = 1, NM do
				local f = (i - 0.5) / NM - 0.5
				dots[i].CFrame = cf * CFrame.new(((i % 2) - 0.5) * 1.1, 0.3, f * (st.len - 0.8))
			end
			return tt < L - 0.05
		end, L)
		S.say(model, "UNA PIZZA AL METRO!", cR, 0.8)
		S.anim(0.25, function(a)
			st.lid = -1.6 * a
		end)
		local words = { { 0.35, "UN METRO..." }, { 0.75, "CINQUE METRI..." }, { 1.15, "DIECI METRI!" } }
		for i = 1, 3 do
			G.after(words[i][1], function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local from = st.len
				S.anim(0.35, function(a)
					st.len = from + (full * i / 3 - from) * S.ease.out(a)
				end)
				S.show("label", me.pos + UP * (5 + i), { tx = words[i][2], c = CRUST, size = 0.7 + i * 0.2 })
			end, "fattorino metro")
		end
		G.after(1.2, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.warn(P, 4, 1.0, c)
			st.wob = 0.06
			S.say(P + UP * 6, "E' TUTTA PER ME?", CHEESE, 0.6)
		end, "fattorino avviso")
		G.after(2.2, function()
			st.wob = 0
			if not (S.alive(rec) and me.alive) then
				return
			end
			local a0 = st.ang
			local hit = false
			S.anim(0.4, function(a)
				st.ang = a0 + 2.2 * a
				if not hit and a >= 0.77 then
					hit = true
					local O = me.pos + UP * 2
					print('DBG', me.pos, P, t.alive and G.pos(t), full, d)
					S.show("label", P + UP * 6, { tx = "CONSEGNATA!", c = cR, size = 1.3 })
					S.shake(P, 0.4)
					S.line(me, O, O + d * (full + 1), 2.6, 10 * k, { knock = 20, up = 8, stun = 0.5, fx = item.fx, bag = rec })
					S.show("props", P + UP * 2, { mode = "ball", c = CHEESE, c2 = SAUCE, n = 8 })
				end
			end)
		end, "fattorino giro")
		G.after(2.8, function()
			S.anim(0.25, function(a)
				st.len = math.max(0.3, full * (1 - a))
			end)
			for _, p in ipairs({ trunk, lid, base, sauce }) do
				S.fade(p, 0.35)
			end
			for i = 1, NM do
				S.fade(dots[i], 0.35)
			end
		end, "fattorino via")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 22,
				pause = 3.2,
				next = G.now() + 0.3,
				fn = function(me, t)
					return longPizza(me, t, rec)
				end,
			}
		end,
	}
end
