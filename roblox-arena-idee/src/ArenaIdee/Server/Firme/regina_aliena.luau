-- REGINA ALIENA (stella L, summon): la regina mantide, enorme e velenosa, avanza come sempre. Ogni tanto
-- batte le zampe-falce, "SILENZIO, SUDDITI!": attorno al nemico spuntano sette CELLETTE dell'alveare alieno
-- che si accendono a spirale una dopo l'altra (il cerchio e' l'avviso). Da ogni celletta salta fuori un
-- larvotto verde con le antennine e tutti insieme intonano il CORO REALE: "LA-LA-LAAA!", un'onda di note
-- stonate e velenose che fa saltare il nemico. La regina si inchina: "APPLAUSI PER LA REGINA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CELL = Color3.fromRGB(60, 40, 70)
	local GRUB = Color3.fromRGB(150, 240, 90)

	local function choir(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GRUB)
		local P = S.ground(G.pos(target))
		local L = 3.2
		S.hold(me, 2.6)
		S.say(me.model, "SILENZIO, SUDDITI!", c, 0.9)
		S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-80), 0, math.rad(-30)), 0.2)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-80), 0, math.rad(30)), 0.2)
		S.warn(P, 5, 1.5, c)
		local spots, cells, grubs = {}, {}, {}
		for i = 1, 7 do
			local q = P
			if i > 1 then
				local a = (i - 1) * math.pi / 3
				q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.6
			end
			spots[i] = S.ground(q)
			G.after(0.1 + (i - 1) * 0.15, function()
				if not S.alive(rec) then
					return
				end
				local cell = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = CELL, mat = "Glass", life = L, cf = CFrame.new(spots[i] + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2) })
				local glow = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2, 2), color = c, neon = true, transp = 0.3, life = L, cf = CFrame.new(spots[i] + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
				cells[#cells + 1] = cell
				cells[#cells + 1] = glow
				S.say(spots[i] + UP, "BZZ", c, 0.4)
			end, "regina cella")
		end
		-- i larvotti saltano fuori
		G.after(1.2, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			for i = 1, 7 do
				local g = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.6, 1.3), color = GRUB, life = L - 1.2, cf = CFrame.new(spots[i]) })
				local ant = S.part({ size = Vector3.new(0.12, 0.9, 0.12), color = c, neon = true, life = L - 1.2, cf = CFrame.new(spots[i]) })
				grubs[i] = { g = g, ant = ant, ph = i * 0.9 }
			end
			S.loop(function(dt, t)
				if not grubs[1].g.Parent then
					return false
				end
				for i = 1, 7 do
					local gr = grubs[i]
					local h = math.min(1, t * 4) * 1.6 + math.abs(math.sin(t * 9 + gr.ph)) * 0.5
					gr.g.CFrame = CFrame.new(spots[i] + UP * h)
					gr.ant.CFrame = CFrame.new(spots[i] + UP * (h + 1.1)) * CFrame.Angles(0, 0, math.sin(t * 12 + gr.ph) * 0.5)
				end
				return S.alive(rec)
			end, L - 1.2)
		end, "regina larve")
		G.after(1.75, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 7, { tx = "LA-LA-LAAA!", c = c, size = 1.3 })
			S.show("glyphs", P + UP * 3, { tx = "~", c = c, n = 6 })
			S.show("ring", P, { c = c, r = 6, n = 3 })
			S.hit(u, P, 5, 9 * k, { knock = 16, up = 22, slow = 1.2, fx = item.fx, bag = rec })
		end, "regina coro")
		G.after(2.3, function()
			if me.alive and me.model then
				S.say(me.model, "APPLAUSI PER LA REGINA!", c, 0.8)
				S.pose(me.model, "Head", CFrame.Angles(math.rad(35), 0, 0), 0.25)
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				G.after(0.6, function()
					if me.alive and me.model then
						S.pose(me.model, "Head", CFrame.new(), 0.3)
					end
				end, "regina testa")
			end
			for i = 1, #cells do
				S.fade(cells[i], 0.6)
			end
		end, "regina inchino")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return choir(me, t, rec)
				end,
			}
		end,
	}
end
