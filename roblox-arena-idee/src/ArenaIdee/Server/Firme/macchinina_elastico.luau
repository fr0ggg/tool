-- MACCHININA A ELASTICO (stella O, summon): le macchinine che partono a razzo contro i nemici restano.
-- Ogni tanto una si ferma e si carica da sola tirandosi indietro: sopra di lei l'elastico si attorciglia
-- e il contagiri sale, "GIRI: 10... 50... 99!". Ma ha esagerato: "TROPPI GIRI!". Parte girando su se'
-- stessa come una trottola fino al nemico (il cerchio e' l'avviso), "BRRRUM!", e li' continua a girare
-- sprizzando scintille finche' l'elastico non si spezza e schiocca come una frusta: "TWANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAND = Color3.fromRGB(230, 70, 60)
	local GOLD = Color3.fromRGB(255, 210, 70)

	local function overwind(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- una trottola alla volta
		if (rec.giriBusy or 0) > G.now() then
			return false
		end
		rec.giriBusy = G.now() + 3
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BAND
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 2.9)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local L = 2.9
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = cB, life = L })
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cB, life = L })
		-- tw = quanto e' attorcigliato, spin = velocita' della trottola, gone = elastico partito
		local st = { tw = 0, spin = 0, ang = 0, gone = false }
		S.loop(function(dt, tt)
			if not (band.Parent and me.alive) then
				S.remove(band)
				S.remove(knot)
				return false
			end
			dt = dt or 0.03
			if st.spin > 0 then
				st.ang = st.ang + dt * st.spin
				me.facing = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			end
			if not st.gone then
				local top = me.pos + UP * ((me.hover or 0) + S.height(model) + 0.4)
				band.CFrame = CFrame.new(top) * CFrame.Angles(0, st.ang, 0) * CFrame.Angles(st.tw * tt * 6, 0, 0)
				band.Size = Vector3.new(0.5 + st.tw * 0.4, 1.4 - st.tw * 0.4, 1.4 - st.tw * 0.4)
				knot.Position = top + UP * (0.5 + st.tw * 0.4)
			end
			return true
		end, L)
		S.say(model, "CARICO!", cB, 0.4)
		S.anim(0.75, function(a)
			if me.alive then
				st.tw = a
				me.pos = S.ground(A - d * 2.5 * a)
			end
		end)
		local counts = { "GIRI: 10", "GIRI: 50", "GIRI: 99!" }
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.25, function()
				if me.alive then
					S.show("label", me.pos + UP * (S.height(model) + 2 + i * 0.4), { tx = counts[i], c = c, size = 0.7 + i * 0.1 })
				end
			end, "elastico giri")
		end
		S.seq({
			{ 0.85, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "TROPPI GIRI!", cB, 0.5)
				S.warn(P, 3.4, 0.75, c)
				st.spin = 25
				local from = S.ground(me.pos)
				S.anim(0.7, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P - d * 1.2, S.ease.inOut(a)))
						st.tw = 1 - a * 0.5
					end
				end)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "BRRRUM!", c = cB, size = 1.1 })
				S.hit(me, P, 3.4, 5 * k, { knock = 8, fx = item.fx, bag = rec })
				S.warn(P, 4.5, 0.6, c)
				S.show("sparkle", P + UP, { c = GOLD, n = 10 })
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.gone = true
				st.spin = 4
				S.fly(band, band.Position, P + d * 5 + UP * 4, 0.3, 2, nil, 2)
				S.fade(band, 0.4)
				S.fade(knot, 0.2)
				S.fx("swing", { arc = 360, c = cB, model = model, n = 1, reach = 4.5, spin = 1 })
				S.show("label", P + UP * 6, { tx = "TWANG!", c = cB, size = 1.4 })
				S.hit(me, P, 4.5, 8 * k, { knock = 22, up = 5, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				st.spin = 0
				if me.alive then
					S.say(model, "ZERO GIRI...", cB, 0.4)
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
				pause = 2.7,
				next = G.now() + 0.4,
				fn = function(me, t)
					return overwind(me, t, rec)
				end,
			}
		end,
	}
end
