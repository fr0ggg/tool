-- ZOCCOLI (stella L, throw): lo zoccolo che rimbalza di testa in testa resta. In piu' ai due lati del nemico
-- spunta un PAIO di zoccoli di legno giganti, in piedi con la punta in su e le suole una davanti all'altra:
-- "TOC... TOC..."! Battono come due mani che applaudono, sempre piu' veloci, con lui in mezzo (il cerchio e'
-- l'avviso), poi un "TOC-TOC-TOC" a raffica e la battuta finale, "TOOOC!", che lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 170, 110)
	local PAINT = Color3.fromRGB(250, 210, 60)
	local DARK = Color3.fromRGB(70, 45, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cW = item.colors[1] or WOOD
			local cP = item.colors[2] or PAINT
			local c = G.fxColor(item.fx, cP)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local clogs = {}
				for i = 1, 2 do
					clogs[i] = {
						s = (i == 1) and 1 or -1,
						body = S.part({ size = Vector3.new(2.6, 1.9, 4.8) * sz, color = cW, mat = "Wood", life = L }),
						toe = S.part({ shape = "Ball", size = Vector3.new(2.7, 2.7, 2.7) * sz, color = cW, mat = "Wood", life = L }),
						hole = S.part({ size = Vector3.new(1.7, 0.3, 2.2) * sz, color = DARK, life = L }),
						band = S.part({ size = Vector3.new(2.7, 2, 0.5) * sz, color = cP, life = L }),
					}
				end
				local st = { gap = 9, y = -6 }
				S.loop(function(dt, t)
					if not clogs[1].body.Parent then
						return false
					end
					for i = 1, 2 do
						local o = clogs[i]
						-- in piedi: lunghezza verso l'alto, suola rivolta al nemico, la parte sopra verso fuori
						local vy = side * o.s
						local vz = -UP
						local vx = vy:Cross(vz)
						local pos = P + side * (o.s * st.gap) + UP * (3.4 * sz + st.y)
						local cf = CFrame.fromMatrix(pos, vx, vy, vz)
						o.body.CFrame = cf * CFrame.new(0, 0.95 * sz, 0)
						o.toe.CFrame = cf * CFrame.new(0, 1.1 * sz, -2.2 * sz)
						o.hole.CFrame = cf * CFrame.new(0, 1.95 * sz, 0.7 * sz)
						o.band.CFrame = cf * CFrame.new(0, 0.95 * sz, -0.9 * sz)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -6 * (1 - S.ease.back(a))
				end)
				S.say(P + UP * 9, "TOC... TOC...", cP, 0.9)
				S.warn(P, 3.5, 2.0, c)
				local function clap(t, dmg, big)
					local g0 = st.gap
					S.anim(t, function(a)
						st.gap = g0 + (1.5 * sz - g0) * a * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P + UP * 3, r = 2 })
						if dmg > 0 then
							S.hit(u, P, 3.5, dmg * k, { knock = big and 26 or 0, up = big and 20 or 0, stun = big and 0.5 or 0.2, fx = item.fx, bag = rec })
						end
						S.anim(0.2, function(a)
							st.gap = 1.5 * sz + ((big and 7 or 5) - 1.5 * sz) * S.ease.out(a)
						end)
					end)
				end
				S.seq({
					{ 0.6, function()
						S.show("label", P + UP * 7, { tx = "TOC!", c = cP, size = 0.9 })
						clap(0.25, 3)
					end },
					{ 1.15, function()
						S.show("label", P + UP * 7.5, { tx = "TOC!", c = cP, size = 1 })
						clap(0.2, 3)
					end },
					{ 1.6, function()
						S.show("label", P + UP * 8, { tx = "TOC-TOC-TOC", c = cP, size = 1.1 })
						S.warn(P, 4.5, 1.0, c)
						clap(0.12, 0)
					end },
					{ 1.95, function()
						clap(0.1, 0)
					end },
					{ 2.3, function()
						clap(0.3, 8, true)
					end },
					{ 2.6, function()
						S.show("label", P + UP * 9, { tx = "TOOOC!", c = cP, size = 1.5 })
						S.shake(P, 0.5)
					end },
					{ 2.85, function()
						for i = 1, 2 do
							for _, p in pairs(clogs[i]) do
								if typeof(p) == "Instance" then
									S.fade(p, 0.3)
								end
							end
						end
					end },
				})
			end, "zoccoli")
		end,
	}
end
