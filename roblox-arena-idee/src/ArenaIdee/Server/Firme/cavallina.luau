-- CAVALLINA (stella K, trap): la cavallina che catapulta in aria chi ci corre contro resta. In piu' una
-- seconda cavallina da palestra prende vita ("HIII! A CAVALLINA!") e gioca a saltamontone col nemico:
-- gli salta sopra una volta ("UNO!"), torna indietro con un altro salto ("DUE!"), e ogni atterraggio fa
-- tremare il cerchio segnato per terra. Al terzo, "SALTO FINALE!", gli atterra addosso: "DIECI E LODE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(150, 90, 50)
	local GOLD = Color3.fromRGB(255, 210, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cL = item.colors[1] or LEATHER
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local ok, horse = pcall(S.model, item, { height = 3 })
				if not ok or not horse then
					horse = S.part({ size = Vector3.new(2, 2.4, 5), color = cL, mat = "Fabric" })
				end
				S.remove(horse, 4.3)
				local start = S.ground(P - d * 7 + Vector3.new(-d.Z, 0, d.X) * 3)
				local cur = start
				S.place(horse, S.face(cur + UP * 1.5, d))
				S.fx("spawn", { c = cL, pos = cur, r = 2.5 })
				S.say(horse, "HIII! A CAVALLINA!", c, 0.9)
				local function leap(to, dur, arc, word, r, dmg, opts)
					local from = cur
					local fd = G.flatDir(from, to)
					if fd.Magnitude < 0.1 then
						fd = d
					end
					S.anim(dur, function(a)
						local p = from:Lerp(to, a) + UP * (1.5 + arc * 4 * a * (1 - a))
						S.place(horse, S.face(p, fd) * CFrame.Angles((0.5 - a) * 0.8, 0, 0))
					end, function()
						cur = to
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", to + UP * 5, { tx = word, c = c, size = 1 })
						S.fx("thud", { pos = to, r = r })
						S.hit(u, to, r, dmg * k, opts)
					end)
				end
				local B = S.ground(P + d * 3.5)
				local A2 = S.ground(P - d * 3.5)
				S.seq({
					{ 0, function()
						S.warn(B, 4.5, 0.85, c)
					end },
					{ 0.3, function()
						leap(B, 0.55, 7, "UNO!", 4.5, 3, { knock = 8, up = 6, fx = item.fx, bag = rec })
					end },
					{ 0.95, function()
						S.warn(A2, 4.5, 0.8, c)
					end },
					{ 1.2, function()
						leap(A2, 0.55, 7, "DUE!", 4.5, 3, { knock = 8, up = 6, fx = item.fx, bag = rec })
					end },
					{ 1.85, function()
						S.say(horse, "SALTO FINALE!", c, 0.8)
						S.warn(P, 3.5, 0.95, c)
					end },
					{ 2.1, function()
						leap(P, 0.7, 11, "DIECI E LODE!", 3.5, 8, { knock = 16, up = 18, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.85, function()
						if S.alive(rec) then
							S.show("confetti", P + UP * 4, { c = cL, c2 = c, n = 14 })
							S.show("label", P + UP * 8, { tx = "10", c = GOLD, size = 1.5 })
						end
					end },
					{ 3.7, function()
						if horse.Parent then
							S.fx("poof", { c = cL, pos = cur + UP, r = 2.5 })
							S.fade(horse, 0.4)
						end
					end },
				})
			end, "cavallina")
		end,
	}
end
