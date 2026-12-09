-- TAVOLO (stella J, build): il tavolo ribaltato per barricarti resta. In piu' sotto i piedi del nemico si
-- stende un TAVOLO PIEGHEVOLE gigante, gia' apparecchiato e piatto come un tappeto (il piano e' l'avviso):
-- "APPARECCHIATO!". Le due meta' del piano scattano su e si chiudono come un libro, "CLAP!", col nemico in
-- mezzo come in un panino; poi il tavolo si riapre di colpo, "SPARECCHIA!", e lo sputa in aria con i piatti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local CLOTH = Color3.fromRGB(240, 240, 230)
	local RED = Color3.fromRGB(210, 50, 50)
	local W, L = 4, 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
			local st = { ang = 0, halves = {} }
			local function placeAll()
				for i = 1, #st.halves do
					local h = st.halves[i]
					local s = h.s
					local cf = st.base * CFrame.Angles(0, 0, s * st.ang) * CFrame.new(s * W / 2, 0, 0)
					h.top.CFrame = cf
					h.cloth.CFrame = cf * CFrame.new(0, 0.26, 0)
					if not h.free then
						h.plate.CFrame = cf * CFrame.new(s * 0.4, 0.4, -1.5) * CFrame.Angles(0, 0, math.pi / 2)
					end
					h.cup.CFrame = cf * CFrame.new(-s * 0.6, 0.85, 1.6)
				end
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.P = P
					st.base = S.face(P + UP * 0.25, d)
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						st.halves[i] = {
							s = s,
							top = S.part({ size = Vector3.new(W, 0.4, L), color = cW, mat = "Wood", life = 3.2 }),
							cloth = S.part({ size = Vector3.new(W - 0.2, 0.12, L - 0.4), color = (i == 1) and CLOTH or RED, mat = "Fabric", life = 3.2 }),
							plate = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = CLOTH, life = 3.2 }),
							cup = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.7, 0.7), color = item.colors[2] or Color3.fromRGB(90, 140, 220), life = 3.2 }),
						}
					end
					placeAll()
					S.warn(P, 4.5, 0.85, c)
					S.fx("build", { c = cW, pos = P, r = 4 })
					S.show("label", P + UP * 6, { tx = "APPARECCHIATO!", c = c, size = 1.1 })
					-- il piano trema un poco: sta per chiudersi
					S.loop(function(dt, t)
						if not st.halves[1].top.Parent then
							return false
						end
						if st.mode == nil then
							st.ang = math.sin(t * 40) * 0.04 * math.min(1, t / 0.5)
						end
						placeAll()
						return true
					end, 3)
				end },
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					st.mode = "clap"
					S.anim(0.14, function(a)
						st.ang = (math.pi / 2) * a * a
					end, function()
						if not u.alive then
							return
						end
						S.show("label", st.P + UP * 7, { tx = "CLAP!", c = cW, size = 1.4 })
						S.shake(st.P, 0.7)
						S.hit(u, st.P, 4.2, 9 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
						S.say(st.P + UP * 4, "MMMF!", CLOTH, 0.8)
					end)
				end },
				{ 1.4, function()
					if st.P then
						S.warn(st.P, 4, 0.6, RED)
					end
				end },
				{ 2.05, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.anim(0.2, function(a)
						st.ang = (math.pi / 2) * (1 - S.ease.back(a) * 1.15)
					end)
					S.show("label", st.P + UP * 7, { tx = "SPARECCHIA!", c = c, size = 1.2 })
					S.fx("poof", { c = CLOTH, pos = st.P + UP * 2, r = 3.5 })
					S.hit(u, st.P, 4.2, 6 * k, { knock = 12, up = 32, fx = item.fx, bag = rec })
					-- i piatti volano via
					for i = 1, #st.halves do
						local h = st.halves[i]
						h.free = true
						local p0 = h.plate.Position
						S.fly(h.plate, p0, S.ground(p0 + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))), 0.7, 7, nil, 2)
					end
				end },
				{ 2.75, function()
					for i = 1, #st.halves do
						local h = st.halves[i]
						S.fade(h.top, 0.4)
						S.fade(h.cloth, 0.4)
						S.fade(h.plate, 0.4)
						S.fade(h.cup, 0.4)
					end
				end },
			})
		end,
	}
end
