-- ASCENSORE SPAZIALE (stella L, move): sali quasi in orbita e ricadi dove vuoi, come sempre. Ma sopra il
-- nemico resta il cavo blu che arriva fino alle stelle, e giu' per il cavo scende la CABINA d'argento col
-- display. "PIANO TERRA...?": il display impazzisce e la cabina fa su e giu' come uno yo-yo, "GIU'! SU!
-- GIU'!", pestando il nemico (ogni volta il cerchio avvisa). All'ultimo giro fa "GUASTO!" e piomba giu'
-- con tutto il peso. Poi il cavo la riporta su: "RIPARATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CABLE = Color3.fromRGB(70, 160, 255)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local GREEN = Color3.fromRGB(90, 240, 120)
	local REDL = Color3.fromRGB(255, 70, 70)

	local function yoyo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = G.fxColor(item.fx, item.colors[2] or CABLE)
		local cS = item.colors[1] or SILVER
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.8
		local cable = S.part({ size = Vector3.new(0.45, 90, 0.45), cf = CFrame.new(P + UP * 47), color = cC, neon = true, transp = 1, life = L })
		local cab = S.part({ size = Vector3.new(3.4, 3.4, 3.4), color = cS, mat = "Metal", life = L })
		local door = S.part({ size = Vector3.new(2, 2.6, 0.1), color = Color3.fromRGB(150, 155, 165), mat = "Metal", life = L })
		local disp = S.part({ size = Vector3.new(1.6, 0.6, 0.1), color = GREEN, neon = true, life = L })
		local st = { y = 45, blink = false }
		local face = S.face(P, -d)
		S.loop(function(dt, t)
			if not cab.Parent then
				return false
			end
			local cf = CFrame.new(P + UP * (st.y + 1.7)) * (face - face.Position)
			cab.CFrame = cf
			door.CFrame = cf * CFrame.new(0, -0.3, -1.72)
			disp.CFrame = cf * CFrame.new(0, 1.3, -1.74)
			if st.blink then
				disp.Color = (math.floor(t * 12) % 2 == 0) and REDL or GREEN
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 6, "SALITA EXPRESS!", cC, 0.6)
		cable.Transparency = 0.2
		S.anim(0.55, function(a)
			st.y = 45 - 36 * S.ease.out(a)
		end)
		local function drop(at, r, y0, dmg, word, last)
			S.seq({
				{ at - 0.6, function()
					S.warn(P, r, 0.6, last and REDL or cC)
				end },
				{ at - 0.12, function()
					local from = st.y
					S.anim(0.12, function(a)
						st.y = from - (from - 0.05) * a * a
					end)
				end },
				{ at, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = word, c = last and REDL or cS, size = last and 1.4 or 1 })
					S.fx(last and "quake" or "thud", { pos = P, r = r })
					S.hit(u, P, r, dmg * k, { knock = last and 16 or 4, stun = last and 0.7 or 0.2, up = last and 8 or 0, fx = item.fx, bag = bag })
					if not last then
						S.anim(0.3, function(a)
							st.y = y0 * S.ease.out(a)
						end)
						S.show("label", P + UP * (y0 + 5), { tx = "SU!", c = cC, size = 0.8 })
					end
				end },
			})
		end
		S.seq({
			{ 0.6, function()
				S.say(cab, "PIANO TERRA...?", GREEN, 0.6)
				st.blink = true
			end },
		})
		drop(1.25, 3.6, 7, 3, "GIU'!", false)
		drop(1.95, 3.6, 10, 3, "GIU'!", false)
		G.after(2.05, function()
			if cab.Parent then
				S.say(cab, "GUASTO!", REDL, 0.6)
				S.shake(P, 0.5)
			end
		end, "ascensore guasto")
		drop(2.75, 4.6, 0, 8, "SBADABAM!", true)
		S.seq({
			{ 3.0, function()
				st.blink = false
				disp.Color = GREEN
				S.say(cab, "RIPARATO!", GREEN, 0.5)
				S.show("smoke", P + UP, { c = Color3.fromRGB(220, 220, 230), n = 6, r = 3 })
				S.anim(0.7, function(a)
					st.y = 50 * a * a
				end, function()
					S.remove(cab)
					S.remove(door)
					S.remove(disp)
					S.fade(cable, 0.2)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				yoyo(ps, item)
			end, "ascensore spaziale")
		end,
	}
end
