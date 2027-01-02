-- ORRORE ABISSALE (stella J, summon): il mostrone tentacolare avanza piano e picchia come sempre. Ogni
-- tanto alza la testa e gorgoglia "BLUB... GLUB..." e attorno al nemico spunta un girotondo di OCCHIONI
-- buffi che fluttuano e lo fissano tutti insieme ("OCCHIO... OCCHIO..."). Sotto si accende il cerchio,
-- gli occhioni sbattono le palpebre due volte in coro e poi "BLINK!": si tuffano tutti su di lui e
-- scoppiano in coriandoli viola. Chi li ha guardati troppo resta confuso e gira a vuoto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local PUPIL = Color3.fromRGB(20, 15, 30)
	local VIOLET = Color3.fromRGB(170, 70, 255)
	local N = 7
	local R = 6

	local function stare(me, t, rec)
		if rec.eyeBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or VIOLET)
		rec.eyeBusy = true
		S.hold(me, 2.2)
		S.pose(me.model, "Head", CFrame.Angles(-0.35, 0, 0), 0.3)
		S.say(me.model, "BLUB... GLUB...", c, 0.9)
		local eyes = {}
		for i = 1, N do
			eyes[i] = {
				S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = WHITE, life = 2.2 }),
				S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = PUPIL, life = 2.2 }),
			}
		end
		local st = { grow = 0, r = R, lid = 1, center = S.ground(G.pos(t)), locked = false }
		S.loop(function(dt, tt)
			if not eyes[1][1].Parent then
				return false
			end
			if not st.locked and t.alive then
				st.center = S.ground(G.pos(t))
			end
			local look = st.center + UP * 2.5
			for i = 1, N do
				local ang = tt * 0.8 + (i - 1) / N * math.pi * 2
				local p = st.center + Vector3.new(math.cos(ang) * st.r, 3.2 + math.sin(tt * 4 + i) * 0.4, math.sin(ang) * st.r)
				local s = 1.5 * st.grow
				local wball, pup = eyes[i][1], eyes[i][2]
				-- palpebra chiusa: l'occhio diventa del colore del mostro e la pupilla sparisce
				wball.Size = Vector3.new(math.max(0.1, s), math.max(0.1, s), math.max(0.1, s))
				wball.Color = (st.lid < 0.5) and c or WHITE
				wball.CFrame = CFrame.new(p)
				local toward = look - p
				if toward.Magnitude > 0.01 then
					toward = toward.Unit
				end
				local ps = math.max(0.05, 0.65 * st.grow * st.lid)
				pup.Size = Vector3.new(ps, ps, ps)
				pup.CFrame = CFrame.new(p + toward * 0.55 * s)
			end
			return true
		end, 2.2)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		local function blink(at)
			S.seq({
				{ at, function()
					st.lid = 0.1
				end },
				{ at + 0.12, function()
					st.lid = 1
				end },
			})
		end
		S.seq({
			{ 0.3, function()
				S.show("label", st.center + UP * 7, { tx = "OCCHIO... OCCHIO...", c = c, size = 0.8 })
			end },
			-- avviso: il cerchio non si muove piu'
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.locked = true
				S.warn(st.center, 3.5, 0.8, c)
				S.show("ring", st.center + UP * 0.3, { c = c, r = 3.5, dur = 0.8 })
			end },
			-- BLINK! tutti dentro
			{ 1.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local P = st.center
				S.anim(0.18, function(a)
					st.r = R * (1 - a)
				end, function()
					S.show("label", P + UP * 6, { tx = "BLINK!", c = WHITE, size = 1.3 })
					S.show("confetti", P + UP * 3, { c = c, c2 = WHITE, n = 14 })
					local _, list = S.hit(me, P, 3.5, 8 * k, { knock = 14, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1.5, 1, me)
						S.show("glyphs", list[j].u, { tx = "@", c = c, n = 5, mode = "swirl" })
					end
					for i = 1, N do
						S.remove(eyes[i][1])
						S.remove(eyes[i][2])
					end
				end)
			end },
			{ 2, function()
				rec.eyeBusy = nil
				if me.model and me.model.Parent then
					S.pose(me.model, "Head", CFrame.new(), 0.3)
				end
			end },
		})
		blink(0.95)
		blink(1.3)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 40,
				pause = 2.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return stare(me, t, rec)
				end,
			}
		end,
	}
end
