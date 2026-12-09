-- CARTUCCIA D'INCHIOSTRO (stella P, bomb): lo splash blu che acceca e impasta resta. In piu' accanto al
-- nemico si stende un foglio bianco e ci cade sopra una goccia gigante: "PLIC!". Il foglio si piega a meta'
-- come un libro, "SCIAC!", e quando si riapre la macchia e' diventata SIMMETRICA: "COSA VEDI?"... "UNA
-- FARFALLA!". La farfalla d'inchiostro si stacca dal foglio, sbatte le ali e plana sul nemico (il cerchio
-- e' l'avviso): "SPLOTCH!", e lui resta blu, lento e appiccicato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 245)
	-- ali: { lato, avanti, grandezza }
	local WINGS = { { 1, -0.5, 2.6 }, { -1, -0.5, 2.6 }, { 1, 1, 1.8 }, { -1, 1, 1.8 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or Color3.fromRGB(25, 35, 110)
			local c = G.fxColor(item.fx, cI)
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
				local L = 3.7
				local M = P - side * 6 - d * 2 + UP * 0.1
				-- il foglio: due meta' incernierate sulla riga in mezzo (lungo d)
				local hinge = CFrame.lookAt(M, M + d)
				local half = {}
				for i = 1, 2 do
					half[i] = S.part({ size = Vector3.new(3, 0.1, 5), color = PAPER, mat = "Fabric", life = L })
				end
				local drop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.4), color = cI, life = L })
				local blot = S.part({ shape = "Cylinder", size = Vector3.new(0.05, 0.1, 0.1), color = cI, life = L })
				local wings = {}
				for i = 1, 4 do
					wings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.08, WINGS[i][3], WINGS[i][3]), color = (i <= 2) and cI or (item.colors[2] or cI), transp = 1, life = L })
				end
				local body = S.part({ size = Vector3.new(0.4, 0.4, 2.4), color = cI, transp = 1, life = L })
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				local st = { fold = 0, blot = 0, fly = nil, flap = 0, fd = d }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					half[1].CFrame = hinge * CFrame.new(1.5, 0, 0)
					half[2].CFrame = hinge * CFrame.Angles(0, 0, -st.fold * math.pi) * CFrame.new(-1.5, 0, 0)
					local bs = 2.6 * st.blot + 0.1
					blot.Size = Vector3.new(0.05, bs, bs)
					blot.CFrame = hinge * CFrame.new(1.3, 0.08, 0) * flat
					local bcf = st.fly or (hinge * CFrame.new(0, 0.12, 0))
					local fl = st.fly and math.sin(t * 16) * 0.9 or 0
					body.CFrame = bcf
					for i = 1, 4 do
						local wg = WINGS[i]
						local a = wg[1] * fl
						wings[i].CFrame = bcf * CFrame.Angles(0, 0, a) * CFrame.new(wg[1] * wg[3] * 0.5, 0, wg[2]) * flat
					end
					return S.alive(rec)
				end, L)
				-- la goccia cade sulla meta' destra
				local D0 = hinge * CFrame.new(1.3, 9, 0)
				S.anim(0.3, function(a)
					drop.CFrame = CFrame.new(D0.Position - UP * (8.8 * a * a))
				end, function()
					drop.Transparency = 1
					S.show("label", M + UP * 4, { tx = "PLIC!", c = cI, size = 0.9 })
					S.anim(0.15, function(a)
						st.blot = a
					end)
				end)
				S.seq({
					{ 0.55, function()
						S.anim(0.25, function(a)
							st.fold = S.ease.inOut(a)
						end, function()
							S.show("label", M + UP * 4, { tx = "SCIAC!", c = cI, size = 1 })
						end)
					end },
					{ 0.95, function()
						S.anim(0.25, function(a)
							st.fold = 1 - S.ease.inOut(a)
						end, function()
							blot.Transparency = 1
							body.Transparency = 0
							for i = 1, 4 do
								wings[i].Transparency = 0
							end
							S.say(M + UP * 4, "COSA VEDI?", cI, 0.6)
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground((e and e.alive) and G.pos(e) or P)
						S.say(M + UP * 5, "UNA FARFALLA!", cI, 0.7)
						S.warn(T, 3.4, 0.85, c)
						local from = M + UP * 0.2
						local to = T + UP * 1.2
						local fd = G.flatDir(from, to)
						if fd.Magnitude < 0.1 then
							fd = d
						end
						S.anim(0.85, function(a)
							local p = from:Lerp(to, a) + UP * (7 * 4 * a * (1 - a))
							st.fly = CFrame.lookAt(p, p + fd) * CFrame.Angles(0.3 * (1 - a) - 0.4 * a, 0, 0)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 5, { tx = "SPLOTCH!", c = cI, size = 1.3 })
							S.show("smoke", T + UP, { c = cI, n = 6 })
							S.fx("pop", { c = cI, pos = T + UP, r = 3.4 })
							local _, list = S.hit(u, T, 3.4, 9 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "sticky", 1.5)
							end
							S.fade(body, 0.2)
							for i = 1, 4 do
								S.fade(wings[i], 0.2)
							end
						end)
					end },
					{ 2.8, function()
						S.fade(half[1], 0.4)
						S.fade(half[2], 0.4)
					end },
				})
			end, "cartuccia_inchiostro")
		end,
	}
end
