-- GELICIDIO (stella I, strike): ai lati del nemico spuntano due pali della luce con un filo teso proprio
-- sopra la sua testa. Cade la pioggia gelata e il filo si copre di ghiaccio, sempre piu' grosso e
-- pesante: "CRIC... CRIC...", si incurva verso il basso (il cerchio e' l'avviso). Poi "TLAC!": il filo
-- si stacca dai pali e piomba a terra sul nemico, lo congela e lascia una lastra di ghiaccio che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 80, 55)
	local ICE = Color3.fromRGB(190, 230, 255)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.3)
			local HALF, PH = 6, 9
			local st = { sag = 0, ice = 0, drop = 0 }
			local P, side
			local segs, extra = {}, {}
			local function wire()
				for i = 1, N do
					local x0, x1 = (i - 1) / N, i / N
					local function at(x)
						local y = PH - st.sag * 4 * x * (1 - x)
						y = y + (0.3 - y) * st.drop
						return P + side * (HALF * (2 * x - 1)) + UP * y
					end
					local a, b = at(x0), at(x1)
					local s = 0.15 + 0.6 * st.ice
					if segs[i].Parent then
						segs[i].Size = Vector3.new(s, s, (b - a).Magnitude + s)
						segs[i].CFrame = CFrame.lookAt((a + b) / 2, b)
						segs[i].Color = Color3.fromRGB(30, 30, 35):Lerp(c, st.ice)
					end
				end
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = e and S.ground(G.pos(e)) or S.ground(spot or S.front(u, 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					for s = -1, 1, 2 do
						local base = P + side * (HALF * s)
						extra[#extra + 1] = S.part({ shape = "Cylinder", size = Vector3.new(PH + 0.5, 0.6, 0.6), color = WOOD, mat = "Wood", life = 4.2,
							cf = CFrame.new(base + UP * ((PH + 0.5) / 2)) * CFrame.Angles(0, 0, math.pi / 2) })
						extra[#extra + 1] = S.part({ size = Vector3.new(0.4, 0.4, 2.4), color = WOOD, mat = "Wood", life = 4.2, cf = S.face(base + UP * PH, d) })
						S.fx("uproot", { pos = base, r = 1.5 })
					end
					extra[#extra + 1] = S.part({ shape = "Ball", size = Vector3.new(9, 4, 6), color = Color3.fromRGB(150, 160, 175), life = 4, cf = CFrame.new(P + UP * 15) })
					for i = 1, N do
						segs[i] = S.part({ size = Vector3.new(0.15, 0.15, 2), color = Color3.fromRGB(30, 30, 35), mat = "Ice", life = 4 })
					end
					wire()
					S.show("glyphs", P + UP * 13, { tx = "'", c = c, n = 14, mode = "rain", dur = 1.8 })
					S.warn(P, R, 1.8, c)
					S.anim(1.6, function(a)
						st.ice = a
						st.sag = 3.5 * a * a
						wire()
					end)
				end },
				{ 0.7, function()
					if S.alive(rec) and P then
						S.say(P + UP * (PH + 1.5), "CRIC...", c, 0.4)
					end
				end },
				{ 1.3, function()
					if S.alive(rec) and P then
						S.say(P + UP * (PH + 1.5), "CRIC... CRIC...", c, 0.5)
					end
				end },
				-- TLAC! il filo ghiacciato cade sul nemico
				{ 2.0, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("label", P + UP * (PH + 2), { tx = "TLAC!", c = c, size = 1.2 })
					S.anim(0.25, function(a)
						st.drop = a * a
						wire()
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P + UP, { c = c, n = 12, mode = "wedge", size = 0.5 })
						S.fx("nova", { c = c, pos = P, r = R })
						S.shake(P, 0.7)
						S.hit(u, P, R, 9 * k, { knock = 10, freeze = 0.8, fx = item.fx, bag = rec })
						extra[#extra + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2.2, R * 2.2), color = c, mat = "Ice", transp = 0.3, life = 1.6,
							cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
						S.warn(P, R + 1, 0.6, c)
					end)
				end },
				{ 2.85, function()
					if S.alive(rec) and u.alive and P then
						S.say(P + UP * 3, "SCIVOLA!", c, 0.6)
						S.hit(u, P, R + 1, 2 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec })
					end
				end },
				{ 3.4, function()
					for i = 1, #segs do
						S.fade(segs[i], 0.4)
					end
					for i = 1, #extra do
						if extra[i].Parent then
							S.fade(extra[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
