-- AMICIZIA (stella R, summon): arriva il tuo migliore amico e ti cura durante la lotta, come sempre. In piu'
-- ogni tanto il tuo amico tira fuori un TANDEM, la bici a due posti: "DRIN DRIN! FACCIAMO UN GIRO!". Pedala
-- a tutta birra dritto attraverso il nemico (il cerchio e' l'avviso), "UN PASSAGGIO?", fa inversione con
-- una sgommata e ripassa di nuovo, "ANCORA UN GIRO!". Alla fine scampanella felice: "AMICI PER SEMPRE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 70, 70)
	local DARK = Color3.fromRGB(40, 40, 45)

	local function tandem(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[1] or RED
		local cS = item.colors[2] or Color3.fromRGB(80, 140, 255)
		local c = G.fxColor(item.fx, cF)
		S.hold(me, 3)
		local L = 3.1
		local wheel = { S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = DARK, life = L }), S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = DARK, life = L }) }
		local bar = S.part({ size = Vector3.new(0.4, 0.4, 5), color = cF, life = L })
		local seats = { S.part({ size = Vector3.new(0.8, 0.3, 1.1), color = cS, life = L }), S.part({ size = Vector3.new(0.8, 0.3, 1.1), color = cS, life = L }) }
		local bell = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 220, 80), life = L })
		local st = { dir = G.flatDir(me.pos, G.pos(t)), roll = 0, prev = nil }
		if st.dir.Magnitude < 0.1 then
			st.dir = Vector3.new(0, 0, 1)
		end
		S.loop(function(dt)
			if not bar.Parent or not me.alive then
				return false
			end
			local base = S.face(me.pos + UP * 1.3, st.dir)
			local p = me.pos
			if st.prev then
				st.roll = st.roll + (p - st.prev).Magnitude / 1.3
			end
			st.prev = p
			for j = 1, 2 do
				wheel[j].CFrame = base * CFrame.new(0, 0, (j == 1) and -2.4 or 2.4) * CFrame.Angles(-st.roll, 0, 0)
			end
			bar.CFrame = base * CFrame.new(0, 0.9, 0)
			seats[1].CFrame = base * CFrame.new(0, 1.4, -0.9)
			seats[2].CFrame = base * CFrame.new(0, 1.4, 1.6)
			bell.CFrame = base * CFrame.new(0.5, 2.4, -2.4)
			return true
		end, L)
		S.say(me.model, "DRIN DRIN! FACCIAMO UN GIRO!", cF, 0.8)
		local seen1, seen2 = {}, {}
		local function ride(from, to, time, seen, dmg, word)
			st.dir = G.flatDir(from, to)
			me.facing = st.dir
			S.show("label", to + UP * 5, { tx = word, c = c, size = 1 })
			local prev = from
			S.anim(time, function(a)
				if not me.alive then
					return
				end
				local p = S.ground(from:Lerp(to, a))
				me.pos = p
				S.sweep(me, prev + UP * 2, p + UP * 2, 2.4, dmg, { knock = 18, up = 10, fx = item.fx, bag = rec }, seen)
				prev = p
			end)
		end
		local start = me.pos
		local P = S.ground(G.pos(t))
		local d = st.dir
		local E = P + d * 7
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.75, function()
				ride(start, E, 0.5, seen1, 7 * k, "UN PASSAGGIO?")
			end },
			{ 1.3, function()
				if not me.alive then
					return
				end
				S.show("smoke", me.pos, { c = Color3.fromRGB(200, 200, 200), n = 3 })
				st.P2 = S.ground(t.alive and G.pos(t) or P)
				st.dir = G.flatDir(me.pos, st.P2)
				S.warn(st.P2, 3, 0.6, c)
			end },
			{ 1.9, function()
				if not me.alive then
					return
				end
				local from = me.pos
				local dd = G.flatDir(from, st.P2)
				if dd.Magnitude < 0.1 then
					dd = -d
				end
				ride(from, st.P2 + dd * 6, 0.5, seen2, 8 * k, "ANCORA UN GIRO!")
			end },
			{ 2.5, function()
				S.say(me.model, "AMICI PER SEMPRE!", cS, 1)
				S.show("confetti", me.pos + UP * 3, { c = cF, c2 = cS, n = 10 })
				for j = 1, 2 do
					S.fade(wheel[j], 0.4)
					S.fade(seats[j], 0.4)
				end
				S.fade(bar, 0.4)
				S.fade(bell, 0.4)
			end },
			{ 2.9, function()
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return tandem(me, t, rec)
				end,
			}
		end,
	}
end
