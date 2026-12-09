-- PESCATORE (stella G, throw): tiri fuori una canna da pesca e "PLIF!" lanci il galleggiante ai piedi
-- del nemico. Il galleggiante fa "BLOB... BLOB..." dentro il suo cerchio d'avviso, poi va giu':
-- "ABBOCCA!". La lenza si tende e tira su il nemico in aria come un pesce appeso. Mentre penzola, sopra
-- di lui arriva un RETINO gigante (altro cerchio) che lo acchiappa sbattendolo a terra. "SI RILASCIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 40, 40)
	local LINE = Color3.fromRGB(235, 235, 235)
	local NET = Color3.fromRGB(60, 120, 90)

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
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 90, 200))
			local rod = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.3, 0.3), color = item.colors[1] or Color3.fromRGB(150, 100, 55), mat = "Wood", life = 4.5 })
			local lineP = S.part({ size = Vector3.new(0.08, 0.08, 1), color = LINE, neon = true, life = 4.5 })
			local float = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = RED, life = 4.5 })
			local st = { lift = 0, d = dir, bob = 0 }
			local function tipPos()
				return G.pos(u) + st.d * 4.5 + UP * (5 + st.lift)
			end
			local function rope(a, b)
				local m = (b - a).Magnitude
				if lineP.Parent and m > 0.05 then
					lineP.Size = Vector3.new(0.08, 0.08, m)
					lineP.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
			-- canna e lenza seguono il pescatore ogni frame
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and rod.Parent) then
					return false
				end
				local base = G.pos(u) + st.d * 0.8 + UP * 1
				local tp = tipPos()
				rod.CFrame = CFrame.lookAt((base + tp) / 2, tp) * CFrame.Angles(0, math.rad(90), 0)
				local hook = st.v and st.v.alive and (G.pos(st.v) + UP * 2) or float.Position
				rope(tp, hook)
				return true
			end, 4.4)
			local P
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 45)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					st.d = G.flatDir(G.pos(u), P)
					S.say(u.model, "PLIF!", c, 0.6)
					S.fly(float, tipPos(), P + UP * 0.4, 0.4, 5)
					S.warn(P, 3.2, 1, c)
				end },
				{ 0.6, function()
					S.say(P + UP * 3, "BLOB... BLOB...", LINE, 0.6)
					S.show("ring", P, { c = Color3.fromRGB(120, 190, 255), r = 2 })
					S.anim(0.6, function(a)
						if float.Parent then
							float.CFrame = CFrame.new(P + UP * (0.4 - 0.35 * math.abs(math.sin(a * 9))))
						end
					end)
				end },
				-- abbocca! su in aria
				{ 1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					float.CFrame = CFrame.new(P - UP * 0.4)
					S.show("label", P + UP * 5, { tx = "ABBOCCA!", c = RED, size = 1.2 })
					S.anim(0.2, function(a)
						st.lift = 3 * a
					end)
					local _, list = S.hit(u, P, 3.2, 6 * k, { knock = 0, up = 45, stun = 1.3, fx = item.fx, bag = rec })
					if list and list[1] then
						st.v = list[1].u
						S.say(u.model, "E' ENORME!", c, 0.8)
					else
						S.say(u.model, "SCAPPATO...", c, 0.8)
					end
				end },
				-- il retino
				{ 1.7, function()
					local v = st.v
					if not (v and v.alive and S.alive(rec)) then
						return
					end
					local Q = S.ground(G.pos(v))
					S.warn(Q, 3.5, 0.6, NET)
					local hoop = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.5, 6.5), color = NET, mat = "Metal", life = 1.9 })
					local mesh = S.part({ shape = "Cylinder", size = Vector3.new(4, 6, 6), color = NET, mat = "ForceField", transp = 0.3, life = 1.9 })
					local handle = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = Color3.fromRGB(150, 100, 55), mat = "Wood", life = 1.9 })
					local function putNet(y)
						local cf = CFrame.new(Q + UP * y) * CFrame.Angles(0, 0, math.rad(90))
						hoop.CFrame = cf
						mesh.CFrame = cf * CFrame.new(2, 0, 0)
						handle.CFrame = CFrame.new(Q + UP * (y + 2) - st.d * 7) * CFrame.lookAt(Vector3.new(), st.d + UP * 0.4).Rotation * CFrame.Angles(0, math.rad(90), 0)
					end
					putNet(14)
					S.anim(0.6, function(a)
						putNet(14 - 4 * a)
					end, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.12, function(a)
							putNet(10 - 9.6 * a)
						end, function()
							S.show("label", Q + UP * 5, { tx = "RETINO!", c = NET, size = 1.2 })
							S.fx("thud", { pos = Q, r = 3 })
							S.hit(u, Q, 3.5, 7 * k, { knock = 15, slow = 1.5, fx = item.fx, bag = rec })
							st.v = nil
							S.fade(hoop, 0.6)
							S.fade(mesh, 0.6)
							S.fade(handle, 0.6)
						end)
					end)
				end },
				{ 3, function()
					S.say(u.model, "SI RILASCIA!", c, 0.8)
					S.show("smoke", P + UP, { c = Color3.fromRGB(120, 190, 255), n = 3 })
					S.fade(rod, 0.5)
					S.fade(lineP, 0.5)
					S.fade(float, 0.5)
				end },
			})
		end,
	}
end
