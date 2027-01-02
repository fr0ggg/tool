-- SGUARDO SIGMA (stella D, potere): il potenziamento normale resta (colpi piu' forti). In piu' cala il
-- silenzio ("...") e sopra la tua testa spuntano due sopracciglia scure, serissime. Il tuo sguardo e' un
-- cono grigio che si accende davanti a te: chi ci sta dentro si sente a disagio, suda e arretra di
-- un passo, tre volte. Poi un sopracciglio si alza piano (cerchio dorato = avviso) e... onda d'urto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 40, 48)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local SWEAT = Color3.fromRGB(120, 190, 255)

	local function stare(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local dark = item.colors[1] or DARK
		local range = 22 * math.clamp(item.size or 1, 0.8, 1.6)
		local e = S.enemy(u, 40)
		local dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		-- le sopracciglia sopra la testa (la destra si alzera')
		local browL = S.part({ size = Vector3.new(1.1, 0.25, 0.3), color = dark, life = 4.2 })
		local browR = S.part({ size = Vector3.new(1.1, 0.25, 0.3), color = dark, life = 4.2 })
		local lift = 0
		S.anim(4, function()
			if not (u.alive and u.root and browL.Parent) then
				return
			end
			local base = S.face(G.pos(u) + UP * 3.4, dir)
			browL.CFrame = base * CFrame.new(-0.7, 0, -0.6) * CFrame.Angles(0, 0, math.rad(-12))
			browR.CFrame = base * CFrame.new(0.7, lift * 0.6, -0.6) * CFrame.Angles(0, 0, math.rad(12 + lift * 25))
		end)
		S.say(u.model, "...", Color3.new(1, 1, 1), 1.6)
		S.fx("aura", { model = u.model, c = dark, r = 4, time = 3 })
		S.show("tint", u, { c = dark, dur = 3 })
		-- tre passi indietro dei nemici nel cono (il cono si vede 0,6 s prima)
		for i = 1, 3 do
			local t0 = (i - 1) * 0.8
			S.seq({
				{ t0, function()
					if u.alive then
						S.fx("cone", { c = dark, dir = dir, from = G.pos(u), range = range })
					end
				end },
				{ t0 + 0.6, function()
					if not u.alive then
						return
					end
					local p0 = G.pos(u)
					local list = S.targets(u.team, p0, range)
					for j = 1, #list do
						local o = list[j].u
						local d = G.flatDir(p0, G.pos(o))
						if d:Dot(dir) > 0.6 then
							S.hitOne(u, o, 2 * k, { knock = 0, bag = bag })
							S.status(o, "slow", 0.8, 1, u)
							G.knock(o, d * 30 + UP * 5)
							S.show("props", G.pos(o) + UP * 3, { c = SWEAT, n = 3, mode = "ball" })
							if i == 1 then
								S.show("label", o, { tx = "...?", c = SWEAT })
							end
						end
					end
				end },
			})
		end
		-- il sopracciglio si alza e parte l'onda (il cerchio resta fermo dove compare)
		local wp
		S.seq({
			{ 2.3, function()
				if not u.alive then
					return
				end
				wp = S.ground(G.pos(u))
				S.warn(wp, 14, 0.7, c)
				S.anim(0.6, function(a)
					lift = S.ease.back(a)
				end)
			end },
			{ 3.0, function()
				if not (u.alive and wp) then
					return
				end
				local p = wp
				S.show("label", G.pos(u) + UP * 5, { tx = "!", c = c })
				S.show("ring", p, { c = c, r = 14, dur = 0.6 })
				S.fx("nova", { pos = p, r = 14, c = c })
				S.shake(p, 1.5)
				S.hit(u, p, 14, 9 * k, { knock = 60, up = 30, fx = item.fx, bag = bag })
				S.fade(browL, 0.5)
				S.fade(browR, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			stare(ps, item)
		end,
	}
end
