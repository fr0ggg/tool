-- STAMPANTE 3D (stella L, build): il fortino stampato in pochi secondi resta. In piu' l'ugello della
-- stampante si stacca, sfreccia a zig zag verso il nemico e davanti a lui stampa, STRATO DOPO STRATO, un
-- UCCELLINO BEVITORE di plastica gigante: "STAMPA 30%... 70%... 100%!". E' ancora caldo e dondola sul suo
-- perno: becca il nemico, "TOC!"... "TOC! TOC!" (il cerchio avvisa), e l'ultima beccata, la piu' forte,
-- lo sbalza via: "BECCATA STAMPATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local INK = Color3.fromRGB(30, 30, 40)
	local TOP = 8.8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cO = item.colors[2] or ORANGE
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or Vector3.new(0, 0, -1)) * 14))
				local f = G.flatDir(G.pos(u), P)
				if f.Magnitude < 0.1 then
					f = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-f.Z, 0, f.X)
				local A = S.ground(G.pos(u) + f * 3)
				local B = S.ground(P - f * 3.6)
				local ax = UP:Cross(f)
				local piv = B + UP * 4
				local L = 4.1
				local nozzle = S.part({ size = Vector3.new(0.9, 1.1, 0.9), color = cO, mat = "Metal", life = L })
				local hot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(255, 90, 40), neon = true, life = L })
				-- l'uccellino: "fix" = pezzi fermi, "rot" = pezzi che dondolano sul perno; b = altezza dove inizia
				local bird = {}
				local function add(spec, kind, off, b, tt)
					spec.life = L
					spec.transp = 1
					local p = S.part(spec)
					bird[#bird + 1] = { p = p, kind = kind, off = off, b = b, tt = tt or 0 }
				end
				add({ size = Vector3.new(3.4, 0.4, 2.2), color = cW }, "fix", CFrame.fromMatrix(B + UP * 0.2, ax, UP), 0)
				add({ size = Vector3.new(0.3, 4, 0.3), color = cO }, "fix", CFrame.new(B + ax * 1.35 + UP * 2), 0)
				add({ size = Vector3.new(0.3, 4, 0.3), color = cO }, "fix", CFrame.new(B - ax * 1.35 + UP * 2), 0)
				add({ size = Vector3.new(3, 0.3, 0.3), color = cW }, "fix", CFrame.fromMatrix(piv, ax, UP), 3.85)
				add({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cO }, "rot", CFrame.new(0, -1.6, 0), 1.55)
				add({ size = Vector3.new(0.45, 5, 0.45), color = cW, mat = "Glass" }, "rot", CFrame.new(0, 1, 0), 2.5, 0.3)
				add({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cO }, "rot", CFrame.new(0, 3.8, 0), 7)
				add({ size = Vector3.new(0.35, 0.35, 1.2), color = Color3.fromRGB(255, 200, 60) }, "rot", CFrame.new(0, 3.65, 1), 7.4)
				add({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = INK }, "rot", CFrame.new(0.45, 4.1, 0.55), 7.9)
				add({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = INK }, "rot", CFrame.new(-0.45, 4.1, 0.55), 7.9)
				local st = { np = A + UP * 2, h = -1, tilt = 0, sway = 0 }
				S.loop(function(dt, t)
					if not nozzle.Parent then
						return false
					end
					nozzle.CFrame = CFrame.new(st.np)
					hot.CFrame = CFrame.new(st.np - UP * 0.65)
					local th = st.tilt + math.sin(t * 6) * st.sway
					local upv = UP * math.cos(th) + f * math.sin(th)
					local R = CFrame.fromMatrix(piv, ax, upv)
					for i = 1, #bird do
						local b = bird[i]
						if b.p.Parent then
							if b.kind == "rot" then
								b.p.CFrame = R * b.off
							else
								b.p.CFrame = b.off
							end
							if st.h >= 0 then
								b.p.Transparency = (b.b <= st.h) and b.tt or 1
							end
						end
					end
					return S.alive(rec)
				end, L)
				S.say(A + UP * 4, "STAMPA IN CORSO...", cO, 0.9)
				S.anim(0.55, function(a)
					st.np = A:Lerp(B, a) + side * (math.sin(a * math.pi * 6) * 1.2) + UP * 1.2
				end)
				-- una beccata: giu' di colpo, colpo, e su con il rimbalzo
				local function dip(word, dmg, opts, size)
					local t0 = st.tilt
					S.anim(0.16, function(x)
						st.tilt = t0 + (1.35 - t0) * x * x
					end, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 5, { tx = word, c = cO, size = size })
							S.show("props", P + UP * 2, { mode = "cube", c = cW, c2 = cO, n = 4 + math.floor(size * 4), size = 0.4 })
							S.hit(u, P, 3.4, dmg, opts)
						end
						S.anim(0.35, function(x)
							st.tilt = 1.35 * (1 - S.ease.out(x)) - 0.25 * math.sin(x * math.pi)
						end)
					end)
				end
				S.seq({
					{ 0.6, function()
						-- la stampa: il piano di stampa sale e l'ugello gira attorno strato dopo strato
						st.h = 0
						S.anim(1, function(a, dt)
							st.h = TOP * a
							local ang = a * math.pi * 14
							st.np = B + UP * (st.h + 0.8) + (ax * math.cos(ang) + f * math.sin(ang)) * 1.8
						end)
					end },
					{ 0.85, function()
						S.show("label", B + UP * 10, { tx = "STAMPA 30%", c = cO, size = 0.7 })
					end },
					{ 1.2, function()
						S.show("label", B + UP * 10.5, { tx = "STAMPA 70%", c = cO, size = 0.8 })
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", B + UP * 11, { tx = "100%!", c = cO, size = 1.1 })
						S.show("smoke", B + UP * 6, { c = cW, n = 5 })
						S.fade(hot, 0.3)
						local p0 = st.np
						S.anim(0.4, function(a)
							st.np = p0:Lerp(A + UP * 3, a) + UP * (2 * math.sin(a * math.pi))
						end)
						st.sway = 0.08
						S.say(B + UP * 10, "ANCORA CALDO...", cW, 0.6)
						S.warn(P, 3.4, 0.6, c)
					end },
					{ 2.2, function()
						st.sway = 0
						dip("TOC!", 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec }, 0.8)
					end },
					{ 2.35, function()
						S.warn(P, 3.4, 0.6, c)
					end },
					{ 2.95, function()
						dip("TOC! TOC!", 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec }, 1)
					end },
					{ 3.05, function()
						S.warn(P, 3.8, 0.65, c)
						S.say(B + UP * 10, "ORA PER BENE!", cO, 0.5)
						S.anim(0.5, function(a)
							st.tilt = -0.6 * S.ease.out(a)
						end)
					end },
					{ 3.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local t0 = st.tilt
						S.anim(0.14, function(x)
							st.tilt = t0 + (1.4 - t0) * x * x
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "BECCATA STAMPATA!", c = cO, size = 1.3 })
							S.show("props", P + UP * 2, { mode = "cube", c = cW, c2 = cO, n = 10, size = 0.5 })
							S.fx("poof", { c = cW, pos = P + UP, r = 3.8 })
							S.hit(u, P, 3.8, 9 * k, { knock = 28, up = 12, stun = 0.4, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.95, function()
						st.h = -1
						for i = 1, #bird do
							S.fade(bird[i].p, 0.3)
						end
						S.fade(nozzle, 0.3)
					end },
				})
			end, "stampante_3d")
		end,
	}
end
