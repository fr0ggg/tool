-- PASSAPORTO (stella K, shield): documenti in regola, e i colpi tornano al mittente come sempre. In piu' il
-- libretto vola sopra il nemico, si apre e dice "CONTROLLO DOCUMENTI!": a ogni pagina che gira un timbro
-- inventato (stella, sole, onda) scende accanto a lui, "TUMP!" (il cerchietto avvisa), e lascia la sua
-- impronta colorata. All'ultima pagina il timbro diventa enorme e gli piomba in testa: "VISTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAGE = Color3.fromRGB(245, 240, 225)
	local WOOD = Color3.fromRGB(140, 95, 60)
	local INKS = { Color3.fromRGB(60, 170, 160), Color3.fromRGB(240, 150, 50), Color3.fromRGB(150, 90, 200) }
	local MARKS = { "*", "o", "~" }

	local function stamps(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(120, 25, 40)
		local cG = item.colors[2] or Color3.fromRGB(225, 185, 70)
		local c = G.fxColor(item.fx, cG)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local sd = Vector3.new(-d.Z, 0, d.X)
			local spots = { P + sd * 2, P - sd * 2, P }
			local L = 2.9
			local coverL = S.part({ size = Vector3.new(2.4, 0.2, 3.2), color = cB, life = L })
			local coverR = S.part({ size = Vector3.new(2.4, 0.2, 3.2), color = cB, life = L })
			local page = S.part({ size = Vector3.new(2.2, 0.08, 3), color = PAGE, life = L })
			local base = S.part({ size = Vector3.new(2.4, 0.7, 2.4), color = cG, life = L })
			local stick = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6), color = WOOD, mat = "Wood", life = L })
			local knob = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = WOOD, mat = "Wood", life = L })
			-- open = libretto aperto, flip = pagina che gira (0 destra .. 1 sinistra), S = timbro (pos, scala)
			local st = { open = 0, flip = 0, sp = P + UP * 9, sc = 1 }
			S.loop(function(dt, t)
				if not coverL.Parent then
					return false
				end
				local B = CFrame.lookAt(P + UP * (10 + math.sin(t * 3) * 0.3), P + UP * 10 + d)
				local ang = (1 - st.open) * math.pi / 2
				coverL.CFrame = B * CFrame.Angles(0, 0, -ang) * CFrame.new(-1.2, 0, 0)
				coverR.CFrame = B * CFrame.Angles(0, 0, ang) * CFrame.new(1.2, 0, 0)
				page.CFrame = B * CFrame.Angles(0, 0, st.flip * math.pi) * CFrame.new(1.1, 0.15, 0)
				local s = st.sc
				base.Size = Vector3.new(2.4, 0.7, 2.4) * s
				base.CFrame = CFrame.new(st.sp + UP * 0.35 * s)
				stick.Size = Vector3.new(1.6, 0.6, 0.6) * s
				stick.CFrame = CFrame.new(st.sp + UP * 1.5 * s) * CFrame.Angles(0, 0, math.pi / 2)
				knob.Size = Vector3.new(1.1, 1.1, 1.1) * s
				knob.CFrame = CFrame.new(st.sp + UP * 2.6 * s)
				return t < L - 0.05
			end, L)
			S.anim(0.3, function(a)
				st.open = S.ease.out(a)
			end)
			S.say(P + UP * 13, "CONTROLLO DOCUMENTI!", cG, 0.9)
			-- una pagina: gira, il timbro va sopra il punto (cerchietto) e dopo 0,55 s batte
			local function stamp(i, big)
				local T = spots[i]
				local r = big and 4 or 2.8
				S.anim(0.3, function(a)
					st.flip = a
				end, function()
					st.flip = 0
				end)
				S.warn(T, r, 0.55, INKS[i])
				local from = st.sp
				S.anim(0.3, function(a)
					st.sp = from:Lerp(T + UP * 4, S.ease.out(a))
					st.sc = 1 + (big and 0.8 or 0) * a
				end)
				G.after(0.4, function()
					S.anim(0.15, function(a)
						st.sp = (T + UP * 4):Lerp(T, a * a)
					end, function()
						if not u.alive then
							return
						end
						local mark = S.part({ shape = "Cylinder", size = Vector3.new(0.1, r * 1.3, r * 1.3), color = INKS[i], neon = true, cf = CFrame.new(T + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), life = 1.4 })
						S.fade(mark, 1.3)
						S.show("glyphs", T + UP, { tx = MARKS[i], c = INKS[i], n = big and 8 or 4, mode = "burst", dur = 0.5 })
						if big then
							S.show("label", T + UP * 6, { tx = "VISTO!", c = cG, size = 1.4 })
							S.show("confetti", T + UP * 3, { c = cB, c2 = cG, n = 12 })
							S.hit(u, T, r, 6 * k, { knock = 20, up = 12, fx = item.fx, bag = bag })
						else
							S.say(T + UP * 4, "TUMP!", INKS[i], 0.4)
							S.hit(u, T, r, 2 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = bag })
						end
						S.anim(0.2, function(a)
							st.sp = T + UP * 4 * a
						end)
					end)
				end, "passaporto timbro")
			end
			S.seq({
				{ 0.3, function()
					stamp(1, false)
				end },
				{ 0.9, function()
					stamp(2, false)
				end },
				{ 1.5, function()
					S.say(page, "ULTIMA PAGINA!", cB, 0.5)
					stamp(3, true)
				end },
				{ 2.3, function()
					S.say(coverL, "BUON VIAGGIO!", cG, 0.5)
					S.anim(0.25, function(a)
						st.open = 1 - a
					end)
				end },
				{ 2.55, function()
					S.fade(coverL, 0.3)
					S.fade(coverR, 0.3)
					S.fade(page, 0.3)
					S.fade(base, 0.3)
					S.fade(stick, 0.3)
					S.fade(knob, 0.3)
				end },
			})
		end, "passaporto")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			stamps(ps, item)
		end,
	}
end
