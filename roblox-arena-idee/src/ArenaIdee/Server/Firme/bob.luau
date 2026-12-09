-- BOB (stella J, mount): il bob sfreccia come sempre. Ogni tanto si ferma e davanti si alza un canale di
-- ghiaccio con le sponde azzurre (l'avviso). Dietro spuntano i QUATTRO dell'equipaggio col casco che
-- spingono: "UNO! DUE! TRE! SPINGI!", saltano dentro uno dopo l'altro e il bob parte a razzo lungo il
-- canale travolgendo chi c'e'. In fondo "CURVAAA!": inchioda e l'equipaggio vola fuori come birilli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 220, 255)
	local SUIT = Color3.fromRGB(40, 40, 50)
	local WORDS = { "UNO!", "DUE!", "TRE!", "SPINGI!" }

	local function push(me, t, rec)
		local model = me.model
		if me.spinta or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local helmet = item.colors[1] or Color3.fromRGB(220, 40, 40)
		local c = G.fxColor(item.fx, ICE)
		me.spinta = true
		me.dash = nil
		S.hold(me, 2.8)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local E = S.ground(P + d * 10)
		local L = (E - O).Magnitude
		local mid = O + d * (L / 2)
		-- il canale di ghiaccio
		S.part({ size = Vector3.new(5, 0.1, L), cf = S.face(mid + UP * 0.07, d), color = c, neon = true, transp = 0.6, life = 1.9 })
		for s = -1, 1, 2 do
			S.part({ size = Vector3.new(0.6, 1.4, L), cf = S.face(mid + side * (2.8 * s) + UP * 0.7, d), color = ICE, mat = "Ice", transp = 0.35, life = 1.9 })
		end
		-- l'equipaggio: corpo e casco
		local crew = {}
		for i = 1, 4 do
			crew[i] = { body = S.part({ size = Vector3.new(0.9, 1.6, 0.7), color = SUIT, life = 3 }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = helmet, life = 3 }), seat = 0 }
		end
		local st = { pos = O, run = 0, follow = true }
		S.loop(function(dt, tt)
			if not (crew[1].body.Parent and me.alive and st.follow) or tt > 2.8 then
				return false
			end
			st.run = st.run + dt * 12
			local g = S.ground(me.pos)
			for i = 1, 4 do
				local q = crew[i]
				local behind = g - d * (2.6 + (i - 1) * 1.2) + side * ((i % 2 == 0) and 0.6 or -0.6) + UP * (1.2 + math.abs(math.sin(st.run + i)) * 0.3)
				local seat = g + d * (1.4 - (i - 1) * 0.9) + UP * 1.9
				local p = behind:Lerp(seat, q.seat) + UP * (2.5 * 4 * q.seat * (1 - q.seat))
				q.body.CFrame = S.face(p, d) * CFrame.Angles(-0.4 * (1 - q.seat), 0, 0)
				q.head.CFrame = CFrame.new(p + UP * 1.2 + d * 0.3 * (1 - q.seat))
			end
			return true
		end, 2.9)
		for i = 1, 4 do
			G.after((i - 1) * 0.25, function()
				if me.alive and S.alive(rec) then
					S.say(crew[i].head, WORDS[i], (i == 4) and c or helmet, 0.4)
				end
			end, "bob conta")
		end
		-- spingono piano, poi saltano dentro uno alla volta
		S.anim(0.8, function(a)
			if me.alive then
				me.pos = S.ground(O + d * (2.5 * a * a))
			end
		end)
		for i = 1, 4 do
			G.after(0.7 + (4 - i) * 0.07, function()
				local q = crew[i]
				S.anim(0.2, function(a)
					q.seat = a
				end)
			end, "bob salto")
		end
		G.after(1.05, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local A = S.ground(me.pos)
			local seen, last = {}, A + UP * 2
			S.anim(0.45, function(a)
				if not me.alive then
					return
				end
				local cur = A:Lerp(E, a * a)
				me.pos = S.ground(cur)
				me.facing = d
				S.sweep(me, last, cur + UP * 2, 2.8, 11 * k, { knock = 30, up = 14, slow = 1.5, fx = item.fx, bag = rec }, seen)
				last = cur + UP * 2
			end, function()
				st.follow = false
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", E + UP * 6, { tx = "CURVAAA!", c = c, size = 1.3 })
				S.show("smoke", E, { c = Color3.new(1, 1, 1), n = 6, r = 3 })
				for i = 1, 4 do
					local q = crew[i]
					local to = S.ground(E + side * ((i - 2.5) * 2.6) + d * (2 + math.random() * 3)) + UP * 0.6
					S.fly(q.body, q.body.Position, to, 0.6, 5, function()
						S.fade(q.body, 0.4)
					end, 2)
					S.fly(q.head, q.head.Position, to + UP * 0.9, 0.6, 5, function()
						S.fade(q.head, 0.4)
					end, 2)
				end
			end)
		end, "bob corsa")
		G.after(2.8, function()
			me.spinta = nil
		end, "bob fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 32, pause = 2.6, next = G.now() + 0.4, fn = function(me, t)
				return push(me, t, rec)
			end }
		end,
	}
end
