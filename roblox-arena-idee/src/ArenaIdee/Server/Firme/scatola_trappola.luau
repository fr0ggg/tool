-- SCATOLA COL BASTONCINO (stella O, build): la gabbia-scatola normale resta. In piu' proprio sopra il nemico
-- compare uno scatolone tenuto su da un bastoncino, con sotto un biscotto e il cartello "GRATIS!" (il
-- cerchio e' l'avviso). "TAC!": il bastoncino vola via e lo scatolone gli cade addosso. Dentro si sente
-- "TUM! TUM!", la scatola trema tutta... "CHE C'E' DENTRO?". Poi le alette si spalancano di colpo:
-- "SORPRESA!", esplosione di coriandoli e il nemico sparato in aria come un pupazzo a molla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 140, 80)
	local WOOD = Color3.fromRGB(140, 95, 50)
	local COOKIE = Color3.fromRGB(215, 160, 90)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CARD
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 14))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = 6 * math.clamp(item.size or 1, 0.8, 1.6)
				local L = 4
				local box = S.part({ size = Vector3.new(B, B * 0.8, B), color = cC, mat = "Cardboard", life = L })
				local flapA = S.part({ size = Vector3.new(B, 0.15, B / 2), color = cC, mat = "Cardboard", life = L })
				local flapB = S.part({ size = Vector3.new(B, 0.15, B / 2), color = cC, mat = "Cardboard", life = L })
				local stick = S.part({ size = Vector3.new(0.3, B * 0.25, 0.3), color = cW, mat = "Wood", life = L })
				local cookie = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.6, 1.6), color = COOKIE, life = L })
				cookie.CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
				-- st.tilt = scatola sollevata dal bastoncino, st.drop = altezza, st.flap = alette aperte
				local st = { tilt = 0.5, drop = 14, flap = 0, jit = 0, on = true, stick = true }
				local face = CFrame.lookAt(P, P + d)
				S.loop(function(dt, t)
					if not (st.on and box.Parent) then
						return false
					end
					local hinge = face * CFrame.new(0, st.drop, B / 2)
					local j = Vector3.new(math.sin(t * 50) * st.jit, math.abs(math.sin(t * 23)) * st.jit, 0)
					local cf = hinge * CFrame.Angles(st.tilt, 0, 0) * CFrame.new(j.X, B * 0.4 + j.Y, -B / 2)
					box.CFrame = cf
					flapA.CFrame = cf * CFrame.new(0, B * 0.4, -B / 2) * CFrame.Angles(-st.flap, 0, 0) * CFrame.new(0, 0, B / 4)
					flapB.CFrame = cf * CFrame.new(0, B * 0.4, B / 2) * CFrame.Angles(st.flap, 0, 0) * CFrame.new(0, 0, -B / 4)
					if st.stick then
						stick.CFrame = face * CFrame.new(0, st.drop + B * 0.125, -B * 0.45)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.drop = 14 * (1 - S.ease.out(a))
				end)
				S.say(P + UP * (B + 2), "GRATIS!", Color3.new(1, 1, 1), 0.8)
				S.warn(P, B * 0.6, 0.75, c)
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.stick = false
						S.fly(stick, stick.Position, stick.Position - d * 6 + UP * 3, 0.5, 3, function()
							S.fade(stick, 0.2)
						end, 2)
						S.anim(0.12, function(a)
							st.tilt = 0.5 * (1 - a)
						end)
						S.show("label", P + UP * (B + 2), { tx = "TAC!", c = cW, size = 1.2 })
						S.fade(cookie, 0.1)
						S.hit(u, P, B * 0.6, 4 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
					end },
					{ 1.05, function()
						st.jit = 0.25
						S.say(P + UP * (B + 1), "TUM! TUM!", cC, 0.7)
					end },
					{ 1.6, function()
						st.jit = 0.45
						S.say(P + UP * (B + 3), "CHE C'E' DENTRO?", Color3.new(1, 1, 1), 0.8)
						S.warn(P, B * 0.75, 0.85, c)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jit = 0
						S.anim(0.2, function(a)
							st.flap = 2.2 * S.ease.back(a)
						end)
						S.show("label", P + UP * (B + 4), { tx = "SORPRESA!", c = c, size = 1.5 })
						S.show("confetti", P + UP * B, { c = cC, c2 = c, n = 18 })
						S.show("firework", P + UP * B, { c = c, n = 3 })
						S.hit(u, P, B * 0.75, 8 * k, { knock = 6, up = 32, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.fade(box, 0.6)
						S.fade(flapA, 0.6)
						S.fade(flapB, 0.6)
					end },
					{ 3.9, function()
						st.on = false
					end },
				})
			end, "scatola trappola")
		end,
	}
end
