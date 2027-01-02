-- CARRELLO DEI DIM SUM (stella S, mount): il carrello lanciato a tutta velocita' tra i tavoli resta. Ogni
-- tanto inchioda, "CHI NE VUOLE?", e sei cestini di bambu' volano giu' dal ripiano e si posano in cerchio
-- attorno al nemico (il cerchio a terra e' l'avviso). Uno dopo l'altro alzano il coperchio per sbirciare,
-- "CUCU'!", e fanno l'ola tutt'attorno; poi tutti insieme si spalancano, "PUFF!": da ogni cestino parte uno
-- sbuffo di vapore tiepido verso il centro che lo sbalza in alto. I cestini tornano a bordo: "ALTRO GIRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAMBOO = Color3.fromRGB(215, 180, 110)
	local LID = Color3.fromRGB(190, 150, 85)
	local STEAM = Color3.fromRGB(250, 250, 250)
	local N = 6
	local RAD = 4.6

	local function serve(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[3] or BAMBOO
		local c2 = item.colors[1] or Color3.fromRGB(200, 50, 50)
		local c = G.fxColor(item.fx, c2)
		S.hold(me, 3)
		local A = me.pos + UP * 3
		local P = S.ground(G.pos(t))
		local L = 3.1
		local bs = {}
		for i = 1, N do
			local an = i * math.pi * 2 / N
			local o = Vector3.new(math.cos(an), 0, math.sin(an))
			bs[i] = {
				o = o, tg = Vector3.new(-o.Z, 0, o.X), to = P + o * RAD + UP * 0.6, th = 0,
				body = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.4, 2.4), color = c1, mat = "Wood", life = L }),
				lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = LID, mat = "Wood", life = L }),
			}
		end
		-- f = volo dal carrello al cerchio (0..1), lo stesso all'indietro per tornare
		local st = { f = 0 }
		S.loop(function()
			if not bs[1].body.Parent then
				return false
			end
			for i = 1, N do
				local b = bs[i]
				local a = math.clamp(st.f * 1.6 - (i - 1) * 0.12, 0, 1)
				local p = A:Lerp(b.to, a) + UP * (5 * a * (1 - a))
				b.body.CFrame = CFrame.fromMatrix(p, UP, b.tg)
				local hinge = p + UP * 0.7 + b.o * 1.2
				local dirc = -b.o * math.cos(b.th) + UP * math.sin(b.th)
				local n = UP * math.cos(b.th) + b.o * math.sin(b.th)
				b.lid.CFrame = CFrame.fromMatrix(hinge + dirc * 1.2, n, b.tg)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "CHI NE VUOLE?", c2, 0.8)
		S.anim(0.6, function(a)
			st.f = a
		end)
		S.warn(P, 3.6, 1.55, c)
		local function lidTo(b, to, time)
			local from = b.th
			S.anim(time, function(a)
				b.th = from + (to - from) * a
			end)
		end
		for i = 1, N do
			G.after(0.65 + i * 0.1, function()
				lidTo(bs[i], 1.2, 0.1)
				G.after(0.15, function()
					lidTo(bs[i], 0, 0.1)
				end, "dim sum ola")
			end, "dim sum sbircia")
		end
		S.seq({
			{ 0.8, function()
				S.show("label", P + UP * 6, { tx = "CUCU'!", c = c1, size = 0.9 })
			end },
			{ 1.45, function()
				for i = 1, N do
					lidTo(bs[i], 1.9, 0.12)
				end
			end },
			{ 1.55, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				for i = 1, N do
					local puff = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = STEAM, transp = 0.4, life = 0.6 })
					S.fly(puff, bs[i].to + UP * 1.2, P + UP * 1.5, 0.3, 1)
					S.fade(puff, 0.5)
				end
				S.show("smoke", P + UP * 2, { c = STEAM, n = 6 })
				S.show("label", P + UP * 7, { tx = "PUFF!", c = c2, size = 1.3 })
				S.hit(me, P, 3.6, 10 * k, { knock = 6, up = 22, fx = item.fx, bag = rec })
			end },
			{ 2.1, function()
				for i = 1, N do
					lidTo(bs[i], 0, 0.15)
				end
				S.anim(0.6, function(a)
					st.f = 1 - a
				end)
				if model.Parent then
					S.say(model, "ALTRO GIRO!", c1, 0.7)
				end
			end },
			{ 2.7, function()
				for i = 1, N do
					S.fade(bs[i].body, 0.25)
					S.fade(bs[i].lid, 0.25)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return serve(me, t, rec)
				end,
			}
		end,
	}
end
