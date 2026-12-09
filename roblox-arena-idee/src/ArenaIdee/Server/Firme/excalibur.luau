-- EXCALIBUR (stella G, mischia): i fendenti di luce restano. Al primo colpo e poi ogni quarto, sotto il
-- nemico si allarga uno specchio d'acqua scintillante: il lago. Dal cielo scende una spada di luce enorme
-- a punta in giu', che resta sospesa e trema ("DAL LAGO...") mentre il cerchio d'oro si accende. Poi si
-- tuffa nel lago: "SPLASH!" colpo al centro e un'onda ad anello che corre fino alla riva e travolge chi c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 220, 110)
	local LIGHT = Color3.fromRGB(255, 250, 225)
	local WATER = Color3.fromRGB(80, 170, 255)

	local function lake(ps, item, w)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 7 * sz
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = WATER, neon = true, transp = 0.45, life = 2.6 })
		local flat = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
		S.anim(0.4, function(a)
			if pool.Parent then
				local r = 2 * R * S.ease.out(a)
				pool.Size = Vector3.new(0.12, r, r)
				pool.CFrame = flat
			end
		end)
		-- la spada di luce, punta in giu'
		local blade = S.part({ size = Vector3.new(1.2, 10, 0.3) * sz, color = LIGHT, neon = true, transp = 0.15, life = 2.2 })
		local guard = S.part({ size = Vector3.new(4.2, 0.5, 0.7) * sz, color = item.colors[2] or GOLD, mat = "Metal", life = 2.2 })
		local grip = S.part({ size = Vector3.new(0.6, 2.2, 0.6) * sz, color = item.colors[1] or GOLD, mat = "Metal", life = 2.2 })
		local st = { y = 22 }
		local function put(j)
			local base = CFrame.new(P + UP * st.y + Vector3.new(j or 0, 0, 0))
			blade.CFrame = base * CFrame.new(0, 5 * sz, 0)
			guard.CFrame = base * CFrame.new(0, 10.2 * sz, 0)
			grip.CFrame = base * CFrame.new(0, 11.5 * sz, 0)
		end
		put()
		S.anim(0.5, function(a)
			st.y = 22 - 12 * S.ease.out(a)
			put(math.sin(a * 40) * 0.12)
		end)
		S.warn(P, 3, 0.9, c)
		S.say(P + UP * 4, "DAL LAGO...", WATER, 0.9)
		S.show("sparkle", P + UP, { c = WATER, n = 10 })
		G.after(0.9, function()
			if not u.alive then
				return
			end
			-- si tuffa: SPLASH al centro
			S.anim(0.12, function(a)
				st.y = 10 * (1 - a) - 2 * a
				put()
			end, function()
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = WATER, size = 1.3 })
				S.fx("geyser", { pos = P, r = 3, c = WATER })
				local _, hit = S.hit(u, P, 3, 10 * k, { knock = 15, up = 22, fx = item.fx, bag = w })
				S.show("ring", P + UP * 0.3, { c = WATER, r = R })
				-- l'onda ad anello corre fino alla riva (chi e' gia' stato colpito al centro e' salvo)
				local seen = {}
				for i = 1, #(hit or {}) do
					seen[hit[i].u] = true
				end
				S.anim(0.45, function(a)
					local r = 3 + (R - 3) * a
					local list = S.targets(u.team, P, r + 1)
					for i = 1, #list do
						local t = list[i].u
						local tp = G.pos(t)
						local fd = Vector3.new(tp.X - P.X, 0, tp.Z - P.Z).Magnitude
						if not seen[t] and fd >= r - 2 then
							seen[t] = true
							S.hitOne(u, t, 5 * k, { knock = 45, fx = item.fx, bag = w })
						end
					end
				end)
			end)
		end, "excalibur")
		G.after(1.4, function()
			S.fade(blade, 0.5)
			S.fade(guard, 0.5)
			S.fade(grip, 0.5)
			S.show("sparkle", P + UP, { c = GOLD, n = 12 })
		end, "excalibur")
		G.after(2, function()
			if pool.Parent then
				S.fade(pool, 0.5)
			end
		end, "excalibur")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			lake(ps, item, w)
		end,
	}
end
