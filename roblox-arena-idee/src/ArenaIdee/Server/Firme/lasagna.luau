-- LASAGNA (stella D, potere): ti cura tantissimo come sempre, poi sotto il nemico vicino compare una
-- teglia di lasagna gigante. Gli strati di pasta si aprono uno sopra l'altro come le pagine di un libro
-- (si vede il ragu' in mezzo: e' l'avviso), poi si richiudono di colpo "SQUASH!" su chi c'e' dentro.
-- "SFORNATA!": esce il vapore e il ragu' cola per terra in una pozza che rallenta chi ci cammina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTA = Color3.fromRGB(240, 200, 110)
	local SAUCE = Color3.fromRGB(190, 45, 30)
	local CREAM = Color3.fromRGB(250, 240, 215)

	local function bake(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = item.colors or {}
		local pc = cols[3] or PASTA
		local sc = G.fxColor(item.fx, cols[1] or SAUCE)
		local sz = math.clamp(item.size or 1, 0.8, 1.8)
		local W, D = 8 * sz, 6 * sz
		local e = S.enemy(u, 26)
		local spot = e and S.ground(G.pos(e)) or S.front(u, 9)
		local dir = G.flatDir(G.pos(u), spot)
		local r = 4.5 * sz
		S.say(u.model, "A TAVOLA!", sc, 0.9)
		S.warn(spot, r, 0.9, sc)
		local base = S.face(spot, dir)
		local tray = S.part({ size = Vector3.new(W + 0.6, 0.5, D + 0.6), cf = base * CFrame.new(0, 0.25, 0), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 3.2 })
		local layers, sauces = {}, {}
		for i = 1, 3 do
			layers[i] = S.part({ size = Vector3.new(W, 0.35, D), color = pc, life = 3.2 })
			sauces[i] = S.part({ size = Vector3.new(W - 0.4, 0.25, D - 0.4), color = (i == 2) and CREAM or sc, life = 3.2 })
		end
		local ang = { 0, 0, 0 }
		local function place()
			for i = 1, 3 do
				local y = 0.5 + (i - 1) * 0.6
				sauces[i].CFrame = base * CFrame.new(0, y + 0.12, 0)
				local hinge = base * CFrame.new(0, y + 0.42, D / 2)
				layers[i].CFrame = hinge * CFrame.Angles(math.rad(ang[i]), 0, 0) * CFrame.new(0, 0, -D / 2)
			end
		end
		place()
		-- gli strati si aprono come un libro
		S.anim(0.6, function(a)
			for i = 1, 3 do
				ang[i] = (25 + i * 30) * S.ease.back(a)
			end
			place()
		end)
		S.seq({
			{ 0.9, function()
				S.anim(0.12, function(a)
					for i = 1, 3 do
						ang[i] = (25 + i * 30) * (1 - a)
					end
					place()
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", spot + UP * 4, { tx = "SQUASH!", c = sc })
				S.shake(spot, 1)
				S.fx("thud", { pos = spot, r = r })
				S.hit(u, spot, r, 9 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.5, function()
				S.say(spot + UP * 3, "SFORNATA!", PASTA, 1)
				S.show("smoke", spot + UP * 2, { c = Color3.fromRGB(240, 240, 240), n = 8 })
				-- il ragu' cola: pozza che rallenta (niente danni)
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = sc, transp = 0.2, life = 4.4 })
				S.anim(0.6, function(a)
					local d = (r + 2) * 2 * a + 1
					pool.Size = Vector3.new(0.15, d, d)
					pool.CFrame = CFrame.new(spot + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
				end)
				local nextT = 0
				S.loop(function(dt, t)
					if t > 3.2 or not pool.Parent then
						S.fade(pool, 0.5)
						return false
					end
					if t >= nextT then
						nextT = t + 0.5
						local list = S.targets(u.team, spot, r + 2)
						for i = 1, #list do
							S.status(list[i].u, "slow", 0.7, 0.5, u)
						end
					end
					return true
				end, 4)
			end },
			{ 2.4, function()
				S.fade(tray, 0.6)
				for i = 1, 3 do
					S.fade(layers[i], 0.6)
					S.fade(sauces[i], 0.6)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bake(ps, item)
		end,
	}
end
