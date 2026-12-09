-- GIOCO DELL'OCA (stella O, summon): tre oche del tabellone avanzano a becchettare, come sempre. In piu' la
-- prima ogni tanto stende davanti a se' il PERCORSO: cinque caselle colorate a curva fino al nemico.
-- Saltella "UNO! DUE! TRE!" e la terza casella ha disegnata un'oca: "OCA! RIPETI!", quindi rifa' il
-- salto doppio. L'ultima casella, proprio sotto il nemico, e' il POZZO (il cerchio avvisa): si alza il
-- bordo di pietra, l'oca ci atterra sopra starnazzando e "SPLASH!", chi c'era resta a mollo e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(255, 120, 90), Color3.fromRGB(255, 210, 80), Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 200, 255), Color3.fromRGB(110, 110, 120) }
	local WATER = Color3.fromRGB(70, 150, 255)
	local STONE = Color3.fromRGB(140, 135, 125)

	local function honk(model, txt, c)
		S.say(model, txt, c, 0.6)
		S.pose(model, "Head", CFrame.Angles(-0.6, 0, 0), 0.12)
		S.pose(model, "WingL", CFrame.Angles(0, 0, 0.9), 0.12)
		S.pose(model, "WingR", CFrame.Angles(0, 0, -0.9), 0.12)
		G.after(0.25, function()
			S.pose(model, "Head", CFrame.new(), 0.15)
			S.pose(model, "WingL", CFrame.new(), 0.15)
			S.pose(model, "WingR", CFrame.new(), 0.15)
		end, "oca honk")
	end

	local function track(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[2] or Color3.fromRGB(255, 150, 40)
		local c = G.fxColor(item.fx, WATER)
		S.hold(me, 2.8)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local sq = {}
		local tiles = {}
		for i = 1, 5 do
			local a = i / 5
			sq[i] = S.ground(A:Lerp(P, a) + side * math.sin(a * math.pi) * 2.5)
			tiles[i] = S.part({ size = Vector3.new(2.6, 0.2, 2.6), cf = S.face(sq[i] + UP * 0.1, d), color = (i == 5) and STONE or COLS[i], life = 2.8 })
		end
		S.show("label", sq[3] + UP * 1.5, { tx = "OCA", c = cO, size = 0.5 })
		S.show("label", sq[5] + UP * 1.5, { tx = "POZZO", c = WATER, size = 0.6 })
		local function hop(i, h, time, done)
			local from = me.pos
			me.facing = G.flatDir(from, sq[i])
			S.anim(time, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(sq[i], a))
					me.hover = h * 4 * a * (1 - a)
				end
			end, function()
				me.hover = 0
				if done then
					done()
				end
			end)
		end
		local words = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				hop(i, 2.5, 0.25, function()
					S.show("label", sq[i] + UP * 3.5, { tx = words[i], c = COLS[i], size = 0.7 })
					if i == 3 then
						honk(me.model, "OCA! RIPETI!", cO)
					end
				end)
			end, "oca casella")
		end
		local lock
		G.after(0.95, function()
			if not S.alive(rec) then
				return
			end
			lock = (t.alive and (G.pos(t) - P).Magnitude < 5) and S.ground(G.pos(t)) or P
			S.warn(lock, 3.2, 0.75, c)
		end, "oca avviso")
		G.after(1.3, function()
			if not (me.alive and S.alive(rec) and lock) then
				return
			end
			sq[5] = lock
			hop(5, 6, 0.4, function()
				if not S.alive(rec) then
					return
				end
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 6.4, 6.4), color = STONE, mat = "Slate", life = 1.4,
					cf = CFrame.new(lock + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.6, 5.6), color = WATER, neon = true, transp = 0.2, life = 1.4,
					cf = CFrame.new(lock + UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2) })
				S.fade(ring, 1.3)
				S.fade(water, 1.3)
				S.fx("geyser", { c = WATER, pos = lock, r = 3 })
				honk(me.model, "QUAAA!", cO)
				S.show("label", lock + UP * 6, { tx = "SPLASH!", c = WATER, size = 1.2 })
				S.hit(me, lock, 3.2, 9 * k, { knock = 10, up = 12, stun = 0.6, fx = item.fx, bag = rec })
				for i = 1, 5 do
					S.fade(tiles[i], 0.6)
				end
			end)
		end, "oca pozzo")
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 24,
				pause = 2.8,
				fn = function(me, t)
					return track(me, t, rec)
				end,
			}
		end,
	}
end
