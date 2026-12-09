-- SDRAIO (stella J, trap): la sdraio che ti incastra resta a terra come sempre. In piu' accanto al nemico
-- spunta una SDRAIO a righe che si muove come un granchio: apre e chiude lo schienale come una bocca e
-- saltella verso di lui, "CLAC! CLAC! CLAC!". Arrivata sopra (il cerchio e' l'avviso) si richiude di
-- colpo, "INCASTRATO!", e lo tiene fermo. Poi si riapre a molla, "BOING!", e lo catapulta in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 160, 230)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local WOOD = Color3.fromRGB(200, 160, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cA = item.colors[1] or BLUE
			local cB = item.colors[2] or WHITE
			local cW = item.colors[3] or WOOD
			local c = G.fxColor(item.fx, cA)
			local L = 5 * sz
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local st = { pos = S.ground(P + side * 9), ang = 1.1, hop = 0 }
				local seat = S.part({ size = Vector3.new(2.6 * sz, 0.25, L), color = cA, mat = "Fabric", life = 3.8 })
				local back = S.part({ size = Vector3.new(2.6 * sz, 0.25, L), color = cB, mat = "Fabric", life = 3.8 })
				local stripe = S.part({ size = Vector3.new(0.6 * sz, 0.27, L), color = cA, mat = "Fabric", life = 3.8 })
				local legs = {}
				for i = 1, 2 do
					legs[i] = S.part({ size = Vector3.new(2.8 * sz, 0.2, 1.6 * sz), color = cW, mat = "Wood", life = 3.8 })
				end
				S.loop(function()
					if not seat.Parent then
						return false
					end
					local base = S.face(st.pos + UP * (0.9 + st.hop), side * -1)
					seat.CFrame = base
					back.CFrame = base * CFrame.new(0, 0.2, L / 2) * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, 0, -L / 2)
					stripe.CFrame = back.CFrame
					legs[1].CFrame = base * CFrame.new(0, -0.45, -L * 0.25) * CFrame.Angles(0.6, 0, 0)
					legs[2].CFrame = base * CFrame.new(0, -0.45, L * 0.25) * CFrame.Angles(-0.6, 0, 0)
					return S.alive(rec)
				end, 3.8)
				S.say(seat, "RELAX?", cA, 0.6)
				local function hop(i)
					local a0 = st.pos
					local a1 = S.ground(P + side * 9 * (1 - i / 3))
					S.anim(0.32, function(a)
						st.pos = a0:Lerp(a1, a)
						st.hop = 1.6 * math.sin(a * math.pi)
						st.ang = 1.1 * math.abs(math.cos(a * math.pi))
					end, function()
						S.show("label", a1 + UP * 4, { tx = "CLAC!", c = cB, size = 0.7 + i * 0.1 })
					end)
				end
				S.warn(P, 3 * sz, 1.3, c)
				S.seq({
					{ 0.05, function()
						hop(1)
					end },
					{ 0.4, function()
						hop(2)
					end },
					{ 0.75, function()
						hop(3)
					end },
					-- si richiude di colpo
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.ang = 1.1 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "INCASTRATO!", c = cA, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3 * sz, 6 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
						S.warn(P, 3.4 * sz, 0.8, cB)
						S.say(P + UP * 4, "TRRR...", cW, 0.7)
					end },
					{ 1.5, function()
						S.anim(0.6, function(a)
							st.hop = math.abs(math.sin(a * 40)) * 0.15
						end)
					end },
					-- a molla: catapulta
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.ang = 1.9 * S.ease.back(a)
						end)
						S.show("label", P + UP * 7, { tx = "BOING!", c = cB, size = 1.3 })
						S.fx("jump", { c = cA, pos = P })
						S.hit(u, P, 3.4 * sz, 6 * k, { knock = 14, up = 34, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						if seat.Parent then
							S.fade(seat, 0.5)
							S.fade(back, 0.5)
							S.fade(stripe, 0.5)
							S.fade(legs[1], 0.5)
							S.fade(legs[2], 0.5)
						end
					end },
				})
			end, "sdraio")
		end,
	}
end
