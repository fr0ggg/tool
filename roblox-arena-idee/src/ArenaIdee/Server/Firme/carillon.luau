-- CARILLON (stella H, aura): la ninna nanna che calma tutti resta. In piu' davanti a te si posa il
-- carillon, il coperchio si apre e la chiavetta dietro gira da sola: dalla scatola si srotola per terra
-- un lungo nastro di carta bucherellata fino al nemico (cerchio d'avviso). Le note escono una alla volta e
-- saltellano sul nastro, "PLIN! PLON!", pizzicandolo; poi la musica rallenta... "NINNA NANNA": si addormenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 240, 215)
	local NOTES = { "PLIN!", "PLON!", "PLIN!", "PLAN!", "PLIN!" }

	local function play(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(255, 160, 200)
		local c2 = item.colors[2] or Color3.fromRGB(255, 205, 80)
		local fxc = G.fxColor(item.fx, c1)
		local d0 = S.dir(u, ps.aim)
		local B = S.ground(G.pos(u) + d0 * 3)
		local box = S.model(item, { height = 2.2 })
		S.remove(box, 3.6)
		S.place(box, S.face(B, d0))
		local h = S.height(box)
		local lid = S.lid(box, { size = Vector3.new(2.4, 0.3, 1.6), pos = Vector3.new(0, h + 0.15, 0), hinge = Vector3.new(0, 0, 0.8), color = c1 })
		lid:open(0.4, 110)
		local key = S.part({ size = Vector3.new(0.2, 1, 0.8), color = c2, mat = "Metal", life = 3.6 })
		local st = { spin = 9 }
		S.loop(function(dt, t)
			if not (key.Parent and box.Parent) then
				return false
			end
			st.spin = math.max(0, st.spin - dt * 3)
			key.CFrame = S.cf(box) * CFrame.new(0, h * 0.5, 1.3) * CFrame.Angles(0, 0, t * st.spin)
			return true
		end, 3.6)
		S.say(B + UP * 4, "DLIN DLIN...", c2, 0.8)
		G.after(0.3, function()
			if not (u.alive and box.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			local P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + d0 * 14)
			local d = G.flatDir(B, P)
			if d.Magnitude < 0.5 then
				d = d0
			end
			local L = math.max(3, (P - B).Magnitude)
			local R = 3.5
			S.warn(P, R, 2.5, fxc)
			local tape = S.part({ size = Vector3.new(1.6, 0.08, 0.1), color = PAPER, mat = "Fabric", life = 3.2 })
			S.anim(0.5, function(a)
				if tape.Parent then
					local len = L * a
					tape.Size = Vector3.new(1.6, 0.08, math.max(0.1, len))
					tape.CFrame = CFrame.lookAt(B + d * (len / 2) + UP * 0.1, B + d * L + UP * 0.1)
				end
			end)
			for i = 1, #NOTES do
				G.after(0.5 + (i - 1) * 0.25, function()
					if not (u.alive and box.Parent) then
						return
					end
					local n = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i % 2 == 0) and c2 or c1, neon = true, life = 1 })
					S.fly(n, B + UP * (h + 0.5), P + UP * 1.5, 0.45, 3 + (i % 2), function()
						S.remove(n)
						if not u.alive then
							return
						end
						S.show("label", P + UP * (5 + (i % 2)), { tx = NOTES[i], c = c2, size = 0.7 })
						S.show("sparkle", P + UP * 2, { c = c1, n = 4 })
						S.hit(u, P, R, 2 * k, { knock = 0, slow = 0.6, fx = item.fx, bag = bag })
					end)
				end, "carillon nota")
			end
			G.after(1.8, function()
				if box.Parent then
					S.say(box, "dlin... dlin......", c1, 0.8)
				end
			end, "carillon")
			G.after(2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "NINNA NANNA", c = c1, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "ZZZ", c = PAPER, n = 6, mode = "rise", dur = 1.5 })
				S.fx("pulse", { c = fxc, pos = P + UP, r = R + 0.5 })
				local _, list = S.hit(u, P, R + 0.5, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "sleep", 1.6)
				end
				lid:close(0.3)
				S.fade(tape, 0.5)
			end, "carillon ninna")
		end, "carillon")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			play(ps, item)
		end,
	}
end
