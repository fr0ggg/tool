-- ELETTROCINESI (stella K, strike): i tre fulmini che cadono da soli sui nemici restano. In piu' dal tuo
-- dito parte un AGO DI LUCE col suo filo elettrico: corre attorno al nemico e gli cuce intorno un cerchio
-- di punti a zig zag (e' l'avviso). "TIRA IL FILO!": i punti si stringono di colpo come una cucitura,
-- "ZIP-ZAP!", scossa che stordisce, e l'ago torna sulla tua mano con una scintilla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(90, 200, 255)
	local WHITE = Color3.fromRGB(235, 250, 255)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or BLUE)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local needle = S.part({ size = Vector3.new(0.25, 0.25, 1.6), color = WHITE, neon = true, life = 2.6 })
				local thread = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, transp = 0.2, life = 2.6 })
				local stitches = {}
				local function put(pos, look)
					local hand = G.pos(u) + UP * 1.5
					if (look - pos).Magnitude < 0.05 then
						look = pos + UP
					end
					needle.CFrame = CFrame.lookAt(pos, look)
					local L = math.max(0.2, (pos - hand).Magnitude)
					thread.Size = Vector3.new(0.12, 0.12, L)
					thread.CFrame = CFrame.lookAt((hand + pos) / 2, pos + UP * 0.01)
				end
				local function ring(i, r)
					local a = i * math.pi * 2 / N
					local radial = Vector3.new(math.cos(a), 0, math.sin(a))
					local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
					local p = P + radial * r + UP * 0.4
					local zig = (i % 2 == 0) and 0.8 or -0.8
					return CFrame.lookAt(p, p + tan + radial * zig)
				end
				S.say(u.model, "AGO E FILO... DI LUCE!", c, 0.8)
				S.warn(P, R, 1.35, c)
				local from = G.pos(u) + UP * 1.5
				-- l'ago vola dal dito al bordo del cerchio
				S.anim(0.3, function(a)
					local to = P + Vector3.new(R, 0.6, 0)
					put(from:Lerp(to, a), to + UP * 0.1)
				end)
				-- cuce il giro: un punto a zig zag ogni decimo di cerchio
				G.after(0.3, function()
					S.anim(0.8, function(a)
						local ang = a * math.pi * 2
						local pos = P + Vector3.new(math.cos(ang) * R, 0.6, math.sin(ang) * R)
						put(pos, pos + Vector3.new(-math.sin(ang), 0, math.cos(ang)))
						local want = math.floor(a * N)
						while #stitches < want do
							local i = #stitches + 1
							stitches[i] = S.part({ size = Vector3.new(0.18, 0.18, 2 * math.pi * R / N * 1.15), color = c, neon = true, life = 2.4, cf = ring(i, R) })
						end
					end)
				end, "elettrocinesi")
				S.seq({
					{ 1.15, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TIRA IL FILO!", c = WHITE, size = 1 })
						S.show("sparkle", P + UP, { c = c, n = 10 })
						S.anim(0.4, function(a)
							for i = 1, #stitches do
								if stitches[i].Parent then
									stitches[i].CFrame = ring(i, R * (1 - 0.8 * S.ease.inOut(a)))
								end
							end
							put(P + UP * (0.6 + 6 * a), P + UP * 8)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "ZIP-ZAP!", c = c, size = 1.4 })
						S.fx("bolt", { big = true, c = c, from = P + UP * 22, to = P })
						S.show("ring", P + UP * 0.3, { c = c, r = R, dur = 0.4 })
						S.hit(u, P, R, 11 * k, { knock = 12, up = 8, stun = 0.8, fx = item.fx, bag = rec })
						for i = 1, #stitches do
							S.fade(stitches[i], 0.3)
						end
						local top = P + UP * 6.6
						S.anim(0.4, function(a)
							local hand = G.pos(u) + UP * 1.5
							put(top:Lerp(hand, S.ease.out(a)), hand)
						end, function()
							S.remove(needle)
							S.remove(thread)
							S.show("sparkle", u.model, { c = WHITE, n = 6 })
						end)
					end },
				})
			end, "elettrocinesi")
		end,
	}
end
