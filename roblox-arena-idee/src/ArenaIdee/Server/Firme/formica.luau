-- FORMICA (stella E, evocazione): oltre all'esercito che marcia, davanti al nemico spunta un
-- formicaio a cono (cerchio a terra, l'avviso) che sbuffa "BRULICHIO...". Ogni secondo ne esce
-- un'ondata di tre formiche che corrono fuori: chi resta vicino al formicaio si ritrova addosso
-- puntini neri che salgono (una formica in piu' a ogni ondata), pizzicano sempre di piu' e lo
-- rallentano. Se scappa lontano dal formicaio le formiche gli cadono di dosso una a una.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(140, 95, 55)
	local ANT = Color3.fromRGB(25, 15, 15)

	local function hill(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 60, 40))
		local t = S.enemy(u, 70)
		local at
		if t then
			at = S.ground(G.pos(t) + G.flatDir(G.pos(t), G.pos(u)) * 2.5)
		else
			at = S.front(u, 12)
		end
		local R = 6
		S.warn(at, R, 0.9, c)
		local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), pos = at, color = DIRT, mat = "Sand", life = 7 })
		local top = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), pos = at, color = DIRT, mat = "Sand", life = 7 })
		S.anim(0.6, function(a)
			local e = S.ease.back(a)
			if mound.Parent then
				mound.Size = Vector3.new(5, 3.5, 5) * math.max(0.1, e)
				top.Size = Vector3.new(2.4, 3, 2.4) * math.max(0.1, e)
				top.CFrame = CFrame.new(at + UP * (2 * e))
			end
		end)
		S.say(mound, "BRULICHIO...", c, 1.2)
		local stacks, dots = {}, {}
		local wave = 0
		S.loop(function(dt, tt)
			if not (S.alive(rec) and u.alive) or tt > 6 then
				for o, list in pairs(dots) do
					for i = 1, #list do
						S.remove(list[i])
					end
				end
				if mound.Parent then
					S.fade(mound, 0.5)
					S.fade(top, 0.5)
				end
				return false
			end
			-- un'ondata al secondo, la prima dopo l'avviso
			if tt >= 0.9 + wave * 1 and wave < 5 then
				wave = wave + 1
				for j = 1, 3 do
					local a = math.random() * math.pi * 2
					local ant = S.part({ size = Vector3.new(0.5, 0.3, 0.8), pos = at + UP * 0.5, color = ANT, life = 0.8 })
					S.fly(ant, at + UP * 0.5, S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * R) + UP * 0.2, 0.6, 1)
				end
				local near = S.targets(u.team, at, R)
				local inside = {}
				for i = 1, #near do
					local o = near[i].u
					inside[o] = true
					stacks[o] = math.min(5, (stacks[o] or 0) + 1)
					dots[o] = dots[o] or {}
					if #dots[o] < stacks[o] then
						dots[o][#dots[o] + 1] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = ANT, life = 7 })
					end
					S.hitOne(u, o, (1 + stacks[o]) * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					S.show("label", o, { tx = "PIZZICO x" .. stacks[o], c = c, size = 0.5 })
				end
				-- chi e' scappato perde una formica
				for o, list in pairs(dots) do
					if not inside[o] and #list > 0 then
						S.remove(list[#list])
						list[#list] = nil
						stacks[o] = #list
					end
				end
			end
			-- i puntini salgono e scendono addosso a chi li ha
			for o, list in pairs(dots) do
				for i = 1, #list do
					if list[i].Parent and o.alive then
						local ang = i * 1.3 + tt * 3
						list[i].CFrame = CFrame.new(G.pos(o) + Vector3.new(math.cos(ang) * 1.1, -1.5 + ((tt * 1.5 + i * 0.4) % 3), math.sin(ang) * 1.1))
					end
				end
			end
			return true
		end, 7)
	end

	return {
		onSpawn = function(rec)
			-- piccola intro: il bersaglio si sceglie dopo 0,3 s
			G.after(0.3, function()
				local ok, err = pcall(hill, rec)
				if not ok then
					G.report("firma formica", err)
				end
			end, "formica")
		end,
	}
end
