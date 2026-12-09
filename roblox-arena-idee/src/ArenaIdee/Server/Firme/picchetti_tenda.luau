-- PICCHETTI DELLA TENDA (stella P, trap): i picchetti a terra che fanno saltare restano. In piu' sotto il
-- nemico spunta un PICCHETTO TESTARDO con due occhietti: "NON MI PIANTI!". Arriva il mazzuolo di gomma e
-- prova a batterlo (il cerchio e' l'avviso): "TOC!"... ma il picchetto schizza via e rispunta sotto i piedi
-- del nemico, una, due volte. Al terzo "TOOOC!" va giu' cosi' a fondo che la terra rimbalza: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local RUBBER = Color3.fromRGB(40, 40, 45)
	local WOOD = Color3.fromRGB(170, 120, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STEEL
			local cH = item.colors[2] or Color3.fromRGB(255, 140, 40)
			local c = G.fxColor(item.fx, cH)
			local L = 4
			local peg = S.part({ size = Vector3.new(0.6, 3.2, 0.6), color = cS, mat = "Metal", life = L })
			local hook = S.part({ size = Vector3.new(1.4, 0.35, 0.6), color = cH, life = L })
			local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(1, 1, 1), life = L })
			local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(1, 1, 1), life = L })
			local handle = S.part({ size = Vector3.new(0.4, 5, 0.4), color = WOOD, mat = "Wood", life = L })
			local head = S.part({ shape = "Cylinder", size = Vector3.new(3, 2, 2), color = RUBBER, life = L })
			local st = { P = S.ground(spot), y = -3, swing = -1.2, d = dir }
			S.loop(function(dt, t)
				if not peg.Parent then
					return false
				end
				local base = st.P + UP * st.y
				local cf = S.face(base + UP * 1.6, st.d) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.05)
				peg.CFrame = cf
				hook.CFrame = cf * CFrame.new(0, 1.6, 0)
				eyeL.CFrame = cf * CFrame.new(-0.15, 0.9, -0.32)
				eyeR.CFrame = cf * CFrame.new(0.15, 0.9, -0.32)
				-- il mazzuolo e' incernierato dietro al picchetto e cala su di lui
				local piv = S.face(st.P - st.d * 4 + UP * 2, st.d) * CFrame.Angles(st.swing, 0, 0)
				handle.CFrame = piv * CFrame.new(0, 2.5, 0)
				head.CFrame = piv * CFrame.new(0, 5, 0) * CFrame.Angles(0, math.pi / 2, 0)
				return S.alive(rec)
			end, L)
			-- un colpo di mazzuolo: si sposta sotto il nemico, avvisa, cala
			local function whack(t0, last)
				G.after(t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or st.P)
					local d = G.flatDir(G.pos(u), st.P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					S.anim(0.2, function(a)
						st.y = -3 + 3.2 * S.ease.back(a)
					end)
					S.say(st.P + UP * 4, last and "OH NO..." or "NON MI PIANTI!", cH, 0.6)
					S.warn(st.P, last and 5.5 or 3.8, 0.65, c)
					S.anim(0.6, function(a)
						st.swing = -1.2 + 0.9 * S.ease.out(a)
					end)
				end, "picchetti alza")
				G.after(t0 + 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.08, function(a)
						st.swing = -0.3 + 1.85 * a
					end)
					S.fx("thud", { pos = st.P, r = 3 })
					if last then
						S.show("label", st.P + UP * 7, { tx = "TOOOC!", c = cH, size = 1.4 })
						st.y = -3
						S.hit(u, st.P, 5.5, 9 * k, { knock = 6, up = 40, fx = item.fx, bag = rec })
						S.show("ring", st.P, { c = c, r = 7, n = 3 })
						S.say(st.P + UP * 5, "BOING!", cS, 0.7)
					else
						S.show("label", st.P + UP * 6, { tx = "TOC!", c = cS, size = 1 })
						S.hit(u, st.P, 3.8, 4 * k, { knock = 8, up = 8, fx = item.fx, bag = rec })
						S.show("props", st.P + UP, { mode = "cube", c = Color3.fromRGB(120, 90, 60), n = 5 })
						st.y = -3
					end
					S.anim(0.4, function(a)
						st.swing = 0.55 - 1.75 * a
					end)
				end, "picchetti colpo")
			end
			G.after(0.2, function()
				whack(0, false)
			end, "picchetti via")
			whack(1.35, false)
			whack(2.5, true)
			G.after(3.6, function()
				for _, p in ipairs({ peg, hook, eyeL, eyeR, handle, head }) do
					S.fade(p, 0.3)
				end
			end, "picchetti fine")
		end,
	}
end
