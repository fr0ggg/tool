-- GABBIA DI FULMINI (stella M, build): la gabbia di saette che chiude e fulmina resta. In piu' dal cielo
-- scende sul nemico una CENTRIFUGA PER L'INSALATA gigante: il cestello e' fatto di sbarre elettriche e
-- dentro, insieme a lui, ci sono tre foglie di lattuga. "CLANG!", il coperchio si chiude. "PUMP! PUMP!":
-- il pomello sul coperchio va su e giu' e il cestello gira sempre piu' veloce, le sbarre crepitano "BZZT!".
-- Alla fine "ASCIUTTA!": il coperchio salta via e il nemico vola fuori insieme alle foglie e agli schizzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(110, 210, 255)
	local BOWL = Color3.fromRGB(120, 200, 120)
	local LETTUCE = Color3.fromRGB(130, 220, 90)
	local KNOB = Color3.fromRGB(240, 240, 245)
	local BARS = 6
	local RAD = 3.4
	local H = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[2] or CYAN
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.2
				local bars, leaves = {}, {}
				for i = 1, BARS do
					bars[i] = S.part({ size = Vector3.new(0.25, H, 0.25), color = cB, neon = true, life = L })
				end
				for i = 1, 3 do
					leaves[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.4, 1.2), color = LETTUCE, mat = "Grass", life = L })
				end
				local bowl = S.part({ shape = "Cylinder", size = Vector3.new(H * 0.5, RAD * 2.4, RAD * 2.4), color = BOWL, mat = "Glass", transp = 0.55, life = L })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, RAD * 2.5, RAD * 2.5), color = BOWL, life = L })
				local knob = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1, 1), color = KNOB, life = L })
				local st = { y = 14, rot = 0, speed = 0, pump = 0, lidUp = 0 }
				S.loop(function(dt, t)
					if not bars[1].Parent then
						return false
					end
					st.rot = st.rot + dt * st.speed
					local base = P + UP * st.y
					local up = CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, BARS do
						local a = st.rot + i * math.pi * 2 / BARS
						bars[i].CFrame = CFrame.new(base + Vector3.new(math.cos(a), 0, math.sin(a)) * RAD + UP * (H / 2))
					end
					for i = 1, (st.open and 0 or 3) do
						local a = st.rot * 1.1 + i * 2.1
						local r = 1.8 + math.min(1.2, st.speed * 0.08)
						leaves[i].CFrame = CFrame.new(base + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * (1.5 + i * 0.9)) * CFrame.Angles(0.3, a, 0.2)
					end
					bowl.CFrame = CFrame.new(base + UP * (H * 0.25)) * up
					if st.lidUp < 5 then
						lid.CFrame = CFrame.new(base + UP * (H + 0.2 + st.lidUp)) * up
						knob.CFrame = CFrame.new(base + UP * (H + 1.1 + st.lidUp + math.abs(math.sin(st.pump * 9)) * 0.9)) * up
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 12, "UN PO' D'INSALATA?", LETTUCE, 0.8)
				S.warn(P, RAD + 0.4, 0.8, c)
				S.anim(0.6, function(a)
					st.y = 14 * (1 - a * a)
				end)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "CLANG!", c = KNOB, size = 1.1 })
						S.fx("thud", { pos = P, r = 4 })
						local _, list = S.hit(u, P, RAD + 0.4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.2, 1, u)
						end
						S.warn(P, RAD + 0.4, 1.2, c)
						S.say(P + UP * 10, "PUMP! PUMP!", KNOB, 1)
						S.anim(1.2, function(a)
							st.pump = a * 1.2
							st.speed = 2 + 14 * a
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "BZZT!", c = c, size = 1 })
						S.show("sparkle", P + UP * 3, { c = c, n = 10 })
						S.hit(u, P, RAD + 0.4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.speed = 0
						st.lidUp = 9
						st.open = true
						S.fly(lid, lid.Position, P + UP * 16, 0.5, 0, function()
							S.fade(lid, 0.2)
						end)
						S.remove(knob)
						S.show("label", P + UP * 9, { tx = "ASCIUTTA!", c = LETTUCE, size = 1.3 })
						S.show("props", P + UP * 4, { mode = "ball", c = Color3.fromRGB(150, 210, 255), n = 10, size = 0.3 })
						S.fx("bolt", { c = c, from = P + UP * 12, to = P })
						S.hit(u, P, RAD + 0.4, 8 * k, { knock = 36, up = 22, fx = item.fx, bag = rec })
						for i = 1, 3 do
							local lf = leaves[i]
							local a = i * 2.1
							S.fly(lf, lf.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 9), 0.6, 6, function()
								S.fade(lf, 0.3)
							end, 2)
						end
					end },
					{ 2.05, function()
						S.fade(bowl, 0.4)
						for i = 1, BARS do
							S.fade(bars[i], 0.4)
						end
					end },
				})
			end, "centrifuga insalata")
		end,
	}
end
