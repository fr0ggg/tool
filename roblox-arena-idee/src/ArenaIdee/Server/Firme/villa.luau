-- VILLA (stella E, sradicare): davanti a te il terreno si strappa e sale la villa con tutto il giardino
-- (prato e piscina). Prima la piscina si rovescia in avanti come un'onda (striscia d'avviso, "SPLASH!"),
-- poi sollevi la villa sopra la testa e la scagli dove sta il nemico (cerchio d'avviso): all'impatto
-- dalle finestre volano via un lampadario e due quadri che ricadono intorno, ognuno col suo cerchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(90, 190, 80)
	local POOL = Color3.fromRGB(70, 180, 255)
	local GOLD = Color3.fromRGB(255, 210, 80)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local water = G.fxColor(item.fx, cols[3] or POOL)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = S.ground(G.pos(u) + dir * 7)
		-- 1) la villa sale col suo giardino
		S.fx("uproot", { pos = base, r = 8 })
		S.say(u.model, "TUTTA INTERA!", GOLD, 0.9)
		local villa = S.model(item, { height = 8 * sz })
		S.remove(villa, 6)
		local lawn = S.part({ size = Vector3.new(12, 0.6, 9) * sz, color = GRASS, mat = "Grass", life = 6 })
		local pool = S.part({ size = Vector3.new(5, 0.5, 3.5) * sz, color = water, mat = "Glass", transp = 0.25, life = 6 })
		local garden = function(y, tilt)
			local cf = S.face(base + UP * y, dir)
			lawn.CFrame = cf
			pool.CFrame = cf * CFrame.new(0, 0.35, -3.2 * sz) * CFrame.Angles(tilt or 0, 0, 0)
			S.place(villa, cf * CFrame.new(0, 0.3, 1.5 * sz))
		end
		S.anim(0.6, function(a)
			garden(-6 + 6.5 * S.ease.back(a))
		end)
		-- 2) la piscina si rovescia come un'onda in avanti
		local a0 = base + dir * 3
		local b0 = base + dir * 18
		S.seq({
			{ 0.6, function()
				for i = 1, 3 do
					S.warn(S.ground(a0:Lerp(b0, i / 3)), 3.5, 0.6, water)
				end
				S.say(pool, "OPLA'...", water, 0.6)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.remove(pool)
				local wave = S.part({ shape = "Wedge", size = Vector3.new(8 * sz, 3, 4), color = water, mat = "Glass", transp = 0.3, life = 1 })
				S.anim(0.5, function(a)
					if wave.Parent then
						wave.CFrame = S.face(a0:Lerp(b0, a) + UP * (1.5 - a), -dir)
					end
				end, function()
					S.remove(wave)
				end)
				S.line(u, a0, b0, 3.5, 5 * k, { knock = 35, slow = 1.5, fx = item.fx, bag = rec })
				S.show("label", b0 + UP * 3, { tx = "SPLASH!", c = water })
			end },
			-- 3) su sopra la testa e via verso il nemico
			{ 1.4, function()
				if not (S.alive(rec) and u.alive and villa.Parent) then
					return
				end
				S.fade(lawn, 0.4)
				local e = S.enemy(u, 50)
				local land = S.ground(e and G.pos(e) or (G.pos(u) + dir * 20))
				local r = 7 * sz
				S.warn(land, r, 1.1, Color3.fromRGB(255, 70, 50))
				S.say(u.model, "TE LA REGALO!", GOLD, 0.8)
				local top = G.pos(u) + UP * (7 + 4 * sz)
				S.fly(villa, S.cf(villa).Position, top, 0.35, 0, function()
					S.fly(villa, top, land, 0.75, 6, function()
						if not S.alive(rec) then
							return
						end
						S.fx("quake", { pos = land, r = r })
						S.hit(u, land, r, 11 * k, { knock = 55, up = 20, fx = item.fx, bag = rec })
						S.show("props", land + UP * 4, { c = GOLD, n = 6 })
						-- 4) dalle finestre: lampadario e quadri
						local loot = { { "lamp", "chandelier" }, { "art", "canvas" }, { "art", "canvas" } }
						for i = 1, 3 do
							local p = S.prop(loot[i][1], loot[i][2], { GOLD, cols[1] or Color3.new(1, 1, 1) }, 2)
							S.remove(p, 3)
							local to = S.ground(land + side * ((i - 2) * 8) + dir * (i == 2 and 9 or 4))
							S.warn(to, 3, 0.7, GOLD)
							S.fly(p, land + UP * 6, to + UP, 0.7, 7, function()
								S.hit(u, to, 3, 3 * k, { knock = 20, stun = 0.4, bag = rec })
								S.fx("poof", { pos = to, r = 2, c = GOLD })
								S.fade(p, 0.4)
							end, 1)
						end
						G.after(1.2, function()
							if villa.Parent then
								S.fade(villa, 0.6)
							end
						end, "firma")
					end)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
