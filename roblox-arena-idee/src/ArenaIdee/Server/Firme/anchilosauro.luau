-- ANCHILOSAURO (stella E, scudo): la corazza davanti resta. In piu' un piccolo anchilosauro ti fa da
-- guardia del corpo: ti trotterella accanto e, appena un nemico si avvicina (anche alle tue spalle),
-- corre a mettersi fra te e lui, gli gira la schiena e alza la coda a mazza che dondola per caricarsi
-- (cerchio d'avviso sul punto, 0,7 s). Poi la mazza cala: "TUNK!" e chi c'e' sotto resta stordito,
-- con le stelline. Lo fa al massimo due volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OLIVE = Color3.fromRGB(120, 125, 60)
	local DUST = Color3.fromRGB(190, 170, 120)

	local function guard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or OLIVE)
		local time = math.clamp((item.p and item.p.time) or 6, 4, 7)
		local dino = S.prop("dino", "ankylo", { c, item.colors[2] or Color3.fromRGB(110, 80, 50), Color3.fromRGB(80, 70, 50) }, 3)
		S.remove(dino, time + 0.5)
		S.say(dino, "GRUNF!", DUST, 0.8)
		local pos = S.ground(G.pos(u) + S.dir(u, ps.aim) * 4)
		local face = S.dir(u, ps.aim)
		local busy, swings, nextAt = false, 0, 0.3
		S.loop(function(dt, t)
			if not (u.alive and u.root and dino.Parent) or t > time then
				if dino.Parent then
					S.fade(dino, 0.4)
				end
				return false
			end
			if not busy then
				-- trotterella accanto a te
				local want = S.ground(G.pos(u) + S.dir(u, ps.aim) * 4 + Vector3.new(-face.Z, 0, face.X) * 2)
				pos = pos:Lerp(want, math.min(1, dt * 6))
				face = S.dir(u, ps.aim)
				S.place(dino, S.face(pos + UP * math.abs(math.sin(t * 10)) * 0.2, face))
				local e = S.enemy(u, 14)
				if e and swings < 2 and t >= nextAt then
					busy = true
					swings = swings + 1
					local ep = S.ground(G.pos(e))
					local toE = G.flatDir(G.pos(u), ep)
					local d = Vector3.new(ep.X - G.pos(u).X, 0, ep.Z - G.pos(u).Z).Magnitude
					local stand = S.ground(G.pos(u) + toE * math.max(2, d - 6))
					local lock = S.ground(stand + toE * math.min(5, d))
					-- si mette fra te e lui, di schiena, e carica la coda
					S.warn(lock, 4.5, 0.7, c)
					S.say(dino, "...!", DUST, 0.6)
					local from = pos
					S.anim(0.7, function(a)
						if dino.Parent then
							pos = from:Lerp(stand, S.ease.out(math.min(1, a * 2)))
							local wob = math.sin(a * 25) * 0.25 * a
							S.place(dino, S.face(pos, -toE) * CFrame.Angles(0, wob, 0))
						end
					end, function()
						if not (dino.Parent and u.alive) then
							busy = false
							return
						end
						S.pose(dino, "Tail", CFrame.Angles(math.rad(-15), 0, 0), 0.08)
						S.fx("thud", { pos = lock, r = 4 })
						S.shake(lock, 1)
						S.show("label", lock + UP * 4, { tx = "TUNK!", c = DUST, size = 1.3 })
						local _, list = S.hit(u, lock, 4.5, 8 * k, { knock = 45, stun = 1.2, fx = item.fx, bag = bag })
						for i = 1, #list do
							S.show("glyphs", list[i].u, { tx = "*", c = Color3.fromRGB(255, 230, 80), n = 5, mode = "orbit", dur = 1.2 })
						end
						G.after(0.4, function()
							if dino.Parent then
								S.pose(dino, "Tail", CFrame.new(), 0.3)
							end
							busy = false
							nextAt = t + 2.2
						end, "coda giu'")
					end)
					S.pose(dino, "Tail", CFrame.Angles(math.rad(55), 0, 0), 0.6)
				end
			end
			return true
		end, time + 0.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			guard(ps, item)
		end,
	}
end
