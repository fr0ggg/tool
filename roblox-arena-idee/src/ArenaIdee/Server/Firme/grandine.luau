-- GRANDINE (stella H, strike): sopra il nemico si gonfia una nuvola gelata che annuncia le taglie come al
-- banco: "PICCOLO..." e cade un chicco ("PIC!"), "MEDIO..." e ne cade uno piu' grosso ("TUC!"),
-- "EXTRA LARGE!" e piomba una palla di ghiaccio enorme ("BONK!") che stordisce. Ogni chicco ha il suo
-- cerchio, sempre piu' largo. L'ultimo si frantuma in palline di ghiaccio che rotolano via e fanno inciampare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(200, 235, 255)
	local CLOUD = Color3.fromRGB(150, 165, 185)
	local SIZES = {
		{ word = "PICCOLO...", hit = "PIC!", ball = 1, r = 2.5, dmg = 3 },
		{ word = "MEDIO...", hit = "TUC!", ball = 2, r = 3.2, dmg = 4 },
		{ word = "EXTRA LARGE!", hit = "BONK!", ball = 4.5, r = 4.5, dmg = 8 },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local target
			local puffs = {}
			local ctr = S.ground(spot or S.front(u, 14)) + UP * 18
			for i = 1, 4 do
				puffs[i] = S.part({ shape = "Ball", size = Vector3.new(5, 4, 5) * (0.8 + (i % 2) * 0.3), color = CLOUD, mat = "SmoothPlastic", transp = 0.15, life = 4.4 })
			end
			local function putCloud()
				for i = 1, 4 do
					local a = i * math.pi / 2
					puffs[i].CFrame = CFrame.new(ctr + Vector3.new(math.cos(a) * 2.5, (i % 2) * 0.8, math.sin(a) * 2.5))
				end
			end
			putCloud()
			local function aimNow()
				if target and target.alive then
					return S.ground(G.pos(target))
				end
				return S.ground(ctr - UP * 18)
			end
			-- un chicco: avviso, poi cade
			local function hail(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local sp = SIZES[n]
				local P = aimNow()
				ctr = P + UP * 18
				putCloud()
				S.say(ctr + UP * 4, sp.word, c, 0.6)
				S.warn(P, sp.r * sz, 0.6, c)
				local s = sp.ball * sz
				local stone = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = c, mat = "Ice", transp = 0.1, life = 1.3, cf = CFrame.new(ctr) })
				G.after(0.3, function()
					if not stone.Parent then
						return
					end
					local from = stone.Position
					S.anim(0.3, function(a)
						if stone.Parent then
							stone.CFrame = CFrame.new(from:Lerp(P + UP * (s / 2), a * a)) * CFrame.Angles(a * 6, 0, a * 3)
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							S.remove(stone)
							return
						end
						S.show("label", P + UP * (4 + n), { tx = sp.hit, c = c, size = 0.6 + n * 0.25 })
						S.hit(u, P, sp.r * sz, sp.dmg * k, { knock = 10 + n * 8, stun = (n == 3) and 1 or nil, fx = item.fx, bag = rec })
						if n < 3 then
							S.fx("pop", { pos = P + UP, r = 1.5, c = c })
							S.fade(stone, 0.3)
							return
						end
						-- l'ultimo si frantuma in palline che rotolano via
						S.shake(P, 1.2)
						S.fx("crater", { pos = P, r = 3 })
						S.remove(stone)
						S.warn(P, 7, 0.5, c)
						for i = 1, 6 do
							local a = i * math.pi / 3
							local m = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, mat = "Ice", life = 1.6, cf = CFrame.new(P + UP) })
							S.fly(m, P + UP * 0.5, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7) + UP * 0.4, 0.5, 0.6, function()
								S.fade(m, 0.4)
							end, 2)
						end
						G.after(0.5, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 3, { tx = "OPLA'!", c = c, size = 0.7 })
								S.hit(u, P, 7, 2 * k, { knock = 15, stun = 0.6, fx = item.fx, bag = rec })
							end
						end, "grandine")
					end)
				end, "grandine")
			end
			S.seq({
				{ 0.2, function()
					target = S.enemy(u, 55)
					hail(1)
				end },
				{ 1.1, function() hail(2) end },
				{ 2.0, function() hail(3) end },
				{ 3.6, function()
					for i = 1, 4 do
						S.fade(puffs[i], 0.6)
					end
				end },
			})
		end,
	}
end
