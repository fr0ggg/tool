-- FALCE (stella E, arma): i colpi normali restano. Al primo colpo e poi ogni 3 la falce gira sopra la
-- testa "VUUUM..." e la sua lama disegna a terra una luna sottile e verde davanti a te (l'avviso: la luna
-- si accende pezzo per pezzo). Poi fai un passo avanti e cala in un arco larghissimo che taglia la luna: da ogni nemico
-- preso si stacca una scintilla verde che vola fino a te e ti cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 140)
	local N = 9

	local function reap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 9 * sz
		local dir = S.dir(u, ps.aim)
		local center = S.ground(G.pos(u) + dir * 5)
		local yaw0 = math.atan2(-dir.X, -dir.Z)
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		-- la falce che gira sopra la testa
		local blade = S.model(item, { height = 3.5 * sz })
		S.remove(blade, 1.1)
		S.say(u.model, "VUUUM...", c, 0.7)
		S.anim(0.65, function(a)
			if blade.Parent and u.root then
				S.place(blade, CFrame.new(G.pos(u) + UP * 4) * CFrame.Angles(0, a * 14, 0) * CFrame.Angles(math.pi / 2, 0, 0))
			end
		end)
		-- la luna sottile a terra: pezzi tangenti su un arco di 150 gradi, accesi uno alla volta
		local moon = {}
		for i = 1, N do
			local ang = yaw0 + math.rad(-75 + 150 * (i - 1) / (N - 1))
			local p = center + Vector3.new(-math.sin(ang), 0, -math.cos(ang)) * R + UP * 0.12
			local th = 0.25 + 0.5 * math.sin(math.pi * (i - 1) / (N - 1))
			moon[i] = S.part({ size = Vector3.new(th, 0.08, R * 0.32), cf = CFrame.new(p) * CFrame.Angles(0, ang + math.pi / 2, 0), color = c, neon = true, transp = 1, life = 1.6 })
			G.after(0.05 * i, function()
				moon[i].Transparency = 0.25
			end, "falce")
		end
		G.after(0.65, function()
			for i = 1, N do
				S.fade(moon[i], 0.6)
			end
			if not (u.alive and u.root) then
				return
			end
			-- giu' in un arco larghissimo, con un passo in avanti
			G.motion(u, "dash", dir * 20, 0.25)
			if blade.Parent then
				S.anim(0.2, function(a)
					if blade.Parent and u.root then
						local ang = yaw0 + math.rad(80 - 160 * a)
						local p = G.pos(u) + Vector3.new(-math.sin(ang), 0, -math.cos(ang)) * (R * 0.4) + UP * 1.5
						S.place(blade, CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0, -math.cos(ang))))
					end
				end)
			end
			S.fx("swing", { model = u.model, c = c, arc = 150, reach = R })
			local list = S.targets(u.team, center, R + 1)
			local cosA = math.cos(math.rad(80))
			for i = 1, #list do
				local t = list[i].u
				if G.flatDir(center, G.pos(t)):Dot(dir) >= cosA or list[i].d < 2 then
					S.hitOne(u, t, 8 * k, { knock = 30, fx = item.fx, bag = w })
					local spark = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = 1 })
					S.fly(spark, G.pos(t) + UP * 2, G.pos(u) + UP * 2, 0.5, 4, function()
						S.remove(spark)
						if u.alive then
							G.heal(u, 3 * k, u)
						end
					end)
				end
			end
		end, "falce")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return reap(ps, item, w)
		end,
	}
end
