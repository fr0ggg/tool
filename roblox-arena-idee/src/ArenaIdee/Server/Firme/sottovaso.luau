-- SOTTOVASO (stella Q, throw): il sottovaso lanciato come un frisbee resta. In piu' un secondo sottovaso
-- atterra a terra e ci salta sopra una PIANTINA nel suo vaso: lo usa come uno skateboard! "SI VA!", fa lo
-- slalom attorno al nemico (il cerchio e' l'avviso) e passandogli accanto gli molla due schiaffoni di
-- foglie, "SCIAF! SCIAF!". Poi una gran sgommata proprio davanti a lui: "FRENATA!", e l'acqua del sottovaso
-- del sottovaso gli schizza tutta addosso, lasciandolo nel pantano che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(195, 105, 65)
	local DARKCLAY = Color3.fromRGB(145, 75, 45)
	local POND = Color3.fromRGB(110, 150, 90)
	local LEAF = Color3.fromRGB(70, 175, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CLAY
			local cD = item.colors[2] or DARKCLAY
			local c = G.fxColor(item.fx, POND)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local board = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3, 3), color = cD, mat = "Slate", life = L })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.5, 2.5), color = POND, transp = 0.2, life = L })
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.5, 1.5), color = cC, mat = "Slate", life = L })
				local stem = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = Color3.fromRGB(60, 130, 50), life = L })
				local leaves = {}
				for i = 1, 3 do
					leaves[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.3, 0.9), color = LEAF, mat = "Grass", life = L })
				end
				-- st.a = avanzamento sul percorso, slap = schiaffo di foglie (0..1), lean = inclinazione
				local th0 = math.atan2(-d.Z, -d.X)
				local st = { a = 0, slap = 0, lean = 0, pos = G.pos(u) + d * 3, look = d }
				local function path(a)
					local th = th0 + a * math.pi * 2.25
					local r = 9 - 5 * math.min(1, a * 1.6)
					return P + Vector3.new(math.cos(th), 0, math.sin(th)) * r
				end
				S.loop(function(dt, t)
					if not board.Parent then
						return false
					end
					local base = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(0, 0, st.lean)
					board.CFrame = base * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
					water.CFrame = base * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					pot.CFrame = base * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
					stem.CFrame = base * CFrame.new(0, 2.8, 0)
					for i = 1, 3 do
						local a = i * math.pi * 2 / 3 + math.sin(t * 8) * 0.15 + st.slap * 6
						leaves[i].CFrame = base * CFrame.new(0, 3.2 + i * 0.25, 0) * CFrame.Angles(0, a, 0.3 - st.slap * 0.5) * CFrame.new(0.9 + st.slap * 0.8, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(st.pos + UP * 5, "SI VA!", LEAF, 0.6)
				S.warn(P, 4.4, 1.0, c)
				local start = st.pos
				S.anim(1.7, function(a)
					local q = path(a)
					if a < 0.2 then
						q = start:Lerp(path(0.2), a / 0.2)
					end
					local dv = q - st.pos
					if Vector3.new(dv.X, 0, dv.Z).Magnitude > 0.05 then
						st.look = Vector3.new(dv.X, 0, dv.Z).Unit
					end
					st.pos = q
					st.lean = -0.35 * math.min(1, a * 3)
				end)
				local function slap(txt, dmg)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.25, function(a)
						st.slap = math.sin(a * math.pi)
					end)
					S.show("label", P + UP * 5, { tx = txt, c = LEAF, size = 1 })
					S.show("props", P + UP * 2, { mode = "wedge", c = LEAF, n = 5, size = 0.35 })
					S.hit(u, P, 4.4, dmg, { knock = 6, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 1.0, function()
						slap("SCIAF!", 4 * k)
						S.warn(P, 4.4, 0.6, c)
					end },
					{ 1.6, function()
						slap("SCIAF!", 4 * k)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- sgommata: si mette di traverso davanti al nemico
						S.warn(P, 4.6, 0.6, cC)
						local from = st.pos
						local stop = P - d * 2.5
						S.anim(0.5, function(a)
							st.pos = from:Lerp(stop, S.ease.out(a))
							st.lean = 0.5 * math.sin(a * math.pi)
							local lv = Vector3.new(-d.Z, 0, d.X) * a + st.look * (1 - a)
							if lv.Magnitude > 0.05 then
								st.look = lv.Unit
							end
						end)
						S.say(from + UP * 5, "FRENATA!", cC, 0.6)
						S.show("smoke", stop, { c = cD, n = 4 })
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLASH!", c = POND, size = 1.3 })
						S.show("props", P + UP * 2, { mode = "ball", c = POND, n = 12, size = 0.35 })
						S.fx("cone", { c = POND, dir = d, from = P - d * 2.5 + UP, range = 7 })
						S.hit(u, P, 4.6, 7 * k, { knock = 14, slow = 2, fx = item.fx, bag = rec })
						water.Transparency = 1
						local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 7, 7), color = POND, transp = 0.3, life = 1.3,
							cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
						G.after(0.9, function()
							S.fade(puddle, 0.4)
						end, "sottovaso pantano")
					end },
					{ 2.9, function()
						S.fade(board, 0.3)
						S.fade(pot, 0.3)
						S.fade(stem, 0.3)
						for i = 1, 3 do
							S.fade(leaves[i], 0.3)
						end
					end },
				})
			end, "sottovaso")
		end,
	}
end
