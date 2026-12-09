-- STATUA DELL'EROE (stella Q, build): la statua di un eroe inventato, in posa sul piedistallo, ti ricarica
-- come sempre. In piu' accanto al nemico spunta una seconda statua di pietra, e subito tre PICCIONI le si
-- posano sulla testa e sulle braccia: "CRU CRU!". La statua, seccata, trema tutta: "SCIO'!". I piccioni si
-- alzano in volo, girano sopra il nemico e gli piombano addosso a beccate (il cerchio e' l'avviso):
-- "BECK! BECK! BECK!". Poi la statua cambia posa di colpo, si piega in avanti col braccio teso e "TOC!",
-- lo spinge via. Torna immobile nella sua posa e i piccioni se ne vanno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(170, 165, 155)
	local BRONZE = Color3.fromRGB(180, 120, 60)
	local GOLD = Color3.fromRGB(245, 205, 80)
	local GREY = Color3.fromRGB(140, 145, 160)
	local NECK = Color3.fromRGB(90, 160, 140)
	local BEAK = Color3.fromRGB(240, 170, 60)
	-- dove si posano i piccioni sulla statua (testa, spalla sinistra, spalla destra)
	local PERCH = { Vector3.new(0, 5.4, 0), Vector3.new(-1.1, 4.2, 0), Vector3.new(1.1, 4.2, 0) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or STONE
			local cB = item.colors[1] or BRONZE
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P + side * 4.5)
				local ok, m = pcall(S.prop, "structure", "statue", { cS, cB }, 5)
				if not (ok and m) then
					return
				end
				S.remove(m, 4)
				local L = 4
				local plate = S.part({ size = Vector3.new(2.6, 0.5, 2.6), color = cB, mat = "Metal", life = L })
				local st = { pos = B + UP * -5, yaw = 0, lean = 0, shake = 0 }
				local birds = {}
				for i = 1, 3 do
					birds[i] = {
						body = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.7, 1.1), color = GREY, life = L }),
						head = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = NECK, life = L }),
						beak = S.part({ size = Vector3.new(0.15, 0.15, 0.35), color = BEAK, life = L }),
						pos = B + side * 12 + UP * (8 + i),
						face = -side,
						perched = false,
					}
				end
				local function statueCF()
					local look = Vector3.new(P.X, st.pos.Y, P.Z)
					if (look - st.pos).Magnitude < 0.2 then
						look = st.pos - side
					end
					return CFrame.lookAt(st.pos, look) * CFrame.Angles(0, st.yaw, st.shake) * CFrame.Angles(-st.lean, 0, 0)
				end
				S.loop(function(dt, t)
					if not m.Parent then
						return false
					end
					st.shake = math.sin(t * 50) * 0.06 * ((st.shaking and 1) or 0)
					local cf = statueCF()
					S.place(m, cf * CFrame.new(0, 0.5, 0))
					plate.CFrame = cf * CFrame.new(0, 0.25, 0)
					for i = 1, 3 do
						local b = birds[i]
						if b.perched then
							b.pos = (cf * CFrame.new(PERCH[i])).Position
						end
						local f = Vector3.new(b.face.X, 0, b.face.Z)
						if f.Magnitude < 0.1 then
							f = d
						end
						local bob = b.perched and math.abs(math.sin(t * 6 + i)) * 0.15 or math.sin(t * 25 + i) * 0.2
						local bcf = CFrame.lookAt(b.pos, b.pos + f) * CFrame.new(0, bob, 0)
						b.body.CFrame = bcf
						b.head.CFrame = bcf * CFrame.new(0, 0.35, -0.5)
						b.beak.CFrame = bcf * CFrame.new(0, 0.3, -0.85)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.pos = B + UP * (-5 * (1 - S.ease.out(a)))
				end)
				-- i piccioni arrivano e si posano
				for i = 1, 3 do
					local b = birds[i]
					G.after(0.15 + i * 0.1, function()
						if not m.Parent then
							return
						end
						local from = b.pos
						S.anim(0.4, function(a)
							local to = (statueCF() * CFrame.new(PERCH[i])).Position
							b.pos = from:Lerp(to, a) + UP * (2 * math.sin(a * math.pi))
						end, function()
							b.perched = true
							b.face = d
						end)
					end, "statua piccione")
				end
				G.after(0.75, function()
					if m.Parent then
						S.say(B + UP * 7.5, "CRU CRU!", GREY, 0.5)
					end
				end, "statua cru")
				-- "SCIO'!": la statua trema e i piccioni volano sul nemico
				G.after(0.95, function()
					if not (S.alive(rec) and u.alive and m.Parent) then
						return
					end
					st.shaking = true
					S.say(m, "SCIO'!", cS, 0.6)
					S.warn(P, 3.4, 0.85, c)
					for i = 1, 3 do
						local b = birds[i]
						b.perched = false
						local from = b.pos
						local ang = i * 2.1
						S.anim(0.6, function(a)
							local circ = P + Vector3.new(math.cos(ang + a * 5), 0, math.sin(ang + a * 5)) * 2.5 + UP * 6
							b.pos = from:Lerp(circ, math.min(1, a * 2))
							b.face = Vector3.new(-math.sin(ang + a * 5), 0, math.cos(ang + a * 5))
						end)
					end
				end, "statua scio")
				G.after(1.25, function()
					st.shaking = false
				end, "statua ferma")
				-- tre beccate in picchiata
				for i = 1, 3 do
					G.after(1.6 + (i - 1) * 0.18, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local b = birds[i]
						local from = b.pos
						local to = P + UP * 3 + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.6
						S.anim(0.15, function(a)
							b.pos = from:Lerp(to, a)
							b.face = to - from
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (5.5 + i * 0.6), { tx = "BECK!", c = BEAK, size = 0.8 })
							S.show("props", P + UP * 3, { c = GREY, n = 3, mode = "wedge", size = 0.3 })
							S.hit(u, P, 3.4, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							if i == 3 then
								local list = S.targets(u.team, P, 3.4)
								for j = 1, #list do
									S.status(list[j].u, "confuse", 0.8)
								end
							end
							S.anim(0.3, function(a)
								b.pos = to + UP * (5 * a) + side * (2 * a * (i - 2))
							end)
						end)
					end, "statua beccata")
				end
				-- la statua cambia posa di colpo e lo spinge via
				G.after(1.95, function()
					if not (S.alive(rec) and u.alive and m.Parent) then
						return
					end
					S.warn(P, 3.6, 0.65, c)
					S.anim(0.4, function(a)
						st.yaw = -0.5 * a
					end)
				end, "statua carica")
				G.after(2.6, function()
					if not (S.alive(rec) and u.alive and m.Parent) then
						return
					end
					local from = st.pos
					S.anim(0.12, function(a)
						st.yaw = -0.5 * (1 - a)
						st.lean = 0.55 * a
						st.pos = from:Lerp(B:Lerp(P, 0.55), a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TOC!", c = GOLD, size = 1.4 })
						S.fx("pop", { c = cS, pos = P + UP * 3, r = 2 })
						S.hit(u, P, 3.6, 8 * k, { knock = 22, up = 6, stun = 0.4, fx = item.fx, bag = rec })
						local p1 = st.pos
						S.anim(0.35, function(a)
							st.lean = 0.55 * (1 - a)
							st.pos = p1:Lerp(B, a)
						end)
					end)
				end, "statua spinta")
				G.after(3.2, function()
					if not m.Parent then
						return
					end
					for i = 1, 3 do
						local b = birds[i]
						local from = b.pos
						S.anim(0.5, function(a)
							b.pos = from + UP * (8 * a) - side * (10 * a)
							b.face = -side
						end)
					end
					local from = st.pos
					S.anim(0.6, function(a)
						st.pos = from + UP * (-5.5 * a)
					end)
				end, "statua via")
			end, "statua_eroe")
		end,
	}
end
