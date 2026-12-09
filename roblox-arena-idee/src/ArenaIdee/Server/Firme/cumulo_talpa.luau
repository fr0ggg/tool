-- CUMULO DELLA TALPA (stella N, trap): le talpe che afferrano le caviglie restano. In piu' sotto i piedi
-- del nemico spunta un mucchietto di terra con una talpa che fa ciao: "E' SOLO UN MUCCHIETTO...". Poi la
-- talpa scava come una matta e il mucchietto diventa una MONTAGNA che sbalza il nemico in cielo! Sulla
-- cima la talpa pianta la bandierina, "CIMA!"... e la montagna si sgonfia di colpo, "PFFF!": il nemico
-- ricade giu' a pancia in giu' (secondo cerchio = dove atterra). La talpa scivola giu' e fa l'inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(80, 70, 75)
	local PINK = Color3.fromRGB(255, 165, 180)
	local FLAG = Color3.fromRGB(240, 60, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cD = item.colors[1] or Color3.fromRGB(120, 85, 55)
			local cD2 = item.colors[2] or Color3.fromRGB(85, 60, 40)
			local c = G.fxColor(item.fx, cD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local L = 3.8
				local hill = S.part({ shape = "Ball", size = Vector3.new(3, 1.6, 3), color = cD, mat = "Ground", life = L, cf = CFrame.new(P) })
				local cap = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.8, 1.6), color = cD2, mat = "Ground", life = L })
				local mole = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.5, 1.7), color = FUR, mat = "Fabric", life = L })
				local nose = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.4, 0.45), color = PINK, life = L })
				local pole = S.part({ size = Vector3.new(0.15, 2.4, 0.15), color = Color3.fromRGB(230, 230, 230), life = L, transp = 1 })
				local flag = S.part({ size = Vector3.new(0.1, 0.8, 1.2), color = FLAG, life = L, transp = 1 })
				-- h = altezza della montagna, w = larghezza, peek = quanto spunta la talpa
				local st = { h = 0.8, w = 3, peek = 0, flag = false, slide = 0 }
				S.loop(function(dt, t)
					if not hill.Parent then
						return false
					end
					hill.Size = Vector3.new(st.w, st.h * 2, st.w)
					hill.CFrame = CFrame.new(P)
					local top = P + UP * st.h
					cap.CFrame = CFrame.new(top + UP * 0.1)
					local mp = top + UP * (st.peek - 0.6) + d * (st.w * 0.45 * st.slide) - UP * (st.h * st.slide)
					mole.CFrame = CFrame.lookAt(mp, mp - d) * CFrame.Angles(0, math.sin(t * 6) * 0.3, 0)
					nose.CFrame = mole.CFrame * CFrame.new(0, 0, -0.85)
					if st.flag then
						pole.CFrame = CFrame.new(top + UP * 1.2 + d * 0.6)
						flag.CFrame = pole.CFrame * CFrame.new(0, 0.7, 0.6) * CFrame.Angles(0, math.sin(t * 9) * 0.3, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.peek = a
				end)
				S.say(P + UP * 5, "E' SOLO UN MUCCHIETTO...", PINK, 0.8)
				S.warn(P, 4, 0.85, c)
				S.seq({
					{ 0.55, function()
						S.show("props", P + UP, { mode = "cube", c = cD, c2 = cD2, n = 6, size = 0.4 })
						S.say(mole, "SCAVA SCAVA!", PINK, 0.4)
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.35, function(a)
							local b = S.ease.back(a)
							st.h = 0.8 + 8 * b
							st.w = 3 + 9 * b
						end)
						S.show("label", P + UP * 10, { tx = "MONTAGNA!", c = cD, size = 1.4 })
						S.fx("quake", { pos = P, r = 6 })
						S.show("props", P + UP * 3, { mode = "cube", c = cD, c2 = cD2, n = 12, size = 0.6 })
						S.hit(u, P, 4.5, 5 * k, { knock = 6, up = 40, fx = item.fx, bag = rec })
					end },
					{ 1.3, function()
						st.flag = true
						pole.Transparency = 0
						flag.Transparency = 0
						S.say(mole, "CIMA!", FLAG, 0.7)
						S.show("confetti", P + UP * 11, { n = 12, r = 3 })
					end },
					{ 1.55, function()
						if S.alive(rec) then
							S.warn(P, 6, 0.8, c)
						end
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.h = 8.8 - 8.2 * a
							st.w = 12 - 4 * a
							st.slide = a
						end)
						st.flag = false
						S.fly(flag, flag.Position, P + d * 7, 0.5, 3, nil, 2)
						pole.Transparency = 1
						S.show("label", P + UP * 6, { tx = "PFFF!", c = cD2, size = 1.2 })
						S.show("smoke", P + UP, { c = cD, n = 8, r = 5 })
						S.fx("thud", { pos = P, r = 6 })
						S.hit(u, P, 6, 8 * k, { knock = 16, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.say(mole, "INCHINO!", PINK, 0.6)
						S.anim(0.3, function(a)
							st.peek = 1 - a
						end)
					end },
					{ 3.2, function()
						S.fade(hill, 0.5)
						S.fade(cap, 0.5)
						S.fade(mole, 0.4)
						S.fade(nose, 0.4)
						S.fade(flag, 0.4)
					end },
				})
			end, "cumulo talpa")
		end,
	}
end
