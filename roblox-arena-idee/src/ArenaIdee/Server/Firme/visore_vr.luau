-- VISORE VR (stella G, strike): il colpo che confonde parte come sempre. Poi il visore resta a mezz'aria
-- e proietta sul nemico una GABBIA OLOGRAFICA di spigoli luminosi: "BENVENUTO NEL LIVELLO 1!" e la barra
-- di caricamento si riempie. A caricamento finito dal cielo virtuale piovono dentro la gabbia tre enormi
-- cubi di pixel, uno dopo l'altro: chi e' dentro viene schiacciato e si confonde. Poi "GAME OVER!" e
-- la gabbia si spegne sfarfallando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(60, 200, 255)
	local PIX = { Color3.fromRGB(255, 70, 140), Color3.fromRGB(90, 255, 120), Color3.fromRGB(255, 220, 50) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or CYAN)
			local vr = S.model(item, { height = 1.6 })
			local hover = G.pos(u) + S.dir(u, rec.ps.aim) * 2.5 + UP * 3
			S.place(vr, S.face(hover, S.dir(u, rec.ps.aim)))
			S.remove(vr, 3.4)
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive and vr.Parent) then
						return
					end
					local e = S.enemy(u, 45)
					local P = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
					local H, half = 7, 3.2
					S.place(vr, S.face(hover, G.flatDir(hover, P)))
					S.fx("line", { c = c, from = hover, to = P + UP * H, w = 0.2 })
					S.warn(P, half + 0.3, 1.1, c)
					S.say(vr, "BENVENUTO NEL LIVELLO 1!", c, 1.1)
					S.show("meter", P + UP * (H + 1), { tx = "CARICAMENTO", c = c, dur = 1 })
					-- la gabbia: 4 spigoli in piedi e 4 in cima
					local cage = {}
					for i = 0, 3 do
						local a = i * math.pi / 2 + math.pi / 4
						local o = Vector3.new(math.cos(a), 0, math.sin(a)) * half * 1.414
						cage[#cage + 1] = S.part({ size = Vector3.new(0.18, H, 0.18), cf = CFrame.new(P + o + UP * H / 2), color = c, neon = true, transp = 0.2, life = 2.4 })
						local n = Vector3.new(math.cos(a + math.pi / 4), 0, math.sin(a + math.pi / 4)) * half
						cage[#cage + 1] = S.part({ size = Vector3.new(0.18, 0.18, half * 2), cf = CFrame.lookAt(P + n + UP * H, P + n + UP * H + Vector3.new(-n.Z, 0, n.X)), color = c, neon = true, transp = 0.2, life = 2.4 })
					end
					-- tre cubi di pixel che piovono uno dopo l'altro
					for i = 1, 3 do
						S.seq({ { 1.0 + (i - 1) * 0.22, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.6
							local to = P + off + UP * 1.2
							local cube = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = PIX[i], mat = "Neon", life = 1.6 })
							S.fly(cube, to + UP * 14, to, 0.22, 0, function()
								S.show("props", to, { mode = "cube", c = PIX[i], n = 4, size = 0.4 })
								S.hit(u, P, half + 0.4, 5 * k, { knock = 8, fx = item.fx, bag = rec })
								if i == 3 then
									local list = S.targets(u.team, P, half + 0.4)
									for j = 1, #list do
										S.status(list[j].u, "confuse", 1.5)
									end
								end
								S.fade(cube, 0.8)
							end)
						end } })
					end
					S.seq({ { 1.8, function()
						S.show("label", P + UP * (H + 1), { tx = "GAME OVER!", c = PIX[1], size = 1.2 })
						S.show("glitch", P + UP * 3, { c = c, n = 8 })
						for j = 1, #cage do
							local p = cage[j]
							S.anim(0.5, function(a)
								if p.Parent then
									p.Transparency = (math.floor(a * 12) % 2 == 0) and 0.9 or 0.2
								end
							end, function()
								S.remove(p)
							end)
						end
					end } })
				end },
				{ 3.0, function()
					if vr.Parent then
						S.fade(vr, 0.3)
					end
				end },
			})
		end,
	}
end
