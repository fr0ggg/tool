-- SACCHETTO DELL'ASPIRAPOLVERE (stella N, bomb): il sacchetto che scoppia in un polverone resta. In piu' un
-- secondo sacchetto, pieno da scoppiare, atterra accanto al nemico e dentro qualcosa si muove e fa bozzi.
-- E' l'UFFICIO OGGETTI SMARRITI: lo strappo si apre e saltano fuori, uno alla volta e dritti sul nemico,
-- "IL TELECOMANDO!", "LA MONETINA!" e infine "IL MATTONCINO!" (quello che fa male ai piedi). "TROVATI!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(160, 155, 150)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local BRICK = Color3.fromRGB(230, 50, 50)
	local REMOTE = Color3.fromRGB(40, 40, 50)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(200, 200, 200)
			local c = G.fxColor(item.fx, DUST)
			local e, B
			local sack = S.part({ shape = "Ball", size = Vector3.new(2.6, 3.2, 2.2), color = cB, mat = "Fabric", life = 4 })
			local knot = S.part({ size = Vector3.new(0.8, 0.6, 0.8), color = item.colors[2] or DUST, mat = "Fabric", life = 4 })
			local bump = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cB, mat = "Fabric", life = 4 })
			local st = { pos = G.pos(u) + UP * 6, wob = 0, open = false }
			S.loop(function(dt, t)
				if not sack.Parent then
					return false
				end
				st.wob = st.wob + dt * 9
				local sq = st.open and 0.2 or math.sin(st.wob) * 0.12
				sack.Size = Vector3.new(2.6 + sq, 3.2 - sq, 2.2 + sq)
				sack.CFrame = CFrame.new(st.pos + UP * 1.6) * CFrame.Angles(0, 0, math.sin(st.wob * 0.5) * 0.15)
				knot.CFrame = sack.CFrame * CFrame.new(0, 1.8, 0)
				bump.CFrame = sack.CFrame * CFrame.new(math.cos(t * 7) * 1.1, math.sin(t * 5) * 0.8, math.sin(t * 7) * 0.8)
				bump.Transparency = st.open and 1 or 0
				return S.alive(rec)
			end, 4)
			-- il sacchetto vola accanto al nemico
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local side = Vector3.new(-dir.Z, 0, dir.X)
				B = S.ground(P + side * 5)
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(B, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					S.fx("thud", { pos = B, r = 2 })
					S.say(sack, "TUMP... TUMP...", cB, 0.6)
				end)
			end, "sacchetto vola")
			-- tre oggetti smarriti, ognuno col suo cerchio
			local things = {
				{ "IL TELECOMANDO!", REMOTE, Vector3.new(0.8, 0.4, 2.4), 4, { knock = 8 } },
				{ "LA MONETINA!", GOLD, Vector3.new(1.4, 0.3, 1.4), 4, { knock = 8 } },
				{ "IL MATTONCINO!", BRICK, Vector3.new(1.6, 1, 1.2), 7, { knock = 12, up = 24, stun = 0.6 } },
			}
			for i = 1, 3 do
				local T, th = nil, things[i]
				G.after(0.7 + (i - 1) * 0.65, function()
					if not (S.alive(rec) and u.alive and B) then
						return
					end
					T = S.ground(e and e.alive and G.pos(e) or (B + dir * 4))
					S.warn(T, 2.6, 0.55, th[2])
					if i == 1 then
						st.open = true
						S.say(sack, "RRRIP!", cB, 0.5)
					end
				end, "sacchetto mira")
				G.after(1.25 + (i - 1) * 0.65, function()
					if not (S.alive(rec) and u.alive and T) then
						return
					end
					local obj = S.part({ size = th[3], color = th[2], mat = (i == 2) and "Metal" or "SmoothPlastic", life = 1.2 })
					S.fly(obj, sack.Position + UP * 1.5, T + UP * 1, 0.18, 3, function()
						S.show("label", T + UP * 5, { tx = th[1], c = th[2], size = (i == 3) and 1.2 or 0.9 })
						S.fx("pop", { c = c, pos = T + UP, r = 2.6 })
						local o = th[5]
						S.hit(u, T, 2.6, th[4] * k, { knock = o.knock, up = o.up, stun = o.stun, fx = item.fx, bag = rec })
						S.fade(obj, 0.6)
					end, 2)
				end, "sacchetto oggetto")
			end
			G.after(3.2, function()
				if not sack.Parent then
					return
				end
				S.say(sack, "TROVATI!", GOLD, 0.6)
				S.show("smoke", sack.Position, { c = DUST, n = 6, r = 2 })
				S.fade(sack, 0.4)
				S.fade(knot, 0.4)
				S.fade(bump, 0.4)
			end, "sacchetto fine")
		end,
	}
end
