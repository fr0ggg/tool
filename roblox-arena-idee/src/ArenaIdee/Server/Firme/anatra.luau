-- ANATRA (stella D, creature): le anatre pizzicano come sempre, ma la prima e' la mamma. "QUA QUA!": da
-- dietro di lei sbucano quattro anatroccoli gialli che marciano in fila indiana, girano attorno al nemico e
-- gli beccano i talloni uno alla volta ("PIC!"). Poi la mamma fa comparire una pozzanghera accanto a
-- lui, prende la rincorsa e ci si tuffa di pancia: "SPLASH!", e tutti quelli vicini restano inzuppati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHICK = Color3.fromRGB(255, 225, 60)
	local BEAK = Color3.fromRGB(255, 140, 30)
	local WATER = Color3.fromRGB(80, 160, 230)

	local function parade(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local water = G.fxColor(item.fx, WATER)
		S.hold(me, 4.2)
		S.say(model, "QUA QUA!", Color3.new(1, 1, 1), 0.9)
		-- 4 anatroccoli (corpo + becco) che seguono un percorso: dalla mamma a un giro attorno al nemico
		local chicks = {}
		for i = 1, 4 do
			chicks[i] = {
				S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = CHICK, life = 3.4 }),
				S.part({ shape = "Wedge", size = Vector3.new(0.35, 0.2, 0.4), color = BEAK, life = 3.4 }),
			}
		end
		local start = me.pos
		local center = S.ground(G.pos(t))
		local a0 = math.atan2(start.Z - center.Z, start.X - center.X)
		local function path(s)
			-- s 0..1 avvicinamento, 1..2 giro attorno al nemico (raggio 2,5)
			if s <= 1 then
				local edge = center + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 2.5
				return start:Lerp(edge, s)
			end
			local ang = a0 + (s - 1) * math.pi * 2
			return center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5
		end
		local pecked = {}
		S.anim(2.4, function(a)
			for i = 1, 4 do
				local s = math.max(0, a * 2.2 - (i - 1) * 0.15)
				local p = S.ground(path(math.min(s, 2)))
				local q = S.ground(path(math.min(s + 0.02, 2.02)))
				local face = G.flatDir(p, q)
				if face.Magnitude < 0.01 then
					face = G.flatDir(p, center)
				end
				local hop = math.abs(math.sin(a * 30 + i)) * 0.3
				local cf = S.face(p + UP * (0.45 + hop), face) * CFrame.Angles(0, 0, math.sin(a * 25 + i) * 0.25)
				chicks[i][1].CFrame = cf
				chicks[i][2].CFrame = cf * CFrame.new(0, 0, -0.55) * CFrame.Angles(0, math.pi, 0)
				-- la beccata: arrivati nel giro, a turno, con il cerchietto che si accende 0,5 s prima
				if s > 1.3 + i * 0.12 and not pecked[i] then
					pecked[i] = true
					S.warn(center, 2.8, 0.5, CHICK)
					G.after(0.5, function()
						if me.alive and S.alive(rec) then
							S.show("label", center + UP * (3 + i * 0.6), { tx = "PIC!", c = CHICK, size = 0.7 })
							S.hit(me, center, 2.8, 2 * k, { knock = 4, fx = item.fx, bag = rec })
						end
					end, "anatra")
				end
			end
		end, function()
			for i = 1, 4 do
				S.fx("poof", { pos = chicks[i][1].Position, r = 1, c = CHICK })
				S.remove(chicks[i][1])
				S.remove(chicks[i][2])
			end
		end)
		-- la pozzanghera e il tuffo di pancia della mamma
		S.seq({ { 2.5, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			local p = S.ground(G.pos(t))
			local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), cf = CFrame.new(p + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = water, mat = "Glass", transp = 0.2, life = 2.2 })
			S.anim(0.4, function(a)
				if puddle.Parent then
					puddle.Size = Vector3.new(0.1, 7 * a + 0.5, 7 * a + 0.5)
				end
			end)
			S.warn(p, 4, 0.9, water)
			S.say(model, "TUFFO!", water, 0.8)
			local from = me.pos
			me.facing = G.flatDir(from, p)
			S.anim(0.9, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(p, S.ease.inOut(a)))
					me.hover = 6 * 4 * a * (1 - a)
				end
			end, function()
				me.hover = 0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("geyser", { pos = p, r = 4, c = water })
				S.show("label", p + UP * 5, { tx = "SPLASH!", c = water, size = 1.2 })
				S.show("props", p + UP, { mode = "ball", c = water, n = 12, r = 6, size = 0.4 })
				S.hit(me, p, 4, 8 * k, { knock = 35, up = 20, slow = 2, fx = item.fx, bag = rec })
				S.fade(puddle, 0.8)
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.mammaAnatra and rec.mammaAnatra.alive then
				return
			end
			rec.mammaAnatra = u
			u.special = {
				every = 7,
				range = 24,
				pause = 3.8,
				fn = function(me, t)
					return parade(me, t, rec)
				end,
			}
		end,
	}
end
