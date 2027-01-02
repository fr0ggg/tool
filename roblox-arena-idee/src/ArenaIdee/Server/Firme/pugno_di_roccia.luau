-- PUGNO DI ROCCIA (stella E): batti il pugno a terra ("TUM!") e una crepa scura corre sul pavimento fino
-- al nemico. Li' il terreno si gonfia (cerchio d'avviso) e spunta un PUGNO di pietra gigante che fa un
-- montante e manda in aria chi c'e' sopra. Poi il pugno si apre, si sbriciola e i sassi ricadono in un
-- anello attorno (secondo avviso): chi ci resta sotto prende una sassata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 120, 110)
	local DARK = Color3.fromRGB(60, 50, 45)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			local k = S.mul(item)
			local cs = item.colors[1] or STONE
			local ce = G.fxColor(item.fx, item.colors[2] or DARK)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			S.say(u.model, "TUM!", cs, 0.6)
			S.fx("thud", { pos = S.ground(G.pos(u)), r = 3 })
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local P = e and S.ground(G.pos(e)) or S.ground(spot)
				local A = S.ground(G.pos(u))
				local R = 4 * sz
				-- avviso fermo: 0,5 s di crepa + 0,4 s di terreno che si gonfia
				S.warn(P, R, 0.9, ce)
				local cracks = {}
				local n = 7
				for i = 1, n do
					G.after((i - 1) * 0.07, function()
						if not S.alive(rec) then
							return
						end
						local a0 = A:Lerp(P, (i - 1) / n)
						local a1 = A:Lerp(P, i / n)
						local jog = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.2
						local m = (a0 + a1) / 2 + jog + UP * 0.05
						local len = (a1 - a0).Magnitude + 0.4
						cracks[i] = S.part({ size = Vector3.new(0.35, 0.12, len), cf = CFrame.lookAt(m, m + (a1 - a0)), color = ce, life = 2 })
					end, "firma")
				end
				G.after(0.55, function()
					if S.alive(rec) then
						S.fx("quake", { pos = P, r = R })
						S.say(P + UP * 2, "BRRR...", cs, 0.4)
					end
				end, "firma")
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- il pugno: palmo, quattro nocche e pollice
					local fist = {}
					local function block(sx, sy, sz2, off)
						local p = S.part({ size = Vector3.new(sx, sy, sz2) * sz, color = cs, mat = "Slate", life = 2.2 })
						fist[#fist + 1] = { p = p, off = off * sz }
					end
					block(3.2, 3.6, 2.6, Vector3.new(0, 0, 0))
					for i = 1, 4 do
						block(0.8, 1.2, 1.4, Vector3.new(-1.2 + (i - 1) * 0.8, 2.2, -0.6))
					end
					block(0.9, 1.6, 0.9, Vector3.new(1.9, 0.6, -0.8))
					block(2.6, 2.4, 2.4, Vector3.new(0, -2.8, 0))
					local face = G.flatDir(A, P)
					local launched = {}
					S.fx("uproot", { pos = P, r = R })
					S.show("label", P + UP * 6, { tx = "MONTANTE!", c = cs })
					local function place(rise, tilt)
						local cf = S.face(P + UP * (rise - 3), face) * CFrame.Angles(tilt, 0, 0)
						for i = 1, #fist do
							if fist[i].p.Parent then
								fist[i].p.CFrame = cf * CFrame.new(fist[i].off)
							end
						end
					end
					S.anim(0.35, function(a)
						place(7 * S.ease.out(a) * sz, -0.6 + 0.9 * a)
					end, function()
						-- si sbriciola: sassi in anello
						S.say(P + UP * 7, "CRACK!", ce, 0.6)
						S.warn(P, R + 3, 0.6, ce)
						for i = 1, #fist do
							local fp = fist[i].p
							if fp.Parent then
								local ang = i * math.pi * 2 / #fist
								local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R + 1.5))
								fp.Size = Vector3.new(1.2, 1.2, 1.2)
								S.fly(fp, fp.Position, to + UP * 0.5, 0.6, 4, function()
									S.fade(fp, 0.4)
								end, 1)
							end
						end
						G.after(0.6, function()
							if S.alive(rec) and u.alive then
								S.fx("thud", { pos = P, r = R + 3 })
								S.hit(u, P, R + 3, 4 * k, { knock = 18, fx = item.fx, bag = rec, skip = launched })
							end
						end, "firma")
					end)
					local _, list = S.hit(u, P, R, 13 * k, { knock = 10, up = 85, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						launched[list[i].u] = true
						S.show("label", list[i].u, { tx = "IN ORBITA!", c = ce })
					end
					S.shake(P, 1.5)
				end, "firma")
			end, "firma")
		end,
	}
end
