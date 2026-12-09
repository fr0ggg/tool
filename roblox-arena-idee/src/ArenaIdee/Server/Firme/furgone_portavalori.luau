-- FURGONE PORTAVALORI (stella J, mount): il furgone blindato travolge e fa piovere monete come sempre.
-- Ogni tanto prende una "BUCA!": fa un balzo, gira il sedere verso il nemico e i portelloni dietro si
-- spalancano. Ne esce un SACCO DI MONETE che rimbalza tre volte (ogni rimbalzo ha il suo cerchio) e si
-- ferma sul nemico: "TIC... TIC..." e' il pacco antifurto! "SPLAT!": esplode in inchiostro blu e monete,
-- e chi c'era resta tutto "MACCHIATO!" e rallentato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(40, 90, 230)
	local SACK = Color3.fromRGB(200, 180, 140)

	local function pothole(me, t, rec)
		local model = me.model
		if me.buca or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local gold = item.colors[2] or Color3.fromRGB(240, 190, 50)
		local grey = item.colors[1] or Color3.fromRGB(70, 70, 75)
		local c = G.fxColor(item.fx, gold)
		me.buca = true
		me.dash = nil
		S.hold(me, 2.8)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		me.facing = -d
		local H = S.height(model)
		local rear = O + d * (H * 0.9)
		local B1, B2 = O:Lerp(P, 0.45), O:Lerp(P, 0.72)
		-- i due portelloni dietro (si aprono di lato)
		local doors = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			doors[i] = { s = s, p = S.part({ size = Vector3.new(1.3, H * 0.7, 0.2), color = grey, mat = "Metal", life = 2.9 }) }
		end
		local st = { open = 0 }
		S.loop(function(dt, tt)
			if not (doors[1].p.Parent and me.alive) or tt > 2.8 then
				return false
			end
			local g = S.ground(me.pos) + d * (H * 0.8)
			for i = 1, 2 do
				local q = doors[i]
				local hinge = g + side * (1.3 * q.s) + UP * (H * 0.45)
				q.p.CFrame = S.face(hinge, side * q.s) * CFrame.Angles(0, -q.s * st.open * 1.9 + math.pi / 2, 0) * CFrame.new(-0.65 * q.s, 0, 0)
			end
			return true
		end, 2.9)
		S.say(model, "BUCA!", grey, 0.6)
		S.anim(0.3, function(a)
			if me.alive then
				me.pos = S.ground(O) + UP * (1.6 * math.sin(a * math.pi))
			end
		end)
		S.warn(B1, 2.2, 0.75, c)
		S.warn(B2, 2.2, 1.15, c)
		S.warn(P, 3.8, 2.2, INK)
		local sack = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = SACK, mat = "Fabric", life = 2.6, cf = CFrame.new(rear + UP * 2) })
		local function bounce(at, from, to, word, dmg)
			G.after(at, function()
				if not (sack.Parent and me.alive and S.alive(rec)) then
					return
				end
				S.fly(sack, from + UP * 1.1, to + UP * 1.1, 0.4, 4, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", to + UP * 4, { tx = word, c = gold, size = 0.8 })
					S.show("props", to + UP, { mode = "cyl", c = gold, n = 4, size = 0.4 })
					if dmg > 0 then
						S.hit(me, to, 2.2, dmg, { knock = 8, fx = item.fx, bag = rec })
					end
				end, 1)
			end, "portavalori sacco")
		end
		G.after(0.3, function()
			st.open = 1
		end, "portavalori porte")
		bounce(0.35, rear, B1, "BONK!", 3 * k)
		bounce(0.75, B1, B2, "BONK!", 3 * k)
		bounce(1.15, B2, P, "TOC!", 0)
		G.after(1.6, function()
			if sack.Parent then
				S.say(sack, "TIC... TIC...", INK, 0.6)
			end
		end, "portavalori tic")
		G.after(2.2, function()
			S.remove(sack)
			st.open = 0
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = "SPLAT!", c = INK, size = 1.3 })
			S.show("smoke", P + UP * 2, { c = INK, n = 8, r = 4 })
			S.show("props", P + UP * 2, { mode = "cyl", c = gold, n = 12, size = 0.5 })
			S.fx("coins", { pos = P })
			local n = S.hit(me, P, 3.8, 10 * k, { knock = 20, slow = 2.5, fx = item.fx, bag = rec })
			if n and n > 0 then
				S.say(P + UP * 3, "MACCHIATO!", INK, 0.9)
			end
		end, "portavalori splat")
		G.after(2.8, function()
			me.buca = nil
		end, "portavalori fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.6, next = G.now() + 0.4, fn = function(me, t)
				return pothole(me, t, rec)
			end }
		end,
	}
end
