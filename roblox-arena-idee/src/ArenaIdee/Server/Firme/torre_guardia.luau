-- TORRE DI GUARDIA (stella J, costruzione): la torre che tira frecce resta. In piu' in cima si accende un
-- FARO che spazza il terreno in tondo cercando qualcuno. Quando trova il nemico lo inchioda nella luce
-- (cerchio d'avviso): "CHI VA LA'?". Dalla vedetta parte una corda col rampino, "PRESO!", che lo issa in
-- aria e lo tira verso la torre; sotto la torre si accende un cerchio e la vedetta grida "MOLLA!":
-- giu' a peso morto, "TONFO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 240, 150)
	local ROPE = Color3.fromRGB(200, 170, 110)

	local function bar(p, a, b)
		if p.Parent then
			local m = (a + b) / 2
			p.Size = Vector3.new((b - a).Magnitude, p.Size.Y, p.Size.Z)
			p.CFrame = CFrame.lookAt(m, b) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end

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
			local c = G.fxColor(item.fx, item.colors[3] or LIGHT)
			local B = S.ground(G.aimPoint(u, { pos = spot }, 40))
			local h = math.clamp((item.height or 12) * (item.size or 1), 8, 30) * 0.8
			local TOP = B + UP * h
			local lamp = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = 3.6, cf = CFrame.new(TOP + UP * 1.5) })
			local beam = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = c, neon = true, transp = 0.6, life = 3.6 })
			local spotP = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 6, 6), color = c, neon = true, transp = 0.5, life = 3.6 })
			local st = { aim = B + dir * 10, target = nil, lock = nil, on = true }
			-- il faro gira e cerca, poi segue il nemico
			S.loop(function(dt, t)
				if not (S.alive(rec) and lamp.Parent) then
					return false
				end
				if st.lock then
					st.aim = st.lock
				elseif st.target and st.target.alive and t > 0.6 then
					st.aim = st.aim:Lerp(S.ground(G.pos(st.target)), math.min(1, dt * 8))
				else
					local a = t * 7
					st.aim = B + Vector3.new(math.cos(a) * 11, 0, math.sin(a) * 11)
				end
				local g = S.ground(st.aim)
				bar(beam, TOP + UP * 1.5, g + UP * 0.2)
				spotP.CFrame = CFrame.new(g + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				beam.Transparency = st.on and 0.6 or 1
				spotP.Transparency = st.on and 0.5 or 1
				return t < 3.4
			end, 3.5)
			S.say(lamp, "DOVE SEI?", c, 0.6)
			local P
			S.seq({
				{ 0.25, function()
					st.target = S.enemy(u, 60)
				end },
				{ 1.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = S.ground(st.target and st.target.alive and G.pos(st.target) or st.aim)
					st.lock = P
					S.warn(P, 3.6, 0.7, c)
					S.say(lamp, "CHI VA LA'?", c, 0.8)
					S.show("spot", P, { c = c, r = 4, dur = 0.8 })
				end },
				{ 1.7, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local rope = S.part({ size = Vector3.new(1, 0.25, 0.25), color = ROPE, mat = "Fabric", life = 0.9 })
					bar(rope, TOP + UP * 0.5, P + UP * 2)
					S.fade(rope, 0.8)
					S.show("label", P + UP * 6, { tx = "PRESO!", c = ROPE, size = 1.1 })
					local _, list = S.hit(u, P, 3.6, 6 * k, { knock = 0, up = 42, stun = 0.5, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						local t = list[i].u
						G.pull(t, G.flatDir(G.pos(t), B) * math.max(0, (G.pos(t) - B).Magnitude - 4) * 0.8)
					end
					st.on = false
					S.warn(B, 6.5, 0.85, c)
				end },
				{ 2.15, function()
					S.say(TOP + UP * 3, "MOLLA!", ROPE, 0.6)
				end },
				{ 2.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", B + UP * 5, { tx = "TONFO!", c = c, size = 1.3 })
					S.shake(B, 1)
					S.fx("thud", { pos = B, r = 6 })
					S.hit(u, B, 6.5, 8 * k, { knock = 14, stun = 0.8, fx = item.fx, bag = rec })
				end },
				{ 3.0, function()
					S.fade(lamp, 0.4)
				end },
			})
		end,
	}
end
