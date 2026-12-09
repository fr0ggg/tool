-- KITSUNE (stella D, creatura): la volpe magica corre e morde come sempre. In piu' le sue LANTERNE DI
-- CODA: si ferma, la coda si drizza ("KON!") e dietro di lei si apre un ventaglio di code di luce, con
-- una fiammella azzurra in punta a ognuna. Le fiammelle si staccano una alla volta e vanno a fare la
-- ronda attorno al nemico come lanterne (a terra si accende il cerchio azzurro), poi si tuffano su di
-- lui una dopo l'altra ("FU!"): chi viene preso resta confuso e vede doppio ("?!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAME = Color3.fromRGB(90, 180, 255)
	local FUR = Color3.fromRGB(255, 245, 235)

	local function lanterns(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLAME)
		local h = math.clamp(me.height or 3, 2, 8)
		local N = 5
		S.hold(me, 3.6)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.pose(model, "Tail", CFrame.Angles(math.rad(70), 0, 0), 0.3)
		S.say(model, "KON!", c, 0.8)
		-- ventaglio di code di luce con le fiammelle in punta
		local tails, flames, free = {}, {}, {}
		for i = 1, N do
			tails[i] = S.part({ size = Vector3.new(0.5, 0.5, h * 0.8), color = FUR, neon = true, transp = 0.3, life = 3.6 })
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = 3.6 })
		end
		local center
		S.loop(function(dt, tt)
			if not (me.alive and S.alive(rec)) or tt > 3.5 then
				for i = 1, N do
					S.remove(tails[i])
					S.remove(flames[i])
				end
				return false
			end
			local back = me.pos - me.facing * (h * 0.4) + UP * (h * 0.5)
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			local open = math.min(1, tt * 3)
			for i = 1, N do
				local ang = ((i - 1) / (N - 1) - 0.5) * math.rad(140) * open + math.sin(tt * 4 + i) * 0.08
				local tdir = (UP * math.cos(ang) + side * math.sin(ang)) * 0.8 - me.facing * 0.4
				local tip = back + tdir.Unit * (h * 0.8)
				if tails[i].Parent then
					tails[i].CFrame = CFrame.lookAt((back + tip) / 2, tip)
				end
				if flames[i].Parent then
					if free[i] then
						local a = tt * 3 + i * (math.pi * 2 / N)
						flames[i].CFrame = CFrame.new(center + Vector3.new(math.cos(a) * 3.5, 2 + math.sin(tt * 6 + i) * 0.4, math.sin(a) * 3.5))
					else
						flames[i].CFrame = CFrame.new(tip + UP * 0.4)
					end
				end
			end
			return true
		end, 4)
		S.seq({
			-- le fiammelle partono una alla volta e fanno la ronda (posizione fissata: l'avviso)
			{ 0.5, function()
				if not t.alive then
					return
				end
				center = S.ground(G.pos(t))
				S.warn(center, 3.5, 1.3, c)
				for i = 1, N do
					G.after((i - 1) * 0.1, function()
						free[i] = true
					end, "kitsune")
				end
			end },
			-- si tuffano una dopo l'altra
			{ 1.8, function()
				for i = 1, N do
					G.after((i - 1) * 0.22, function()
						if not (me.alive and S.alive(rec) and center and flames[i].Parent) then
							return
						end
						S.fx("line", { c = c, from = flames[i].Position, to = center + UP, w = 0.4 })
						S.remove(flames[i])
						S.fx("pop", { c = c, pos = center + UP, r = 2 })
						if i == 1 then
							S.show("label", center + UP * 5, { tx = "FU!", c = c })
						end
						local n, list = S.hit(me, center, 3.5, 3.5 * k, { fx = item.fx, knock = 10, bag = rec })
						if i == N and list then
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.6, 1, me)
								S.show("glyphs", list[j].u, { tx = "?!", c = c, mode = "spin" })
							end
						end
					end, "kitsune")
				end
			end },
			{ 3.0, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.new(), 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3,
				next = G.now() + 1,
				fn = function(me, t)
					return lanterns(me, t, rec)
				end,
			}
		end,
	}
end
