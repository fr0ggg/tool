-- SCALA (stella J, build): la scala per salire dove nessuno ti raggiunge resta. In piu' accanto al nemico
-- passa una lunghissima scala a pioli portata in spalla... da nessuno: "PERMESSO, PERMESSO!". Si gira di
-- colpo e spazza tutto attorno (l'anello e' l'avviso), poi si rigira dall'altra parte, "OPS, SCUSI!".
-- Alla fine si drizza in piedi, traballa... e cade lunga distesa sul nemico come un ponte: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 145, 90)
	local HALF = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
			local st = {}
			local parts = {}
			local function place(cf)
				st.cf = cf
				parts[1].CFrame = cf * CFrame.new(0, 0.7, 0)
				parts[2].CFrame = cf * CFrame.new(0, -0.7, 0)
				for i = 3, #parts do
					parts[i].CFrame = cf * CFrame.new(0, 0, -HALF + (i - 2) * 2)
				end
			end
			local function ends()
				return (st.cf * CFrame.new(0, 0, -HALF)).Position, (st.cf * CFrame.new(0, 0, HALF)).Position
			end
			local function spin(from, to, time, label)
				local seen = {}
				S.anim(time, function(a)
					local y = from + (to - from) * S.ease.inOut(a)
					place(CFrame.new(st.Q) * st.yaw * CFrame.Angles(0, y, 0))
					local na, nb = ends()
					S.sweep(u, st.Q, na, 1.4, 6 * k, { knock = 22, fx = item.fx, bag = rec }, seen)
					S.sweep(u, st.Q, nb, 1.4, 6 * k, { knock = 22, fx = item.fx, bag = rec }, seen)
				end)
				S.say(st.Q + UP * 3, label, cW, 0.8)
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.d = d
					st.Qg = S.ground(P - d * 5)
					st.Q = st.Qg + UP * ((e and (G.pos(e) - P).Y) or 3)
					st.yaw = CFrame.lookAt(Vector3.new(), Vector3.new(-d.Z, 0, d.X))
					parts[1] = S.part({ size = Vector3.new(0.35, 0.35, HALF * 2), color = cW, mat = "Wood", life = 3.6 })
					parts[2] = S.part({ size = Vector3.new(0.35, 0.35, HALF * 2), color = cW, mat = "Wood", life = 3.6 })
					for i = 1, 6 do
						parts[2 + i] = S.part({ size = Vector3.new(0.25, 1.4, 0.25), color = item.colors[2] or cW, mat = "Wood", life = 3.6 })
					end
					place(CFrame.new(st.Q) * st.yaw)
					S.fx("spawn", { c = cW, pos = st.Qg, r = 3 })
					S.say(st.Q + UP * 3, "PERMESSO, PERMESSO!", cW, 0.9)
					S.warn(st.Qg, HALF + 0.5, 0.8, c)
				end },
				{ 1.05, function()
					if S.alive(rec) and u.alive and st.Q then
						spin(0, math.pi, 0.4, "WHOOSH!")
					end
				end },
				{ 1.25, function()
					if st.Q then
						S.warn(st.Qg, HALF + 0.5, 0.6, c)
					end
				end },
				{ 1.85, function()
					if S.alive(rec) and u.alive and st.Q then
						spin(math.pi, 0, 0.4, "OPS, SCUSI!")
					end
				end },
				{ 2.3, function()
					if not (S.alive(rec) and u.alive and st.Q) then
						return
					end
					-- si drizza in piedi sulla base, poi cade verso il nemico
					local from = st.cf
					local up = S.face(st.Qg, st.d) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.new(0, 0, -HALF)
					S.anim(0.3, function(a)
						place(from:Lerp(up, S.ease.out(a)))
					end)
					S.warn(S.ground(st.Qg + st.d * HALF), 3, 0.75, c)
					S.say(st.Qg + UP * 15, "TRABALLO...", cW, 0.7)
				end },
				{ 2.75, function()
					if not (S.alive(rec) and u.alive and st.Q) then
						return
					end
					S.anim(0.3, function(a)
						local p = (math.pi / 2) * (1 - a * a)
						place(S.face(st.Qg + UP * 0.4, st.d) * CFrame.Angles(p, 0, 0) * CFrame.new(0, 0, -HALF))
					end, function()
						if not u.alive then
							return
						end
						local tip = S.ground(st.Qg + st.d * HALF)
						S.show("label", tip + UP * 5, { tx = "TOC!", c = c, size = 1.4 })
						S.fx("thud", { pos = tip, r = 4 })
						S.shake(tip, 0.6)
						S.line(u, st.Qg, st.Qg + st.d * HALF * 2, 1.8, 9 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.3, function()
					for i = 1, #parts do
						S.fade(parts[i], 0.3)
					end
				end },
			})
		end,
	}
end
