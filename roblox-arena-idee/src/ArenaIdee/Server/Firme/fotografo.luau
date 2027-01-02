-- FOTOGRAFO (stella F, colpo): accanto al nemico sbuca un fotografo d'assalto con la macchinetta e gli
-- corre attorno a mezzo cerchio scattando da tre lati: prima la lucina rossa lampeggia e sotto il nemico
-- si accende il cerchio, poi "CLIC!" e il flash lo lascia abbagliato. Dopo il terzo scatto urla
-- "IN PRIMA PAGINA!": dal cielo cade una pagina di giornale gigante, piatta come una frittella, proprio
-- sul nemico ("SPLAF!"). Il fotografo scappa via ridendo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 40)
	local FLASH = Color3.fromRGB(255, 255, 240)
	local PAPER = Color3.fromRGB(240, 236, 220)
	local PRINT = Color3.fromRGB(40, 40, 45)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local fc = G.fxColor(item.fx, FLASH)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local C = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local toMe = G.flatDir(C, G.pos(u))
				local a0 = math.atan2(toMe.Z, toMe.X) - math.pi / 2
				local man = S.prop("biped", "human", { cols[1] or Color3.fromRGB(30, 30, 35), Color3.fromRGB(230, 190, 150) }, 4.5)
				local cam = S.prop("gadget", "camera", { cols[1] or PRINT, cols[2] or Color3.fromRGB(190, 190, 200) }, 1.2)
				local lamp = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = RED, neon = true, life = 3.6 })
				S.remove(man, 3.6)
				S.remove(cam, 3.6)
				local ang, rad, run = a0, 8, true
				S.loop(function(dt, t)
					if not (man.Parent and S.alive(rec)) or t > 3.4 then
						S.remove(man)
						S.remove(cam)
						S.remove(lamp)
						return false
					end
					local center = (e and e.alive) and S.ground(G.pos(e)) or C
					if run then
						ang = a0 + math.min(1, t / 1.7) * math.pi
					else
						rad = rad + dt * 30
					end
					local p = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rad)
					local look = G.flatDir(p, center)
					if not run then
						look = -look
					end
					S.place(man, S.face(p + UP * (2.25 + math.abs(math.sin(t * 14)) * 0.3), look))
					S.place(cam, S.face(p + UP * 3.4 + look * 0.9, look))
					lamp.CFrame = CFrame.new(p + UP * 4.1 + look * 0.9)
					lamp.Transparency = (math.floor(t * 8) % 2 == 0) and 0 or 0.8
					return true
				end, 3.6)
				S.say(man, "UN SORRISO!", fc, 0.6)
				-- tre scatti: cerchio sotto il nemico (0,5 s), poi CLIC e flash
				for n = 1, 3 do
					G.after(0.1 + (n - 1) * 0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local at = (e and e.alive) and S.ground(G.pos(e)) or C
						S.warn(at, 3.5, 0.5, RED)
						G.after(0.5, function()
							if not (S.alive(rec) and u.alive and cam.Parent) then
								return
							end
							S.say(cam, "CLIC!", fc, 0.4)
							S.show("beamto", at + UP * 2, { c = fc, from = S.cf(cam).Position })
							S.show("flash", at, { c = fc, r = 6 })
							S.hit(u, at, 3.5, 3 * k, { knock = 5, stun = 0.4, fx = item.fx, bag = rec })
						end, "fotografo clic")
					end, "fotografo mira")
				end
				-- la pagina di giornale dal cielo
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local at = (e and e.alive) and S.ground(G.pos(e)) or C
					local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.5)
					S.warn(at, R, 0.8, PRINT)
					S.say(man, "IN PRIMA PAGINA!", fc, 0.8)
					local page = S.part({ size = Vector3.new(R * 1.6, 0.2, R * 2), color = PAPER, mat = "Fabric", life = 2.2 })
					local rows = {}
					for i = 1, 3 do
						rows[i] = S.part({ size = Vector3.new(R * (i == 1 and 1.3 or 1), 0.05, i == 1 and 1.2 or 0.5), color = PRINT, life = 2.2 })
					end
					S.anim(0.8, function(a)
						local cf = CFrame.new(at + UP * (0.15 + 22 * (1 - a * a))) * CFrame.Angles(0, a * 4, math.sin(a * 9) * 0.3 * (1 - a))
						page.CFrame = cf
						for i = 1, 3 do
							if rows[i].Parent then
								rows[i].CFrame = cf * CFrame.new(0, 0.12, -R * 0.6 + (i - 1) * R * 0.5)
							end
						end
					end, function()
						run = false
						S.say(man, "AH AH!", fc, 0.6)
						S.fade(page, 0.8)
						for i = 1, 3 do
							S.fade(rows[i], 0.8)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 4, { tx = "SPLAF!", c = PRINT, size = 1.4 })
						S.fx("thud", { pos = at, r = R })
						S.hit(u, at, R, 10 * k, { knock = 15, stun = 1, fx = item.fx, bag = rec })
					end)
				end, "fotografo pagina")
			end, "fotografo")
		end,
	}
end
