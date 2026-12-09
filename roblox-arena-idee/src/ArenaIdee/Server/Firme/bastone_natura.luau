-- BASTONE DEL DRUIDO (stella J, strike): i rovi spinosi spuntano dove miri come sempre. In piu' accanto
-- al nemico cresce un cespuglio enorme che si scuote tutto ("FRUSH FRUSH!") e, tra una pioggia di foglie,
-- si pota da solo in un ELEFANTE DI SIEPE, con orecchie, proboscide e zampe di foglie. L'elefante si
-- impenna e barrisce ("PRUUU!") mentre sotto il nemico si accende il cerchio verde, poi pesta giu' le
-- zampe davanti: "TUMP!", chi e' sotto resta lento. Alla fine si sfalda in un mucchio di foglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(25, 30, 20)
	-- pezzi dell'elefante: { misura, posizione dal perno (zampe dietro, a terra), forma, cilindro in piedi }
	local BODY = {
		{ Vector3.new(3.6, 3.2, 5), Vector3.new(0, 3.3, -2), nil },
		{ Vector3.new(2.8, 2.8, 2.8), Vector3.new(0, 4.4, -5.1), "Ball" },
		{ Vector3.new(0.3, 2.4, 2.4), Vector3.new(-1.6, 4.6, -4.6), "Cylinder" },
		{ Vector3.new(0.3, 2.4, 2.4), Vector3.new(1.6, 4.6, -4.6), "Cylinder" },
		{ Vector3.new(2.6, 1.1, 1.1), Vector3.new(-1.1, 1.3, -0.4), "Cylinder", true },
		{ Vector3.new(2.6, 1.1, 1.1), Vector3.new(1.1, 1.3, -0.4), "Cylinder", true },
		{ Vector3.new(2.6, 1.1, 1.1), Vector3.new(-1.1, 1.3, -3.6), "Cylinder", true },
		{ Vector3.new(2.6, 1.1, 1.1), Vector3.new(1.1, 1.3, -3.6), "Cylinder", true },
	}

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
			local leaf = item.colors[3] or Color3.fromRGB(70, 160, 60)
			local dark = item.colors[2] or Color3.fromRGB(50, 120, 45)
			local c = G.fxColor(item.fx, leaf)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local dE = Vector3.new(-d.Z, 0, d.X)
				local pivot0 = S.face(P - dE * 4, dE)
				local L = 3.6
				local bush = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = dark, mat = "Grass", life = 1.2 })
				local bushAt = (pivot0 * CFrame.new(0, 2.5, -2.5)).Position
				local parts = {}
				for i = 1, #BODY do
					local b = BODY[i]
					parts[i] = S.part({ shape = b[3], size = Vector3.new(0.1, 0.1, 0.1), color = (i % 2 == 0) and dark or leaf, mat = "Grass", life = L, transp = 1 })
				end
				local trunk = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.8, 0.8), color = leaf, mat = "Grass", life = L, transp = 1 })
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = EYE, life = L, transp = 1 }),
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = EYE, life = L, transp = 1 }),
				}
				local st = { grow = 0, pitch = 0, trunk = 0 }
				local function put()
					local pv = pivot0 * CFrame.Angles(st.pitch, 0, 0)
					local g = math.max(0.05, st.grow)
					for i = 1, #BODY do
						local b = BODY[i]
						local cf = pv * CFrame.new(b[2])
						if b[4] then
							cf = cf * CFrame.Angles(0, 0, math.pi / 2)
						end
						parts[i].Size = b[1] * g
						parts[i].CFrame = cf
					end
					trunk.Size = Vector3.new(2.6, 0.8, 0.8) * g
					trunk.CFrame = pv * CFrame.new(0, 4, -6.3) * CFrame.Angles(-0.2 + 2.2 * st.trunk, 0, 0) * CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					eyes[1].CFrame = pv * CFrame.new(-0.75, 4.9, -6.35)
					eyes[2].CFrame = pv * CFrame.new(0.75, 4.9, -6.35)
				end
				put()
				-- il cespuglio cresce e si scuote
				S.anim(0.45, function(a)
					local s = 0.5 + 5.5 * S.ease.back(a)
					bush.Size = Vector3.new(s, s, s)
					bush.CFrame = CFrame.new(bushAt + Vector3.new(math.sin(a * 40) * 0.2, 0, 0))
				end)
				S.say(bushAt + UP * 3, "FRUSH FRUSH!", leaf, 0.7)
				S.seq({
					-- si pota in un elefante
					{ 0.5, function()
						if not S.alive(rec) then
							return
						end
						S.show("props", bushAt, { c = leaf, n = 12, mode = "wedge" })
						S.fade(bush, 0.25)
						for i = 1, #parts do
							parts[i].Transparency = 0
						end
						trunk.Transparency = 0
						eyes[1].Transparency = 0
						eyes[2].Transparency = 0
						S.anim(0.3, function(a)
							st.grow = S.ease.back(a)
							put()
						end)
						S.show("label", bushAt + UP * 5, { tx = "ELEFANTE DI SIEPE!", c = leaf, size = 0.9 })
					end },
					-- si impenna e barrisce: avviso
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.5, function(a)
							st.pitch = 0.45 * S.ease.out(a)
							st.trunk = a
							put()
						end)
						S.say(eyes[1], "PRUUU!", c, 0.8)
						S.warn(P, 3.8, 0.85, c)
					end },
					-- TUMP!
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.pitch = 0.45 * (1 - a) - 0.04 * a
							put()
						end, function()
							S.fx("quake", { pos = P, r = 6 })
							S.show("label", P + UP * 5, { tx = "TUMP!", c = c, size = 1.2 })
							S.show("props", P + UP, { c = leaf, n = 8, mode = "wedge" })
							S.hit(u, P, 3.8, 9 * k, { knock = 18, up = 10, slow = 2, fx = item.fx, bag = rec })
							st.trunk = 0.3
							put()
						end)
					end },
					-- si sfalda in foglie
					{ 2.7, function()
						S.show("smoke", bushAt, { c = leaf, n = 6 })
						for i = 1, #parts do
							S.fade(parts[i], 0.5)
						end
						S.fade(trunk, 0.5)
						S.fade(eyes[1], 0.3)
						S.fade(eyes[2], 0.3)
					end },
				})
			end, "bastone_natura")
		end,
	}
end
