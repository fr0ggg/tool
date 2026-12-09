-- FOTONE (stella L, shoot): i raggi che trapassano tutto in fila restano. Al primo colpo e poi ogni quattro il
-- fotone fa vedere quanto e' veloce: in un lampo sfreccia avanti e indietro attraverso il nemico e lascia sei
-- scie a zig zag che restano ferme nell'aria (sono l'avviso). "PRIMA LA LUCE..." e poi un attimo di silenzio.
-- "...POI IL RUMORE!": le scie scoppiano tutte insieme, ZING ZING ZING, e un cronometro segna "0,000001 s".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 250, 200)
	local GOLD = Color3.fromRGB(255, 215, 80)
	local NS = 6

	local function zigzag(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.phBusy = G.now() + 3
		local k = S.mul(item)
		local cL = item.colors[1] or LIGHT
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		G.after(0.15, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 60)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			-- i vertici dello zig zag: a destra e a sinistra del nemico, avanzando lungo la mira
			local pts = {}
			for i = 0, NS do
				local sgn = (i % 2 == 0) and 1 or -1
				pts[i + 1] = P + side * (5 * sgn) + d * (-3 + i) + UP * (1.2 + (i % 3) * 0.6)
			end
			local streaks = {}
			for i = 1, NS do
				local a, b = pts[i], pts[i + 1]
				G.after(0.04 * (i - 1), function()
					streaks[i] = S.part({ size = Vector3.new(0.3, 0.3, (b - a).Magnitude), color = (i % 2 == 0) and c or cL, neon = true, life = 1.6, cf = CFrame.lookAt((a + b) / 2, b) })
				end, "fotone")
			end
			S.fx("muzzle", { c = cL, pos = G.pos(u) + UP * 1.5 + d * 2 })
			S.flash(P + UP * 2, cL, 6)
			S.warn(P, 4, 0.95, c)
			S.say(u.model, "PRIMA LA LUCE...", cL, 0.7)
			S.seq({
				{ 0.45, function()
					S.show("glyphs", P + UP * 3, { tx = ". . .", c = cL, n = 3 })
				end },
				{ 0.95, function()
					if not u.alive then
						return
					end
					S.say(u.model, "...POI IL RUMORE!", c, 0.7)
					for i = 1, NS do
						local s = streaks[i]
						if s and s.Parent then
							local m = s.Position
							G.after(0.03 * i, function()
								S.say(m + UP * 1.5, "ZING!", (i % 2 == 0) and c or cL, 0.3)
								S.fx("pop", { c = c, pos = m, r = 1.6 })
								S.fade(s, 0.15)
							end, "fotone")
						end
					end
					S.fx("nova", { c = cL, pos = P + UP * 1.5, r = 4 })
					S.hit(u, P, 4, 9 * k, { knock = 12, up = 8, stun = 0.3, fx = item.fx, bag = w })
				end },
				{ 1.35, function()
					S.show("label", P + UP * 7, { tx = "0,000001 s", c = cL, size = 1.2 })
					S.show("sparkle", P + UP * 2, { c = c, n = 6 })
				end },
			})
		end, "fotone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.phBusy or 0) then
				return
			end
			zigzag(ps, item, w)
		end,
	}
end
