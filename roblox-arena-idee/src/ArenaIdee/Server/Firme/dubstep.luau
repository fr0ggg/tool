-- DUBSTEP (stella K, strike): sotto i piedi del nemico il pavimento diventa un enorme SUBWOOFER: il bordo
-- di gomma, il cono viola e la cupoletta al centro che brilla (il cerchio e' l'avviso). Il cono pompa
-- "WUB... WUB.. WUB-WUB-WUB", sempre piu' veloce, e a ogni colpo lo fa saltellare. Poi silenzio: il cono
-- sprofonda piano, "...", si carica tutto in basso... e "DROP!": scatta in fuori di colpo e lancia in aria
-- chi c'e' sopra con un'onda di bassi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 60, 230)
	local BLACK = Color3.fromRGB(22, 20, 28)
	local RUBBER = Color3.fromRGB(50, 45, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local cP = item.colors[1] or PURPLE
			local c = G.fxColor(item.fx, cP)
			local R = 4.6 * z
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local life = 3.4
				local rot = CFrame.Angles(0, 0, math.pi / 2)
				local frame = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2 * R + 1.4, 2 * R + 1.4), color = BLACK, mat = "Metal", life = life })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2 * R + 0.4, 2 * R + 0.4), color = RUBBER, mat = "Fabric", life = life })
				local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2 * R - 0.6, 2 * R - 0.6), color = cP, mat = "Fabric", life = life })
				local mid = S.part({ shape = "Cylinder", size = Vector3.new(0.7, R, R), color = BLACK, life = life })
				local cap = S.part({ shape = "Ball", size = Vector3.new(R * 0.55, R * 0.25, R * 0.55), color = c, neon = true, life = life })
				local st = { rise = -1.5, push = 0 }
				S.loop(function(dt, t)
					if not frame.Parent then
						return false
					end
					local base = P + UP * (0.1 + st.rise)
					local p = st.push
					frame.CFrame = CFrame.new(base) * rot
					rim.CFrame = CFrame.new(base + UP * (0.05 + p * 0.4)) * rot
					cone.CFrame = CFrame.new(base + UP * (0.1 + p * 0.75)) * rot
					mid.CFrame = CFrame.new(base + UP * (0.15 + p)) * rot
					cap.CFrame = CFrame.new(base + UP * (0.35 + p))
					return t < life - 0.1
				end, life)
				S.anim(0.3, function(a)
					st.rise = -1.5 * (1 - S.ease.out(a))
				end)
				S.warn(P, R, 2.6, c)
				S.say(P + UP * 5, "ATTESA...", cP, 0.7)
				local function pump(amp, t)
					S.anim(t, function(a)
						st.push = amp * math.sin(a * math.pi)
					end)
				end
				local wubs = { 0.45, 0.8, 1.08, 1.3, 1.48 }
				for i = 1, #wubs do
					G.after(wubs[i], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						pump(0.9, math.max(0.12, 0.3 - i * 0.035))
						S.show("label", P + UP * (4 + i * 0.5) + dir * ((i % 2 == 0) and 1.5 or -1.5), { tx = (i < 3) and "WUB..." or "WUB", c = cP, size = 0.6 + i * 0.1 })
						S.show("ring", P + UP * 0.4, { c = cP, r = R, dur = 0.25 })
						if i > 1 then
							S.hit(u, P, R, 1.5 * k, { knock = 0, up = 7, fx = item.fx, bag = rec })
						end
					end, "dubstep wub")
				end
				S.seq({
					{ 1.7, function()
						if not S.alive(rec) then
							return
						end
						S.say(P + UP * 5, "...", Color3.fromRGB(240, 240, 240), 0.7)
						S.warn(P, R, 0.85, Color3.fromRGB(255, 60, 90))
						S.anim(0.75, function(a)
							st.push = -1.3 * S.ease.inOut(a)
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.push = -1.3 + 4.3 * a
						end, function()
							S.anim(0.45, function(a)
								st.push = 3 * (1 - S.ease.out(a))
							end)
						end)
						S.show("label", P + UP * 8, { tx = "DROP!", c = c, size = 1.5 })
						S.fx("nova", { c = c, pos = P + UP, r = R + 2 })
						S.show("flash", P, { c = cP, r = 20 })
						S.shake(P, 0.9)
						S.hit(u, P, R, 9 * k, { knock = 12, up = 30, fx = item.fx, bag = rec })
					end },
					{ 3, function()
						S.fade(frame, 0.35)
						S.fade(rim, 0.35)
						S.fade(cone, 0.35)
						S.fade(mid, 0.35)
						S.fade(cap, 0.35)
					end },
				})
			end, "dubstep")
		end,
	}
end
