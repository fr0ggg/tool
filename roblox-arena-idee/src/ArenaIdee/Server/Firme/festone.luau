-- FESTONE (stella I, trap): i due festoni tesi che impigliano restano. In piu' ai due lati del nemico
-- spuntano due pali e il festone di bandierine si tende in mezzo, all'altezza della pancia, come la CORDA DI
-- UNA CHITARRA. "TIRA... TIRA...": il centro si piega all'indietro (la striscia accesa e' l'avviso), poi
-- viene pizzicato: "DOIIIING!", la corda scatta e lo colpisce, e continua a vibrare a onde sempre piu'
-- piccole, "doing!... doing!", che lo fanno sobbalzare. Alla fine le bandierine volano via: "FESTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local ROPE = Color3.fromRGB(245, 240, 225)
	local NP = 9
	local H = 2.6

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
			local cols = { item.colors[1] or Color3.fromRGB(230, 50, 50), item.colors[2] or Color3.fromRGB(255, 210, 40), item.colors[3] or Color3.fromRGB(70, 170, 255) }
			local c = G.fxColor(item.fx, cols[2])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A, B = P + side * 6, P - side * 6
				local L = 3.5
				local poles = {}
				for i, base in ipairs({ A, B }) do
					poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = WOOD, mat = "Wood", life = L,
						cf = CFrame.new(base - UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
					S.anim(0.3, function(a)
						if poles[i].Parent then
							poles[i].CFrame = CFrame.new(base + UP * (4 * a - 2)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
				end
				local segs, flags = {}, {}
				for i = 1, NP - 1 do
					segs[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = L })
					flags[i] = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1, 0.9), color = cols[(i - 1) % 3 + 1], mat = "Fabric", life = L })
				end
				-- st.pull = quanto il centro e' tirato (lungo d), st.amp/st.mode = la vibrazione
				local st = { pull = 0, amp = 0, mode = 1, t0 = 0, on = true }
				S.loop(function(dt, t)
					if not (segs[1].Parent and st.on) then
						return false
					end
					local pts = {}
					for i = 1, NP do
						local s = (i - 1) / (NP - 1)
						local off = -st.pull * math.sin(math.pi * s) + st.amp * math.sin(math.pi * s * st.mode) * math.cos((t - st.t0) * 40)
						pts[i] = A:Lerp(B, s) + UP * H + d * off
					end
					for i = 1, NP - 1 do
						local a, b = pts[i], pts[i + 1]
						local m = (a + b) / 2
						segs[i].Size = Vector3.new(0.15, 0.15, math.max(0.1, (b - a).Magnitude))
						segs[i].CFrame = CFrame.lookAt(m, b)
						flags[i].CFrame = CFrame.lookAt(m - UP * 0.5, m - UP * 0.5 + (b - a), d)
					end
					return S.alive(rec)
				end, L)
				local strip = S.part({ size = Vector3.new(1.8, 0.1, 12), color = c, neon = true, transp = 0.5, life = 2.6,
					cf = CFrame.lookAt(P + UP * 0.08, B + UP * 0.08) })
				local function twang(dmg, word, size, knock, up)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5.5, { tx = word, c = cols[1], size = size })
					S.show("ring", P + UP * H, { c = c, r = 3, dur = 0.25 })
					S.hit(u, P, 3, dmg, { knock = knock, up = up, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.35, function()
						S.say(P + UP * 6, "TIRA... TIRA...", cols[2], 0.8)
						S.warn(P, 3, 1.1, c)
						S.anim(0.8, function(a)
							st.pull = 3.5 * S.ease.out(a)
						end)
					end },
					{ 1.45, function()
						st.pull = 0
						st.amp = 3
						st.mode = 1
						st.t0 = G.now()
						twang(6 * k, "DOIIIING!", 1.3, 14, 10)
						S.warn(P, 3, 1.15, c)
						S.anim(1.2, function(a)
							st.amp = 3 * (1 - a) + 0.4
							st.mode = (a < 0.5) and 1 or 2
						end)
					end },
					{ 2.05, function()
						twang(3 * k, "doing!", 0.9, 6, 8)
					end },
					{ 2.6, function()
						twang(3 * k, "doing...", 0.8, 6, 8)
					end },
					{ 2.9, function()
						st.on = false
						S.show("label", P + UP * 6, { tx = "FESTA!", c = cols[3], size = 1.1 })
						for i = 1, NP - 1 do
							local f = flags[i]
							local p0 = f.Position
							S.fly(f, p0, p0 + UP * (4 + i % 3) + d * ((i % 2 == 0) and 3 or -3), 0.5, 2, function()
								S.fade(f, 0.2)
							end, 2)
							S.fade(segs[i], 0.4)
						end
						S.fade(strip, 0.3)
						S.fade(poles[1], 0.4)
						S.fade(poles[2], 0.4)
					end },
				})
			end, "festone")
		end,
	}
end
