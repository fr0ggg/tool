-- ALBERO (stella B): accanto a te la terra si gonfia e strappi l'albero con le radici che si dimenano
-- ("UFF! VIENI QUA!"). Lo usi come una scopa: davanti a te si accende il ventaglio e spazzi due volte, a
-- destra e a sinistra, buttando via chi c'e'. Poi lo pianti dritto e lo scuoti: cadono mele sulle teste
-- dei nemici (ognuna col suo cerchio). Come nella vecchia firma le mele rimaste curano, ma solo te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROOT = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(80, 180, 70)
	local APPLE = Color3.fromRGB(220, 40, 40)

	local function yawOf(d)
		return math.atan2(-d.X, -d.Z)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local c = G.fxColor(item.fx, item.colors[1] or LEAF)
		local L = math.clamp(11 * sz, 8, 18)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local start = S.ground(G.pos(u) + side * 4)

		local tree = S.model(item, { height = L })
		rec.model = tree
		rec.parts = {}
		S.place(tree, S.face(start, dir) * CFrame.new(0, -L, 0))

		-- radici che si dimenano attaccate alla base
		local roots = {}
		for i = 1, 5 do
			local r = S.part({ size = Vector3.new(0.35, 0.35, 2.6) * sz, color = item.colors[2] or ROOT, mat = "Wood" })
			roots[i] = r
			rec.parts[#rec.parts + 1] = r
		end
		local wiggle = true
		S.loop(function(dt, t)
			if not (wiggle and tree.Parent and S.alive(rec)) then
				for i = 1, #roots do
					if roots[i].Parent then
						S.fade(roots[i], 0.3)
					end
				end
				return false
			end
			local cf = S.cf(tree)
			for i = 1, #roots do
				local ang = (i / #roots) * math.pi * 2
				local flap = math.sin(t * 14 + i * 1.7) * 0.6
				roots[i].CFrame = cf * CFrame.Angles(0, ang, 0) * CFrame.Angles(0.9 + flap, 0, 0) * CFrame.new(0, 0, -1.3 * sz)
			end
			return true
		end, 9)

		-- 1) strappato da terra
		S.fx("uproot", { pos = start, r = 4 })
		S.say(u.model, "UFF! VIENI QUA!", c, 0.9)
		S.anim(0.6, function(a)
			if tree.Parent then
				S.place(tree, S.face(start, dir) * CFrame.new(0, -L * (1 - S.ease.out(a)) + a * 2, 0))
			end
		end)

		local yaw = yawOf(dir)
		local tilt = 0
		local function held()
			local me = (u.alive and u.root) and u.root.Position or start
			return CFrame.new(me + UP * 1) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(-tilt, 0, 0)
		end

		-- una spazzata da un lato all'altro
		local function sweep(fromA, toA, time)
			local seen = {}
			local opts = { bag = rec, fx = item.fx, knock = 75 }
			local y0 = yawOf(dir)
			S.anim(time, function(a)
				if not (tree.Parent and u.alive and u.root) then
					return
				end
				local ang = fromA + (toA - fromA) * S.ease.inOut(a)
				yaw = y0 + ang
				S.place(tree, held())
				local me = u.root.Position
				local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
				local list = G.targets(u.team, me, L + 1)
				for i = 1, #list do
					local o = list[i].u
					if not seen[o] then
						local d = G.flatDir(me, G.pos(o))
						if d:Dot(look) > 0.9 then
							seen[o] = true
							local tang = Vector3.new(-look.Z, 0, look.X) * ((toA > fromA) and 1 or -1)
							S.hitOne(u, o, 7 * k, opts)
							G.knock(o, tang * 60 + UP * 20)
							S.show("label", G.pos(o), { tx = "SWOOSH!", c = c })
						end
					end
				end
			end)
		end

		S.seq({
			-- 2) il ventaglio d'avviso e la presa a scopa
			{ 0.7, function()
				if not (tree.Parent and S.alive(rec) and u.alive) then
					return
				end
				wiggle = false
				local me = S.ground(G.pos(u))
				S.fx("cone", { c = c, dir = dir, from = me, range = L })
				S.warn(me + dir * (L * 0.55), L * 0.5, 0.8, c)
				S.say(u.model, "SCOPA!", c, 0.7)
				yaw = yawOf(dir) - 1.2
				S.anim(0.5, function(a)
					if tree.Parent then
						tilt = 1.25 * S.ease.out(a)
						S.place(tree, held())
					end
				end)
			end },
			{ 1.5, function()
				if tree.Parent and S.alive(rec) and u.alive then
					sweep(-1.2, 1.2, 0.5)
				end
			end },
			{ 2.2, function()
				if tree.Parent and S.alive(rec) and u.alive then
					sweep(1.2, -1.2, 0.5)
				end
			end },
			-- 3) lo pianta davanti e lo scuote: le mele cadono
			{ 3.0, function()
				if not (tree.Parent and S.alive(rec) and u.alive) then
					return
				end
				local plant = S.ground(G.pos(u) + S.dir(u) * 8)
				local from = S.cf(tree)
				local upright = S.face(plant, dir)
				S.anim(0.4, function(a)
					if tree.Parent then
						S.place(tree, from:Lerp(upright, S.ease.out(a)))
					end
				end, function()
					if not (tree.Parent and S.alive(rec)) then
						return
					end
					S.fx("thud", { pos = plant, r = 4 })
					S.say(plant + UP * (L + 1), "SCUOTI SCUOTI!", c, 1)
					S.anim(1.2, function(a)
						if tree.Parent then
							S.place(tree, upright * CFrame.Angles(math.sin(a * 40) * 0.08, 0, math.cos(a * 34) * 0.08))
						end
					end, function()
						if tree.Parent then
							S.place(tree, upright)
						end
					end)
					-- mele per terra: un solo ciclo le controlla tutte
					local fallen = {}
					S.loop(function(dt, t)
						if not S.alive(rec) or t > 6 then
							for i = 1, #fallen do
								if fallen[i].m.Parent and not fallen[i].gone then
									S.fade(fallen[i].m, 0.3)
								end
							end
							return false
						end
						for i = 1, #fallen do
							local f = fallen[i]
							if f.m.Parent and not f.gone then
								if G.now() - f.t0 > 4 then
									f.gone = true
									S.fade(f.m, 0.3)
								else
									for j = 1, #G.units do
										local o = G.units[j]
										if o and o.isFighter and o.alive and o.team == u.team and not f.gone and G.now() - f.t0 > 0.6 and (G.pos(o) - f.p).Magnitude < 3 then
											f.gone = true
											G.heal(o, 10, o)
											S.fx("heal", { amt = 10, pos = f.p })
											S.remove(f.m)
										end
									end
								end
							end
						end
						return true
					end, 7)
					-- dove cadono: sui nemici vicini e qualcuna a caso
					local spots = {}
					local list = G.targets(u.team, plant, 16)
					for i = 1, math.min(3, #list) do
						spots[#spots + 1] = S.ground(G.pos(list[i].u))
					end
					while #spots < 5 do
						local a = math.random() * math.pi * 2
						spots[#spots + 1] = S.ground(plant + Vector3.new(math.cos(a), 0, math.sin(a)) * (3 + math.random() * 6))
					end
					for i = 1, #spots do
						local p = spots[i]
						S.seq({
							{ (i - 1) * 0.15, function()
								if not S.alive(rec) then
									return
								end
								S.warn(p, 2.5, 0.6, APPLE)
								local apple = S.prop("food_round", "apple", { APPLE, LEAF }, 1.2)
								rec.parts[#rec.parts + 1] = apple
								local top = p + UP * (L * 0.9)
								S.place(apple, CFrame.new(top))
								S.seq({
									{ 0.35, function()
										S.fly(apple, top, p + UP * 0.6, 0.25, 0, function()
											if not S.alive(rec) then
												return
											end
											local n = S.hit(u, p, 2.5, 5 * k, { bag = rec, knock = 15, stun = 0.4 })
											if n > 0 then
												S.say(p + UP * 3, "TOC!", APPLE, 0.6)
											end
											-- resta per terra: se la raccogli ti cura (un solo ciclo per tutte, sopra)
											fallen[#fallen + 1] = { m = apple, p = p, t0 = G.now() }
										end)
									end },
								})
							end },
						})
					end
				end)
			end },
			-- 4) l'albero si rimette a dormire nel terreno
			{ 7.6, function()
				if tree.Parent and S.alive(rec) then
					S.say(S.cf(tree).Position + UP * (L + 1), "CIAO, FOGLIE!", c, 0.8)
					S.fade(tree, 0.7)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 8.5
			rec.expires = G.now() + 8.5
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
			if rec.parts then
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p and p.Parent then
						S.fade(p, 0.3)
					end
				end
			end
		end,
	}
end
