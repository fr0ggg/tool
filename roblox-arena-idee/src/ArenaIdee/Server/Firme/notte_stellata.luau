-- NOTTE STELLATA (stella P, strike): la pioggerella di stelle sulla zona dei nemici resta. In piu' sopra il
-- nemico compare un pezzo di SOFFITTO DELLA CAMERETTA, blu scuro, con attaccate le stelline adesive che si
-- illuminano al buio: "LUCE SPENTA!" e una dopo l'altra si accendono, "OOOH...". Ma la colla e' vecchia:
-- "SI SCOLLANO!". Le stelline cadono ondeggiando come foglie (ognuna col suo cerchio) e lo punzecchiano,
-- poi si stacca anche la piu' grande e gli si spiaccica addosso: "SCOLLATA!", e lui resta appiccicato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(30, 40, 90)
	local DULL = Color3.fromRGB(200, 210, 170)
	local GLOW = Color3.fromRGB(190, 255, 150)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GLOW
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local C = P + UP * 12
				local ceil = S.part({ size = Vector3.new(10, 0.5, 10), cf = CFrame.lookAt(C, C + d), color = item.colors[2] or NIGHT, life = L })
				-- 4 stelline piccole attorno e una grande al centro; ogni stella = due quadrati girati
				local spots = { -side * 3 - d * 2.5, side * 3 - d * 1.5, -side * 2 + d * 3, side * 2.5 + d * 2.5, Vector3.new() }
				local land = { -side * 1.5, side * 1.5, -d * 1.2 + side * 0.4, d * 1.2 - side * 0.4, Vector3.new() }
				local stars = {}
				for i = 1, 5 do
					local s = (i == 5) and 3.2 or 1.6
					local a = S.part({ size = Vector3.new(s, 0.12, s), color = DULL, life = L })
					local b = S.part({ size = Vector3.new(s, 0.12, s), color = DULL, life = L })
					stars[i] = { a = a, b = b, p = C + spots[i] - UP * 0.35, rot = 0 }
				end
				local function put(i)
					local sr = stars[i]
					local cf = CFrame.new(sr.p) * CFrame.Angles(math.sin(sr.rot) * 0.5, sr.rot, 0)
					sr.a.CFrame = cf
					sr.b.CFrame = cf * CFrame.Angles(0, math.pi / 4, 0)
				end
				for i = 1, 5 do
					put(i)
				end
				S.show("label", C + UP * 3, { tx = "LUCE SPENTA!", c = cG, size = 0.9 })
				for i = 1, 5 do
					G.after(0.1 + i * 0.1, function()
						stars[i].a.Color = cG
						stars[i].b.Color = cG
						stars[i].a.Material = Enum.Material.Neon
						stars[i].b.Material = Enum.Material.Neon
					end, "notte accende")
				end
				S.say(C + UP * 2, "OOOH...", cG, 0.5)
				-- caduta a foglia: ondeggia di lato mentre scende, poi il colpo
				local function drop(i, at, time, dmg, r, opts)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local sr = stars[i]
						local from = sr.p
						-- ogni stellina mira il nemico quando si accende il suo cerchio (poi resta ferma)
						local e2 = S.enemy(u, 30)
						local at2 = e2 and S.ground(G.pos(e2)) or P
						if (at2 - P).Magnitude > 14 then
							at2 = P
						end
						local to = at2 + land[i] * 0.5 + UP * 0.3
						S.warn(to, r, time, c)
						S.anim(time, function(a)
							sr.p = from:Lerp(to, a * a) + side * math.sin(a * 9) * 1.2 * (1 - a)
							sr.rot = a * 6
							put(i)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							opts.bag = rec
							opts.fx = item.fx
							local _, list = S.hit(u, to, r, dmg, opts)
							if i == 5 then
								S.show("label", to + UP * 6, { tx = "SCOLLATA!", c = cG, size = 1.4 })
								for j = 1, #list do
									S.status(list[j].u, "glue", 1.5, 1, u)
								end
							else
								S.show("sparkle", to + UP, { c = cG, n = 3 })
							end
							S.fade(sr.a, 0.4)
							S.fade(sr.b, 0.4)
						end)
					end, "notte cade")
				end
				G.after(0.75, function()
					S.show("label", C + UP * 3, { tx = "SI SCOLLANO!", c = DULL, size = 1 })
				end, "notte scolla")
				for i = 1, 4 do
					drop(i, 0.8 + (i - 1) * 0.22, 0.6, 3 * k, 2.6, { knock = 2 })
				end
				drop(5, 1.75, 0.75, 8 * k, 3.6, { knock = 6, up = 4 })
				G.after(3, function()
					if ceil.Parent then
						S.fade(ceil, 0.35)
					end
				end, "notte fine")
			end, "notte_stellata")
		end,
	}
end
