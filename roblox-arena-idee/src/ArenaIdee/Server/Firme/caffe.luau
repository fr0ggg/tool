-- CAFFE' (stella C, potere): la corsa veloce normale resta. Sopra la testa compare la tazzina, si
-- rovescia e tu "bevi" ("GLU GLU... ZZZT!"): cominci a tremare (scintille marroni attorno). Attorno al
-- nemico piu' vicino si accende il cerchio color caffe' e una barra "CAFFEINA" si riempie; poi parti a
-- SCATTI: cinque saltelli a zig-zag attorno a lui, velocissimi, ognuno con un colpetto ("TAC!") e una
-- sagoma marrone che resta dove eri. All'ultimo scatto "ESPRESSO!" e il nemico vola via; la tazzina
-- cade per terra e si rompe ("CLINK!"). Se non c'e' nessuno vicino, trotterelli a scatti sul posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COFFEE = Color3.fromRGB(110, 65, 35)
	local CREMA = Color3.fromRGB(215, 170, 110)
	local CUP = Color3.fromRGB(250, 248, 240)

	-- la tazzina sopra la testa: piattino + tazza + caffe' dentro
	local function makeCup(at)
		local parts = {}
		parts[1] = S.part({ size = Vector3.new(0.15, 1.6, 1.6), shape = "Cylinder", color = CUP, cf = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), life = 6 })
		parts[2] = S.part({ size = Vector3.new(0.8, 1, 1), shape = "Cylinder", color = CUP, cf = CFrame.new(at + UP * 0.45) * CFrame.Angles(0, 0, math.pi / 2), life = 6 })
		parts[3] = S.part({ size = Vector3.new(0.05, 0.85, 0.85), shape = "Cylinder", color = COFFEE, cf = CFrame.new(at + UP * 0.86) * CFrame.Angles(0, 0, math.pi / 2), life = 6 })
		return parts
	end

	local function rush(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or COFFEE)
		local cup = makeCup(G.pos(u) + UP * 4.5)
		local offs = { Vector3.new(0, 0, 0), UP * 0.45, UP * 0.86 }

		-- 1) la tazzina segue la testa e si rovescia (bevi)
		S.say(u.model, "GLU GLU...", CREMA, 0.8)
		S.anim(0.9, function(a)
			if not (u.alive and u.root) then
				return
			end
			local base = CFrame.new(G.pos(u) + UP * 4.5) * CFrame.Angles(0, 0, -math.pi * 0.6 * S.ease.out(a))
			for i = 1, 3 do
				if cup[i].Parent then
					cup[i].CFrame = base * CFrame.new(offs[i]) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			if cup[3].Parent then
				cup[3].Transparency = a
			end
		end)

		S.seq({
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				-- 2) il tremito: scintille e "ZZZT!"
				S.say(u.model, "ZZZT!", c, 0.7)
				S.show("glyphs", u, { tx = "!", c = c, n = 4, mode = "spin" })
				S.show("shake", G.pos(u), { r = 6 })
				local foe = S.enemy(u, 30)
				if not foe then
					-- nessuno: scatti a vuoto sul posto
					for i = 1, 3 do
						G.after(0.2 * i, function()
							if u.alive and u.root then
								local side = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
								G.motion(u, "dash", side.Unit * 40, 0.1)
								S.fx("dash", { model = u.model, c = c })
							end
						end, "caffe")
					end
					return
				end
				local center = S.ground(G.pos(foe))
				S.warn(center, 5.5, 0.7, c)
				S.show("meter", u, { tx = "CAFFEINA", c = c, dur = 0.7 })
				-- 3) gli scatti a zig-zag attorno al cerchio
				local steps = 5
				local fwd = G.flatDir(G.pos(u), center)
				local side = Vector3.new(-fwd.Z, 0, fwd.X)
				for i = 1, steps do
					G.after(0.7 + (i - 1) * 0.16, function()
						if not (u.alive and u.root) then
							return
						end
						local from = G.pos(u)
						local s = (i % 2 == 1) and 1 or -1
						local goal = center - fwd * (4 - i * 0.6) + side * (3.2 * s)
						if i == steps then
							goal = center - fwd * 2.5
						end
						G.motion(u, "dash", (goal - from) / 0.12, 0.12)
						-- sagoma marrone dove eri
						local ghost = S.part({ size = Vector3.new(1.6, 4.2, 0.8), color = c, transp = 0.5, cf = S.face(from, fwd), life = 0.7 })
						S.fade(ghost, 0.6)
						if i < steps then
							local n = S.hit(u, center, 5.5, 3 * k, { knock = 4, stun = 0.15, fx = item.fx, bag = bag })
							S.show("label", center + side * (2 * s) + UP * (3 + i * 0.4), { tx = "TAC!", c = CREMA })
							if n > 0 then
								S.fx("hit", { pos = center + UP * 2, c = c })
							end
						else
							local _, list = S.hit(u, center, 5.5, 8 * k, { knock = 0, fx = item.fx, bag = bag })
							S.say(center + UP * 3, "ESPRESSO!", CREMA, 1)
							S.fx("pop", { pos = center + UP * 1.5, r = 5, c = c })
							for j = 1, #list do
								G.knock(list[j].u, fwd * 70 + UP * 30)
							end
						end
					end, "caffe")
				end
			end },
			-- 4) la tazzina cade e si rompe
			{ 2.2, function()
				local at = cup[2].Parent and cup[2].Position or G.pos(u)
				for i = 1, 3 do
					S.remove(cup[i])
				end
				local g = S.ground(at)
				for i = 1, 4 do
					local a = i * math.pi / 2 + 0.4
					local shard = S.part({ size = Vector3.new(0.5, 0.15, 0.4), color = CUP, life = 1.5 })
					S.fly(shard, at, g + Vector3.new(math.cos(a), 0.1, math.sin(a)) * 2.5, 0.5, 1.5, function()
						S.fade(shard, 0.6)
					end, 1)
				end
				S.say(g + UP * 2, "CLINK!", CUP, 0.8)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rush(ps, item)
		end,
	}
end
