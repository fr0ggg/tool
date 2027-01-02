-- ROBOT PIZZAIOLO (stella N, throw): le pizze roventi lanciate come frisbee restano. In piu' la macchina
-- scambia il nemico per una base da condire: sopra di lui scende un ugello che disegna per terra una SPIRALE
-- di pomodoro (e' l'avviso), poi piove la mozzarella. Sotto i suoi piedi si stende un nastro trasportatore
-- e arriva scorrendo il FORNO A TUNNEL arancione: gli passa sopra, "400 GRADI!", e lo cuoce. "BIP! PRONTA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOMATO = Color3.fromRGB(215, 45, 35)
	local CHEESE = Color3.fromRGB(255, 225, 120)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local GLOW = Color3.fromRGB(255, 130, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or TOMATO
			local cC = item.colors[2] or CHEESE
			local c = G.fxColor(item.fx, GLOW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.8, 0.8), color = STEEL, mat = "Metal", life = L })
				local dots = {}
				for i = 1, 8 do
					dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.2, 1.2), color = cT, transp = 1, life = L })
				end
				local belt = S.part({ size = Vector3.new(4.5, 0.25, 22), color = Color3.fromRGB(45, 45, 50), transp = 1, life = L })
				local wallL = S.part({ size = Vector3.new(0.8, 5, 4), color = STEEL, mat = "Metal", life = L })
				local wallR = S.part({ size = Vector3.new(0.8, 5, 4), color = STEEL, mat = "Metal", life = L })
				local roof = S.part({ size = Vector3.new(7.6, 1, 4), color = STEEL, mat = "Metal", life = L })
				local glow = S.part({ size = Vector3.new(6, 0.3, 3.6), color = c, neon = true, life = L })
				local st = { sp = 0, tun = -14 }
				local base = S.face(P, d)
				S.loop(function()
					if not roof.Parent then
						return false
					end
					local a = st.sp * math.pi * 4
					local r = 0.6 + st.sp * 3.4
					nozzle.CFrame = CFrame.new(P + UP * 3.5 + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 8 do
						if dots[i].Transparency > 0.5 and st.sp >= i / 8 then
							local aa = (i / 8) * math.pi * 4
							local rr = 0.6 + (i / 8) * 3.4
							dots[i].Transparency = 0.1
							dots[i].CFrame = CFrame.new(P + UP * 0.1 + Vector3.new(math.cos(aa) * rr, 0, math.sin(aa) * rr)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
					belt.CFrame = base * CFrame.new(0, 0.1, 0)
					local tc = base * CFrame.new(0, 0, -st.tun)
					wallL.CFrame = tc * CFrame.new(-3.4, 2.5, 0)
					wallR.CFrame = tc * CFrame.new(3.4, 2.5, 0)
					roof.CFrame = tc * CFrame.new(0, 5.4, 0)
					glow.CFrame = tc * CFrame.new(0, 4.8, 0)
					return true
				end, L)
				S.say(nozzle, "BASE RILEVATA!", cC, 0.8)
				S.warn(P, 4, 1.0, cT)
				S.anim(0.9, function(a)
					st.sp = a
				end)
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "POMODORO!", c = cT })
						S.hit(u, P, 4, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						S.show("glyphs", P, { tx = "o", c = cC, c2 = Color3.new(1, 1, 1), n = 16, r = 3.5, dur = 0.8, mode = "rain" })
						S.fade(nozzle, 0.4)
						belt.Transparency = 0
						S.say(P + UP * 5, "IN FORNO!", c, 0.7)
						S.warn(P, 4.5, 0.9, c)
						S.anim(1.1, function(a)
							st.tun = -14 + 28 * a
						end)
					end },
					{ 1.6, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
							S.show("label", P + UP * 7, { tx = "MOZZARELLA!", c = cC })
						end
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "400 GRADI!", c = c, size = 1.2 })
						S.show("smoke", P + UP * 3, { c = Color3.fromRGB(240, 240, 240), n = 6 })
						local _, list = S.hit(u, P, 4.5, 10 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "burn", 1.5, 1, u)
						end
					end },
					{ 2.4, function()
						S.show("label", P + d * 10 + UP * 6, { tx = "BIP! PRONTA!", c = cC })
						for i = 1, 8 do
							S.fade(dots[i], 0.4)
						end
						S.fade(belt, 0.5)
					end },
					{ 2.9, function()
						S.fade(wallL, 0.3)
						S.fade(wallR, 0.3)
						S.fade(roof, 0.3)
						S.fade(glow, 0.3)
					end },
				})
			end, "robot pizzaiolo")
		end,
	}
end
