-- DRONE DELLE CONSEGNE (stella S, strike): il pacco che arriva dal cielo dritto in testa resta. In piu' sopra
-- il nemico si accende la barra della SPEDIZIONE con le sue quattro tappe: "ORDINATO" si illumina, "SPEDITO"
-- e arriva il drone a quattro eliche col pacco appeso; "IN CONSEGNA": passa a volo radente lungo la corsia
-- accesa e il pacco penzolante spazza via chi trova. Torna indietro, "DESTINATARIO TROVATO!" (il cerchio e'
-- l'avviso), sgancia: "CONSEGNATO!". E prima di ripartire chiede: "VALUTA LA CONSEGNA!" con cinque stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(190, 140, 85)
	local DARK = Color3.fromRGB(50, 50, 55)
	local TAPE = Color3.fromRGB(235, 210, 140)
	local OK = Color3.fromRGB(70, 230, 120)
	local STEPS = { "ORDINATO", "SPEDITO", "IN CONSEGNA", "CONSEGNATO!" }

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BOX
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, OK)
			local L = 4.4
			local P, d
			local tiles = {}
			local function light(i)
				if tiles[i] then
					tiles[i].Color = c
					tiles[i].Transparency = 0
					S.show("label", tiles[i].Position + UP * 1.5, { tx = STEPS[i], c = c, size = 0.7 })
				end
			end
			local drone = S.part({ size = Vector3.new(2.2, 0.6, 2.2), color = cD, mat = "Metal", transp = 1, life = L })
			local rot = {}
			for i = 1, 4 do
				rot[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.6, 1.6), color = Color3.fromRGB(200, 200, 205), transp = 1, life = L })
			end
			local rope = S.part({ size = Vector3.new(0.08, 2, 0.08), color = TAPE, transp = 1, life = L })
			local box = S.part({ size = Vector3.new(1.6, 1.4, 1.6), color = cB, mat = "Cardboard", transp = 1, life = L })
			local st = { pos = G.pos(u) + UP * 14, spin = 0, hang = true, boxPos = nil }
			S.loop(function(dt)
				if not drone.Parent then
					return false
				end
				st.spin = st.spin + dt * 40
				drone.CFrame = CFrame.new(st.pos)
				for i = 1, 4 do
					local a = i * math.pi / 2 + math.pi / 4
					rot[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a) * 1.4, 0.4, math.sin(a) * 1.4)) * CFrame.Angles(0, st.spin, math.pi / 2)
				end
				if st.hang then
					st.boxPos = st.pos - UP * 2.8
					rope.CFrame = CFrame.new(st.pos - UP * 1.3)
				end
				box.CFrame = CFrame.new(st.boxPos) * CFrame.Angles(0, st.spin * 0.05, 0)
				return true
			end, L)
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local sd = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 4 do
						tiles[i] = S.part({ size = Vector3.new(1.6, 0.6, 0.2), color = Color3.fromRGB(90, 90, 95), neon = true, transp = 0.5, cf = S.face(P + UP * 9 + sd * (i - 2.5) * 1.9, -d), life = L - 0.25 })
					end
					light(1)
				end },
				{ 0.65, function()
					if not P then
						return
					end
					light(2)
					st.pos = P - d * 14 + UP * 9
					for _, p in ipairs({ drone, rot[1], rot[2], rot[3], rot[4], rope, box }) do
						p.Transparency = 0
					end
					S.say(drone, "BZZZ! IN VOLO!", c, 0.6)
				end },
				{ 0.85, function()
					if not P then
						return
					end
					light(3)
					local A, B = P - d * 13, P + d * 7
					S.part({ size = Vector3.new(3, 0.1, (B - A).Magnitude), color = c, neon = true, transp = 0.6, cf = CFrame.lookAt((A + B) / 2 + UP * 0.06, B + UP * 0.06), life = 0.8 })
					S.warn(P, 3, 0.75, c)
					local p0 = st.pos
					S.anim(0.6, function(a)
						st.pos = p0:Lerp(A + UP * 4.6, a)
					end)
				end },
				{ 1.6, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local seen = {}
					local A, B = P - d * 13 + UP * 4.6, P + d * 7 + UP * 4.6
					local last = st.boxPos
					S.anim(0.45, function(a)
						st.pos = A:Lerp(B, a)
						local now = st.pos - UP * 2.8
						S.sweep(u, last, now, 2.6, 4 * k, { knock = 16, up = 6, fx = item.fx, bag = rec }, seen)
						last = now
					end)
					S.show("label", P + UP * 6, { tx = "VOLO RADENTE!", c = cB, size = 0.9 })
				end },
				{ 2.1, function()
					if not P then
						return
					end
					local p0 = st.pos
					S.anim(0.5, function(a)
						st.pos = p0:Lerp(P + UP * 10, S.ease.inOut(a)) + UP * 2 * math.sin(a * math.pi)
					end)
					S.say(drone, "DESTINATARIO TROVATO!", c, 0.7)
					S.warn(P, 3.8, 0.85, cB)
				end },
				{ 2.95, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.hang = false
					rope.Transparency = 1
					local b0 = st.boxPos
					S.anim(0.22, function(a)
						st.boxPos = b0:Lerp(P + UP * 0.7, a * a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						light(4)
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.8, 8 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.5, function()
					if not P then
						return
					end
					S.say(drone, "VALUTA LA CONSEGNA!", c, 0.7)
					S.show("glyphs", st.pos + UP, { tx = "*****", c = Color3.fromRGB(255, 220, 70), n = 5, r = 2, dur = 0.8, mode = "orbit" })
				end },
				{ 4.0, function()
					local p0 = st.pos
					S.anim(0.35, function(a)
						st.pos = p0 + UP * 8 * a
					end)
					for _, p in ipairs({ drone, rot[1], rot[2], rot[3], rot[4], box }) do
						S.fade(p, 0.35)
					end
				end },
			})
		end,
	}
end
