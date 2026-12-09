-- MOSTRO DELLA PALUDE (stella L, summon): il blob di fango abbraccia e smelma come sempre. Ogni tanto fa
-- "DIVIDIAMOCI!" e si squaglia nella sua pozzanghera: ne saltano fuori TRE MOSTRICIATTOLI di fango che si
-- piazzano attorno al nemico. A turno gli saltano addosso, "BLIP!", "BLOP!", "BLUP!" (il cerchio e'
-- l'avviso), e tornano al loro posto. Poi "TUTTI INSIEME!": balzano su di lui nello stesso momento e si
-- rifondono nel mostro grande, che rispunta proprio li' e lo lascia tutto appiccicato: "RIUNITI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(90, 100, 50)
	local SLIME = Color3.fromRGB(150, 230, 60)
	local WORDS = { "BLIP!", "BLOP!", "BLUP!" }

	local function split(me, t, rec)
		local model = me.model
		if me.palude or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[2] or MUD
		local c = G.fxColor(item.fx, item.colors[3] or SLIME)
		me.palude = true
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local O = S.ground(me.pos)
		local h0 = me.hover or 0
		local hh = (me.height or 5) + 1
		local L = 3.8
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = cM, transp = 0.15, life = L })
		local blobs = {}
		for i = 1, 3 do
			blobs[i] = {
				body = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.5, 1.8), color = cM, transp = 1, life = L }),
				eye = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = Color3.new(1, 1, 1), transp = 1, life = L }),
				pos = O,
			}
		end
		local st = { pr = 0, pp = O }
		S.loop(function(dt, tt)
			if not puddle.Parent then
				return false
			end
			local r = st.pr * (1 + 0.06 * math.sin(tt * 12))
			puddle.Size = Vector3.new(0.2, math.max(0.1, r), math.max(0.1, r))
			puddle.CFrame = CFrame.new(st.pp + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				local b = blobs[i]
				local sq = 1 + 0.12 * math.sin(tt * 10 + i)
				b.body.Size = Vector3.new(1.8 * sq, 1.5 / sq, 1.8 * sq)
				b.body.CFrame = CFrame.new(b.pos + UP * 0.75)
				b.eye.CFrame = CFrame.lookAt(b.pos + UP * 1.2, P + UP * 1.2) * CFrame.new(0, 0, -0.75)
			end
			return S.alive(rec)
		end, L)
		local function hop(b, to, dur, arc, done)
			local from = b.pos
			S.anim(dur, function(a)
				b.pos = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
			end, done)
		end
		S.say(model, "DIVIDIAMOCI!", cM, 0.6)
		S.anim(0.4, function(a)
			st.pr = 6 * a
			if me.alive then
				me.hover = h0 - hh * a
			end
		end)
		local spots = {}
		local a0 = math.random() * math.pi * 2
		for i = 1, 3 do
			local a = a0 + (i - 1) * math.pi * 2 / 3
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5)
		end
		G.after(0.4, function()
			for i = 1, 3 do
				local b = blobs[i]
				b.body.Transparency = 0.05
				b.eye.Transparency = 0
				hop(b, spots[i], 0.45, 4)
			end
			S.show("glyphs", O + UP * 2, { tx = "o", c = cM, n = 6, mode = "burst" })
		end, "palude divisi")
		G.after(0.85, function()
			if t.alive then
				P = S.ground(G.pos(t))
			end
			S.warn(P, 3, 1.25, c)
		end, "palude avviso")
		for i = 1, 3 do
			G.after(0.95 + (i - 1) * 0.35, function()
				local b = blobs[i]
				if not (me.alive and S.alive(rec)) then
					return
				end
				hop(b, P, 0.35, 3, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 4, { tx = WORDS[i], c = c, size = 0.8 })
					S.hit(me, P, 3, 2.5 * k, { knock = 4, slow = 0.8, fx = item.fx, bag = rec })
					hop(b, spots[i], 0.25, 2)
				end)
			end, "palude salto")
		end
		S.seq({
			{ 2.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.say(P + UP * 6, "TUTTI INSIEME!", cM, 0.6)
				S.warn(P, 4, 0.65, c)
				-- intanto la pozzanghera del mostro scivola sotto terra fino a lui
				local from = st.pp
				S.anim(0.6, function(a)
					st.pp = from:Lerp(P, a)
					if me.alive then
						me.pos = st.pp
					end
				end)
			end },
			{ 2.4, function()
				for i = 1, 3 do
					hop(blobs[i], P, 0.3, 3)
				end
			end },
			{ 2.7, function()
				for i = 1, 3 do
					S.remove(blobs[i].body)
					S.remove(blobs[i].eye)
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 8, { tx = "RIUNITI!", c = c, size = 1.3 })
				S.fx("geyser", { c = cM, pos = P, r = 4 })
				local _, list = S.hit(me, P, 4, 6 * k, { knock = 10, up = 10, slow = 2, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1, 1, me)
				end
				S.anim(0.35, function(a)
					if me.alive then
						me.hover = h0 - hh * (1 - S.ease.back(a))
					end
				end, function()
					me.hover = h0
				end)
				S.anim(0.4, function(a)
					st.pr = 6 * (1 - a)
				end)
			end },
			{ 3.2, function()
				S.remove(puddle)
				me.palude = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 28, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return split(me, t, rec)
			end }
		end,
	}
end
