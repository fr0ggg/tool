-- ORSO (stella B): si alza sulle zampe di dietro e ruggisce (cerchio marrone sotto il nemico),
-- poi lo stritola in un abbraccio ("CRIC! CROC!") e lo scaraventa lontano. Dietro di lui spunta
-- un albero: l'orso lo scuote e ne cadono alveari ronzanti (un cerchio giallo per ciascuno) che si
-- rompono addosso ai nemici in uno sciame di api.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(130, 85, 50)
	local HONEY = Color3.fromRGB(255, 190, 40)

	-- si alza su due zampe: inclina tutto il modello all'indietro per "durata" secondi
	local function rear(me, dur, deg)
		local model = me.model
		local h = math.clamp(me.height or 3, 1.5, 12)
		S.anim(dur, function(a)
			if not (me.alive and model.Parent) then
				return
			end
			local up = math.min(1, a * 4, (1 - a) * 4)
			local look = me.facing or Vector3.new(0, 0, -1)
			local base = S.face(me.pos + UP * (me.hover or 0), look)
			S.place(model, base * CFrame.new(0, 0, h * 0.4) * CFrame.Angles(math.rad(deg) * up, 0, 0) * CFrame.new(0, 0, -h * 0.4))
		end)
	end

	local function hug(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FUR)
		S.hold(me, 4.4)
		me.facing = G.flatDir(me.pos, G.pos(t))

		-- 1) in piedi e ruggito
		rear(me, 1.6, 55)
		S.say(model, "GROOOAR!", FUR, 1)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(30), 0, 0), 0.15)
		S.pose(model, "LegFL", CFrame.Angles(math.rad(-70), 0, 0), 0.25)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.25)
		S.warn(S.ground(G.pos(t)), 3.5, 0.7, c)
		S.shake(me.pos, 0.8)
		local caught = false
		S.seq({
			-- 2) abbraccio stritolante
			{ 0.7, function()
				if not (me.alive and t.alive) then
					return
				end
				S.pose(model, "Jaw", CFrame.new(), 0.15)
				local q = G.pos(t)
				if Vector3.new(q.X - me.pos.X, 0, q.Z - me.pos.Z).Magnitude > 7 then
					S.say(model, "UFF!", FUR, 0.6)
					return
				end
				caught = true
				S.status(t, "grab", 1.2, 1, me)
				S.fx("grab", { model = model, target = t.model })
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-40), math.rad(30), 0), 0.15)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-40), math.rad(-30), 0), 0.15)
			end },
			{ 0.9, function()
				if caught and me.alive and t.alive and S.alive(rec) then
					S.hitOne(me, t, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					S.say(G.pos(t) + UP * 3, "CRIC!", Color3.new(1, 1, 1), 0.5)
				end
			end },
			{ 1.3, function()
				if caught and me.alive and t.alive and S.alive(rec) then
					S.hitOne(me, t, 5 * k, { knock = 0, bag = rec })
					S.say(G.pos(t) + UP * 3, "CROC!", Color3.new(1, 1, 1), 0.5)
				end
			end },
			-- 3) lancio lontano
			{ 1.6, function()
				if model.Parent then
					S.pose(model, "LegFL", CFrame.new(), 0.2)
					S.pose(model, "LegFR", CFrame.new(), 0.2)
				end
				if caught and me.alive and t.alive then
					local dir = me.facing or G.flatDir(me.pos, G.pos(t))
					S.hitOne(me, t, 3 * k, { knock = 0, bag = rec })
					G.knock(t, dir * 85 + UP * 45)
					S.say(model, "VOLA!", FUR, 0.8)
				end
			end },
			-- 4) l'albero e gli alveari
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local dir = me.facing or Vector3.new(0, 0, -1)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local L = S.ground(me.pos + dir * 10)
				local root = S.ground(me.pos - dir * 3 + side * 4)
				local th = 11
				local tree = S.prop("tree", "oak", { Color3.fromRGB(60, 140, 50), Color3.fromRGB(110, 75, 45) }, th)
				S.place(tree, CFrame.new(root - UP * th))
				S.fx("uproot", { pos = root, r = 4 })
				S.anim(0.5, function(a)
					if tree.Parent then
						S.place(tree, CFrame.new(root - UP * th * (1 - S.ease.out(a))))
					end
				end)
				S.seq({
					{ 0.6, function()
						if not (tree.Parent and S.alive(rec)) then
							return
						end
						S.say(tree, "FRUSC FRUSC!", Color3.fromRGB(150, 230, 120), 1)
						S.anim(0.9, function(a)
							if tree.Parent then
								S.place(tree, CFrame.new(root) * CFrame.Angles(math.sin(a * 30) * 0.08, 0, math.cos(a * 26) * 0.08))
							end
						end)
						local foes = G.targets(me.team, L, 22)
						for i = 1, 3 do
							S.seq({
								{ (i - 1) * 0.2, function()
									if not S.alive(rec) then
										return
									end
									local o = foes[((i - 1) % math.max(1, #foes)) + 1]
									local spot
									if o and o.u.alive then
										spot = S.ground(G.pos(o.u) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 3)
									else
										spot = S.ground(L + side * ((i - 2) * 4))
									end
									S.warn(spot, 3.5, 0.8, HONEY)
									local hive = S.part({ size = Vector3.new(1.6, 2, 1.6), shape = "Ball", color = HONEY, mat = "Sand", life = 3 })
									S.fly(hive, root + UP * th * 0.75, spot + UP * 0.8, 0.8, 3, function()
										S.fx("pop", { pos = spot, r = 3, c = HONEY })
										S.show("glyphs", spot + UP, { tx = "Z", c = HONEY, n = 8, mode = "spin" })
										if me.alive and S.alive(rec) then
											local n = S.hit(me, spot, 3.5, 5 * k, { knock = 10, fx = { poison = true }, bag = rec })
											if n > 0 then
												S.say(spot + UP * 3, "BZZZZ!", HONEY, 0.8)
											end
										end
										S.fade(hive, 0.8)
									end, 1)
								end },
							})
						end
					end },
					{ 2.4, function()
						if tree.Parent then
							S.fade(tree, 0.6)
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 9,
				pause = 4.2,
				fn = function(me, t)
					return hug(me, t, rec)
				end,
			}
		end,
	}
end
