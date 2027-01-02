-- CAMPANELLA (stella E, aura): oltre alla spinta normale, sopra la tua testa compare la campanella di
-- scuola appesa alla staffa e comincia a dondolare (cerchio giallo a terra, 0,6 s). Poi "DRIIIN!": tre
-- onde gialle si allargano una dopo l'altra e chi viene raggiunto e' spinto via come un alunno che
-- scappa all'uscita. La terza onda e' la piu' forte. Alla fine a terra si disegna una freccia di gesso
-- "RICREAZIONE!" e tu ci scatti sopra, velocissimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 40)
	local CHALK = Color3.fromRGB(250, 250, 245)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GOLD)
		local R = math.clamp(((item.p and item.p.radius) or 16) * (item.size or 1), 10, 22)
		local dir = S.dir(u, ps.aim)
		local bell = S.prop("bell", "bell", { item.colors[1] or GOLD, item.colors[2] or Color3.fromRGB(200, 40, 40) }, 2)
		local bar = S.part({ size = Vector3.new(3, 0.3, 0.3), color = Color3.fromRGB(70, 70, 80), life = 3 })
		S.remove(bell, 3)
		local swing = 0.3
		S.anim(2.8, function(a)
			if not (bell.Parent and u.alive and u.root) then
				return
			end
			local top = G.pos(u) + UP * 6
			bar.CFrame = CFrame.new(top)
			local ang = math.sin(a * 40) * swing
			S.place(bell, CFrame.new(top) * CFrame.Angles(0, 0, ang) * CFrame.new(0, -1.6, 0))
		end, function()
			S.fade(bell, 0.3)
			S.fade(bar, 0.3)
		end)
		S.warn(S.ground(G.pos(u)), R, 1.6, c)
		S.say(u.model, "DIN... DIN...", c, 0.6)
		-- tre onde
		for w = 1, 3 do
			G.after(0.6 + (w - 1) * 0.45, function()
				if not (u.alive and u.root) then
					return
				end
				swing = 0.5 + w * 0.15
				local center = S.ground(G.pos(u))
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = c, neon = true, transp = 0.6, life = 0.8 })
				S.show("label", center + UP * (6 + w), { tx = (w == 3) and "DRIIIIIN!" or "DRIIIN!", c = c, size = 0.8 + w * 0.2 })
				S.show("ring", center + UP, { c = c, r = R, n = 1 })
				local seen = {}
				S.anim(0.5, function(a)
					if not disc.Parent then
						return
					end
					local r = 2 + (R - 2) * a
					disc.Size = Vector3.new(0.2, r * 2, r * 2)
					disc.CFrame = CFrame.new(center + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
					local list = S.targets(u.team, center, r)
					for i = 1, #list do
						local v = list[i].u
						if not seen[v] then
							seen[v] = true
							S.hitOne(u, v, ((w == 3) and 6 or 3) * k, { knock = 35 + w * 20, up = (w == 3) and 25 or 0, fx = item.fx, bag = bag })
							if w == 3 then
								S.say(v.model or (G.pos(v) + UP * 3), "SI ESCE!", CHALK, 0.8)
							end
						end
					end
				end, function()
					S.fade(disc, 0.2)
				end)
			end, "onda campanella")
		end
		-- la freccia di gesso e lo scatto verso la ricreazione
		G.after(2.1, function()
			if not (u.alive and u.root) then
				return
			end
			local a0 = S.ground(G.pos(u))
			local stem = S.part({ size = Vector3.new(0.8, 0.1, 9), color = CHALK, neon = true, life = 1.4 })
			local head = S.part({ shape = "Wedge", size = Vector3.new(0.1, 3, 2.4), color = CHALK, neon = true, life = 1.4 })
			stem.CFrame = S.face(a0 + dir * 5.5 + UP * 0.1, dir)
			head.CFrame = S.face(a0 + dir * 11 + UP * 0.1, dir) * CFrame.Angles(0, 0, math.pi / 2)
			S.title(u, "RICREAZIONE!", c)
			G.buff(u, "speed", 1.6, 3)
			G.motion(u, "dash", dir * 55, 0.25)
			S.fx("dash", { model = u.model, c = c })
			S.fade(stem, 1.2)
			S.fade(head, 1.2)
		end, "ricreazione")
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
