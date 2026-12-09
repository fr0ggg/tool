-- FORCHETTA MOTORIZZATA (stella M, melee): le girate che arrotolano restano. Al primo colpo e poi ogni
-- quattro il motorino va su di giri, "BRRRM... FUORI CONTROLLO!": la testa della forchetta si svita e
-- decolla come un elicotterino coi rebbi a fare da elica. Si piazza sopra il nemico (cerchio = avviso),
-- scende in picchiata e lo frulla come un uovo, "FRULLA FRULLA!". Poi il motore tossisce, "PUT... PUT...",
-- e "CLANG!": i quattro rebbi schizzano via in tutte le direzioni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local GREY = Color3.fromRGB(90, 95, 105)
	local LIGHT = Color3.fromRGB(255, 70, 50)

	local function copter(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cM = item.colors[2] or GREY
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
		local L = 3.3
		local motor = S.part({ size = Vector3.new(1.4, 1.2, 1.4), color = cM, mat = "Metal", life = L })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = LIGHT, neon = true, life = L })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.6, 1.6), color = cS, mat = "Metal", life = L })
		local tines = {}
		for i = 1, 4 do
			tines[i] = S.part({ size = Vector3.new(0.3, 0.25, 3.2), color = cS, mat = "Metal", life = L })
		end
		local P = S.ground(G.pos(e))
		local st = { pos = u.root.Position + UP * 3, spin = 0, rate = 10, tilt = 0, free = false }
		S.loop(function(dt, t)
			if not motor.Parent then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local base = CFrame.new(st.pos + Vector3.new(math.sin(t * 9), 0, math.cos(t * 7)) * 0.3) * CFrame.Angles(st.tilt, 0, math.sin(t * 11) * 0.15)
			motor.CFrame = base * CFrame.new(0, 1.2, 0)
			lamp.CFrame = base * CFrame.new(0, 1.95, 0)
			lamp.Transparency = (math.floor(t * 8) % 2 == 0) and 0 or 0.7
			hub.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			if not st.free then
				for i = 1, 4 do
					tines[i].CFrame = base * CFrame.Angles(0, st.spin + i * math.pi / 2, 0) * CFrame.new(0, 0, -1.9)
				end
			end
			return true
		end, L)
		S.say(u.model, "BRRRM... FUORI CONTROLLO!", c, 0.8)
		local function whisk()
			if not u.alive then
				return
			end
			S.show("smoke", P + UP, { c = Color3.fromRGB(230, 220, 200), n = 3 })
			S.hit(u, P, 4.5, 4 * k, { knock = 5, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.05, function()
				local from = st.pos
				S.anim(0.6, function(a)
					if e.alive then
						P = S.ground(G.pos(e))
					end
					st.pos = from:Lerp(P + UP * 8, a) + UP * math.sin(a * math.pi) * 3
				end)
			end },
			{ 0.65, function()
				if e.alive then
					P = S.ground(G.pos(e))
				end
				st.pos = P + UP * 8
				S.warn(P, 4.5, 1.5, c)
				st.rate = 30
			end },
			{ 1.2, function()
				S.say(P + UP * 10, "FRULLA FRULLA!", cS, 0.8)
				local from = st.pos
				S.anim(0.15, function(a)
					st.pos = from:Lerp(P + UP * 1.2, a * a)
				end)
			end },
			{ 1.35, whisk },
			{ 1.65, whisk },
			{ 1.95, whisk },
			{ 2.05, function()
				S.say(P + UP * 6, "PUT... PUT...", cM, 0.6)
				S.show("smoke", P + UP * 2, { c = Color3.fromRGB(60, 60, 65), n = 5 })
				S.warn(P, 5.5, 0.6, cM)
				st.rate = 6
				S.anim(0.5, function(a)
					st.pos = P + UP * (1.2 + 1.5 * a)
					st.tilt = 0.6 * a
				end)
			end },
			{ 2.65, function()
				st.free = true
				S.show("label", P + UP * 6, { tx = "CLANG!", c = cS, size = 1.3 })
				S.shake(P, 0.5)
				for i = 1, 4 do
					local a = i * math.pi / 2 + 0.4
					local tn = tines[i]
					S.fly(tn, tn.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 8) + UP * 0.3, 0.45, 4, function()
						S.fade(tn, 0.2)
					end, 2)
				end
				if u.alive then
					S.hit(u, P, 5.5, 7 * k, { knock = 20, up = 8, fx = item.fx, bag = w })
				end
				S.fade(motor, 0.5)
				S.fade(lamp, 0.5)
				S.fade(hub, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			copter(ps, item, w)
		end,
	}
end
