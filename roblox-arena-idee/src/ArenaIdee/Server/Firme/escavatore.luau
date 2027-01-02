-- ESCAVATORE (stella E): accanto a te sbuca la cabina gialla dell'escavatore ("BRUM BRUM!") e il
-- braccio si alza sopra il nemico: a terra c'e' l'ombra della benna che lo segue un attimo e poi si
-- ferma (l'avviso). La benna cala di colpo e SCAVA ("SCRUNCH!"): resta una buca, e chi era li' viene
-- tirato su insieme alla terra, dondola dentro la benna e poi viene ROVESCIATO lontano ("OPLA'!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(245, 195, 30)
	local DARK = Color3.fromRGB(45, 45, 50)
	local DIRT = Color3.fromRGB(110, 80, 50)

	local function stretch(part, a, b, w)
		local len = math.max(0.2, (b - a).Magnitude)
		part.Size = Vector3.new(w, w, len)
		part.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or YELLOW
			local fxc = G.fxColor(item.fx, Color3.fromRGB(255, 120, 40))
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 4.5 * sz
			local d0 = S.dir(u, rec.ps.aim)
			local side = Vector3.new(-d0.Z, 0, d0.X)
			local base = S.ground(G.pos(u) + side * 5)
			local L = 5.5
			-- cabina, cingoli e braccio
			local cab = S.part({ size = Vector3.new(4, 3, 4) * sz, cf = S.face(base + UP * 2.5 * sz, d0), color = c, life = L })
			local glass = S.part({ size = Vector3.new(2.6, 1.3, 0.2) * sz, cf = cab.CFrame * CFrame.new(0, 0.5 * sz, -2 * sz), color = DARK, transp = 0.2, life = L })
			local tracks = {}
			for i = 1, 2 do
				tracks[i] = S.part({ size = Vector3.new(1.2, 1.2, 5) * sz, cf = S.face(base + UP * 0.6 + side * (i == 1 and 1.9 or -1.9) * sz, d0), color = DARK, life = L })
			end
			local boom = S.part({ size = Vector3.new(1, 1, 1), color = c, life = L })
			local stick = S.part({ size = Vector3.new(1, 1, 1), color = c, life = L })
			local bucket = S.part({ size = Vector3.new(2.6, 2, 2) * sz, color = DARK, mat = "Metal", life = L })
			local load = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.4, 2.2) * sz, color = DIRT, mat = "Ground", transp = 1, life = L })
			local pivot = base + UP * 4 * sz
			local bpos = pivot + d0 * 3 + UP * 2
			local tilt = 0
			local function draw()
				local elbow = pivot:Lerp(bpos, 0.5) + UP * 6 * sz
				stretch(boom, pivot, elbow, 1.2 * sz)
				stretch(stick, elbow, bpos + UP * 1.2, 0.9 * sz)
				local flat = G.flatDir(pivot, bpos)
				bucket.CFrame = S.face(bpos, flat) * CFrame.Angles(tilt, 0, 0)
				load.CFrame = bucket.CFrame * CFrame.new(0, 0.9 * sz, 0)
			end
			draw()
			S.say(cab, "BRUM BRUM!", c, 0.7)
			S.shake(base, 0.6)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				-- il braccio va sopra il bersaglio, l'ombra della benna a terra: avviso 0,8 s
				local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), cf = CFrame.new(at + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, transp = 0.45, life = 1 })
				S.warn(at, R, 0.8, fxc)
				local from = bpos
				S.anim(0.8, function(a)
					bpos = from:Lerp(at + UP * 10, S.ease.inOut(a))
					tilt = -0.6 * a
					draw()
				end, function()
					S.remove(shadow)
					-- giu' di colpo: scava
					S.anim(0.15, function(a)
						bpos = (at + UP * 10):Lerp(at + UP * 1, a)
						draw()
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 5, { tx = "SCRUNCH!", c = c, size = 1.3 })
						S.fx("pit", { pos = at, r = R })
						S.shake(at, 1.2)
						local _, list = S.hit(u, at, R, 9 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
						local grab = list[1] and list[1].u
						if grab then
							S.status(grab, "grab", 1.1, 1, u)
							S.show("bubble", grab, { tx = "EHI! GIU'!", c = Color3.new(1, 1, 1) })
						end
						load.Transparency = 0
						-- su con la terra, dondola, poi si rovescia lontano
						local away = G.flatDir(G.pos(u), at)
						local top = at + UP * 9 + away * 2
						S.anim(0.9, function(a)
							bpos = (at + UP * 1):Lerp(top, S.ease.out(a)) + side * math.sin(a * 12) * 0.6
							tilt = -0.6
							draw()
						end, function()
							S.anim(0.3, function(a)
								tilt = -0.6 + 2.6 * a
								draw()
							end, function()
								load.Transparency = 1
								S.fx("drop", { c = DIRT, pos = top + away * 3 })
								S.show("label", top + UP * 2, { tx = "OPLA'!", c = c })
								if grab and grab.alive and S.alive(rec) and u.alive then
									S.hitOne(u, grab, 8 * k, { knock = 85, up = 40, fx = item.fx, bag = rec })
								end
								for _, p in ipairs({ cab, glass, tracks[1], tracks[2], boom, stick, bucket }) do
									S.fade(p, 0.6)
								end
							end)
						end)
					end)
				end)
			end, "escavatore")
		end,
	}
end
