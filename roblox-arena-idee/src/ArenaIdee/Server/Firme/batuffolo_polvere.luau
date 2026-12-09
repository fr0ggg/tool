-- BATUFFOLO DI POLVERE (stella N, summon): i batuffoli escono da sotto il letto e si appiccicano come
-- sempre. Ogni tanto uno saltella davanti al nemico, gli spuntano due orecchie da coniglietto e due occhioni
-- lucidi: "PUCCI PUCCI?". Cuoricini (il cerchio e' l'avviso) e il nemico si ferma incantato a guardarlo...
-- poi il batuffolo si scrolla tutto: "PUFF!", una nuvola di polvere in faccia. "ERA SOLO POLVERE!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local DUST = Color3.fromRGB(170, 165, 160)
	local EYE = Color3.fromRGB(25, 25, 30)

	local function cute(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		if rec.pucci and G.now() < rec.pucci then
			return false
		end
		rec.pucci = G.now() + 3
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[2] or DUST
		local c = G.fxColor(item.fx, DUST)
		S.hold(me, 2.4)
		-- saltello davanti al nemico
		local from = me.pos
		local d = G.flatDir(G.pos(t), from)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local spotP = S.ground(G.pos(t) + d * 3)
		S.anim(0.3, function(a)
			if me.alive then
				me.pos = from:Lerp(spotP, a) + UP * (2 * 4 * a * (1 - a))
			end
		end)
		me.facing = -d
		local ears, eyes = {}, {}
		for i = 1, 2 do
			ears[i] = S.part({ size = Vector3.new(0.35, 1.4, 0.25), color = cF, mat = "Fabric", life = 2.5 })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = 2.5 })
		end
		local st = { eye = 0.3, wig = 0 }
		S.loop(function(dt, tt)
			if not (model.Parent and ears[1].Parent and me.alive) then
				for i = 1, 2 do
					S.remove(ears[i])
					S.remove(eyes[i])
				end
				return false
			end
			local h = S.height(model)
			local base = S.face(me.pos, me.facing or -d)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				ears[i].CFrame = base * CFrame.new(s * 0.4, h + 0.5, 0) * CFrame.Angles(0, 0, s * (0.25 + math.sin(tt * 12 + i) * st.wig))
				eyes[i].Size = Vector3.new(1, 1, 0.6) * st.eye
				eyes[i].CFrame = base * CFrame.new(s * 0.35, h * 0.6, -h * 0.45)
			end
			return true
		end, 2.5)
		-- occhioni e cuoricini: avviso
		local P
		G.after(0.3, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			S.anim(0.3, function(a)
				st.eye = 0.3 + 0.5 * S.ease.back(a)
			end)
			S.say(model, "PUCCI PUCCI?", PINK, 0.8)
			S.warn(P, 3, 0.7, PINK)
			S.show("glyphs", P + UP * 4, { tx = "<3", c = PINK, mode = "rise", n = 4 })
		end, "batuffolo occhioni")
		G.after(0.9, function()
			if not (me.alive and S.alive(rec) and P) then
				return
			end
			local _, list = S.hit(me, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
			for j = 1, #list do
				S.status(list[j].u, "charm", 0.8)
			end
			st.wig = 0.5
			S.say(model, "...", cF, 0.5)
			S.warn(P, 3.4, 0.55, DUST)
		end, "batuffolo incanto")
		-- si scrolla: nuvola di polvere in faccia
		G.after(1.5, function()
			if not (me.alive and S.alive(rec) and P) then
				return
			end
			local Q = S.ground(t.alive and G.pos(t) or P)
			if (Q - P).Magnitude > 4 then
				Q = P
			end
			st.eye = 0.3
			S.show("label", Q + UP * 5, { tx = "PUFF!", c = cF, size = 1.2 })
			S.show("smoke", Q + UP * 2, { c = DUST, n = 10, r = 3 })
			S.fx("poof", { c = c, pos = Q + UP * 2, r = 3.4 })
			local _, list = S.hit(me, Q, 3.4, 6 * k, { knock = 14, fx = item.fx, bag = rec })
			for j = 1, #list do
				S.status(list[j].u, "confuse", 1.5)
			end
			S.say(model, "ERA SOLO POLVERE!", cF, 0.8)
		end, "batuffolo puff")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5,
				range = 24,
				pause = 2.4,
				fn = function(me, t)
					return cute(me, t, rec)
				end,
			}
		end,
	}
end
