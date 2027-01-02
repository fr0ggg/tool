-- BISONTE (stella F, creature): la mandria carica come sempre. Ogni tanto un bisonte si pianta e raspa
-- la terra con lo zoccolo tre volte ("BRRR!"): a ogni raspata il polverone attorno a lui cresce.
-- Poi parte DENTRO la nuvola: un enorme polverone marrone rotola fino al nemico (cerchio sotto), chi
-- ci finisce dentro viene pestato dagli zoccoli ("TUM! TUM! TUM!") e il polverone resta li' a rallentare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(170, 130, 85)

	local function dustStorm(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DUST)
		S.hold(me, 2.6)
		local cloud = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = c, transp = 0.45, mat = "Sand", life = 5.5 })
		cloud.CFrame = CFrame.new(me.pos)
		S.say(model, "BRRR!", c, 1)
		-- tre raspate: la zampa davanti va indietro e torna, il polverone cresce
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.35, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "LegFR", CFrame.Angles(0.8, 0, 0), 0.12)
				G.after(0.15, function()
					if model.Parent then
						S.pose(model, "LegFR", CFrame.new(), 0.12)
					end
				end, "bisonte zampa")
				S.show("smoke", me.pos, { c = c, n = 3 + i * 2, r = 2 + i })
				if cloud.Parent then
					cloud.Size = Vector3.new(3, 3, 3) * (1 + i * 0.6)
					cloud.CFrame = CFrame.new(me.pos)
				end
			end } })
		end
		-- mira bloccata con il cerchio (1 s prima del primo pestone)
		local lock, from, dir
		S.seq({ { 0.9, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			from = me.pos
			lock = S.ground(G.pos(t))
			dir = G.flatDir(from, lock)
			S.warn(lock, 5, 1, c)
			S.warn(S.ground(from:Lerp(lock, 0.5)), 3, 1, c)
		end } })
		S.seq({ { 1.4, function()
			if not (lock and me.alive and S.alive(rec)) then
				S.fade(cloud, 0.4)
				return
			end
			S.say(model, "MUUUH!", c, 0.8)
			local seen = {}
			local prev = from
			local goal = S.ground(lock + dir * 2)
			-- la carica dentro la nuvola: chi sta sulla strada viene travolto
			S.anim(0.5, function(a)
				if not me.alive then
					return
				end
				local p = S.ground(from:Lerp(goal, S.ease.inOut(a)))
				me.pos = p
				if cloud.Parent then
					cloud.CFrame = CFrame.new(p + UP * 1.5)
				end
				S.sweep(me, prev + UP * 2, p + UP * 2, 3, 5 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
				prev = p
			end, function()
				if not S.alive(rec) then
					return
				end
				if cloud.Parent then
					cloud.Size = Vector3.new(10, 6, 10)
					cloud.CFrame = CFrame.new(lock + UP * 2)
				end
				-- i pestoni nel polverone
				for i = 1, 3 do
					G.after((i - 1) * 0.2, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.show("label", lock + UP * (4 + i), { tx = "TUM!", c = c, size = 0.8 + i * 0.15 })
						S.shake(lock, 1)
						S.hit(me, lock, 5, 3 * k, { knock = (i == 3) and 70 or 5, up = (i == 3) and 25 or nil, fx = item.fx, bag = rec })
					end, "bisonte pestone")
				end
				-- il polverone resta e rallenta
				S.loop(function(dt, tt)
					if tt > 2.5 or not (cloud.Parent and S.alive(rec)) then
						return false
					end
					if tt % 0.5 < dt then
						local list = S.targets(me.team, lock, 5)
						for j = 1, #list do
							S.status(list[j].u, "slow", 0.6, 0.5, me)
						end
					end
					return true
				end, 2.6)
				G.after(2.4, function()
					if cloud.Parent then
						S.fade(cloud, 0.5)
					end
				end, "bisonte nuvola")
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.bisN = (rec.bisN or 0) + 1
			local n = rec.bisN
			u.special = {
				every = 8,
				range = 32,
				pause = 2.6,
				next = G.now() + 0.2 + (n - 1) * 2.7,
				fn = function(me, t)
					return dustStorm(me, t, rec)
				end,
			}
		end,
	}
end
