-- SISMOGRAFO (stella I, colpo dall'alto): l'onda di terremoto normale parte come sempre. In piu' accanto
-- a te compare il sismografo: il suo rotolo di carta si srotola per terra fino al nemico e l'ago ci
-- disegna sopra un ghirigoro. Ogni volta che l'ago fa un picco, li' la terra salta (cerchi = avviso):
-- piccola scossa, scossa media, e l'ultimo picco esce dal foglio: "FUORI SCALA!", sotto i piedi del nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 242, 230)
	local INK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(220, 40, 40)
	local N = 12
	local PEAKS = { [5] = 1, [8] = 2, [12] = 3 }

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
			local c = G.fxColor(item.fx, Color3.fromRGB(200, 140, 70))
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local M = S.ground(G.pos(u) + side * 3 + dir * 2)
			local box = S.model(item, { height = 2.6 })
			S.remove(box, 3.6)
			S.place(box, S.face(M, dir))
			local needle = S.part({ size = Vector3.new(0.15, 0.15, 1.6), color = RED, mat = "Metal", life = 3.6 })
			local paper = S.part({ size = Vector3.new(2.4, 0.06, 0.1), color = PAPER, mat = "Fabric", life = 3.6, transp = 1 })
			S.say(box, "BIP... BIP...", Color3.new(1, 1, 1), 0.8)
			G.after(0.2, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.ground(M + dir * 16)
				local d = G.flatDir(M, P)
				local sd = Vector3.new(-d.Z, 0, d.X)
				local D = math.clamp(Vector3.new(P.X - M.X, 0, P.Z - M.Z).Magnitude, 8, 30)
				P = M + d * D
				local Z = M + UP * 0.08
				local clock = 0
				S.loop(function(dt, t)
					if not (needle.Parent and box.Parent) then
						return false
					end
					clock = clock + dt
					local top = M + UP * (S.height(box) + 0.4)
					needle.CFrame = CFrame.lookAt(top, top + d) * CFrame.Angles(0, math.sin(clock * 40) * (0.2 + 0.4 * math.min(1, t / 1.5)), 0)
					return t < 2.6
				end, 3)
				-- la carta si srotola fino al nemico
				paper.Transparency = 0
				S.anim(0.4, function(a)
					local L = math.max(0.1, D * a)
					if paper.Parent then
						paper.Size = Vector3.new(2.4, 0.06, L)
						paper.CFrame = CFrame.lookAt(Z + d * (L / 2), Z + d * L)
					end
				end)
				-- l'ago disegna il ghirigoro; ai picchi la terra salta
				local prev = Z + UP * 0.05
				for i = 1, N do
					G.after(0.2 + i * 0.08, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						local pk = PEAKS[i]
						local amp = pk and (0.5 + 0.35 * pk) or (0.15 + math.random() * 0.2)
						local sgn = (i % 2 == 0) and 1 or -1
						local q = Z + UP * 0.05 + d * (D * i / N) + sd * (amp * sgn)
						local len = (q - prev).Magnitude
						S.part({ size = Vector3.new(0.14, 0.05, len), color = INK, life = 3.4 - i * 0.08,
							cf = CFrame.lookAt((prev + q) / 2, q) })
						prev = q
						if pk then
							local W = S.ground(M + d * (D * i / N))
							local r = 2.4 + pk * 0.6
							local wt = (pk == 3) and 0.9 or 0.6
							S.warn(W, r, wt, c)
							S.show("ring", W + UP * 0.3, { c = c, r = r, dur = wt })
							G.after(wt, function()
								if not (u.alive and S.alive(rec)) then
									return
								end
								if pk == 3 then
									S.show("label", W + UP * 6, { tx = "FUORI SCALA!", c = RED, size = 1.3 })
									S.fx("uproot", { pos = W, r = r })
									S.shake(W, 2)
									S.hit(u, W, r, 11 * k, { knock = 35, up = 24, fx = item.fx, bag = rec })
									if needle.Parent then
										S.fly(needle, needle.Position, W + UP * 2, 0.5, 6, nil, 3)
										S.fade(needle, 0.7)
									end
								else
									S.show("label", W + UP * 4, { tx = "SCOSSA!", c = c, size = 0.7 + pk * 0.2 })
									S.fx("quake", { pos = W, r = r })
									S.hit(u, W, r, 4 * k, { knock = 15, up = 8, fx = item.fx, bag = rec })
								end
							end, "sismografo scossa")
						end
					end, "sismografo ago")
				end
			end, "sismografo carta")
			G.after(3, function()
				if paper.Parent then
					S.fade(paper, 0.5)
				end
				if box.Parent then
					S.fade(box, 0.5)
				end
			end, "sismografo fine")
		end,
	}
end
