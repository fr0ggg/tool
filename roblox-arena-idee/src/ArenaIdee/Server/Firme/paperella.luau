-- PAPERELLA (stella D, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni 4, la
-- paperella atterra davanti al nemico e sotto di lei si allarga una pozza blu: galleggia dondolando e
-- fa "QUIIK!" tre volte; a ogni squittio un anello d'acqua parte dalla pozza (cerchio d'avviso prima)
-- e fa saltare chi c'e' dentro. Poi arriva in fila un esercito di paperelline che rimbalzano una dopo
-- l'altra sulla corsia fino alla pozza e atterrano sulle teste: "QUIK QUIK QUIK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 220, 40)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local WATER = Color3.fromRGB(80, 170, 255)

	local function parade(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or YEL
		local fxc = G.fxColor(item.fx, WATER)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local e = S.enemy(u, 40)
		local tp = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
		local dir = G.flatDir(G.pos(u), tp)
		local R = 5 * sz
		item.ready = math.max(item.ready or 0, G.now() + 2.6)

		-- 1) la paperella vola sulla pozza
		local duck = S.model(item, { height = 1.6 * sz })
		S.remove(duck, 4.6)
		S.say(u.model, "VAI PAPERA!", c, 0.6)
		S.fly(duck, G.pos(u) + UP * 2, tp + UP * 0.6, 0.5, 5, function()
			if not (duck.Parent and u.alive) then
				return
			end
			local pond = S.part({ size = Vector3.new(0.2, 1, 1), shape = "Cylinder", color = WATER, transp = 0.35, life = 4.2 })
			S.anim(4, function(a)
				if not duck.Parent then
					return
				end
				local s = 2 * R * math.min(1, a * 6)
				pond.Size = Vector3.new(0.2, s, s)
				pond.CFrame = CFrame.new(tp + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
				pond.Transparency = 0.35 + 0.65 * math.max(0, a - 0.85) / 0.15
				S.place(duck, S.face(tp + UP * (0.6 + math.sin(a * 25) * 0.25), dir) * CFrame.Angles(0, a * 6, math.sin(a * 18) * 0.2))
			end, function()
				S.fade(duck, 0.3)
			end)
			-- 2) tre squittii, ognuno col suo cerchio prima
			for i = 1, 3 do
				G.after(0.6 * (i - 1), function()
					if u.alive then
						S.warn(tp, R, 0.6, fxc)
					end
				end, "paperella avviso")
				G.after(0.6 * i, function()
					if not (u.alive and duck.Parent) then
						return
					end
					S.say(duck, "QUIIK!", c, 0.5)
					S.show("ring", tp + UP * 0.3, { c = fxc, r = R })
					S.hit(u, tp, R, 3 * k, { knock = 12, fx = item.fx, bag = w })
				end, "paperella squittio")
			end
			-- 3) l'esercito di paperelline in fila sulla corsia
			local start = S.ground(tp - dir * 15)
			G.after(2, function()
				if not u.alive then
					return
				end
				S.warn(tp, R * 0.7, 0.8, ORANGE)
				S.warn(S.ground(tp - dir * 7), 2.5, 0.8, ORANGE)
				S.say(start + UP * 3, "QUIK QUIK QUIK!", c, 1.2)
				for j = 1, 5 do
					local baby = S.prop("toy", "duck", { c, item.colors[2] or ORANGE }, 0.9)
					S.remove(baby, 2.4)
					G.after((j - 1) * 0.15, function()
						S.anim(0.85, function(a)
							if baby.Parent then
								local p = start:Lerp(tp, a) + UP * (0.5 + math.abs(math.sin(a * math.pi * 3)) * 2.5)
								S.place(baby, S.face(p, dir))
							end
						end, function()
							if baby.Parent and u.alive then
								S.hit(u, tp, R * 0.7, 2 * k, { knock = 8, bag = w })
								S.fx("pop", { pos = tp + UP, r = 1.5, c = c })
								S.fade(baby, 0.3)
							end
						end)
					end, "paperellina")
				end
			end, "paperelle in fila")
		end, 2)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return parade(ps, item, w)
		end,
	}
end
