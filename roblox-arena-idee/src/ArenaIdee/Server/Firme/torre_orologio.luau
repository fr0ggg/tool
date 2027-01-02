-- TORRE DELL'OROLOGIO (stella H, aura): i rintocchi che rallentano restano. In piu' alle tue spalle sale la
-- torre, si apre la porticina sotto il quadrante ed esce l'AUTOMA di legno col suo martelletto. Batte l'ora
-- per tre volte ("UNO!", "DUE!", "TRE!") e a ogni colpo un martello fantasma dorato, gigante, cala sul nemico
-- (prima si accende il cerchio): "DONG!". Il terzo rintocco e' il piu' forte: "TRE IN PUNTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 80)
	local WOODC = Color3.fromRGB(150, 60, 40)
	local WORDS = { "UNO!", "DUE!", "TRE!" }

	local function chime(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gc = G.fxColor(item.fx, item.colors[2] or GOLD)
		local d = S.dir(u, ps.aim)
		local side = d:Cross(UP).Unit
		local T = S.ground(G.pos(u) - d * 5 + side * 4)
		local H = 11
		local tower = S.model(item, { height = H })
		S.remove(tower, 3.8)
		local door = S.lid(tower, { size = Vector3.new(1.6, 2.2, 0.2), pos = Vector3.new(0, H * 0.55, -2.3), hinge = Vector3.new(-0.8, 0, 0), axis = "y", color = WOODC })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = WOODC, mat = "Wood", life = 3.8 })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(240, 220, 180), mat = "Wood", life = 3.8 })
		local mallet = S.part({ size = Vector3.new(0.5, 0.5, 1.6), color = gc, mat = "Metal", life = 3.8 })
		local ghH = S.part({ size = Vector3.new(0.8, 0.8, 7), color = gc, neon = true, transp = 1, life = 3.8 })
		local ghK = S.part({ size = Vector3.new(4.5, 2.6, 2.6), color = gc, neon = true, transp = 1, life = 3.8 })
		local st = { rise = -H, out = 0, arm = 0, P = nil, de = d, th = 0 }
		S.loop(function(dt, t)
			if not tower.Parent then
				return false
			end
			S.place(tower, S.face(T + UP * st.rise, d))
			local A = T + UP * (st.rise + H * 0.55) + d * (1.2 + st.out * 1.6)
			local F = S.face(A, st.de)
			body.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
			head.CFrame = F * CFrame.new(0, 1.2, 0)
			mallet.CFrame = F * CFrame.new(0.6, 0.6, 0) * CFrame.Angles(st.arm, 0, 0) * CFrame.new(0, 0, -0.8)
			if st.P then
				local pivot = st.P + UP * 1.3 - st.de * 7
				local v = st.de * math.cos(st.th) + UP * math.sin(st.th)
				local hd = pivot + v * 7
				ghH.CFrame = CFrame.lookAt(pivot + v * 3.5, hd)
				ghK.CFrame = CFrame.lookAt(hd, hd + v)
			end
			return true
		end, 3.8)
		S.anim(0.4, function(a)
			st.rise = -H * (1 - S.ease.out(a))
		end)
		S.seq({ { 0.35, function()
			door:open(0.25, 100)
			S.anim(0.3, function(a)
				st.out = a
			end)
		end } })
		for i = 1, 3 do
			local t0 = 0.3 + (i - 1) * 0.7
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					local e = S.enemy(u, 60)
					if not e then
						return
					end
					st.P = S.ground(G.pos(e))
					st.de = G.flatDir(T, st.P)
					st.th = math.rad(100)
					ghH.Transparency = 0.45
					ghK.Transparency = 0.35
					S.warn(st.P, 4, 0.6, gc)
					S.say(head, WORDS[i], gc, 0.5)
					S.anim(0.4, function(a)
						st.arm = -1.8 * a
					end)
				end },
				{ t0 + 0.45, function()
					S.anim(0.15, function(a)
						st.th = math.rad(100) * (1 - a * a)
						st.arm = -1.8 * (1 - a)
					end)
				end },
				{ t0 + 0.6, function()
					if not (st.P and u.alive) then
						return
					end
					local last = i == 3
					S.show("label", st.P + UP * (6 + i), { tx = last and "TRE IN PUNTO!" or "DONG!", c = gc, size = last and 1.4 or 0.9 })
					S.show("ring", st.P, { c = gc, r = 4, n = last and 3 or 1 })
					S.shake(st.P, last and 1.5 or 0.7)
					S.hit(u, st.P, 4, (last and 10 or 6) * k, { knock = last and 32 or 6, up = last and 14 or 0, slow = 1.5, stun = last and 1 or nil, fx = item.fx, bag = bag })
					G.after(0.12, function()
						if ghH.Parent then
							ghH.Transparency = 1
							ghK.Transparency = 1
						end
					end, "orologio martello")
				end },
			})
		end
		S.seq({ { 2.9, function()
			S.anim(0.3, function(a)
				st.out = 1 - a
			end)
			if door.part.Parent then
				door:close(0.2)
			end
			S.anim(0.6, function(a)
				st.rise = -H * a
			end)
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			chime(ps, item)
		end,
	}
end
