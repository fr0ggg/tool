-- SCUDO (stella B): lo scudo cade girando e si pianta a terra davanti a te ("TUNK!"). Si apre una
-- cupola luminosa: chi della tua squadra ci sta dentro e' protetto e ogni colpo che la cupola para
-- torna a chi l'ha tirato. Chi prova a entrare viene respinto dal bordo. Dopo 5 secondi (o quando
-- ha parato troppo) la cupola si crepa e diventa rossa (avviso): esplode in schegge che volano
-- addosso ai nemici vicini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(150, 220, 255)
	local CRACK = Color3.fromRGB(255, 90, 70)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or GLOW
		local glow = G.fxColor(item.fx, GLOW)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local R = 9 * math.sqrt(sz)
		local P = S.ground(G.pos(u) + dir * 3)

		-- 1) lo scudo cade girando e si pianta
		local sh = S.model(item, { height = 4 * math.sqrt(sz) })
		rec.model = sh
		local planted = S.face(P + UP * 2, dir) * CFrame.Angles(math.rad(-90), 0, 0)
		S.place(sh, planted + UP * 14)
		S.anim(0.4, function(a)
			if sh.Parent then
				S.place(sh, (planted + UP * 14 * (1 - a * a)) * CFrame.Angles(0, a * math.pi * 4, 0))
			end
		end, function()
			if not sh.Parent then
				return
			end
			S.place(sh, planted)
			S.fx("thud", { pos = P, r = 4 })
			S.shake(P, 1)
			S.say(sh, "TUNK!", Color3.new(1, 1, 1), 0.8)
		end)

		-- 2) la cupola
		local dome = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = glow, mat = "ForceField", transp = 0.3, pos = P, life = 8 })
		local ring = S.part({ size = Vector3.new(0.2, 1, 1), shape = "Cylinder", color = glow, neon = true, transp = 0.4, life = 8 })
		ring.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
		local guard = { hp = 90 * sz, t = 0, mode = "reflect" }
		local covered = {}
		local shoved = {}
		local broken = false
		local function unshield()
			for o, _ in pairs(covered) do
				if o.shield == guard then
					o.shield = nil
				end
			end
			covered = {}
		end
		rec.unshield = unshield

		local function shatter()
			if broken then
				return
			end
			broken = true
			unshield()
			if not S.alive(rec) then
				S.remove(dome)
				S.remove(ring)
				return
			end
			-- avviso: la cupola si crepa e diventa rossa
			S.warn(P, R + 6, 0.7, CRACK)
			S.say(P + UP * (R + 1), "CRACK!", CRACK, 0.9)
			if dome.Parent then
				dome.Color = CRACK
			end
			S.anim(0.7, function(a)
				if dome.Parent then
					dome.Transparency = 0.3 + 0.5 * math.abs(math.sin(a * 20))
				end
			end, function()
				if not S.alive(rec) then
					S.remove(dome)
					S.remove(ring)
					return
				end
				S.fx("pop", { pos = P + UP * 3, r = R, c = glow })
				S.show("props", P + UP * 3, { c = glow, n = 10, mode = "wedge" })
				S.remove(dome)
				S.remove(ring)
				-- schegge: verso i nemici vicini, le altre a raggiera
				local foes = G.targets(u.team, P, R + 6)
				local hits = {}
				for i = 1, 8 do
					local land
					local o = foes[((i - 1) % math.max(1, #foes)) + 1]
					if o and o.u.alive then
						local op = G.pos(o.u)
						land = S.ground(op + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.5)
					else
						local a = i / 8 * math.pi * 2
						land = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 3))
					end
					local shard = S.part({ size = Vector3.new(0.5, 1.6, 1.2), shape = "Wedge", color = glow, mat = "Glass", transp = 0.2, life = 2 })
					local from = P + UP * 3 + Vector3.new(math.random() - 0.5, math.random(), math.random() - 0.5) * 3
					S.fly(shard, from, land + UP * 0.5, 0.35 + i * 0.03, 3, function()
						S.fx("pop", { pos = land, r = 1.5, c = glow })
						local list = G.targets(u.team, land, 2.5)
						for j = 1, #list do
							local t = list[j].u
							if (hits[t] or 0) < 2 then
								hits[t] = (hits[t] or 0) + 1
								S.hitOne(u, t, 6 * k, { knock = 30, fx = item.fx, bag = rec })
							end
						end
						S.fade(shard, 0.4)
					end, 2)
				end
				if sh.Parent then
					S.fade(sh, 0.6)
				end
			end)
		end

		S.anim(0.5, function(a)
			if dome.Parent then
				local s = 2 * R * S.ease.back(a)
				dome.Size = Vector3.new(s, s, s)
				ring.Size = Vector3.new(0.2, s, s)
			end
		end)
		S.loop(function(dt, t)
			if broken then
				return false
			end
			if not S.alive(rec) or not dome.Parent then
				unshield()
				S.remove(dome)
				S.remove(ring)
				return false
			end
			dome.Transparency = 0.3 + 0.15 * math.sin(t * 5)
			-- la tua squadra dentro e' protetta (i colpi parati tornano indietro)
			local now = G.now()
			local inside = {}
			local list = G.allies(u.team, P, R)
			for i = 1, #list do
				local o = list[i].u
				if not o.isBuild and (o.shield == nil or o.shield == guard) then
					inside[o] = true
					o.shield = guard
					covered[o] = true
				end
			end
			guard.t = now + 0.3
			for o, _ in pairs(covered) do
				if not inside[o] then
					if o.shield == guard then
						o.shield = nil
					end
					covered[o] = nil
				end
			end
			-- il bordo respinge chi prova a entrare
			local foes = G.targets(u.team, P, R)
			for i = 1, #foes do
				local o = foes[i].u
				if not shoved[o] or now - shoved[o] > 1 then
					shoved[o] = now
					G.knock(o, G.flatDir(P, G.pos(o)) * 40 + UP * 8)
					S.fx("shieldhit", { model = o.model, pos = G.pos(o) })
				end
			end
			if t >= 5.2 or guard.hp <= 0 then
				shatter()
				return false
			end
			return true
		end, 7)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7.5
			rec.expires = G.now() + 7.5
			local u = S.owner(rec)
			run(rec, spot, dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.unshield then
				rec.unshield()
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
