-- CERCHIONE (stella Q, throw): il copricerchio che rotola e taglia le caviglie resta. In piu' attorno al
-- nemico si disegna per terra la piazzola dei box: "AI BOX!". Cala il cartello rotondo del pit stop,
-- "FERMO!", e lui resta li' mentre quattro avvitatori gli girano attorno, "VRRRT! VRRRT!". Poi il cartello
-- si alza, "VIA!", e dalla corsia arriva a tutta velocita' una ruota nuova col cerchione lucido che lo travolge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local DARK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(220, 40, 40)
	local YEL = Color3.fromRGB(255, 210, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or SILVER
				local c = G.fxColor(item.fx, YEL)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				-- la piazzola dei box: quattro strisce gialle (l'avviso)
				for i = -1, 1, 2 do
					S.part({ size = Vector3.new(0.4, 0.1, 8), color = c, neon = true, transp = 0.3, cf = S.face(P + side * 3.2 * i + UP * 0.06, d), life = L })
					S.part({ size = Vector3.new(6.8, 0.1, 0.4), color = c, neon = true, transp = 0.3, cf = S.face(P + d * 4 * i + UP * 0.06, d), life = L })
				end
				S.show("label", P + UP * 6, { tx = "AI BOX!", c = c, size = 1.1 })
				S.warn(P, 3.5, 0.65, c)
				-- il cartello del pit stop: palo e disco rosso
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.3, 0.3), color = DARK, life = L })
				local sign = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = RED, life = L })
				local signAt = P - d * 2.2
				local st = { h = 9 }
				local function placeSign()
					if pole.Parent then
						pole.CFrame = CFrame.new(signAt + UP * (st.h + 1)) * CFrame.Angles(0, 0, math.pi / 2)
						sign.CFrame = S.face(signAt + UP * (st.h + 4.2), d) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end
				placeSign()
				-- quattro avvitatori agli angoli
				local guns = {}
				for i = 1, 4 do
					local sx = (i <= 2) and 1 or -1
					local sz = (i % 2 == 1) and 1 or -1
					guns[i] = {
						at = P + side * 2.4 * sx + d * 2.4 * sz + UP * 1.2,
						body = S.part({ size = Vector3.new(0.8, 1.2, 1.4), color = cS, mat = "Metal", transp = 1, life = L }),
						tip = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.4, 0.4), color = DARK, transp = 1, life = L }),
					}
				end
				local function buzz(g, on)
					local look = G.flatDir(g.at, P)
					local jit = on and CFrame.Angles(0, 0, math.random() * 0.6 - 0.3) or CFrame.new()
					g.body.CFrame = S.face(g.at, look) * jit
					g.tip.CFrame = S.face(g.at + look * 1.1, look) * CFrame.Angles(0, math.pi / 2, 0)
				end
				S.seq({
					{ 0.05, function()
						S.anim(0.6, function(a)
							st.h = 9 * (1 - S.ease.bounce(a))
							placeSign()
						end)
					end },
					{ 0.66, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", signAt + UP * 7, { tx = "FERMO!", c = RED, size = 1.2 })
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
					end },
					{ 0.8, function()
						for i = 1, 4 do
							guns[i].body.Transparency = 0
							guns[i].tip.Transparency = 0
							buzz(guns[i], false)
						end
					end },
				})
				for i = 1, 4 do
					G.after(1 + i * 0.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local g = guns[i]
						S.anim(0.18, function()
							buzz(g, true)
						end)
						S.show("label", g.at + UP * 2.5, { tx = "VRRRT!", c = cS, size = 0.7 })
						S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = rec })
					end, "cerchione avvitatore")
				end
				-- la corsia della ruota nuova (l'avviso del colpo finale)
				local S0 = S.ground(P - d * 12)
				local far = S.ground(P + d * 9)
				G.after(1.5, function()
					if not S.alive(rec) then
						return
					end
					S.part({ size = Vector3.new(3.4, 0.1, (far - S0).Magnitude), color = c, neon = true, transp = 0.6, cf = CFrame.lookAt((S0 + far) / 2 + UP * 0.08, far + UP * 0.08), life = 1.5 })
					S.say(S0 + UP * 4, "GOMME NUOVE!", cS, 0.7)
				end, "cerchione corsia")
				local tyre = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 5, 5), color = DARK, transp = 1, life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 3.2, 3.2), color = cS, mat = "Metal", transp = 1, life = L })
				G.after(2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.4, function(a)
						st.h = 9 * a
						placeSign()
					end)
					S.show("label", signAt + UP * 7, { tx = "VIA!", c = c, size = 1.3 })
					for i = 1, 4 do
						S.fade(guns[i].body, 0.3)
						S.fade(guns[i].tip, 0.3)
					end
					tyre.Transparency = 0
					hub.Transparency = 0
					local seen, last = {}, S0 + UP * 2.5
					S.anim(0.55, function(a)
						local p = S0:Lerp(far, a) + UP * 2.5
						local cf = S.face(p, d) * CFrame.Angles(-a * 14, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
						tyre.CFrame = cf
						hub.CFrame = cf
						if S.alive(rec) and u.alive then
							S.sweep(u, last, p, 2.6, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = rec }, seen)
						end
						last = p
					end, function()
						S.fx("dash", { c = cS, model = tyre })
						S.fade(tyre, 0.3)
						S.fade(hub, 0.3)
					end)
				end, "cerchione ruota")
			end, "cerchione")
		end,
	}
end
