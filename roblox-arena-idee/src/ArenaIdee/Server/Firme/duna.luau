-- DUNA (stella K, costruzione): la duna-rampa per saltare spunta come sempre. In piu' attorno al nemico l'aria
-- trema dal caldo e appare un'OASI tremolante: una pozza azzurra con una palmetta. "OASI?"... Ma e' un
-- MIRAGGIO: "PUF!", sparisce in uno sbuffo di sabbia rovente che lo frastorna (cerchio arancio = avviso).
-- E mentre si guarda in giro, dalla duna scende una lingua di sabbia lungo la corsia color ocra che si
-- accende per terra, e lo travolge: "FRANAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 190, 120)
	local OCHRE = Color3.fromRGB(200, 140, 60)
	local POOL = Color3.fromRGB(90, 210, 230)
	local LEAF = Color3.fromRGB(70, 170, 80)
	local TRUNK = Color3.fromRGB(140, 95, 55)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SAND
			local cO = item.colors[2] or OCHRE
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 50))
			local st = { P = nil }
			local mir = {}
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					st.P = P
					mir[1] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), color = POOL, neon = true, transp = 0.5, life = 1.2,
						cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
					local T = P + Vector3.new(1.6, 0, 0.8)
					mir[2] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.4, 0.4), color = TRUNK, transp = 0.4, life = 1.2,
						cf = CFrame.new(T + UP * 2) * CFrame.Angles(0, 0, math.pi / 2 - 0.2) })
					for i = 1, 3 do
						local a = i * 2.1
						mir[2 + i] = S.part({ size = Vector3.new(2.4, 0.12, 0.7), color = LEAF, transp = 0.4, life = 1.2,
							cf = CFrame.new(T + UP * 4 + Vector3.new(math.cos(a), 0, math.sin(a)) * 1) * CFrame.Angles(0, -a, -0.35) })
					end
					local base = {}
					for i = 1, #mir do
						base[i] = mir[i].CFrame
					end
					-- l'aria che trema: tutto ondeggia e sfarfalla
					S.anim(0.75, function(a)
						for i = 1, #mir do
							if mir[i].Parent then
								mir[i].CFrame = base[i] + Vector3.new(math.sin(a * 40 + i) * 0.25, 0, 0)
								mir[i].Transparency = 0.35 + 0.3 * math.abs(math.sin(a * 25))
							end
						end
					end)
					S.say(P + UP * 7, "OASI?", POOL, 0.7)
					S.warn(P, 3.5, 0.75, c)
				end },
				{ 0.95, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					for i = 1, #mir do
						S.remove(mir[i])
					end
					S.show("label", st.P + UP * 6, { tx = "MIRAGGIO!", c = c, size = 1.1 })
					S.fx("poof", { c = cS, pos = st.P + UP, r = 3.5 })
					S.show("glyphs", st.P + UP * 4, { tx = "?", c = cS, n = 5, mode = "orbit", dur = 0.8 })
					S.hit(u, st.P, 3.5, 4 * k, { stun = 0.7, burn = 1, fx = item.fx, bag = rec })
				end },
				{ 1.05, function()
					if not (S.alive(rec) and st.P) then
						return
					end
					local P = st.P
					local A = S.ground(spot)
					local d = G.flatDir(A, P)
					if (P - A).Magnitude < 6 or d.Magnitude < 0.5 then
						d = G.flatDir(G.pos(u), P)
						if d.Magnitude < 0.5 then
							d = dir
						end
						A = S.ground(P - d * 10)
					end
					local len = (P - A).Magnitude + 2
					local lane = S.part({ size = Vector3.new(3.4, 0.12, len), color = cO, neon = true, transp = 0.5, life = 1.3,
						cf = S.face((A + P) / 2 + d + UP * 0.1, d) })
					S.say(A + UP * 6, "FRANAAA!", cO, 0.7)
					S.warn(P, 3.4, 0.7, cO)
					G.after(0.7, function()
						S.remove(lane)
						if not (S.alive(rec) and u.alive) then
							return
						end
						local wave = S.part({ shape = "Wedge", size = Vector3.new(4, 2.4, 3), color = cS, mat = "Sand", life = 1 })
						local puff = S.part({ shape = "Ball", size = Vector3.new(3, 2, 3), color = cS, mat = "Sand", transp = 0.3, life = 1 })
						local seen = {}
						local last = A
						S.anim(0.4, function(a)
							local p = A:Lerp(P + d * 1.5, a)
							if wave.Parent then
								wave.CFrame = S.face(p + UP * 1.2, -d)
								puff.CFrame = CFrame.new(p + UP * 1 - d * 1.5)
							end
							S.sweep(u, last, p, 1.7, 3 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
							last = p
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "FRANAAA!", c = cO, size = 1.3 })
							S.fx("quake", { pos = P, r = 4 })
							S.hit(u, P, 3.4, 6 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
							S.fade(wave, 0.4)
							S.fade(puff, 0.4)
						end)
					end, "duna frana")
				end },
			})
		end,
	}
end
