-- SAMOVAR (stella T, build): il grande bollitore che rimette in forze chi beve il suo te' resta. In piu' il
-- samovar canta, "MMM~", e la TEIERINA che porta in cima vola fin sopra il nemico. Sotto di lui si allarga
-- una pozza (l'avviso) e comincia la ricetta: dal rubinetto corre un ruscello d'acqua tiepida, "TROPPO
-- LEGGERO!", poi la teierina versa il te' scuro, "TROPPO FORTE!", poi un altro goccio d'acqua... finche' il
-- colore e' perfetto: "GIUSTO!", e la pozza gira in un mulinello ambrato che lo fa volare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(215, 165, 60)
	local COPPER = Color3.fromRGB(185, 100, 60)
	local PALE = Color3.fromRGB(215, 225, 225)
	local DARK = Color3.fromRGB(70, 35, 20)
	local AMBER = Color3.fromRGB(200, 110, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BRASS
				local cC = item.colors[2] or COPPER
				local c = G.fxColor(item.fx, AMBER)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local Q = S.ground(spot)
				local d = G.flatDir(Q, P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local pot = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = cB, mat = "Metal", life = L })
				local spout = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.4, 0.4), color = cC, mat = "Metal", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cC, mat = "Metal", life = L })
				local stream = S.part({ size = Vector3.new(0.3, 1, 0.3), color = DARK, transp = 1, life = L })
				local brook = S.part({ size = Vector3.new(1, 0.15, 0.2), color = PALE, mat = "Glass", transp = 0.3, life = L })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = PALE, mat = "Glass", transp = 0.2, life = L })
				-- fly: teierina dal samovar al nemico; tilt: versa; flow: lunghezza del ruscello; pr: raggio pozza
				local st = { fly = 0, tilt = 0, flow = 0, pr = 0.1, col = PALE, spin = 0 }
				local T = P + sd * 2.6 + UP * 6.5
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local at = (Q + UP * 6):Lerp(T, st.fly) + UP * (3 * st.fly * (1 - st.fly) + math.sin(t * 4) * 0.2)
					local cf = CFrame.lookAt(at, at - sd) * CFrame.Angles(-st.tilt, 0, 0)
					pot.CFrame = cf
					knob.CFrame = cf * CFrame.new(0, 1.2, 0)
					spout.CFrame = cf * CFrame.new(0, 0.3, -1.5) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, -0.6)
					local tip = (cf * CFrame.new(0, 0.6, -2.2)).Position
					local bottom = Vector3.new(tip.X, P.Y + 0.2, tip.Z)
					local h = math.max(0.2, tip.Y - bottom.Y)
					stream.Size = Vector3.new(0.3, h, 0.3)
					stream.CFrame = CFrame.new((tip + bottom) / 2)
					local len = math.max(0.2, (P - Q).Magnitude * st.flow)
					brook.Size = Vector3.new(1, 0.15, len)
					brook.CFrame = S.face(Q + d * (len / 2) + UP * 0.1, d)
					local D = 9 * st.pr
					puddle.Size = Vector3.new(0.2, D, D)
					puddle.Color = st.col
					puddle.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, st.spin, math.pi / 2)
					return S.alive(rec)
				end, L)
				local function tint(to, time)
					local from = st.col
					S.anim(time, function(a)
						st.col = from:Lerp(to, a)
					end)
				end
				S.say(Q + UP * 9, "IL SAMOVAR CANTA... MMM~", cB, 0.9)
				S.anim(0.5, function(a)
					st.fly = S.ease.inOut(a)
				end)
				S.anim(0.5, function(a)
					st.flow = a
					st.pr = 0.1 + 0.9 * a
				end)
				S.warn(P, 4.5, 0.9, c)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TROPPO LEGGERO!", c = PALE, size = 0.9 })
						S.hit(u, P, 4.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						if e and e.alive and (G.pos(e) - P).Magnitude < 6 then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 4.5, 0.6, c)
						st.flow = 0
						st.tilt = 0.9
						stream.Transparency = 0
						tint(DARK, 0.5)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5.5, { tx = "TROPPO FORTE!", c = cC, size = 1 })
						S.hit(u, P, 4.5, 3 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = rec })
						st.tilt = 0
						stream.Transparency = 1
						S.anim(0.4, function(a)
							st.flow = a
						end)
						tint(item.colors[3] or AMBER, 0.6)
						S.say(pot, "UN GOCCIO D'ACQUA...", cB, 0.7)
						S.warn(P, 5, 0.9, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.5, function(a)
							st.spin = a * 12
						end)
						S.fx("vortex", { c = AMBER, pos = P, r = 4, time = 0.6 })
						S.show("label", P + UP * 6.5, { tx = "GIUSTO!", c = AMBER, size = 1.4 })
						S.hit(u, P, 5, 8 * k, { knock = 12, up = 18, fx = item.fx, bag = rec })
						S.say(pot, "PERFETTO!", cB, 0.7)
					end },
					{ 3.2, function()
						for _, p in ipairs({ pot, spout, knob, stream, brook, puddle }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "samovar")
		end,
	}
end
