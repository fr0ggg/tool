-- CREPACCIO (stella K, trappola): la crepa blu nel ghiaccio che congela chi ci cade resta. In piu' una
-- crepa corre a zig-zag dai tuoi piedi fino al nemico, "CRIC... CRAC... CROC!" (il cerchio azzurro
-- avvisa), e attorno a lui spuntano cinque CRISTALLI DI GHIACCIO che lo chiudono come una gabbietta.
-- I cristalli suonano uno dopo l'altro come uno xilofono di vetro, "DING! DONG! DANG!...", sempre piu'
-- luminosi, e al "GRAN FINALE!" scoppiano verso fuori in mille schegge che lo spazzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local DEEP = Color3.fromRGB(30, 90, 200)
	local NC = 6
	local NOTES = { "DING!", "DONG!", "DANG!", "DENG!", "DUNG!" }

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
			local cI = item.colors[1] or ICE
			local c = G.fxColor(item.fx, cI)
			local L = 3.3
			local P, crys = nil, {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					local A = S.ground(G.pos(u) + d * 3)
					S.warn(P, 4, 0.9, c)
					S.say(A + UP * 4, "CRIC... CRAC... CROC!", cI, 0.8)
					-- la crepa a zig-zag, un pezzo alla volta
					local prev = A
					for i = 1, NC do
						local f = i / NC
						local nxt = (i == NC) and P or (A:Lerp(P, f) + side * ((i % 2 == 0) and -1.3 or 1.3))
						local a, b = prev, nxt
						G.after(i * 0.08, function()
							if not S.alive(rec) then
								return
							end
							local len = (b - a).Magnitude
							S.part({ size = Vector3.new(0.35, 0.12, len), color = DEEP, neon = true, life = 2.4,
								cf = CFrame.lookAt((a + b) / 2 + UP * 0.08, b + UP * 0.08) })
						end, "crepaccio crepa")
						prev = nxt
					end
				end },
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					for i = 1, 5 do
						local a = i / 5 * math.pi * 2
						local at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6
						local h = 3 + (i % 3) * 0.8
						local p = S.part({ size = Vector3.new(0.9, 0.1, 0.9), color = cI, mat = "Ice", transp = 0.2, life = L })
						crys[i] = { p = p, at = at, h = h, tilt = CFrame.Angles(math.sin(a) * 0.25, a, math.cos(a) * 0.25) }
						S.anim(0.2, function(t)
							if p.Parent then
								p.Size = Vector3.new(0.9, h * t, 0.9)
								p.CFrame = CFrame.new(at + UP * (h * t / 2)) * crys[i].tilt
							end
						end)
					end
					S.show("label", P + UP * 6, { tx = "CRAAK!", c = DEEP, size = 1.1 })
					S.fx("spikes", { c = cI, pos = P, r = 3 })
					S.warn(P, 6, 1.5, c)
					S.hit(u, P, 4, 4 * k, { knock = 0, stun = 0.6, freeze = 1.2, fx = item.fx, bag = rec })
				end },
				{ 1.6, function()
					for i = 1, 5 do
						G.after((i - 1) * 0.15, function()
							local cr = crys[i]
							if not (S.alive(rec) and u.alive and cr and cr.p.Parent) then
								return
							end
							cr.p.Material = Enum.Material.Neon
							S.say(cr.at + UP * (cr.h + 1), NOTES[i], cI, 0.45)
							S.show("ring", cr.at + UP * 1, { c = cI, r = 2 })
							S.hit(u, P, 3.2, 1 * k, { knock = 0, fx = item.fx, bag = rec })
						end, "crepaccio nota")
					end
				end },
				{ 2.6, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 7, { tx = "GRAN FINALE!", c = cI, size = 1.4 })
					S.show("props", P + UP * 2, { c = cI, n = 12, mode = "wedge", size = 0.5 })
					S.shake(P, 0.8)
					S.hit(u, P, 6, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
					for i = 1, 5 do
						local cr = crys[i]
						if cr and cr.p.Parent then
							local out = (cr.at - P).Unit
							local p0 = cr.p.CFrame
							S.anim(0.35, function(a)
								if cr.p.Parent then
									cr.p.CFrame = p0 + out * 6 * a + UP * 3 * math.sin(a * math.pi)
								end
							end)
							S.fade(cr.p, 0.4)
						end
					end
				end },
			})
		end,
	}
end
