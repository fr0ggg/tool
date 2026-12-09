-- PAPPA REALE (stella N, buff): il cibo delle regine ti rende fortissimo e ti cura come sempre, e ti spunta
-- una coroncina in testa. In piu' accanto a te il barattolo si apre e un cucchiaione fa la catapulta:
-- "UNA CUCCHIAIATA PER TE!". La goccia dorata vola sul nemico (il cerchio e' l'avviso), "SPLOT!", e
-- diventa una GELATINA REALE tremolante con la corona in cima che lo tiene dentro, appiccicato. La gelatina
-- trema sempre di piu' ("BLOB... BLOB...", secondo cerchio) e poi "BOING!": lo sputa in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local JELLY = Color3.fromRGB(255, 205, 90)
	local GOLD = Color3.fromRGB(255, 190, 40)
	local GLASS = Color3.fromRGB(235, 245, 255)

	local function feast(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cJ = item.colors[1] or JELLY
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		-- coroncina sulla tua testa
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.6, 1.6), color = cG, neon = true, life = L })
		local gem = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(255, 80, 120), neon = true, life = L })
		-- barattolo e cucchiaione accanto a te
		local J = G.pos(u) + Vector3.new(-d.Z, 0, d.X) * 2.5 + UP * 0.5
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.8, 1.8), color = GLASS, mat = "Glass", transp = 0.3, life = L, cf = CFrame.new(J) * CFrame.Angles(0, 0, math.pi / 2) })
		local fill = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.6, 1.6), color = cJ, life = L, cf = CFrame.new(J - UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2) })
		local handle = S.part({ size = Vector3.new(0.3, 0.3, 3.4), color = Color3.fromRGB(230, 230, 235), mat = "Metal", life = L })
		local blob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cJ, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = cJ, mat = "Glass", transp = 1, life = L })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2, 2), color = cG, neon = true, transp = 1, life = L })
		local st = { tilt = 0, carry = true, bp = J, grow = 0, wob = 0 }
		S.loop(function(dt, t)
			if not crown.Parent then
				return false
			end
			if u.alive and u.root then
				local hc = CFrame.new(G.pos(u) + UP * 3.4) * CFrame.Angles(0, t * 2, 0)
				crown.CFrame = hc * CFrame.Angles(0, 0, math.pi / 2)
				gem.CFrame = hc * CFrame.new(0, 0.2, -0.8)
			end
			local pivot = CFrame.lookAt(J + UP * 1.2, J + UP * 1.2 + d) * CFrame.Angles(st.tilt, 0, 0)
			handle.CFrame = pivot * CFrame.new(0, 0, -1.2)
			if st.carry then
				st.bp = (pivot * CFrame.new(0, 0.5, -2.9)).Position
			end
			blob.CFrame = CFrame.new(st.bp)
			local w = 1 + math.sin(t * 14) * 0.12 * st.wob
			local h = 1 - math.sin(t * 14) * 0.12 * st.wob
			dome.Size = Vector3.new(8 * w, 6.5 * h, 8 * w) * math.max(0.02, st.grow)
			dome.CFrame = CFrame.new(P + UP * (0.4 + 2.6 * h * st.grow))
			top.CFrame = CFrame.new(P + UP * (0.5 + 6.5 * h * st.grow)) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(jar, "UNA CUCCHIAIATA PER TE!", cG, 0.9)
		S.anim(0.5, function(a)
			st.tilt = 0.9 * a
		end)
		S.warn(P, 4.2, 0.95, c)
		S.seq({
			{ 0.5, function()
				S.anim(0.12, function(a)
					st.tilt = 0.9 - 1.9 * a
				end)
			end },
			{ 0.6, function()
				st.carry = false
				S.fly(blob, st.bp, P + UP * 1.5, 0.45, 7, nil, 1)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.fade(blob, 0.1)
				S.show("label", P + UP * 7, { tx = "SPLOT!", c = cJ, size = 1.3 })
				local _, list = S.hit(u, P, 4.2, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2)
				end
				dome.Transparency = 0.35
				top.Transparency = 0
				S.anim(0.3, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(P + UP * 9, "GELATINA REALE!", cG, 0.8)
			end },
			{ 1.45, function()
				S.warn(P, 5.5, 0.75, c)
				S.say(P + UP * 8, "BLOB... BLOB...", cJ, 0.7)
				S.anim(0.75, function(a)
					st.wob = 1 + 2.5 * a
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "BOING!", c = cG, size = 1.5 })
				S.show("props", P + UP * 3, { c = cJ, c2 = cG, n = 12, mode = "ball" })
				S.hit(u, P, 5.5, 9 * k, { knock = 12, up = 40, fx = item.fx, bag = bag })
				S.fade(dome, 0.25)
				S.fly(top, top.Position, P + UP * 16, 0.6, 0, nil, 2)
			end },
			{ 2.8, function()
				S.fade(top, 0.3)
				S.fade(jar, 0.3)
				S.fade(fill, 0.3)
				S.fade(handle, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				feast(ps, item)
			end, "pappa reale")
		end,
	}
end
