-- SOUVENIR (stella L, throw): il ricordino da due soldi che rimbalza di testa in testa resta. Al primo
-- lancio e poi ogni quattro davanti al nemico atterra una CONCHIGLIONA ricordo: "ACCOSTA L'ORECCHIO...",
-- e si sente "SHHHH..." sempre piu' forte (la striscia azzurra per terra e' l'avviso). Poi dalla conchiglia
-- esce davvero il mare: un'ONDA con la spuma bianca travolge tutto davanti, "SPLAAASH!", e la conchiglia
-- saluta: "SALUTI DAL MARE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 190, 175)
	local SEA = Color3.fromRGB(50, 160, 220)
	local FOAM = Color3.fromRGB(245, 250, 255)

	local function shell(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.shellBusy = G.now() + 3
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, SEA)
		G.after(0.15, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local Q = P - d * 6
			local ok, m = pcall(S.prop, "gem", "conch", { cP, FOAM }, 3)
			local sh = ok and m or S.part({ shape = "Ball", size = Vector3.new(3, 2.4, 3), color = cP })
			S.remove(sh, 2.8)
			S.fly(sh, G.pos(u) + UP * 2, Q + UP * 0.4, 0.4, 6, function()
				S.place(sh, S.face(Q + UP * 0.4, -d))
				S.fx("thud", { pos = Q, r = 2 })
				S.say(sh, "ACCOSTA L'ORECCHIO...", cP, 0.7)
			end, 1)
			S.seq({
				{ 0.4, function()
					S.part({ size = Vector3.new(7, 0.06, 16), color = c, neon = true, transp = 0.55, life = 0.95, cf = S.face(Q + d * 8 + UP * 0.08, d) })
					S.warn(P, 3.5, 0.95, c)
				end },
				{ 0.8, function()
					S.say(Q + UP * 4, "SHHHHH...", c, 0.5)
					S.show("ring", Q + UP * 1.5, { c = c, r = 3, n = 3 })
				end },
				{ 1.35, function()
					if not (u.alive and u.root) then
						return
					end
					local wave = S.part({ shape = "Wedge", size = Vector3.new(7, 0.5, 3), color = c, transp = 0.15, life = 1.2 })
					local foam = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.2, 1.2), color = FOAM, life = 1.2 })
					S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = c, size = 1.4 })
					local seen = {}
					local last = Q
					S.anim(0.6, function(a)
						local pos = Q + d * 16 * a
						local h = 0.5 + 3.5 * math.sin(math.min(1, a * 1.6) * math.pi * 0.5)
						-- la faccia ripida dell'onda guarda avanti, la spuma sta sulla cresta
						wave.Size = Vector3.new(7, h, 3)
						wave.CFrame = S.face(pos + UP * (h / 2), -d)
						foam.CFrame = S.face(pos + UP * h + d * 1.2, d) * CFrame.Angles(0, math.pi / 2, 0)
						if u.alive then
							S.sweep(u, last, pos, 3.2, 9 * k, { knock = 22, up = 6, slow = 1.2, fx = item.fx, bag = w }, seen)
						end
						last = pos
					end, function()
						S.show("smoke", Q + d * 16 + UP, { c = FOAM, n = 6 })
						S.fade(wave, 0.3)
						S.fade(foam, 0.3)
					end)
				end },
				{ 2.1, function()
					if sh.Parent then
						S.say(sh, "SALUTI DAL MARE!", cP, 0.6)
						S.show("sparkle", Q + UP * 2, { c = cP, n = 5 })
						S.fade(sh, 0.5)
					end
				end },
			})
		end, "souvenir")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.shellBusy or 0) then
				return
			end
			shell(ps, item, w)
		end,
	}
end
