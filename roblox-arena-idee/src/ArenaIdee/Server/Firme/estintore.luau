-- ESTINTORE (stella D, arma a raggio): al primo uso e poi ogni 2, la SCHIUMATA: il cono bianco si
-- disegna per terra, poi "PSSSHHH!" una nuvola di palle di schiuma esce dalla bocca dell'estintore. Chi
-- e' nel cono diventa un PUPAZZO DI SCHIUMA (tre palle bianche gli crescono addosso), lento e
-- appiccicoso, mentre il contraccolpo ti fa scivolare all'indietro. Poi i pupazzi si gonfiano,
-- lampeggiano ("BLOB...") e scoppiano in uno sbuffo bianco che spinge via chi c'e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(250, 252, 255)

	local function snowman(u, t, item, w, k)
		local balls = {}
		for i = 1, 3 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = FOAM, mat = "Sand", transp = 0.1, life = 3 })
		end
		local spot = G.pos(t)
		S.loop(function(dt, tt)
			if not (t.alive and balls[1].Parent) or tt > 2.2 then
				for i = 1, 3 do
					S.remove(balls[i])
				end
				return false
			end
			spot = G.pos(t)
			local grow = math.min(1, tt * 3)
			local swell = tt > 1.4 and (1 + (tt - 1.4) * 0.6 + math.sin(tt * 30) * 0.08) or 1
			local sz = { 3.2, 2.5, 1.8 }
			local hy = { -1.6, 0.6, 2.4 }
			for i = 1, 3 do
				local d = sz[i] * grow * swell
				balls[i].Size = Vector3.new(d, d, d)
				balls[i].CFrame = CFrame.new(spot + UP * hy[i])
			end
			return true
		end, 3)
		-- poi scoppiano (si gonfiano e lampeggiano 0,8 s prima)
		G.after(1.4, function()
			if t.alive then
				S.say(G.pos(t) + UP * 3, "BLOB...", FOAM, 0.8)
				S.warn(S.ground(G.pos(t)), 4, 0.8, FOAM)
			end
		end, "estintore")
		G.after(2.2, function()
			if not u.alive then
				return
			end
			S.fx("poof", { c = FOAM, pos = spot, r = 4 })
			S.show("label", spot + UP * 4, { tx = "PUFF!", c = FOAM })
			S.hit(u, S.ground(spot), 4, 6 * k, { fx = item.fx, knock = 50, bag = w })
		end, "estintore")
	end

	local function spray(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local dir = S.dir(u, ps.aim)
		local range = (item.p and item.p.range or 30) * 0.6
		local from = G.pos(u) + dir * 2 + UP * 0.8
		S.fx("cone", { c = FOAM, dir = dir, from = from, range = range })
		S.warn(S.ground(from + dir * range * 0.5), range * 0.35, 0.6, FOAM)
		S.say(u.model, "PSSSHHH!", item.colors[1] or Color3.fromRGB(220, 40, 40), 1)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				-- la nuvola di palle di schiuma
				for i = 1, 6 do
					local b = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = FOAM, mat = "Sand", life = 1.2 })
					local spread = Vector3.new(-dir.Z, 0, dir.X) * ((i - 3.5) * 1.4)
					S.fly(b, from, S.ground(from + dir * range * (0.5 + i * 0.07) + spread * (range / 10)) + UP, 0.5, 1.5, function()
						S.fade(b, 0.4)
					end)
				end
				S.fx("cloud", { c = FOAM, pos = S.ground(from + dir * range * 0.5), r = range * 0.35, time = 1 })
				-- contraccolpo: scivoli all'indietro
				G.motion(u, "dash", -dir * 40 + UP * 8, 0.3)
				local list = G.targets(u.team, from, range)
				local cosA = math.cos(math.rad(25))
				for i = 1, #list do
					local t = list[i].u
					if G.flatDir(from, G.pos(t)):Dot(dir) >= cosA or list[i].d < 2 then
						S.hitOne(u, t, 5 * k, { fx = item.fx, knock = 10, slow = 2.5, bag = w })
						S.status(t, "sticky", 2, 1, u)
						snowman(u, t, item, w, k)
					end
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return spray(ps, item, w)
		end,
	}
end
