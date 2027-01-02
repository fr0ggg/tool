-- MOZZARELLA (stella E, lancio): lanci la mozzarella che rimbalza molle come una palla di gomma: a ogni
-- tocco si schiaccia e torna tonda ("BOING!") spruzzando latte (chi c'e' sotto rallenta un po').
-- I tre punti di rimbalzo si vedono prima; al terzo si spiaccica sul nemico ("SPLOF!") e resta una
-- pozza filante: fili bianchi lo tengono appiccicato e lento per un paio di secondi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MILK = Color3.fromRGB(250, 250, 245)
	local CREAM = Color3.fromRGB(245, 235, 200)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local white = cols[1] or MILK
		local c = G.fxColor(item.fx, cols[2] or CREAM)
		local d0 = 1.6 * math.clamp(item.size or 1, 0.8, 1.6)
		local e = S.enemy(u, 45)
		local start = G.pos(u) + UP * 2
		local goal = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
		local s0 = S.ground(start)
		local hops = { S.ground(s0:Lerp(goal, 0.4)), S.ground(s0:Lerp(goal, 0.72)), goal }
		local times = { 0.55, 0.45, 0.5 }
		S.warn(hops[1], 2.5, 0.55, c)
		S.warn(hops[2], 2.5, 1.2, c)
		S.warn(hops[3], 3.5, 1.85, Color3.fromRGB(255, 70, 50))
		S.say(u.model, "AL VOLO!", white, 0.6)
		local ball = S.part({ shape = "Ball", size = Vector3.new(d0, d0, d0), color = white, life = 4 })
		local function squash(at, n)
			S.anim(0.18, function(a)
				if ball.Parent then
					local f = 1 - 0.45 * math.sin(a * math.pi)
					ball.Size = Vector3.new(d0 * (2 - f), d0 * f, d0 * (2 - f))
					ball.CFrame = CFrame.new(at + UP * (d0 * f / 2))
				end
			end)
			S.show("sparkle", at + UP, { c = MILK, n = 5 })
			S.fx("pop", { pos = at, r = 2, c = MILK })
			if n < 3 then
				S.say(at + UP * 2, "BOING!", white, 0.5)
				S.hit(u, at, 2.5, 2 * k, { knock = 8, slow = 1, bag = rec })
			end
		end
		local function hop(n, from)
			local to = hops[n]
			S.fly(ball, from, to + UP * (d0 / 2), times[n], 7 - n * 1.5, function()
				if not (S.alive(rec) and ball.Parent) then
					return
				end
				squash(to, n)
				if n < 3 then
					G.after(0.18, function()
						if S.alive(rec) then
							hop(n + 1, to + UP * (d0 / 2))
						end
					end, "firma")
					return
				end
				-- SPLOF: pozza filante e nemico appiccicato
				S.show("label", to + UP * 4, { tx = "SPLOF!", c = white })
				local list = S.targets(u.team, to, 3.5)
				S.hit(u, to, 3.5, 8 * k, { knock = 5, slow = 2.5, fx = item.fx, bag = rec })
				ball.Size = Vector3.new(0.3, 5, 5)
				ball.Shape = Enum.PartType.Cylinder
				ball.CFrame = CFrame.new(to + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
				S.remove(ball, 2.5)
				for i = 1, #list do
					local t = list[i].u
					S.status(t, "sticky", 2.5, 1, u)
					for j = 1, 2 do
						local str = S.part({ size = Vector3.new(0.15, 1, 0.15), color = MILK, life = 2.2 })
						local foot = to + Vector3.new(j == 1 and 1.4 or -1.4, 0.2, 0.6)
						S.loop(function(_, tt)
							if not (str.Parent and t.alive) or tt > 2.2 then
								S.remove(str)
								return false
							end
							local top = G.pos(t) + Vector3.new(0, -1, 0)
							local len = math.max(0.2, (top - foot).Magnitude)
							str.Size = Vector3.new(0.15, len, 0.15)
							str.CFrame = CFrame.lookAt((top + foot) / 2, top) * CFrame.Angles(math.pi / 2, 0, 0)
							return true
						end, 2.4)
					end
				end
			end)
		end
		hop(1, start)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
