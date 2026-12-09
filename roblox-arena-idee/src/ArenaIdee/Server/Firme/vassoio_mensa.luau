-- VASSOIO DELLA MENSA (stella M, throw): il vassoio pieno che schizza pure' e piselli resta. In piu'
-- davanti al nemico atterra un vassoione gigante in bilico su un bicchiere, come un'altalena: "MENU DEL
-- GIORNO!". Un cucchiaione cala sulla punta vicina, "SBENG!", e pure' e piselli partono a catapulta
-- dritti sul nemico ("SPLAT!", resta lento). Poi "ANCHE IL DOLCE!": secondo colpo di cucchiaio e il
-- budino tremolante vola altissimo e gli rimbalza in testa: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURE = Color3.fromRGB(245, 225, 170)
	local PEA = Color3.fromRGB(110, 200, 70)
	local JELLY = Color3.fromRGB(240, 80, 110)
	local CUP = Color3.fromRGB(200, 225, 240)
	local STEEL = Color3.fromRGB(200, 200, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or Color3.fromRGB(240, 140, 50)
			local c = G.fxColor(item.fx, PURE)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.5
				local C = S.ground(P - d * 8)
				local look = S.face(C + UP * 1.6, d)
				local tray = S.part({ size = Vector3.new(4.5, 0.35, 8), color = cT, life = L })
				local rim = S.part({ size = Vector3.new(4.5, 0.5, 0.25), color = cT, life = L })
				local cup = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.4, 1.4), color = CUP, transp = 0.3, life = L, cf = CFrame.new(C + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
				local pure = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.2, 1.9), color = PURE, mat = "Sand", life = L })
				local peas = {}
				for i = 1, 4 do
					peas[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = PEA, life = L })
				end
				local jelly = S.part({ size = Vector3.new(1.6, 1.4, 1.6), color = JELLY, transp = 0.15, life = L })
				local handle = S.part({ size = Vector3.new(0.5, 0.3, 5), color = STEEL, mat = "Metal", life = L })
				local bowl = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.6, 2.2), color = STEEL, mat = "Metal", life = L })
				local st = { tilt = 0, spoon = 1, wob = 0, flying = { pure = false, peas = false, jelly = false } }
				S.loop(function(dt, t)
					if not tray.Parent then
						return false
					end
					-- l'altalena: la punta vicina scende, quella lontana sale
					local base = look * CFrame.Angles(-st.tilt, 0, 0)
					tray.CFrame = base
					rim.CFrame = base * CFrame.new(0, 0.3, 3.9)
					if not st.flying.pure then
						pure.CFrame = base * CFrame.new(-0.9, 0.7, -2.6)
					end
					if not st.flying.peas then
						for i = 1, 4 do
							peas[i].CFrame = base * CFrame.new(0.6 + (i % 2) * 0.7, 0.5, -2.2 - math.floor((i - 1) / 2) * 0.7)
						end
					end
					if not st.flying.jelly then
						local w = math.sin(t * 18) * 0.12 * (1 + st.wob)
						jelly.CFrame = base * CFrame.new(0, 0.85, -0.3) * CFrame.Angles(0, 0, w)
					end
					local sp = look * CFrame.new(0, 1 + st.spoon * 5, 3.2) * CFrame.Angles(0.2, 0, 0)
					bowl.CFrame = sp
					handle.CFrame = sp * CFrame.new(0, 0.6, 2.6) * CFrame.Angles(-0.3, 0, 0)
					return S.alive(rec)
				end, L)
				S.fx("drop", { c = cT, pos = C })
				S.say(C + UP * 5, "MENU DEL GIORNO!", cT, 0.8)
				S.warn(P, 4, 1.1, c)
				local function slam()
					S.anim(0.12, function(a)
						st.spoon = 1 - a
					end, function()
						S.show("label", C + UP * 5, { tx = "SBENG!", c = STEEL, size = 1 })
						-- la punta vicina giu', quella col cibo su: catapulta
						S.anim(0.1, function(a)
							st.tilt = -0.3 * a
						end, function()
							S.anim(0.45, function(a)
								st.tilt = -0.3 * (1 - a)
								st.spoon = a
							end)
						end)
					end)
				end
				S.seq({
					{ 0.75, function()
						slam()
					end },
					{ 0.9, function()
						if not S.alive(rec) then
							return
						end
						st.flying.pure = true
						st.flying.peas = true
						S.fly(pure, pure.Position, P + UP * 1, 0.45, 7, nil, 1)
						for i = 1, 4 do
							local to = P + Vector3.new((i % 2) * 2 - 1, 0.6, (i > 2) and 1.2 or -1.2)
							S.fly(peas[i], peas[i].Position, to, 0.45 + i * 0.03, 8)
						end
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLAT!", c = PURE, size = 1.3 })
						S.fx("pop", { c = PURE, pos = P + UP * 1, r = 3 })
						S.show("props", P + UP * 1, { c = PEA, n = 6, mode = "ball" })
						S.hit(u, P, 4, 6 * k, { knock = 6, slow = 2, fx = item.fx, bag = rec })
						pure.Size = Vector3.new(3.4, 0.4, 3.4)
						S.fade(pure, 1)
					end },
					{ 1.5, function()
						st.wob = 2
						S.say(jelly, "ANCHE IL DOLCE!", JELLY, 0.8)
						S.warn(P, 3, 0.95, JELLY)
					end },
					{ 1.65, function()
						slam()
					end },
					{ 1.8, function()
						if not S.alive(rec) then
							return
						end
						st.flying.jelly = true
						S.fly(jelly, jelly.Position, P + UP * 4.5, 0.65, 12, nil, 2)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "BOING!", c = JELLY, size = 1.4 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3, 8 * k, { knock = 10, up = 10, stun = 0.8, fx = item.fx, bag = rec })
						S.fly(jelly, P + UP * 4.5, S.ground(P + d * 5) + UP * 0.7, 0.5, 5, nil, 1)
					end },
					{ 3.0, function()
						for _, p in ipairs({ tray, rim, cup, jelly, handle, bowl }) do
							S.fade(p, 0.4)
						end
						for i = 1, 4 do
							S.fade(peas[i], 0.4)
						end
					end },
				})
			end, "vassoio mensa")
		end,
	}
end
