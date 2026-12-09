-- CARRARMATINO (stella K, summon): il carrarmatino di plastica spara i suoi pallini di gomma come sempre.
-- Ogni tanto pero' strilla "ULTIMO TURNO!" e spara un razzo di segnalazione: attorno al nemico salgono le
-- quattro pareti della SCATOLA DEL GIOCO e dal cielo cala il coperchio con la stella (il cerchio avvisa):
-- "FINE PARTITA!". Il carrarmatino bussa alla scatola a pallinate, "TOC! TOC! TOC!", finche' il
-- coperchio salta via e le pareti si aprono di colpo: "TUTTI FUORI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(215, 60, 50)
	local CARD = Color3.fromRGB(235, 215, 170)
	local STAR = Color3.fromRGB(255, 220, 60)
	local RUBBER = Color3.fromRGB(255, 200, 40)
	local HALF = 4

	local function packUp(me, t, rec)
		if me.cBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or BOX)
		me.cBusy = true
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local normals = { d, -d, side, -side }
		local walls = {}
		for i = 1, 4 do
			walls[i] = S.part({ size = Vector3.new(HALF * 2, HALF, 0.4), color = (i % 2 == 0) and CARD or c, mat = "Cardboard", life = 3.8 })
		end
		local lid = S.part({ size = Vector3.new(HALF * 2 + 0.8, 0.7, HALF * 2 + 0.8), color = c, mat = "Cardboard", life = 3.8 })
		local star = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = STAR, neon = true, life = 3.8 })
		-- h = pareti che salgono, lidY = altezza del coperchio, open = pareti che cadono, shake = colpi
		local st = { h = 0, lidY = 16, open = 0, shake = 0, lidSpin = 0 }
		S.loop(function(dt, tt)
			if not lid.Parent then
				return false
			end
			local jig = Vector3.new(math.sin(tt * 60) * st.shake, 0, math.cos(tt * 47) * st.shake)
			for i = 1, 4 do
				local n = normals[i]
				local bottom = P + n * HALF + UP * (HALF * (st.h - 1)) + jig
				walls[i].CFrame = CFrame.lookAt(bottom, bottom + n) * CFrame.Angles(-st.open * math.pi / 2, 0, 0) * CFrame.new(0, HALF / 2, 0)
			end
			local lc = CFrame.new(P + UP * st.lidY + jig) * CFrame.Angles(st.lidSpin, st.lidSpin * 0.6, 0)
			lid.CFrame = lc
			star.CFrame = lc * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 3.8)
		S.say(me.model, "ULTIMO TURNO!", c, 0.8)
		local flare = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = STAR, neon = true, life = 0.7 })
		local m0 = S.cf(me.model).Position + UP
		S.fly(flare, m0, m0 + UP * 10, 0.5, 0, function()
			S.show("firework", flare.Position, { c = STAR, n = 6 })
		end)
		S.fx("muzzle", { c = STAR, pos = m0 })
		S.warn(P, HALF + 0.5, 1.1, c)
		S.anim(0.4, function(a)
			st.h = S.ease.back(a)
		end)
		S.seq({
			{ 0.7, function()
				S.anim(0.4, function(a)
					st.lidY = 16 - (16 - HALF - 0.35) * a * a
				end)
			end },
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 8, { tx = "FINE PARTITA!", c = STAR, size = 1.2 })
				S.shake(P, 0.8)
				S.hit(me, P, HALF + 0.5, 8 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
				S.warn(P, HALF + 1, 1.5, c)
			end },
		})
		-- tre pallinate contro la scatola
		for i = 1, 3 do
			S.seq({ { 1.25 + i * 0.32, function()
				if not (me.alive and S.alive(rec) and me.model and me.model.Parent) then
					return
				end
				local from = S.cf(me.model).Position + UP * 0.6
				local ball = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = RUBBER, life = 0.6 })
				S.fx("muzzle", { c = RUBBER, pos = from })
				S.fly(ball, from, P - d * HALF + UP * 2, 0.22, 1, function()
					S.remove(ball)
					if not S.alive(rec) then
						return
					end
					S.show("label", P - d * HALF + UP * 4, { tx = "TOC!", c = RUBBER, size = 0.7 })
					st.shake = 0.35
					G.after(0.15, function()
						st.shake = 0
					end, "carrarmatino scossa")
					S.hit(me, P, HALF, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end)
			end } })
		end
		S.seq({
			{ 2.6, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 9, { tx = "TUTTI FUORI!", c = CARD, size = 1.3 })
				S.show("confetti", P + UP * 4, { c = STAR, c2 = c, n = 16 })
				S.anim(0.3, function(a)
					st.open = S.ease.out(a)
				end)
				S.anim(0.6, function(a)
					st.lidY = HALF + 0.35 + 12 * a
					st.lidSpin = a * 5
				end)
				S.hit(me, P, HALF + 1, 6 * k, { knock = 22, up = 30, fx = item.fx, bag = rec })
			end },
			{ 3.2, function()
				for i = 1, 4 do
					S.fade(walls[i], 0.4)
				end
				S.fade(lid, 0.4)
				S.fade(star, 0.4)
				me.cBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return packUp(me, t, rec)
				end,
			}
		end,
	}
end
