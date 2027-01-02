-- EMOJI (stella E, creature): prima compare una faccina gialla gigante che fa "POP!" e si divide nelle
-- faccine dello sciame, ognuna con il suo umore. Quella che RIDE ("AHAHAH!") salta ad arco sulla testa del
-- nemico e ci rimbalza sopra. Quella ARRABBIATA diventa rossa, digrigna due file di denti e scatta a
-- mordere ("GNAM!"). Quella col SUDORE FREDDO gocciola e, spaventata, esplode in un brivido di gelo che
-- congela per un attimo chi le sta vicino. Ogni mossa ha il suo cerchio d'avviso prima del colpo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 215, 40)
	local RED = Color3.fromRGB(230, 40, 30)
	local ICE = Color3.fromRGB(120, 200, 255)

	-- RIDE: salto ad arco sul nemico
	local function laugh(me, t, rec, k)
		local at = S.ground(G.pos(t))
		S.hold(me, 1.4)
		S.say(me.model, "AHAHAH!", YEL, 1)
		S.show("glyphs", me.model, { tx = "HA", c = YEL, mode = "rise", dur = 1 })
		S.warn(at, 3, 0.6, YEL)
		local from = me.pos
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(at, a))
				me.hover = 9 * 4 * a * (1 - a) + (a > 0.9 and 4 or 0)
			end
		end, function()
			if me.alive and S.alive(rec) then
				S.hit(me, at, 3, 4 * k, { knock = 8, up = 18, fx = rec.item.fx, bag = rec })
				S.show("label", at + UP * 6, { tx = "BOING!", c = YEL, size = 0.7 })
				S.anim(0.4, function(a)
					me.hover = 4 * (1 - a) + 3 * math.sin(a * math.pi)
				end, function()
					me.hover = 0
				end)
			end
		end)
	end

	-- ARRABBIATA: diventa rossa e morde
	local function angry(me, t, rec, k)
		local at = S.ground(G.pos(t))
		S.hold(me, 1.2)
		S.show("tint", me.model, { c = RED, dur = 1.2 })
		S.say(me.model, "GRRR!", RED, 0.7)
		S.warn(at, 2.8, 0.6, RED)
		local up = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.5, 0.6), color = Color3.new(1, 1, 1), life = 1.2 })
		local dn = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.5, 0.6), color = Color3.new(1, 1, 1), life = 1.2 })
		local from = me.pos
		S.anim(0.85, function(a)
			if not me.alive then
				return
			end
			if a > 0.7 then
				me.pos = S.ground(from:Lerp(at, (a - 0.7) / 0.3))
			end
			local d = G.flatDir(me.pos, at)
			local gap = (a < 0.7) and (0.3 + 0.4 * math.abs(math.sin(a * 20))) or 0.6 * (1 - (a - 0.7) / 0.3)
			local base = S.face(me.pos + UP * 1.5 + d * 1.2, d)
			up.CFrame = base * CFrame.new(0, gap, 0) * CFrame.Angles(math.pi, 0, 0)
			dn.CFrame = base * CFrame.new(0, -gap, 0)
		end, function()
			if me.alive and S.alive(rec) then
				S.hit(me, at, 2.8, 6 * k, { knock = 25, fx = rec.item.fx, bag = rec })
				S.show("label", at + UP * 5, { tx = "GNAM!", c = RED, size = 0.8 })
			end
		end)
	end

	-- SUDORE FREDDO: gocce e brivido di gelo
	local function sweat(me, t, rec, k)
		local at = S.ground(me.pos)
		S.hold(me, 1.2)
		S.say(me.model, "GLOM...", ICE, 0.8)
		S.warn(at, 5, 0.7, ICE)
		for i = 1, 3 do
			local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.6, 0.4), color = ICE, neon = true, life = 0.8 })
			local p0 = me.pos + UP * 2.5 + Vector3.new(math.cos(i * 2) * 0.8, 0, math.sin(i * 2) * 0.8)
			S.fly(drop, p0, S.ground(p0) + UP * 0.2, 0.6, 0.5)
		end
		S.seq({ { 0.7, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.fx("nova", { pos = at + UP, r = 5, c = ICE })
			S.show("label", at + UP * 5, { tx = "BRRR!", c = ICE, size = 0.7 })
			local _, list = S.hit(me, at, 5, 3 * k, { knock = 5, fx = rec.item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "freeze", 0.8, 1, me)
			end
		end } })
	end

	local MOODS = { laugh, angry, sweat }
	local RANGE = { 22, 14, 6 }

	return {
		onSpawn = function(rec)
			local units = rec.units or {}
			local u1 = units[1]
			if not (u1 and u1.pos) then
				return
			end
			local big = S.model(rec.item, { height = 4.5 })
			S.place(big, CFrame.new(u1.pos + UP * 4))
			S.grow(big, 0.4, 1, 0.3)
			S.say(big, ":D", YEL, 0.5)
			S.seq({ { 0.45, function()
				S.remove(big)
				S.fx("poof", { pos = u1.pos + UP * 4, r = 4, c = YEL })
				S.show("label", u1.pos + UP * 7, { tx = "POP!", c = YEL })
				S.show("confetti", u1.pos + UP * 4, { c = YEL, c2 = Color3.fromRGB(255, 140, 190), n = 20 })
			end } })
		end,
		onUnit = function(u, rec)
			rec.emoN = (rec.emoN or 0) + 1
			local idx = (rec.emoN - 1) % 3 + 1
			local fn = MOODS[idx]
			local k = S.mul(rec.item)
			u.special = {
				every = 4,
				range = RANGE[idx],
				pause = 1.2,
				next = G.now() + 0.4 + idx * 0.2,
				fn = function(me, t)
					if not (t and t.alive and me.model and me.model.Parent) then
						return false
					end
					fn(me, t, rec, k)
					return true
				end,
			}
		end,
	}
end
