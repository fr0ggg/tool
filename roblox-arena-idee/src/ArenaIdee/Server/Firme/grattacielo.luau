-- GRATTACIELO (stella B): accanto al nemico il terreno si gonfia e il grattacielo spunta come una pianta
-- che cresce, ondeggiando a destra e sinistra. Poi "CRIIIC...": per terra si accende la striscia dove
-- cadra' e il palazzo si abbatte come un albero tagliato, attraverso il nemico. All'impatto vetri e
-- scrivanie volano da tutte le parti, poi le macerie svaniscono nella polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(150, 220, 255)
	local DUST = Color3.fromRGB(200, 195, 185)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local c = G.fxColor(item.fx, item.colors[1] or GLASS)
		local H = 26 * sz
		local e = S.enemy(u, 30)
		local target = S.ground(e and G.pos(e) or (spot + dir * 5))
		local toT = G.flatDir(G.pos(u), target)
		local side = Vector3.new(-toT.Z, 0, toT.X)
		if math.random() < 0.5 then
			side = -side
		end
		-- la base sta di lato al nemico, e il palazzo cade attraverso di lui (mai verso di te)
		local base = S.ground(target + side * (H * 0.6))
		local fall = -side
		local face = S.face(base, fall)

		local tower = S.model(item, { height = H })
		rec.model = tower
		S.place(tower, face * CFrame.new(0, -H, 0))
		S.fx("uproot", { pos = base, r = 6 * sz })
		S.say(base + UP * 3, "CRESCO!", c, 0.9)

		-- 1) spunta come una pianta che cresce, ondeggiando
		pcall(function()
			tower:ScaleTo(0.2)
		end)
		S.anim(1.3, function(a)
			if not tower.Parent then
				return
			end
			local s = 0.2 + 0.8 * S.ease.back(a)
			pcall(function()
				tower:ScaleTo(math.max(0.05, s))
			end)
			local sway = math.sin(a * math.pi * 5) * (1 - a) * 0.18
			S.place(tower, face * CFrame.new(0, -H * 0.3 * (1 - a), 0) * CFrame.Angles(0, 0, sway))
		end, function()
			if tower.Parent then
				pcall(function()
					tower:ScaleTo(1)
				end)
				S.place(tower, face)
			end
		end)
		S.shake(base, 1.5)

		-- 2) "CRIIIC...": la striscia di caduta
		S.seq({
			{ 1.5, function()
				if not (tower.Parent and S.alive(rec)) then
					return
				end
				S.say(base + UP * H, "CRIIIC...", Color3.new(1, 1, 1), 1)
				for i = 1, 4 do
					S.warn(S.ground(base + fall * (H * (i - 0.5) / 4)), 4 * sz, 1.0, Color3.fromRGB(255, 80, 60))
				end
				S.fx("line", { from = base + UP * 0.2, to = base + fall * H + UP * 0.2, c = Color3.fromRGB(255, 80, 60), w = 6 * sz })
				-- scricchiola un po'
				S.anim(0.6, function(a)
					if tower.Parent then
						S.place(tower, face * CFrame.Angles(-math.sin(a * 30) * 0.02 - a * 0.06, 0, 0))
					end
				end)
			end },
			-- 3) cade come un albero tagliato
			{ 2.5, function()
				if not (tower.Parent and S.alive(rec)) then
					return
				end
				S.anim(0.75, function(a)
					if tower.Parent then
						S.place(tower, face * CFrame.Angles(-(0.06 + (math.pi / 2 - 0.06) * a * a), 0, 0))
					end
				end, function()
					if not (tower.Parent and S.alive(rec)) then
						return
					end
					local tip = base + fall * H
					S.line(u, base, tip, 4 * sz, 18 * k, { bag = rec, fx = item.fx, knock = 60, stun = 0.6 })
					S.fx("quake", { big = true, pos = base + fall * (H / 2), r = H * 0.6 })
					S.shake(base + fall * (H / 2), 3)
					S.show("label", base + fall * (H / 2), { tx = "CRAAASH!", c = c })
					-- vetri e scrivanie che volano
					for i = 1, 7 do
						local from = base + fall * (H * i / 8) + UP * 2
						local a = math.random() * math.pi * 2
						local to = S.ground(from + Vector3.new(math.cos(a), 0, math.sin(a)) * (6 + math.random() * 8))
						local shard = S.part({ size = Vector3.new(1.4, 1.8, 0.15), color = GLASS, mat = "Glass", transp = 0.3, life = 2 })
						S.fly(shard, from, to + UP * 0.2, 0.7, 6 + math.random() * 6, function()
							S.fade(shard, 0.5)
						end, 2)
					end
					for i = 1, 3 do
						local from = base + fall * (H * (i + 0.5) / 4.5) + UP * 2
						local to = S.ground(from + side * ((i % 2 == 0) and 9 or -9) + fall * (math.random() * 4))
						local desk = S.prop("table", "desk", { Color3.fromRGB(150, 110, 70), Color3.fromRGB(90, 90, 95) }, 2)
						S.fly(desk, from, to + UP * 0.5, 0.8, 10, function()
							S.fx("poof", { pos = to, r = 2, c = DUST })
							S.fade(desk, 0.6)
						end, 1.5)
					end
				end)
			end },
			-- 4) polvere e sparisce
			{ 5.0, function()
				if tower.Parent then
					S.show("smoke", base + fall * (H / 2), { c = DUST, n = 10 })
					S.fade(tower, 1)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
