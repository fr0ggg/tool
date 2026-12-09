-- RAGGIO CONGELANTE (stella D, arma): i raggi normali restano. Al primo colpo e poi ogni tre, sopra il nemico colpito
-- compare un PRISMA di ghiaccio che gira (cerchi azzurri sotto di lui e dei suoi vicini: l'avviso).
-- Il raggio entra nel prisma e lo chiude in una statua di ghiaccio con una faccia buffa, poi rimbalza da
-- una statua all'altra (da solo, il prisma lo rimanda giu' una seconda volta). Infine le statue si
-- sciolgono "PLIC PLIC" e chi era dentro resta bagnato e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(150, 220, 255)
	local FACES = { ":O", "X_X", ":P", "O_O" }

	local function statue(p, c)
		local block = S.part({ size = Vector3.new(3.2, 5.2, 3.2), cf = CFrame.new(S.ground(p) + UP * 2.6), color = c, mat = "Ice", transp = 0.45, life = 3.6 })
		S.say(block, FACES[math.random(1, #FACES)], Color3.fromRGB(30, 60, 120), 1.8)
		G.after(2.3, function()
			if not block.Parent then
				return
			end
			S.say(block, "PLIC PLIC", c, 1)
			for i = 1, 3 do
				local d = S.part({ size = Vector3.new(0.35, 0.5, 0.35), shape = "Ball", color = c, life = 1 })
				local from = block.Position + Vector3.new(math.random(-10, 10) / 10, 1, math.random(-10, 10) / 10)
				S.fly(d, from, S.ground(from), 0.5 + i * 0.1, 0)
			end
			S.fade(block, 1)
		end, "disgelo")
	end

	local function prism(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local first = S.enemy(u, 45)
		if not first then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local opts = { freeze = 0.9, knock = 0, fx = item.fx, bag = w }
		local p1 = G.pos(first)
		local chain = { p1 }
		local near = G.targets(u.team, p1, 20)
		for i = 1, #near do
			if near[i].u ~= first and #chain < 3 then
				chain[#chain + 1] = G.pos(near[i].u)
			end
		end
		local solo = #chain == 1
		local crystal = S.part({ size = Vector3.new(1.2, 2.4, 1.2), color = c, neon = true, transp = 0.2, life = 2.4 })
		S.say(u.model, "PRISMA!", c, 0.8)
		for i = 1, #chain do
			S.warn(S.ground(chain[i]), 3, solo and 1.1 or 0.6 + (i - 1) * 0.25, c)
		end
		S.anim(1.4, function(a)
			if crystal.Parent then
				crystal.CFrame = CFrame.new(p1 + UP * (5 + math.sin(a * 12) * 0.3)) * CFrame.Angles(0, a * 14, math.rad(20))
			end
		end, function()
			S.remove(crystal)
		end)
		local function zap(from, to, statueToo)
			S.fx("bolt", { from = from, to = to, c = c })
			S.fx("beamhit", { pos = to, c = c })
			local n, list = S.hit(u, S.ground(to), 3, 5 * k, opts)
			if statueToo then
				for j = 1, #list do
					statue(G.pos(list[j].u), c)
				end
			end
		end
		G.after(0.6, function()
			if u.alive and u.root then
				zap(p1 + UP * 5, p1, true)
			end
		end, "prisma")
		if solo then
			G.after(1.1, function()
				if u.alive then
					S.show("label", p1 + UP * 6, { tx = "DING!", c = c })
					zap(p1 + UP * 5, p1, false)
				end
			end, "prisma")
		else
			for i = 2, #chain do
				G.after(0.6 + (i - 1) * 0.25, function()
					if u.alive then
						zap(chain[i - 1], chain[i], true)
					end
				end, "prisma")
			end
		end
		-- dopo il disgelo: bagnati e tremanti
		G.after(3, function()
			if not u.alive then
				return
			end
			for i = 1, #chain do
				local list = S.targets(u.team, chain[i], 4)
				for j = 1, #list do
					S.status(list[j].u, "slow", 1.5, 0.6, u)
					S.show("label", list[j].u, { tx = "BRRR...", c = c, size = 0.6 })
				end
			end
		end, "prisma")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 1 then
				return
			end
			prism(ps, item, w)
		end,
	}
end
