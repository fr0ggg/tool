-- GRAVITA' INVERSA (stella M, force): la spinta che capovolge la gravita' resta. Al primo colpo e poi ogni
-- tre sopra il nemico compare un PIPISTRELLO appeso a testa in giu' al nulla, e attorno a lui per terra
-- un secchio, una paperella di gomma e una mela. "SOTTOSOPRA!": tutto cade verso il cielo, nemico compreso,
-- e il pipistrello si gira contento: "FINALMENTE DRITTO!". Restano lassu' a galleggiare... "OPS, RIECCOLA":
-- la gravita' torna e gli piove tutto in testa, "CRASH! QUA!", mentre il pipistrello si rimette giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAT = Color3.fromRGB(70, 50, 90)
	local VIOLA = Color3.fromRGB(170, 100, 255)

	local function flip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.flipBusy = G.now() + 3
		local k = S.mul(item)
		local cV = item.colors[1] or VIOLA
		local c = G.fxColor(item.fx, cV)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local L = 2.9
			-- il pipistrello
			local B = P + UP * 12
			local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.6, 1.2), color = BAT, life = L })
			local wl = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.2, 1.8), color = BAT, life = L })
			local wr = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.2, 1.8), color = BAT, life = L })
			local eye = S.part({ size = Vector3.new(0.9, 0.25, 0.2), color = Color3.fromRGB(255, 230, 80), neon = true, life = L })
			local bat = { rot = math.pi, flap = 0 }
			-- le cose sparse per terra: { parte, posizione, spin }
			local junk = {}
			local function add(p, off)
				junk[#junk + 1] = { p = p, base = S.ground(P + off) + UP * 0.6, rot = 0, sp = math.random(3, 7) }
			end
			add(S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.3, 1.3), color = Color3.fromRGB(120, 170, 220), mat = "Metal", life = L }), Vector3.new(2.6, 0, 1))
			add(S.part({ shape = "Ball", size = Vector3.new(1.2, 1, 1.4), color = Color3.fromRGB(255, 220, 40), life = L }), Vector3.new(-2.4, 0, 1.5))
			add(S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(220, 40, 40), life = L }), Vector3.new(0.5, 0, -2.6))
			local st = { lift = 0, gather = 0 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				bat.flap = bat.flap + dt
				local cf = CFrame.new(B) * CFrame.Angles(0, 0, bat.rot)
				body.CFrame = cf
				local f = math.sin(bat.flap * 12) * 0.4
				wl.CFrame = cf * CFrame.new(-1.1, 0, 0) * CFrame.Angles(0, 0, 0.5 + f)
				wr.CFrame = cf * CFrame.new(1.1, 0, 0) * CFrame.Angles(0, math.pi, 0.5 + f)
				eye.CFrame = cf * CFrame.new(0, 0.35, -0.55)
				for i = 1, #junk do
					local j = junk[i]
					j.rot = j.rot + dt * j.sp * st.lift
					local b = j.base:Lerp(P + UP * (1 + i * 0.7), st.gather)
				j.p.CFrame = CFrame.new(b + UP * (9 * st.lift + math.sin(t * 3 + i) * 0.4 * st.lift)) * CFrame.Angles(j.rot, j.rot * 0.6, 0)
				end
				return u.alive
			end, L)
			S.say(B + UP, "CHE MONDO STORTO...", cV, 0.8)
			S.warn(P, 5, 0.85, c)
			S.show("glyphs", P + UP, { tx = "^", c = c, n = 6, mode = "rise" })
			S.seq({
				{ 0.85, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SOTTOSOPRA!", c = c, size = 1.3 })
					S.anim(0.45, function(a)
						st.lift = S.ease.out(a)
					end)
					S.anim(0.35, function(a)
						bat.rot = math.pi * (1 - a)
					end)
					S.say(B + UP * 2, "FINALMENTE DRITTO!", cV, 1)
					S.hit(u, P, 5, 3 * k, { knock = 0, up = 42, fx = item.fx, bag = w })
				end },
				{ 1.65, function()
					S.say(B + UP * 2, "OPS, RIECCOLA.", cV, 0.8)
					S.anim(0.3, function(a)
						bat.rot = math.pi * a
					end)
					S.warn(P, 4, 0.6, c)
					S.anim(0.3, function(a)
						st.gather = a
					end)
				end },
				{ 2.0, function()
					S.anim(0.25, function(a)
						st.lift = 1 - a * a
					end)
				end },
				{ 2.25, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "CRASH! QUA!", c = Color3.fromRGB(255, 220, 40), size = 1.2 })
					S.fx("thud", { pos = P, r = 4 })
					S.shake(P, 0.6)
					S.hit(u, P, 4, 9 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = w })
				end },
				{ 2.5, function()
					S.fade(body, 0.3)
					S.fade(wl, 0.3)
					S.fade(wr, 0.3)
					S.fade(eye, 0.3)
					for i = 1, #junk do
						S.fade(junk[i].p, 0.3)
					end
				end },
			})
		end, "gravita inversa")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.flipBusy or 0) then
				return
			end
			flip(ps, item, w)
		end,
	}
end
