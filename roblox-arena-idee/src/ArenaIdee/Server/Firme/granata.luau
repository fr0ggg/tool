-- GRANATA (stella B): togli la sicura ("CLIC!", l'anello vola via girando) e la lanci bassa come una
-- boccia: rotola sul prato lasciando un solco fino in mezzo ai nemici e si ferma ticchettando "TIC... TIC...".
-- Poi si apre a spicchi e ne saltano fuori tre granatine che balzano in tre direzioni diverse (ognuna
-- con il suo cerchio verde oliva dove cade) e scoppiano una dopo l'altra: "POP! POP! POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OLIVE = Color3.fromRGB(120, 140, 60)
	local STEEL = Color3.fromRGB(200, 200, 205)
	local DIRT = Color3.fromRGB(100, 80, 55)
	local FLASH = Color3.fromRGB(255, 200, 80)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLASH)
		local me = (u and u.root) and u.root.Position or spot
		local start = S.ground(me + dir * 2)
		local nade = S.model(item, { height = math.clamp(item.height * (item.size or 1), 1.2, 3) })
		rec.model = nade
		local h = math.clamp(S.height(nade), 1, 3.5)
		S.place(nade, S.face(start + UP * (h * 0.5 + 1.5), dir))
		local extra = {}
		rec.extra = extra

		-- 1) via la sicura
		S.say(nade, "CLIC!", STEEL, 0.7)
		local pin = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.8, 0.8), color = STEEL, mat = "Metal", life = 2 })
		local pp = start + UP * (h + 1.6)
		S.fly(pin, pp, S.ground(pp - dir * 4 + Vector3.new(-dir.Z, 0, dir.X) * 2) + UP * 0.1, 0.6, 3, function()
			S.fade(pin, 0.5)
		end, 3)

		-- 2) rotola come una boccia verso i nemici
		local stopAt
		S.seq({
			{ 0.4, function()
				if not okm(rec, nade) then
					return
				end
				local e = S.enemy(u, 45)
				local goal = e and G.pos(e) or (start + dir * 18)
				local d = G.flatDir(start, goal)
				if d.Magnitude < 0.1 then
					d = dir
				end
				-- si ferma un po' prima del nemico (in mezzo al gruppo)
				local dist = math.clamp((Vector3.new(goal.X, start.Y, goal.Z) - start).Magnitude - 2, 6, 30)
				stopAt = S.ground(start + d * dist)
				local from = S.cf(nade).Position
				local groove = 0
				S.anim(1.0, function(a)
					if not nade.Parent then
						return
					end
					local e2 = S.ease.out(a)
					local p = S.ground(from:Lerp(stopAt, e2)) + UP * (h * 0.5 + math.abs(math.sin(a * 7)) * 0.4 * (1 - a))
					S.place(nade, S.face(p, d) * CFrame.Angles(-e2 * dist / (h * 0.5), 0, 0))
					if a >= groove then
						groove = a + 0.12
						local g = S.ground(p) + UP * 0.05
						local s = S.part({ size = Vector3.new(0.5, 0.06, 2), cf = S.face(g, d), color = DIRT, life = 2 })
						S.fade(s, 1.8)
					end
				end, function()
					if okm(rec, nade) then
						S.say(nade, "TIC... TIC...", Color3.new(1, 1, 1), 1)
						S.show("tint", nade, { c = Color3.fromRGB(255, 60, 40), dur = 1 })
					end
				end)
			end },
			-- 3) si apre e saltano fuori tre granatine
			{ 2.4, function()
				if not (okm(rec, nade) and stopAt) then
					return
				end
				local center = S.cf(nade).Position
				S.fx("pop", { pos = center, r = 2, c = OLIVE })
				S.show("props", center, { c = OLIVE, n = 6, mode = "wedge", size = 0.5 })
				S.say(center + UP * 2, "SORPRESA!", OLIVE, 0.7)
				nade:Destroy()
				local list = G.targets(u.team, center, 25)
				local d0 = (#list > 0) and G.flatDir(center, G.pos(list[1].u)) or dir
				if d0.Magnitude < 0.1 then
					d0 = dir
				end
				for i = 1, 3 do
					local land
					local t = list[i]
					if t then
						land = S.ground(G.pos(t.u))
					elseif list[1] then
						-- un solo nemico: le altre gli cadono ai lati (una a destra, una a sinistra)
						local ep = G.pos(list[1].u)
						local sd = Vector3.new(-d0.Z, 0, d0.X)
						land = S.ground(ep + sd * ((i == 2) and 3.5 or -3.5) + d0 * 1.5)
					else
						-- senza altri nemici: a ventaglio attorno (120 gradi l'una dall'altra)
						local ang = (i - 1) * (math.pi * 2 / 3)
						local dd = CFrame.Angles(0, ang, 0):VectorToWorldSpace(d0)
						land = S.ground(center + dd * (i == 1 and 6 or 7))
					end
					local mini = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.1, 0.9), color = item.colors[1] or OLIVE, mat = "Metal", life = 3 })
					extra[#extra + 1] = mini
					local delay = (i - 1) * 0.25
					S.warn(land, 4.5, 0.8 + delay, OLIVE)
					S.fly(mini, center + UP * 0.6, land + UP * 0.5, 0.8 + delay, 6 + i * 2, function()
						S.remove(mini)
						if not S.alive(rec) then
							return
						end
						S.fx("boom", { pos = land, r = 4.5, c = c })
						S.show("label", land + UP * 4, { tx = "POP!", c = FLASH })
						S.hit(u, land + UP * 1.5, 4.5, 9 * k, { knock = 40, up = 18, fx = item.fx, bag = rec })
					end, 2)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5
			rec.expires = G.now() + 5
			run(rec, spot or S.front(u, 5), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
