-- CABRIOLET (stella J, cavalcatura): la decappottabile carica e fa volare tutti come sempre. Ogni tanto
-- inchioda e la capote si ripiega all'indietro: "CAPELLI AL VENTO!". Il vento si porta via il grande
-- cappello di paglia del passeggero, che vola a giri fino sopra il nemico (cerchio d'avviso) e gli cala in
-- testa fino al naso: "NON VEDO!". Poi l'auto suona il clacson e una folata parte dal cofano: "VUUUSH!", via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAW = Color3.fromRGB(235, 205, 120)
	local RIBBON = Color3.fromRGB(230, 70, 110)
	local WIND = Color3.fromRGB(200, 240, 255)

	local function breeze(me, t, rec)
		local model = me.model
		if me.windy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WIND)
		local h = math.clamp(S.height(model), 2, 8)
		me.windy = true
		me.dash = nil
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		-- la capote: si ripiega all'indietro sul cardine posteriore
		local top = S.lid(model, { size = Vector3.new(h * 1.1, 0.25, h * 0.9), pos = Vector3.new(0, h * 0.95, h * 0.1),
			hinge = Vector3.new(0, 0, h * 0.45), color = item.colors[3] or Color3.fromRGB(120, 80, 50) })
		S.say(model, "CAPELLI AL VENTO!", c, 0.9)
		top:open(0.35, -150)
		-- il cappello: tesa larga, cupola e nastro
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4.4, 4.4), color = item.colors[2] or STRAW, mat = "Fabric", life = 3 })
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.2, 2.2), color = item.colors[2] or STRAW, mat = "Fabric", life = 3 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 2.3, 2.3), color = RIBBON, life = 3 })
		local st = { pos = S.cf(model).Position + UP * (h + 0.5), spin = 0, tilt = 0.3 }
		S.loop(function(dt, tt)
			if not brim.Parent then
				return false
			end
			st.spin = st.spin + dt * 9
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, st.tilt)
			brim.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			crown.CFrame = cf * CFrame.new(0, 0.75, 0) * CFrame.Angles(0, 0, math.pi / 2)
			band.CFrame = cf * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return tt < 2.9
		end, 3)
		local over = P + UP * 9
		local aim = { d = d, T = P, range = 26 }
		local from = st.pos
		S.seq({
			{ 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "IL MIO CAPPELLO!", RIBBON, 0.7)
				S.show("smoke", from, { c = WIND, n = 3, r = 1.5 })
				S.anim(0.6, function(a)
					st.pos = from:Lerp(over, S.ease.inOut(a)) + UP * (4 * a * (1 - a))
					st.tilt = 0.3 * math.sin(a * 12)
				end)
				S.warn(P, 3, 1.05, STRAW)
			end },
			{ 1.0, function()
				if brim.Parent then
					S.show("ring", P + UP * 0.3, { c = STRAW, r = 3, dur = 0.4 })
				end
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec) and brim.Parent) then
					return
				end
				local p0 = st.pos
				S.anim(0.12, function(a)
					st.pos = p0:Lerp(P + UP * 4.6, a * a)
					st.tilt = 0
				end, function()
					if not me.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "NON VEDO!", c = STRAW, size = 1.1 })
					local _, list = S.hit(me, P, 3, 4 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					aim.caught = list and list[1] and list[1].u
				end)
			end },
			-- clacson e folata dal cofano
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la folata punta chi ha il cappello in testa (o il nemico piu' vicino)
				local tg = (aim.caught and aim.caught.alive) and aim.caught or S.enemy(me, 32)
				if tg then
					aim.T = S.ground(G.pos(tg))
					local dd = G.flatDir(me.pos, aim.T)
					if dd.Magnitude > 0.1 then
						aim.d = dd
					end
				end
				me.facing = aim.d
				-- se e' lontana, la cabriolet accosta un po' prima di suonare
				local A0 = me.pos
				local gap = Vector3.new(aim.T.X - A0.X, 0, aim.T.Z - A0.Z).Magnitude
				if gap > 16 then
					local A1 = S.ground(A0 + aim.d * (gap - 16))
					S.anim(0.4, function(a)
						if me.alive then
							me.pos = S.ground(A0:Lerp(A1, S.ease.out(a)))
							me.facing = aim.d
						end
					end)
				end
				aim.range = math.min(gap, 16) + 5
				S.say(model, "PEEEP!", c, 0.6)
				S.fx("cone", { c = c, dir = aim.d, from = me.pos + UP * 1.5, range = aim.range })
				S.warn(aim.T, 3.6, 0.65, c)
			end },
			{ 2.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", aim.T + UP * 6, { tx = "VUUUSH!", c = c, size = 1.3 })
				S.show("smoke", aim.T + UP, { c = WIND, n = 5, r = 3 })
				S.cone(me, me.pos, aim.d, aim.range, 50, 7 * k, { knock = 55, up = 12, fx = item.fx, bag = rec })
				local p0 = st.pos
				S.anim(0.6, function(a)
					st.pos = p0 + aim.d * 14 * a + UP * (6 * a)
					st.tilt = a * 1.2
				end, function()
					S.fade(brim, 0.3)
					S.fade(crown, 0.3)
					S.fade(band, 0.3)
				end)
				top:close(0.4)
			end },
			{ 3.2, function()
				me.windy = nil
				S.remove(top.part)
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.2,
				next = G.now() + 0.6,
				fn = function(me, target)
					return breeze(me, target, rec)
				end,
			}
		end,
	}
end
