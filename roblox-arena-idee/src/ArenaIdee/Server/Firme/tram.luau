-- TRAM (stella H, cavalcatura): corre e fulmina come sempre. Ogni tanto inchioda, "DLIN DLIN! PRECEDENZA!",
-- e il PANTOGRAFO sul tetto si apre di lato come un braccio a fisarmonica con la campanella del tram in
-- punta. Il braccio si allunga a scatti fino al nemico (il cerchio e' l'avviso) e gli suona la campanella
-- proprio sotto il naso, "DLIN DLIN DLIN!", che lo lascia stordito. Poi si ritira un poco, prende la
-- carica e scatta di nuovo fuori tutto d'un colpo: "DLON!", e lo spinge fuori dai binari.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local DARK = Color3.fromRGB(45, 45, 50)
	local N, BAR = 4, 8

	local function bell(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local band = item.colors[1] or Color3.fromRGB(255, 130, 30)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 2.6)
		S.say(model, "DLIN DLIN! PRECEDENZA!", band, 0.9)
		local L = 2.7
		local h = S.height(model)
		local bars = {}
		for i = 1, N * 2 do
			bars[i] = S.part({ size = Vector3.new(0.25, 0.25, BAR), color = DARK, mat = "Metal", life = L })
		end
		local cup = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GOLD, mat = "Metal", life = L })
		local clap = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = DARK, life = L })
		local st = { ext = 0.3, ring = 0, P = S.ground(G.pos(t)) }
		local function origin()
			return S.cf(model).Position + UP * h
		end
		S.loop(function(dt, tt)
			if not (cup.Parent and model.Parent) then
				return false
			end
			local O = origin()
			local T = st.P + UP * 3
			local dir = (T - O)
			local full = math.max(2, dir.Magnitude - 1.2)
			dir = dir.Unit
			local seg = math.min(BAR * 0.98, full * st.ext / N)
			local th = math.acos(seg / BAR)
			for i = 1, N do
				local ctr = O + dir * (seg * (i - 0.5))
				local base = CFrame.lookAt(ctr, ctr + dir)
				bars[i * 2 - 1].CFrame = base * CFrame.Angles(th, 0, 0)
				bars[i * 2].CFrame = base * CFrame.Angles(-th, 0, 0)
			end
			local tip = O + dir * (seg * N)
			local shake = math.sin(tt * 50) * 0.5 * st.ring
			cup.CFrame = CFrame.new(tip + Vector3.new(shake, 0.4, 0))
			clap.CFrame = CFrame.new(tip + Vector3.new(-shake * 1.6, -0.5, 0))
			return tt < L - 0.1
		end, L)
		local function reach(to, time)
			local from = st.ext
			S.anim(time, function(a)
				st.ext = from + (to - from) * a
			end)
		end
		S.warn(st.P, 3, 0.75, c)
		S.seq({
			{ 0.55, function()
				reach(1, 0.25)
			end },
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.ring = 1
				S.show("label", st.P + UP * 7, { tx = "DLIN DLIN DLIN!", c = GOLD, size = 1 })
				S.show("ring", st.P + UP * 3, { c = c, r = 3, dur = 0.4 })
				S.hit(me, st.P, 3, 3 * k, { knock = 2, stun = 0.8, fx = item.fx, bag = rec })
			end },
			{ 1.2, function()
				st.ring = 0
				reach(0.45, 0.3)
				if t.alive then
					st.P = S.ground(G.pos(t))
				end
				S.say(cup, "...E ORA LARGO!", band, 0.6)
				S.warn(st.P, 3.5, 0.7, c)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				reach(1, 0.12)
				st.ring = 1
				S.show("label", st.P + UP * 7, { tx = "DLON!", c = band, size = 1.4 })
				S.fx("pulse", { c = c, pos = st.P + UP, r = 3.5 })
				S.hit(me, st.P, 3.5, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.2, function()
				st.ring = 0
				reach(0.3, 0.25)
			end },
			{ 2.45, function()
				for i = 1, #bars do
					S.fade(bars[i], 0.2)
				end
				S.fade(cup, 0.2)
				S.fade(clap, 0.2)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return bell(me, t, rec)
				end,
			}
		end,
	}
end
