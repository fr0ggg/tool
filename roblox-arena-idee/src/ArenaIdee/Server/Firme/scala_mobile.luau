-- SCALA MOBILE (stella M, build): la scala che sale da sola resta. In piu' dietro al nemico spunta da terra
-- una seconda scala mobile che SCENDE dritta verso di lui, coi gradini che scorrono: "ATTENZIONE AL
-- GRADINO!". Giu' per i gradini arrivano tre valigie, una dopo l'altra, che in fondo inciampano e gli
-- rotolano addosso ("TUMP!"). Per finire si stacca anche l'ultimo gradino giallo e parte come uno slittino
-- sul nemico: "ULTIMO GRADINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAIL = Color3.fromRGB(35, 35, 40)
	local STEP = Color3.fromRGB(150, 150, 160)
	local EDGE = Color3.fromRGB(255, 210, 40)
	local BAGS = { Color3.fromRGB(60, 120, 220), Color3.fromRGB(230, 90, 60), Color3.fromRGB(80, 180, 110) }
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or Color3.fromRGB(200, 200, 210)
			local c = G.fxColor(item.fx, EDGE)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local T = P + d * 11 + UP * 9
				local B = P + d * 2.5 + UP * 0.4
				local len = (B - T).Magnitude
				local panels, rails, steps = {}, {}, {}
				for i = 1, 2 do
					panels[i] = S.part({ size = Vector3.new(0.4, 2.4, len), color = cS, mat = "Metal", life = L })
					rails[i] = S.part({ size = Vector3.new(0.5, 0.4, len), color = RAIL, life = L })
				end
				for i = 1, N do
					steps[i] = S.part({ size = Vector3.new(3.8, 0.5, 1.6), color = STEP, mat = "DiamondPlate", life = L })
				end
				local st = { rise = 0, run = 0, speed = 0.9 }
				S.loop(function(dt)
					if not panels[1].Parent then
						return false
					end
					local low = UP * (-11 * (1 - st.rise))
					local mid = (T + B) / 2 + low
					for i = 1, 2 do
						local sg = (i == 1) and 1 or -1
						local m = mid + side * sg * 2.1
						panels[i].CFrame = CFrame.lookAt(m, m + (B - T))
						rails[i].CFrame = CFrame.lookAt(m + UP * 1.4, m + UP * 1.4 + (B - T))
					end
					st.run = st.run + dt * st.speed
					for i = 1, N do
						local f = (i / N + st.run) % 1
						local p = T:Lerp(B, f) + low - UP * 0.4
						steps[i].CFrame = S.face(p, -d)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.rise = S.ease.out(a)
				end)
				S.fx("build", { c = cS, pos = B, r = 4 })
				S.say(T + UP * 2, "ATTENZIONE AL GRADINO!", EDGE, 1)
				S.warn(P, 3.2, 2.3, c)
				local function bag(i)
					if not S.alive(rec) then
						return
					end
					local body = S.part({ size = Vector3.new(2.4, 1.8, 1), color = BAGS[i], life = 2 })
					local handle = S.part({ size = Vector3.new(1, 0.3, 0.3), color = RAIL, life = 2 })
					local pose = function(p, roll)
						local cf = S.face(p, -d) * CFrame.Angles(roll, 0, 0)
						body.CFrame = cf
						handle.CFrame = cf * CFrame.new(0, 1.05, 0)
					end
					S.anim(0.6, function(a)
						pose(T:Lerp(B, a) + UP * 1.1, 0)
					end, function()
						S.anim(0.3, function(a)
							pose(B:Lerp(P + UP * 1, a) + UP * (math.sin(a * math.pi) * 1.5), a * math.pi * 1.5)
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = "TUMP!", c = BAGS[i], size = 1 })
								S.hit(u, P, 3.2, 4 * k, { knock = 8, fx = item.fx, bag = rec })
							end
							S.fly(body, body.Position, S.ground(P - d * 4 + side * (i - 2) * 3) + UP * 0.9, 0.4, 2)
							S.fly(handle, handle.Position, S.ground(P - d * 4 + side * (i - 2) * 3) + UP * 2, 0.4, 2)
							G.after(0.5, function()
								S.fade(body, 0.4)
								S.fade(handle, 0.4)
							end, "scala valigia via")
						end)
					end)
				end
				S.seq({
					{ 0.4, function() bag(1) end },
					{ 0.8, function() bag(2) end },
					{ 1.2, function() bag(3) end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(B + UP * 4, "ULTIMO GRADINO!", EDGE, 0.8)
						S.warn(P, 3, 0.65, c)
						st.speed = 0
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local sled = S.part({ size = Vector3.new(3.8, 0.6, 1.6), color = EDGE, neon = true, life = 1.2 })
						local from = S.ground(B) + UP * 0.5
						local to = S.ground(P - d * 6) + UP * 0.5
						local seen = {}
						local last = from
						S.anim(0.35, function(a)
							local p = from:Lerp(to, a)
							sled.CFrame = S.face(p, -d)
							if S.alive(rec) and u.alive then
								S.sweep(u, last, p, 2.2, 7 * k, { knock = 18, up = 8, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end, function()
							S.fade(sled, 0.4)
						end)
						S.show("label", P + UP * 6, { tx = "ZIIIP!", c = EDGE, size = 1.2 })
					end },
					{ 3.2, function()
						st.rise = 1
						for i = 1, 2 do
							S.fade(panels[i], 0.35)
							S.fade(rails[i], 0.35)
						end
						for i = 1, N do
							S.fade(steps[i], 0.35)
						end
					end },
				})
			end, "scala mobile")
		end,
	}
end
