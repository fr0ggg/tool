-- MASCHERINA PER DORMIRE (stella P, throw): la mascherina che vola sugli occhi e fa fare la nanna parte come
-- sempre. In piu' ne arriva una gigante con due occhioni disegnati, spalancati e ballerini: si piazza davanti
-- al nemico (il cerchio e' l'avviso) e dice "IO NON HO SONNO!"... poi le palpebre disegnate calano piano,
-- "BUONANOTTE...", e lui crolla addormentato. Sopra la sua testa si gonfia la nuvoletta del sogno: sogna un
-- cuscino enorme. "POP!", il sogno si avvera: il cuscino gli piomba addosso, "PUFF!", tra le piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local DREAM = Color3.fromRGB(235, 230, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PINK
			local cN = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, Color3.fromRGB(180, 150, 255))
			local L = 4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local mask = S.part({ size = Vector3.new(4.2, 1.8, 0.4), color = cP, mat = "Fabric", life = L })
				local band = S.part({ size = Vector3.new(5, 0.3, 0.3), color = cN, life = L })
				local eyes, pups, lids = {}, {}, {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.3, 1.3), color = WHITE, life = L })
					pups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.55, 0.55), color = cN, life = L })
					lids[i] = S.part({ size = Vector3.new(1.4, 0.1, 0.16), color = cP, life = L })
				end
				-- la mascherina guarda verso di te (gli occhi disegnati ti fissano)
				local st = { pos = G.pos(u) + UP * 3, lid = 0 }
				S.loop(function(dt, t)
					if not mask.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos - d)
					mask.CFrame = cf
					band.CFrame = cf * CFrame.new(0, 0.2, 0.3)
					for i = 1, 2 do
						local x = (i == 1) and -1 or 1
						local ecf = cf * CFrame.new(x, 0, -0.22)
						eyes[i].CFrame = ecf * CFrame.Angles(0, math.pi / 2, 0)
						local wob = (1 - st.lid) * 0.3
						pups[i].CFrame = ecf * CFrame.new(math.sin(t * 9 + i) * wob, math.cos(t * 7 + i) * wob - st.lid * 0.3, -0.03) * CFrame.Angles(0, math.pi / 2, 0)
						local h = 0.1 + 1.3 * st.lid
						lids[i].Size = Vector3.new(1.4, h, 0.16)
						lids[i].CFrame = ecf * CFrame.new(0, 0.65 - h / 2, -0.06)
					end
					return S.alive(rec)
				end, L)
				local top = P + UP * 4.2
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(top, a) + UP * 3 * math.sin(a * math.pi)
				end)
				S.warn(P, 3.4, 1.1, c)
				S.seq({
					{ 0.55, function()
						S.say(top + UP * 2, "IO NON HO SONNO!", cP, 0.6)
					end },
					{ 0.75, function()
						S.anim(0.4, function(a)
							st.lid = a
						end)
						S.say(top + UP * 2.5, "BUONANOTTE...", c, 0.8)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local _, list = S.hit(u, P, 3.4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "sleep", 1.6)
						end
						S.show("glyphs", P + UP * 5, { tx = "Z_z_Z", c = c, n = 5 })
					end },
					{ 1.3, function()
						if not S.alive(rec) then
							return
						end
						-- la nuvoletta del sogno: tre palline che salgono e la nuvola col cuscino
						for i = 1, 3 do
							S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4) * i, cf = CFrame.new(P + UP * (5.5 + i * 0.9) + d * (i * 0.3)), color = DREAM, transp = 0.2, life = 1.5 })
						end
						local cloud = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(P + UP * 10), color = DREAM, transp = 0.45, life = 1.5 })
						local pillow = S.part({ size = Vector3.new(0.5, 0.3, 0.4), cf = CFrame.new(P + UP * 10), color = WHITE, mat = "Fabric", life = 2.5 })
						S.anim(0.5, function(a)
							local s = S.ease.back(a)
							cloud.Size = Vector3.new(5, 4, 5) * math.max(0.1, s)
							pillow.Size = Vector3.new(2.4, 0.9, 1.6) * math.max(0.1, s)
						end)
						S.say(P + UP * 13, "SOGNA UN CUSCINO...", c, 0.9)
						S.warn(P, 3.8, 1.0, c)
						G.after(1.0, function()
							S.remove(cloud)
							S.show("label", P + UP * 11, { tx = "POP!", c = c, size = 0.9 })
							if not (S.alive(rec) and u.alive) then
								return
							end
							local p0 = P + UP * 10
							S.anim(0.25, function(a)
								pillow.Size = Vector3.new(2.4, 0.9, 1.6) * (1 + a * 1.4)
								pillow.CFrame = CFrame.new(p0:Lerp(P + UP * 1.6, a * a)) * CFrame.Angles(0, a * 2, 0)
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * 6, { tx = "PUFF!", c = cP, size = 1.3 })
								S.show("confetti", P + UP * 2, { c = WHITE, c2 = cP, n = 14 })
								S.hit(u, P, 3.8, 8 * k, { knock = 10, up = 3, fx = item.fx, bag = rec })
								S.fade(pillow, 0.6)
							end)
						end, "mascherina sogno")
					end },
					{ 3.3, function()
						S.fade(mask, 0.4)
						S.fade(band, 0.4)
						for i = 1, 2 do
							S.fade(eyes[i], 0.4)
							S.fade(pups[i], 0.4)
							S.fade(lids[i], 0.4)
						end
					end },
				})
			end, "mascherina_notte")
		end,
	}
end
