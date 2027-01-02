-- COTOLETTA (stella F, corpo a corpo): lo schiaffo croccante resta. Ogni quattro colpi scuoti la
-- cotoletta e davanti a te parte una nuvola di pangrattato (il ventaglio dorato a terra avvisa): chi ci
-- finisce dentro resta IMPANATO, tutto dorato e lento. Subito dopo sopra di lui cadono gocce d'olio
-- bollente ("SFRIIII!"): si accende il cerchio e poi lo frigge, croccante.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 170, 60)
	local OIL = Color3.fromRGB(255, 220, 90)

	local function bread(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local cg = item.colors[1] or GOLD
		local cf = G.fxColor(item.fx, OIL)
		local e = S.enemy(u, 25)
		local from = G.pos(u)
		local dir = e and G.flatDir(from, G.pos(e)) or S.dir(u, ps.aim)
		local RANGE = 16
		S.say(u.model, "IMPANATURA!", cg, 0.7)
		S.fx("cone", { c = cg, dir = dir, from = from, range = RANGE })
		S.warn(S.ground(from + dir * 9), 5.5, 0.55, cg)
		local breaded = {}
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.show("props", from + dir * 5 + UP * 2, { c = cg, n = 14, mode = "ball" })
				local cosA = math.cos(math.rad(40))
				local list = S.targets(u.team, from, RANGE)
				for i = 1, #list do
					local v = list[i].u
					if G.flatDir(from, G.pos(v)):Dot(dir) >= cosA or list[i].d < 3 then
						S.hitOne(u, v, 4 * k, { knock = 8, slow = 2, fx = item.fx, bag = w })
						breaded[#breaded + 1] = { v = v }
						S.show("label", v, { tx = "IMPANATO!", c = cg })
						S.show("tint", v, { c = cg, dur = 1.5 })
					end
				end
			end },
			{ 1.0, function()
				-- l'olio: gocce che cadono dall'alto sul punto (fermo) di ognuno
				for i = 1, #breaded do
					local b = breaded[i]
					if b.v.alive then
						b.P = S.ground(G.pos(b.v))
						S.warn(b.P, 3.2, 0.6, cf)
						S.say(b.P + UP * 4, "SFRIIII!", cf, 0.7)
						for j = 1, 4 do
							local d = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cf, neon = true, life = 0.7 })
							local s = b.P + Vector3.new(math.random() * 3 - 1.5, 9 + j, math.random() * 3 - 1.5)
							S.fly(d, s, b.P + UP * 0.5, 0.6, 0)
						end
					end
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				for i = 1, #breaded do
					local b = breaded[i]
					if b.P then
						S.fx("pop", { c = cf, pos = b.P + UP, r = 3 })
						local n = S.hit(u, b.P, 3.2, 7 * k, { knock = 20, burn = 1.5, fx = item.fx, bag = w })
						if n > 0 then
							S.show("label", b.P + UP * 4, { tx = "CROCCANTE!", c = cg })
						end
					end
				end
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 0 then
				return
			end
			bread(ps, item, w)
		end,
	}
end
