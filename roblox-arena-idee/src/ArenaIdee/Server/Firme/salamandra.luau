-- SALAMANDRA (stella E, trasformazione): diventi una salamandra di fuoco come sempre, e dove cammini
-- restano impronte di fiamma. Dietro di te ondeggia una coda arancione e nera. Appena ti colpiscono
-- (o un nemico si avvicina troppo) la coda si stacca: "ZAC! CODA PERSA!". A terra si dimena e
-- striscia da sola verso il nemico mentre tu sei piu' resistente (la coda "prende i colpi" per te);
-- arrivata, si accende un cerchio (0,6 s) e la coda prende fuoco: "FFFUUUM!". Intanto te ne
-- ricresce un'altra ("RICRESCE!"), che puo' staccarsi un'altra volta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 20)
	local BLACK = Color3.fromRGB(30, 25, 25)
	local FLAME = Color3.fromRGB(255, 170, 40)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, FLAME)
		local time = math.clamp((item.p and item.p.time) or 10, 6, 10)
		local segs = {}
		for i = 1, 4 do
			segs[i] = S.part({ size = Vector3.new(0.7, 0.4, 0.9) * (1.1 - i * 0.15), color = (i % 2 == 1) and (item.colors[1] or ORANGE) or BLACK, life = time + 0.5 })
		end
		local grow, drops, lastStep = 1, 0, G.pos(u)
		local hp0 = G.getHp(u)
		local busy = false

		-- la coda staccata: si dimena, striscia verso il nemico e prende fuoco
		local function drop()
			busy = true
			drops = drops + 1
			S.say(u.model, "ZAC! CODA PERSA!", c, 0.9)
			G.buff(u, "armor", 0.4, 2.5)
			local tail = S.part({ size = Vector3.new(0.6, 0.4, 2.6), color = item.colors[1] or ORANGE, life = 3.5 })
			local from = S.ground(G.pos(u) - u.root.CFrame.LookVector * 2)
			local e = S.enemy(u, 22)
			local to = e and S.ground(G.pos(e)) or from
			grow = 0
			S.anim(0.9, function(a)
				if tail.Parent then
					local p = from:Lerp(to, a)
					local d = G.flatDir(from, to)
					tail.CFrame = S.face(p + UP * 0.3, d) * CFrame.Angles(0, math.sin(a * 30) * 0.7, 0)
					if math.floor(a * 6) ~= math.floor((a - 0.17) * 6) then
						S.fx("drop", { pos = p, c = c })
					end
				end
			end, function()
				S.warn(to, 4, 0.6, c)
				S.say(to + UP * 2, "...sss", c, 0.6)
				G.after(0.6, function()
					S.remove(tail)
					if not (u.alive and u.root) then
						return
					end
					S.fx("geyser", { pos = to, r = 3, c = c })
					S.show("label", to + UP * 4, { tx = "FFFUUUM!", c = c, size = 1.2 })
					S.hit(u, to, 4, 9 * k, { knock = 30, burn = 2, fx = item.fx, bag = bag })
				end, "coda in fiamme")
			end)
			-- la coda nuova ricresce
			S.anim(1.6, function(a)
				grow = a
			end, function()
				if u.alive then
					S.say(u.model, "RICRESCE!", ORANGE, 0.7)
				end
				hp0 = G.getHp(u)
				busy = false
			end)
		end

		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > time then
				for i = 1, 4 do
					S.remove(segs[i])
				end
				return false
			end
			-- la coda ondeggia dietro di te
			local cf = u.root.CFrame * CFrame.new(0, -2.2, 0.9)
			for i = 1, 4 do
				local s = math.min(1, grow * 4 - (i - 1))
				local wag = math.sin(t * 6 - i * 0.8) * 0.35 * i
				segs[i].CFrame = cf * CFrame.new(wag, 0, i * 0.8 * math.max(0.05, s))
				segs[i].Transparency = (s <= 0) and 1 or 0
			end
			-- impronte di fiamma
			local p = G.pos(u)
			if (p - lastStep).Magnitude > 2.5 then
				lastStep = p
				local fp = S.part({ size = Vector3.new(0.8, 0.06, 1), color = c, neon = true, transp = 0.2, life = 1.2 })
				fp.CFrame = S.face(S.ground(p) + UP * 0.05, u.root.CFrame.LookVector)
				S.fade(fp, 1.1)
			end
			-- la coda si stacca se ti colpiscono o se un nemico e' troppo vicino
			if not busy and drops < 2 and t > 0.6 then
				local hp = G.getHp(u)
				if hp < hp0 - 1 or S.enemy(u, 16) then
					drop()
				end
			end
			return true
		end, time + 0.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
