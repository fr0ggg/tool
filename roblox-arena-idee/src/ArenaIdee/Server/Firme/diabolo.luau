-- DIABOLO (stella I, throw): il lancio normale che torna indietro resta. In piu' ti compaiono i due
-- bastoncini col filo: il diabolo ci gira sopra sempre piu' forte ("VRRRR!") e il filo si tende fino al
-- nemico (la corsia si accende). Il diabolo ci corre sopra come una funivia impazzita, "ZIIING!", poi
-- gira due volte attorno al nemico avvolgendolo nel filo. "TIRA!": tiri i bastoncini, il filo si srotola
-- di colpo e il nemico parte in aria girando come una trottola. Il diabolo torna in mano: "PRESO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 60)
	local BLUE = Color3.fromRGB(50, 110, 230)
	local STICK = Color3.fromRGB(40, 40, 45)
	local CORD = Color3.fromRGB(245, 240, 225)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local red = item.colors[1] or RED
			local blue = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			local L = 3.8
			local s1 = S.part({ size = Vector3.new(0.25, 0.25, 3), color = STICK, life = L })
			local s2 = S.part({ size = Vector3.new(0.25, 0.25, 3), color = STICK, life = L })
			local cA = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.9, 1.9), color = red, life = L })
			local cB = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.9, 1.9), color = blue, life = L })
			local cord = S.part({ size = Vector3.new(0.1, 0.1, 1), color = CORD, mat = "Fabric", life = L })
			local st = { spin = 0, pos = nil, lift = 0, d = dir or S.dir(u) }
			local function hands()
				local p = G.pos(u) + UP * 1.5
				local sd = Vector3.new(-st.d.Z, 0, st.d.X)
				return p + sd * 1.6 + st.d * 1.5, p - sd * 1.6 + st.d * 1.5, sd
			end
			local function draw()
				local hA, hB, sd = hands()
				local mid = (hA + hB) / 2
				local dp = st.pos or (mid + UP * 0.2)
				s1.CFrame = CFrame.lookAt(hA, hA + UP * 2 + sd * 0.6 - st.d * st.lift) * CFrame.new(0, 0, -1.5)
				s2.CFrame = CFrame.lookAt(hB, hB + UP * 2 - sd * 0.6 - st.d * st.lift) * CFrame.new(0, 0, -1.5)
				local axis = CFrame.lookAt(dp, dp + st.d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin, 0, 0)
				cA.CFrame = axis * CFrame.new(-0.5, 0, 0)
				cB.CFrame = axis * CFrame.new(0.5, 0, 0)
				local len = math.max(0.2, (dp - mid).Magnitude)
				cord.Size = Vector3.new(0.1, 0.1, len)
				cord.CFrame = CFrame.lookAt((dp + mid) / 2, dp + Vector3.new(0, 0.001, 0))
			end
			local P
			S.say(u.model, "VRRRR!", red, 0.8)
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and cA.Parent) then
					return false
				end
				st.spin = st.spin + dt * (8 + t * 10)
				draw()
				return t < 3.6
			end, 3.7)
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 15))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					local A = S.ground(G.pos(u))
					S.part({ size = Vector3.new(2, 0.1, (P - A).Magnitude), color = c, neon = true, transp = 0.5, life = 0.75,
						cf = CFrame.lookAt((A + P) / 2 + UP * 0.08, P + UP * 0.08) })
					S.warn(P, 3, 0.75, c)
				end },
				{ 1.05, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 6, { tx = "ZIIING!", c = c, size = 1 })
					local seen = {}
					local hA, hB = hands()
					local A = (hA + hB) / 2
					local B = P + UP * 3
					local prev = A
					S.anim(0.3, function(a)
						st.pos = A:Lerp(B, a)
						S.sweep(u, prev, st.pos, 1.6, 5 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec }, seen)
						prev = st.pos
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.2, 0.85, c)
						S.hit(u, P, 3.2, 0, { knock = 0, slow = 1, bag = rec })
						-- due giri attorno al nemico: il filo lo avvolge
						S.anim(0.8, function(a)
							local ang = a * math.pi * 4
							st.pos = P + UP * (2 + a * 2) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.6
						end, function()
							S.show("ring", P + UP * 3, { c = CORD, r = 3, dur = 0.4 })
						end)
					end)
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.say(u.model, "TIRA!", red, 0.6)
					S.anim(0.2, function(a)
						st.lift = 1.2 * a
					end)
					S.show("label", P + UP * 7, { tx = "TROTTOLA!", c = blue, size = 1.2 })
					S.fx("vortex", { c = c, pos = P, r = 3, time = 0.6 })
					local _, list = S.hit(u, P, 3.2, 9 * k, { knock = 4, up = 36, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					local from = st.pos or (P + UP * 3)
					S.anim(0.5, function(a)
						local hA, hB = hands()
						local to = (hA + hB) / 2 + UP * 0.2
						st.pos = from:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
						st.lift = 1.2 * (1 - a)
					end, function()
						st.pos = nil
						if u.alive then
							S.say(u.model, "PRESO!", blue, 0.6)
						end
					end)
				end },
				{ 3.2, function()
					S.fade(s1, 0.4)
					S.fade(s2, 0.4)
					S.fade(cA, 0.4)
					S.fade(cB, 0.4)
					S.fade(cord, 0.4)
				end },
			})
		end,
	}
end
