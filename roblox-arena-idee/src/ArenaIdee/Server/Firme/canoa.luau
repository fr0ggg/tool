-- CANOA (stella F, cavalcatura): la canoa carica come sempre, ma ogni tanto si ferma e sopra spunta una
-- pagaia doppia gigante. "SINISTRA!": la pala si tuffa a sinistra e lancia un'onda d'acqua in diagonale;
-- "DESTRA!": stessa cosa dall'altra parte (prima si accende il cerchio blu dove arrivera' lo schizzo).
-- Poi "RAPIDA!": davanti alla prua si segna la corsia, si alza un'onda e la canoa ci scivola sopra a tutta
-- velocita' travolgendo chi c'e', e in fondo finisce con un gran "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 160, 255)
	local FOAM = Color3.fromRGB(230, 248, 255)

	local function paddle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local h = math.clamp(me.height or 3, 2, 6)
		S.hold(me, 2.9)
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, tp)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local wood = item.colors[3] or Color3.fromRGB(150, 100, 55)
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.35, 0.35), color = wood, life = 3 })
		local bladeL = S.part({ size = Vector3.new(1.4, 0.2, 2), color = item.colors[1] or Color3.fromRGB(255, 140, 40), life = 3 })
		local bladeR = S.part({ size = Vector3.new(1.4, 0.2, 2), color = item.colors[1] or Color3.fromRGB(255, 140, 40), life = 3 })
		local tilt = 0
		S.loop(function(dt, tt)
			if not (me.alive and shaft.Parent) or tt > 2.9 then
				S.remove(shaft)
				S.remove(bladeL)
				S.remove(bladeR)
				return false
			end
			local cf = S.face(me.pos + UP * (h + 1.5), d) * CFrame.Angles(0, 0, tilt)
			shaft.CFrame = cf
			bladeL.CFrame = cf * CFrame.new(-3.6, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bladeR.CFrame = cf * CFrame.new(3.6, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 3)
		S.say(model, "PAGAIA!", c, 0.5)
		-- due colpi di pagaia: sinistra e destra, in diagonale verso il bersaglio
		local function stroke(sgn, at, word)
			local dd = (d + side * 0.45 * sgn).Unit
			local spotW = S.ground(me.pos + dd * 9)
			G.after(at, function()
				if me.alive then
					S.warn(spotW, 5.5, 0.6, c)
					S.say(model, word, c, 0.6)
				end
			end, "canoa avviso")
			G.after(at + 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.25, function(a)
					tilt = sgn * 0.6 * math.sin(a * math.pi)
				end)
				S.fx("cone", { c = c, dir = dd, from = me.pos + UP, range = 12 })
				S.fx("geyser", { c = c, pos = spotW, r = 3 })
				S.hit(me, spotW, 5.5, 4 * k, { knock = 25, slow = 1.2, fx = item.fx, bag = rec })
			end, "canoa pala")
		end
		stroke(-1, 0.05, "SINISTRA!")
		stroke(1, 0.75, "DESTRA!")
		-- la rapida: corsia d'avviso, poi la canoa scivola sull'onda
		local from = me.pos
		local to = S.ground(from + d * ((tp - from).Magnitude + 5))
		S.seq({
			{ 1.45, function()
				if not me.alive then
					return
				end
				S.say(model, "RAPIDA!", FOAM, 0.6)
				for i = 1, 4 do
					S.warn(S.ground(from:Lerp(to, i / 4)), 3.5, 0.65, c)
				end
				S.show("ring", from, { c = FOAM, r = 4, dur = 0.6 })
			end },
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local wave = S.part({ shape = "Wedge", size = Vector3.new(5, 2.5, 3), color = c, mat = "Glass", transp = 0.3, life = 0.8 })
				local seen, prev = {}, me.pos
				S.anim(0.5, function(a)
					if not me.alive then
						return
					end
					me.pos = from:Lerp(to, S.ease.out(a))
					me.facing = d
					if wave.Parent then
						wave.CFrame = S.face(me.pos + d * 2 + UP * 1.2, -d)
					end
					S.sweep(me, prev, me.pos, 3, 7 * k, { knock = 45, up = 12, fx = item.fx, bag = rec }, seen)
					prev = me.pos
				end, function()
					S.remove(wave)
					S.fx("geyser", { c = c, pos = to, r = 4 })
					S.show("label", to + UP * 5, { tx = "SPLASH!", c = FOAM, size = 1.3 })
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 26, pause = 3, fn = function(me, t)
				return paddle(me, t, rec)
			end }
		end,
	}
end
