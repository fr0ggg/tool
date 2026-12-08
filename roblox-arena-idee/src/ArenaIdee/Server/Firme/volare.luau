-- VOLARE (stella C, potere): il volo normale resta. Ti stacchi da terra con una spinta: un anello di
-- vento bianco e piume che si allarga sul prato (spinge via, senza danni). Dopo un po' "PICCHIATA!":
-- sotto il nemico piu' vicino si accende un bersaglio dorato, davanti a te compare un pugno di luce e
-- scendi in picchiata con una scia di piume: l'impatto ("SBAAM!") apre una crepa e sbalza via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 90)
	local FEATHER = Color3.fromRGB(250, 250, 255)

	local function soar(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local p0 = S.ground(G.pos(u))

		-- 1) decollo: anello di vento e piume (solo spinta)
		S.say(u.model, "SU!", FEATHER, 0.6)
		S.fx("pulse", { pos = p0, r = 10, c = FEATHER })
		S.show("ring", p0, { c = FEATHER, r = 10, n = 2 })
		for i = 1, 6 do
			local ang = i / 6 * math.pi * 2
			local f = S.part({ size = Vector3.new(0.3, 0.1, 1.2), pos = p0 + UP, color = FEATHER, life = 1.2 })
			S.fly(f, p0 + UP, S.ground(p0 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 8) + UP * 0.2, 1, 3, function()
				S.fade(f, 0.2)
			end, 1)
		end
		local list = G.targets(u.team, p0, 10)
		for i = 1, #list do
			G.knock(list[i].u, G.flatDir(p0, G.pos(list[i].u)) * 45 + UP * 10)
		end

		-- 2) picchiata a pugno teso
		S.seq({
			{ 3, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 40)
				local land = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
				S.say(u.model, "PICCHIATA!", c, 0.9)
				S.warn(land, 6, 0.9, c)
				S.show("spot", land, { c = c, r = 3, dur = 0.9 })
				local fist = S.prop("glove", "hand", { c, c }, 2)
				S.remove(fist, 1.4)
				local trail = 0
				S.anim(0.9, function(a)
					if not (u.alive and u.root and fist.Parent) then
						return
					end
					local p = G.pos(u)
					local d = land - p
					local here = p + d.Unit * 2
					if a > 0.6 then
						-- giu' in picchiata: il pugno va avanti e ti tira con se'
						here = p:Lerp(land + UP * 1.5, (a - 0.6) / 0.4)
						if a >= trail then
							trail = a + 0.08
							local f = S.part({ size = Vector3.new(0.3, 0.1, 1), pos = here, color = FEATHER, life = 0.7 })
							S.fade(f, 0.6)
						end
					end
					S.place(fist, CFrame.lookAt(here, here + d) * CFrame.Angles(-math.pi / 2, 0, 0))
				end, function()
					S.remove(fist)
				end)
				S.seq({
					{ 0.55, function()
						if u.alive and u.root then
							local d = land + UP * 3 - G.pos(u)
							G.motion(u, "dash", d / 0.35, 0.35)
						end
					end },
					{ 0.9, function()
						if not u.alive then
							return
						end
						S.fx("crater", { pos = land, r = 5 })
						S.fx("nova", { pos = land, r = 7, c = c })
						S.shake(land, 2)
						S.show("label", land + UP * 4, { tx = "SBAAM!", c = c })
						S.hit(u, land, 6, 11 * k, { knock = 65, fx = item.fx, bag = bag })
					end },
				})
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			soar(ps, item)
		end,
	}
end
